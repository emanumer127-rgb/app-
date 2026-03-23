class JobMatchService {
  /// Calculate match score between freelancer skills and job requirements
  /// Returns a value between 0 and 100
  static double calculateMatchScore(
    List<String> freelancerSkills,
    List<String> jobRequiredSkills,
  ) {
    if (jobRequiredSkills.isEmpty) return 100.0;

    int matchCount = 0;

    // Count matching skills
    for (String skill in jobRequiredSkills) {
      if (freelancerSkills.any(
        (freelancerSkill) =>
            freelancerSkill.toLowerCase() == skill.toLowerCase(),
      )) {
        matchCount++;
      }
    }

    // Calculate percentage
    return (matchCount / jobRequiredSkills.length) * 100;
  }

  /// Get matching jobs for a freelancer based on their skills
  static List<Map<String, dynamic>> getMatchingJobs(
    List<String> freelancerSkills,
    List<Map<String, dynamic>> allJobs,
  ) {
    List<Map<String, dynamic>> matchingJobs = [];

    for (Map<String, dynamic> job in allJobs) {
      final requiredSkills = List<String>.from(job['requiredSkills'] ?? []);

      // Calculate match score
      final matchScore = calculateMatchScore(freelancerSkills, requiredSkills);

      // Only include jobs with at least 30% skill match
      if (matchScore >= 30) {
        matchingJobs.add({
          ...job,
          'matchScore': matchScore,
          'matchPercentage': '${matchScore.toStringAsFixed(0)}%',
          'matchedSkills': _getMatchedSkills(freelancerSkills, requiredSkills),
          'missingSkills': _getMissingSkills(freelancerSkills, requiredSkills),
        });
      }
    }

    // Sort by match score (highest first)
    matchingJobs.sort(
      (a, b) =>
          (b['matchScore'] as double).compareTo(a['matchScore'] as double),
    );

    return matchingJobs;
  }

  /// Get list of skills that match
  static List<String> _getMatchedSkills(
    List<String> freelancerSkills,
    List<String> jobRequiredSkills,
  ) {
    return jobRequiredSkills
        .where(
          (skill) => freelancerSkills.any(
            (freelancerSkill) =>
                freelancerSkill.toLowerCase() == skill.toLowerCase(),
          ),
        )
        .toList();
  }

  /// Get list of skills that don't match
  static List<String> _getMissingSkills(
    List<String> freelancerSkills,
    List<String> jobRequiredSkills,
  ) {
    return jobRequiredSkills
        .where(
          (skill) => !freelancerSkills.any(
            (freelancerSkill) =>
                freelancerSkill.toLowerCase() == skill.toLowerCase(),
          ),
        )
        .toList();
  }

  /// Get jobs filtered by category and skills
  static List<Map<String, dynamic>> getJobsByCategory(
    List<String> freelancerSkills,
    List<Map<String, dynamic>> allJobs,
    String category,
  ) {
    final filtered = allJobs
        .where(
          (job) =>
              job['category']?.toString().toLowerCase() ==
              category.toLowerCase(),
        )
        .toList();

    return getMatchingJobs(freelancerSkills, filtered);
  }

  /// Get top recommended jobs
  static List<Map<String, dynamic>> getTopRecommendedJobs(
    List<String> freelancerSkills,
    List<Map<String, dynamic>> allJobs, {
    int limit = 5,
  }) {
    final matching = getMatchingJobs(freelancerSkills, allJobs);
    return matching.take(limit).toList();
  }

  /// Get stats about job matches
  static Map<String, dynamic> getMatchStats(
    List<String> freelancerSkills,
    List<Map<String, dynamic>> allJobs,
  ) {
    final matching = getMatchingJobs(freelancerSkills, allJobs);

    if (matching.isEmpty) {
      return {
        'totalJobs': allJobs.length,
        'matchingJobs': 0,
        'noMatchJobs': allJobs.length,
        'averageMatchScore': 0.0,
        'bestMatch': null,
      };
    }

    final avgScore =
        matching.fold<double>(0, (sum, job) => sum + job['matchScore']) /
        matching.length;

    return {
      'totalJobs': allJobs.length,
      'matchingJobs': matching.length,
      'noMatchJobs': allJobs.length - matching.length,
      'averageMatchScore': avgScore,
      'bestMatch': matching.isNotEmpty ? matching.first : null,
      'perfectMatches': matching
          .where((job) => job['matchScore'] == 100)
          .length,
    };
  }
}
