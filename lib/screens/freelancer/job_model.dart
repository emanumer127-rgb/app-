import 'package:cloud_firestore/cloud_firestore.dart';

class JobModel {
  String? id;
  String title;
  String description;
  String category;
  String budget;
  String clientId;
  DateTime postedAt;

  JobModel({
    this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.budget,
    required this.clientId,
    required this.postedAt,
  });

  // Data ko Map mein convert karne ke liye (Firestore ke liye)
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'category': category,
      'budget': budget,
      'clientId': clientId,
      'postedAt': postedAt,
    };
  }
}
