import { Router } from 'express';
import { storeController } from '../controllers/store.controller';

const router = Router();

// Public routes
router.get('/', storeController.getStores);
router.get('/:id', storeController.getStoreById);
router.get('/:id/products', storeController.getStoreProducts);

export default router;
