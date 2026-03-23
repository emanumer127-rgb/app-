import 'package:flutter/material.dart';
import 'ai_analysis_screen.dart';
import 'profile_screen.dart';
import 'my_projects_screen.dart';
import 'task_board_screen.dart';
import '../state/app_state.dart';
import '../services/firebase_service.dart';
import '../services/auth_service.dart';
import 'client/client_dashboard.dart';
import 'freelancer/freelancer_dashboard.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ChooseRolePage extends StatefulWidget {
  const ChooseRolePage({super.key});

  @override
  State<ChooseRolePage> createState() => _ChooseRolePageState();
}

class _ChooseRolePageState extends State<ChooseRolePage> {
  @override
  Widget build(BuildContext context) {
    return const _RoleSelectionContent();
  }
}

List<BottomNavigationBarItem> _buildBottomNavItems() {
  final bool isFreelancer = AppState().userRole.toLowerCase().contains(
    'freelancer',
  );
  final items = <BottomNavigationBarItem>[];
  if (isFreelancer) {
    items.add(
      const BottomNavigationBarItem(
        icon: Icon(Icons.analytics_outlined),
        activeIcon: Icon(Icons.analytics_rounded),
        label: 'AI Check',
      ),
    );
  }
  items.add(
    const BottomNavigationBarItem(
      icon: Icon(Icons.assignment_outlined),
      activeIcon: Icon(Icons.assignment_rounded),
      label: 'Tasks',
    ),
  );
  items.add(
    const BottomNavigationBarItem(
      icon: Icon(Icons.work_outline),
      activeIcon: Icon(Icons.work_rounded),
      label: 'Projects',
    ),
  );
  items.add(
    const BottomNavigationBarItem(
      icon: Icon(Icons.person_outline_rounded),
      activeIcon: Icon(Icons.person_rounded),
      label: 'Profile',
    ),
  );
  return items;
}

class _WelcomeContent extends StatelessWidget {
  final VoidCallback onGetStarted;
  const _WelcomeContent({required this.onGetStarted});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Profile Setting"),
        elevation: 0,
        backgroundColor: Colors.orange,
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.green, width: 2),
                ),
                child: const Icon(Icons.check, size: 60, color: Colors.green),
              ),
              const SizedBox(height: 40),
              const Text(
                "Welcome to SkillLink!",
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              const Text(
                "You are all set to explore opportunities.",
                style: TextStyle(fontSize: 16, color: Colors.grey),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 60),
              ElevatedButton(
                onPressed: onGetStarted,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 60,
                    vertical: 18,
                  ),
                  elevation: 5,
                ),
                child: const Text(
                  "Get Started",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleSelectionContent extends StatefulWidget {
  const _RoleSelectionContent();

  @override
  State<_RoleSelectionContent> createState() => _RoleSelectionContentState();
}

class _RoleSelectionContentState extends State<_RoleSelectionContent> {
  String selectedRole = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Select Your Role"),
        elevation: 0,
        backgroundColor: Colors.orange,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const SizedBox(height: 20),
            const Text(
              "Join as a client or freelancer",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            // Freelancer Card
            _RoleCard(
              title: "I am a Freelancer",
              subtitle: "I'm here to find work and grow my career.",
              icon: Icons.work_outline,
              isSelected: selectedRole == "freelancer",
              onTap: () => setState(() => selectedRole = "freelancer"),
            ),
            const SizedBox(height: 20),
            // Client Card
            _RoleCard(
              title: "I am a Client",
              subtitle: "I'm here to hire talent for my projects.",
              icon: Icons.person_search_outlined,
              isSelected: selectedRole == "client",
              onTap: () => setState(() => selectedRole = "client"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: selectedRole.isEmpty
                  ? null
                  : () {
                      if (selectedRole == "freelancer") {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const FreelancerQuestionsPage(),
                          ),
                        );
                      } else if (selectedRole == "client") {
                        Navigator.push(
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const ClientQuestionsPage(),
                          ),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                padding: const EdgeInsets.symmetric(vertical: 18),
                elevation: 5,
              ),
              child: const Text(
                "Continue",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected ? Colors.orange.shade50 : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? Colors.orange : Colors.grey.shade300,
            width: 2,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? Colors.orange : Colors.orange.shade100,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isSelected ? Colors.white : Colors.orange,
                size: 30,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isSelected
                          ? Colors.orange.shade900
                          : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: isSelected
                          ? Colors.orange.shade700
                          : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: Colors.orange, size: 24),
          ],
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.label,
    required this.groupValue,
    required this.onSelect,
    required this.selectedColor,
  });

  final String label;
  final String? groupValue;
  final ValueChanged<String> onSelect;
  final Color selectedColor;

  @override
  Widget build(BuildContext context) {
    final bool selected = (groupValue == label);
    return GestureDetector(
      onTap: () => onSelect(label),
      child: Container(
        padding: const EdgeInsets.all(16),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: selected ? selectedColor : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black87,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

class FreelancerQuestionsPage extends StatefulWidget {
  const FreelancerQuestionsPage({super.key});

  @override
  State<FreelancerQuestionsPage> createState() =>
      _FreelancerQuestionsPageState();
}

class _FreelancerQuestionsPageState extends State<FreelancerQuestionsPage> {
  String? experience;
  String? workType;
  String? ready;
  String? name; // Added name field

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("A Few Questions"),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              "1. What is your name?",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                hintText: "Enter your full name",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (value) => setState(() => name = value),
            ),
            const SizedBox(height: 25),
            const Text(
              "2. What is your experience level?",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _OptionTile(
              label: "Beginner",
              groupValue: experience,
              onSelect: (String v) => setState(() => experience = v),
              selectedColor: Theme.of(context).colorScheme.primary,
            ),
            _OptionTile(
              label: "Intermediate",
              groupValue: experience,
              onSelect: (String v) => setState(() => experience = v),
              selectedColor: Theme.of(context).colorScheme.primary,
            ),
            _OptionTile(
              label: "Expert",
              groupValue: experience,
              onSelect: (String v) => setState(() => experience = v),
              selectedColor: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 25),
            const Text(
              "3. What type of work do you prefer?",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _OptionTile(
              label: "Fixed Projects",
              groupValue: workType,
              onSelect: (String v) => setState(() => workType = v),
              selectedColor: Theme.of(context).colorScheme.primary,
            ),
            _OptionTile(
              label: "Hourly Projects",
              groupValue: workType,
              onSelect: (String v) => setState(() => workType = v),
              selectedColor: Theme.of(context).colorScheme.primary,
            ),
            _OptionTile(
              label: "Both",
              groupValue: workType,
              onSelect: (String v) => setState(() => workType = v),
              selectedColor: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 25),
            const Text(
              "4. Are you ready to start immediately?",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _OptionTile(
              label: "Yes",
              groupValue: ready,
              onSelect: (String v) => setState(() => ready = v),
              selectedColor: Theme.of(context).colorScheme.primary,
            ),
            _OptionTile(
              label: "No",
              groupValue: ready,
              onSelect: (String v) => setState(() => ready = v),
              selectedColor: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 35),
            ElevatedButton(
              onPressed:
                  (name != null &&
                      name!.isNotEmpty &&
                      experience != null &&
                      workType != null &&
                      ready != null)
                  ? () {
                      // Save name to AppState
                      AppState().userName = name!;

                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const FreelancerSkillsPage(),
                        ),
                      );
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Continue"),
            ),
          ],
        ),
      ),
    );
  }
}

class FreelancerSkillsPage extends StatefulWidget {
  const FreelancerSkillsPage({super.key});

  @override
  State<FreelancerSkillsPage> createState() => _FreelancerSkillsPageState();
}

class _FreelancerSkillsPageState extends State<FreelancerSkillsPage> {
  List<String> allSkills = <String>[
    "UI/UX Design",
    "Graphic Design",
    "Video Editing",
    "Content Writing",
    "Logo Design",
    "SEO",
    "Figma",
    "Illustrator",
    "Canva",
    "Social Media Marketing",
    "Data Entry",
  ];

  List<String> selectedSkills = <String>[];
  String searchQuery = "";

  Future<void> saveSkillsToFirebase() async {
    // You can add more user info here (e.g., userId, name)
    await FirebaseService.save('freelancers', {
      'skills': selectedSkills,
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  @override
  Widget build(BuildContext context) {
    List<String> filtered = allSkills
        .where(
          (String s) => s.toLowerCase().contains(searchQuery.toLowerCase()),
        )
        .toList();

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
        title: const Text(
          "Your Skills",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              "Tell us what you're good at",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            const Text(
              "Select at least 3 skills",
              style: TextStyle(color: Colors.grey, fontSize: 14),
            ),
            const SizedBox(height: 20),
            TextField(
              decoration: InputDecoration(
                labelText: "Search skills...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: (String value) {
                setState(() {
                  searchQuery = value;
                });
              },
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: filtered.map<Widget>((String skill) {
                    final bool selected = selectedSkills.contains(skill);
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          if (selected) {
                            selectedSkills.remove(skill);
                          } else {
                            selectedSkills.add(skill);
                          }
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? Colors.orange
                              : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          skill,
                          style: TextStyle(
                            color: selected ? Colors.white : Colors.black87,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: selectedSkills.length >= 3
                  ? () async {
                      AppState().userSkills = selectedSkills;
                      final user = FirebaseAuth.instance.currentUser;
                      if (user != null) {
                        await AuthService.updateUser(
                          userId: user.uid,
                          data: {
                            'role': 'Freelancer',
                            'name': AppState().userName,
                            'skills': selectedSkills,
                          },
                        );
                      }
                      await saveSkillsToFirebase();
                      if (mounted) {
                        Navigator.pushReplacement(
                          // ignore: use_build_context_synchronously
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const FreelancerDashboard(),
                          ),
                        );
                      }
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text("Continue"),
            ),
          ],
        ),
      ),
    );
  }
}

class ClientQuestionsPage extends StatefulWidget {
  const ClientQuestionsPage({super.key});

  @override
  State<ClientQuestionsPage> createState() => _ClientQuestionsPageState();
}

class _ClientQuestionsPageState extends State<ClientQuestionsPage> {
  String? priority;
  String? freelancerLevel;
  String? startTime;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("A Few Questions"),
        backgroundColor: Theme.of(context).colorScheme.secondary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              "1. What is your project priority?",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _OptionTile(
              label: "Fast Delivery",
              groupValue: priority,
              onSelect: (String v) => setState(() => priority = v),
              selectedColor: Theme.of(context).colorScheme.secondary,
            ),
            _OptionTile(
              label: "Best Quality",
              groupValue: priority,
              onSelect: (String v) => setState(() => priority = v),
              selectedColor: Theme.of(context).colorScheme.secondary,
            ),
            _OptionTile(
              label: "Low Budget",
              groupValue: priority,
              onSelect: (String v) => setState(() => priority = v),
              selectedColor: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 25),
            const Text(
              "2. What level of freelancer are you looking for?",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _OptionTile(
              label: "Beginner",
              groupValue: freelancerLevel,
              onSelect: (String v) => setState(() => freelancerLevel = v),
              selectedColor: Theme.of(context).colorScheme.secondary,
            ),
            _OptionTile(
              label: "Intermediate",
              groupValue: freelancerLevel,
              onSelect: (String v) => setState(() => freelancerLevel = v),
              selectedColor: Theme.of(context).colorScheme.secondary,
            ),
            _OptionTile(
              label: "Expert",
              groupValue: freelancerLevel,
              onSelect: (String v) => setState(() => freelancerLevel = v),
              selectedColor: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 25),
            const Text(
              "3. When do you want to start the project?",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _OptionTile(
              label: "Today",
              groupValue: startTime,
              onSelect: (String v) => setState(() => startTime = v),
              selectedColor: Theme.of(context).colorScheme.secondary,
            ),
            _OptionTile(
              label: "This Week",
              groupValue: startTime,
              onSelect: (String v) => setState(() => startTime = v),
              selectedColor: Theme.of(context).colorScheme.secondary,
            ),
            _OptionTile(
              label: "Not sure yet",
              groupValue: startTime,
              onSelect: (String v) => setState(() => startTime = v),
              selectedColor: Theme.of(context).colorScheme.secondary,
            ),
            const SizedBox(height: 35),
            ElevatedButton(
              onPressed:
                  (priority != null &&
                      freelancerLevel != null &&
                      startTime != null)
                  ? () async {
                      final user = FirebaseAuth.instance.currentUser;
                      if (user != null) {
                        await AuthService.updateUser(
                          userId: user.uid,
                          data: {'role': 'Client'},
                        );
                      }
                      if (mounted) {
                        Navigator.pushReplacement(
                          // ignore: use_build_context_synchronously
                          context,
                          MaterialPageRoute<void>(
                            builder: (_) => const ClientDashboard(),
                          ),
                        );
                      }
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.secondary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                minimumSize: const Size(double.infinity, 50),
              ),
              child: const Text("Continue"),
            ),
          ],
        ),
      ),
    );
  }
}

class ClientSetupPage extends StatefulWidget {
  const ClientSetupPage({super.key});

  @override
  State<ClientSetupPage> createState() => _ClientSetupPageState();
}

class _ClientSetupPageState extends State<ClientSetupPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String selectedCountry = "Pakistan";
  String selectedType = "Individual";
  String? selectedProject;
  final TextEditingController _nameCompanyController = TextEditingController();

  List<String> projectTypes = <String>[
    "Graphic Design",
    "UI/UX Design",
    "Content Writing",
    "Digital Marketing",
    "Video Editing",
    "Logo Design",
    "SEO",
    "Figma",
    "Illustrator",
    "Canva",
    "Social Media Marketing",
    "Data Entry",
  ];

  @override
  void dispose() {
    _nameCompanyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text(
          "Client Setup",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text(
                "Complete your profile",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              const Text(
                "Account Type",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: <Widget>[
                  ChoiceChip(
                    label: const Text("Individual"),
                    selected: selectedType == "Individual",
                    onSelected: (bool v) {
                      setState(() => selectedType = "Individual");
                    },
                  ),
                  const SizedBox(width: 10),
                  ChoiceChip(
                    label: const Text("Company"),
                    selected: selectedType == "Company",
                    onSelected: (bool v) {
                      setState(() => selectedType = "Company");
                    },
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _nameCompanyController,
                decoration: InputDecoration(
                  labelText: selectedType == "Company"
                      ? "Company Name"
                      : "Your Full Name",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return selectedType == "Company"
                        ? "Company Name is required"
                        : "Your Full Name is required";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: "Type of project needed",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                initialValue: selectedProject,
                items: projectTypes
                    .map<DropdownMenuItem<String>>(
                      (String p) =>
                          DropdownMenuItem<String>(value: p, child: Text(p)),
                    )
                    .toList(),
                onChanged: (String? v) {
                  setState(() => selectedProject = v);
                },
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return "Please select a project type";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                decoration: InputDecoration(
                  labelText: "Country",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                initialValue: selectedCountry,
                items: const <DropdownMenuItem<String>>[
                  DropdownMenuItem<String>(
                    value: "Pakistan",
                    child: Text("Pakistan"),
                  ),
                  DropdownMenuItem<String>(
                    value: "India",
                    child: Text("India"),
                  ),
                  DropdownMenuItem<String>(value: "USA", child: Text("USA")),
                  DropdownMenuItem<String>(value: "UK", child: Text("UK")),
                ],
                onChanged: (String? v) {
                  setState(() => selectedCountry = v!);
                },
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return "Please select a country";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    // Save name to AppState
                    AppState().userName = _nameCompanyController.text.trim();

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => const ClientDashboard(),
                      ),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.secondary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text("Continue"),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
