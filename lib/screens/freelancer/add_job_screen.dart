import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import '../services/firebase_service.dart';
import '../services/notification_service.dart';
import '../services/job_service.dart';
import '../services/auth_service.dart';

class PostProjectPage extends StatefulWidget {
  const PostProjectPage({super.key});

  @override
  State<PostProjectPage> createState() => _PostProjectPageState();
}

class _PostProjectPageState extends State<PostProjectPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String? selectedCategory;
  List<String> categories = <String>[
    "Content Writing",
    "Graphic Design",
    "Digital Marketing",
    "Virtual Assistance",
    "Creative Arts",
    "Tutoring / Coaching",
    "Customer Support",
  ];

  final TextEditingController titleController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController budgetController = TextEditingController();
  final TextEditingController skillsController =
      TextEditingController(); // New: Required skills

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    budgetController.dispose();
    skillsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange.shade50,
      appBar: AppBar(
        title: const Text("Post a Project"),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: "Project Title",
                  border: OutlineInputBorder(),
                ),
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return "Project Title is required";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: descriptionController,
                decoration: const InputDecoration(
                  labelText: "Project Description",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return "Project Description is required";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: "Select Category",
                  border: OutlineInputBorder(),
                ),
                initialValue: selectedCategory,
                items: categories.map<DropdownMenuItem<String>>((String cat) {
                  return DropdownMenuItem<String>(value: cat, child: Text(cat));
                }).toList(),
                onChanged: (String? value) {
                  setState(() {
                    selectedCategory = value;
                  });
                },
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return "Please select a category";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: budgetController,
                decoration: const InputDecoration(
                  labelText: "Budget (PKR)",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return "Budget is required";
                  }
                  if (double.tryParse(value) == null) {
                    return "Please enter a valid number for budget";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: skillsController,
                decoration: const InputDecoration(
                  labelText: "Required Skills (comma separated)",
                  hintText: "e.g. Flutter, Dart, Firebase",
                  border: OutlineInputBorder(),
                ),
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return "Required skills are helpful for matching";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    try {
                      final user = await AuthService.getCurrentUser();

                      await JobService.postJob(
                        title: titleController.text.trim(),
                        description: descriptionController.text.trim(),
                        budget: double.tryParse(budgetController.text) ?? 0,
                        skills: skillsController.text
                            .split(',')
                            .map((e) => e.trim())
                            .toList(),
                        clientId: user?.id ?? 'unknown_client',
                        clientName: user?.name ?? 'Client',
                      );

                      // Trigger notification for Freelancers
                      await NotificationService.sendNotification(
                        title: "New Project Posted!",
                        body: "${titleController.text.trim()} is now active.",
                        recipientRole: 'freelancer',
                      );

                      if (mounted) {
                        _showSuccessDialog(context);
                      }
                    } catch (e) {
                      // ignore: use_build_context_synchronously
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Failed to post project: $e")),
                      );
                    }
                  }
                },
                child: const Text("Post Project"),
              ),
            ],
          ),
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
            _buildSuccessAnimation(),
            SizedBox(height: 20),
            Text(
              "Job Posted Successfully!",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            SizedBox(height: 10),
            Text(
              "Your project is now live and freelancers have been notified.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                minimumSize: Size(120, 45),
              ),
              child: Text("Done"),
              onPressed: () {
                Navigator.pop(context); // Close dialog
                Navigator.pop(context); // Go back to previous screen
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSuccessAnimation() {
    return Lottie.network(
      'https://lottie.host/80e9f648-524e-4f35-9854-3e91396a8274/pAnb9B0W6Y.json',
      height: 150,
      errorBuilder: (context, error, stackTrace) {
        return const Icon(Icons.check_circle, size: 100, color: Colors.green);
      },
    );
  }
}
