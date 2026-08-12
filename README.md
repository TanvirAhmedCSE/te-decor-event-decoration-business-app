<div align="center">

<br/>

<img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" />
<img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" />
<img src="https://img.shields.io/badge/Provider-13B9FD?style=for-the-badge&logo=flutter&logoColor=white" />
<img src="https://img.shields.io/badge/REST_API-000000?style=for-the-badge&logo=fastapi&logoColor=white" />
<img src="https://img.shields.io/badge/Socket.IO-010101?style=for-the-badge&logo=socket.io&logoColor=white" />
<img src="https://img.shields.io/badge/JWT-000000?style=for-the-badge&logo=jsonwebtokens&logoColor=white" />
<img src="https://img.shields.io/badge/Cloudinary-3448C5?style=for-the-badge&logo=cloudinary&logoColor=white" />

<br/><br/>

# TE Decor — Event Decoration Business App

### Flutter Customer App + Flutter Admin Panel, built on a REST/Socket.IO backend

*Browse packages · Book events · Custom requests · Live chat · Reviews · Gallery — with a real-time admin dashboard to run the whole business.*

</div>

---

## Overview

TE Decor is a two-app Flutter ecosystem for an event decoration business, consuming a REST + Socket.IO API built and provided by a backend engineer:

| Component | Description | Built by |
|---|---|---|
| **Backend API** | Node.js/Express REST API + Socket.IO real-time chat, PostgreSQL via Prisma. Provided as a ready-made API — auth, endpoints, and docs handed off for integration. | Backend engineer (external) |
| **Customer App** | Flutter app for browsing packages, booking events, custom requests, live chat, reviews | **Me** |
| **Admin Panel** | Flutter (web-capable) dashboard for managing packages, bookings, gallery, chat, and analytics | **Me** |

My part of this project was the two Flutter apps — architecture, UI, state management, and wiring up every screen to the backend's auth flow, REST endpoints, and Socket.IO events. Both apps share the same MVVM + Provider architecture and talk to the same backend, deployed on Render (API + Socket.IO + Postgres via Neon).

---

## 1. Backend API (provided)

The backend was handed to me as a working API — I didn't build or maintain the server, database, or infra. It's included here only for context, since it defines the contracts (auth, endpoints, socket events) that both Flutter apps integrate with.

### What the API exposes

- **Auth (`/api/auth`)** — JWT-based: `register`, `verify-email` (OTP), `login`, `forgot-password`, `reset-password`, `change-password`, `logout`. Login returns a JWT (`{id, role}`) that both apps store and attach as a Bearer token on every request.
- **Packages (`/api/packages`)** — public list/search/filter, single package with reviews; admin CRUD with images
- **Gallery (`/api/gallery`)** — public list with category filter; admin bulk upload/delete
- **Categories (`/api/categories`)** — shared dropdown list used by both Packages and Gallery
- **Bookings (`/api/bookings`)** — customer create/view own bookings; admin view all + confirm/complete; status-guarded cancel
- **Custom Requests (`/api/custom-requests`)** — customer submits with images; admin accept/reject/complete
- **Reviews (`/api/reviews`)** — customer post rating+comment; public GET by package
- **Favorites (`/api/favorites`)** — add/remove/list
- **Profile (`/api/profile`)** — get/update own profile, avatar upload
- **Company (`/api/company`)** — public GET, admin PUT (about, contact, social links, logo)
- **Chat** — REST (`/api/chat`) for history + admin thread list, and a Socket.IO layer for real-time messaging (JWT verified on socket connect, room-based delivery per user, `send_message`/`typing`/`disconnect` events)

Both Flutter apps consume this API as-is: I didn't touch the database schema, server logic, or hosting — my job was building the client-side experience around it (session handling, request/response models, error states, image uploads, and the real-time chat UI on both socket events above).

> **Integration note:** `apiBase` / `socketUrl` are configured on the client side in `api_service.dart` for each app, pointing at the backend engineer's deployed instance.

---

## 2. Customer App 

A Flutter app for browsing, booking, and customizing event decoration packages, built with MVVM + Provider, integrating the backend's auth, REST APIs, and Socket.IO chat described above.

### Features

**Authentication & Onboarding**
- Email/password registration and login against the provided auth API, with JWT-based sessions
- Email verification with a 6-digit code (10-minute expiry)
- Forgot-password / reset-password via emailed reset code
- Session persisted locally with Hive; auto-restored on app relaunch
- Show/hide password toggle, inline loading and error states on every auth screen

**App Shell**
- Drawer + bottom navigation: Home, Packages, Custom Requests, Bookings, Chat, Gallery, Favorites, Reviews, Profile
- User avatar, name, and email shown in the drawer header
- App-wide toast notifications for success/error feedback
- Full-screen toggle for the chat tab, hiding the bottom nav while chatting

**Home** — company info card (logo, about, contact) with an auto-scrolling "services wheel", featured packages rail, latest-gallery preview grid, pull-to-refresh

**Packages** — search by title/description, category filter, favorite/unfavorite with optimistic UI, detail screen with image carousel + features list + booking form (event date & time, venue, guest count, optional note)

**Gallery** — category-filterable image grid, full-screen pinch-to-zoom viewer with swipe navigation

**Favorites** — dedicated list with the same quick-book flow as Packages

**My Bookings** — status filter (pending / confirmed / completed / cancelled), cancel a pending booking with confirmation

**Custom Requests** — submit event type, budget, date & time, venue, description, multiple inspiration images; list past requests with status filter and cancel option for pending ones

**Support Chat** — real-time 1:1 chat with the admin over the backend's Socket.IO layer, text and image messages, online/offline indicator, full-screen image viewer

**Reviews** — package selector dropdown, star-rating submission with optional comment, per-package review list

**Profile** — View / Edit / Change-password tabs, edit name/phone/avatar (multipart upload), logout with confirmation

---

### Screenshots

#### Customer App

##### Authentication
<table>
  <tr>
    <td align="center"><img src="app screenshots/customer app screenshots/create account decor/1.jpg" width="220"/></td>
    <td align="center"><img src="app screenshots/customer app screenshots/create account decor/2.jpg" width="220"/></td>
  </tr>
</table>

<table>
  <tr>
    <td align="center"><img src="app screenshots/customer app screenshots/login screen decor/1.jpg" width="220"/></td>
  </tr>
</table>

<table>
  <tr>
    <td align="center"><img src="app screenshots/customer app screenshots/reset password screen/1.jpg" width="220"/></td>
    <td align="center"><img src="app screenshots/customer app screenshots/reset password screen/2.jpg" width="220"/></td>
  </tr>
</table>

##### Home 
<table>
  <tr>
    <td align="center"><img src="app screenshots/customer app screenshots/home decor/1.jpg" width="220"/></td>
    <td align="center"><img src="app screenshots/customer app screenshots/home decor/2.jpg" width="220"/></td>
    <td align="center"><img src="app screenshots/customer app screenshots/home decor/3.jpg" width="220"/></td>
  </tr>
</table>

##### Browse & Book Packages
<table>
  <tr>
    <td align="center"><img src="app screenshots/customer app screenshots/packages/1.jpg" width="220"/></td>
    <td align="center"><img src="app screenshots/customer app screenshots/packages/2.jpg" width="220"/></td>
    <td align="center"><img src="app screenshots/customer app screenshots/packages/3.jpg" width="220"/></td>
  </tr>
</table>

##### Bookings 
<table>
  <tr>
    <td align="center"><img src="app screenshots/customer app screenshots/bookings/1.jpg" width="220"/></td>
  </tr>
</table>

##### Custom Requests
<table>
  <tr>
    <td align="center"><img src="app screenshots/customer app screenshots/custom requests/1.jpg" width="220"/></td>
    <td align="center"><img src="app screenshots/customer app screenshots/custom requests/2.jpg" width="220"/></td>
    <td align="center"><img src="app screenshots/customer app screenshots/custom requests/3.jpg" width="220"/></td>
    <td align="center"><img src="app screenshots/customer app screenshots/custom requests/4.jpg" width="220"/></td>
  </tr>
</table>

##### Gallery & Favorites
<table>
  <tr>
    <td align="center"><img src="app screenshots/customer app screenshots/gallery screen/1.jpg" width="220"/></td>
  </tr>
</table>

<table>
  <tr>
    <td align="center"><img src="app screenshots/customer app screenshots/favorites screen/1.jpg" width="220"/></td>
  </tr>
</table>

##### Chat & Reviews
<table>
  <tr>
    <td align="center"><img src="app screenshots/customer app screenshots/chat screen/1.jpg" width="220"/></td>
    <td align="center"><img src="app screenshots/customer app screenshots/reviews screen/1.jpg" width="220"/></td>
  </tr>
</table>

##### Profile
<table>
  <tr>
    <td align="center"><img src="app screenshots/customer app screenshots/profile screen/1.jpg" width="220"/></td>
    <td align="center"><img src="app screenshots/customer app screenshots/profile screen/2.jpg" width="220"/></td>
    <td align="center"><img src="app screenshots/customer app screenshots/profile screen/3.jpg" width="220"/></td>
  </tr>
</table>

---

### Tech Stack (Customer App)

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart) |
| State Management | Provider (`ChangeNotifier` ViewModels per screen, MVVM) |
| Networking | `http` via a centralized `apiFetch` helper, integrating the provided backend API |
| Real-time | `socket_io_client`, connecting to the provided Socket.IO server |
| Local Storage | Hive (session persistence) |
| Image Picking | `image_picker` |
| Auth | JWT session handling against the provided auth API |
| Media Storage | Cloudinary (server-side, via the provided upload endpoints) |
| Hosting | Backend hosted on Render by the backend engineer |

### Architecture

```
lib/
├── main.dart                          # App entry, MultiProvider, Hive init, session watch
├── core/
│   ├── network/api_service.dart       # apiFetch, ApiException, session-aware headers,
│   │                                  #   app-level socket bootstrap, date/category helpers
│   ├── session/session_manager.dart   # ChangeNotifier: token/user state, Hive persistence,
│   │                                  #   per-session Socket.IO lifecycle
│   └── theme/                         # Wine / gold / ivory editorial palette (Material3)
├── data/
│   ├── models/user_model.dart
│   └── repositories/                  # One repository per feature, thin wrappers over apiFetch
└── presentation/
    ├── auth/                          # login, register, verify_email, forgot/reset password
    ├── app_shell/                     # Drawer + bottom nav + page switch
    ├── home/ · packages/ · favorites/ · bookings/
    ├── custom_requests/                # List + create-form tabs
    ├── gallery/ · chat/ · reviews/ · profile/
    └── common/widgets/fullscreen_image_viewer.dart
```

**Session & Socket Lifecycle**
```
App Launch → SessionManager.init() loads token/user from Hive
    ├── Logged in  → initSocket() (auth: { token }) → AppShell
    └── Logged out → LoginScreen

Login    → saveSession() → persists to Hive + fresh initSocket()
Logout   → clearSession() → clears Hive/in-memory state + disposeSocket()
```

**Auth Flow**
```
LoginScreen ──┬── Create account ──→ RegisterScreen ──→ VerifyEmailScreen ──→ back to Login
              └── Forgot password ─→ ForgotPasswordScreen ──→ ResetPasswordScreen ──→ back to Login
```

**Booking Flow**
```
Packages / Favorites / Package Detail → "Book" opens bottom-sheet form
    → ViewModel.createBooking() → POST /bookings → toast → sheet closes
```

### Integration Notes

- No public admin-register endpoint on the provided API by design — the admin role is set by the backend engineer directly
- `apiBase`/`socketUrl` are currently fixed in `api_service.dart`; move to `--dart-define` build-time config before shipping to multiple environments
- Backend runs on Render's free tier — expect a cold-start delay after inactivity

---

## 3. Admin Panel 

A Flutter admin dashboard — the toolset event decoration businesses use to run their storefront: company profile, decor packages, gallery, bookings, custom requests, reviews, and live customer chat, plus real-time business analytics. Integrates the same provided backend API and Socket.IO server as the customer app.

### Features

**Authentication**
- Admin-only login (role verified against the account via the provided auth API; non-admin accounts rejected)
- Forgot password → emailed reset code → reset password flow
- Session persisted locally (token + user), restored automatically on relaunch
- Socket connection opened on login/session-restore, torn down on logout

**Dashboard** — KPI cards (total revenue, total bookings, pending bookings, custom requests, average rating, total reviews); revenue calculated only from confirmed/completed bookings

**Company Profile** — edit business name, about, contact info, social links (Facebook/Instagram/WhatsApp), comma-separated services list, logo upload with live preview

**Packages** — add packages (title, price, category, featured flag, description, up to 8 images), inline edit dialog, delete with confirmation, table with thumbnail/price/category/featured badge

**Gallery** — bulk upload (up to 20 images) with category and caption, full-screen swipeable viewer, delete with confirmation

**Bookings** — status-filterable table (All/Pending/Confirmed/Completed/Cancelled), per-row customer/package/event date/venue/guests/status, one-tap Confirm → Complete or Cancel

**Custom Requests** — status-filterable table with budget/date/venue/description/reference images (full-screen viewer), Accept/Reject pending, Complete/Cancel accepted

**Reviews** — table with star rating, comment, date; delete with confirmation

**Real-Time Chat** — thread list with search by name/phone, live Socket.IO messaging with instant delivery and thread reordering, text and image messages, full-screen image viewer

**Analytics** — revenue trend bar chart (Daily/Weekly/Monthly), booking & custom request status breakdowns with progress bars, top 5 packages by booking count and revenue, revenue by category

**Shared UI** — custom sidebar navigation shell with active-state highlighting and toasts, consistent `AppColors`/`AppTextStyles`/`AppTheme` design system, reusable full-screen pinch-to-zoom image viewer

---

### Screenshots

#### Admin Panel

##### Authentication
<table>
  <tr>
    <td align="center"><img src="app screenshots/admin panel screenshots/log in/1.png" width="700"/></td>
  </tr>
</table>

<table>
  <tr>
    <td align="center"><img src="app screenshots/admin panel screenshots/reset password/1.png" width="700"/></td>
  </tr>
  <tr>
    <td align="center"><img src="app screenshots/admin panel screenshots/reset password/2.png" width="700"/></td>
  </tr>
</table>

##### Dashboard
<table>
  <tr>
    <td align="center"><img src="app screenshots/admin panel screenshots/dashboard/1.png" width="700"/></td>
  </tr>
</table>


##### Company Profile
<table>
  <tr>
    <td align="center"><img src="app screenshots/admin panel screenshots/company profile/1.png" width="700"/></td>
  </tr>
</table>

##### Packages
<table>
  <tr>
    <td align="center"><img src="app screenshots/admin panel screenshots/packages/1.png" width="700"/></td>
  </tr>
</table>

##### Gallery
<table>
  <tr>
    <td align="center"><img src="app screenshots/admin panel screenshots/gallery/1.png" width="700"/></td>
  </tr>
</table>

##### Bookings
<table>
  <tr>
    <td align="center"><img src="app screenshots/admin panel screenshots/bookings/1.png" width="700"/></td>
  </tr>
</table>

##### Custom Requests
<table>
  <tr>
    <td align="center"><img src="app screenshots/admin panel screenshots/custom requests/1.png" width="700"/></td>
  </tr>
  <tr>
    <td align="center"><img src="app screenshots/admin panel screenshots/custom requests/2.png" width="700"/></td>
  </tr>
</table>

##### Reviews
<table>
  <tr>
    <td align="center"><img src="app screenshots/admin panel screenshots/reviews/1.png" width="700"/></td>
  </tr>
</table>

##### Chat
<table>
  <tr>
    <td align="center"><img src="app screenshots/admin panel screenshots/chat/1.png" width="700"/></td>
  </tr>
</table>

##### Analytics
<table>
  <tr>
    <td align="center"><img src="app screenshots/admin panel screenshots/analytics/1.png" width="700"/></td>
  </tr>
</table>

---

### Tech Stack (Admin Panel)

| Layer | Technology |
|---|---|
| Framework | Flutter (Dart) |
| State Management | Provider (`ChangeNotifier` view models, MVVM) |
| Networking | `http` (REST), integrating the provided backend API |
| Real-Time | `socket_io_client`, connecting to the provided Socket.IO server |
| Local Persistence | `shared_preferences` (session token + user) |
| File Uploads | `file_picker` (logo, package images, gallery images) |
| Date Formatting | `intl` |
| Backend | Provided REST + Socket.IO API (Node.js, Express, Prisma, PostgreSQL/Neon, Cloudinary) — hosted on Render by the backend engineer |

### Architecture

```
lib/
├── main.dart                              # App entry, session bootstrap, theme, root routing
├── core/
│   ├── network/api_service.dart           # apiFetch (REST + multipart), category cache,
│   │                                       #   date formatting, app-level socket singleton
│   ├── session/session_manager.dart       # ChangeNotifier: token/user persistence,
│   │                                       #   socket lifecycle, login/logout state
│   └── theme/                             # AppColors, AppTextStyles, AppTheme
├── data/
│   └── repositories/                      # One repository per feature, wraps apiFetch
└── presentation/
    ├── auth/                              # Login / Forgot / Reset, single card, form-switching
    ├── app_shell/                         # Sidebar nav + page switcher + toast host
    ├── dashboard/ · company/ · packages/ · gallery/
    ├── bookings/ · custom_requests/ · reviews/ · chat/
    ├── analytics/
    └── common/widgets/fullscreen_image_viewer.dart
```

Every feature module follows the same **MVVM** shape: `Screen` (StatelessWidget wiring a `ChangeNotifierProvider`) → `ViewModel` (`ChangeNotifier`, holds loading/error/data state, calls the repository) → `Repository` (thin wrapper around `apiFetch`, talking to the provided backend).

**Auth & Session Flow**
```
App Launch → SessionManager.init() loads saved token/user
    ├── No saved session   → LoginScreen
    └── Saved session found → initSocket() → AppShell

Login  → AuthRepository.login() verifies role == "admin" → saveSession() → AppShell
Logout → AppShellRepository.logout() → clearSession() → LoginScreen
```

**Chat Flow**
```
ChatViewModel.init() → listens on session socket 'receive_message' → loadThreads()
Send → socket.emitWithAck('send_message', {receiverId, text}) → ack clears input
     → 'receive_message' appends to open thread + reorders sidebar list
```

### Notes

- Backend runs on Render's free tier — first request after inactivity may be slow while the server spins back up
- Only accounts with `role: "admin"` can sign in; non-admin accounts are rejected client-side (in addition to server-side checks on the provided API)
- Currency throughout the app is formatted as Bangladeshi Taka (৳), comma-grouped

---

## Getting Started

> Note: These apps require the backend API to be running/reachable. The backend is a separately provided service — see `apiBase`/`socketUrl` config in each app.

### Customer App

```bash
git clone https://github.com/TanvirAhmedCSE/te-decor-event-decoration-business-app.git
cd event_decorator_customer_app_mvvm_provider
flutter pub get
# update apiBase and socketUrl in lib/core/network/api_service.dart
flutter run
```

### Admin Panel

```bash
git https://github.com/TanvirAhmedCSE/te-decor-event-decoration-business-app.git
cd events_decorator_admin_mvvm_provider
flutter pub get
# update apiBase and socketUrl in lib/core/network/api_service.dart
flutter run
```

---

## License

```
MIT License

Copyright (c) 2026 TanvirAhmedCSE

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND.
```

---

<div align="center">

Made with ❤️ and Flutter by **[TanvirAhmedCSE](https://github.com/TanvirAhmedCSE)**
*(Flutter Customer App + Admin Panel — backend API integrated, not built by me)*

*If you like this project, give it a ⭐ on GitHub!*

</div>
