import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// 🔹 SIGN UP
  Future<User?> signUp(String email, String password) async {
    try {
      UserCredential userCredential =
      await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      return userCredential.user;
    } catch (e) {
      print("Signup Error: $e");
      return null;
    }
  }

  /// 🔹 LOGIN
  Future<User?> signIn(String email, String password) async {
    try {
      UserCredential userCredential =
      await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      return userCredential.user;
    } catch (e) {
      print("Login Error: $e");
      return null;
    }
  }

  /// 🔹 LOGOUT
  Future<void> signOut() async {
    await _auth.signOut();
  }

  /// 🔹 GET CURRENT USER
  User? getCurrentUser() {
    return _auth.currentUser;
  }

  /// 🔹 CHECK IF USER IS LOGGED IN
  bool isLoggedIn() {
    return _auth.currentUser != null;
  }
}