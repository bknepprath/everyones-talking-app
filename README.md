# Everyone's Talking

Minimal cross-platform (Android/iOS) global chat app built with **Flutter + Firebase (Firestore)**.

## APK quickstart (Windows)

From PowerShell in this project folder:

```bash
.\scripts\00_bootstrap_flutter.ps1
.\scripts\01_setup_firebase.ps1
.\scripts\02_deploy_backend.ps1
.\scripts\03_build_apk.ps1
```

The APK will be at `build/app/outputs/flutter-apk/app-release.apk`.

## What you get

- **Single main screen**: real-time scrolling global chat
- **Anonymous auth** on launch (used for paywall + reactions)
- **Bottom banner** with:
  - Profile (edit display name)
  - Shop (buy Coins — MVP stub using Firestore increments)
  - Subscribe (Pay-to-Chat)

## Monetization & access rules (MVP)

- **Read-only mode**: anyone can view the chat for free (Firestore read rule allows public read).
- **Pay-to-Chat**: sending messages requires an active subscription.
  - MVP implementation uses `users/{uid}.isSubscriber == true`.
  - In production, set this flag only after **verified** App Store / Play subscription receipts.
- **Currencies**:
  - **Likes**: free for subscribers (adds weight +1)
  - **Coins**: purchased; spending **1 Coin adds weight +3** (equivalent to 3 Likes)

## Viral mechanics (MVP)

- **Like animation**: the Like button triggers a pop/burst effect.
- **Pinned threshold**: when a message reaches **weight >= 25**, it becomes eligible for pinning.
- **Decay & hype**: pinned messages have a `pinnedUntil` timer:
  - When pinned, each Like extends by **+20s**
  - Each Coin boost extends by **+60s**
- **Visual evolution** (based on weight):
  - \(>= 10\): glow
  - \(>= 25\): pulsing gradient
  - \(>= 50\): rainbow animated background

## Prereqs

- Flutter (recent stable)
- A Firebase project

## Setup (Firebase)

### 1) Create a Firebase project

In the Firebase Console:

- Enable **Authentication → Sign-in method → Anonymous**
- Create **Firestore Database** (production or test mode; you'll apply rules next)

### 2) Add apps (Android + iOS)

Add both platforms in Firebase:

- **Android** package name suggestion: `com.example.everyonesTalking`
- **iOS** bundle id suggestion: `com.example.everyonesTalking`

Download the config files and place them:

- Android: `android/app/google-services.json`
- iOS: `ios/Runner/GoogleService-Info.plist`

### 3) Generate FlutterFire config

From this project folder:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

This generates a real `lib/firebase_options.dart`. Replace the stub currently in this repo.

### 4) Firestore rules

In Firebase Console → Firestore → Rules, paste the contents of `firestore.rules`.

## Backend (Cloud Functions)

This project uses Cloud Functions to enforce:

- Subscription gating (Pay-to-Chat)
- Moderation (profanity/taboo filtering) before broadcast
- Server-authoritative reactions + pinned decay extension
- Server-maintained author stats

### Local dev

```bash
cd functions
npm i
npm run build
```

Deploy:

```bash
firebase deploy --only functions
```

### Functions included (MVP)

- `sendMessage(text)`
- `likeMessage(messageId)`
- `boostWithCoin(messageId)`
- `grantCoinsDev(amount)` (dev-only)
- `setSubscriberDev(value)` (dev-only)

## Setup (Flutter project files)

This repo contains `lib/` + `pubspec.yaml`, but not the platform folders.
Generate them once:

```bash
flutter create .
flutter pub get
```

## Run

```bash
flutter run
```

## Firestore data model

- `users/{uid}`
  - `displayName`: string
  - `coins`: number
  - `isSubscriber`: bool
- `global_chat/{autoId}`
  - `uid`: string
  - `displayName`: string
  - `text`: string
  - `likes`: number
  - `coinBoosts`: number
  - `weight`: number (Likes + 3 * CoinBoosts)
  - `createdAt`: server timestamp

