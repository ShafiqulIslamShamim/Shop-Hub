# Shop Hub

<div align="center">

  <img src="assets/app icon/Foreground.png" alt="Shop Hub Logo" width="120" height="120" />
  <br/>
  <br/>
  
**A Firebase (free tier) marketplace app with User and Admin roles**
  
[![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?style=flat-square&logo=android)](https://www.android.com/)
[![Platform](https://img.shields.io/badge/Platform-iOS-000000?style=flat-square&logo=apple)](https://www.apple.com/ios/)
[![Platform](https://img.shields.io/badge/Platform-Web-4285F4?style=flat-square&logo=google-chrome&logoColor=white)](https://www.google.com/)
[![License](https://img.shields.io/badge/License-All%20Rights%20Reserved-red?style=flat-square)](LICENSE)

</div>

## Overview

**Shop Hub** is a role-based marketplace app for Android, iOS and Web, built entirely on the
Firebase Spark (free) plan. Customers browse a live catalog, choose product variants, build a cart,
place a delivery pin on an OpenStreetMap map and track their orders. Administrators manage
products, verify payments, update order statuses and edit payment instructions — all from the same
app.

Authentication and data use Firebase Auth and Cloud Firestore; Analytics and Crashlytics provide
usage and crash reporting. Maps use OpenStreetMap tiles, so there is no paid API key or billing
dependency. Amounts are shown in Bangladeshi Taka (৳).

## Features

### Customers

- Email/password sign up and sign in with friendly error messages.
- Sign in with Google (federated Firebase Auth) on Android, iOS and Web.
- Browse the live catalog without signing in; sign in is required to add to cart and order.
- Live, searchable product catalog streamed from Firestore.
- Product details with image gallery, colour/size variants, quantity stepper and stock awareness.
- Variant-aware cart with subtotal and live item count.
- Delivery location picker with tap-to-pin map and GPS current-location support.
- Saved default delivery location in **Account → My Location**, reused automatically at checkout.
- Checkout with **Pay now** (bKash / Nagad / Bank Transfer) or **Cash on Delivery** (unpaid until confirmed).
- Order list and detailed order view with delivery map, payment and status information.
- Light/dark Material 3 themes following the system setting.

### Administrators

- Create, edit and delete products, including image URLs, variants and stock status.
- View all customer orders in real time.
- Verify payments by toggling orders between Pending and Paid.
- Move orders through Processing → Shipped → Delivered → Cancelled.
- Edit payment instructions, methods and receiving numbers live from the app.

### Platform

- Single Flutter codebase for Android, iOS and Web.
- Riverpod state management with live Firestore streams.
- Firebase Analytics and Crashlytics wired at app startup.
- Firestore Security Rules enforce roles and ownership on the server.
- OpenStreetMap maps with `geolocator`; no paid map key required.
- Cached network images and shared loading/error/empty states.

## License

© 2026 Shafiqul Islam Shamim. **All rights reserved.** This repository is proprietary: no license
or permission is granted to use, copy, modify or distribute the software without prior written
permission from the copyright holder. See [LICENSE](LICENSE) for the full terms.
