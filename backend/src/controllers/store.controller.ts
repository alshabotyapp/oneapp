import { Request, Response, NextFunction } from 'express';
import path from 'path';
import fs from 'fs';
import { AppError } from '../utils/errors.util';

// Load mock data
const mockStoresPath = path.join(__dirname, '../data/mock_stores.json');
const mockProductsPath = path.join(__dirname, '../data/mock_products.json');

function getMockStores() {
  return JSON.parse(fs.readFileSync(mockStoresPath, 'utf-8'));
}

function getMockProducts() {
  return JSON.parse(fs.readFileSync(mockProductsPath, 'utf-8'));
}

// Calculate distance between two coordinates (Haversine formula)
function calcDistance(lat1: number, lng1: number, lat2: number, lng2: number): number {
  const R = 6371;
  const dLat = ((lat2 - lat1) * Math.PI) / 180;
  const dLng = ((lng2 - lng1) * Math.PI) / 180;
  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos((lat1 * Math.PI) / 180) *
    Math.cos((lat2 * Math.PI) / 180) *
    Math.sin(dLng / 2) ** 2;
  return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

export const storeController = {
  // GET /api/v1/stores
  async getStores(req: Request, res: Response, next: NextFunction) {
    try {
      const {
        lat = '24.7136',
        lng = '46.6753',
        radius = '10',
        category,
        is_open,
        sort = 'distance',
        page = '1',
        limit = '20',
      } = req.query as Record<string, string>;

      let stores = getMockStores();
      const userLat = parseFloat(lat);
      const userLng = parseFloat(lng);
      const radiusKm = parseFloat(radius);

      // Calculate real distances from user location
      stores = stores.map((store: any) => ({
        ...store,
        distance_km: Math.round(calcDistance(userLat, userLng, store.latitude, store.longitude) * 10) / 10,
      }));

      // Filter by radius
      stores = stores.filter((s: any) => s.distance_km <= radiusKm);

      // Filter by category
      if (category) {
        stores = stores.filter((s: any) => s.category === category);
      }

      // Filter by open status
      if (is_open === 'true') {
        stores = stores.filter((s: any) => s.is_open === true);
      }

      // Sort
      if (sort === 'distance') {
        stores.sort((a: any, b: any) => a.distance_km - b.distance_km);
      } else if (sort === 'rating') {
        stores.sort((a: any, b: any) => b.average_rating - a.average_rating);
      }

      // Paginate
      const pageNum = parseInt(page);
      const limitNum = parseInt(limit);
      const total = stores.length;
      const paginated = stores.slice((pageNum - 1) * limitNum, pageNum * limitNum);

      res.json({
        success: true,
        data: {
          stores: paginated,
          meta: {
            total,
            page: pageNum,
            limit: limitNum,
            pages: Math.ceil(total / limitNum),
            user_location: { lat: userLat, lng: userLng },
            radius_km: radiusKm,
            data_source: 'mock', // 🔑 easy to switch to 'live' later
          },
        },
      });
    } catch (error) {
      next(error);
    }
  },

  // GET /api/v1/stores/:id
  async getStoreById(req: Request, res: Response, next: NextFunction) {
    try {
      const stores = getMockStores();
      const store = stores.find((s: any) => s.id === req.params.id || s.slug === req.params.id);

      if (!store) throw new AppError('Store not found', 404, 'STORE_NOT_FOUND');

      // Get store products
      const allProducts = getMockProducts();
      const products = allProducts.filter((p: any) => p.store_id === store.id);

      res.json({
        success: true,
        data: { ...store, products },
      });
    } catch (error) {
      next(error);
    }
  },

  // GET /api/v1/stores/:id/products
  async getStoreProducts(req: Request, res: Response, next: NextFunction) {
    try {
      const stores = getMockStores();
      const store = stores.find((s: any) => s.id === req.params.id || s.slug === req.params.id);
      if (!store) throw new AppError('Store not found', 404, 'STORE_NOT_FOUND');

      const allProducts = getMockProducts();
      const products = allProducts.filter((p: any) => p.store_id === store.id);

      res.json({ success: true, data: { products, store_id: store.id } });
    } catch (error) {
      next(error);
    }
  },

  // GET /api/v1/categories
  async getCategories(req: Request, res: Response, next: NextFunction) {
    try {
      const categories = [
        { id: 'grocery', name_ar: 'بقالة', name_en: 'Grocery', icon: '🛒' },
        { id: 'restaurant', name_ar: 'مطاعم', name_en: 'Restaurant', icon: '🍔' },
        { id: 'fashion', name_ar: 'أزياء', name_en: 'Fashion', icon: '👗' },
        { id: 'electronics', name_ar: 'إلكترونيات', name_en: 'Electronics', icon: '📱' },
        { id: 'beauty', name_ar: 'جمال', name_en: 'Beauty', icon: '💄' },
        { id: 'furniture', name_ar: 'أثاث', name_en: 'Furniture', icon: '🛋️' },
        { id: 'sports', name_ar: 'رياضة', name_en: 'Sports', icon: '⚽' },
        { id: 'books', name_ar: 'كتب', name_en: 'Books', icon: '📚' },
        { id: 'services', name_ar: 'خدمات', name_en: 'Services', icon: '🔧' },
        { id: 'other', name_ar: 'أخرى', name_en: 'Other', icon: '📦' },
      ];
      res.json({ success: true, data: categories });
    } catch (error) {
      next(error);
    }
  },

  // GET /api/v1/featured
  async getFeatured(req: Request, res: Response, next: NextFunction) {
    try {
      const stores = getMockStores();
      const featured = stores
        .filter((s: any) => s.subscription_plan === 'premium' && s.is_active)
        .slice(0, 4);
      res.json({ success: true, data: { featured_stores: featured } });
    } catch (error) {
      next(error);
    }
  },

  // GET /api/v1/search
  async search(req: Request, res: Response, next: NextFunction) {
    try {
      const { q = '', lat = '24.7136', lng = '46.6753' } = req.query as Record<string, string>;
      const query = q.toLowerCase();

      const stores = getMockStores();
      const products = getMockProducts();

      const matchedStores = stores.filter(
        (s: any) =>
          s.name_ar.includes(query) ||
          (s.name_en && s.name_en.toLowerCase().includes(query)) ||
          s.category.includes(query)
      );

      const matchedProducts = products.filter(
        (p: any) =>
          p.name_ar.includes(query) ||
          (p.name_en && p.name_en.toLowerCase().includes(query))
      );

      res.json({
        success: true,
        data: {
          stores: matchedStores,
          products: matchedProducts,
          query: q,
          data_source: 'mock',
        },
      });
    } catch (error) {
      next(error);
    }
  },
};
