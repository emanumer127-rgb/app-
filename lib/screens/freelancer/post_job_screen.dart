import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Aapke controllers jo UI mein use ho rahe hain
final TextEditingController titleController = TextEditingController();
final TextEditingController descController = TextEditingController();
final TextEditingController budgetController = TextEditingController();
String selectedCategory = "Graphic Design"; // Default value [cite: 11]

bool isLoading = false;

// Ye function 'Post Job' button par call hoga
Future<void> uploadJob(BuildContext context) async {
  if (titleController.text.isEmpty ||
      descController.text.isEmpty ||
      budgetController.text.isEmpty) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Please fill all fields!")));
    return;
  }

  // Loading start
  isLoading = true;

  try {
    String uid = FirebaseAuth.instance.currentUser!.uid;

    // Firestore mein data add ho raha hai
    await FirebaseFirestore.instance.collection('jobs').add({
      'title': titleController.text.trim(),
      'description': descController.text.trim(),
      'category': selectedCategory,
      'budget': budgetController.text.trim(),
      'clientId': uid,
      'postedAt': FieldValue.serverTimestamp(),
    });

    // Success Message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: Colors.green,
        content: Text("Job Posted Successfully! ✅"),
      ),
    );

    // Form clear kar dein
    titleController.clear();
    descController.clear();
    budgetController.clear();
  } catch (e) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Error: ${e.toString()}")));
  } finally {
    isLoading = false;
  }
}
