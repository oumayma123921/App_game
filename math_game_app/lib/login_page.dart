import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'kids_home_page.dart';
import 'register_page.dart';
import 'api_constants.dart';
class LoginPage extends StatefulWidget {
  final String userType;

  const LoginPage({
    required this.userType,
    super.key,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;

  // ============================================================
  // LOGIN
  // ============================================================
  Future<void> _login() async {

    if (_emailController.text.isEmpty ||
        _passwordController.text.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Remplis tous les champs !"),
        ),
      );

      return;
    }

    setState(() => _isLoading = true);

    try {

      final response = await http.post(
        Uri.parse("${ApiConstants.baseUrl}/login"),

        headers: {
          "Content-Type": "application/json",
        },

        body: jsonEncode({

          "email": _emailController.text.trim(),
          "password": _passwordController.text,

        }),
      );

      print("STATUS CODE: ${response.statusCode}");
      print("BODY: ${response.body}");

      if (response.statusCode == 200) {

        final data = jsonDecode(response.body);

        final prefs = await SharedPreferences.getInstance();

        await prefs.setString(
          'token',
          data['token'],
        );

        await prefs.setInt(
          'user_id',
          data['user']['id'],
        );

        await prefs.setString(
          'username',
          data['user']['username'],
        );

        await prefs.setString(
          'email',
          data['user']['email'],
        );

        await prefs.setString(
          'learning_style',
          data['user']['learning_style'],
        );

        await prefs.setString(
          'preferred_difficulty',
          data['user']['preferred_difficulty'],
        );

        await prefs.setString(
          'share_code',
          data['user']['share_code'],
        );

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => const KidsHomePage(),
          ),
        );

      } else {

        String errorMessage = "Erreur de connexion";

        try {

          final errorData = jsonDecode(response.body);

          errorMessage =
              errorData['detail']?.toString() ??
              errorMessage;

        } catch (_) {}

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
          ),
        );
      }

    } catch (e) {

      print("ERROR: $e");

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Erreur: $e"),
        ),
      );

    } finally {

      setState(() => _isLoading = false);

    }
  }

  @override
  void dispose() {

    _emailController.dispose();
    _passwordController.dispose();

    super.dispose();
  }

  // ============================================================
  // UI
  // ============================================================
  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFE8F1ED),

      body: SafeArea(

        child: Padding(

          padding: const EdgeInsets.symmetric(horizontal: 24),

          child: Column(

            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,

            children: [

              const Spacer(flex: 2),

              const Text(
                "Brain Path",

                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.normal,
                  color: Colors.black,
                  fontFamily: 'serif',
                ),
              ),

              const Spacer(flex: 2),

              const Text(
                "Connexion",

                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 10),

              Text(
                "Entre ton email et mot de passe",

                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black.withAlpha(204),
                ),
              ),

              const SizedBox(height: 25),

              // ================= EMAIL =================
              TextField(

                controller: _emailController,
                keyboardType: TextInputType.emailAddress,

                decoration: InputDecoration(

                  hintText: "email@domain.com",

                  hintStyle: TextStyle(
                    color: Colors.grey.shade400,
                  ),

                  prefixIcon: Icon(
                    Icons.email_outlined,
                    color: Colors.grey.shade500,
                  ),

                  filled: true,
                  fillColor: Colors.white,

                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),

                  border: OutlineInputBorder(

                    borderRadius: BorderRadius.circular(12),

                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                    ),
                  ),

                  enabledBorder: OutlineInputBorder(

                    borderRadius: BorderRadius.circular(12),

                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                    ),
                  ),

                  focusedBorder: OutlineInputBorder(

                    borderRadius: BorderRadius.circular(12),

                    borderSide: const BorderSide(
                      color: Colors.black,
                      width: 1.5,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // ================= PASSWORD =================
              TextField(

                controller: _passwordController,
                obscureText: true,

                decoration: InputDecoration(

                  hintText: "Mot de passe",

                  hintStyle: TextStyle(
                    color: Colors.grey.shade400,
                  ),

                  prefixIcon: Icon(
                    Icons.lock_outline,
                    color: Colors.grey.shade500,
                  ),

                  filled: true,
                  fillColor: Colors.white,

                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),

                  border: OutlineInputBorder(

                    borderRadius: BorderRadius.circular(12),

                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                    ),
                  ),

                  enabledBorder: OutlineInputBorder(

                    borderRadius: BorderRadius.circular(12),

                    borderSide: BorderSide(
                      color: Colors.grey.shade300,
                    ),
                  ),

                  focusedBorder: OutlineInputBorder(

                    borderRadius: BorderRadius.circular(12),

                    borderSide: const BorderSide(
                      color: Colors.black,
                      width: 1.5,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ================= BUTTON =================
              SizedBox(

                width: double.infinity,
                height: 55,

                child: ElevatedButton(

                  style: ElevatedButton.styleFrom(

                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                    elevation: 0,

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),

                  onPressed: _isLoading ? null : _login,

                  child: _isLoading

                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )

                      : const Text(
                          "Continue",

                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 30),

              // ================= DIVIDER =================
              Row(

                children: [

                  Expanded(
                    child: Divider(
                      color: Colors.grey.shade300,
                      thickness: 1,
                    ),
                  ),

                  Padding(

                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),

                    child: Text(
                      "or",

                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 14,
                      ),
                    ),
                  ),

                  Expanded(
                    child: Divider(
                      color: Colors.grey.shade300,
                      thickness: 1,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // ================= GOOGLE =================
              _buildSocialButton(

                icon: Image.asset(
                  'assets/images/google.png',
                  height: 24,
                ),

                text: "Continue with Google",

                onPressed: () {},
              ),

              const SizedBox(height: 15),

              // ================= APPLE =================
              _buildSocialButton(

                icon: const Icon(
                  Icons.apple,
                  color: Colors.black,
                  size: 28,
                ),

                text: "Continue with Apple",

                onPressed: () {},
              ),

              const SizedBox(height: 25),

              // ================= REGISTER =================
              Row(

                mainAxisAlignment: MainAxisAlignment.center,

                children: [

                  const Text(
                    "Tu n'as pas de compte ?",

                    style: TextStyle(
                      color: Colors.black87,
                    ),
                  ),

                  TextButton(

                    onPressed: () {

                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const RegisterPage(),
                        ),
                      );

                    },

                    child: const Text(
                      "Créer un compte",

                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const Spacer(flex: 3),

              Padding(

                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                ),

                child: RichText(

                  textAlign: TextAlign.center,

                  text: TextSpan(

                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 13,
                      height: 1.5,
                    ),

                    children: const [

                      TextSpan(
                        text:
                            "By clicking continue, you agree to our ",
                      ),

                      TextSpan(
                        text: "Terms of Service",

                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),

                      TextSpan(
                        text: " and ",
                      ),

                      TextSpan(
                        text: "Privacy Policy",

                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SOCIAL BUTTON
  // ============================================================
  Widget _buildSocialButton({

    required Widget icon,
    required String text,
    required VoidCallback onPressed,

  }) {

    return SizedBox(

      width: double.infinity,
      height: 55,

      child: OutlinedButton(

        style: OutlinedButton.styleFrom(

          backgroundColor: Colors.white.withAlpha(128),

          side: BorderSide(
            color: Colors.grey.shade300,
            width: 0.5,
          ),

          elevation: 0,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),

        onPressed: onPressed,

        child: Row(

          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            icon,

            const SizedBox(width: 12),

            Text(
              text,

              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}