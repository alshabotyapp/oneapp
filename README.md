# OneApp 🛍️

> **Local e-commerce platform with map-based discovery**  
> Zero commission — merchants pay a flat monthly subscription.

[![Version](https://img.shields.io/badge/version-MVP_Alpha-blue)](https://github.com/alshabotyapp/oneapp/releases/tag/MVP_Alpha)
[![Flutter](https://img.shields.io/badge/Flutter-3.24+-blue?logo=flutter)](https://flutter.dev)
[![Node.js](https://img.shields.io/badge/Node.js-20.x-green?logo=nodedotjs)](https://nodejs.org)
[![PostgreSQL](https://img.shields.io/badge/PostgreSQL-16+PostGIS-blue?logo=postgresql)](https://postgis.net)

---

## 🎯 Overview

OneApp connects local retailers with nearby customers through a **map-based discovery system**. Customers browse stores by location, shop products, and track orders. Merchants manage their store, products, and orders through a dedicated dashboard.

## ✨ Key Features

- 🗺️ **Map-based store discovery** — find stores near you with real distance
- 🛒 **Full e-commerce flow** — browse, cart, checkout, track orders
- 🏪 **Merchant dashboard** — products, orders, analytics, store settings
- 💰 **Zero commission** — flat subscription model, no per-transaction fees
- 🌍 **Bilingual** — Arabic (RTL primary) + English
- 📱 **Mobile-first** — Flutter app for Android & iOS

---

## 🏗️ Tech Stack

| Layer | Technology |
|---|---|
| **Mobile** | Flutter 3.24+ / Dart 3.5+ / Riverpod / go_router |
| **Backend** | Node.js 20 / Express.js / TypeScript |
| **Database** | PostgreSQL 16 + PostGIS (geospatial) |
| **Cache** | Redis 7 |
| **Auth** | JWT (access 15min + refresh 30d) / bcrypt |
| **Infrastructure** | Docker Compose |

---

## 🚀 Quick Start

### Prerequisites
- Docker & Docker Compose
- Node.js 20+
- Flutter 3.24+ (for mobile)

### 1. Start Infrastructure

```bash
git clone https://github.com/alshabotyapp/oneapp.git
cd oneapp
docker-compose up -d
```

### 2. Start Backend

```bash
cd backend
cp .env.example .env.local
# Edit .env.local with your values
npm install
npm run dev
```

### 3. Run Flutter App

```bash
cd mobile
flutter pub get
flutter run
```

### Access Points

| Service | URL |
|---|---|
| API | http://localhost:3000 |
| Health Check | http://localhost:3000/health |
| pgAdmin | http://localhost:5050 |
| Redis Commander | http://localhost:8081 |

---

## 📱 App Screenshots

> Customer App: Home → Map → Store → Cart → Checkout → Order Tracking  
> Merchant App: Dashboard → Products → Orders → Analytics → Settings

---

## 🔌 API Endpoints

### Auth
```
POST /api/v1/auth/register
POST /api/v1/auth/login
POST /api/v1/auth/refresh
POST /api/v1/auth/logout
POST /api/v1/auth/forgot-password
POST /api/v1/auth/reset-password
```

### Stores (Geospatial)
```
GET /api/v1/stores?lat=24.7136&lng=46.6753&radius=10
GET /api/v1/stores/:id
GET /api/v1/stores/:id/products
```

### Products
```
GET /api/v1/products
GET /api/v1/products/:id
GET /api/v1/products/featured
```

### Cart (Requires Auth)
```
GET    /api/v1/cart
POST   /api/v1/cart/items
PUT    /api/v1/cart/items/:productId
DELETE /api/v1/cart/items/:productId
DELETE /api/v1/cart
```

### Orders (Requires Auth)
```
POST /api/v1/orders
GET  /api/v1/orders
GET  /api/v1/orders/:id
PUT  /api/v1/orders/:id/cancel
PUT  /api/v1/orders/:id/status  [merchant]
```

### Discovery
```
GET /api/v1/search?q=...
GET /api/v1/categories
GET /api/v1/featured
```

---

## 🔐 Security

- JWT authentication with short-lived access tokens
- bcrypt password hashing (10 rounds)
- Parameterized SQL queries (no injection)
- Helmet.js security headers
- CORS configured per environment
- Rate limiting on all endpoints
- Role-based access control (customer / merchant / admin)
- Flutter Secure Storage for token persistence

---

## 📁 Project Structure

```
oneapp/
├── backend/              # Node.js/TypeScript API
│   ├── src/
│   │   ├── config/       # DB, Redis, env
│   │   ├── controllers/  # Route handlers
│   │   ├── services/     # Business logic
│   │   ├── middleware/   # Auth, validation, errors
│   │   ├── routes/       # Express routers
│   │   ├── models/       # Type definitions
│   │   ├── utils/        # JWT, hash, logger
│   │   ├── data/         # Mock data (JSON)
│   │   └── migrations/   # SQL schema files
│   └── ...
├── mobile/               # Flutter app
│   └── lib/
│       ├── app/          # Theme, routes, constants
│       ├── core/         # Models, API client
│       ├── features/     # Feature modules
│       │   ├── auth/     # Login, Register
│       │   ├── home/     # Store discovery
│       │   ├── store/    # Store details
│       │   ├── cart/     # Shopping cart
│       │   ├── checkout/ # Order placement
│       │   ├── orders/   # Order tracking
│       │   ├── profile/  # User profile
│       │   └── merchant/ # Merchant dashboard
│       └── shared/       # Providers, widgets
└── docker-compose.yml
```

---

## 🗺️ Roadmap

- [x] Authentication system
- [x] Geospatial store discovery
- [x] Product catalog
- [x] Shopping cart (Redis)
- [x] Order management
- [x] Merchant dashboard
- [x] Analytics
- [ ] Google Maps real integration
- [ ] Push notifications (Firebase)
- [ ] Image upload (S3)
- [ ] Payment gateway
- [ ] Production deployment

---

## 📄 License

MIT © [alshabotyapp](https://github.com/alshabotyapp)
