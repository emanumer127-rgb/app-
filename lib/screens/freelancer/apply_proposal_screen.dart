import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:lottie/lottie.dart';
import '../services/notification_service.dart';
import '../services/firebase_service.dart';
import '../services/auth_service.dart';
import '../services/proposal_service.dart';
import 'custom_widgets.dart'; // Moved to top

class ApplyProposalPage extends StatefulWidget {
  final String jobId;
  final String clientId;
  final String projectTitle;
  final String clientName;
  const ApplyProposalPage({
    super.key,
    required this.jobId,
    required this.clientId,
    required this.projectTitle,
    this.clientName = "Client",
  });

  @override
  State<ApplyProposalPage> createState() => _ApplyProposalPageState();
}

class _ApplyProposalPageState extends State<ApplyProposalPage> {
  final TextEditingController messageController = TextEditingController();
  String? attachedFileName;
  Uint8List? attachedFileBytes;
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.orange.shade50,
      appBar: AppBar(
        title: Text("Apply for ${widget.projectTitle}"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: <Widget>[
              Center(
                child: Text(
                  "Submitting proposal to ${widget.clientName}",
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              TextFormField(
                controller: messageController,
                maxLines: 8,
                decoration: InputDecoration(
                  hintText: "Proposal",
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
                validator: (String? value) {
                  if (value == null || value.isEmpty) {
                    return "Please write a short cover letter";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.orange.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    const Icon(
                      Icons.cloud_upload_outlined,
                      size: 40,
                      color: Colors.orange,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Upload Project Files",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const Text(
                      "PDF, Word, or Images accepted",
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton.icon(
                      onPressed: () async {
                        final result = await FilePicker.platform.pickFiles(
                          withData: true,
                          type: FileType.custom,
                          allowedExtensions: [
                            'pdf',
                            'docx',
                            'txt',
                            'png',
                            'jpg',
                          ],
                        );
                        if (result != null &&
                            result.files.single.bytes != null) {
                          showAIProcessingDialog(context);

                          setState(() {
                            attachedFileBytes = result.files.single.bytes;
                            attachedFileName = result.files.single.name;
                          });
                        }
                      },
                      icon: Icon(
                        attachedFileName == null
                            ? Icons.attach_file
                            : Icons.check_circle,
                        color: attachedFileName == null
                            ? Colors.white
                            : Colors.white,
                      ),
                      label: Text(attachedFileName ?? 'Browse Files'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: attachedFileName == null
                            ? Colors.orange
                            : Colors.green,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(150, 45),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  minimumSize: const Size(double.infinity, 55),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 2,
                ),
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    final user = await AuthService.getCurrentUser();

                    await ProposalService.sendProposal(
                      jobId: widget.jobId,
                      clientId: widget.clientId,
                      freelancerId: user?.id ?? 'unknown_freelancer',
                      freelancerName: user?.name ?? 'Freelancer',
                      bidAmount: 0,
                      message: messageController.text,
                    );

                    if (mounted) {
                      _showSuccessDialog(context);
                    }

                    // Trigger Demo Notification for cross-device
                    await NotificationService.sendNotification(
                      title: "New Proposal Received!",
                      body:
                          "A freelancer has applied for '${widget.projectTitle}'.",
                      recipientRole: 'client',
                    );
                  }
                },
                child: const Text(
                  "Submit Proposal",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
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
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Lottie.network(
                'https://lottie.host/80e9f648-524e-4f35-9854-3e91396a8274/pAnb9B0W6Y.json', // Success animation
                height: 150,
              ),
              const SizedBox(height: 20),
              const Text(
                "Proposal Sent!",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              const SizedBox(height: 10),
              const Text(
                "Your pitch has been delivered. Good luck!",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                  minimumSize: const Size(120, 45),
                ),
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  Navigator.pop(
                    context,
                  ); // Go back to dashboard/previous screen
                },
                child: const Text("Awesome"),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- AI Processing Dialog ---
  void showAIProcessingDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        // Auto-close after 2 seconds for demo feel
        Future.delayed(const Duration(seconds: 2), () {
          if (Navigator.canPop(context)) Navigator.pop(context);
        });

        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              const CircularProgressIndicator(color: Colors.orange),
              const SizedBox(height: 20),
              const Text(
                "AI is scanning your document...",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Text(
                "Extracting skills and matching with project requirements.",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        );
      },
    );
  }
}
