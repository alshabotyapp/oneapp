import { Router } from 'express';
import { body } from 'express-validator';
import { orderController } from '../controllers/order.controller';
import { authenticate, requireRole } from '../middleware/auth.middleware';
import { validateRequest } from '../middleware/validation.middleware';

const router = Router();

// Customer routes
router.post('/',
  authenticate,
  [
    body('items').isArray({ min: 1 }).withMessage('Items array required'),
    body('items.*.product_id').notEmpty(),
    body('items.*.quantity').isInt({ min: 1 }),
    body('delivery_address').isObject(),
    body('delivery_address.full_address').notEmpty(),
    body('delivery_address.city').notEmpty(),
    body('payment_method').isIn(['cash', 'card', 'wallet', 'apple_pay', 'google_pay']),
    body('customer_name').trim().notEmpty(),
    body('customer_phone').trim().notEmpty(),
    validateRequest,
  ],
  orderController.createOrder
);

router.get('/', authenticate, orderController.getMyOrders);
router.get('/:id', authenticate, orderController.getOrderById);
router.put('/:id/cancel', authenticate, orderController.cancelOrder);

// Merchant routes
router.put('/:id/status',
  authenticate, requireRole('merchant', 'admin'),
  [
    body('status').isIn(['confirmed','preparing','ready','out_for_delivery','delivered','cancelled']),
    validateRequest,
  ],
  orderController.updateStatus
);

export default router;
