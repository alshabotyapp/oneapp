import { Request, Response, NextFunction } from 'express';
import { authService } from '../services/auth.service';

export const authController = {
  async register(req: Request, res: Response, next: NextFunction) {
    try {
      const { email, password, full_name, role } = req.body;
      const result = await authService.register({ email, password, full_name, role: role || 'customer' });
      res.status(201).json({ success: true, data: result, message: 'Registration successful. Check your email for verification.' });
    } catch (error) { next(error); }
  },
  async login(req: Request, res: Response, next: NextFunction) {
    try {
      const result = await authService.login(req.body.email, req.body.password);
      res.json({ success: true, data: result });
    } catch (error) { next(error); }
  },
  async refreshToken(req: Request, res: Response, next: NextFunction) {
    try {
      const result = await authService.refreshAccessToken(req.body.refresh_token);
      res.json({ success: true, data: result });
    } catch (error) { next(error); }
  },
  async logout(req: Request, res: Response, next: NextFunction) {
    try {
      await authService.logout(req.body.refresh_token);
      res.json({ success: true, message: 'Logged out successfully' });
    } catch (error) { next(error); }
  },
  async forgotPassword(req: Request, res: Response, next: NextFunction) {
    try {
      await authService.forgotPassword(req.body.email);
      res.json({ success: true, message: 'If this email exists, a reset link has been sent.' });
    } catch (error) { next(error); }
  },
  async resetPassword(req: Request, res: Response, next: NextFunction) {
    try {
      await authService.resetPassword(req.body.token, req.body.password);
      res.json({ success: true, message: 'Password reset successfully' });
    } catch (error) { next(error); }
  },
};
