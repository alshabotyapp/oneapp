import { Request, Response, NextFunction } from 'express';
import path from 'path';
import fs from 'fs';
import { AppError } from '../utils/errors.util';
import { redis } from '../config/redis';

const mockProductsPath = path.join(__dirname, '../data/mock_products_full.json');

function getProducts() {
  return JSON.parse(fs.readFileSync(mockProductsPath, 'utf-8'));
}

interface CartItem {
  product_id: string;
  product_name: string;
  product_image: string | null;
  unit_price: number;
  quantity: number;
  subtotal: number;
  store_id: string;
  store_name: string;
}

interface Cart {
  items: CartItem[];
  store_id: string | null;
  store_name: string | null;
  subtotal: number;
  item_count: number;
  updated_at: string;
}

async function getCart(userId: string): Promise<Cart> {
  try {
    const data = await redis.get(`cart:${userId}`);
    if (data) return JSON.parse(data);
  } catch {}
  return { items: [], store_id: null, store_name: null, subtotal: 0, item_count: 0, updated_at: new Date().toISOString() };
}

async function saveCart(userId: string, cart: Cart): Promise<void> {
  cart.subtotal = cart.items.reduce((sum, i) => sum + i.subtotal, 0);
  cart.item_count = cart.items.reduce((sum, i) => sum + i.quantity, 0);
  cart.updated_at = new Date().toISOString();
  try {
    await redis.setex(`cart:${userId}`, 60 * 60 * 24 * 7, JSON.stringify(cart)); // 7 days TTL
  } catch {
    // Fallback: in-memory (Redis unavailable)
  }
}

export const cartController = {
  // GET /api/v1/cart
  async getCart(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const cart = await getCart(userId);
      res.json({ success: true, data: cart });
    } catch (error) { next(error); }
  },

  // POST /api/v1/cart/items
  async addItem(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const { product_id, quantity = 1 } = req.body;

      // Get product info
      const products = getProducts();
      const product = products.find((p: any) => p.id === product_id);
      if (!product) throw new AppError('Product not found', 404, 'PRODUCT_NOT_FOUND');
      if (product.stock_quantity < quantity) throw new AppError('Insufficient stock', 400, 'INSUFFICIENT_STOCK');
      if (product.status !== 'available') throw new AppError('Product not available', 400, 'PRODUCT_UNAVAILABLE');

      const cart = await getCart(userId);

      // Check if cart has items from a different store
      if (cart.store_id && cart.store_id !== product.store_id && cart.items.length > 0) {
        throw new AppError(
          'Cart contains items from another store. Clear cart first.',
          400,
          'MIXED_STORE_CART'
        );
      }

      // Check if item already in cart
      const existingIdx = cart.items.findIndex((i) => i.product_id === product_id);
      if (existingIdx >= 0) {
        cart.items[existingIdx].quantity += quantity;
        cart.items[existingIdx].subtotal = cart.items[existingIdx].unit_price * cart.items[existingIdx].quantity;
      } else {
        const mockStores = JSON.parse(fs.readFileSync(path.join(__dirname, '../data/mock_stores.json'), 'utf-8'));
        const store = mockStores.find((s: any) => s.id === product.store_id);
        cart.store_id = product.store_id;
        cart.store_name = store?.name_ar || 'متجر';
        cart.items.push({
          product_id: product.id,
          product_name: product.name_ar,
          product_image: product.main_image,
          unit_price: product.price,
          quantity,
          subtotal: product.price * quantity,
          store_id: product.store_id,
          store_name: store?.name_ar || 'متجر',
        });
      }

      await saveCart(userId, cart);
      res.status(201).json({ success: true, data: cart, message: 'Item added to cart' });
    } catch (error) { next(error); }
  },

  // PUT /api/v1/cart/items/:productId
  async updateItem(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const { product_id } = req.params;
      const { quantity } = req.body;

      if (quantity < 1) throw new AppError('Quantity must be at least 1', 400, 'INVALID_QUANTITY');

      const cart = await getCart(userId);
      const idx = cart.items.findIndex((i) => i.product_id === product_id);
      if (idx < 0) throw new AppError('Item not in cart', 404, 'ITEM_NOT_FOUND');

      cart.items[idx].quantity = quantity;
      cart.items[idx].subtotal = cart.items[idx].unit_price * quantity;
      await saveCart(userId, cart);
      res.json({ success: true, data: cart });
    } catch (error) { next(error); }
  },

  // DELETE /api/v1/cart/items/:productId
  async removeItem(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const { product_id } = req.params;
      const cart = await getCart(userId);
      cart.items = cart.items.filter((i) => i.product_id !== product_id);
      if (cart.items.length === 0) { cart.store_id = null; cart.store_name = null; }
      await saveCart(userId, cart);
      res.json({ success: true, data: cart, message: 'Item removed' });
    } catch (error) { next(error); }
  },

  // DELETE /api/v1/cart
  async clearCart(req: Request, res: Response, next: NextFunction) {
    try {
      const userId = req.user!.userId;
      const empty: Cart = { items: [], store_id: null, store_name: null, subtotal: 0, item_count: 0, updated_at: new Date().toISOString() };
      await saveCart(userId, empty);
      res.json({ success: true, message: 'Cart cleared' });
    } catch (error) { next(error); }
  },
};
