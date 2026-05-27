import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  final DatabaseReference _userRef =
      FirebaseDatabase.instance.ref().child('users');

  /// REGISTER USER  
  Future<User?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {      
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = credential.user;

      if (user != null) {      
        await _userRef.child(user.uid).set({
          "uid": user.uid,
          "name": name,
          "email": email,
          "createdAt": DateTime.now().toIso8601String(),
        });
      }

      return user;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? "Registration failed";
    }
  }

  /// LOGIN USER
  Future<User?> login({
    required String email,
    required String password,
  }) async {
    try {
      UserCredential credential =
          await _auth.signInWithEmailAndPassword(email: email, password: password);

      return credential.user;
    } on FirebaseAuthException catch (e) {
      throw e.message ?? "Login failed";
    }
  }

  /// LOGOUT USER
  Future<void> logout() async {
    await _auth.signOut();
  }

  /// CHECK CURRENT USER
  User? get currentUser => _auth.currentUser;

  /// Listen ketika user login / logout
  Stream<User?> authStateChanges() => _auth.authStateChanges();
}