import express from 'express';
import helmet from 'helmet';
import cors from 'cors';
import rateLimit from 'express-rate-limit';
import path from 'path';
import { config } from './config/env';
import { logger } from './utils/logger';
import { testConnection } from './config/database';
import { errorHandler, notFoundHandler } from './middleware/error.middleware';
import apiRoutes from './routes/index';

const app = express();

app.use(helmet());
app.use(cors({ origin: config.cors.origin, credentials: true }));
app.use(rateLimit({
  windowMs: config.security.rateLimitWindowMs,
  max: config.security.rateLimitMax,
  message: { success: false, error: { code: 'RATE_LIMIT', message: 'Too many requests' } },
}));
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));
app.use('/uploads', express.static(path.join(__dirname, '../uploads')));
app.use(`/api/${config.app.apiVersion}`, apiRoutes);
app.get('/health', (req, res) => res.json({ status: 'ok', env: config.app.env, timestamp: new Date().toISOString() }));
app.use(notFoundHandler);
app.use(errorHandler);

async function start() {
  try {
    await testConnection();
    app.listen(config.app.port, () => {
      logger.info(`🚀 OneApp API running at http://localhost:${config.app.port}`);
      logger.info(`Environment: ${config.app.env}`);
      logger.info(`API base: /api/${config.app.apiVersion}`);
    });
  } catch (error) {
    logger.error('Failed to start server:', error);
    process.exit(1);
  }
}

start();
