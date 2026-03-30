import { Router } from 'express';
import { body } from 'express-validator';
import { authController } from '../controllers/auth.controller';
import { validateRequest } from '../middleware/validation.middleware';

const router = Router();
router.post('/register', [
  body('email').isEmail().normalizeEmail(),
  body('password').isLength({ min: 8 }).withMessage('Password must be at least 8 characters'),
  body('full_name').trim().isLength({ min: 2, max: 255 }),
  body('role').optional().isIn(['customer', 'merchant']),
  validateRequest,
], authController.register);
router.post('/login', [body('email').isEmail(), body('password').notEmpty(), validateRequest], authController.login);
router.post('/refresh', [body('refresh_token').notEmpty(), validateRequest], authController.refreshToken);
router.post('/logout', authController.logout);
router.post('/forgot-password', [body('email').isEmail(), validateRequest], authController.forgotPassword);
router.post('/reset-password', [body('token').notEmpty(), body('password').isLength({ min: 8 }), validateRequest], authController.resetPassword);
export default router;
