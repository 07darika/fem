# FemSecureX

AI-powered women safety mobile app (Flutter).

## Structure

- **femsecurex_flutter_frontend** – Flutter app (UI, SOS, voice/eye safety)
- **femsecurex_backend_modules** – Services (Firebase, location, SOS, auth)
- **femsecurex_ai_modules** – AI (voice panic, danger prediction, TFLite)

## Setup

1. Install [Flutter](https://flutter.dev/docs/get-started/install).
2. Clone and open the repo:
   ```bash
   git clone https://github.com/YOUR_USERNAME/femsecurex.git
   cd femsecurex
   ```
3. Run the app:
   ```bash
   cd femsecurex_flutter_frontend
   flutter pub get
   flutter run
   ```

## Firebase

- Add your `google-services.json` to `femsecurex_flutter_frontend/android/app/` and ensure `lib/firebase_options.dart` matches your project (or run `flutterfire configure`).

## License

Private / All rights reserved.
