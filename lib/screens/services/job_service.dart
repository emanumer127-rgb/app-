import 'package:cloud_firestore/cloud_firestore.dart';

class JobService {
  static Future<void> postJob({
    required String title,
    required String description,
    required dynamic budget,
    required List<String> skills,
    required String clientId,
    required String clientName,
  }) async {
    await FirebaseFirestore.instance.collection("jobs").add({
      "title": title,
      "description": description,
      "budget": budget,
      "requiredSkills": skills,
      "clientId": clientId,
      "clientName": clientName,
      "postedAt": FieldValue.serverTimestamp(),
      "status": "open",
    });
  }
}
