import 'package:cloud_firestore/cloud_firestore.dart';

class AIMatchingService {
  static Future<int> calculateMatchScore(
    List<dynamic> freelancerSkills,
    List<dynamic> projectSkills,
  ) async {
    int matchCount = 0;

    for (var skill in freelancerSkills) {
      if (projectSkills.contains(skill)) {
        matchCount++;
      }
    }

    if (projectSkills.isEmpty) return 0;

    int score = ((matchCount / projectSkills.length) * 100).toInt();

    return score;
  }

  static Future<void> updateProjectMatches(
    String projectId,
    List<dynamic> freelancerSkills,
    List<dynamic> projectSkills,
  ) async {
    int score = await calculateMatchScore(freelancerSkills, projectSkills);

    await FirebaseFirestore.instance.collection("jobs").doc(projectId).update({
      "matchScore": score,
    });
  }
}
