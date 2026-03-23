import 'package:flutter/material.dart';
import 'ai_review_screen.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/reputation_service.dart';

class TaskScreen extends StatefulWidget {
  final String assignedTo;
  const TaskScreen({super.key, required this.assignedTo});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  int _currentStep = 1;
  String? _uploadedFileName;

  final List<Map<String, dynamic>> _projectStages = [
    {
      "title": "Project Initiated",
      "subtitle": "Requirements defined and freelancer assigned.",
      "date": "Feb 18, 2026",
      "status": "Completed",
    },
    {
      "title": "In Progress",
      "subtitle": "Freelancer is working on the deliverables.",
      "date": "Feb 19, 2026",
      "status": "In Progress",
    },
    {
      "title": "AI Quality Review",
      "subtitle": "Automated analysis for plagiarism and quality.",
      "date": "Pending",
      "status": "Pending",
    },
    {
      "title": "Client Approval",
      "subtitle": "Final review and acceptance by client.",
      "date": "Pending",
      "status": "Pending",
    },
    {
      "title": "Payment Release",
      "subtitle": "Funds released to freelancer wallet.",
      "date": "Pending",
      "status": "Pending",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "Project Tracking",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.white,
        foregroundColor: Colors.orange,
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Branding Header
            Container(
              padding: const EdgeInsets.all(20),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.grain_rounded,
                    size: 60,
                    color: Colors.orange,
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "SkillLink",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    "Connect. .Create.Earn",
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Tracking: ${widget.assignedTo}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Stepper(
                    physics: const NeverScrollableScrollPhysics(),
                    currentStep: _currentStep,
                    onStepTapped: (int step) {},
                    onStepContinue: () {
                      if (_currentStep == 1) {
                        if (_uploadedFileName == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Please upload a deliverable first!",
                              ),
                            ),
                          );
                          return;
                        }
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => AIReviewPage(
                              projectTitle: "Project for ${widget.assignedTo}",
                              fileName: _uploadedFileName,
                            ),
                          ),
                        ).then((value) {
                          setState(() {
                            _currentStep += 1;
                            _projectStages[2]["status"] = "Completed";
                            _projectStages[2]["date"] = "Just Now";
                          });
                        });
                      } else if (_currentStep < _projectStages.length - 1) {
                        setState(() {
                          _currentStep += 1;
                        });
                      } else {
                        // Project Completed - Update Reputation
                        final uid = FirebaseAuth.instance.currentUser?.uid;
                        if (uid != null) {
                          // In a real scenario, the rating would come from the client
                          ReputationService.updateFreelancerReputation(
                            uid,
                            5.0,
                          );
                        }

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              "Project Completed & Payment Released!",
                            ),
                          ),
                        );
                        Navigator.of(context).pop();
                      }
                    },
                    onStepCancel: _currentStep > 0
                        ? () {
                            setState(() {
                              _currentStep -= 1;
                            });
                          }
                        : null,
                    controlsBuilder:
                        (BuildContext context, ControlsDetails details) {
                          final bool isLastStep =
                              _currentStep == _projectStages.length - 1;
                          return Padding(
                            padding: const EdgeInsets.only(top: 16.0),
                            child: Row(
                              children: <Widget>[
                                ElevatedButton(
                                  onPressed: details.onStepContinue,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.orange,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 12,
                                    ),
                                  ),
                                  child: Text(
                                    _currentStep == 1
                                        ? "Submit for AI Review"
                                        : (isLastStep
                                              ? "Finish"
                                              : "Next Stage"),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                if (_currentStep > 0)
                                  OutlinedButton(
                                    onPressed: details.onStepCancel,
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                        color: Colors.orange,
                                      ),
                                      foregroundColor: Colors.orange,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 24,
                                        vertical: 12,
                                      ),
                                    ),
                                    child: const Text("Back"),
                                  ),
                              ],
                            ),
                          );
                        },
                    steps: _projectStages.map((stage) {
                      final int index = _projectStages.indexOf(stage);
                      return Step(
                        title: Text(
                          stage["title"].toString(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: _currentStep >= index
                                ? Colors.orange
                                : Colors.grey,
                          ),
                        ),
                        subtitle: Text(
                          "${stage["date"]} • ${stage["subtitle"]}",
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                        ),
                        content: Container(
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                            border: Border.all(
                              color: _currentStep == index
                                  ? Colors.orange.withOpacity(0.2)
                                  : Colors.transparent,
                            ),
                          ),
                          padding: const EdgeInsets.all(16),
                          child: _buildStageContent(index),
                        ),
                        isActive: _currentStep >= index,
                        state: _currentStep > index
                            ? StepState.complete
                            : StepState.indexed,
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStageContent(int index) {
    switch (index) {
      case 0:
        return const Text(
          "Project initialized successfully. All requirements are locked.",
          style: TextStyle(color: Colors.black87),
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Work is currently underway. Upload deliverables below.",
              style: TextStyle(color: Colors.black87),
            ),
            const SizedBox(height: 15),
            if (_uploadedFileName != null)
              Container(
                padding: const EdgeInsets.all(10),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _uploadedFileName!,
                        style: const TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ElevatedButton.icon(
              onPressed: () async {
                FilePickerResult? result = await FilePicker.platform.pickFiles(
                  withData: true,
                );
                if (result != null) {
                  setState(() {
                    _uploadedFileName = result.files.single.name;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        "Deliverable '$_uploadedFileName' selected.",
                      ),
                      backgroundColor: Colors.green,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              },
              icon: const Icon(Icons.file_upload_outlined),
              label: Text(
                _uploadedFileName == null ? "Upload Files" : "Change Files",
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange.shade50,
                foregroundColor: Colors.orange,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        );
      case 2:
        return const Text(
          "Upon submission, our AI will scan the documents for quality assurance.",
          style: TextStyle(color: Colors.black87),
        );
      case 3:
        return const Text(
          "Waiting for client to review the AI report and deliverables.",
          style: TextStyle(color: Colors.black87),
        );
      case 4:
        return const Text(
          "Payment will be processed automatically after approval.",
          style: TextStyle(color: Colors.black87),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
