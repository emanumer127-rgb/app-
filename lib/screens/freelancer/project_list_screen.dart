// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'apply_proposal_screen.dart';
import '../state/app_state.dart';
import '../services/skill_match_service.dart';
import '../services/job_match_service.dart';
import '../services/auth_service.dart';
import '../services/ai_ranking_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class FreelancerProjectsPage extends StatefulWidget {
  const FreelancerProjectsPage({super.key});

  @override
  State<FreelancerProjectsPage> createState() => _FreelancerProjectsPageState();
}

class _FreelancerProjectsPageState extends State<FreelancerProjectsPage> {
  List<String> freelancerSkills = [];
  bool isLoading = true;
  String? currentUserId;
  String searchQuery = "";
  bool showOnlyAIRecommended = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserSkills();
  }

  Future<void> _loadUserSkills() async {
    try {
      final user = await AuthService.getCurrentUser();

      setState(() {
        currentUserId = user?.id;
        freelancerSkills = (user != null && user.skills.isNotEmpty)
            ? user.skills
            : AppState().userSkills;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Error loading user skills: $e');
      setState(() {
        freelancerSkills = AppState().userSkills;
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange.shade50,
      appBar: AppBar(
        title: const Text("Available Projects"),
        backgroundColor: Colors.orange,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection("jobs")
                  .where('status', whereIn: ['open', 'active'])
                  .snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                var jobs = snapshot.data!.docs;
                List<Map<String, dynamic>> matchedProjects =
                    AIRankingService.rankJobs(jobs, freelancerSkills);

                // Apply Search Filter and exclude 'cgh' or 'cggh' testing jobs
                if (searchQuery.isNotEmpty) {
                  matchedProjects = matchedProjects.where((p) {
                    final title = p['title'].toString().toLowerCase();
                    final category = (p['category'] ?? '')
                        .toString()
                        .toLowerCase();
                    return (title.contains(searchQuery.toLowerCase()) ||
                            category.contains(searchQuery.toLowerCase())) &&
                        !title.contains('cgh') &&
                        !title.contains('cggh');
                  }).toList();
                } else {
                  // Even if search is empty, filter out dummy testing jobs
                  matchedProjects = matchedProjects.where((p) {
                    final title = p['title'].toString().toLowerCase();
                    return !title.contains('cgh') && !title.contains('cggh');
                  }).toList();
                }

                // Apply AI Recommendation Toggle
                if (showOnlyAIRecommended) {
                  matchedProjects = matchedProjects
                      .where((p) => (p['matchScore'] ?? 0) > 0)
                      .toList();
                }

                if (matchedProjects.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 64, color: Colors.grey),
                        const SizedBox(height: 16),
                        const Text('No matching projects found'),
                        const SizedBox(height: 8),
                        const Text(
                          'Add more skills to see matching opportunities',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  );
                }

                return SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Professional Header
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.waving_hand,
                                  size: 28,
                                  color: Colors.orange.shade700,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    "Welcome back, Freelancer!",
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  size: 16,
                                  color: Colors.orange.shade700,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "${matchedProjects.length} matching ${matchedProjects.length == 1 ? 'opportunity' : 'opportunities'} found",
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 4,
                              children: [
                                Text(
                                  "Your Skills: ",
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 13,
                                  ),
                                ),
                                ...freelancerSkills
                                    .take(3)
                                    .map(
                                      (skill) => Chip(
                                        label: Text(skill),
                                        padding: EdgeInsets.zero,
                                        labelStyle: const TextStyle(
                                          fontSize: 11,
                                        ),
                                        backgroundColor: Colors.orange
                                            .withOpacity(0.2),
                                      ),
                                    ),
                                if (freelancerSkills.length > 3)
                                  Text(
                                    "+${freelancerSkills.length - 3} more",
                                    style: TextStyle(
                                      color: Colors.orange.shade700,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Search and Filter UI
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          children: [
                            TextField(
                              controller: _searchController,
                              onChanged: (value) =>
                                  setState(() => searchQuery = value),
                              decoration: InputDecoration(
                                hintText: "Search jobs or categories...",
                                prefixIcon: const Icon(
                                  Icons.search,
                                  color: Colors.orange,
                                ),
                                suffixIcon: searchQuery.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() => searchQuery = "");
                                        },
                                      )
                                    : null,
                                filled: true,
                                fillColor: Colors.white,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(15),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 0,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SwitchListTile(
                              title: const Text(
                                "Show AI Recommended Jobs Only",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black87,
                                ),
                              ),
                              subtitle: const Text(
                                "Only show jobs that match your skills",
                                style: TextStyle(fontSize: 12),
                              ),
                              value: showOnlyAIRecommended,
                              onChanged: (value) =>
                                  setState(() => showOnlyAIRecommended = value),
                              activeColor: Colors.orange,
                              contentPadding: EdgeInsets.zero,
                              secondary: Icon(
                                Icons.auto_awesome,
                                color: showOnlyAIRecommended
                                    ? Colors.purple
                                    : Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      // Projects List
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: matchedProjects.length,
                          itemBuilder: (BuildContext context, int index) {
                            final Map<String, dynamic> project =
                                matchedProjects[index];
                            final double matchScore =
                                (project['matchScore'] is num)
                                ? (project['matchScore'] as num).toDouble()
                                : 0.0;
                            // Assume these might be empty if dynamically parsed from jobs
                            final List<dynamic> matchedDyn =
                                project['matchedSkills'] ?? [];
                            final List<dynamic> missingDyn =
                                project['missingSkills'] ?? [];
                            final List<String> matchedSkills = matchedDyn
                                .map((e) => e.toString())
                                .toList();
                            final List<String> missingSkills = missingDyn
                                .map((e) => e.toString())
                                .toList();

                            return Card(
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            project["title"]!,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleLarge
                                                ?.copyWith(
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 6,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: matchScore >= 80
                                                    ? Colors.green.withOpacity(
                                                        0.1,
                                                      )
                                                    : (matchScore >= 50
                                                          ? Colors.orange
                                                                .withOpacity(
                                                                  0.1,
                                                                )
                                                          : Colors.grey
                                                                .withOpacity(
                                                                  0.1,
                                                                )),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                                border: Border.all(
                                                  color: matchScore >= 80
                                                      ? Colors.green
                                                      : (matchScore >= 50
                                                            ? Colors.orange
                                                            : Colors.grey),
                                                  width: 1.5,
                                                ),
                                              ),
                                              child: Row(
                                                mainAxisSize: MainAxisSize.min,
                                                children: [
                                                  Icon(
                                                    matchScore >= 80
                                                        ? Icons.verified
                                                        : Icons.analytics,
                                                    size: 14,
                                                    color: matchScore >= 80
                                                        ? Colors.green
                                                        : (matchScore >= 50
                                                              ? Colors.orange
                                                              : Colors.grey),
                                                  ),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    "${matchScore.toStringAsFixed(0)}% Match",
                                                    style: TextStyle(
                                                      color: matchScore >= 80
                                                          ? Colors
                                                                .green
                                                                .shade800
                                                          : (matchScore >= 50
                                                                ? Colors
                                                                      .orange
                                                                      .shade800
                                                                : Colors
                                                                      .grey
                                                                      .shade800),
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              SkillMatchService.getRecommendation(
                                                matchScore.toInt(),
                                              ),
                                              style: TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                                color: matchScore >= 80
                                                    ? Colors.green
                                                    : (matchScore >= 50
                                                          ? Colors.orange
                                                          : Colors.grey),
                                              ),
                                            ),
                                            if (freelancerSkills.any(
                                              (skill) =>
                                                  skill.toLowerCase() ==
                                                  (project["category"] ?? "")
                                                      .toString()
                                                      .toLowerCase(),
                                            ))
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  top: 8.0,
                                                ),
                                                child: Container(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.purple
                                                        .withOpacity(0.1),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          20,
                                                        ),
                                                    border: Border.all(
                                                      color: Colors.purple
                                                          .withOpacity(0.2),
                                                    ),
                                                  ),
                                                  child: Row(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Icon(
                                                        Icons.auto_awesome,
                                                        size: 14,
                                                        color: Colors.purple,
                                                      ),
                                                      SizedBox(width: 4),
                                                      Text(
                                                        "AI RECOMMENDED",
                                                        style: TextStyle(
                                                          fontSize: 10,
                                                          color: Colors.purple,
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          letterSpacing: 0.5,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      "Budget: ₹${project["budget"]}",
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            color: Colors.green,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      "Category: ${project["category"] ?? 'Uncategorized'}",
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyMedium
                                          ?.copyWith(color: Colors.grey[700]),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "Client: ${project["clientName"] ?? project["postedBy"] ?? 'Unknown Client'}",
                                      style: Theme.of(
                                        context,
                                      ).textTheme.bodyMedium,
                                    ),
                                    const SizedBox(height: 12),
                                    // Matched Skills
                                    if (matchedSkills.isNotEmpty)
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Matched Skills (${matchedSkills.length})',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: Colors.green,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                          const SizedBox(height: 4),
                                          Wrap(
                                            spacing: 4,
                                            runSpacing: 4,
                                            children: matchedSkills
                                                .map(
                                                  (s) => Chip(
                                                    label: Text(
                                                      s,
                                                      style: const TextStyle(
                                                        fontSize: 10,
                                                      ),
                                                    ),
                                                    padding: EdgeInsets.zero,
                                                    backgroundColor: Colors
                                                        .green
                                                        .withOpacity(0.2),
                                                    materialTapTargetSize:
                                                        MaterialTapTargetSize
                                                            .shrinkWrap,
                                                  ),
                                                )
                                                .toList(),
                                          ),
                                          const SizedBox(height: 8),
                                        ],
                                      ),
                                    // Missing Skills
                                    if (missingSkills.isNotEmpty)
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Missing Skills (${missingSkills.length})',
                                            style: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.copyWith(
                                                  color: Colors.orange,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                          const SizedBox(height: 4),
                                          Wrap(
                                            spacing: 4,
                                            runSpacing: 4,
                                            children: missingSkills
                                                .map(
                                                  (s) => Chip(
                                                    label: Text(
                                                      s,
                                                      style: const TextStyle(
                                                        fontSize: 10,
                                                      ),
                                                    ),
                                                    padding: EdgeInsets.zero,
                                                    backgroundColor: Colors
                                                        .orange
                                                        .withOpacity(0.2),
                                                    materialTapTargetSize:
                                                        MaterialTapTargetSize
                                                            .shrinkWrap,
                                                  ),
                                                )
                                                .toList(),
                                          ),
                                          const SizedBox(height: 8),
                                        ],
                                      ),
                                    SizedBox(
                                      width: double.infinity,
                                      child: ElevatedButton(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => ApplyProposalPage(
                                                jobId:
                                                    project["id"] ??
                                                    project["title"]!,
                                                clientId:
                                                    project["clientId"] ??
                                                    project["postedBy"] ??
                                                    "demo_client",
                                                projectTitle: project["title"]!,
                                                clientName:
                                                    project["clientName"] ??
                                                    project["postedBy"] ??
                                                    "Client",
                                              ),
                                            ),
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.orange,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                        child: const Text("Apply Now"),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                );
              },
            ),
    );
  }

  void showProposalSheet(
    BuildContext context,
    String jobId,
    String clientId,
    String projectTitle,
  ) {
    TextEditingController priceController = TextEditingController();
    TextEditingController coverLetterController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const Text(
              "Submit Your Proposal",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Project: $projectTitle",
              style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Your Budget (PKR)",
                prefixText: "PKR ",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: coverLetterController,
              maxLines: 4,
              decoration: InputDecoration(
                labelText: "Cover Letter / Experience",
                alignLabelWithHint: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                filled: true,
                fillColor: Colors.grey.shade50,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 2,
                ),
                onPressed: () async {
                  if (priceController.text.isEmpty ||
                      coverLetterController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please fill all fields")),
                    );
                    return;
                  }

                  final user = await AuthService.getCurrentUser();

                  await FirebaseFirestore.instance.collection('proposals').add({
                    'jobId': jobId,
                    'clientId': clientId,
                    'project': projectTitle,
                    'freelancerId': user?.id ?? 'unknown',
                    'freelancerName': user?.name ?? 'Freelancer',
                    'bid': priceController.text,
                    'message': coverLetterController.text,
                    'status': 'pending',
                    'appliedAt': FieldValue.serverTimestamp(),
                  });

                  if (context.mounted) {
                    Navigator.pop(context); // Close BottomSheet
                    _showSuccessDialog(context);
                  }
                },
                child: const Text(
                  "Send Proposal",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Lottie.asset(
              'assets/success_animation.json',
              height: 150,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.check_circle,
                  size: 100,
                  color: Colors.green,
                );
              },
            ),
            const SizedBox(height: 20),
            const Text(
              "Proposal Sent!",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            const SizedBox(height: 10),
            const Text(
              "Your proposal has been submitted successfully. The client will be notified soon.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                minimumSize: const Size(120, 45),
              ),
              child: const Text("Got it"),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
