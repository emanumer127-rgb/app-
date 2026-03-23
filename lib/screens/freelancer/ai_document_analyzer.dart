class AIDocumentAnalyzer {
  static Map<String, dynamic> analyze(
    String documentText, {
    String? fileName,
    int? fileSize,
  }) {
    int score = 0;

    // 1️⃣ Word Count / Size Heuristic
    int wordCount = documentText.trim().isEmpty
        ? 0
        : documentText.split(RegExp(r'\s+')).length;

    if (wordCount > 0) {
      if (wordCount > 1500)
        score += 20;
      else if (wordCount > 800)
        score += 15;
      else
        score += 5;
    } else if (fileSize != null) {
      // Fallback for non-text files (PDF/DOCX) using size (KB)
      double sizeKB = fileSize / 1024;
      if (sizeKB > 500)
        score += 40;
      else if (sizeKB > 100)
        score += 30;
      else
        score += 20;
    }

    // 2️⃣ Headings / Structure Detection
    if (documentText.contains("Introduction") ||
        (fileName?.toLowerCase().contains("cv") ?? false))
      score += 10;
    if (documentText.contains("Conclusion") ||
        (fileName?.toLowerCase().contains("resume") ?? false))
      score += 10;
    if (documentText.contains("References") ||
        (fileName?.toLowerCase().contains("portfolio") ?? false))
      score += 10;

    // 3️⃣ Keyword Analysis
    List<String> keywords = [
      "market",
      "strategy",
      "analysis",
      "research",
      "customer",
      "branding",
      "theory",
      "concept",
      "flutter",
      "dart",
      "firebase",
      "development",
    ];

    int keywordMatches = 0;
    String lowerText = documentText.toLowerCase();
    String lowerFileName = fileName?.toLowerCase() ?? "";

    for (var word in keywords) {
      if (lowerText.contains(word) || lowerFileName.contains(word)) {
        keywordMatches++;
      }
    }

    score += (keywordMatches * 5).clamp(0, 40);

    // 4️⃣ Bonus Points for specific file types and name length
    if (fileName?.endsWith(".pdf") ?? false) score += 10;
    if (fileName?.endsWith(".docx") ?? false) score += 10;
    if ((fileName?.length ?? 0) > 15) score += 10; // Professional lengthy name

    // 5️⃣ Final Badge Logic
    String badge;
    if (score >= 85) {
      badge = "AI Verified Expert";
    } else if (score >= 70) {
      badge = "Silver Expert";
    } else if (score >= 50) {
      badge = "Technical Pro";
    } else if (score >= 35) {
      badge = "Rising Talent";
    } else {
      badge = "Beginner";
    }

    return {
      "score": score,
      "badge": badge,
      "wordCount": wordCount,
      "fileName": fileName,
    };
  }
}
