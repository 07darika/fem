import 'package:cloud_firestore/cloud_firestore.dart';

class SOSService {
  Future<void> sendSOS(String userId, double lat, double lng) async {
    try {
      final firestore = FirebaseFirestore.instance;
      await firestore.collection("sos_alerts").add({
        "user": userId,
        "latitude": lat,
        "longitude": lng,
        "time": DateTime.now(),
      });
    } catch (e) {
      // Firebase not configured or offline - log locally
      throw Exception("Firebase not configured. Configure Firebase to enable SOS alerts.");
    }
  }
}
