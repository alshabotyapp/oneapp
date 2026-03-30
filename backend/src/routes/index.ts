import { Router } from 'express';
import authRoutes from './auth.routes';
import userRoutes from './user.routes';
import storeRoutes from './store.routes';
import productRoutes from './product.routes';
import orderRoutes from './order.routes';
import cartRoutes from './cart.routes';
import { storeController } from '../controllers/store.controller';
import { orderController } from '../controllers/order.controller';

const router = Router();

router.use('/auth', authRoutes);
router.use('/users', userRoutes);
router.use('/stores', storeRoutes);
router.use('/products', productRoutes);
router.use('/orders', orderRoutes);
router.use('/cart', cartRoutes);

// Discovery
router.get('/categories', storeController.getCategories);
router.get('/featured', storeController.getFeatured);
router.get('/search', storeController.search);

// Merchant: store orders & analytics
router.get('/stores/:store_id/orders', orderController.getStoreOrders);
router.get('/stores/:store_id/analytics', orderController.getStoreAnalytics);

export default router;
