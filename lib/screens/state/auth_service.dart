// ignore_for_file: unused_local_variable

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'dart:convert';
import 'package:flutter/foundation.dart';

const _secureStorage = FlutterSecureStorage();

class User {
  final String id;
  final String name;
  final String email;
  final String role;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory User.fromMap(Map<String, dynamic> map, String id) {
    return User(
      id: id,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'freelancer',
    );
  }
}

class LocalAuthService {
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const _userCollection = "users";
  static const _emailKey = "current_user_email";
  static const _passwordKey = "current_user_password";

  static String _hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  /// REGISTER USER
  static Future<Map<String, dynamic>> registerUser({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    try {
      final existingUser = await _db
          .collection(_userCollection)
          .where("email", isEqualTo: email)
          .get();

      if (existingUser.docs.isNotEmpty) {
        return {"success": false, "message": "Email already exists"};
      }

      final hashedPassword = _hashPassword(password);

      final doc = await _db.collection(_userCollection).add({
        "name": name,
        "email": email,
        "password": hashedPassword,
        "role": role,
        "createdAt": FieldValue.serverTimestamp(),
      });

      await _secureStorage.write(key: _emailKey, value: email);
      await _secureStorage.write(key: _passwordKey, value: hashedPassword);

      debugPrint("User registered: $email");

      return {"success": true};
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  /// LOGIN USER
  static Future<Map<String, dynamic>> loginUser({
    required String email,
    required String password,
  }) async {
    try {
      final hashedPassword = _hashPassword(password);

      final result = await _db
          .collection(_userCollection)
          .where("email", isEqualTo: email)
          .get();

      if (result.docs.isEmpty) {
        return {"success": false, "message": "User not found"};
      }

      final userDoc = result.docs.first;

      if (userDoc["password"] != hashedPassword) {
        return {"success": false, "message": "Wrong password"};
      }

      await _secureStorage.write(key: _emailKey, value: email);
      await _secureStorage.write(key: _passwordKey, value: hashedPassword);

      return {
        "success": true,
        "user": User.fromMap(userDoc.data(), userDoc.id),
      };
    } catch (e) {
      return {"success": false, "message": e.toString()};
    }
  }

  /// AUTO LOGIN
  static Future<Map<String, dynamic>> checkAutoLogin() async {
    try {
      final email = await _secureStorage.read(key: _emailKey);
      final password = await _secureStorage.read(key: _passwordKey);

      if (email == null || password == null) {
        return {"isLoggedIn": false};
      }

      final result = await _db
          .collection(_userCollection)
          .where("email", isEqualTo: email)
          .get();

      if (result.docs.isEmpty) {
        return {"isLoggedIn": false};
      }

      final userDoc = result.docs.first;

      if (userDoc["password"] == password) {
        return {
          "isLoggedIn": true,
          "user": User.fromMap(userDoc.data(), userDoc.id),
        };
      }

      return {"isLoggedIn": false};
    } catch (e) {
      debugPrint(e.toString());
      return {"isLoggedIn": false};
    }
  }

  /// GET CURRENT USER
  static Future<User?> getCurrentUser() async {
    try {
      final email = await _secureStorage.read(key: _emailKey);

      if (email == null) return null;

      final result = await _db
          .collection(_userCollection)
          .where("email", isEqualTo: email)
          .get();

      if (result.docs.isEmpty) return null;

      final doc = result.docs.first;

      return User.fromMap(doc.data(), doc.id);
    } catch (e) {
      return null;
    }
  }

  /// LOGOUT
  static Future<void> logout() async {
    await _secureStorage.delete(key: _emailKey);
    await _secureStorage.delete(key: _passwordKey);
  }
}
