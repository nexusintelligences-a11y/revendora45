# UP Vendas Clone

### Overview
This project is a clone of UP Vendas, a fintech platform for direct sales management. It automates payment splitting and multi-level commission distribution for resellers. The platform offers financial management, branding customization, and order tracking, supporting a multi-tenant architecture with hierarchical levels for administration, company management, reseller operations, and end-customer interactions. The business vision is to provide a comprehensive, scalable solution for direct sales, enhancing market potential through robust features and a user-friendly experience.

### User Preferences
I prefer clear and concise explanations. When making changes, please outline the proposed modifications and their impact before proceeding. I value iterative development and detailed explanations for complex features. Do not make changes to files related to `changelogs`, `update logs`, or `date-wise entries`.

### System Architecture
The system utilizes a modern web stack with a multi-tenant architecture supporting four hierarchical levels: Platform (Admin Master), Company/Brand, Reseller/Consultant, and End Customer, ensuring segregated data and customizable experiences.

-   **Frontend**: React, TypeScript, and Vite, with UI components styled using `shadcn-ui` and Tailwind CSS. React Query manages data fetching.
-   **Backend**: Supabase, leveraging PostgreSQL for the database and Edge Functions for serverless logic.
-   **UI/UX**: Provides dynamic branding capabilities (accent color, palette, logos with automatic color extraction) with real-time synchronization via Supabase Realtime subscriptions. Includes comprehensive admin and reseller dashboards for product management, sales tracking, and financial oversight.
-   **Technical Implementations**:
    -   Automated multi-level commission calculation and distribution with dynamic tiers.
    -   Payment link generation for resellers with customizable product sharing.
    -   Financial management, including withdrawal processing with D+1 (PIX), D+30 (Card), and D+0 (Cash) rules.
    -   Real-time stock updates, order tracking, and a Point of Sale (POS) system supporting PIX, Card, and Cash payments.
    -   Store builder interface for resellers with drag-and-drop customization and product filtering.
    -   Smart inventory management with best-selling product tracking, configurable low stock thresholds, real-time alerts (toast notifications and notification bell), and an inventory forecasting system based on sales data.
    -   Reseller analytics dashboard showing monthly sales volume, reseller profit, and company profit breakdown per reseller with expandable monthly history.
    -   Reseller profile personalization, allowing photo uploads, social media links, and bios.
    -   System for detecting significant drops (30% or more) in reseller sales compared to their average, generating alerts for administrators.
    -   Product request system allowing resellers to request products from company stock.
    -   Public-facing pages for products, checkout, storefronts, order success, and order tracking.

### Gamification System (Duolingo-Style Redesign)
The platform includes a complete gamification and ranking system to engage resellers, redesigned with a Duolingo-inspired interface:

-   **XP and Levels**: Resellers earn XP from sales. Level 1 starts at 0 XP, subsequent levels use formula: `floor(100 * level^1.5)`
-   **Streaks**: Consecutive days with sales are tracked with bonus XP for milestones (3, 7, 14, 30, 60, 100 days)
-   **Progressive Achievements**: All 43 badges visible with progress bars showing current/target values
    -   **Vendas (9 tiers)**: 1→5→10→25→50→100→250→500→1000 sales
    -   **Sequência (6 tiers)**: 3→7→14→30→60→100 consecutive days
    -   **Clientes (5 tiers)**: 1→10→25→50→100 customers
    -   **Colares (5 tiers)**: 1→10→25→50→100 necklaces sold
    -   **Brincos (5 tiers)**: 1→10→25→50→100 earrings sold
    -   **Anéis (5 tiers)**: 1→10→25→50→100 rings sold
    -   **Pulseiras (5 tiers)**: 1→10→25→50→100 bracelets sold
    -   **Ranking (3 tiers)**: Top 10 → Top 3 → Champion weekly
-   **Rarities**: Common, Rare, Epic, Legendary with visual indicators
-   **Leagues**: 7-tier league system (Bronze, Prata, Ouro, Platina, Diamante, Mestre, Lenda)
-   **Challenges**: Daily, weekly, and monthly challenges with XP rewards

**Key Components:**
-   `useAchievements.ts`: Hook calculating real-time progress for each badge
-   `AchievementCard.tsx`: Duolingo-style card with progress bar and tier indicators
-   `DuolingoStyleAchievements.tsx`: Grouped achievements display by category

**Demo Mode:**
When Supabase credentials are not configured, the system displays demo data (8 sales, 5 customers, 4-day streak) to showcase the interface.

**Pages:**
-   `/reseller/gamification`: Reseller view with XP progress, streak, league, achievements with progress bars
-   `/admin/gamification`: Admin management with overview stats, configuration, CRUD for badges/challenges/rewards

**Database Setup Required:**
Run the SQL migration script `SETUP_GAMIFICATION_SYSTEM.sql` in Supabase SQL Editor to create the gamification tables.

### External Dependencies
-   **Supabase**: PostgreSQL database, Edge Functions, and Storage for file uploads.
-   **Stripe**: Payment processing and automated payment splitting.
-   **shadcn-ui**: Component library for UI development.
-   **React Query**: Data fetching, caching, and state management.
-   **Vite**: Build tool and development server.
-   **npm**: Package manager.

### Replit Environment Setup

**Project Structure:**
- **Frontend**: React + Vite running on port 5000 (0.0.0.0)
- **Backend**: Express API server running on port 3001 (localhost)
- Both run concurrently via `npm run dev` command

**Workflow Configuration:**
- Single "Frontend" workflow runs both frontend and backend via concurrently
- Frontend accessible via webview on port 5000
- Backend API proxied from frontend at `/api/*` to `localhost:3001`

**Required Environment Variables:**
The following environment variables need to be configured:

1. **Supabase** (Required for database access):
   - `VITE_SUPABASE_URL` - Your Supabase project URL
   - `VITE_SUPABASE_PUBLISHABLE_KEY` - Your Supabase anon/public key

2. **Stripe** (Required for payment processing):
   - `VITE_STRIPE_PUBLISHABLE_KEY` - Stripe publishable key (frontend)
   - `STRIPE_SECRET_KEY` - Stripe secret key (backend)
   - `STRIPE_WEBHOOK_SECRET` - Stripe webhook secret for payment confirmation

**Setup Instructions:**
1. Install dependencies: `npm install`
2. Configure environment variables in Replit Secrets
3. Run the development server: `npm run dev`
4. Access the application through the Webview

**Database Setup:**
Run the SQL migration scripts in your Supabase SQL Editor:
- `SETUP_SUPABASE_COMPLETO.sql` - Main database schema
- `SETUP_GAMIFICATION_SYSTEM.sql` - Gamification features
- Other `SETUP_*.sql` files as needed for specific features

**Development:**
- Vite config already set to allow all hosts (required for Replit proxy)
- Hot module replacement (HMR) enabled
- Backend serves payment API and Stripe webhook endpoints

### Testing Results (November 28, 2025)

**All Features Working:**

**Admin Panel (8 pages tested):**
- Dashboard - Stats overview with cards (Total Produtos, Pedidos, Revendedores, Faturamento)
- Products - Product listing with low stock alerts ("Estoque baixo!")
- Orders - Order management (table created, ready for orders)
- Resellers - 4 resellers with sales data (R$ 299.90 total, R$ 209.93 lucro revendedoras)
- Commissions - Commission history (table created, ready for data)
- Commission Config - Dynamic commission tiers (Iniciante, Bronze, Prata, Ouro)
- Product Requests - Product request management
- Gamification - 23 badges, 12 challenges configured
- Branding - Real-time color/logo customization with live preview

**Reseller Panel (6 pages tested):**
- Dashboard - Stats (4 revendedores, 4 produtos) with dynamic branding
- Sales - 3 sales (R$ 209.93 received, R$ 839.86 pending)
- Financial - Balance, withdrawals (R$ 50.00 processing), bank accounts
- Store - 4 products, store configuration with categories
- Team - 4 resellers with hierarchy levels (Ouro, Platina)
- Gamification - XP progress, streaks, leagues, challenges

**Public Pages:**
- Landing page - Role selection (Admin/Revendedor)
- Demo page - Integration testing for branding synchronization

**Technical Verifications:**
- Supabase Realtime subscriptions: Working
- Dynamic branding: Working (colors, logo)
- Commission config: Working with 4 tiers
- Low stock alerts: Working

**Database Setup Complete:**
All required tables created via `SETUP_MISSING_TABLES.sql`:
- `orders` - Order management
- `order_items` - Order line items
- `commission_splits` - Commission distribution
- `customers` - Customer data

### Recent Changes (November 29, 2025)

**WhatsApp Chat System Enhancement (November 29, 2025):**
- Created Evolution API configuration page in admin settings with QR code flow
- Updated Settings page with tabs for WhatsApp/Evolution API and General settings
- Fixed useChat hook to properly scope reseller IDs using localStorage pattern
- Added reseller name/phone lookup for chat thread creation
- Tested chat message sending via API - all messages stored successfully
- Verified Supabase Realtime subscriptions for chat messages

**Replit GitHub Import Setup Completed (November 29, 2025):**
- Fresh GitHub clone successfully configured for Replit environment
- Installed all npm dependencies (561 packages)
- Created `.gitignore` file for Node.js and Python projects
- Configured "Application" workflow to run both frontend and backend via `npm run dev`
- Verified Vite configuration for Replit environment:
  - Frontend on port 5000 (0.0.0.0) with `allowedHosts: true`
  - Backend on port 3001 (127.0.0.1)
  - API proxy configured from `/api/*` to `http://localhost:3001`
- Both servers running successfully (confirmed via logs and screenshot)
- Deployment configuration set to "autoscale" with build command
- Application loads correctly showing role selection page (Administrador/Revendedor)
- System running in demo mode (Supabase credentials not configured)
- Ready for user to add environment variables and connect to Supabase/Stripe

**Previous Changes (November 28, 2025):**

**Gamification System Enhanced:**
- Fixed XP calculation bug for Level 1 users (was showing -100 XP, now correctly shows 0/282 XP)
- Expanded achievements from 35 to 43 badges with dedicated jewelry categories
- Added separate categories for: Colares, Brincos, Anéis, Pulseiras (each with 5 progressive tiers)
- All jewelry categories now have "Mestre" (Master) achievement at 100 items sold
- Updated category display ordering and color schemes for better visual organization
- Reorganized tabs: Desafios (first) → Ranking (second) → Conquistas (third)
- Removed "Atividades" tab
- **Desafios**: Shows all achievements in progress or not started (with progress bars and lock icons)
- **Conquistas**: Shows only completed/earned achievements (green badges with checkmarks)

**Server Stability Fix (November 28, 2025):**
- Fixed intermittent server crashes by using `concurrently --kill-others-on-fail` flag
- Dev command: `concurrently --kill-others-on-fail "npm run server" "sleep 2 && npm run client"`
- Server binds to explicit `127.0.0.1:3001` instead of `localhost`
- Added global error handlers for `uncaughtException` and `unhandledRejection`

**WhatsApp Chat System Added:**
- Floating chat widget in bottom-right corner of reseller platform
- Integration with Evolution API for WhatsApp messaging
- Backend endpoints for Evolution API (connect, status, send, webhook)
- Chat tables: `evolution_connections`, `chat_threads`, `chat_messages`, `message_categories`, `chat_attachments`
- SQL migration file: `SETUP_CHAT_SYSTEM.sql`
- Supabase Realtime subscriptions for real-time message updates
- Message categories: Suporte, Produtos, Pedidos, Financeiro
- Chat widget shows configuration message when Supabase is not configured

**WhatsApp Chat System Architecture:**
- **Chat Widget**: Floating button in bottom-right corner (`src/components/chat/ChatWidget.tsx`)
- **Chat Hook**: State management with Supabase Realtime (`src/hooks/useChat.ts`)
- **Admin Config**: Evolution API settings page (`src/pages/admin/EvolutionConfig.tsx`)
- **Backend Endpoints** (`server/index.ts`):
  - `GET /api/evolution/connection` - Get Evolution connection status
  - `POST /api/evolution/connect` - Create WhatsApp connection (generates QR code)
  - `GET /api/evolution/status/:instanceName` - Check connection status
  - `POST /api/chat/thread` - Create or get chat thread
  - `GET /api/chat/messages` - Fetch messages for a thread
  - `POST /api/chat/send` - Send a message
  - `POST /api/evolution/webhook` - Receive incoming WhatsApp messages

**To enable WhatsApp Chat:**
1. Configure Supabase credentials (VITE_SUPABASE_URL, VITE_SUPABASE_PUBLISHABLE_KEY)
2. Run `SETUP_CHAT_SYSTEM.sql` in Supabase SQL Editor
3. Go to Admin Settings > WhatsApp / Evolution API tab
4. Enter your Evolution API credentials:
   - API URL (e.g., https://api.evolution-api.com)
   - API Key (from your Evolution API account)
   - Instance Name (unique identifier for your WhatsApp instance)
5. Click "Conectar WhatsApp" to generate QR code
6. Scan QR code with your WhatsApp Business app
7. Wait for connection confirmation

**Chat Features:**
- Real-time messaging with Supabase Realtime subscriptions
- Message categories: Suporte (red), Produtos (green), Pedidos (blue), Financeiro (yellow)
- Message status indicators (pending, sent, delivered, read, failed)
- Optimistic UI updates for instant feedback
- Auto-scroll to latest messages
- Connection status display (WhatsApp connected/disconnected)