import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:traning_app/Service/auth_serice.dart';
import 'package:traning_app/pages/Home/hme_sreen.dart';
import 'package:traning_app/pages/auth/phone_login_screen.dart';
import 'package:traning_app/pages/auth/signup_pages.dart';
import 'package:traning_app/pages/store/store_setup_screen.dart';
import 'package:traning_app/widgets/my_buttons.dart';
import 'package:traning_app/widgets/snack_bar.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final AuthService _authService = AuthService();
  final supabase = Supabase.instance.client;
  bool isLoading = false;
  bool isPasswordHidden = true;

  // Fixed regex pattern for email validation
  final RegExp emailRegex = RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");

  void _login() async {
    String email = emailController.text.trim();
    String password = passwordController.text.trim();

    if (email.isEmpty) {
      showSnackBar(context, 'Please enter your email');
      return;
    }
    if (!emailRegex.hasMatch(email)) {
      showSnackBar(context, 'Please enter a valid email address');
      return;
    }
    if (password.isEmpty) {
      showSnackBar(context, 'Please enter your password');
      return;
    }
    if (password.length < 6) {
      showSnackBar(context, 'Password must be at least 6 characters long');
      return;
    }

    setState(() {
      isLoading = true;
    });

    final result = await _authService.login(email: email, password: password);

    setState(() {
      isLoading = false;
    });

    if (result == null) {
      showSnackBar(context, 'Login successful');
      
      // Check if user has a store already
      final user = supabase.auth.currentUser;
      if (user != null) {
        final storeData = await supabase
            .from('stores')
            .select()
            .eq('user_id', user.id)
            .maybeSingle();
            
        if (!mounted) return;
        
        if (storeData != null) {
          // User has a store, go to home screen
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        } else {
          // User doesn't have a store, go to store setup
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const StoreSetupScreen(storeCode: '')),
          );
        }
      } else {
        // Fallback to home screen if user data is not available
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    } else {
      showSnackBar(context, "Login failed: $result");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              // Animation Lottie
              Lottie.asset(
                'assets/animations/login.json',
                width: 200,
                height: 200,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 10),
              Text(
                "Welcome Back",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade700,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                "Login to manage your store efficiently",
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
              const SizedBox(height: 30),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: passwordController,
                obscureText: isPasswordHidden,
                decoration: InputDecoration(
                  labelText: "Password",
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        isPasswordHidden = !isPasswordHidden;
                      });
                    },
                    icon: Icon(
                      isPasswordHidden
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              isLoading
                  ? const CircularProgressIndicator()
                  : SizedBox(
                      width: double.infinity,
                      child: MyButtons(onTap: _login, buttonText: "Login"),
                    ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text("Don't have an account? "),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const SignupScreen()),
                      );
                    },
                    child: const Text(
                      "Sign Up",
                      style: TextStyle(
                        color: Colors.blue,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              
              // Divider with "or" text
              Row(
                children: [
                  Expanded(child: Divider(color: Colors.grey[400])),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      "OR",
                      style: TextStyle(color: Colors.grey[600]),
                    ),
                  ),
                  Expanded(child: Divider(color: Colors.grey[400])),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // Phone login option
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PhoneLoginScreen(isSignUp: false),
                      ),
                    );
                  },
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: BorderSide(color: Colors.blue.shade700),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  icon: const Icon(Icons.phone_android),
                  label: const Text("Continue with Phone"),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
