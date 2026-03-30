import jwt from 'jsonwebtoken';
import { config } from '../config/env';
import { AppError } from './errors.util';

export function generateAccessToken(payload: { userId: string; role: string }): string {
  return (jwt as any).sign(payload, config.jwt.accessSecret, { expiresIn: config.jwt.accessExpiry });
}

export function generateRefreshToken(payload: { userId: string }): string {
  return (jwt as any).sign(payload, config.jwt.refreshSecret, { expiresIn: config.jwt.refreshExpiry });
}

export function verifyToken(token: string, type: 'access' | 'refresh'): any {
  try {
    const secret = type === 'access' ? config.jwt.accessSecret : config.jwt.refreshSecret;
    return jwt.verify(token, secret);
  } catch {
    throw new AppError('Invalid or expired token', 401, 'INVALID_TOKEN');
  }
}
