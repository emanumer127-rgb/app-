import 'package:flutter/material.dart';
import 'profile_screen.dart';
import 'ai_analysis_screen.dart';
import 'task_board_screen.dart';
import 'proposal_list_screen.dart';
import 'project_list_screen.dart';
import 'payment_screen.dart';
import '../state/app_state.dart';
import '../services/skill_match_service.dart';
import 'apply_proposal_screen.dart';
import '../services/notification_service.dart';

class FreelancerDashboard extends StatelessWidget {
  const FreelancerDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Welcome Back, Freelancer!",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            "Find work and manage your profile.",
            style: TextStyle(color: Colors.grey, fontSize: 14),
          ),
          const SizedBox(height: 30),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _DashboardCard(
                icon: Icons.explore_rounded,
                label: "Explore Jobs",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const FreelancerProjectsPage(),
                  ),
                ),
                color: Colors.orange.shade700,
              ),
              _DashboardCard(
                icon: Icons.person_rounded,
                label: "My Profile",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const MyProfilePage()),
                ),
                color: Colors.deepPurple,
              ),
              _DashboardCard(
                icon: Icons.assignment_ind_rounded,
                label: "My Proposals",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        const ClientProposalsPage(role: 'freelancer'),
                  ),
                ),
                color: Colors.lightBlue.shade700,
              ),
              _DashboardCard(
                icon: Icons.account_balance_wallet_rounded,
                label: "Earnings",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PaymentScreen()),
                ),
                color: Colors.green.shade600,
              ),
              _DashboardCard(
                icon: Icons.dashboard_customize_rounded,
                label: "Task Board",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const TaskBoardScreen()),
                ),
                color: Colors.pink.shade400,
              ),
            ],
          ),
          const SizedBox(height: 30),
          const Row(
            children: [
              Text(
                "Matched for You",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(width: 8),
              Text(
                "• IBM Watsonx",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 10,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 170,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: AppState().getTopMatchesForFreelancer().length,
              itemBuilder: (context, index) {
                final project = AppState().getTopMatchesForFreelancer()[index];
                return _ProjectMatchCard(project: project);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DashboardCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final bool isPremium;

  const _DashboardCard({
    required this.icon,
    required this.label,
    required this.onTap,
    required this.color,
    this.isPremium = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: isPremium ? 8 : 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: isPremium
                ? LinearGradient(
                    colors: [
                      color.withValues(alpha: 0.1),
                      color.withValues(alpha: 0.02),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            border: isPremium
                ? Border.all(color: color.withValues(alpha: 0.3), width: 1.5)
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isPremium)
                Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    margin: const EdgeInsets.all(8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      "AI",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 40, color: color),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProjectMatchCard extends StatelessWidget {
  final Map<String, dynamic> project;

  const _ProjectMatchCard({required this.project});

  @override
  Widget build(BuildContext context) {
    int score = project['matchScore'] ?? 0;
    Color scoreColor = score >= 80
        ? Colors.green
        : (score >= 50 ? Colors.orange : Colors.grey);
    String recommendation = SkillMatchService.getRecommendation(score);

    return Container(
      width: 250,
      margin: const EdgeInsets.only(right: 16),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: scoreColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "$score% Match",
                              style: TextStyle(
                                color: scoreColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                            const Text(
                              "AI Suggested",
                              style: TextStyle(fontSize: 7, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        recommendation,
                        style: TextStyle(
                          color: scoreColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    "₹${project['budget']}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                project['title'],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                project['category'],
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => ApplyProposalPage(
                          jobId: project["id"] ?? "demo_job",
                          clientId:
                              project["clientId"] ??
                              project["postedBy"] ??
                              "demo_client",
                          projectTitle: project["title"]!,
                          clientName: project["postedBy"]!,
                        ),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.orange),
                    foregroundColor: Colors.orange,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text("Apply Now"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
