// ignore_for_file: use_build_context_synchronously

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'parent_register_page.dart';

import 'parent_home_page.dart';
import 'api_constants.dart';
class ParentLoginPage extends StatefulWidget {

  const ParentLoginPage({super.key});

  @override
  State<ParentLoginPage> createState() =>
      _ParentLoginPageState();
}

class _ParentLoginPageState
    extends State<ParentLoginPage> {

  final _emailController =
      TextEditingController();

  final _passwordController =
      TextEditingController();

  bool _isLoading = false;

  // ============================================================
  // LOGIN
  // ============================================================
  Future<void> _login() async {

    if (_emailController.text.isEmpty ||
        _passwordController.text.isEmpty) {

      ScaffoldMessenger.of(context).showSnackBar(

        const SnackBar(
          content: Text(
            "Remplis tous les champs !",
          ),
        ),
      );

      return;
    }

    setState(() => _isLoading = true);

    try {

      final response = await http.post(

        Uri.parse(
          "${ApiConstants.baseUrl}/parent/login",
        ),

        headers: {
          "Content-Type": "application/json",
        },

        body: jsonEncode({

          "email":
              _emailController.text.trim(),

          "password":
              _passwordController.text,

        }),
      );

      print("STATUS CODE: ${response.statusCode}");
      print("BODY: ${response.body}");

      // ========================================================
      // SUCCESS
      // ========================================================
      if (response.statusCode == 200) {

        final data = jsonDecode(response.body);

        final prefs =
            await SharedPreferences.getInstance();

        await prefs.setString(
          'parent_token',
          data['token'],
        );

        await prefs.setInt(
          'parent_id',
          data['parent']['id'],
        );

        await prefs.setString(
          'parent_username',
          data['parent']['username'],
        );

        await prefs.setString(
          'parent_email',
          data['parent']['email'],
        );

        ScaffoldMessenger.of(context).showSnackBar(

          const SnackBar(
            content: Text(
              "Connexion réussie !",
            ),
          ),
        );

        Navigator.pushReplacement(

          context,

          MaterialPageRoute(
            builder: (_) => const ParentHomePage(),
          ),
        );

      } else {

        String errorMessage =
            "Erreur de connexion";

        try {

          final errorData =
              jsonDecode(response.body);

          errorMessage =
              errorData['detail']
                  ?.toString() ??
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

          padding:
              const EdgeInsets.symmetric(
            horizontal: 24,
          ),

          child: Column(

            mainAxisAlignment:
                MainAxisAlignment.center,

            crossAxisAlignment:
                CrossAxisAlignment.center,

            children: [

              const Spacer(flex: 2),

              const Text(

                "Brain Path",

                style: TextStyle(
                  fontSize: 32,
                  fontWeight:
                      FontWeight.normal,
                  color: Colors.black,
                  fontFamily: 'serif',
                ),
              ),

              const Spacer(flex: 1),

              const Icon(
                Icons.family_restroom,
                size: 70,
                color: Colors.black,
              ),

              const SizedBox(height: 20),

              const Text(

                "Connexion Parent",

                style: TextStyle(
                  fontSize: 20,
                  fontWeight:
                      FontWeight.bold,
                  color: Colors.black,
                ),
              ),

              const SizedBox(height: 10),

              Text(

                "Entre ton email et mot de passe",

                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 14,
                  color:
                      Colors.black.withAlpha(
                    204,
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // ==================================================
              // EMAIL
              // ==================================================
              TextField(

                controller: _emailController,

                keyboardType:
                    TextInputType.emailAddress,

                decoration: InputDecoration(

                  hintText:
                      "email@domain.com",

                  hintStyle: TextStyle(
                    color:
                        Colors.grey.shade400,
                  ),

                  prefixIcon: Icon(
                    Icons.email_outlined,
                    color:
                        Colors.grey.shade500,
                  ),

                  filled: true,
                  fillColor: Colors.white,

                  contentPadding:
                      const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),

                  border:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(
                      12,
                    ),

                    borderSide: BorderSide(
                      color:
                          Colors.grey.shade300,
                    ),
                  ),

                  enabledBorder:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(
                      12,
                    ),

                    borderSide: BorderSide(
                      color:
                          Colors.grey.shade300,
                    ),
                  ),

                  focusedBorder:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(
                      12,
                    ),

                    borderSide:
                        const BorderSide(
                      color: Colors.black,
                      width: 1.5,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // ==================================================
              // PASSWORD
              // ==================================================
              TextField(

                controller:
                    _passwordController,

                obscureText: true,

                decoration: InputDecoration(

                  hintText:
                      "Mot de passe",

                  hintStyle: TextStyle(
                    color:
                        Colors.grey.shade400,
                  ),

                  prefixIcon: Icon(
                    Icons.lock_outline,
                    color:
                        Colors.grey.shade500,
                  ),

                  filled: true,
                  fillColor: Colors.white,

                  contentPadding:
                      const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),

                  border:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(
                      12,
                    ),

                    borderSide: BorderSide(
                      color:
                          Colors.grey.shade300,
                    ),
                  ),

                  enabledBorder:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(
                      12,
                    ),

                    borderSide: BorderSide(
                      color:
                          Colors.grey.shade300,
                    ),
                  ),

                  focusedBorder:
                      OutlineInputBorder(

                    borderRadius:
                        BorderRadius.circular(
                      12,
                    ),

                    borderSide:
                        const BorderSide(
                      color: Colors.black,
                      width: 1.5,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ==================================================
              // LOGIN BUTTON
              // ==================================================
              SizedBox(

                width: double.infinity,
                height: 55,

                child: ElevatedButton(

                  style:
                      ElevatedButton.styleFrom(

                    backgroundColor:
                        Colors.black,

                    foregroundColor:
                        Colors.white,

                    elevation: 0,

                    shape:
                        RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(
                        12,
                      ),
                    ),
                  ),

                  onPressed:
                      _isLoading
                          ? null
                          : _login,

                  child: _isLoading

                      ? const CircularProgressIndicator(
                          color:
                              Colors.white,
                        )

                      : const Text(

                          "Continue",

                          style: TextStyle(
                            fontSize: 16,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 25),

              // ==================================================
              // REGISTER
              // ==================================================
              Row(

                mainAxisAlignment:
                    MainAxisAlignment.center,

                children: [

                  const Text(
                    "Tu n'as pas de compte ?",
                  ),

                  TextButton(

                    onPressed: () {

                      Navigator.push(

                        context,

                        MaterialPageRoute(

                          builder: (_) =>
                              const ParentRegisterPage(),
                        ),
                      );
                    },

                    child: const Text(

                      "Créer un compte",

                      style: TextStyle(
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const Spacer(flex: 2),
            ],
          ),
        ),
      ),
    );
  }
}