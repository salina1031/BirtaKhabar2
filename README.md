# BirtaKhabar

**Real-time Local News and Emergency Alert Mobile Application for Birtamode, Jhapa, Nepal**

Flutter + Firebase MVP as described in the final-year project report.

## Features

- Role-based auth (Resident / Admin)
- Real-time categorised news feed (Firestore streams)
- Emergency alerts with local notifications (Android)
- Community tip submission + admin moderation
- Local business directory with one-tap call
- Mock premium (hides ads)
- Admin dashboard: Approve Tips | Publish News | Broadcast Alerts | Manage Businesses
- Single codebase → Android + Web

## Prerequisites

- Flutter SDK ≥ 3.3.0
- Firebase project (Blaze plan recommended for Storage + future FCM)
- Android Studio / VS Code
- Chrome (for web)

## Quick Start

1. **Clone / open this folder**
   ```bash
   cd BirtaKhabar
   ```

2. **Create a Firebase project**
   - Go to https://console.firebase.google.com
   - Create project → enable **Authentication** (Email/Password)
   - Create **Firestore** database (start in production mode, then deploy rules)
   - Enable **Storage**
   - (Optional) Enable Cloud Messaging later

3. **Register apps**
   - Add Android app (package name e.g. `com.example.birtakhabar`) → download `google-services.json` → place in `android/app/`
   - Add Web app → copy the config

4. **Configure Flutter**
   ```bash
   flutter pub get
   ```
   Then either:
   - Run `flutterfire configure` (recommended), **or**
   - Manually edit `lib/firebase_options.dart` with your real `apiKey`, `appId`, `projectId`, etc.

5. **Deploy security rules**
   ```bash
   firebase deploy --only firestore:rules
   ```
   (Install Firebase CLI if needed: `npm i -g firebase-tools`)

6. **Create an admin user**
   - Register normally in the app
   - In Firebase Console → Firestore → `users` collection → set the user's `role` field to `"admin"`

7. **Run**
   ```bash
   flutter run                 # Android emulator / device
   flutter run -d chrome      # Web
   ```

## Project Structure

```
lib/
  main.dart
  firebase_options.dart
  models/          # User, Article, Alert, Tip, Business
  providers/       # AuthProvider, NewsProvider
  services/        # NotificationService
  screens/         # Auth, Resident tabs, Admin dashboard
  widgets/         # Category chips, Alert banner
```

## Notes / Limitations (MVP)

- Payments are mocked (toggle premium in Profile)
- Image upload on web is simplified
- No live FCM fan-out yet (local notifications only)
- No iOS build in this phase
- Create a composite index in Firestore if the tips query complains (status + timestamp)

## Team

Shristi Kharel, Prakriti Pathak, Naina Mishra, Nikesh Mishra, Riya Karki, Salina Bhattarai, Sagar Karki  
Supervisor: Darpan Subedi  
Balmiki Lincoln College / Lincoln University College – June 2026
