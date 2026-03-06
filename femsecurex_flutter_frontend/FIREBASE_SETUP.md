# Connect Firebase to FemSecureX

## 1. Create a Firebase project

1. Go to [Firebase Console](https://console.firebase.google.com/).
2. Click **Add project** (or use an existing project).
3. Enter a name (e.g. `FemSecureX`), follow the steps, then **Create project**.

## 2. Install FlutterFire CLI

In PowerShell:

```powershell
dart pub global activate flutterfire_cli
```

Ensure the global cache is on your PATH. If the `flutterfire` command is not found, add:

```powershell
$env:Path += ";$env:USERPROFILE\AppData\Local\Pub\Cache\bin"
```

## 3. Log in to Firebase

```powershell
firebase login
```

Sign in with your Google account in the browser.

## 4. Configure the Flutter app

From the **Flutter app** folder:

```powershell
cd "c:\final app\femsecurex_flutter_frontend"
flutterfire configure
```

- Select your Firebase project (or create one).
- Select **Android** (and iOS/Web if you use them).
- Use the default app name or choose one.
- **Android package name:** keep `com.example.femsecurex_flutter_frontend` (or change it in `android/app/build.gradle.kts` if you use something else).

This will:

- Create/update the **Android** app in Firebase.
- Download **google-services.json** into `android/app/`.
- Generate **lib/firebase_options.dart** with your config.

## 5. Enable Firestore (for SOS alerts)

1. In [Firebase Console](https://console.firebase.google.com/) → your project.
2. Go to **Build** → **Firestore Database**.
3. Click **Create database** → start in **test mode** (for development), choose a region, then **Enable**.

## 6. (Optional) Enable Phone Auth

If you want real OTP login later:

1. In Firebase Console → **Build** → **Authentication**.
2. Click **Get started** → **Sign-in method** → **Phone** → **Enable** → **Save**.

## 7. Turn on Firebase in the app

After `flutterfire configure` has created `lib/firebase_options.dart`, update `lib/main.dart` so Firebase starts with the app.

At the top of `main.dart`, add the imports:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
```

Replace the `main` function with:

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(FemSecureX());
}
```

## 8. Run the app

```powershell
flutter clean
flutter pub get
flutter run
```

SOS alerts will be written to the `sos_alerts` collection in Firestore.
