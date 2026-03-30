import { Request, Response, NextFunction } from 'express';
import path from 'path';
import fs from 'fs';
import { pool } from '../config/database';
import { redis } from '../config/redis';
import { AppError } from '../utils/errors.util';
import { logger } from '../utils/logger';

const mockProductsPath = path.join(__dirname, '../data/mock_products_full.json');
const mockStoresPath = path.join(__dirname, '../data/mock_stores.json');

function getProducts() { return JSON.parse(fs.readFileSync(mockProductsPath, 'utf-8')); }
function getStores() { return JSON.parse(fs.readFileSync(mockStoresPath, 'utf-8')); }

// Valid order status transitions
const STATUS_TRANSITIONS: Record<string, string[]> = {
  pending: ['confirmed', 'cancelled'],
  confirmed: ['preparing', 'cancelled'],
  preparing: ['ready'],
  ready: ['out_for_delivery'],
  out_for_delivery: ['delivered'],
  delivered: [],
  cancelled: [],
  refunded: [],
};

export const orderController = {
  // POST /api/v1/orders — Create order from cart
  async createOrder(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const {
        items,           // [{product_id, quantity}]
        delivery_address,// {full_address, city, lat?, lng?}
        payment_method,  // cash | card | wallet
        customer_name,
        customer_phone,
        customer_notes,
        coupon_code,
      } = req.body;

      if (!items || items.length === 0) throw new AppError('Order must have at least one item', 400, 'EMPTY_ORDER');

      const products = getProducts();
      const stores = getStores();

      // Validate items and calculate totals
      let subtotal = 0;
      const orderItems: any[] = [];
      let storeId: string | null = null;

      for (const item of items) {
        const product = products.find((p: any) => p.id === item.product_id);
        if (!product) throw new AppError(`Product ${item.product_id} not found`, 404, 'PRODUCT_NOT_FOUND');
        if (!product.is_active || product.status !== 'available') {
          throw new AppError(`Product "${product.name_ar}" is not available`, 400, 'PRODUCT_UNAVAILABLE');
        }
        if (product.stock_quantity < item.quantity) {
          throw new AppError(`Insufficient stock for "${product.name_ar}"`, 400, 'INSUFFICIENT_STOCK');
        }
        // Ensure all items from same store
        if (storeId && storeId !== product.store_id) {
          throw new AppError('All items must be from the same store', 400, 'MIXED_STORE_ORDER');
        }
        storeId = product.store_id;

        const itemSubtotal = product.price * item.quantity;
        subtotal += itemSubtotal;
        orderItems.push({
          product_id: product.id,
          product_name: product.name_ar,
          product_image: product.main_image,
          unit_price: product.price,
          quantity: item.quantity,
          subtotal: itemSubtotal,
        });
      }

      const store = stores.find((s: any) => s.id === storeId);
      if (!store) throw new AppError('Store not found', 404, 'STORE_NOT_FOUND');

      // Check minimum order
      if (subtotal < store.minimum_order) {
        throw new AppError(
          `Minimum order is ${store.minimum_order} SAR. Current: ${subtotal} SAR`,
          400, 'BELOW_MINIMUM_ORDER'
        );
      }

      const deliveryFee = store.delivery_fee;
      const discount = coupon_code ? 10 : 0; // Mock coupon discount
      const total = subtotal + deliveryFee - discount;

      // Insert order into DB
      const client = await pool.connect();
      try {
        await client.query('BEGIN');

        const orderResult = await client.query(
          `INSERT INTO orders (
            customer_id, store_id, status, subtotal, delivery_fee, discount, total,
            delivery_address, customer_phone, customer_name, payment_method,
            customer_notes, coupon_code, estimated_delivery_time
          ) VALUES ($1,$2,'pending',$3,$4,$5,$6,$7,$8,$9,$10,$11,$12,
            NOW() + ($13 * INTERVAL '1 minute')
          ) RETURNING *`,
          [
            userId, storeId, subtotal, deliveryFee, discount, total,
            JSON.stringify(delivery_address),
            customer_phone, customer_name, payment_method,
            customer_notes || null, coupon_code || null, store.estimated_delivery_time,
          ]
        );
        const order = orderResult.rows[0];

        // Insert order items
        for (const item of orderItems) {
          // Mock product IDs (e.g. "prod-001") are not UUIDs — store as NULL in FK column
          const uuidRegex = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/i;
          const dbProductId = uuidRegex.test(item.product_id) ? item.product_id : null;
          await client.query(
            `INSERT INTO order_items (order_id, product_id, product_name, product_image, unit_price, quantity, subtotal)
             VALUES ($1,$2,$3,$4,$5,$6,$7)`,
            [order.id, dbProductId, item.product_name, item.product_image, item.unit_price, item.quantity, item.subtotal]
          );
        }

        await client.query('COMMIT');

        // Clear cart after successful order
        try { await redis.del(`cart:${userId}`); } catch {}

        logger.info(`Order created: ${order.order_number} by user ${userId}`);

        res.status(201).json({
          success: true,
          data: {
            order: { ...order, items: orderItems },
            store: { id: store.id, name_ar: store.name_ar, phone: store.phone },
          },
          message: 'تم إنشاء طلبك بنجاح! ستصلك رسالة تأكيد قريباً.',
        });
      } catch (err) {
        await client.query('ROLLBACK');
        throw err;
      } finally {
        client.release();
      }
    } catch (error) { next(error); }
  },

  // GET /api/v1/orders — Customer: my orders
  async getMyOrders(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const { status, page = '1', limit = '10' } = req.query as Record<string, string>;

      let query = `
        SELECT o.*,
          json_agg(
            json_build_object(
              'product_name', oi.product_name,
              'product_image', oi.product_image,
              'unit_price', oi.unit_price,
              'quantity', oi.quantity,
              'subtotal', oi.subtotal
            )
          ) as items
        FROM orders o
        LEFT JOIN order_items oi ON oi.order_id = o.id
        WHERE o.customer_id = $1
      `;
      const params: any[] = [userId];

      if (status) {
        params.push(status);
        query += ` AND o.status = $${params.length}`;
      }

      query += ` GROUP BY o.id ORDER BY o.created_at DESC`;

      const pageNum = parseInt(page);
      const limitNum = parseInt(limit);
      params.push(limitNum, (pageNum - 1) * limitNum);
      query += ` LIMIT $${params.length - 1} OFFSET $${params.length}`;

      const result = await pool.query(query, params);

      // Count total
      const countResult = await pool.query(
        `SELECT COUNT(*) FROM orders WHERE customer_id = $1 ${status ? 'AND status = $2' : ''}`,
        status ? [userId, status] : [userId]
      );
      const total = parseInt(countResult.rows[0].count);

      // Enrich with store info
      const stores = getStores();
      const orders = result.rows.map((o) => {
        const store = stores.find((s: any) => s.id === o.store_id);
        return { ...o, store: store ? { id: store.id, name_ar: store.name_ar, logo_url: store.logo_url } : null };
      });

      res.json({
        success: true,
        data: { orders, meta: { total, page: pageNum, limit: limitNum, pages: Math.ceil(total / limitNum) } },
      });
    } catch (error) { next(error); }
  },

  // GET /api/v1/orders/:id
  async getOrderById(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const result = await pool.query(
        `SELECT o.* FROM orders o WHERE o.id = $1 AND (o.customer_id = $2 OR $3 = 'merchant' OR $3 = 'admin')`,
        [req.params.id, userId, req.user!.role]
      );
      if (result.rows.length === 0) throw new AppError('Order not found', 404, 'ORDER_NOT_FOUND');

      const order = result.rows[0];
      const itemsResult = await pool.query('SELECT * FROM order_items WHERE order_id = $1', [order.id]);
      const stores = getStores();
      const store = stores.find((s: any) => s.id === order.store_id);

      res.json({
        success: true,
        data: { ...order, items: itemsResult.rows, store: store || null },
      });
    } catch (error) { next(error); }
  },

  // PUT /api/v1/orders/:id/cancel — Customer cancel
  async cancelOrder(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const result = await pool.query(
        'SELECT * FROM orders WHERE id = $1 AND customer_id = $2',
        [req.params.id, userId]
      );
      if (result.rows.length === 0) throw new AppError('Order not found', 404, 'ORDER_NOT_FOUND');
      const order = result.rows[0];

      if (!STATUS_TRANSITIONS[order.status]?.includes('cancelled')) {
        throw new AppError(`Cannot cancel order in "${order.status}" status`, 400, 'INVALID_STATUS_TRANSITION');
      }

      await pool.query(
        `UPDATE orders SET status='cancelled', cancellation_reason=$1, cancelled_at=NOW() WHERE id=$2`,
        [req.body.reason || 'Customer cancelled', req.params.id]
      );

      res.json({ success: true, message: 'Order cancelled successfully' });
    } catch (error) { next(error); }
  },

  // PUT /api/v1/orders/:id/status — Merchant update status
  async updateStatus(req: Request, res: Response, next: NextFunction) {
    try {
      const { status, store_notes } = req.body;
      const result = await pool.query('SELECT * FROM orders WHERE id = $1', [req.params.id]);
      if (result.rows.length === 0) throw new AppError('Order not found', 404, 'ORDER_NOT_FOUND');
      const order = result.rows[0];

      if (!STATUS_TRANSITIONS[order.status]?.includes(status)) {
        throw new AppError(
          `Invalid transition: ${order.status} → ${status}`,
          400, 'INVALID_STATUS_TRANSITION'
        );
      }

      // Build timestamp columns based on new status
      const timestampCol: Record<string, string> = {
        confirmed: 'confirmed_at',
        preparing: null!,
        ready: 'prepared_at',
        out_for_delivery: 'out_for_delivery_at',
        delivered: 'delivered_at',
      };

      let updateQuery = `UPDATE orders SET status=$1, store_notes=COALESCE($2, store_notes), updated_at=NOW()`;
      const params: any[] = [status, store_notes || null];

      if (timestampCol[status]) {
        updateQuery += `, ${timestampCol[status]}=NOW()`;
      }
      updateQuery += ` WHERE id=$3 RETURNING *`;
      params.push(req.params.id);

      const updated = await pool.query(updateQuery, params);
      logger.info(`Order ${order.order_number} status: ${order.status} → ${status}`);

      res.json({ success: true, data: updated.rows[0], message: `Order status updated to "${status}"` });
    } catch (error) { next(error); }
  },

  // GET /api/v1/stores/:store_id/orders — Merchant: view store orders
  async getStoreOrders(req: Request, res: Response, next: NextFunction) {
    try {
      const { store_id } = req.params;
      const { status, page = '1', limit = '20' } = req.query as Record<string, string>;

      let query = `
        SELECT o.*,
          json_agg(
            json_build_object('product_name', oi.product_name, 'quantity', oi.quantity, 'subtotal', oi.subtotal)
          ) as items
        FROM orders o
        LEFT JOIN order_items oi ON oi.order_id = o.id
        WHERE o.store_id = $1
      `;
      const params: any[] = [store_id];
      if (status) { params.push(status); query += ` AND o.status = $${params.length}`; }
      query += ` GROUP BY o.id ORDER BY o.created_at DESC`;

      const pageNum = parseInt(page);
      const limitNum = parseInt(limit);
      params.push(limitNum, (pageNum - 1) * limitNum);
      query += ` LIMIT $${params.length - 1} OFFSET $${params.length}`;

      const result = await pool.query(query, params);
      const countResult = await pool.query(
        `SELECT COUNT(*) FROM orders WHERE store_id = $1 ${status ? 'AND status = $2' : ''}`,
        status ? [store_id, status] : [store_id]
      );

      res.json({
        success: true,
        data: {
          orders: result.rows,
          meta: {
            total: parseInt(countResult.rows[0].count),
            page: pageNum, limit: limitNum,
          },
        },
      });
    } catch (error) { next(error); }
  },

  // GET /api/v1/stores/:store_id/analytics
  async getStoreAnalytics(req: Request, res: Response, next: NextFunction) {
    try {
      const { store_id } = req.params;
      const { period = '7' } = req.query as Record<string, string>;
      const days = parseInt(period);

      const [salesResult, statusResult, topProductsResult] = await Promise.all([
        pool.query(
          `SELECT DATE(created_at) as date, COUNT(*) as orders, SUM(total) as revenue
           FROM orders WHERE store_id=$1 AND created_at > NOW() - ($2 * INTERVAL '1 day')
           AND status NOT IN ('cancelled','refunded')
           GROUP BY DATE(created_at) ORDER BY date`,
          [store_id, days]
        ),
        pool.query(
          `SELECT status, COUNT(*) as count FROM orders WHERE store_id=$1 GROUP BY status`,
          [store_id]
        ),
        pool.query(
          `SELECT oi.product_name, SUM(oi.quantity) as qty_sold, SUM(oi.subtotal) as revenue
           FROM order_items oi
           JOIN orders o ON o.id=oi.order_id
           WHERE o.store_id=$1 AND o.status NOT IN ('cancelled','refunded')
           GROUP BY oi.product_name ORDER BY qty_sold DESC LIMIT 5`,
          [store_id]
        ),
      ]);

      const totalResult = await pool.query(
        `SELECT COUNT(*) as total_orders, COALESCE(SUM(total),0) as total_revenue,
                COALESCE(AVG(total),0) as avg_order_value
         FROM orders WHERE store_id=$1 AND status NOT IN ('cancelled','refunded')`,
        [store_id]
      );
      const stats = totalResult.rows[0];

      res.json({
        success: true,
        data: {
          summary: {
            total_orders: parseInt(stats.total_orders),
            total_revenue: parseFloat(stats.total_revenue),
            avg_order_value: parseFloat(stats.avg_order_value),
          },
          daily_sales: salesResult.rows,
          orders_by_status: statusResult.rows,
          top_products: topProductsResult.rows,
          period_days: days,
        },
      });
    } catch (error) { next(error); }
  },
};
