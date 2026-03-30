import { Router } from 'express';
import { authenticate } from '../middleware/auth.middleware';
const router = Router();
router.get('/me', authenticate, (req, res) => res.json({ success: true, data: req.user }));
export default router;
