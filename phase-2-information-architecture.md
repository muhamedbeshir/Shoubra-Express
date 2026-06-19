# Phase 2: Information Architecture — Shubra Express

> Hyperlocal grocery delivery platform for Shubra El Kheima, Egypt  
> 4 Platforms · 2 Modes · RTL-First (Arabic) · Material Design 3

---

## Goal

Define the complete information architecture for all 4 platforms — screen hierarchy, navigation models, content organization, and mode-specific variations (Single Store Mode vs Multi Vendor Mode). Every screen from the product brief is mapped to exactly one location with a defined navigation path.

---

## Section 1: Sitemap — Customer Mobile App

### Legend

```
[A] — Authenticated required
[U] — Unauthenticated (pre-auth)
[*] — Multi Vendor Mode only
[!] — Modal / full-screen overlay
[#] — Accessible from multiple locations
```

### Tree Structure

```
Splash [U]
│
├── Onboarding (3-step carousel) [U]
│   └── Login / Register [U]
│       ├── OTP Verification [U]
│       └── Forgot Password → OTP → Reset [U]
│           └── Location Selection [U]
│               └── ──→ Home (first screen post-auth)
│
└── (auto-redirect to Home if authenticated)

Home
│
├── [Bottom Tab: Home]
│   ├── Home (feed: banners, nearby stores*, quick reorder, categories grid)
│   │   ├── Categories (aisle browse)
│   │   │   └── Products → Product Details
│   │   ├── Stores* → Store Details → Products → Product Details
│   │   └── Search results (inline, from Home search bar)
│   ├── Categories (full category tree, grid or list)
│   └── Stores* (store listing with filters, search)
│
├── [Bottom Tab: Search]
│   ├── Search (text input with recent/saved queries)
│   │   └── Products → Product Details
│   ├── Categories browse (filtered by department)
│   │   └── Products → Product Details
│   └── Scoped: search within a store [*]
│
├── [Bottom Tab: Orders]
│   ├── Order History (list of past orders)
│   │   ├── Order Details (past)
│   │   └── Reorder [action]
│   └── Live Order Tracking [if active order] [#]
│       ├── Map view (driver location, ETA)
│       ├── Order status timeline
│       └── Contact driver [action]
│
├── [Bottom Tab: Favorites]
│   ├── Favorites (saved products)
│   │   └── Product Details
│   └── Saved Stores* [#]
│       └── Store Details
│
├── [Bottom Tab: Profile]
│   ├── Profile (name, phone, avatar, quick stats)
│   │   ├── Addresses (CRUD, set default)
│   │   ├── Wallet (balance, transactions, top-up)
│   │   ├── Coupons (active, expired, enter code)
│   │   ├── Referral Program (code, share, rewards)
│   │   ├── Loyalty Points (points balance, rewards catalog)
│   │   ├── Notifications [#] (list, read/unread, preferences)
│   │   ├── Settings
│   │   │   ├── Language (Arabic / English)
│   │   │   ├── Notification Preferences
│   │   │   ├── Location Permissions
│   │   │   ├── App Info / Version
│   │   │   └── Delete Account
│   │   ├── Support Chat [#] (live chat thread)
│   │   ├── Help Center (FAQ, articles, contact form)
│   │   ├── About (app description, team, version)
│   │   ├── Terms & Conditions
│   │   └── Privacy Policy
│   └── (sign out)
│
├── [!] Cart (Floating Action Button → full-screen)
│   ├── [!] Cart (items list, quantity edit, promo code)
│   │   ├── [!] Checkout (delivery slot, address select, notes)
│   │   │   ├── [!] Payment Methods (card, wallet, COD, coupon)
│   │   │   └── [!] Order Confirmation (success, order ID, ETA)
│   │   │       └── ──→ Live Order Tracking
│   │   └── (continue shopping → back to previous screen)
│   └── (empty cart → CTA to browse)
│
└── [#] Notifications (bell icon, top bar, accessible from any tab)
    └── Notification Details (deep link to order/product)
```

---

## Section 2: Sitemap — Driver Mobile App

### Legend

```
[A] — Authenticated
[U] — Unauthenticated  
[!] — Modal / full-screen overlay
[#] — Accessible from multiple locations
```

### Tree Structure

```
Splash [U]
│
└── Login [U]
    └── OTP Verification [U]
        └── ──→ Dashboard (first screen post-auth)

Dashboard [A]
│
├── [Bottom Tab: Dashboard]
│   ├── Dashboard (earnings summary today/week, online/offline toggle,
│   │   │         performance stats mini-card, new order preview)
│   │   ├── Online / Offline Status (prominent toggle)
│   │   ├── Earnings (breakdown: trips, tips, incentives) [#]
│   │   │   └── Weekly / Monthly / Custom range
│   │   └── Performance (rating, acceptance rate, completion rate,
│   │                    on-time delivery %) [#]
│   └── (quick action: Go Online / Go Offline)
│
├── [Bottom Tab: Orders]
│   ├── Incoming Orders (list/card with timer, customer, items, fare)
│   │   ├── Accept / Decline [action]
│   │   ├── Order Details (items, customer address, notes, total)
│   │   │   ├── [!] Navigation (in-app map, turn-by-turn to store)
│   │   │   │   └── ──→ Arrive at store → Mark as Picked Up
│   │   │   │       └── [!] Live Tracking (map to customer, share ETA)
│   │   │   │           ├── Call / Message Customer [action]
│   │   │   │           ├── Mark as Delivered [action]
│   │   │   │           └── ──→ Back to Dashboard
│   │   │   └── Report Issue [action]
│   │   └── (complete order → return to incoming)
│   │
│   └── Order History (completed, cancelled)
│       └── Order Details (past)
│
├── [Bottom Tab: Profile]
│   ├── Profile (name, phone, vehicle info, avatar)
│   ├── Documents (ID, license, vehicle registration, insurance)
│   │   ├── Upload / Update Document
│   │   └── Document Status (pending / approved / rejected)
│   ├── Wallet (earnings balance, payout history, withdrawal)
│   ├── Performance [#] (full stats page)
│   ├── Notifications [#]
│   ├── Settings
│   │   ├── Language
│   │   ├── Notification Preferences
│   │   ├── Location / Tracking Permissions
│   │   ├── App Info / Version
│   │   └── Logout
│   └── Support [#] (contact form, live chat, FAQ)
│
└── [!] Notifications (bell icon, top bar, accessible from any tab)
    └── Notification Details (new order alert, payout alert, policy update)
```

---

## Section 3: Sitemap — Store Dashboard (Web)

### Legend

```
[!] — Modal / full-page overlay
[*] — Multi Vendor Mode only  
[#] — Cross-reference link
```

### Tree Structure

```
Login → OTP → Dashboard

┌──────────────────────────────────────────────────────┐
│ [Sidebar Navigation — fixed left, collapsible]       │
│                                                       │
│  ● Dashboard                                           │
│  ● Orders                                              │
│  ● Products                                            │
│  ● Inventory                                           │
│  ● Customers                                           │
│  ● Discounts & Coupons                                 │
│  ● Reports                                             │
│  ● Analytics                                           │
│  ─ ─ ─ ─ ─ ─ ─ ─                                      │
│  ● Employees                                           │
│  ● Permissions                                         │
│  ● Store Settings                                      │
│  ● Notifications                                       │
│  ● Support                                             │
└──────────────────────────────────────────────────────┘

[Content Area — breadcrumb + detail panel]

├── Dashboard
│   ├── KPIs: today's orders, revenue, active customers
│   ├── Quick actions: Add Product, View Orders
│   ├── Recent orders (mini-table)
│   ├── Low stock alerts
│   └── Sales chart (7-day / 30-day)
│
├── Orders
│   ├── Order list (filter: active, pending, completed, cancelled)
│   │   └── Order detail (split: list → detail panel)
│   │       ├── Items, customer info, payment status
│   │       ├── Status update (confirm, pack, ready, out for delivery)
│   │       └── [!] Cancel order (with reason)
│   └── Export orders
│
├── Products
│   ├── Product list (search, filter by category, status)
│   ├── [!] Add Product (full-page form)
│   │   ├── Name (AR/EN), description, images, price, weight
│   │   ├── Category, tags, barcode/SKU
│   │   ├── Stock quantity, low stock threshold
│   │   ├── Discount toggle, seasonal flag
│   │   └── Save / Save & Add Another
│   ├── [!] Edit Product (same form, pre-filled)
│   ├── Bulk actions: enable/disable, delete, price update
│   └── Product detail view (read-only, with edit button)
│
├── Inventory
│   ├── Stock overview (all products, current stock, low/out)
│   ├── [!] Adjust stock (add reason: received, damaged, expired)
│   └── Inventory history log
│
├── Customers
│   ├── Customer list (name, phone, orders count, total spent)
│   └── Customer detail (order history, contact info, notes)
│
├── Discounts & Coupons
│   ├── Active discounts (product-level, cart-level)
│   ├── [!] Create discount (type: %, flat, BOGO)
│   ├── Coupons (code, usage limit, expiry)
│   └── [!] Create coupon
│
├── Reports
│   ├── Sales report (daily/weekly/monthly, export CSV/PDF)
│   ├── Product performance (top sellers, low movers)
│   └── Order summary (by status, by payment method)
│
├── Analytics
│   ├── Revenue trends (charts, YoY, MoM)
│   ├── Customer acquisition (new vs returning)
│   └── Peak hours / days
│
├── Employees [*]
│   ├── Employee list (name, role, status)
│   ├── [!] Add Employee
│   └── [!] Edit Employee / Permissions
│
├── Permissions [*]
│   ├── Role list (Manager, Packer, Cashier, etc.)
│   └── [!] Edit Role Permissions (CRUD per section)
│
├── Store Settings
│   ├── General (name, logo, description AR/EN, contact)
│   ├── Business hours
│   ├── Delivery zones & fees
│   ├── Payment methods accepted
│   ├── Minimum order amount
│   ├── Commission rate view-only [*]
│   └── Store status (open / closed / temporarily closed)
│
└── Notifications / Support
    ├── Notifications (system alerts, order alerts)
    └── Support (ticket list, create ticket, live chat)
```

### Single Store Mode → Store Owner View

- "Store Settings" is elevated (the store **is** Shubra Express)
- Commission sections hidden
- Employee & Permissions available if the owner hires staff
- Analytics shows platform-wide performance (not just one store)

### Multi Vendor Mode → Partner Store View

- Dashboard shows *own* store KPIs only
- Store Settings includes commission rate display
- Analytics shows *own* performance + benchmark vs platform average
- Employees & Permissions available for store staffing
- Products scope: own catalog only

---

## Section 4: Sitemap — Admin Dashboard (Web)

### Legend

```
[!] — Modal / overlay
[*] — Multi Vendor Mode only
[#] — Cross-reference
```

### Tree Structure

```
Login → OTP → Two-Factor → Dashboard

┌──────────────────────────────────────────────────────────────────┐
│ [Sidebar Navigation — fixed left, grouped sections]               │
│                                                                    │
│  ◆ OVERVIEW                                                        │
│  ● Dashboard                                                       │
│  ● Analytics                                                       │
│                                                                    │
│  ◆ MARKETPLACE [*]                                                 │
│  ● Stores                                                          │
│  ● Store Details                                                   │
│  ● Products                                                        │
│  ● Categories                                                      │
│  ● Coupons                                                         │
│                                                                    │
│  ◆ PEOPLE                                                          │
│  ● Users                                                           │
│  ● Customers                                                       │
│  ● Drivers                                                         │
│  ● Roles & Permissions                                             │
│                                                                    │
│  ◆ OPERATIONS                                                      │
│  ● Orders                                                          │
│  ● Payments                                                        │
│  ● Wallets                                                         │
│  ● Commissions [*]                                                 │
│                                                                    │
│  ◆ CONTENT                                                         │
│  ● CMS (banners, pages, push campaigns)                            │
│                                                                    │
│  ◆ SYSTEM                                                          │
│  ● Audit Logs                                                      │
│  ● System Settings                                                 │
│  ● Feature Flags                                                   │
│                                                                    │
│  ◆ SUPPORT                                                        │
│  ● Notifications (bell icon, top bar, not sidebar)                 │
│                                                                    │
└──────────────────────────────────────────────────────────────────┘

[Content Area — tabbed detail views + data tables]

├── Dashboard
│   ├── KPIs: GMV, active stores[*], active users, orders today
│   ├── Revenue chart (daily / weekly / monthly)
│   ├── Top stores [*] / Top products
│   ├── Recent orders (mini feed)
│   ├── Pending approvals: stores[*], driver documents, vendor payouts
│   └── System health: server status, API latency
│
├── Analytics
│   ├── Revenue & GMV (trends, breakdown by store[*], by category)
│   ├── User growth (registrations, retention, churn)
│   ├── Order analytics (volume, average value, peak times)
│   ├── Driver analytics (utilization, avg delivery time)
│   └── Export / Schedule reports
│
├── Stores [*] (Multi Vendor only)
│   ├── Store list (name, owner, status, commission rate, performance)
│   ├── Store detail
│   │   ├── Profile, contact, documents
│   │   ├── Products (view, disable)
│   │   ├── Orders (from this store)
│   │   ├── Financials (earnings, commission owed, payouts)
│   │   ├── Performance (ratings, sales trend, comparison)
│   │   └── Actions: approve, suspend, set commission
│   └── Vendor approvals queue (pending store registrations)
│
├── Users (all registered, not customers)
│   ├── User list (role, name, email, status)
│   └── User detail (profile, activity log, role assignment)
│
├── Customers
│   ├── Customer list (search, filter by status, registration date)
│   └── Customer detail (orders, wallet, addresses, support tickets)
│
├── Drivers
│   ├── Driver list (name, status: online/offline/suspended)
│   ├── Driver detail
│   │   ├── Profile, vehicle, documents
│   │   ├── Documents review (pending approval queue)
│   │   ├── Earnings & payouts
│   │   ├── Performance (ratings, acceptance, completion)
│   │   └── Actions: approve documents, suspend, adjust commission
│   └── Document approval workflow (batch approve/reject)
│
├── Products (platform-wide catalog)
│   ├── Product list (search, filter by store[*], category, status)
│   ├── Product detail (edit description, images, price, status)
│   ├── Bulk actions (enable/disable, category reassign)
│   └── Product approval queue [*] (new products from stores)
│
├── Categories
│   ├── Category tree (hierarchical: Department → Category → Subcategory)
│   ├── [!] Add / Edit Category (name AR/EN, image, icon, sort order)
│   ├── Assign products to categories
│   └── Category visibility (active / hidden)
│
├── Orders
│   ├── Order list (status filter, store filter[*], date range)
│   ├── Order detail (items, timeline, payment, driver, store)
│   ├── Manual intervention: cancel, refund, adjust status
│   └── Disputed orders queue
│
├── Payments
│   ├── Transaction log (all payment gateway transactions)
│   ├── Refund queue (initiate, process, complete)
│   ├── Payment method breakdown
│   └── Settlement reports [*] (store payouts)
│
├── Wallets
│   ├── Customer wallets (balances, freeze/thaw, adjust)
│   ├── Driver wallets (earnings, payouts)
│   ├── Store wallets [*] (earnings, commission deductions, payouts)
│   └── Transaction log per wallet
│
├── Commissions [*]
│   ├── Commission rules (flat %, tiered, category-specific)
│   ├── [!] Create / Edit commission rule
│   ├── Per-store commission override
│   ├── Commission earnings report
│   └── Pending commission payouts
│
├── Coupons
│   ├── Platform-wide and store-specific [*] coupons
│   ├── [!] Create coupon (code, type, usage, expiry, scope)
│   └── Coupon performance (redemptions, revenue impact)
│
├── CMS (Content Management)
│   ├── Banners (home page, store pages, promotional)
│   ├── Push notification campaigns (create, schedule, send)
│   ├── Static pages (About, Terms, Privacy — editable)
│   ├── Help Center articles (Arabic/English, categories)
│   └── Feature announcement banners
│
├── Notifications (bell icon, top-right header)
│   ├── Alert types: new store registration, driver doc upload,
│   │   └──  large refund, system error, suspicious activity
│   └── Notification preferences
│
├── Audit Logs
│   ├── All admin actions (who, what, when, IP)
│   ├── Filters: admin, action type, date range, resource
│   └── Export / Archive
│
├── Roles & Permissions
│   ├── Role list (Super Admin, Support Agent, Finance, Ops)
│   ├── [!] Create / Edit Role (granular CRUD permissions per section)
│   └── Assign users to roles
│
├── System Settings
│   ├── General: platform name, logo, contact, timezone
│   ├── Email / SMS providers
│   ├── Payment gateway configuration
│   ├── Map provider (navigation) configuration
│   ├── Delivery radius limits
│   ├── Support email / phone
│   └── Maintenance mode toggle
│
└── Feature Flags
    ├── Flag list (name, description, environment, enabled/disabled)
    ├── Toggle: Multi Vendor Mode
    ├── Toggle: Wallet System
    ├── Toggle: Referral Program
    ├── Toggle: Loyalty Points
    ├── Toggle: Driver Performance Score
    └── Gradual rollout (percentage-based enablement)
```

---

## Section 5: Navigation Models

### 5.1 Customer App — Bottom Tab + Modal

```
┌──────────────────────────────────────────────────────────┐
│ [Top Bar]  [Search Icon]  [Notifications Bell]  [Cart]   │
├──────────────────────────────────────────────────────────┤
│                                                           │
│              Content Area (current screen)                 │
│                                                           │
│                                                           │
├──────────────────────────────────────────────────────────┤
│  [Home]  [Search]  [Orders]  [Favorites]  [Profile]      │
│  ▲                       ●                       ●        │
│  (active tab)                                             │
└──────────────────────────────────────────────────────────┘

Patterns:
- Bottom tab bar: 5 fixed tabs, persistent across auth state
- Cart: FAB on product screens + badge on top bar cart icon
- Checkout flow: modal push (slides up, no tab bar visible)
- Deep links: skip tab nav, open directly (product, order tracking)
- RTL: tab order is reversed visual (Profile tab on rightmost)
```

### 5.2 Driver App — Bottom Tab + Active Delivery Overlay

```
┌──────────────────────────────────────────────────────────┐
│ [Status Badge]  [Online ●]  [Notifications Bell]         │
├──────────────────────────────────────────────────────────┤
│                                                           │
│              Content Area (current screen)                 │
│                                                           │
│                                                           │
├──────────────────────────────────────────────────────────┤
│  [Dashboard]  [Orders]  [Profile]                        │
│  ●                                                       │
└──────────────────────────────────────────────────────────┘

Active Delivery Mode:
┌──────────────────────────────────────────────────────────┐
│ ← Back    [Timer: 12:34]    [Notifications Bell]         │
├──────────────────────────────────────────────────────────┤
│                                                           │
│              FULL-SCREEN MAP                              │
│    [Store] ────────────────► [Customer]                  │
│                                                           │
│  ┌────────────────────────────────────────────────────┐ │
│  │ Order #2841  •  3 items  •  ETA: 8 min             │ │
│  │ [Navigate]  [Call Customer]  [Message]             │ │
│  └────────────────────────────────────────────────────┘ │
└──────────────────────────────────────────────────────────┘
```

### 5.3 Store Dashboard — Sidebar + Detail Panel

```
┌──────────────────────────────────────────────────────────┐
│  ┌──────────────┐  ┌────────────────────────────────┐   │
│  │ ● Dashboard   │  │ Dashboard                      │   │
│  │ ● Orders      │  │ ┌──────┐ ┌──────┐ ┌──────┐   │   │
│  │ ● Products    │  │ │Orders│ │Revenue│ │Custs │   │   │
│  │ ● Inventory   │  │ └──────┘ └──────┘ └──────┘   │   │
│  │ ● Customers   │  │                                │   │
│  │ ● Discounts   │  │ Recent Orders ──────────────  │   │
│  │ ● Reports     │  │ #2841 • 3 min ago • EGP 85    │   │
│  │ ● Analytics   │  │ #2840 • 12 min ago • EGP 42   │   │
│  │ ────────────  │  │                                │   │
│  │ ● Employees   │  │ Low Stock Alerts ────────────  │   │
│  │ ● Permissions │  │ Milk 2% • 3 remaining          │   │
│  │ ● Settings    │  │ Bread • 1 remaining            │   │
│  └──────────────┘  └────────────────────────────────┘   │
└──────────────────────────────────────────────────────────┘

Patterns:
- Sidebar fixed, collapsible (hamburger on < 1024px)
- Breadcrumb trail: Dashboard > Products > Add Product
- Split view for order management: list panel + detail panel
- Modal overlays for Add/Edit forms (not full-page navigation)
```

### 5.4 Admin Dashboard — Sidebar + Tabbed Views

```
┌──────────────────────────────────────────────────────────┐
│ ┌──────────────┐  ┌──────────────────────────────────┐  │
│ │ ◆ OVERVIEW   │  │ Stores  [All | Active | Pending] │  │
│ │ ● Dashboard  │  │ ┌──────────────────────────────┐ │  │
│ │ ● Analytics  │  │ │ Store Name   Status  Orders  │ │  │
│ │ ◆ MARKETPLACE│  │ │ Fresh Mart   ● Active  1,284 │ │  │
│ │ ● Stores     │  │ │ El Tanmya   ● Pending   —   │ │  │
│ │ ● Products   │  │ │ ...                         │ │  │
│ │ ● Categories │  │ └──────────────────────────────┘ │  │
│ │ ● Coupons    │  │ Actions: [Approve] [Suspend]    │  │
│ │ ◆ PEOPLE     │  │                                │  │
│ │ ● Users      │  │ [Pagination 1 2 3 ... 10]      │  │
│ │ ● Customers  │  └──────────────────────────────────┘  │
│ │ ● Drivers    │                                         │
│ │ ◆ OPERATIONS │                                         │
│ │ ...          │                                         │
│ └──────────────┘  └──────────────────────────────────────┘
```

---

## Section 6: Screen Taxonomy & Groupings

| # | Group | Screens | Platform(s) | Mode | Notes |
|---|---|---|---|---|---|
| 1 | **Onboarding** | Splash, Onboarding, Login, Register, OTP Verification, Forgot Password | Customer, Driver | Both | Pre-authentication flow; skipped if session exists |
| 2 | **Location** | Location Selection | Customer | Both | After login; can be re-triggered from Settings |
| 3 | **Home & Discovery** | Home, Categories, Stores | Customer | Both | Stores tab visible only in Multi Vendor Mode |
| 4 | **Store Browsing** | Store Details, Products | Customer | Multi Vendor | *Single Store*: product details accessed from Home/Categories |
| 5 | **Product** | Product Details, Search | Customer | Both | Search results link to Product Details |
| 6 | **Transaction** | Cart, Checkout, Payment Methods, Order Confirmation | Customer | Both | Modal full-screen flow; Payment Methods is a step within Checkout |
| 7 | **Order Management** | Order History, Live Order Tracking, Order Details | Customer, Driver | Both | Cross-platform: Customer views, Driver executes |
| 8 | **Social & Loyalty** | Favorites, Saved Stores, Referral Program, Loyalty Points | Customer | Both | Saved Stores only in Multi Vendor |
| 9 | **Financial** | Wallet, Coupons | Customer, Driver, Admin | Both | Customer: top-up & spend; Driver: earnings; Admin: oversight |
| 10 | **Notifications** | Notifications | Customer, Driver, Store, Admin | Both | Accessible from top bar on all platforms |
| 11 | **Profile & Account** | Profile, Addresses, Settings, Language | Customer, Driver | Both | Addresses: Customer only |
| 12 | **Support & Info** | Support Chat, Help Center, About, Terms, Privacy | Customer, Driver, Store | Both | Customer: chat + FAQ; Driver & Store: ticket system |
| 13 | **Driver Ops** | Dashboard, Online/Offline Status, Incoming Orders, Navigation | Driver | Both | Core driver workflow |
| 14 | **Driver Finances** | Earnings, Wallet, Performance | Driver | Both | Performance: ratings, acceptance, completion |
| 15 | **Driver Docs** | Documents, Profile (driver) | Driver | Both | Document upload & verification status |
| 16 | **Store Operations** | Dashboard, Orders, Products, Inventory, Customers | Store Dashboard | Both | Core store management |
| 17 | **Store Marketing** | Discounts, Coupons | Store Dashboard | Both | Store-level promotions |
| 18 | **Store Analytics** | Reports, Analytics | Store Dashboard | Both | *Single Store*: platform-wide; *Multi Vendor*: own + benchmark |
| 19 | **Store Team** | Employees, Permissions | Store Dashboard | Both | Role-based access for store staff |
| 20 | **Store Config** | Store Settings, Notifications, Support | Store Dashboard | Both | Business hours, delivery zones, contact |
| 21 | **Admin Overview** | Dashboard, Analytics | Admin Dashboard | Both | High-level platform metrics |
| 22 | **Admin Marketplace** | Stores, Store Details, Products, Categories, Coupons | Admin Dashboard | Multi Vendor | Store management & catalog oversight |
| 23 | **Admin People** | Users, Customers, Drivers, Roles, Permissions | Admin Dashboard | Both | Identity & access management |
| 24 | **Admin Operations** | Orders, Payments, Wallets, Commissions | Admin Dashboard | Both | Commissions: Multi Vendor only |
| 25 | **Admin Content** | CMS (Banners, Pages, Push Campaigns) | Admin Dashboard | Both | Platform-wide content management |
| 26 | **Admin System** | Audit Logs, System Settings, Feature Flags, Notifications | Admin Dashboard | Both | Configuration, auditing, feature toggles |
| 27 | **Admin Products** | Add Product, Edit Product | Store Dashboard | Both | Form-based full-page or modal overlay |

---

## Section 7: Mode-Specific IA Variations

### 7.1 Single Store Mode

| Component | Customer App | Store Dashboard | Admin Dashboard |
|---|---|---|---|
| Bottom Nav | 5 tabs: Home, Search, Orders, Favorites, Profile | — | — |
| Home Screen | Direct product categories / aisles ("Dairy", "Bakery", "Beverages"), featured deals, quick reorder | — | — |
| Product Source | Single catalog (Shubra Express warehouse) | Full catalog management | Product management, no store association |
| Categories | Shubra Express category tree | Category management | Category management (same as store, no multi-store) |
| Cart | Cross-aisle cart (single source) | — | — |
| Stores Tab | Hidden | — | — |
| Store Details | Not applicable | — | — |
| Commission | — | Hidden | Hidden (or set to 0%) |
| Vendor Approval | — | — | Disabled |

### 7.2 Multi Vendor Mode

| Component | Customer App | Store Dashboard | Admin Dashboard |
|---|---|---|---|
| Bottom Nav | 5 tabs: Home, Search, Orders, Favorites, Profile + **Stores** | — | — |
| Home Screen | Featured stores, nearby stores, "Shop by Store" carousel | — | — |
| Product Source | Per-store catalogs, aggregated search | Own products only | All products (platform-wide) |
| Categories | Store-agnostic category tree (products from multiple stores) | Own catalog management | Full category tree management |
| Cart | Store-scoped carts (cart per store); checkout per store or consolidated | — | — |
| Stores Tab | Store listing with search, filters, map | — | Store management, approval, suspension |
| Store Details | Store profile, products, ratings, working hours | — | Full store detail with financials & performance |
| Commission | — | View commission rate, earnings after commission | Commission rules engine, per-store rates, payout management |
| Vendor Approval | — | — | Vendor registration queue, document verification |

### 7.3 Mode Switching

```mermaid
flowchart TD
    A[Admin System Settings] --> B[Feature Flags]
    B --> C{Switch Mode?}
    C -->|Single Store → Multi Vendor| D[Enable Multi Vendor flag]
    C -->|Multi Vendor → Single Store| E[Disable Multi Vendor flag]
    D --> F[UI Navigation reconfigures]
    E --> F
    F --> G{Active carts exist?}
    G -->|Yes| H[Warning: carts will be cleared]
    H --> I[Confirm switch]
    G -->|No| I
    I --> J[Flush relevant caches]
    J --> K[System in new mode]
```

**Key behaviors:**
- Mode switch is a **Feature Flag toggle** in Admin → System Settings
- On toggle, navigation redraws (Stores tab hide/show, Home layout switch)
- Active customers with store-scoped carts receive a warning notification
- Mode switch preserves all underlying data (products, stores, orders) — only UI and access rules change
- Grace period: customers can complete existing orders before mode finalizes, but new carts use the new mode

---

## Section 8: Content Strategy Notes

### 8.1 Bilingual Navigation Labels

| English Label | Arabic Label (العربية) | Context |
|---|---|---|
| Home | الرئيسية | Bottom tab, breadcrumb root |
| Search | بحث | Bottom tab, search bar placeholder |
| Orders | الطلبات | Bottom tab, section header |
| Favorites | المفضلة | Bottom tab, screen title |
| Profile | الملف الشخصي | Bottom tab, screen title |
| Stores | المتاجر | Bottom tab (Multi Vendor), store listing |
| Cart | سلة التسوق | Header icon, modal title |
| Checkout | الدفع | Modal title, button label |
| Notifications | الإشعارات | Bell icon tooltip, screen title |
| Settings | الإعدادات | Screen title |
| Support | الدعم | Section header, chat title |

### 8.2 RTL Layout Rules

- Bottom tab bar: visual order is **Profile · Favorites · Orders · Search · Home** (right-to-left)
- Sidebar in web: fixed on the **right** side
- Breadcrumbs: delimiter arrow points **left** (‹ instead of ›)
- Back button: arrow points **right** (→)
- Text alignment: body text **right-aligned**, numbers left-aligned in Arabic locale
- Padding/margins: mirror all directional values (left ↔ right)
- Icons on buttons: swap icon + label order (icon after text)
- Carousel indicators: animate right-to-left in Arabic mode
- Data tables: first column (primary key) on the right

### 8.3 Deep Linking Schema

```
shubraexpress://product/{id}         → Product Details
shubraexpress://store/{id}           → Store Details (Multi Vendor)
shubraexpress://order/{id}           → Order Details / Live Tracking
shubraexpress://category/{id}        → Category browse
shubraexpress://coupon/{code}        → Apply coupon (deep link to Cart)
shubraexpress://support/{ticketId}   → Support chat thread
shubraexpress://profile              → Profile tab
```

- All deep links work in Arabic and English UI
- Invalid/expired deep links → fallback to Home with error toast
- Push notifications carry deep link payloads

### 8.4 Search Strategy

- Arabic full-text search with **diacritic-insensitive** matching (e.g., "لبن" matches "لَبَن")
- English **transliteration** support (e.g., "labn" → "ل بن" → "لَبَن")
- Common **misspelling dictionary** for high-frequency queries
- Search scope: product names (AR + EN), category names, store names [*], barcode/SKU
- Search results: grouped by category, then by store [*]
- Empty search → "Try: زبادي, رز, سكر" with trending suggestions

### 8.5 Empty State Guidelines

Every list screen must have:

| Screen | Empty State Message (AR) | CTA |
|---|---|---|
| Orders | لا توجد طلبات حتى الآن | تسوق الآن |
| Favorites | لم تقم بإضافة منتجات للمفضلة | تصفح المنتجات |
| Cart | سلة التسوق فارغة | ابدأ التسوق |
| Notifications | لا توجد إشعارات جديدة | — |
| Addresses | لم تقم بإضافة عنوان | إضافة عنوان |
| Wallet (history) | لا توجد معاملات | — |
| Coupons | لا توجد كوبونات متاحة | — |
| Saved Stores | لم تقم بحفظ أي متجر | استعرض المتاجر |
| Search Results | عذرًا، لم نجد نتائج لـ "{query}" | تصفح الفئات |

---

## Deliverables for Phase 2

- [x] Customer App Sitemap (Section 1)
- [x] Driver App Sitemap (Section 2)
- [x] Store Dashboard Sitemap (Section 3)
- [x] Admin Dashboard Sitemap (Section 4)
- [x] Navigation Models Documentation (Section 5)
- [x] Screen Taxonomy Table (Section 6)
- [x] Single/Multi Vendor IA Variations (Section 7)
- [x] Content Strategy Notes (Section 8)

---

## Review Checklist

- [x] Every screen from the brief is mapped to a location
- [x] Navigation models match platform conventions (bottom tabs for mobile, sidebar for desktop)
- [x] Mode-specific variations are documented
- [x] RTL considerations are applied to navigation
- [x] Content strategy addresses Arabic/English bilingual needs
