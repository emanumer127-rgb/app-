// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../state/auth_state.dart';
import 'project_detail_screen.dart';
import 'apply_proposal_screen.dart';
import 'proposal_list_screen.dart';
import '../services/reputation_service.dart';

class MyProjectsPage extends StatefulWidget {
  const MyProjectsPage({super.key});

  @override
  State<MyProjectsPage> createState() => _MyProjectsPageState();
}

class _MyProjectsPageState extends State<MyProjectsPage> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _projects = [];

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    final authState = context.read<AuthState>();
    final user = authState.currentUser;
    if (user == null) return;

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('jobs')
          .where('clientId', isEqualTo: user.id)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final List<Map<String, dynamic>> loadedProjects = [];

        for (var doc in snapshot.docs) {
          final data = doc.data();
          loadedProjects.add({
            'id': doc.id,
            'title': data['title'] ?? 'Untitled',
            'budget': data['budget']?.toString() ?? '0',
            'description': data['description'] ?? '',
            'status': data['status'] ?? 'open',
            'postedAt': data['postedAt'],
            'requiredSkills': data['requiredSkills'] ?? [],
            'hiredFreelancerId': data['hiredFreelancerId'],
          });
        }

        // Sort by date manually if possible
        loadedProjects.sort((a, b) {
          if (a['postedAt'] == null || b['postedAt'] == null) return 0;
          return b['postedAt'].compareTo(a['postedAt']);
        });

        if (mounted) {
          setState(() {
            _projects = loadedProjects;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) setState(() => _isLoading = false);
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthState>().currentUser;
    if (user == null) return const Scaffold();

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8F0),
      appBar: AppBar(
        title: const Text(
          "My Posted Jobs",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.orange))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.work, color: Colors.orange, size: 28),
                      const SizedBox(width: 10),
                      Text(
                        "Job Overview",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "You have posted ${_projects.length} jobs",
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  const SizedBox(height: 24),
                  if (_projects.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(40),
                        child: Text("You haven't posted any jobs yet."),
                      ),
                    )
                  else
                    ..._projects.map((p) => _buildProjectCard(p)).toList(),
                ],
              ),
            ),
    );
  }

  Widget _buildProjectCard(Map<String, dynamic> project) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  project['title'],
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: project['status'] == 'open'
                      ? Colors.green.shade50
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: project['status'] == 'open'
                        ? Colors.green.shade200
                        : Colors.grey.shade300,
                  ),
                ),
                child: Text(
                  (project['status'].toString()).toUpperCase(),
                  style: TextStyle(
                    color: project['status'] == 'open'
                        ? Colors.green.shade800
                        : Colors.grey.shade600,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "Budget: PKR ${project['budget']}",
            style: const TextStyle(
              color: Colors.green,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            project['description'],
            style: const TextStyle(color: Colors.grey, fontSize: 13),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 16),
          if (project['requiredSkills'].isNotEmpty) ...[
            Text(
              "Required Skills",
              style: const TextStyle(
                color: Colors.orange,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: (project['requiredSkills'] as List<dynamic>)
                  .map((s) => _buildMatchedChip(s.toString()))
                  .toList(),
            ),
          ],
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ClientProposalsPage(
                        role: 'client',
                        jobId: project['id'],
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.description_outlined),
                  label: const Text("View Proposals"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              if (project['status'] == 'hired') ...[
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _showRatingDialog(
                      project['id'],
                      project['hiredFreelancerId'],
                    ),
                    icon: const Icon(Icons.check_circle_outline),
                    label: const Text("Complete"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  void _showRatingDialog(String jobId, String? freelancerId) {
    if (freelancerId == null) return;
    double selectedRating = 5.0;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text("Rate Freelancer"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("How was your experience with this freelancer?"),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (index) {
                  return IconButton(
                    icon: Icon(
                      index < selectedRating ? Icons.star : Icons.star_border,
                      color: Colors.amber,
                      size: 32,
                    ),
                    onPressed: () =>
                        setState(() => selectedRating = index + 1.0),
                  );
                }),
              ),
              Text(
                selectedRating.toString(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                await ReputationService.completeAndRate(
                  freelancerId,
                  jobId,
                  selectedRating,
                );
                if (context.mounted) {
                  Navigator.pop(context);
                  _loadProjects();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Project marked as completed!"),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
              ),
              child: const Text("Submit Review"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchedChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.orange.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange.shade200),
      ),
      child: Text(
        label,
        style: TextStyle(color: Colors.orange.shade800, fontSize: 11),
      ),
    );
  }
}
