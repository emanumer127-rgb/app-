import 'dart:async';
import 'package:flutter/material.dart';
import 'badges_screen.dart';

class AIReviewPage extends StatefulWidget {
  final String projectTitle;
  final String? fileName;
  const AIReviewPage({super.key, required this.projectTitle, this.fileName});

  @override
  State<AIReviewPage> createState() => _AIReviewPageState();
}

class _AIReviewPageState extends State<AIReviewPage> {
  bool _analyzing = true;
  double _progress = 0.0;
  String _loadingText = "Initializing AI Engine...";

  late bool _isDesign;

  // Mock Results
  double _grammarScore = 0.0;
  double _plagiarismScore = 0.0;
  double _toneScore = 0.0;
  double _overallScore = 0.0;

  @override
  void initState() {
    super.initState();
    _isDesign = _checkIfDesign(widget.fileName);
    _startSimulation();
  }

  bool _checkIfDesign(String? name) {
    if (name == null) return false;
    final lower = name.toLowerCase();
    return lower.contains("design") ||
        lower.contains("ui") ||
        lower.contains("logo") ||
        lower.endsWith(".png") ||
        lower.endsWith(".jpg") ||
        lower.endsWith(".pdf"); // Simplified heuristic
  }

  void _startSimulation() {
    // Simulate a 5-second analysis process
    Timer.periodic(const Duration(milliseconds: 500), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        _progress += 0.1;
        if (_progress <= 0.3) {
          _loadingText = _isDesign
              ? "Scanning Visual Hierarchy..."
              : "Scanning for Plagiarism...";
        } else if (_progress <= 0.6) {
          _loadingText = _isDesign
              ? "Checking UX/UI Standards..."
              : "Checking Grammar & Syntax...";
        } else if (_progress <= 0.9) {
          _loadingText = _isDesign
              ? "Analyzing Color Psychology..."
              : "Analyzing Tone & Sentiment...";
        }

        if (_progress >= 1.0) {
          _progress = 1.0;
          _analyzing = false;
          _grammarScore = 0.92;
          _plagiarismScore = 0.98; // 98% unique
          _toneScore = 0.88;
          _overallScore = 93;
          timer.cancel();
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          "AI Document Review",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: _analyzing ? _buildLoadingView() : _buildResultsView(),
        ),
      ),
    );
  }

  Widget _buildLoadingView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 200,
          width: 200,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: _progress,
                strokeWidth: 10,
                backgroundColor: Colors.orange.shade100,
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.orange),
              ),
              Center(
                child: Icon(
                  Icons.psychology,
                  size: 80,
                  color: Colors.orange.shade300,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 40),
        Text(
          _loadingText,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          "${(_progress * 100).toInt()}% Complete",
          style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
        ),
      ],
    );
  }

  Widget _buildResultsView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Icon(Icons.check_circle_outline, size: 80, color: Colors.green),
        const SizedBox(height: 20),
        const Center(
          child: Text(
            "Analysis Complete",
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
        ),
        const SizedBox(height: 30),
        _buildScoreCard(
          _isDesign ? "Visual Consistency" : "Grammar Score",
          _grammarScore,
        ),
        _buildScoreCard(
          _isDesign ? "UX Alignment" : "Plagiarism Check",
          _plagiarismScore,
          label: _isDesign ? "Target" : "Unique",
        ),
        _buildScoreCard(
          _isDesign ? "Color Harmony" : "Tone Analysis",
          _toneScore,
        ),
        const Divider(height: 40),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.orange.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.orange.shade200),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Overall Quality",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                "${_overallScore.toInt()}%",
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange,
                ),
              ),
            ],
          ),
        ),
        const Spacer(),
        ElevatedButton(
          onPressed: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const BadgesScreen()),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: const Text(
            "Claim Your Quality Badge",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }

  Widget _buildScoreCard(String title, double score, {String? label}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: Text(
              title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 3,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: score,
                minHeight: 10,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation<Color>(
                  score > 0.8 ? Colors.green : Colors.orange,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 50,
            child: Text(
              "${(score * 100).toInt()}%",
              style: const TextStyle(fontWeight: FontWeight.bold),
              textAlign: TextAlign.end,
            ),
          ),
        ],
      ),
    );
  }
}
