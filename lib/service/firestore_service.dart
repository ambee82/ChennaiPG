import 'package:cloud_firestore/cloud_firestore.dart'
    show FieldValue, FirebaseFirestore;
import 'package:logger/logger.dart';

class FireStoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  Future<void> storeFireStroreUser({
    required String firstName,
    required String lastName,
    required String profileUrl,
    required String fcmToken,
    required bool lastSeen,
    required String userId,
    required String role,
  }) async {
    try {
      await _db.collection("appusers").doc(userId).set({
        "name": "$firstName $lastName",
        "profilePic": profileUrl,
        "isOnline": true,
        "lastSeen": FieldValue.serverTimestamp(),
        "fcmToken": fcmToken,
        "role": role
      });
    } catch (e) {
      Logger().e(e);
    }
  }

  Future<void> updateUserStatus(bool isOnline, String userId) async {
    try {
      await _db.collection("appusers").doc(userId).update({
        "isOnline": isOnline,
        "lastSeen": FieldValue.serverTimestamp(),
      });
    } catch (e) {
      Logger().e(e);
    }
  }

  
}
