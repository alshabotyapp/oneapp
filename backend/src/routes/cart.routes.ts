import { Router } from 'express';
import { body } from 'express-validator';
import { cartController } from '../controllers/cart.controller';
import { authenticate } from '../middleware/auth.middleware';
import { validateRequest } from '../middleware/validation.middleware';

const router = Router();

// All cart routes require authentication
router.use(authenticate);

router.get('/', cartController.getCart);

router.post('/items',
  [
    body('product_id').notEmpty().withMessage('product_id required'),
    body('quantity').optional().isInt({ min: 1 }),
    validateRequest,
  ],
  cartController.addItem
);

router.put('/items/:product_id',
  [
    body('quantity').isInt({ min: 1 }).withMessage('Quantity must be at least 1'),
    validateRequest,
  ],
  cartController.updateItem
);

router.delete('/items/:product_id', cartController.removeItem);
router.delete('/', cartController.clearCart);

export default router;
