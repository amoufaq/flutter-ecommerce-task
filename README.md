# E-Commerce Shop (Flutter)

A simple e-commerce mobile app built as a technical assessment for **ELKOOD**.  
It connects to the [Fake Store API](https://fakestoreapi.com) and covers authentication, product browsing, search, cart, and profile.

## Features

| Screen | What it does |
|--------|----------------|
| **Sign in / Sign up** | First screens on launch. Login via Fake Store `/auth/login`, register via `/users`. |
| **Shop (Home)** | Product grid with image & price, category filters, and client-side search. |
| **Product detail** | Full product info, pinned **Add to cart** button, Hero image transition. |
| **Cart** | View items, change quantities, remove items, see total. Persisted locally. |
| **Profile** | Shows logged-in user info (name, username, email) and sign out. |

## Requirements checklist (ELKOOD task)

| Requirement | Status | Notes |
|-------------|--------|-------|
| Sign up & sign in screens | Done | Auth required before entering the shop. |
| Products with images, price, search, detail | Done | Search filters title & description on the client. |
| Cart with save & view saved cart | Done | Cart auto-saves to `SharedPreferences` and restores on app reopen. |
| Profile with logged-in user data | Done | Reads session from local storage via `AuthCubit`. |
| Fake Store API | Done | Products, categories, auth endpoints. |
| Clean, readable code | Done | Feature folders, repositories, data sources. |
| Clear UX | Done | Loading, error + retry, empty states. |
| Animations | Partial | Hero transition from product list → detail. |
| Local storage (session survives app close) | Done | Auth session + cart persisted with `SharedPreferences`. |
| Bloc or GetX | Done | **flutter_bloc** (Cubit) for Home, Cart, Auth. |
| Third-party libraries allowed | Done | See dependencies below. |

### Fake Store API limitations (important)

- **Sign up** returns a mock user but does **not** persist on the server.
- **Sign in** only works with Fake Store demo users (e.g. `johnd` / `m38rmF$`).
- After sign out, accounts you created via sign up cannot log in again through the API — this is an API limitation, not an app bug.
- Session **does** persist if you close the app **without** signing out.

## Tech stack

- **Flutter** / **Dart**
- **flutter_bloc** + **equatable** — state management
- **dio** — HTTP client for Fake Store API
- **shared_preferences** — local storage (cart + auth session)
- **cached_network_image** — product images

## Architecture

```
lib/
├── app/                 # MaterialApp, theme, routing
├── core/                # Constants, errors, shared widgets
├── data/
│   ├── datasources/
│   │   ├── local/       # CartLocalDataSource, AuthLocalDataSource
│   │   └── remote/      # FakeStoreApiClient (Dio)
│   ├── models/          # Product, User, CartLine, …
│   └── repositories/    # Product, Cart, Auth repositories
└── features/
    ├── auth/            # Sign in, sign up, AuthCubit
    ├── home/            # Product list, search, categories
    ├── product_detail/
    ├── cart/
    └── profile/
```

### Design decisions

- **Repository pattern** — UI talks to repositories; repositories orchestrate remote/local data sources.
- **Cart persistence** — `CartLocalDataSource` stores cart lines as JSON; changes save automatically.
- **Auth persistence** — token + user saved locally; `AuthCubit.checkSession()` restores login on startup.
- **Search** — client-side filter on loaded products (no search API on Fake Store); works with category filter.
- **Auth gate** — app opens on Sign in; Home is shown only when authenticated.

## Getting started

### Prerequisites

- Flutter SDK (Dart `>=3.5.0`)
- Android Studio / Xcode emulator or a physical device

### Run

```bash
flutter pub get
flutter run
```

### Demo login (Fake Store)

| Username | Password |
|----------|----------|
| `johnd`  | `m38rmF$` |
| `mor_2314` | `83r5^_` |

More users: https://fakestoreapi.com/users

## Project structure highlights

- **`FakeStoreApiClient`** — GET products/categories, POST login/register.
- **`HomeCubit`** — loads products, category filter, search query.
- **`CartCubit`** — syncs with `CartRepository` for add/remove/quantity.
- **`AuthCubit`** — sign in, sign up, sign out, session restore.

## Challenges Encountered

While testing the release APK, the app failed with a DNS/host-lookup 
error when calling the Fake Store API — but the *same* build worked 
fine on the emulator and in debug mode on a physical device.

After isolating the variable (debug APK on the same device worked, 
release APK on the same device failed), I traced it to Android's 
build-variant manifest merging: Flutter's default template declares 
the `INTERNET` permission only in `android/app/src/debug/AndroidManifest.xml`, 
which is used for development but not merged into release builds. Since 
`android/app/src/main/AndroidManifest.xml` didn't declare the permission 
itself, release builds silently lost network access.

**Fix:** added `<uses-permission android:name="android.permission.INTERNET"/>` 
to the main manifest so it applies to all build variants.

## License

Private assessment project — not published to pub.dev.
