import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../state/auth_state.dart';
import 'hire_confirmation_screen.dart';
import 'chat_screen.dart';
import 'custom_widgets.dart';

class ClientProposalsPage extends StatelessWidget {
  final String role; // 'client' or 'freelancer'
  final String? jobId;
  const ClientProposalsPage({super.key, this.role = 'client', this.jobId});

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthState>();
    final user = authState.currentUser;
    final themeColor = role == 'client' ? Colors.deepOrange : Colors.orange;

    if (user == null) {
      return const Scaffold(body: Center(child: Text("Please log in")));
    }

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: Text(
          role == 'client' ? "Received Proposals" : "My Sent Proposals",
        ),
        backgroundColor: themeColor,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: role == 'client'
            ? (jobId != null
                  ? FirebaseFirestore.instance
                        .collection('proposals')
                        .where('jobId', isEqualTo: jobId)
                        .snapshots()
                  : FirebaseFirestore.instance
                        .collection('proposals')
                        .where('clientId', isEqualTo: user.id)
                        .snapshots())
            : FirebaseFirestore.instance
                  .collection('proposals')
                  .where('freelancerId', isEqualTo: user.id)
                  .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.description_outlined,
                    size: 64,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "No proposals found",
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                ],
              ),
            );
          }

          final proposals = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: proposals.length,
            itemBuilder: (BuildContext context, int index) {
              final proposalDoc = proposals[index];
              final proposal = proposalDoc.data() as Map<String, dynamic>;
              final String status = proposal["status"] ?? "Pending";
              final Color statusColor = status == "Hired"
                  ? Colors.green
                  : (status == "Shortlisted" ? Colors.blue : Colors.orange);

              return Container(
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header with Avatar and Status
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: themeColor.withOpacity(0.05),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      child: Row(
                        children: [
                          CircleAvatar(
                            backgroundColor: themeColor.withOpacity(0.2),
                            child: Text(
                              (role == 'client'
                                  ? (proposal["freelancerName"] ?? "F")
                                  : (proposal["clientName"] ?? "C"))[0],
                              style: TextStyle(
                                color: themeColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      role == 'client'
                                          ? (proposal["freelancerName"] ??
                                                "Freelancer")
                                          : (proposal["clientName"] ??
                                                "Client"),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    if (role == 'client')
                                      buildVerifiedBadge(
                                        proposal['isVerified'] ?? true,
                                      ), // Default true for demo profiles
                                  ],
                                ),
                                Text(
                                  role == 'client'
                                      ? "Freelancer"
                                      : "Project Client",
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: statusColor.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Content
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            proposal["project"] ?? "Untitled Project",
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            proposal["message"] ??
                                proposal["coverLetter"] ??
                                "",
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 12),
                          if (role == 'client')
                            buildAIMatchScore(
                              (proposal['matchScore'] ?? 95).toDouble(),
                            ),
                          const SizedBox(height: 16),
                          ...[
                            if (role == 'client')
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  const SizedBox.shrink(),
                                  Row(
                                    children: [
                                      OutlinedButton.icon(
                                        onPressed: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => ChatScreen(
                                                userName:
                                                    proposal["freelancerName"] ??
                                                    "Freelancer",
                                                userRole: role,
                                                jobId: proposal['jobId'],
                                              ),
                                            ),
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.chat_bubble_rounded,
                                          size: 18,
                                        ),
                                        label: const Text("Message"),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: themeColor,
                                          side: BorderSide(
                                            color: themeColor.withOpacity(0.5),
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      ElevatedButton(
                                        onPressed: status == 'accepted'
                                            ? null
                                            : () {
                                                final jId = proposal['jobId'];
                                                if (jId == null ||
                                                    jId.isEmpty) {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        "Error: Missing Job ID in proposal.",
                                                      ),
                                                      backgroundColor:
                                                          Colors.red,
                                                    ),
                                                  );
                                                  return;
                                                }
                                                hireFreelancer(
                                                  context,
                                                  proposalDoc.id,
                                                  jId,
                                                  proposal['freelancerId'],
                                                  proposal['freelancerName'] ??
                                                      'Freelancer',
                                                );
                                              },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: status == 'accepted'
                                              ? Colors.grey
                                              : themeColor,
                                          foregroundColor: Colors.white,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              12,
                                            ),
                                          ),
                                          elevation: 0,
                                        ),
                                        child: Text(
                                          status == 'accepted'
                                              ? "Hired"
                                              : "Hire",
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            if (role != 'client') const SizedBox.shrink(),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  // HIRE Logic: Isse Task Board auto-generate hoga
  Future<void> hireFreelancer(
    BuildContext context,
    String proposalId,
    String jobId,
    String freelancerId,
    String freelancerName,
  ) async {
    try {
      // 1. Job status update karein
      await FirebaseFirestore.instance.collection('jobs').doc(jobId).update({
        'status': 'hired',
        'hiredFreelancerId': freelancerId,
      });

      // 2. Proposal status update karein
      await FirebaseFirestore.instance
          .collection('proposals')
          .doc(proposalId)
          .update({'status': 'accepted'});

      // 3. Create First Task (This unlocks the Task Board for Freelancer)
      await FirebaseFirestore.instance.collection('tasks').add({
        'jobId': jobId,
        'freelancerId': freelancerId,
        'taskName': 'Project Initialized',
        'status': 'To-Do',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (context.mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute<void>(
            builder: (_) =>
                HireConfirmationPage(freelancerName: freelancerName),
          ),
        );
      }
    } catch (e) {
      debugPrint("Hire error: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error hiring: ${e.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // --- AI UI Helpers ---
  Widget buildVerifiedBadge(bool isVerified) {
    if (!isVerified) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.verified, size: 12, color: Colors.blue),
          SizedBox(width: 4),
          Text(
            "AI Verified",
            style: TextStyle(
              color: Colors.blue,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAIMatchScore(double score) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.green.shade100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_awesome, size: 14, color: Colors.green),
          const SizedBox(width: 6),
          Text(
            "AI Match Score: ${score.toInt()}%",
            style: const TextStyle(
              color: Colors.green,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
