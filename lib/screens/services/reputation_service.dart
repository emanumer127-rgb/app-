import 'package:cloud_firestore/cloud_firestore.dart';

class ReputationService {
  // Review save karne ka function
  static Future<void> completeAndRate(
    String freelancerId,
    String jobId,
    double rating,
  ) async {
    try {
      // 1. Update Freelancer Profile
      await FirebaseFirestore.instance
          .collection('users')
          .doc(freelancerId)
          .update({
            'rating': rating, // Example: 4.5
            'reviewsCount': FieldValue.increment(1),
          });

      // 2. Project ko 'completed' status de dein
      await FirebaseFirestore.instance.collection('jobs').doc(jobId).update({
        'status': 'completed',
        'completedAt': FieldValue.serverTimestamp(),
      });

      print("Review and Completion Successful!");
    } catch (e) {
      print("Error in completeAndRate: $e");
    }
  }

  // Backward compatibility for task_screen.dart
  static Future<void> updateFreelancerReputation(
    String uid,
    double rating,
  ) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'rating': rating,
        'reviewsCount': FieldValue.increment(1),
        'lastRatedAt': FieldValue.serverTimestamp(),
      });
      print("Reputation updated for $uid");
    } catch (e) {
      print("Error updating reputation: $e");
    }
  }
}
