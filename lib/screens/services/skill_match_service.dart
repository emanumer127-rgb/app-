import 'notification_service.dart';

class SkillMatchService {
  /// Calculates a detailed match between user skills and project required skills.
  /// Returns a map with 'matchCount', 'percentage', and 'recommendation'.
  static Map<String, dynamic> calculateDetailedMatch(
    List<String> userSkills,
    List<String> projectSkills,
  ) {
    if (userSkills.isEmpty || projectSkills.isEmpty) {
      return {"matchCount": 0, "percentage": 0, "recommendation": "Low Match"};
    }

    int matchCount = 0;
    Set<String> userSkillSet = userSkills
        .map((s) => s.toLowerCase().trim())
        .toSet();

    for (String skill in projectSkills) {
      if (userSkillSet.contains(skill.toLowerCase().trim())) {
        matchCount++;
      }
    }

    double percentage = (matchCount / projectSkills.length) * 100;
    int roundedPercentage = percentage.round().clamp(0, 100);

    return {
      "matchCount": matchCount,
      "percentage": roundedPercentage,
      "recommendation": getRecommendation(roundedPercentage),
    };
  }

  /// Calculates just the match score percentage.
  static int calculateMatchScore(
    List<String> userSkills,
    List<String> projectSkills,
  ) {
    return calculateDetailedMatch(userSkills, projectSkills)["percentage"]
        as int;
  }

  /// Provides exhibition-ready recommendation labels.
  static String getRecommendation(int score) {
    if (score >= 80) return "Highly Recommended";
    if (score >= 50) return "Moderate Match";
    return "Low Match";
  }

  /// Keep for backward compatibility or more descriptive reasons.
  static String getMatchReason(int score) {
    if (score >= 80) return "Perfect match for your skillset!";
    if (score >= 50) return "Strong alignment with project goals.";
    return "Consider upskilling for this role.";
  }

  /// Sophisticated matching for Client viewing Freelancers.
  static int calculateFreelancerMatch(
    Map<String, dynamic> project,
    Map<String, dynamic> freelancer,
  ) {
    List<String> reqSkills = List<String>.from(project['requiredSkills'] ?? []);
    List<String> freeSkills = List<String>.from(freelancer['skills'] ?? []);
    int score = calculateMatchScore(freeSkills, reqSkills);

    // Auto-trigger notification if match is very high
    if (score >= 90) {
      NotificationService.sendNotification(
        title: "Perfect Match Found!",
        body: "A freelancer matches 90%+ of your project requirements.",
        recipientRole: 'client',
      );
    }

    return score;
  }
}
