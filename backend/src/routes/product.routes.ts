import { Router } from 'express';
import { body, query } from 'express-validator';
import { productController } from '../controllers/product.controller';
import { authenticate, requireRole } from '../middleware/auth.middleware';
import { validateRequest } from '../middleware/validation.middleware';

const router = Router();

// Public routes
router.get('/', productController.getProducts);
router.get('/featured', productController.getFeaturedProducts);
router.get('/:id', productController.getProductById);

// Merchant routes
router.post('/',
  authenticate, requireRole('merchant', 'admin'),
  [
    body('name_ar').trim().notEmpty().withMessage('Arabic name required'),
    body('price').isFloat({ min: 0 }).withMessage('Valid price required'),
    body('category').notEmpty().withMessage('Category required'),
    validateRequest,
  ],
  productController.createProduct
);

router.put('/:id',
  authenticate, requireRole('merchant', 'admin'),
  productController.updateProduct
);

router.put('/:id/stock',
  authenticate, requireRole('merchant', 'admin'),
  [
    body('quantity').isInt({ min: 0 }).withMessage('Valid quantity required'),
    body('operation').optional().isIn(['set', 'add', 'subtract']),
    validateRequest,
  ],
  productController.updateStock
);

router.delete('/:id',
  authenticate, requireRole('merchant', 'admin'),
  productController.deleteProduct
);

export default router;
