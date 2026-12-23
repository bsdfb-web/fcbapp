# FC Barcelona Hub (`fcbapp` / `barca_app`)

A Flutter mobile application for FC Barcelona fans built with **Firebase Authentication**, **Cloud Firestore**, and the **API-Sports Football API**.

> **Note:** The active, runnable Flutter application is located inside the [`barca_app/`](barca_app/) subdirectory. The outer root directory contains an earlier draft without Firebase configuration files.

## Project Idea

FC Barcelona Hub gives fans a single mobile app to sign in with an account, check live or recent FC Barcelona match updates, browse team standings and tactical analysis, and place merchandise orders or book match/stadium tour tickets persisted in the cloud.

## Main Features

- **User Authentication (`LoginScreen`):** Email and password sign-in and account registration powered by Firebase Auth, with form validation, loading indicators, error feedback, and sign-out.
- **Live Match Hub (`Live` tab):** Fetches live FC Barcelona fixture data (or falls back to the latest finished match from the season), supports manual refresh and automatic 5-minute polling, and displays match score, minute, and match statistics.
- **Standings & Overview (`Standings` tab):** Displays summary cards (goals scored, goals conceded, win rate) and a toggleable standings table for **La Liga** and the **Champions League**.
- **Store & Ticket Booking (`Store` tab):**
  - Browse jerseys (Home/Away) and book match/tour tickets (El Clasico, Camp Nou Stadium Tour) with full-screen image previews.
  - Interactive bottom sheet modal for choosing seat tier (`Standard`, `Premium`, `VIP`), selecting ticket quantity (`1–6`), and calculating total price.
  - Generates a digital ticket dialog with a randomized booking code (`FCB-XXXX`), seat, gate, and QR icon.
  - Real-time list of saved orders and tickets synced with Cloud Firestore, including delete support.
- **Tactical Analysis (`Analysis` tab):** Displays a 4-2-3-1 pitch formation, player MVP ratings, tactical performance progress bars, strengths/weaknesses, and coach recommendation cards.

## Database Integration

The app uses **Firebase** for authentication and persistent cloud storage:

- **Firebase Authentication (`firebase_auth`):** Handles email/password login, registration, current user session lookup, and logout.
- **Cloud Firestore (`cloud_firestore`):** Stores merchandise orders and ticket bookings in the `orders` collection:
  - **Merchandise order fields:** `userEmail`, `item`, `price`, `isTicket` (`false`), `createdAt`.
  - **Ticket booking fields:** `userEmail`, `item`, `matchName`, `tier`, `quantity`, `price`, `bookingCode`, `seat`, `gate`, `isTicket` (`true`), `createdAt`.
  - Uses a `StreamBuilder<QuerySnapshot>` ordered by `createdAt` (descending) for real-time updates and supports deleting saved orders.

## External API Integration

Match data is fetched in `barca_app/lib/services/api_service.dart` using the `http` package from **API-Sports (Football v3)**:

- **Live fixtures endpoint:** `GET https://v3.football.api-sports.io/fixtures?team=529&live=all`
- **Fallback season endpoint:** `GET https://v3.football.api-sports.io/fixtures?team=529&season=2024`
- **Authentication header:** `x-apisports-key: <YOUR_API_SPORTS_KEY>`
- **Response handling:** Checks HTTP status codes and API error maps, selects the active live fixture or the most recent finished match (`FT`, `AET`, `PEN`), and parses team names, scores, and elapsed minutes via `MatchModel.fromJson`.

> **Current data note:** Team names, scores, and match minute come directly from the API-Sports response. Secondary display values (match possession/cards/penalties in `MatchModel.fromJson`, league standings tables, store items, and tactical analysis ratings) are currently static sample values.

## Project Structure

```text
fcbapp/
├── barca_app/                          # Main runnable Flutter app (Firebase + API)
│   ├── android/app/                    # Place google-services.json here (gitignored)
│   ├── assets/images/                  # App background, logo, kits, and ticket images
│   ├── lib/
│   │   ├── firebase_options.example.dart  # Template for Firebase configuration
│   │   ├── main.dart                   # Firebase initialization & app entry point
│   │   ├── models/
│   │   │   └── match_model.dart        # MatchModel data class & JSON factory
│   │   ├── screens/
│   │   │   ├── login_screen.dart       # Firebase Auth login / sign-up UI
│   │   │   └── home_screen.dart        # 4-tab hub, booking modal & Firestore orders
│   │   └── services/
│   │       └── api_service.dart        # API-Sports HTTP client
│   ├── pubspec.yaml                    # Dependencies & asset declarations
│   └── README.md                       # App-level setup guide
├── lib/                                # Earlier draft (not wired to Firebase)
└── README.md
```

## Tech Stack

- **Flutter & Dart** (SDK `^3.13.7`)
- **Firebase:** `firebase_core`, `firebase_auth`, `cloud_firestore`
- **Networking:** `http`
- **Design:** Material 3 with FC Barcelona theme colors (`#004D98`, `#A50044`, `#EDBB00`)

## Setup & Running Instructions

### Prerequisites

- Flutter SDK installed (`dart` `^3.13.7`)
- An Android emulator, physical device, or web browser
- A **Firebase project** with **Email/Password Authentication** and **Cloud Firestore** enabled
- An **API-Sports** API key from [api-sports.io](https://api-sports.io/)

### 1. Clone the repository and enter `barca_app/`

```bash
git clone https://github.com/bsdfb-web/fcbapp.git
cd fcbapp/barca_app
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Configure Firebase

Private Firebase config files are intentionally excluded from Git via `.gitignore`. Set them up using either option:

- **Option A (Recommended — FlutterFire CLI):**
  ```bash
  flutterfire configure
  ```
  This generates `lib/firebase_options.dart` and `android/app/google-services.json`.

- **Option B (Manual):**
  1. Copy `lib/firebase_options.example.dart` to `lib/firebase_options.dart` and replace all placeholder values (`YOUR_ANDROID_API_KEY`, `YOUR_WEB_API_KEY`, `YOUR_PROJECT_ID`, etc.) with values from your Firebase project.
  2. Download `google-services.json` from the Firebase Console and place it at `barca_app/android/app/google-services.json`.

In the Firebase Console, make sure to enable:
- **Authentication → Sign-in method → Email/Password**
- **Firestore Database** (with appropriate security rules for testing/production)

### 4. Configure the API-Sports Key

Open `barca_app/lib/services/api_service.dart` and replace `YOUR_API_SPORTS_KEY` with your own API key (do **not** commit your real key to a public repository).

### 5. Run the app

```bash
flutter run
```

## Security Notes

- `barca_app/lib/firebase_options.dart` and `barca_app/android/app/google-services.json` are listed in `.gitignore` and excluded from version control.
- Use `barca_app/lib/firebase_options.example.dart` as the reference configuration template.
- Never commit private credentials or live API keys.
