import { Request, Response, NextFunction } from 'express';
import path from 'path';
import fs from 'fs';
import { AppError } from '../utils/errors.util';

const mockProductsPath = path.join(__dirname, '../data/mock_products_full.json');
const mockStoresPath = path.join(__dirname, '../data/mock_stores.json');

function getProducts() {
  return JSON.parse(fs.readFileSync(mockProductsPath, 'utf-8'));
}
function getStores() {
  return JSON.parse(fs.readFileSync(mockStoresPath, 'utf-8'));
}

export const productController = {
  // GET /api/v1/products
  async getProducts(req: Request, res: Response, next: NextFunction) {
    try {
      const {
        store_id,
        category,
        search,
        min_price,
        max_price,
        is_featured,
        sort = 'sales',
        page = '1',
        limit = '20',
      } = req.query as Record<string, string>;

      let products = getProducts();

      // Filters
      if (store_id) products = products.filter((p: any) => p.store_id === store_id);
      if (category) products = products.filter((p: any) => p.category === category);
      if (is_featured === 'true') products = products.filter((p: any) => p.is_featured);
      if (min_price) products = products.filter((p: any) => p.price >= parseFloat(min_price));
      if (max_price) products = products.filter((p: any) => p.price <= parseFloat(max_price));
      if (search) {
        const q = search.toLowerCase();
        products = products.filter((p: any) =>
          p.name_ar.includes(search) ||
          (p.name_en && p.name_en.toLowerCase().includes(q)) ||
          p.category.includes(q)
        );
      }

      // Only active products
      products = products.filter((p: any) => p.is_active && p.status === 'available');

      // Sort
      if (sort === 'price_asc') products.sort((a: any, b: any) => a.price - b.price);
      else if (sort === 'price_desc') products.sort((a: any, b: any) => b.price - a.price);
      else if (sort === 'rating') products.sort((a: any, b: any) => b.average_rating - a.average_rating);
      else if (sort === 'newest') products.sort((a: any, b: any) => b.id.localeCompare(a.id));
      else products.sort((a: any, b: any) => b.sales - a.sales); // default: bestsellers

      // Enrich with store info
      const stores = getStores();
      products = products.map((p: any) => {
        const store = stores.find((s: any) => s.id === p.store_id);
        return { ...p, store: store ? { id: store.id, name_ar: store.name_ar, logo_url: store.logo_url } : null };
      });

      // Paginate
      const pageNum = parseInt(page);
      const limitNum = parseInt(limit);
      const total = products.length;
      const paginated = products.slice((pageNum - 1) * limitNum, pageNum * limitNum);

      res.json({
        success: true,
        data: {
          products: paginated,
          meta: { total, page: pageNum, limit: limitNum, pages: Math.ceil(total / limitNum) },
        },
      });
    } catch (error) { next(error); }
  },

  // GET /api/v1/products/:id
  async getProductById(req: Request, res: Response, next: NextFunction) {
    try {
      const products = getProducts();
      const product = products.find((p: any) => p.id === req.params.id || p.slug === req.params.id);
      if (!product) throw new AppError('Product not found', 404, 'PRODUCT_NOT_FOUND');

      // Enrich with store
      const stores = getStores();
      const store = stores.find((s: any) => s.id === product.store_id);

      // Related products (same category, different product)
      const related = products
        .filter((p: any) => p.category === product.category && p.id !== product.id && p.is_active)
        .slice(0, 4);

      res.json({ success: true, data: { ...product, store, related_products: related } });
    } catch (error) { next(error); }
  },

  // GET /api/v1/products/featured
  async getFeaturedProducts(req: Request, res: Response, next: NextFunction) {
    try {
      const products = getProducts();
      const featured = products.filter((p: any) => p.is_featured && p.is_active).slice(0, 8);
      res.json({ success: true, data: { products: featured } });
    } catch (error) { next(error); }
  },

  // --- MERCHANT ROUTES ---
  // POST /api/v1/products (merchant)
  async createProduct(req: Request, res: Response, next: NextFunction) {
    try {
      const { name_ar, name_en, price, category, description_ar, stock_quantity } = req.body;
      const newProduct = {
        id: `prod-${Date.now()}`,
        store_id: req.body.store_id || 'store-001',
        name_ar, name_en, price, category, description_ar,
        stock_quantity: stock_quantity || 0,
        slug: (name_en || name_ar).toLowerCase().replace(/\s+/g, '-'),
        images: [], main_image: null, is_active: true,
        is_featured: false, status: 'available',
        average_rating: 0, total_reviews: 0, sales: 0,
        created_at: new Date().toISOString(),
      };
      // In mock mode: just return the new product (not saved to disk)
      res.status(201).json({ success: true, data: newProduct, message: 'Product created (mock mode)' });
    } catch (error) { next(error); }
  },

  // PUT /api/v1/products/:id (merchant)
  async updateProduct(req: Request, res: Response, next: NextFunction) {
    try {
      const products = getProducts();
      const product = products.find((p: any) => p.id === req.params.id);
      if (!product) throw new AppError('Product not found', 404, 'PRODUCT_NOT_FOUND');
      const updated = { ...product, ...req.body, id: product.id, updated_at: new Date().toISOString() };
      res.json({ success: true, data: updated, message: 'Product updated (mock mode)' });
    } catch (error) { next(error); }
  },

  // PUT /api/v1/products/:id/stock
  async updateStock(req: Request, res: Response, next: NextFunction) {
    try {
      const { quantity, operation = 'set' } = req.body; // set | add | subtract
      const products = getProducts();
      const product = products.find((p: any) => p.id === req.params.id);
      if (!product) throw new AppError('Product not found', 404, 'PRODUCT_NOT_FOUND');

      let newQty = product.stock_quantity;
      if (operation === 'add') newQty += quantity;
      else if (operation === 'subtract') newQty = Math.max(0, newQty - quantity);
      else newQty = quantity;

      res.json({
        success: true,
        data: { product_id: req.params.id, old_quantity: product.stock_quantity, new_quantity: newQty },
      });
    } catch (error) { next(error); }
  },

  // DELETE /api/v1/products/:id
  async deleteProduct(req: Request, res: Response, next: NextFunction) {
    try {
      const products = getProducts();
      const product = products.find((p: any) => p.id === req.params.id);
      if (!product) throw new AppError('Product not found', 404, 'PRODUCT_NOT_FOUND');
      res.json({ success: true, message: 'Product deleted (mock mode)' });
    } catch (error) { next(error); }
  },
};
