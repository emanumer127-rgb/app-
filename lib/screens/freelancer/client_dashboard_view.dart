// ignore_for_file: unused_element_parameter

import 'package:flutter/material.dart';
import 'add_job_screen.dart';
import 'proposal_list_screen.dart';
import 'task_screen.dart';
import 'payment_screen.dart';
import '../state/app_state.dart';
import '../services/notification_service.dart';

class ClientDashboard extends StatelessWidget {
  const ClientDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Welcome Back, Client!",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            "Manage your projects and hires.",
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
                icon: Icons.add_circle_outline_rounded,
                label: "Post Project",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PostProjectPage()),
                ),
                color: Colors.deepOrange.shade600,
              ),
              _DashboardCard(
                icon: Icons.people_alt_rounded,
                label: "Manage Hires",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ClientProposalsPage(role: 'client'),
                  ),
                ),
                color: Colors.blue.shade700,
              ),
              _DashboardCard(
                icon: Icons.assignment_turned_in_rounded,
                label: "Track Progress",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const TaskScreen(assignedTo: "Freelancer"),
                  ),
                ),
                color: Colors.indigo.shade600,
              ),
              _DashboardCard(
                icon: Icons.account_balance_rounded,
                label: "Billing",
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const PaymentScreen()),
                ),
                color: Colors.teal.shade700,
              ),
            ],
          ),
          const SizedBox(height: 30),
          const Row(
            children: [
              Text(
                "Top Talent Matches",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(width: 8),
              Text(
                "• Powered by Watsonx",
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
            height: 230,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: AppState().getTopMatchesForClient().length,
              itemBuilder: (context, index) {
                final freelancer = AppState().getTopMatchesForClient()[index];
                return _TalentMatchCard(freelancer: freelancer);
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

class _TalentMatchCard extends StatelessWidget {
  final Map<String, dynamic> freelancer;

  const _TalentMatchCard({required this.freelancer});

  @override
  Widget build(BuildContext context) {
    int score = freelancer['matchScore'] ?? 0;
    String recommendation = freelancer['recommendation'] ?? "";
    Color scoreColor = score >= 80
        ? Colors.green
        : (score >= 50 ? Colors.orange : Colors.grey);

    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 16),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: scoreColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      "$score%",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: scoreColor,
                      ),
                    ),
                  ),
                  const Icon(Icons.verified, color: Colors.blue, size: 14),
                ],
              ),
              CircleAvatar(
                radius: 25,
                backgroundImage: NetworkImage(freelancer['image']),
              ),
              const SizedBox(height: 8),
              Text(
                freelancer['name'],
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              Text(
                recommendation,
                style: TextStyle(
                  color: scoreColor,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    "${freelancer['rating']}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Hiring request sent to ${freelancer['name']}!",
                        ),
                      ),
                    );

                    await NotificationService.sendNotification(
                      title: "New Job Offer!",
                      body: "Client is interested in hiring you for a project.",
                      recipientRole: 'freelancer',
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrange,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text("Hire Now", style: TextStyle(fontSize: 12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
