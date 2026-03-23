import 'package:cloud_firestore/cloud_firestore.dart';

class TopMatchService {
  static Future<List<Map<String, dynamic>>> getTopProjectsForFreelancer(
    List<dynamic> freelancerSkills,
  ) async {
    final snapshot = await FirebaseFirestore.instance
        .collection("jobs")
        .where('status', whereIn: ['open', 'active'])
        .get();

    List<Map<String, dynamic>> matches = [];

    for (var doc in snapshot.docs) {
      final data = doc.data();
      List projectSkills = data.containsKey("requiredSkills")
          ? data["requiredSkills"]
          : (data.containsKey("skills") ? data["skills"] : []);

      int matchCount = 0;
      for (var skill in freelancerSkills) {
        if (projectSkills.any(
          (ps) => ps.toString().toLowerCase() == skill.toString().toLowerCase(),
        )) {
          matchCount++;
        }
      }

      int score = 0;
      if (projectSkills.isNotEmpty) {
        score = ((matchCount / projectSkills.length) * 100).toInt();
      }

      matches.add({
        "id": doc.id,
        "title": data["title"] ?? "Untitled Project",
        "budget": data["budget"] ?? "N/A",
        "category": data["category"] ?? "General",
        "matchScore": score,
      });
    }

    matches.sort((a, b) => b["matchScore"].compareTo(a["matchScore"]));
    return matches.take(5).toList();
  }

  static Future<List<Map<String, dynamic>>> getTopFreelancersForClient(
    List<dynamic> projectSkills,
  ) async {
    final snapshot = await FirebaseFirestore.instance
        .collection("users")
        .where(
          "role",
          isEqualTo: "Freelancer",
        ) // Usually capitalized in Firestore
        .get();

    List<Map<String, dynamic>> matches = [];

    for (var doc in snapshot.docs) {
      final data = doc.data();
      List freelancerSkills = data.containsKey("skills") ? data["skills"] : [];

      int matchCount = 0;
      for (var skill in projectSkills) {
        if (freelancerSkills.any(
          (fs) => fs.toString().toLowerCase() == skill.toString().toLowerCase(),
        )) {
          matchCount++;
        }
      }

      int score = 0;
      if (projectSkills.isNotEmpty) {
        score = ((matchCount / projectSkills.length) * 100).toInt();
      }

      final String name = data["name"]?.toString() ?? "Freelancer";
      final String nameLower = name.toLowerCase();

      // STRICT FILTERING: Hide dummy/test accounts to ensure a professional demo
      if (name.length < 4 ||
          nameLower.contains("test") ||
          nameLower.contains("demo") ||
          nameLower.contains("cgh") ||
          name == "Freelancer") {
        continue; // Skip this dummy user
      }

      matches.add({
        "id": doc.id,
        "name": name,
        "role": data["role"] ?? "Freelancer",
        "rating": data["rating"] ?? 4.5,
        "image": data["image"] ?? "",
        "matchScore": score,
      });
    }

    matches.sort((a, b) => b["matchScore"].compareTo(a["matchScore"]));
    return matches.take(10).toList();
  }
}
