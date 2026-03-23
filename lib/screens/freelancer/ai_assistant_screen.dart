import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/ai_service.dart';
import '../state/auth_state.dart';

class SkillLinkAssistantPage extends StatefulWidget {
  const SkillLinkAssistantPage({super.key});

  @override
  State<SkillLinkAssistantPage> createState() => _SkillLinkAssistantPageState();
}

class _SkillLinkAssistantPageState extends State<SkillLinkAssistantPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final AIService _aiService = AIService();
  bool _isTyping = false;

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // Message send karne ka function
  void sendMessage(String text) async {
    if (text.trim().isEmpty) return;

    final authState = context.read<AuthState>();
    final userId = authState.currentUser?.id ?? 'anonymous';

    final role = authState.currentUser?.role ?? 'unknown';

    // 1. User ka message Firestore mein save karein
    await FirebaseFirestore.instance.collection('ai_chats').add({
      'text': text,
      'sender': 'user',
      'userId': userId,
      'role': role.toLowerCase(),
      'timestamp': FieldValue.serverTimestamp(),
    });

    _messageController.clear();
    setState(() => _isTyping = true);

    // 2. Yahan AI Response ka logic (Gemini API)
    try {
      final aiResponse = await _aiService.getAIResponse(text);

      final cleanResponse = aiResponse.trim().isEmpty
          ? "I processed your request but couldn't generate a text response. Please try rephrasing or check your API quota."
          : aiResponse;

      await FirebaseFirestore.instance.collection('ai_chats').add({
        'text': cleanResponse,
        'sender': 'ai',
        'userId': userId,
        'role': role.toLowerCase(),
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      String errorMessage = "Connection Error: $e";
      if (e.toString().contains("quota")) {
        errorMessage =
            "API Quota Exceeded. Please try again later or check your Gemini billing.";
      } else if (e.toString().contains("404")) {
        errorMessage =
            "Model not found. Please verify the Gemini model name in ai_service.dart.";
      }

      await FirebaseFirestore.instance.collection('ai_chats').add({
        'text': errorMessage,
        'sender': 'ai',
        'userId': userId,
        'role': role.toLowerCase(),
        'timestamp': FieldValue.serverTimestamp(),
      });
    } finally {
      if (mounted) setState(() => _isTyping = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthState>();
    final userId = authState.currentUser?.id ?? 'anonymous';

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("SkillLink AI Assistant"),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('ai_chats')
                  .where('userId', isEqualTo: userId)
                  .where(
                    'role',
                    isEqualTo: (authState.currentUser?.role ?? 'unknown')
                        .toLowerCase(),
                  )
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.orange),
                  );
                }

                final docs = snapshot.data?.docs ?? [];
                // Sort in memory instead of Firestore to avoid composite index requirement
                final sortedDocs = List.from(docs);
                sortedDocs.sort((a, b) {
                  Timestamp tA = a['timestamp'] ?? Timestamp.now();
                  Timestamp tB = b['timestamp'] ?? Timestamp.now();
                  return tB.compareTo(tA);
                });

                if (docs.isEmpty) {
                  return Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(40),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            size: 80,
                            color: Colors.orange.withOpacity(0.5),
                          ),
                          const SizedBox(height: 24),
                          const Text(
                            "Welcome to SkillLink AI!",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.orange,
                            ),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            "I'm your official guide to the platform. I can help you find jobs, explain match scores, or guide you through the Task Board.",
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                          ),
                          const SizedBox(height: 30),
                          _buildQuickActionButton(
                            "How do Match Scores work?",
                            sendMessage,
                          ),
                          _buildQuickActionButton(
                            "Show me how to switch roles",
                            sendMessage,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  padding: const EdgeInsets.all(20),
                  itemCount: sortedDocs.length,
                  itemBuilder: (context, index) {
                    final data =
                        sortedDocs[index].data() as Map<String, dynamic>;
                    bool isUser = data['sender'] == 'user';
                    return _chatBubble(data['text'] ?? '', isUser);
                  },
                );
              },
            ),
          ),
          if (_isTyping)
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 8.0,
                horizontal: 20,
              ),
              child: Row(
                children: [
                  const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "SkillLink AI is thinking...",
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
          _buildInputArea(),
        ],
      ),
    );
  }

  Widget _buildQuickActionButton(String text, Function(String) onPressed) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: OutlinedButton(
        onPressed: () => onPressed(text),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: Colors.orange),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          minimumSize: const Size(double.infinity, 45),
        ),
        child: Text(text, style: const TextStyle(color: Colors.orange)),
      ),
    );
  }

  Widget _chatBubble(String text, bool isUser) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: isUser
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.75,
            ),
            decoration: BoxDecoration(
              color: isUser ? Colors.orange : Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(20),
                topRight: const Radius.circular(20),
                bottomLeft: Radius.circular(isUser ? 20 : 4),
                bottomRight: Radius.circular(isUser ? 4 : 20),
              ),
              boxShadow: [
                if (!isUser)
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 5,
                    offset: const Offset(0, 2),
                  ),
              ],
            ),
            child: Text(
              text,
              style: TextStyle(
                color: isUser ? Colors.white : Colors.black87,
                fontSize: 15,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isUser ? "You" : "SkillLink AI",
            style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: _messageController,
                decoration: InputDecoration(
                  hintText: "Ask AI...",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(25),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                ),
                onSubmitted: (_) => sendMessage(_messageController.text),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: () => sendMessage(_messageController.text),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: const BoxDecoration(
                  color: Colors.orange,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.send_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
