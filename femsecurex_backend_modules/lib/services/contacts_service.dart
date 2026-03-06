
import 'package:cloud_firestore/cloud_firestore.dart';

class ContactService {

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> addContact(String userId, Map<String, dynamic> contact) async {
    await _firestore
        .collection("users")
        .doc(userId)
        .collection("contacts")
        .add(contact);
  }
}
