import 'package:flutter/material.dart';
import 'kids_home_page.dart';

class LoginPage extends StatelessWidget {
  final String userType;

  const LoginPage({required this.userType, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Couleur de fond exacte de l'image
      backgroundColor: const Color(0xFFE8F1ED),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // --- Espace flexible en haut ---
              const Spacer(flex: 2),

              // --- Titre principal "Brain Path" ---
              const Text(
                "Brain Path",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.normal, // Plus fin comme sur l'image
                  color: Colors.black,
                  fontFamily: 'serif', // Optionnel pour le style de police
                ),
              ),

              const Spacer(flex: 2),

              // --- Sous-titre "Create an account" ---
              const Text(
                "Create an account",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 10),

              // --- Texte descriptif ---
              Text(
                "Enter your email to sign up for this app",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black.withAlpha(204), // 80% opaque
                ),
              ),

              const SizedBox(height: 25),

              // --- Champ de texte Email ---
              TextField(
                decoration: InputDecoration(
                  hintText: "email@domain.com",
                  hintStyle: TextStyle(color: Colors.grey.shade400),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  // Bordures arrondies et fines
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey.shade300),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // --- Bouton "Continue" Noir ---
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
                  onPressed: () {
                    // 👉 Redirection existante vers KidsHomePage
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const KidsHomePage(),
                      ),
                    );
                  },
                  child: const Text(
                    "Continue",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // --- Séparateur "or" ---
              Row(
                children: [
                  Expanded(child: Divider(color: Colors.grey.shade300, thickness: 1)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      "or",
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
                    ),
                  ),
                  Expanded(child: Divider(color: Colors.grey.shade300, thickness: 1)),
                ],
              ),

              const SizedBox(height: 30),

              // --- Bouton Social: Continue with Google ---
              _buildSocialButton(
                icon: Image.asset(
                  'assets/images/google.png', 
                  height: 24,
                ),
                text: "Continue with Google",
                onPressed: () {
                  // Logique de connexion Google ici
                },
              ),

              const SizedBox(height: 15),

              // --- Bouton Social: Continue with Apple ---
              _buildSocialButton(
                icon: const Icon(Icons.apple, color: Colors.black, size: 28),
                text: "Continue with Apple",
                onPressed: () {
                  // Logique de connexion Apple ici
                },
              ),

              const Spacer(flex: 3),

              // --- Texte des conditions d'utilisation (bas) ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13, height: 1.5),
                    children: const [
                      TextSpan(text: "By clicking continue, you agree to our "),
                      TextSpan(
                        text: "Terms of Service",
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
                      ),
                      TextSpan(text: " and "),
                      TextSpan(
                        text: "Privacy Policy",
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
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

  // --- Widget utilitaire pour construire les boutons sociaux ---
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
          backgroundColor: Colors.white.withAlpha(128), // Fond légèrement transparent
          side: BorderSide(color: Colors.grey.shade300, width: 0.5),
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