import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get current user
  User? get currentUser => _auth.currentUser;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // Sign in with email and password
  Future<Map<String, dynamic>> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      debugPrint('[AuthService] Signed in user: ${credential.user!.uid}');

      // Get user role from Firestore with a timeout
      String role = 'customer';
      debugPrint('[AuthService] Attempting to fetch role for UID: ${credential.user!.uid}');
      
      try {
        final userDoc = await _firestore
            .collection('users')
            .doc(credential.user!.uid)
            .get()
            .timeout(const Duration(seconds: 10));

        if (userDoc.exists) {
          final data = userDoc.data();
          role = data?['role'] ?? 'customer';
          debugPrint('[AuthService] Firestore document found!');
          debugPrint('[AuthService] Document data: $data');
          debugPrint('[AuthService] Resolved role: $role');
        } else {
          debugPrint('[AuthService] CRITICAL: No Firestore document found for UID: ${credential.user!.uid}');
          debugPrint('[AuthService] This means the account exists in Auth but was never created in Firestore.');
        }
      } catch (firestoreError) {
        debugPrint('[AuthService] Firestore ERROR: $firestoreError');
        debugPrint('[AuthService] This is usually caused by missing/incorrect Firestore Security Rules.');
      }

      // Hardcoded fallbacks for testing (Temporary)
      final normalizedEmail = email.trim().toLowerCase();
      if (role == 'customer') {
        if (normalizedEmail == 'admin@motofix.com') {
          role = 'admin';
          debugPrint('[AuthService] Fallback applied: ADMIN');
        } else if (normalizedEmail.contains('vendor')) {
          // If the email contains 'vendor', we'll treat it as a vendor for testing
          role = 'vendor';
          debugPrint('[AuthService] Fallback applied: VENDOR (based on email)');
        } else if (normalizedEmail.contains('rider')) {
          role = 'rider';
          debugPrint('[AuthService] Fallback applied: RIDER (based on email)');
        }
      }

      return {'success': true, 'role': role, 'user': credential.user};
    } on FirebaseAuthException catch (e) {
      debugPrint('[AuthService] Auth error: ${e.code}');
      return {'success': false, 'error': _getErrorMessage(e.code)};
    } catch (e) {
      debugPrint('[AuthService] Unexpected error: $e');
      return {'success': false, 'error': 'An unexpected error occurred.'};
    }
  }

  // Sign up (Customer only)
  Future<Map<String, dynamic>> signUp(
      String fullName, String email, String password, {Map<String, dynamic>? extraData}) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      await credential.user!.updateDisplayName(fullName.trim());

      // Create user document in Firestore with a timeout to prevent hanging
      try {
        final Map<String, dynamic> userData = {
          'uid': credential.user!.uid,
          'fullName': fullName.trim(),
          'email': email.trim(),
          'role': 'customer',
          'createdAt': FieldValue.serverTimestamp(),
          'isActive': true,
        };
        
        if (extraData != null) {
          userData.addAll(extraData);
        }

        await _firestore.collection('users').doc(credential.user!.uid).set(userData).timeout(const Duration(seconds: 10));
        debugPrint('[AuthService] Customer Firestore doc created');
      } catch (firestoreError) {
        debugPrint('[AuthService] Firestore write failed or timed out: $firestoreError');
      }

      return {'success': true, 'role': 'customer', 'user': credential.user};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'error': _getErrorMessage(e.code)};
    } catch (e) {
      return {'success': false, 'error': 'An unexpected error occurred.'};
    }
  }

  // Create admin account (one-time setup)
  Future<Map<String, dynamic>> createAdminAccount(
      String fullName, String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      await credential.user!.updateDisplayName(fullName.trim());

      await _firestore.collection('users').doc(credential.user!.uid).set({
        'uid': credential.user!.uid,
        'fullName': fullName.trim(),
        'email': email.trim(),
        'role': 'admin',
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
      });

      return {'success': true, 'role': 'admin', 'user': credential.user};
    } on FirebaseAuthException catch (e) {
      return {'success': false, 'error': _getErrorMessage(e.code)};
    } catch (e) {
      return {'success': false, 'error': 'An unexpected error occurred: $e'};
    }
  }

  // Admin-only: Create a Vendor or Rider account
  // Note: We use a temporary secondary app instance so the admin doesn't get signed out
  Future<Map<String, dynamic>> createRoleAccount({
    required String fullName,
    required String email,
    required String password,
    required String role, // 'vendor' or 'rider'
  }) async {
    FirebaseApp? secondaryApp;
    try {
      // Create a secondary app instance
      secondaryApp = await Firebase.initializeApp(
        name: 'SecondaryApp',
        options: Firebase.app().options,
      );

      final secondaryAuth = FirebaseAuth.instanceFor(app: secondaryApp);
      
      final credential = await secondaryAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      await credential.user!.updateDisplayName(fullName.trim());

      // Create user document in Firestore
      await _firestore.collection('users').doc(credential.user!.uid).set({
        'uid': credential.user!.uid,
        'fullName': fullName.trim(),
        'email': email.trim(),
        'role': role,
        'createdAt': FieldValue.serverTimestamp(),
        'isActive': true,
      });

      // Cleanup: Sign out and delete secondary app
      await secondaryAuth.signOut();
      await secondaryApp.delete();

      debugPrint('[AuthService] $role account created successfully: $email');
      return {'success': true, 'role': role, 'user': credential.user};
    } on FirebaseAuthException catch (e) {
      if (secondaryApp != null) await secondaryApp.delete();
      return {'success': false, 'error': _getErrorMessage(e.code)};
    } catch (e) {
      if (secondaryApp != null) await secondaryApp.delete();
      return {'success': false, 'error': 'An unexpected error occurred: $e'};
    }
  }

  // Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }

  // Get user role from Firestore
  Future<String> getUserRole(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      return doc.data()?['role'] ?? 'customer';
    } catch (e) {
      debugPrint('[AuthService] getUserRole failed: $e');
      return 'customer';
    }
  }

  // Friendly error messages
  String _getErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found with this email.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'email-already-in-use':
        return 'An account already exists with this email.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'invalid-credential':
        return 'Invalid email or password.';
      default:
        return 'Authentication failed. Please try again.';
    }
  }
}
