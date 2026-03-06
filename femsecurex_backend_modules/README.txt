
FemSecureX Backend Modules

This folder contains backend logic for the FemSecureX women safety app.

Modules:
- auth_service.dart → Firebase OTP login
- sos_service.dart → Send SOS alerts to Firestore
- location_service.dart → Get GPS location
- contacts_service.dart → Save emergency contacts
- fall_detection.dart → Detect phone fall using sensors
- panic_voice_ai.dart → TensorFlow Lite panic voice detection
- firebase_init.dart → Initialize Firebase

Add required dependencies in pubspec.yaml:

firebase_core
firebase_auth
cloud_firestore
geolocator
sensors_plus
tflite_flutter

Then import services into your Flutter UI screens.
