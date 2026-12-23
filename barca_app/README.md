# barca_app — FC Barcelona Hub

This is the main runnable Flutter application inside the `fcbapp` repository. It combines **Firebase Authentication**, **Cloud Firestore**, and the **API-Sports Football API**.

## Features

- **Authentication (`lib/screens/login_screen.dart`):** Email/password login and account creation with Firebase Auth.
- **Live Match (`lib/services/api_service.dart` + `lib/models/match_model.dart`):** Fetches live or most recent finished FC Barcelona (`team=529`) fixtures from API-Sports with manual refresh and a 5-minute auto-refresh timer.
- **Standings:** Toggle between La Liga and Champions League tables with season stat summary cards.
- **Store & Tickets:** Order jerseys or book match/tour tickets via an interactive bottom sheet (seat tier + quantity + live total), generate a digital ticket dialog (`FCB-XXXX`), and manage orders in real time with Cloud Firestore (create, stream, delete).
- **Tactical Analysis:** 4-2-3-1 pitch formation, player ratings, performance metrics, strengths/weaknesses, and coach recommendation.

## Database (Cloud Firestore)

Orders and ticket bookings are stored in the `orders` collection:

- Merchandise: `userEmail`, `item`, `price`, `isTicket` (`false`), `createdAt`
- Tickets: `userEmail`, `item`, `matchName`, `tier`, `quantity`, `price`, `bookingCode`, `seat`, `gate`, `isTicket` (`true`), `createdAt`

## External API (API-Sports v3)

- Live: `GET https://v3.football.api-sports.io/fixtures?team=529&live=all`
- Fallback: `GET https://v3.football.api-sports.io/fixtures?team=529&season=2024`
- Header: `x-apisports-key: <YOUR_API_SPORTS_KEY>`

> **Note:** Team names, scores, and elapsed minute are parsed directly from the API response. Secondary display stats (possession, cards, penalties), standings, store catalog, and tactical analysis values are currently static sample data.

## Setup

1. Install packages:
   ```bash
   flutter pub get
   ```
2. Configure Firebase:
   - Run `flutterfire configure`, **or**
   - Copy `lib/firebase_options.example.dart` to `lib/firebase_options.dart` with your Firebase values, and place `google-services.json` at `android/app/google-services.json`.
   - Enable **Email/Password Authentication** and **Cloud Firestore** in your Firebase Console.
3. Set your API-Sports key:
   - Replace `YOUR_API_SPORTS_KEY` in `lib/services/api_service.dart` locally (do not commit your real key).
4. Run the app:
   ```bash
   flutter run
   ```

See the [root README](../README.md) for full project details and structure.
