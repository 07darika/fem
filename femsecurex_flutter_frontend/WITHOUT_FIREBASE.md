# Using FemSecureX Without Firebase

You can run and use the app **without** creating or configuring Firebase.

## Run the app

```powershell
cd "c:\final app\femsecurex_flutter_frontend"
flutter pub get
flutter run
```

No Firebase login, no `google-services.json`, and no `firebase_options.dart` are required.

---

## What works without Firebase

| Feature | Works? |
|--------|--------|
| Splash → Get Started → Home | Yes |
| SOS button | Yes – gets your location and shows it on screen |
| Location (pin icon) | Yes – same as SOS, shows coordinates |
| Voice panic (mic) | Yes – if the model loads; otherwise shows a message |
| Fall detection | Yes |
| Fake call | Yes |
| Get Started (name) | Yes – no login server needed |

---

## What happens when you tap SOS

- The app gets your **current location** (you must allow location permission).
- If Firebase is **not** configured: it shows your **coordinates** on screen (e.g. `Location: 12.3456, 78.9012. Configure Firebase to send alerts to contacts.`). You can share that location manually (screenshot, message, etc.).
- If Firebase **is** configured later: SOS will also save the alert to Firestore so you can build a backend/dashboard.

---

## Summary

- **No Firebase needed** to install, run, or use the app.
- **No steps** to do for Firebase if you want to use it without Firebase.
- Add Firebase later only if you want cloud SOS alerts or phone OTP login.
