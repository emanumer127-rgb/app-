import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'notification_service.dart';

class FirebaseService {
  static bool isInitialized = false;
  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  /// Initialize Firebase. Call this before using other methods.
  static Future<void> init() async {
    try {
      isInitialized = true;
      debugPrint("FirebaseService ready");

      // Initialize Push Notifications
      await NotificationService.initialize();

      // Seed Demo Profiles
      await seedDemoProfiles();
    } catch (e) {
      debugPrint("FirebaseService init error: $e");
      isInitialized = false;
    }
  }

  static Future<void> seedDemoProfiles() async {
    final users = await _db.collection('users').limit(1).get();
    if (users.docs.length > 5) return; // Already seeded

    final demoProfiles = [
      {
        'id': 'sarah_ahmed',
        'name': 'Sarah Ahmed',
        'role': 'freelancer',
        'skills': ['UI/UX Design', 'Figma', 'Mobile App Design'],
        'isVerified': true,
        'profileImage':
            'https://images.unsplash.com/photo-1494790108377-be9c29b29330?q=80&w=200&h=200&auto=format&fit=crop',
        'bio': 'Award-winning UI/UX Designer with 5+ years of experience.',
      },
      {
        'id': 'rohan_mehta',
        'name': 'Rohan Mehta',
        'role': 'freelancer',
        'skills': ['Flutter', 'Node.js', 'Firebase', 'Full Stack'],
        'isVerified': true,
        'profileImage':
            'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?q=80&w=200&h=200&auto=format&fit=crop',
        'bio': 'Expert Full Stack Developer specializing in real-time apps.',
      },
    ];

    for (var profile in demoProfiles) {
      await _db.collection('users').doc(profile['id'] as String).set(profile);
    }
    debugPrint("Demo profiles seeded successfully");
  }

  /// Save a map of data to the given collection.
  static Future<DocumentReference?> save(
    String collection,
    Map<String, dynamic> data,
  ) async {
    if (!isInitialized) return null;
    return await _db.collection(collection).add({
      ...data,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  static Future<List<Map<String, dynamic>>?> getAllDocuments(String s) async {
    if (!isInitialized) return null;
    final snapshot = await _db.collection(s).get();
    return snapshot.docs.map((doc) => doc.data()).toList();
  }
}
