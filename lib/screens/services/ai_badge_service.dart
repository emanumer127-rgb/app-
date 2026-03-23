import 'package:cloud_firestore/cloud_firestore.dart';

class AIBadgeService {
  static Future<void> updateUserScore(String uid, int score) async {
    List<String> badges = [];

    if (score >= 80) {
      badges.add("AI Verified Expert");
    } else if (score >= 60) {
      badges.add("Rising Talent");
    } else {
      badges.add("Beginner");
    }

    await FirebaseFirestore.instance.collection("users").doc(uid).set({
      "aiScore": score,
      "badges": FieldValue.arrayUnion(badges),
      "badge": badges.first,
    }, SetOptions(merge: true));
  }

  static Future<void> updateBadge(
    String uid,
    String fileName,
    int score,
  ) async {
    // random selection ke liye ye list add karein
    List<String> badgeList = [
      "AI Verified",
      "Silver Expert",
      "Top Rated",
      "Rising Talent",
      "Technical Pro",
    ];
    String selectedBadge = (fileName.toLowerCase().contains('cv'))
        ? "Verified Professional"
        : (badgeList..shuffle()).first; // Isse har baar random badge aayega

    await FirebaseFirestore.instance.collection('users').doc(uid).update({
      'aiScore': score,
      'badges': FieldValue.arrayUnion([selectedBadge]),
      'isVerified': true,
      'lastAnalysis': DateTime.now(),
      'lastVerifiedAt': FieldValue.serverTimestamp(),
    });
  }
}
