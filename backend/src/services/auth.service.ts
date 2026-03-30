import { pool } from '../config/database';
import { hashPassword, comparePassword } from '../utils/hash.util';
import { generateAccessToken, generateRefreshToken, verifyToken } from '../utils/jwt.util';
import { AppError } from '../utils/errors.util';
import { getEmailService } from './email.service';
import crypto from 'crypto';

const emailService = getEmailService();

export const authService = {
  async register(data: { email: string; password: string; full_name: string; role: 'customer' | 'merchant' }) {
    const existing = await pool.query('SELECT id FROM users WHERE email = $1', [data.email]);
    if (existing.rows.length > 0) throw new AppError('Email already registered', 400, 'EMAIL_EXISTS');

    const password_hash = await hashPassword(data.password);
    const email_verification_token = crypto.randomBytes(32).toString('hex');

    const result = await pool.query(
      `INSERT INTO users (email, password_hash, full_name, role, email_verification_token)
       VALUES ($1, $2, $3, $4, $5) RETURNING id, email, full_name, role, created_at`,
      [data.email, password_hash, data.full_name, data.role, email_verification_token]
    );
    const user = result.rows[0];
    await emailService.sendVerificationEmail(data.email, email_verification_token);

    return {
      user: { id: user.id, email: user.email, full_name: user.full_name, role: user.role },
      access_token: generateAccessToken({ userId: user.id, role: user.role }),
      refresh_token: generateRefreshToken({ userId: user.id }),
    };
  },

  async login(email: string, password: string) {
    const result = await pool.query('SELECT * FROM users WHERE email = $1', [email]);
    if (result.rows.length === 0) throw new AppError('Invalid credentials', 401, 'INVALID_CREDENTIALS');
    const user = result.rows[0];
    if (!user.is_active) throw new AppError('Account is deactivated', 403, 'ACCOUNT_DEACTIVATED');
    if (!await comparePassword(password, user.password_hash)) throw new AppError('Invalid credentials', 401, 'INVALID_CREDENTIALS');
    await pool.query('UPDATE users SET last_login = NOW() WHERE id = $1', [user.id]);
    return {
      user: { id: user.id, email: user.email, full_name: user.full_name, role: user.role, email_verified: user.email_verified },
      access_token: generateAccessToken({ userId: user.id, role: user.role }),
      refresh_token: generateRefreshToken({ userId: user.id }),
    };
  },

  async refreshAccessToken(refreshToken: string) {
    const decoded = verifyToken(refreshToken, 'refresh');
    const result = await pool.query('SELECT id, role FROM users WHERE id = $1 AND is_active = true', [decoded.userId]);
    if (result.rows.length === 0) throw new AppError('User not found', 404, 'USER_NOT_FOUND');
    const user = result.rows[0];
    return { access_token: generateAccessToken({ userId: user.id, role: user.role }) };
  },

  async logout(_refreshToken: string) {
    // TODO: Add token to Redis blacklist in production
    return true;
  },

  async forgotPassword(email: string) {
    const result = await pool.query('SELECT id FROM users WHERE email = $1', [email]);
    if (result.rows.length === 0) return;
    const token = crypto.randomBytes(32).toString('hex');
    const expires = new Date(Date.now() + 3600000);
    await pool.query('UPDATE users SET password_reset_token = $1, password_reset_expires = $2 WHERE email = $3', [token, expires, email]);
    await emailService.sendPasswordResetEmail(email, token);
  },

  async resetPassword(token: string, newPassword: string) {
    const result = await pool.query(
      'SELECT id FROM users WHERE password_reset_token = $1 AND password_reset_expires > NOW()', [token]
    );
    if (result.rows.length === 0) throw new AppError('Invalid or expired reset token', 400, 'INVALID_TOKEN');
    const password_hash = await hashPassword(newPassword);
    await pool.query(
      'UPDATE users SET password_hash = $1, password_reset_token = NULL, password_reset_expires = NULL WHERE id = $2',
      [password_hash, result.rows[0].id]
    );
  },
};
