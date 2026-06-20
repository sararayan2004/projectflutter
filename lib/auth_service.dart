import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth auth = FirebaseAuth.instance;

  Future<User?> login(String email, String pass) async {
    final result =
    await auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: pass.trim(),
    );

    return result.user;
  }

  Future<User?> register(
      String email,
      String pass,
      ) async {
    final result =
    await auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: pass.trim(),
    );

    return result.user;
  }
}