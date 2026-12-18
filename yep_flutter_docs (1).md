# YEP Platform — Flutter Developer Documentation

> **Your Earning Partner (YEP)** is a full-stack ecommerce + referral earning platform. The web app is built with **Next.js 16 (Frontend)** and **Node.js / Express.js (Backend)** using **MongoDB** as the database. Real-time features use **Socket.IO**.

---

## 🏗️ Tech Stack Overview

| Layer | Technology |
|-------|-----------|
| Frontend | Next.js 16 (App Router), React, Tailwind CSS |
| Backend | Node.js, Express.js, MongoDB (Mongoose), JWT Auth |
| Real-time | Socket.IO (WebSockets) |
| File Storage | Cloudinary (images, avatars, banners) |
| Auth | JWT (httpOnly cookies) + OTP email verification |
| Base API URL | `http://localhost:5000/api` (Dev) |

---

## 🔐 Authentication System

### Flow

```
Register → OTP Email Sent → Verify OTP → Account Unverified
→ Admin Manually Approves → Account Active → Dashboard Access Granted
```

### Account Statuses (User Field: `accountStatus`)

| Status | Meaning |
|--------|---------|
| `unverified` | Registered but OTP not yet verified |
| `pending_approval` | OTP verified, waiting for admin approval |
| `active` | Approved by admin. Full dashboard access |
| `rejected` | Rejected by admin |
| `suspended` | Temporarily blocked by admin |
| `deactivated` | Permanently deactivated |

### User Roles

| Role | Who They Are |
|------|-------------|
| `user` | Regular member with dashboard |
| `store_owner` | Vendor with their own product store |
| `admin` / `super_admin` | Full platform control |
| `manager`, `editor`, `author`, `writer` | Content/operations staff with limited admin access |

### Key Auth API Endpoints

| Method | Endpoint | Access | Description |
|--------|----------|--------|-------------|
| POST | `/api/auth/signup` | Public | Register new user |
| POST | `/api/auth/verify-otp` | Public | Verify OTP |
| POST | `/api/auth/resend-otp` | Public | Resend OTP |
| POST | `/api/auth/login` | Public | Login (returns JWT cookie) |
| GET | `/api/auth/me` | Private | Get current logged-in user |
| PUT | `/api/auth/update-profile` | Private | Update profile |
| PUT | `/api/auth/change-password` | Private | Change password |
| POST | `/api/auth/forgot-password` | Public | Forgot password |
| POST | `/api/auth/verify-reset-otp` | Public | Verify reset OTP |
| POST | `/api/auth/reset-password` | Public | Reset password |
| POST | `/api/auth/logout` | Private | Logout |

---

## 👤 User Data Model

```
User {
  _id, username, firstname, lastname, email, phone, whatsappNumber,
  dateOfBirth, gender, profession, address, areaOfLiving,
  avatar (URL),
  role: ['user', 'admin', 'store_owner', ...],
  accountStatus: ['unverified', 'pending_approval', 'active', 'rejected', 'suspended', 'deactivated'],
  isVerified (boolean),
  referralCode (unique),
  referredBy (User ObjectId),
  referralLevel (number),
  totalReferrals (number),
  bankName, accountHolder, accountNumber,
  wallet: {
    balance, totalEarnings, totalWithdrawals,
    pendingEarnings, availableBalance
  },
  hasDashboard (boolean),
  isActive (boolean),
  lastLogin, lastActive,
  storeBanner: { url, publicId }
}
```

---

---

# 👤 USER DASHBOARD

The user dashboard is available at route `/dashboard`. Access requires:
1. User must be logged in (`isVerified: true`)
2. Account status must be `active` (approved by admin)

---

## Module 1: Dashboard Home (`/dashboard`)

### Purpose
Main overview screen with key statistics and earning summary.

### Data Shown
- **Wallet Summary**: Available balance, total earnings, total withdrawals
- **Order Stats**: Total orders, pending orders, delivered orders, cancelled orders
- **Referral Stats**: Total referrals, active referrals, referral earnings
- **Recent Orders**: Last 5 orders with status badges
- **Recent Transactions**: Last 5 payment records
- **Quick Action Buttons**: Navigate to products, my orders, earnings, referrals

### API Calls
```
GET /api/orders/dashboard-stats    → order counts, recent orders
GET /api/payments/earnings/summary → wallet balance, earnings summary
GET /api/referrals/stats           → referral count, referral earnings
GET /api/auth/earning-stats        → overall earning statistics
```

---

## Module 2: Profile (`/dashboard/profile`)

### Purpose
Manage personal information, bank details, and avatar.

### Sections & Fields

**Personal Info:**
- First Name, Last Name, Username
- Email (read-only)
- Phone, WhatsApp Number
- Date of Birth, Gender, Profession
- Address, Area of Living

**Bank Details (for receiving withdrawals):**
- Bank Name
- Account Holder Name
- Account Number

**Avatar:**
- Upload photo (Cloudinary-stored)
- Default auto-generated via DiceBear API

**Security:**
- Change Password (current + new)

### API Calls
```
GET  /api/auth/me                        → fetch profile
PUT  /api/auth/update-profile            → update personal info + bank details
PUT  /api/auth/change-password           → change password
POST /api/users/:id/avatar               → upload avatar image
```

---

## Module 3: My Orders (`/dashboard/orders`)

### Purpose
View and track all orders placed by the user.

### Order Statuses

| Status | Meaning |
|--------|---------|
| `pending` | Order submitted, awaiting admin action |
| `accepted` | Order confirmed by admin |
| `processing` | Order being prepared |
| `shipped` | Order dispatched |
| `delivered` | Order received |
| `cancellation_requested` | User requested cancellation |
| `cancelled` | Order cancelled |
| `returned` | Product returned |
| `exchanged` | Product exchanged |

### Order Object Structure
```
Order {
  _id, orderNumber,
  items: [{ product, seller, name, price, quantity, image, color, size, sku,
            itemPersonalEarning, itemReferrerEarning }],
  subtotal, totalAmount, deliveryCharge,
  sellerEarning, referrerEarning, adminProfit,
  status, paymentStatus, paymentMethod,
  shippingAddress: { fullName, phone, whatsapp, addressLine1, city, state, postalCode, country },
  referrer (User),
  createdAt, updatedAt
}
```

### API Calls
```
GET /api/orders/my-orders     → list all user's orders
GET /api/orders/:id           → get single order details
PUT /api/orders/:id/cancel    → request order cancellation
```

---

## Module 4: My Earnings (`/dashboard/earnings`)

### Purpose
View earnings history, wallet balance, and track payments.

### Earnings Flow

```
User places order (via their referral or their store)
    ↓
On order DELIVERED status → Earnings calculated and added to wallet
    ↓
Admin manually processes withdrawal → Payment marked as completed
    ↓
User sees updated wallet balance
```

### Earning Sources
1. **Personal Earning**: Fixed amount per product sold through user's link/store
2. **Referral Earning**: Commission when someone the user referred places an order
3. **Level Rewards**: Multi-level referral bonus (`levelRewards` map on Product)

### Payment Types
| Type | Meaning |
|------|---------|
| `deposit` | Money added to wallet |
| `purchase` | Money deducted for purchase |
| `refund` | Refunded amount |
| `referral_reward` | Reward from referral |
| `withdrawal` | Withdrawal to bank |

### API Calls
```
GET /api/payments/earnings/summary  → wallet balance, total earnings, withdrawals
GET /api/payments/my-history        → full payment history
GET /api/payments/my-payments       → payment records
```

---

## Module 5: Referrals (`/dashboard/referrals`)

### Purpose
Track referral network, share referral code, and view rewards.

### How Referral System Works

```
User gets unique referralCode (e.g., "YEPAB3XY")
    ↓
User shares code with friends
    ↓
Friend signs up using this code → Referral record created
    ↓
Friend places order → Referrer gets `referralEarning` per product sold
    ↓
Multi-level: If referral refers more people, original user earns level rewards
```

### Key Data
- **Referral Code**: Unique code per user (format: `YEP` + last 3 chars of ID + 2 random chars)
- **Referral Level**: User's network depth level (default 1)
- **Total Referrals**: Count of people referred

### Referral Object
```
Referral {
  _id,
  referrer (User), referred (User),
  referralCode, status: ['pending', 'completed', 'cancelled'],
  rewardAmount, rewardPaid, rewardPaidAt, completedAt
}
```

### API Calls
```
GET /api/referrals/my-referrals    → list of people user referred
GET /api/referrals/stats           → total count, earnings stats
GET /api/referrals/validate/:code  → check if a referral code is valid
```

---

## Module 6: Products (`/dashboard/products`)

### Purpose
Browse the product catalog and view product details including earning info.

### Product Object
```
Product {
  _id, name, slug, description,
  price, comparePrice,
  images: [{ url, publicId }],
  sizeChart: { url, publicId },
  domain (Category), category (Category), subCategory, childSubCategory,
  stock, sku,
  personalEarning,   ← How much user earns per sale
  referralEarning,   ← How much referrer earns per sale
  levelRewards (Map), ← Level-based bonus amounts
  colors, sizes, tags, specifications,
  approvalStatus: ['pending', 'approved', 'rejected'],
  isActive, isFeatured,
  views, sales, likes, rating: { average, count },
  createdBy (User)
}
```

### API Calls
```
GET  /api/products              → list all products (with filters, search, pagination)
GET  /api/products/:id          → single product detail
POST /api/products/:id/like     → like/unlike a product
```

---

## Module 7: My Store (`/dashboard/store`)

### Purpose
Setup and manage user's personal store profile (shown on their public store page).

### Store Object
```
Store {
  _id, user (User),
  storeName, slug (unique URL),
  slogan, description,
  logo: { url, publicId },
  banner: { url, publicId },
  contactEmail, phoneNumber,
  socialLinks: { facebook, instagram, whatsapp, tiktok, youtube, customDomain },
  customFields: [{ label, value }],   ← Used for "Add More Stores" entries
  isActive, theme: { primaryColor, secondaryColor }
}
```

### API Calls
```
GET    /api/stores/my-store         → get own store
PUT    /api/stores/my-store         → update store info
POST   /api/stores/my-store/logo    → upload logo image
DELETE /api/stores/my-store/logo    → remove logo
POST   /api/stores/my-store/banner  → upload banner image
DELETE /api/stores/my-store/banner  → remove banner
GET    /api/stores/:slug            → view any store by URL slug
```

---

## Module 8: Inventory & Categories (`/dashboard/inventory`, `/dashboard/categories`)

### Purpose
These are UI tabs within the dashboard for managing product categories and inventory views (primarily for store owners, but visible to users too).

---

## Module 9: Support / Contact (`/dashboard/contact`)

### Purpose
Users can send messages to admins. Full real-time chat supported via Socket.IO.

### Message Object
```
Message {
  _id, sender (User or null), isGuest, guestInfo: { name, email, sessionId },
  senderModel: ['User', 'Admin', 'Guest'],
  subject, message, isRead, isDelivered,
  replies: [{ sender, senderModel, message, isRead, createdAt }],
  attachments: [{ url, publicId, filename }]
}
```

### API Calls
```
POST /api/messages/                  → send new message to admin
GET  /api/messages/my-messages       → list all my conversation threads
GET  /api/messages/:id               → get single thread with replies
POST /api/messages/:id/reply         → reply to a thread
PUT  /api/messages/:id/read          → mark as read
DELETE /api/messages/:id             → delete message
```

### Socket.IO Events (Real-time)
| Event Name | Direction | When |
|-----------|-----------|------|
| `new_admin_message` | Server → Client | When admin replies |
| `admin_reply` | Server → Guest | When admin replies to guest |

---

---

# 🛡️ ADMIN DASHBOARD

Access at `/admin`. Requires role: `admin`, `super_admin`, `manager`, `editor`, `author`, or `writer`. Uses **JWT + role-based authorization** on every API endpoint.

---

## Admin Module 1: Dashboard Stats (`/admin/dashboard`)

### Purpose
High-level platform overview.

### Data Shown
- Total users, new users (last 7 days, last 30 days)
- Total orders, revenue
- Total products, active stores
- Pending user approvals
- Earnings breakdown

### API Calls
```
GET /api/admin/stats              → total counts for all entities
GET /api/admin/earnings/stats     → earnings overview
GET /api/admin/earnings/users     → per-user earnings data
GET /api/admin/report             → downloadable CSV report
```

---

## Admin Module 2: User Management (`/admin/users`)

### Purpose
View, search, manage and approve/reject user accounts.

### Key Workflows

**Approval Workflow:**
```
User Registers → accountStatus: "pending_approval"
    ↓
Admin views pending users list
    ↓
Admin approves → accountStatus: "active" → User gains dashboard access
Admin rejects  → accountStatus: "rejected" → User sees rejection screen
```

**Other Actions:**
- Toggle user active/inactive (`isActive`)
- Update accountStatus (suspend, deactivate)
- Delete user (soft delete or permanent)
- Upload user avatar
- View user stats

### API Calls
```
GET    /api/users                    → list all users (paginated, filterable)
GET    /api/users/stats              → user count statistics
GET    /api/users/:id                → single user detail
POST   /api/users                    → create user manually
PUT    /api/users/:id                → update user
DELETE /api/users/:id                → soft delete
DELETE /api/users/:id/permanent      → permanent delete
POST   /api/users/:id/avatar         → upload avatar
PATCH  /api/users/:id/toggle-status  → toggle isActive
PATCH  /api/users/:id/account-status → change accountStatus
GET    /api/admin/users/pending      → list only pending_approval users
PUT    /api/admin/users/:id/status   → approve / reject
```

---

## Admin Module 3: Order Management (`/admin/orders`)

### Purpose
View all orders, update statuses, and assign delivery charges.

### Key Workflow
```
User places order → status: "pending"
    ↓
Admin reviews order
    ↓
Admin can: accept → processing → shipped → delivered
           OR: cancel
    ↓
On "delivered": earnings are auto-calculated and distributed to:
  - User (sellerEarning)
  - Referrer (referrerEarning)
  - Admin (adminProfit)
```

### Delivery Charge
Admin can manually set a delivery charge after order is placed (field: `deliveryCharge`). This updates the final `totalAmount`.

### API Calls
```
GET /api/orders                           → list all orders (filterable)
GET /api/orders/stats/overview            → order counts by status
PUT /api/orders/:id/status                → update order status
PUT /api/admin/orders/:id/delivery-charge → set delivery charge
```

---

## Admin Module 4: Payment & Earnings Management (`/admin/payments`, `/admin/earnings`)

### Purpose
Review, confirm, and process user earnings and withdrawals.

### Withdrawal Workflow
```
Admin reviews user earnings (GET /api/admin/users/earnings)
    ↓
Admin creates withdrawal record for user manually
    ↓
Admin uploads screenshot of bank transfer
    ↓
Admin confirms payment → user wallet balance updated
```

### API Calls
```
GET  /api/payments/admin/all                    → all payments list
GET  /api/payments/admin/users/earnings         → user earnings overview
POST /api/payments/admin/create-withdrawal      → create single withdrawal
POST /api/payments/admin/bulk-withdrawals       → bulk process withdrawals
PUT  /api/payments/admin/:paymentId/confirm     → confirm payment
PUT  /api/payments/admin/:paymentId/cancel      → cancel payment
POST /api/payments/admin/:paymentId/screenshot  → upload proof screenshot
```

---

## Admin Module 5: Product Management (`/admin/products`, `/admin/product-approvals`)

### Purpose
Add products to the platform, manage the catalog, and approve store owner products.

### Approval Flow (for Store Owner Products)
```
Store Owner creates product → approvalStatus: "pending"
    ↓
Admin reviews at /admin/product-approvals
    ↓
Approve → approvalStatus: "approved" (product goes live)
Reject  → approvalStatus: "rejected" (with reason)
```

### API Calls
```
GET    /api/products                        → list all products
GET    /api/products/:id                    → single product
POST   /api/products                        → create product
PUT    /api/products/:id                    → update product
DELETE /api/products/:id                    → delete product
POST   /api/products/:id/images             → upload images
DELETE /api/products/:id/images/:publicId   → delete image
POST   /api/products/:id/size-chart         → upload size chart
DELETE /api/products/:id/size-chart         → remove size chart
GET    /api/admin/products/pending          → list pending approval products
GET    /api/admin/products/approved         → list approved products
PATCH  /api/admin/products/:id/approve      → approve product
PATCH  /api/admin/products/:id/reject       → reject product
DELETE /api/admin/products/:id              → delete product
PATCH  /api/admin/products/:id/toggle-status → toggle isActive
```

---

## Admin Module 6: Store Management (`/admin/stores`, `/admin/store-owners`)

### Purpose
View and control all stores on the platform.

### API Calls
```
GET   /api/stores                   → list all stores
GET   /api/stores/:slug             → view store by slug
GET   /api/stores/user/:userId      → get store by user ID
PATCH /api/stores/:storeId/toggle   → enable/disable store
```

---

## Admin Module 7: Support / Messages (`/admin/messages`)

### Purpose
Full-featured inbox to read and reply to all user and guest messages.

### Features
- Real-time updates via Socket.IO (`new_admin_message` event)
- Separate threads per user/guest
- Admin can see all message threads and unread counts
- Two types of senders: authenticated `User` and `Guest` (anonymous website visitor)

### API Calls
```
GET  /api/messages/admin/all     → all message threads
GET  /api/messages/admin/stats   → unread counts, totals
GET  /api/messages/:id           → get single thread
POST /api/messages/:id/reply     → reply to user message
DELETE /api/messages/:id         → delete thread
```

---

## Admin Module 8: Queries (`/admin/queries`)

### Purpose
View and respond to Contact Us form submissions from the public website.

### Query Object
```
Query {
  _id, name, email, phone,
  queryType: ['General', 'StoreRelated'],
  storeConcept, subject, message,
  status: ['Pending', 'In Progress', 'Resolved'],
  createdAt
}
```

### API Calls
```
GET /api/queries               → list all queries (admin only)
PUT /api/queries/:id/resolve   → mark as resolved
DELETE /api/queries/:id        → delete query
```

---

## Admin Module 9: Referrals (`/admin/referrals`)

### Purpose
View the full referral network across all users.

### API Calls
```
GET /api/referrals/all     → all referral records (admin only)
```

---

## Admin Module 10: Categories (`/admin/categories`, `/admin/category-approvals`)

### Purpose
Manage product category hierarchy (Domain → Category → Subcategory → Child Subcategory).

### API Calls
```
GET    /api/categories             → list all categories
POST   /api/categories             → create category
PUT    /api/categories/:id         → update category
DELETE /api/categories/:id         → delete category
```

---

## Admin Module 11: Blogs (`/admin/blogs`)

### Purpose
Create, edit, and publish blog articles for the public site.

### API Calls
```
GET    /api/blogs         → list all blogs
POST   /api/blogs         → create blog
PUT    /api/blogs/:id     → update blog
DELETE /api/blogs/:id     → delete blog
```

---

## Admin Module 12: Vendor Management (`/admin/vendors` via `adminRoutes`)

### Purpose
Create and manage store owner (vendor) accounts.

### API Calls
```
POST   /api/admin/vendors         → create vendor (with banner image)
GET    /api/admin/vendors         → list all vendors
PUT    /api/admin/vendors/:id     → update vendor info
DELETE /api/admin/vendors/:id     → delete vendor
```

---

## Admin Module 13: Settings (`/admin/settings`)

### Purpose
Configure platform-wide settings (commissions, features, etc.).

### API Calls
```
GET /api/settings          → get all settings
PUT /api/settings          → update settings
```

---

---

# 🏪 VENDOR DASHBOARD

The Vendor (Store Owner) Dashboard is for users with role `store_owner`. They have access to both the standard **User Dashboard** and additional **Vendor-specific** capabilities.

---

## Vendor Access Rights

- Role: `store_owner`
- Can **create products** (they go to `approvalStatus: "pending"` until admin approves)
- Can **manage their own products** (update/delete)
- Can **view their own orders** and analytics
- Cannot access the Admin Dashboard

---

## Vendor Module 1: My Products

### Purpose
Store owners manage their own product catalog.

### Workflow
```
Vendor creates product (name, price, images, SKU, category, personalEarning, etc.)
    ↓
Product is created with approvalStatus: "pending"
    ↓
Admin reviews and approves/rejects it
    ↓
If approved → Product visible in public catalog
```

### API Calls
```
GET    /api/vendor/products         → get own products
POST   /api/products                → create new product
PUT    /api/products/:id            → update own product
DELETE /api/products/:id            → delete own product
POST   /api/products/:id/images     → upload product images
```

---

## Vendor Module 2: My Orders

### Purpose
View orders received through the vendor's store products.

### API Calls
```
GET /api/vendor/orders    → orders that include vendor's products
```

---

## Vendor Module 3: Analytics

### Purpose
Sales and performance data for the vendor's store.

### API Calls
```
GET /api/vendor/analytics    → views, sales, revenue, top products
```

---

## Vendor Module 4: Store Profile

Same as the User Dashboard's "My Store" module. Vendors use the same Store model.

---

---

# 📡 Real-Time: Socket.IO

The backend runs a Socket.IO server on the same HTTP port.

### Current Events

| Event | Fired By | Listened By | Purpose |
|-------|----------|-------------|---------|
| `new_admin_message` | Server (on new user message) | Admin dashboard | Show new message badge without page reload |
| `admin_reply` | Server (on admin reply) | User / Guest chat widget | Show admin reply instantly in chat window |
| `new_notification` | Server | User dashboard | Push notifications |

### Connection
```
Flutter: Socket.IO client connects to ws://[SERVER_HOST]:5000
         with credentials (for authenticated sessions)
```

---

# 📁 Complete API Reference Summary

| Prefix | Module |
|--------|--------|
| `/api/auth` | Authentication (login, register, OTP, profile) |
| `/api/users` | Admin: User CRUD |
| `/api/admin` | Admin: Stats, earnings, vendor, product approvals |
| `/api/products` | Product catalog |
| `/api/orders` | Order management |
| `/api/payments` | Payments, earnings, withdrawals |
| `/api/referrals` | Referral system |
| `/api/stores` | Store profiles |
| `/api/messages` | Support messaging (user ↔ admin) |
| `/api/queries` | Contact Us form submissions |
| `/api/categories` | Product categories |
| `/api/blogs` | Blog posts |
| `/api/vendor` | Vendor-specific data (products, orders, analytics) |
| `/api/notifications` | Push notifications |
| `/api/reviews` | Product reviews |
| `/api/settings` | Platform settings |
| `/api/roles` | Role management |
| `/api/upload` | Generic file upload |

---

> [!IMPORTANT]
> **Authentication**: All private endpoints require a `Bearer <JWT>` token in the `Authorization` header, OR the `token` cookie sent automatically on web. For Flutter, use the `Authorization: Bearer <token>` header after login.

> [!NOTE]
> **Image Storage**: All images (avatars, product images, banners, payment screenshots) are stored on **Cloudinary** and served as URLs. The app never stores images locally on the server.

> [!TIP]
> **Pagination**: Most list endpoints accept `?page=1&limit=10` query parameters. Filter endpoints also support `?status=pending`, `?role=user`, `?search=keyword`, etc.
