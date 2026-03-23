import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

// flutter_secure_storage only works on Android/iOS/Desktop — NOT on web.
// All secure storage calls are guarded with !kIsWeb checks below.

class User {
  final String id;
  final String name;
  final String email;
  final String role;
  final DateTime createdAt;
  final List<String> skills;
  final double rating;
  final int completedJobs;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.createdAt,
    this.skills = const [],
    this.rating = 0.0,
    this.completedJobs = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'createdAt': Timestamp.fromDate(createdAt),
      'skills': skills,
      'rating': rating,
      'completedJobs': completedJobs,
    };
  }

  factory User.fromMap(Map<String, dynamic> map, String id) {
    return User(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'freelancer',
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.tryParse(map['createdAt']?.toString() ?? '') ??
                DateTime.now(),
      skills: List<String>.from(map['skills'] ?? []),
      rating: (map['rating'] ?? 0.0).toDouble(),
      completedJobs: map['completedJobs'] ?? 0,
    );
  }
}

class AuthService {
  static final firebase_auth.FirebaseAuth _auth =
      firebase_auth.FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const _userCollectionName = 'users';
  static const _secureStorage = FlutterSecureStorage();
  static const _currentUserKey = 'current_user_email';

  /// Register a new user with FirebaseAuth
  static Future<Map<String, dynamic>> registerUser({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      debugPrint('Attempting registration for: $email');

      // 1. Create user in FirebaseAuth
      final firebase_auth.UserCredential credential = await _auth
          .createUserWithEmailAndPassword(email: email, password: password);

      final String uid = credential.user!.uid;
      debugPrint('Firebase Auth user created: $uid');

      // 2. Create user document in Firestore tied to UID
      await _db.collection(_userCollectionName).doc(uid).set({
        'uid': uid,
        'name': name,
        'email': email,
        'role': role,
        'badge': '',
        'badges': [],
        'score': 0,
        'trustScore': 0.0,
        'completedJobs': 0,
        'reviewsCount': 0,
        'createdAt': FieldValue.serverTimestamp(),
      });
      debugPrint('Firestore document created for: $uid');

      // 3. Update display name in Firebase Auth
      await credential.user!.updateDisplayName(name);

      // 4. Save session locally (skip on web — Firebase Auth handles it)
      if (!kIsWeb) {
        await _secureStorage.write(key: _currentUserKey, value: email);
      }

      debugPrint('User registered successfully: $email');
      return {
        'success': true,
        'message': 'Account created successfully',
        'uid': uid,
      };
    } on firebase_auth.FirebaseAuthException catch (e) {
      debugPrint(
        'FirebaseAuthException during registration: code=${e.code}, message=${e.message}',
      );
      String message;
      switch (e.code) {
        case 'email-already-in-use':
          message = 'This email is already registered. Please sign in instead.';
          break;
        case 'weak-password':
          message = 'Password is too weak. Use at least 6 characters.';
          break;
        case 'invalid-email':
          message = 'The email address is badly formatted.';
          break;
        case 'operation-not-allowed':
          message =
              'Email/Password sign-in is disabled. Please enable it in Firebase Console.';
          break;
        case 'network-request-failed':
          message = 'Network error. Please check your internet connection.';
          break;
        default:
          message = e.message ?? 'Registration failed. Please try again.';
      }
      return {'success': false, 'message': message};
    } catch (e) {
      debugPrint('Unexpected registration error: $e');
      return {
        'success': false,
        'message': 'An unexpected error occurred: ${e.toString()}',
      };
    }
  }

  /// Login a user with FirebaseAuth
  static Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      debugPrint('Attempting login for: $email');

      final firebase_auth.UserCredential credential = await _auth
          .signInWithEmailAndPassword(email: email, password: password);

      final String uid = credential.user!.uid;

      // Fetch profile from Firestore
      final userDoc = await _db.collection(_userCollectionName).doc(uid).get();

      if (!userDoc.exists) {
        return {
          'success': false,
          'message': 'Profile details not found. Please re-register.',
        };
      }

      // Save session locally (skip on web)
      if (!kIsWeb) {
        await _secureStorage.write(key: _currentUserKey, value: email);
      }

      debugPrint('User logged in successfully: $email');
      return {
        'success': true,
        'message': 'Logged in successfully',
        'user': User.fromMap(userDoc.data()!, uid),
      };
    } on firebase_auth.FirebaseAuthException catch (e) {
      debugPrint(
        'FirebaseAuthException during login: ${e.code} — ${e.message}',
      );
      String message;
      switch (e.code) {
        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          message = 'Incorrect email or password. Please try again.';
          break;
        case 'user-disabled':
          message = 'This account has been disabled.';
          break;
        case 'too-many-requests':
          message = 'Too many failed attempts. Please try again later.';
          break;
        case 'network-request-failed':
          message = 'Network error. Please check your internet connection.';
          break;
        default:
          message = e.message ?? 'Login failed. Please try again.';
      }
      return {'success': false, 'message': message};
    } catch (e) {
      debugPrint('Unexpected login error: $e');
      return {
        'success': false,
        'message': 'An unexpected error occurred: ${e.toString()}',
      };
    }
  }

  /// Check if user is already logged in via FirebaseAuth
  static Future<Map<String, dynamic>> checkAutoLogin() async {
    try {
      final firebase_auth.User? currentUser = _auth.currentUser;

      if (currentUser == null) {
        return {'isLoggedIn': false};
      }

      // Fetch profile from Firestore to ensure the session is still valid
      final userDoc = await _db
          .collection(_userCollectionName)
          .doc(currentUser.uid)
          .get();

      if (!userDoc.exists) {
        debugPrint('Firestore profile missing for UID: ${currentUser.uid}');
        await logout();
        return {'isLoggedIn': false};
      }

      debugPrint('Auto-login successful for UID: ${currentUser.uid}');
      return {
        'isLoggedIn': true,
        'user': User.fromMap(userDoc.data()!, currentUser.uid),
      };
    } catch (e) {
      debugPrint('Auto-login check error: $e');
      return {'isLoggedIn': false};
    }
  }

  /// Logout user
  static Future<void> logout() async {
    try {
      await _auth.signOut();
      if (!kIsWeb) {
        await _secureStorage.delete(key: _currentUserKey);
      }
      debugPrint('User logged out');
    } catch (e) {
      debugPrint('Logout error: $e');
    }
  }

  /// Get current logged-in user
  static Future<User?> getCurrentUser() async {
    try {
      final firebase_auth.User? currentUser = _auth.currentUser;
      if (currentUser == null) return null;

      final userDoc = await _db
          .collection(_userCollectionName)
          .doc(currentUser.uid)
          .get();
      if (!userDoc.exists) return null;

      return User.fromMap(userDoc.data()!, currentUser.uid);
    } catch (e) {
      debugPrint('Get current user error: $e');
      return null;
    }
  }

  /// Update user profile
  static Future<Map<String, dynamic>> updateUser({
    required String userId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _db.collection(_userCollectionName).doc(userId).update(data);
      return {'success': true, 'message': 'Profile updated successfully'};
    } catch (e) {
      debugPrint('Update user error: $e');
      return {'success': false, 'message': 'Update failed: $e'};
    }
  }
}
