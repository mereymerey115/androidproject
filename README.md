# 🌸 Flora — a magical flower shop

**Flora** is a flower shop and bouquet studio app for **Android**, built with
Flutter. Pick flowers from the catalog, put together your own bouquet
(wrapping paper, ribbon, greeting card), place an order with courier
delivery or self pickup, and watch the delivery status change live.

---

## 📱 Screenshots

| Home | Dark theme | Bouquet studio |
|:---:|:---:|:---:|
| <img src="screenshots/home.png" width="220"/> | <img src="screenshots/dark.png" width="220"/> | <img src="screenshots/bouquet.png" width="220"/> |

| Flower catalog | Flower details | Choose flowers |
|:---:|:---:|:---:|
| <img src="screenshots/catalog.png" width="220"/> | <img src="screenshots/detail.png" width="220"/> | <img src="screenshots/flowers.png" width="220"/> |

| Filled bouquet | Checkout | Sign in |
|:---:|:---:|:---:|
| <img src="screenshots/bouquet_filled.png" width="220"/> | <img src="screenshots/checkout.png" width="220"/> | <img src="screenshots/signin.png" width="220"/> |

| Order summary | Order placed | Orders & tracking |
|:---:|:---:|:---:|
| <img src="screenshots/order_summary.png" width="220"/> | <img src="screenshots/order_done.png" width="220"/> | <img src="screenshots/orders.png" width="220"/> |

| Profile |
|:---:|
| <img src="screenshots/profile.png" width="220"/> |

> Screenshots were taken on the Android emulator (Pixel 10a, API 37).

---

## ✨ Features

- **Flower catalog** with 8 flowers (Sweet Rose, Sunshine Tulip, Fairy Peony,
  Little Daisy, Dreamy Lavender, Moonlight Lily, Golden Sunflower,
  Magic Orchid). Real photos come from the
  [iNaturalist API](https://api.inaturalist.org/v1/docs/), with a
  local copy in `assets/images/flowers/` for offline use.
- **Search with debounce** and **filters**, pull-to-refresh, and
  *Loading → Success → Error + Retry* states.
- **Flower details** with a `Hero` photo animation and an
  **Add to Bouquet** button.
- **Bouquet studio**: choose how many stems of each flower, the wrapping
  paper, the ribbon and a greeting card. The bouquet is drawn live with
  `CustomPainter` (`BouquetPreview`).
- **Greeting card** editor with your own message.
- **Checkout**: courier delivery (1 500 ₸) or free self pickup.
- **Orders** with a live **delivery tracker**: *preparing → on the way →
  delivered*, then the client confirms *received*.
- **Favourite flowers** with a live badge in the navigation bar.
- **Profile**: sign up / log in. The password is stored only as a
  **PBKDF2-SHA256** hash (210 000 iterations, random salt); the session is kept
  in **Android KeyStore** through `flutter_secure_storage`.
- **Dark / light theme**, saved on disk and loaded before the first frame.
- **Deep links**: `flora://bouquet` opens the bouquet studio,
  `flora://flower/<id>` opens a flower (e.g. `flora://flower/rose`).
- **Falling petals** animation and a custom splash screen and app icon.
- **Responsive layout**: bottom navigation on phones, wider layout on
  tablets / desktop (max width 1200).

---

## ✅ Exam criteria → where to find them

| Criterion | Where in the code |
|---|---|
| Folder structure `models/ providers/ services/ screens/ widgets/ theme/` | `lib/` |
| 3+ connected screens, Navigator | `main_screen.dart` → `flower_detail_screen.dart`, `bouquet_screen.dart` → `checkout_screen.dart` |
| Hero / Pull-to-Refresh | `flower_card.dart`, `flower_detail_screen.dart`, `home_screen.dart` |
| Single store with `ChangeNotifier` | `providers/flora_store.dart` |
| Real-time sync (badges update at once) | navigation badges in `main_screen.dart` |
| HTTP requests to a REST API | `services/api_service.dart` (iNaturalist) |
| Loading → Success → Error + Retry | `home_screen.dart`, `widgets/common.dart` |
| Data saved on disk with `jsonEncode` | favourites, orders, accounts (`flora_store.dart`) |
| Kill App & Restart | theme, profile, favourites and orders come back |
| ⭐ `flutter_secure_storage` + password hashing | `services/auth_service.dart` |
| ⭐ Deep linking | `main.dart`, `AndroidManifest.xml` (`flora://`) |
| ⭐ Live search with debounce | `FloraStore.search` |
| ⭐ CustomPainter / animations | `bouquet_preview.dart`, `petal_animation.dart`, `delivery_tracker.dart` |
| ⭐ Splash screen and app icon | `flutter_native_splash`, `flutter_launcher_icons` |

---

## 🗂 Architecture

```
lib/
├── main.dart                     # prefs + session before runApp, Provider, deep links
├── models/
│   ├── flower.dart
│   ├── bouquet.dart              # order, delivery stages, fromJson / toJson
│   └── user.dart
├── providers/
│   └── flora_store.dart          # the only ChangeNotifier store
├── services/
│   ├── api_service.dart          # catalog + iNaturalist photos (http)
│   └── auth_service.dart         # PBKDF2 hash, secure session
├── screens/
│   ├── main_screen.dart          # navigation + badges
│   ├── home_screen.dart
│   ├── flower_detail_screen.dart
│   ├── bouquet_screen.dart
│   ├── greeting_card_screen.dart
│   ├── checkout_screen.dart
│   ├── orders_screen.dart
│   ├── favorites_screen.dart
│   └── profile_screen.dart
├── widgets/
│   ├── bouquet_preview.dart      # bouquet drawn with CustomPainter
│   ├── delivery_tracker.dart     # animated delivery status
│   ├── petal_animation.dart
│   ├── flower_card.dart
│   └── common.dart
└── theme/
    └── app_theme.dart            # light and dark theme
```

---

## 📦 Dependencies

| Package | Why |
|---|---|
| `provider` | global state (`ChangeNotifier`) |
| `http` | REST API requests |
| `shared_preferences` | theme, favourites, orders, accounts |
| `flutter_secure_storage` | session (Android KeyStore) |
| `cryptography` | PBKDF2-SHA256 password hash |
| `app_links` | deep links |
| `cupertino_icons` | icons |
| `flutter_native_splash` (dev) | splash screen |
| `flutter_launcher_icons` (dev) | app icon |
| `flutter_lints` (dev) | lint rules |

---

## 🚀 Run

Requirements: Flutter SDK, Android Studio with an Android emulator.

```bash
flutter pub get
flutter run          # pick the Android emulator
flutter test
```

Test the deep link on the emulator:

```bash
adb shell am start -a android.intent.action.VIEW -d "flora://flower/rose"
```

---

## 🔄 "Kill App & Restart" test

1. Switch to the dark theme, create a profile, add 2 flowers to favourites
   and place an order.
2. Close the app completely and open it again.
3. Theme, profile, favourites and orders are restored from disk, and the
   delivery tracker continues from the right stage.

---

## 🧪 Tests

`test/widget_test.dart` checks:
- a courier order goes *preparing → on the way → delivered* over time;
- confirming an order creates a new *received* order (the old object is not
  changed);
- `toJson → fromJson` keeps the delivery fields.

---

## 📷 Photo credits

Flower photos come from [iNaturalist](https://www.inaturalist.org). A copy of each is stored in
`assets/images/flowers/`, so the app shows them even without internet.

- Rose: (c) eec, some rights reserved (CC BY-NC), uploaded by eec
- Tulip: (c) kc8srg, some rights reserved (CC BY-NC), uploaded by kc8srg
- Peony: (c) Светлана Нестерова, some rights reserved (CC BY-NC), uploaded by Светлана Нестерова
- Daisy: (c) m.dolores paderne sa…, some rights reserved (CC BY-SA)
- Lavender: (c) epicnom, some rights reserved (CC BY-NC)
- Lily: (c) Dayne Galash, some rights reserved (CC BY-NC), uploaded by Dayne Galash
- Sunflower: (c) Emily Scherer, some rights reserved (CC BY-NC), uploaded by Emily Scherer
- Orchid: (c) Tom Heijnen, some rights reserved (CC BY), uploaded by Tom Heijnen
