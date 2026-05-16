import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'api_constants.dart';

class ParentRegisterPage extends StatefulWidget {

  const ParentRegisterPage({super.key});

  @override
  State<ParentRegisterPage> createState() =>
      _ParentRegisterPageState();
}

class _ParentRegisterPageState
    extends State<ParentRegisterPage> {

  final _usernameController =
      TextEditingController();

  final _emailController =
      TextEditingController();

  final _passwordController =
      TextEditingController();

  bool isLoading = false;

  // ============================================================
  // REGISTER
  // ============================================================
  Future<void> register() async {

    setState(() => isLoading = true);

    try {

      final response = await http.post(

        Uri.parse(
          "${ApiConstants.baseUrl}/parent/register",
        ),

        headers: {
          "Content-Type": "application/json",
        },

        body: jsonEncode({

          "username":
              _usernameController.text,

          "email":
              _emailController.text,

          "password":
              _passwordController.text,
        }),
      );

      print(response.statusCode);
      print(response.body);

      // ========================================================
      // SUCCESS
      // ========================================================
      if (response.statusCode == 200) {

        ScaffoldMessenger.of(context).showSnackBar(

          const SnackBar(
            content: Text(
              "Compte parent créé avec succès",
            ),
          ),
        );

        Navigator.pop(context);

      }

      // ========================================================
      // ERROR
      // ========================================================
      else {

        final data =
            jsonDecode(response.body);

        ScaffoldMessenger.of(context).showSnackBar(

          SnackBar(
            content: Text(
              data["detail"],
            ),
          ),
        );
      }

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(
          content: Text("Erreur: $e"),
        ),
      );

    } finally {

      setState(() => isLoading = false);

    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(

        title: const Text(
          "Créer un compte Parent",
        ),
      ),

      body: Padding(

        padding: const EdgeInsets.all(20),

        child: SingleChildScrollView(

          child: Column(

            children: [

              // ================= USERNAME =================
              TextField(

                controller:
                    _usernameController,

                decoration:
                    const InputDecoration(

                  labelText: "Username",
                ),
              ),

              const SizedBox(height: 15),

              // ================= EMAIL =================
              TextField(

                controller:
                    _emailController,

                decoration:
                    const InputDecoration(

                  labelText: "Email",
                ),
              ),

              const SizedBox(height: 15),

              // ================= PASSWORD =================
              TextField(

                controller:
                    _passwordController,

                obscureText: true,

                decoration:
                    const InputDecoration(

                  labelText: "Password",
                ),
              ),

              const SizedBox(height: 30),

              // ================= BUTTON =================
              SizedBox(

                width: double.infinity,
                height: 50,

                child: ElevatedButton(

                  onPressed:
                      isLoading
                          ? null
                          : register,

                  child: isLoading

                      ? const CircularProgressIndicator(
                          color:
                              Colors.white,
                        )

                      : const Text(
                          "Créer un compte",
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}