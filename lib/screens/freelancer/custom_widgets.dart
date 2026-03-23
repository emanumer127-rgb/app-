import 'package:flutter/material.dart';

// 1. Professional Text Field
class MyTextField extends StatelessWidget {
  final String hintText;
  final TextEditingController controller;
  final bool isDescription;

  MyTextField({
    required this.hintText,
    required this.controller,
    this.isDescription = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        maxLines: isDescription ? 4 : 1,
        decoration: InputDecoration(
          hintText: hintText,
          filled: true,
          fillColor: Colors.grey[100],
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: EdgeInsets.all(16),
        ),
      ),
    );
  }
}

// 2. Professional Gradient Button
class MyPrimaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  MyPrimaryButton({required this.text, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 55,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blueAccent, // Apne theme ka color dein
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(text, style: TextStyle(fontSize: 18, color: Colors.white)),
      ),
    );
  }
}
