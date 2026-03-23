class AIJobMatcher {
  static Map<String, dynamic> matchSkills({
    required List<String> jobSkills,
    required List<String> freelancerSkills,
  }) {
    // Convert to lowercase for safe comparison
    List<String> job = jobSkills.map((e) => e.toLowerCase()).toList();
    List<String> freelancer = freelancerSkills
        .map((e) => e.toLowerCase())
        .toList();

    // Find exact matches
    List<String> matchedSkills = job
        .where((skill) => freelancer.contains(skill))
        .toList();

    // Calculate percentage
    double matchPercentage = (matchedSkills.length / job.length) * 100;

    String recommendation;

    if (matchPercentage >= 80) {
      recommendation = "🔥 Perfect Match";
    } else if (matchPercentage >= 60) {
      recommendation = "⭐ Strong Match";
    } else if (matchPercentage >= 40) {
      recommendation = "👍 Moderate Match";
    } else {
      recommendation = "❌ Weak Match";
    }

    return {
      "matchedSkills": matchedSkills,
      "percentage": matchPercentage.toStringAsFixed(1),
      "recommendation": recommendation,
    };
  }
}
