import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

class AuthViewModel extends ChangeNotifier {
  AuthViewModel(this.setupError) {
    if (setupError == null)
      FirebaseAuth.instance.authStateChanges().listen((_) => notifyListeners());
  }
  final String? setupError;
  User? get user =>
      setupError == null ? FirebaseAuth.instance.currentUser : null;
  Future<void> login(String email, String password) async {
    await FirebaseAuth.instance.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    notifyListeners();
  }

  Future<void> register(String name, String email, String password) async {
    final result = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await result.user!.updateDisplayName(name.trim());
    await FirebaseFirestore.instance
        .collection('users')
        .doc(result.user!.uid)
        .set({
          'name': name.trim(),
          'email': email.trim(),
          'createdAt': FieldValue.serverTimestamp(),
        });
    notifyListeners();
  }

  Future<void> resetPassword(String email) =>
      FirebaseAuth.instance.sendPasswordResetEmail(email: email.trim());
  Future<void> logout() => FirebaseAuth.instance.signOut();
}
