import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // The "Walled Garden" Rule: Only allow specific college domains
  bool isAllowedDomain(String email) {
    // You can add more domains here as you scale to 4 crore students
    List<String> allowedDomains = ['pcu.edu.in', 'mitwpu.edu.in']; 
    String domain = email.split('@').last.toLowerCase();
    return allowedDomains.contains(domain);
  }

  // Sign Up Logic
  Future<User?> signUp(String email, String password) async {
    if (!isAllowedDomain(email)) {
      throw Exception("Access Denied: Use your college email ID.");
    }
    UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email, password: password);
    return result.user;
  }

  // Login Logic
  Future<User?> login(String email, String password) async {
    UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email, password: password);
    return result.user;
  }

  // Sign Out
  Future<void> signOut() async {
    await _auth.signOut();
  }
}