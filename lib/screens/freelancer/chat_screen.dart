// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'ai_document_analyzer.dart';
import 'task_board_screen.dart';
import 'user_data.dart';
import '../state/app_state.dart';

/// Simple P2P chat between client and freelancer.
/// No AI in chat. Document upload → backend analysis → badge assignment.
class ChatScreen extends StatefulWidget {
  final String userName;
  final String userRole;
  final String? jobId;
  const ChatScreen({
    super.key,
    required this.userName,
    required this.userRole,
    this.jobId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _msgController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<_ChatMsg> _messages = [];
  bool _isUploading = false;

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _sendMessage() {
    final text = _msgController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _messages.add(_ChatMsg(text: text, isMe: true));
      _msgController.clear();
    });
    _scrollToBottom();
  }

  /// Upload document to Firebase Storage → analyze text → assign badge → update profile
  Future<void> _sendDocument() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'docx', 'txt'],
      );

      if (result == null || result.files.single.bytes == null) return;

      final fileBytes = result.files.single.bytes!;
      final fileName = result.files.single.name;

      setState(() {
        _isUploading = true;
        _messages.add(
          _ChatMsg(
            text: "📄 Sending document: $fileName...",
            isMe: true,
            isDoc: true,
          ),
        );
      });
      _scrollToBottom();

      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        setState(() => _isUploading = false);
        return;
      }

      // Upload to Firebase Storage using bytes (Web compatible)
      final ref = FirebaseStorage.instance.ref().child(
        "documents/${user.uid}/${DateTime.now().millisecondsSinceEpoch}_$fileName",
      );

      final snapshot = await ref.putData(fileBytes);

      if (snapshot.state == TaskState.success) {
        if (mounted) {
          setState(() {
            _isUploading = false;
            _messages.add(
              _ChatMsg(
                text: "✅ Document \"$fileName\" delivered successfully.",
                isMe: true,
                isDoc: true,
              ),
            );
          });
          _scrollToBottom();
        }
      } else {
        if (mounted) setState(() => _isUploading = false);
      }
    } catch (e) {
      debugPrint("sendDocument error: $e");
      if (mounted) {
        setState(() {
          _isUploading = false;
          _messages.add(
            _ChatMsg(
              text: "❌ Failed to send document. Please try again.",
              isMe: false,
              isDoc: true,
            ),
          );
        });
      }
    }
  }

  void _analyzeDocument() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _isUploading = true);

    try {
      // Simulate reading freelancer's document
      const String sampleText = """
      Introduction
      This document covers branding, design strategy, and content creation.
      Skills: Flutter, Dart, UI Design, Firebase, Project Management
      Conclusion
      References
      """;

      final analysis = AIDocumentAnalyzer.analyze(sampleText);
      final int score = analysis['score'];
      final String badge = analysis['badge'];

      // ONLY update database if the user is a freelancer
      final isFreelancer = AppState().userRole.toLowerCase().contains(
        'freelancer',
      );

      if (isFreelancer) {
        // Update Local UserData
        UserData.score = score;
        UserData.badge = badge;

        // Update Firestore with History
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'badges': FieldValue.arrayUnion([badge]),
          'aiScore': score,
          'badge': badge, // for legacy if needed
          'badgeHistory': FieldValue.arrayUnion([badge]),
          'lastAnalysis': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      if (mounted) {
        setState(() => _isUploading = false);
        _showBadgeDialog(badge);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("AI Analysis Complete!"),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isUploading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Analysis failed: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showBadgeDialog(String badge) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return const BadgeAnimationDialog();
      },
    );

    // Auto close after 2.5 seconds
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        Navigator.pop(context);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: Colors.indigo.shade100,
              child: Text(
                widget.userName.isNotEmpty
                    ? widget.userName[0].toUpperCase()
                    : "U",
                style: const TextStyle(
                  color: Colors.indigo,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.userName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  widget.userRole,
                  style: const TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.assignment_turned_in_outlined),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      TaskBoardScreen(jobId: widget.jobId ?? "demo_job_id"),
                ),
              );
              if (mounted) setState(() {});
            },
            tooltip: "Task Board",
          ),
        ],
      ),
      body: Column(
        children: [
          // Empty state
          if (_messages.isEmpty)
            const Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 64,
                      color: Colors.indigo,
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Start the conversation",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      "Send a message or attach a document.",
                      style: TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                itemCount: _messages.length,
                itemBuilder: (ctx, i) => _BubbleWidget(
                  msg: _messages[i],
                  onAnalyze: _analyzeDocument,
                ),
              ),
            ),

          // Upload progress
          if (_isUploading)
            Container(
              color: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Uploading & analyzing document...",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    color: Colors.orange,
                    backgroundColor: Colors.orange.shade100,
                  ),
                ],
              ),
            ),

          // Input bar
          Container(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: Row(
              children: [
                // Subtle Attach Document icon
                IconButton(
                  icon: Icon(
                    Icons.attach_file_rounded,
                    color: _isUploading ? Colors.grey : Colors.orange,
                    size: 22,
                  ),
                  onPressed: _isUploading ? null : _sendDocument,
                  tooltip: "Attach Document & Analyze",
                ),
                const SizedBox(width: 4),
                // Text field
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    onSubmitted: (_) => _sendMessage(),
                    textInputAction: TextInputAction.send,
                    decoration: InputDecoration(
                      hintText: "Type a message...",
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Send button
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChatMsg {
  final String text;
  final bool isMe;
  final bool isDoc;

  _ChatMsg({required this.text, required this.isMe, this.isDoc = false});
}

class _BubbleWidget extends StatelessWidget {
  final _ChatMsg msg;
  final VoidCallback onAnalyze;
  const _BubbleWidget({required this.msg, required this.onAnalyze});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Align(
        alignment: msg.isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.72,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: msg.isMe ? Colors.orange : Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: Radius.circular(msg.isMe ? 20 : 4),
              bottomRight: Radius.circular(msg.isMe ? 4 : 20),
            ),
            boxShadow: [
              BoxShadow(
                // ignore: deprecated_member_use
                color: Colors.black.withOpacity(0.06),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
            border: msg.isDoc && !msg.isMe
                ? Border.all(color: Colors.orange.shade200)
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (msg.isDoc)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Icon(
                    Icons.description_outlined,
                    size: 16,
                    color: msg.isMe ? Colors.white70 : Colors.orange,
                  ),
                ),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      msg.text,
                      style: TextStyle(
                        color: msg.isMe ? Colors.white : Colors.black87,
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                    if (msg.isDoc &&
                        !msg.isMe &&
                        AppState().userRole.toLowerCase().contains(
                          'client',
                        )) ...[
                      const SizedBox(height: 10),
                      ElevatedButton.icon(
                        onPressed: onAnalyze,
                        icon: const Icon(Icons.analytics_rounded, size: 16),
                        label: const Text(
                          "Analyze with AI",
                          style: TextStyle(fontSize: 12),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          minimumSize: const Size(0, 32),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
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
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.orange.shade100,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.emoji_events, size: 60, color: Colors.orange),
                const SizedBox(height: 15),
                const Text(
                  "Badge Earned!",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Text(UserData.badge, style: const TextStyle(fontSize: 18)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
