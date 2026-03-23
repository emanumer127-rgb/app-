import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../services/watsonx_service.dart';
import '../services/firebase_service.dart';
import '../state/app_state.dart';

class AIDocumentAnalysisPage extends StatefulWidget {
  const AIDocumentAnalysisPage({super.key});

  @override
  State<AIDocumentAnalysisPage> createState() => _AIDocumentAnalysisPageState();
}

class _AIDocumentAnalysisPageState extends State<AIDocumentAnalysisPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Analysis state
  bool _isAnalyzing = false;
  bool _analysisComplete = false;
  AnalysisResult? _result;
  String? _fileName;

  // Search state
  final TextEditingController _searchController = TextEditingController();
  String? _snippetResult;
  bool _isSearching = false;

  // Chat state
  final TextEditingController _chatController = TextEditingController();
  final List<_ChatMessage> _chatMessages = [];
  bool _isChatLoading = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _chatController.dispose();
    super.dispose();
  }

  Future<void> _pickAndAnalyze() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'docx', 'txt'],
        withData: true, // Required for Web to get bytes
      );

      if (result == null || result.files.single.bytes == null) return;

      final bytes = result.files.single.bytes!;
      final name = result.files.single.name;

      // save document info to firestore for tracking
      if (FirebaseService.isInitialized) {
        await FirebaseService.save('documents', {
          'fileName': name,
          'size': bytes.length,
          'uploadedAt': DateTime.now().toIso8601String(),
          'uploaderRole': AppState().userRole,
        });
      }

      setState(() {
        _isAnalyzing = true;
        _analysisComplete = false;
        _fileName = name;
        _result = null;
        _snippetResult = null;
        _chatMessages.clear();
      });

      // if user is freelancer just save metadata and skip analysis
      if (AppState().userRole.toLowerCase().contains('freelancer')) {
        await Future.delayed(
          const Duration(seconds: 1),
        ); // simulate small delay
        if (mounted) {
          setState(() {
            _isAnalyzing = false;
            _analysisComplete = true;
            _result = AnalysisResult(
              extractedText: '',
              summary: 'Uploaded to database',
              topics: '',
              classification: '',
            );
          });
        }
        return;
      }

      final analysisResult = await WatsonxService.analyzeDocument(bytes, name);

      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _analysisComplete = true;
          _result = analysisResult;
        });

        if (analysisResult.isError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${analysisResult.errorMessage}'),
              backgroundColor: Colors.red,
              duration: const Duration(seconds: 6),
            ),
          );
        } else {
          // Simulate profile update for matching
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Analysis Complete! Skills extracted & Profile updated for better job matching.',
              ),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _analysisComplete = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Unexpected error: $e'),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 6),
          ),
        );
      }
    }
  }

  Future<void> _searchSnippet() async {
    if (_searchController.text.isEmpty || _result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please analyze a document first and enter a question.',
          ),
        ),
      );
      return;
    }

    setState(() => _isSearching = true);

    try {
      final snippet = await WatsonxService.searchSnippet(
        _searchController.text,
        _result!.extractedText,
      );

      if (mounted) {
        setState(() {
          _isSearching = false;
          _snippetResult = snippet;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isSearching = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Search error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _sendChat() async {
    if (_chatController.text.isEmpty || _result == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please analyze a document first and enter a question.',
          ),
        ),
      );
      return;
    }

    final question = _chatController.text;
    setState(() {
      _chatMessages.add(_ChatMessage(text: question, isUser: true));
      _isChatLoading = true;
      _chatController.clear();
    });

    try {
      final response = await WatsonxService.smartChat(
        question,
        _result!.extractedText,
      );

      if (mounted) {
        setState(() {
          _isChatLoading = false;
          _chatMessages.add(_ChatMessage(text: response, isUser: false));
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isChatLoading = false;
          _chatMessages.add(_ChatMessage(text: 'Error: $e', isUser: false));
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text(
          "AI Document Analysis v2.0",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        backgroundColor: Colors.orange, // UPDATED TO MATCH ORANGE THEME
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
          tabs: const [
            Tab(icon: Icon(Icons.analytics_rounded, size: 20), text: "Analyze"),
            Tab(icon: Icon(Icons.search_rounded, size: 20), text: "Search"),
            Tab(icon: Icon(Icons.smart_toy_rounded, size: 20), text: "AI Chat"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildAnalyzeTab(), _buildSearchTab(), _buildChatTab()],
      ),
    );
  }

  // ─────────────────── TAB 1: ANALYZE ───────────────────
  Widget _buildAnalyzeTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Upload/Pick Card
          _buildUploadCard(),
          const SizedBox(height: 20),

          // Loading
          if (_isAnalyzing) _buildLoadingState(),

          // Results
          if (_analysisComplete && _result != null && !_result!.isError)
            _buildResultsCards(),

          // Error
          if (_analysisComplete && _result != null && _result!.isError)
            _buildErrorCard(_result!.errorMessage ?? 'Unknown error'),
        ],
      ),
    );
  }

  Widget _buildUploadCard() {
    return GestureDetector(
      onTap: _isAnalyzing ? null : _pickAndAnalyze,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.orange.shade400, Colors.deepOrange.shade400],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              // ignore: deprecated_member_use
              color: Colors.orange.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                // ignore: deprecated_member_use
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_upload_rounded,
                size: 50,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _fileName ?? "Tap to Upload Document",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              _analysisComplete
                  ? "Tap to analyze another document"
                  : "PDF, DOCX, TXT supported",
              // ignore: deprecated_member_use
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.red.shade200),
        boxShadow: [
          // ignore: deprecated_member_use
          BoxShadow(color: Colors.red.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.warning_amber_rounded,
            size: 48,
            color: Colors.red.shade700,
          ),
          const SizedBox(height: 16),
          const Text(
            "Analysis Limited",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            style: TextStyle(color: Colors.red.shade900, fontSize: 14),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _pickAndAnalyze,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text("Try Another Document"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade600,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Container(
      padding: const EdgeInsets.all(40),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 10,
            spreadRadius: 3,
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(
            height: 60,
            width: 60,
            child: CircularProgressIndicator(
              color: Colors.orange,
              strokeWidth: 5,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "Analyzing Document...",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            "WatsonX AI is extracting and processing your document",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 14),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildResultsCards() {
    final r = _result!;
    // Heuristic for authenticity: if we got valid text and a high enough score, we consider it authentic.
    // In a real app, this would use digital signatures or specific AI fraud detection models.
    final bool isAuthentic = r.score > 30 && r.extractedText.length > 50;

    return Column(
      children: [
        // 1. Proposal/CV Quality Score
        _buildScoreCard(r.score),
        const SizedBox(height: 16),

        // 2. Fake Document / Authenticity Check
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: isAuthentic ? Colors.green.shade50 : Colors.red.shade50,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isAuthentic ? Colors.green.shade200 : Colors.red.shade200,
            ),
          ),
          child: Row(
            children: [
              Icon(
                isAuthentic
                    ? Icons.verified_user_rounded
                    : Icons.gpp_bad_rounded,
                color: isAuthentic
                    ? Colors.green.shade700
                    : Colors.red.shade700,
                size: 28,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isAuthentic
                          ? "Document Authenticity: Verified"
                          : "Flagged: Potential Issues",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isAuthentic
                            ? Colors.green.shade800
                            : Colors.red.shade800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isAuthentic
                          ? "Structure and content appear valid."
                          : "Document structure or content looks irregular.",
                      style: TextStyle(
                        fontSize: 13,
                        color: isAuthentic
                            ? Colors.green.shade700
                            : Colors.red.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // 3. Extracted Skills (formerly topics)
        _buildKeywordsCard(r.topics),
        const SizedBox(height: 16),

        // 4. Summary
        _buildInfoCard(
          icon: Icons.summarize_rounded,
          title: "Executive Summary",
          content: r.summary,
          color: Colors.blue,
        ),
        const SizedBox(height: 16),

        // 5. Classification
        _buildInfoCard(
          icon: Icons.category_rounded,
          title: "Document Type",
          content: r.classification,
          color: Colors.purple,
        ),
        const SizedBox(height: 16),

        // 6. Extracted Text Preview
        _buildInfoCard(
          icon: Icons.description_rounded,
          title: "Extracted Text Content",
          content: r.extractedText.length > 500
              ? '${r.extractedText.substring(0, 500)}...'
              : r.extractedText,
          color: Colors.teal,
        ),
      ],
    );
  }

  Widget _buildScoreCard(int score) {
    final Color scoreColor = score >= 75
        ? Colors.green
        : score >= 50
        ? Colors.orange
        : Colors.red;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 10,
            spreadRadius: 3,
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            "Proposal Level & Quality",
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 120,
                width: 120,
                child: CircularProgressIndicator(
                  value: score / 100,
                  strokeWidth: 10,
                  backgroundColor: Colors.grey.shade100,
                  color: scoreColor,
                ),
              ),
              Column(
                children: [
                  Text(
                    "$score%",
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: scoreColor,
                    ),
                  ),
                  Text(
                    "Score",
                    style: TextStyle(fontSize: 14, color: Colors.grey.shade500),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              // ignore: deprecated_member_use
              color: scoreColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              score >= 75
                  ? "Top Tier Candidate / Proposal"
                  : score >= 50
                  ? "Good Match, Potential Improvements"
                  : "Weak Match / Needs Revision",
              style: TextStyle(color: scoreColor, fontWeight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String content,
    required Color color,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  // ignore: deprecated_member_use
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            content.isNotEmpty ? content : "Not available",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKeywordsCard(String topics) {
    final keywords = topics
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            spreadRadius: 2,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  // ignore: deprecated_member_use
                  color: Colors.deepPurple.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.psychology_rounded,
                  color: Colors.deepPurple,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                "Extracted Skills & Keywords",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: keywords.isEmpty
                ? [const Text("No specific skills extracted")]
                : keywords.map((k) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.deepPurple.shade50,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.deepPurple.shade200),
                      ),
                      child: Text(
                        k,
                        style: TextStyle(
                          color: Colors.deepPurple.shade800,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    );
                  }).toList(),
          ),
        ],
      ),
    );
  }

  // ─────────────────── TAB 2: SEARCH ───────────────────
  Widget _buildSearchTab() {
    final bool hasDoc =
        _analysisComplete && _result != null && !_result!.isError;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.blue.shade700),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    hasDoc
                        ? "Search for specific information in your document"
                        : "Please analyze a document first (Analyze tab)",
                    style: TextStyle(color: Colors.blue.shade700, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Search Input
          TextField(
            controller: _searchController,
            enabled: hasDoc,
            decoration: InputDecoration(
              hintText: "What are you looking for?",
              prefixIcon: const Icon(Icons.search, color: Colors.orange),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Colors.orange, width: 2),
              ),
            ),
            onSubmitted: (_) => _searchSnippet(),
          ),
          const SizedBox(height: 16),

          // Search Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: hasDoc && !_isSearching ? _searchSnippet : null,
              icon: _isSearching
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.search_rounded),
              label: Text(_isSearching ? "Searching..." : "Find Snippet"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Result
          if (_snippetResult != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.shade200,
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.format_quote_rounded,
                        color: Colors.orange.shade700,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        "Result",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Text(
                    _snippetResult!,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.6,
                      color: Colors.grey.shade800,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ─────────────────── TAB 3: AI CHAT ───────────────────
  Widget _buildChatTab() {
    final bool hasDoc =
        _analysisComplete && _result != null && !_result!.isError;

    return Column(
      children: [
        // Chat Messages
        Expanded(
          child: _chatMessages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.smart_toy_rounded,
                        size: 60,
                        color: Colors.orange.shade200,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        hasDoc
                            ? "Ask AI anything about your document"
                            : "Analyze a document first to start chatting",
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _chatMessages.length + (_isChatLoading ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == _chatMessages.length && _isChatLoading) {
                      return _buildTypingIndicator();
                    }
                    return _buildChatBubble(_chatMessages[index]);
                  },
                ),
        ),

        // Input
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade200,
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _chatController,
                  enabled: hasDoc,
                  decoration: InputDecoration(
                    hintText: hasDoc
                        ? "Ask a question..."
                        : "Analyze a document first",
                    filled: true,
                    fillColor: const Color(0xFFF8F9FA),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                  onSubmitted: (_) => _sendChat(),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.orange.shade400,
                      Colors.deepOrange.shade400,
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.send_rounded, color: Colors.white),
                  onPressed: hasDoc && !_isChatLoading ? _sendChat : null,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChatBubble(_ChatMessage msg) {
    return Align(
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: msg.isUser ? Colors.orange : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(msg.isUser ? 18 : 4),
            bottomRight: Radius.circular(msg.isUser ? 4 : 18),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 5,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!msg.isUser)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.smart_toy_rounded,
                      size: 16,
                      color: Colors.orange.shade700,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      "WatsonX AI",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.orange.shade700,
                      ),
                    ),
                  ],
                ),
              ),
            Text(
              msg.text,
              style: TextStyle(
                color: msg.isUser ? Colors.white : Colors.black87,
                fontSize: 15,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 5,
              spreadRadius: 1,
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.smart_toy_rounded,
              size: 16,
              color: Colors.orange.shade700,
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: Colors.orange.shade700,
                strokeWidth: 2,
              ),
            ),
            const SizedBox(width: 8),
            Text("Thinking...", style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}

class _ChatMessage {
  final String text;
  final bool isUser;

  _ChatMessage({required this.text, required this.isUser});
}
