import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'ai_document_analyzer.dart';
import 'user_data.dart';
import '../services/ai_badge_service.dart';

class AIBadgeCheckScreen extends StatefulWidget {
  const AIBadgeCheckScreen({super.key});

  @override
  State<AIBadgeCheckScreen> createState() => _AIBadgeCheckScreenState();
}

class _AIBadgeCheckScreenState extends State<AIBadgeCheckScreen> {
  bool _isAnalyzing = false;
  String? _fileName;

  Future<void> _pickAndAnalyze() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'docx', 'txt'],
        withData: true, // Required for Web compatibility
      );

      if (result == null || result.files.single.bytes == null) return;

      setState(() {
        _isAnalyzing = true;
        _fileName = result.files.single.name;
      });

      final fileBytes = result.files.single.bytes!;
      final fileSize = result.files.single.size;
      String documentText = "";

      // Only decode text for .txt files, others use heuristics
      if (_fileName!.endsWith(".txt")) {
        documentText = String.fromCharCodes(fileBytes);
      }

      // Real AI Analysis (or best-effort heuristics for binary files)
      final analysis = AIDocumentAnalyzer.analyze(
        documentText,
        fileName: _fileName,
        fileSize: fileSize,
      );

      final int score = analysis['score'];
      final String badge = analysis['badge'];

      // Update Local UserData
      UserData.score = score;
      UserData.badge = badge;

      // Update Firestore using AIBadgeService
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await AIBadgeService.updateBadge(
          user.uid,
          _fileName ?? "document",
          score,
        );
      }

      if (mounted) {
        setState(() => _isAnalyzing = false);
        _showBadgeDialog(badge);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isAnalyzing = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showBadgeDialog(String badge) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const BadgeAnimationDialog(),
    );

    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) Navigator.pop(context);
    });
  }

  void simulateAI(String uid) async {
    // This can be used for manual triggers if needed
    int score = 75;
    await AIBadgeService.updateUserScore(uid, score);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Profile verified successfully")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text("AI Badge Verification"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Container(
        width: double.infinity,
        color: Colors.white,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified_user_rounded,
                    size: 80,
                    color: Colors.orange,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  "Get AI Verified",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                const Text(
                  "Upload a professional document (CV, Portfolio, Strategy) to earn your AI-Verified badge and stand out to clients.",
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 60),
                if (_isAnalyzing)
                  Column(
                    children: [
                      const CircularProgressIndicator(color: Colors.orange),
                      const SizedBox(height: 16),
                      Text(
                        "Analyzing $_fileName...",
                        style: const TextStyle(color: Colors.orange),
                      ),
                    ],
                  )
                else
                  ElevatedButton.icon(
                    onPressed: _pickAndAnalyze,
                    icon: const Icon(Icons.upload_file_rounded),
                    label: const Text("Upload Document"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.orange,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 40,
                        vertical: 18,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                      elevation: 5,
                    ),
                  ),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Maybe Later",
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BadgeAnimationDialog extends StatefulWidget {
  const BadgeAnimationDialog({super.key});

  @override
  State<BadgeAnimationDialog> createState() => _BadgeAnimationDialogState();
}

class _BadgeAnimationDialogState extends State<BadgeAnimationDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    );
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.emoji_events_rounded,
                  size: 80,
                  color: Colors.orange,
                ),
                const SizedBox(height: 20),
                const Text(
                  "Congratulations!",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                const Text(
                  "You've earned a new badge:",
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    UserData.badge,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
