import 'package:cloud_firestore/cloud_firestore.dart';

class AIRankingService {
  static List<Map<String, dynamic>> rankJobs(
    List<QueryDocumentSnapshot> jobsDocs,
    List<String> freelancerSkills,
  ) {
    List<Map<String, dynamic>> rankedJobs = [];

    List<String> freelancerSkillsLower = freelancerSkills
        .map((s) => s.toLowerCase())
        .toList();

    for (var doc in jobsDocs) {
      if (doc.data() == null) continue;

      var job = doc.data() as Map<String, dynamic>;
      job['id'] = doc.id; // Add document ID

      List<dynamic> requiredSkills = job['requiredSkills'] ?? [];

      List<String> matchedSkills = [];
      List<String> missingSkills = [];
      int matchCount = matchedSkills.length; // Will be set below

      for (var skill in requiredSkills) {
        String skillStr = skill.toString().trim();
        if (freelancerSkillsLower.contains(skillStr.toLowerCase())) {
          matchedSkills.add(skillStr);
        } else {
          missingSkills.add(skillStr);
        }
      }
      matchCount = matchedSkills.length;

      int matchScore = 0;
      if (requiredSkills.isNotEmpty) {
        matchScore = ((matchCount / requiredSkills.length) * 100).toInt();
      } else if (freelancerSkills.isNotEmpty) {
        matchScore = 50; // default decent score if no skills required
      }

      job['matchScore'] = matchScore;
      job['matchedSkills'] = matchedSkills;
      job['missingSkills'] = missingSkills;
      rankedJobs.add(job);
    }

    // Sort jobs descending by matchScore
    rankedJobs.sort(
      (a, b) => (b['matchScore'] as int).compareTo(a['matchScore'] as int),
    );

    return rankedJobs;
  }
}
