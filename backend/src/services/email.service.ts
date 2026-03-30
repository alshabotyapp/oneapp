import { config } from '../config/env';
import nodemailer from 'nodemailer';
import { logger } from '../utils/logger';

export interface EmailService {
  sendVerificationEmail(email: string, token: string): Promise<void>;
  sendPasswordResetEmail(email: string, token: string): Promise<void>;
  sendOrderConfirmation(email: string, orderNumber: string): Promise<void>;
}

class MockEmailService implements EmailService {
  async sendVerificationEmail(email: string, token: string) {
    logger.info(`[MOCK EMAIL] Verification → ${email}`);
    logger.info(`[MOCK EMAIL] Link: ${config.frontendUrl}/verify-email?token=${token}`);
  }
  async sendPasswordResetEmail(email: string, token: string) {
    logger.info(`[MOCK EMAIL] Password Reset → ${email}`);
    logger.info(`[MOCK EMAIL] Link: ${config.frontendUrl}/reset-password?token=${token}`);
  }
  async sendOrderConfirmation(email: string, orderNumber: string) {
    logger.info(`[MOCK EMAIL] Order Confirmation → ${email}: ${orderNumber}`);
  }
}

class RealEmailService implements EmailService {
  private transporter: nodemailer.Transporter;
  constructor() {
    this.transporter = nodemailer.createTransport({
      host: config.email.smtpHost, port: config.email.smtpPort,
      auth: { user: config.email.smtpUser, pass: config.email.smtpPassword },
    });
  }
  async sendVerificationEmail(email: string, token: string) {
    await this.transporter.sendMail({
      from: config.email.from, to: email,
      subject: 'Verify your email - OneApp',
      html: `<p>Click <a href="${config.frontendUrl}/verify-email?token=${token}">here</a> to verify your email.</p>`,
    });
  }
  async sendPasswordResetEmail(email: string, token: string) {
    await this.transporter.sendMail({
      from: config.email.from, to: email,
      subject: 'Reset your password - OneApp',
      html: `<p>Click <a href="${config.frontendUrl}/reset-password?token=${token}">here</a> to reset your password. Link expires in 1 hour.</p>`,
    });
  }
  async sendOrderConfirmation(email: string, orderNumber: string) {
    await this.transporter.sendMail({
      from: config.email.from, to: email,
      subject: `Order Confirmed: ${orderNumber}`,
      html: `<p>Your order <strong>${orderNumber}</strong> has been confirmed!</p>`,
    });
  }
}

export function getEmailService(): EmailService {
  return config.email.provider === 'real' ? new RealEmailService() : new MockEmailService();
}
