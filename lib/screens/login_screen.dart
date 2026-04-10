import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'main_navigator.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final AuthService _authService = AuthService();
  bool _isLogin = true; // Toggle for Login/Register
  bool _isLoading = false;

  Future<void> _handleSubmit() async {
    setState(() => _isLoading = true);
    try {
      if (_isLogin) {
        await _authService.login(_emailController.text, _passwordController.text);
      } else {
        await _authService.signUp(_emailController.text, _passwordController.text);
      }
      // Success! Enter the sanctuary
      if (mounted) {
        Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (context) => const MainNavigator()));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))),
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            children: [
              const Icon(Icons.school_rounded, size: 80, color: Colors.indigo),
              const SizedBox(height: 10),
              const Text("The Place", style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.indigo)),
              Text(_isLogin ? "Welcome Back, Student" : "Create Your Campus ID", style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 40),
              
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: "College Email (@pcu.edu.in)", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: "Password", border: OutlineInputBorder()),
              ),
              const SizedBox(height: 24),
              
              _isLoading 
                ? const CircularProgressIndicator()
                : SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo),
                      onPressed: _handleSubmit,
                      child: Text(_isLogin ? "Enter Campus" : "Register", style: const TextStyle(color: Colors.white)),
                    ),
                  ),
              TextButton(
                onPressed: () => setState(() => _isLogin = !_isLogin),
                child: Text(_isLogin ? "New here? Register now" : "Already have an account? Login"),
              )
            ],
          ),
        ),
      ),
    );
  }
}