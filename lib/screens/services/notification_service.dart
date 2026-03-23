import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'firebase_service.dart';

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // Use a StreamController for local/mock notifications when Firebase is off
  static final StreamController<List<Map<String, dynamic>>>
  _mockStreamController =
      StreamController<List<Map<String, dynamic>>>.broadcast();
  static final List<Map<String, dynamic>> _mockNotifications = [];

  static FirebaseFirestore? get _db {
    if (!FirebaseService.isInitialized) return null;
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      return null;
    }
  }

  /// Initialize FCM and request permissions
  static Future<void> initialize() async {
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      debugPrint('User granted notification permission');
    }

    // Get token for this device
    String? token = await _messaging.getToken();
    if (token != null) {
      debugPrint("Device Token: $token");
      // Note: You would typically save this token to the user document in Firestore
    }
  }

  /// Sends a notification. Bridges to Firestore if available, otherwise sets a local mock.
  static Future<void> sendNotification({
    required String title,
    required String body,
    required String recipientRole,
    String? recipientId,
  }) async {
    final newNotif = {
      'title': title,
      'body': body,
      'recipientRole': recipientRole,
      'recipientId': recipientId,
      'time': 'Just now',
      'createdAt': DateTime.now().toIso8601String(),
    };

    // 1. Try Firestore
    if (FirebaseService.isInitialized && _db != null) {
      try {
        await _db!.collection('notifications').add({
          ...newNotif,
          'createdAt': FieldValue.serverTimestamp(),
          'isRead': false,
        });
      } catch (e) {
        debugPrint("Firestore send failed: $e");
      }
    }

    // 2. Always update local mock (for same-tab demo or fallback)
    _mockNotifications.insert(0, newNotif);
    _mockStreamController.add(List.from(_mockNotifications));
  }

  /// Streams notifications. Returns Firestore stream if available, otherwise local mock stream.
  static Stream<Object?> getNotifications(String role) {
    try {
      if (FirebaseService.isInitialized) {
        final db = _db;
        if (db != null) {
          return db
              .collection('notifications')
              .where('recipientRole', isEqualTo: role)
              .orderBy('createdAt', descending: true)
              .snapshots();
        }
      }
    } catch (e) {
      debugPrint("Firebase Stream Error (Safe Fallback): $e");
    }

    // Return the mock stream filtered by role as a safe fallback
    return _mockStreamController.stream.map(
      (list) => list.where((n) => n['recipientRole'] == role).toList(),
    );
  }

  /// Returns current mock notifications for initial state
  static List<Map<String, dynamic>> getInitialMockNotifications(String role) {
    return _mockNotifications.where((n) => n['recipientRole'] == role).toList();
  }
}
