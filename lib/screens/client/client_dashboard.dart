import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:lottie/lottie.dart';
import 'package:shimmer/shimmer.dart';
import '../profile_screen.dart';
import '../notifications_screen.dart';
import '../add_job_screen.dart';
import '../my_projects_screen.dart';
import '../proposal_list_screen.dart';
import '../ai_assistant_screen.dart';
import '../../services/auth_service.dart';
import '../../services/top_match_service.dart';
import '../../state/app_state.dart';

class ClientDashboard extends StatefulWidget {
  const ClientDashboard({super.key});

  @override
  State<ClientDashboard> createState() => _ClientDashboardState();
}

class _ClientDashboardState extends State<ClientDashboard> {
  List<Map<String, dynamic>> _topFreelancers = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadFreelancers();
  }

  Future<void> _loadFreelancers() async {
    try {
      final user = await AuthService.getCurrentUser();
      if (user == null) return;

      // Fetch client's jobs to get required skills
      final projectsSnapshot = await FirebaseFirestore.instance
          .collection('jobs')
          .where('clientId', isEqualTo: user.id)
          .get();

      List<dynamic> allProjectSkills = [];
      for (var doc in projectsSnapshot.docs) {
        final data = doc.data();
        if (data.containsKey('requiredSkills')) {
          allProjectSkills.addAll(data['requiredSkills']);
        } else if (data.containsKey('skills')) {
          allProjectSkills.addAll(data['skills']);
        }
      }

      // If no projects, use some default categories or show empty
      if (allProjectSkills.isEmpty) {
        allProjectSkills = ["Flutter", "UI/UX", "Mobile"]; // Fallback defaults
      }

      final freelancers = await TopMatchService.getTopFreelancersForClient(
        allProjectSkills.toSet().toList(),
      );

      if (mounted) {
        setState(() {
          _topFreelancers = freelancers;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _topFreelancers = [];
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text(
          "Welcome, ${AppState().userName.isNotEmpty ? AppState().userName : 'Client'}!",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Top Matched Freelancers",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
            ),
            const SizedBox(height: 15),
            if (_isLoading)
              SizedBox(
                height: 180,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: 3,
                  itemBuilder: (context, index) =>
                      _buildShimmerFreelancerCard(),
                ),
              )
            else if (_topFreelancers.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Lottie.network(
                        'https://lottie.host/17f6943c-6878-43d9-95e5-f55db1104e7c/vU9E2I6K0J.json', // Talent search animation
                        height: 120,
                      ),
                      const Text(
                        "Finding the best talent for your projects...",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              SizedBox(
                height: 180,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _topFreelancers.length,
                  itemBuilder: (context, index) {
                    final f = _topFreelancers[index];
                    return _buildFreelancerAvatarCard(f);
                  },
                ),
              ),
            const SizedBox(height: 30),
            const Text(
              "Quick Actions",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 15),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 20,
              mainAxisSpacing: 20,
              children: [
                _DashboardActionCard(
                  title: "Post a Job",
                  icon: Icons.add_circle_outline,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PostProjectPage()),
                  ),
                ),
                _DashboardActionCard(
                  title: "Job Listings",
                  icon: Icons.list_alt_outlined,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MyProjectsPage()),
                  ),
                ),
                _DashboardActionCard(
                  title: "Proposals",
                  icon: Icons.description_outlined,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ClientProposalsPage(role: 'client'),
                    ),
                  ),
                ),
                _DashboardActionCard(
                  title: "My Profile",
                  icon: Icons.person_outline,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MyProfilePage()),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: Colors.orange,
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          switch (index) {
            case 0:
              break; // Already on home
            case 1: // Post Job
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const PostProjectPage()),
              );
              break;
            case 2: // My Jobs
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const MyProjectsPage()),
              );
              break;
            case 3: // Proposals
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const ClientProposalsPage(role: 'client'),
                ),
              );
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            label: 'Post Job',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt_outlined),
            label: 'My Jobs',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.description_outlined),
            label: 'Proposals',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const SkillLinkAssistantPage()),
        ),
        child: const Icon(Icons.psychology_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildFreelancerAvatarCard(Map<String, dynamic> freelancer) {
    return Hero(
      tag: 'freelancer_${freelancer['name']}',
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.orange.shade50),
          boxShadow: [
            BoxShadow(color: Colors.orange.withOpacity(0.05), blurRadius: 10),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: Column(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: Colors.orange.shade50,
                child: const Icon(Icons.person, color: Colors.orange),
              ),
              const SizedBox(height: 10),
              Text(
                freelancer['name'],
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                freelancer['role'],
                style: const TextStyle(color: Colors.grey, fontSize: 11),
                maxLines: 1,
              ),
              const SizedBox(height: 5),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  "${freelancer['matchScore']}% Match",
                  style: const TextStyle(
                    color: Colors.green,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildShimmerFreelancerCard() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: 140,
        margin: const EdgeInsets.only(right: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            const CircleAvatar(radius: 30, backgroundColor: Colors.white),
            const SizedBox(height: 10),
            Container(width: 80, height: 12, color: Colors.white),
            const SizedBox(height: 5),
            Container(width: 60, height: 10, color: Colors.white),
            const SizedBox(height: 5),
            Container(width: 50, height: 15, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

class _DashboardActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _DashboardActionCard({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.orange.withOpacity(0.1),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
          border: Border.all(color: Colors.orange.shade100),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 36, color: Colors.orange),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
