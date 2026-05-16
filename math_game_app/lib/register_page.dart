import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'api_constants.dart';
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _ageController = TextEditingController();

  String gender = "Male";
  String learningStyle = "visual";
  String difficulty = "Easy";

  bool isLoading = false;

  Future<void> register() async {

    setState(() => isLoading = true);

    try {

      final response = await http.post(
        Uri.parse("${ApiConstants.baseUrl}/register"),

        headers: {
          "Content-Type": "application/json",
        },

        body: jsonEncode({
          "username": _usernameController.text,
          "email": _emailController.text,
          "password": _passwordController.text,
          "age": int.parse(_ageController.text),
          "gender": gender,
          "learning_style": learningStyle,
          "preferred_difficulty": difficulty,
        }),
      );

      print(response.statusCode);
      print(response.body);

      if (response.statusCode == 200) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Compte créé avec succès"),
          ),
        );

        Navigator.pop(context);

      } else {

        final data = jsonDecode(response.body);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(data["detail"]),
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
        title: const Text("Créer un compte"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: SingleChildScrollView(

          child: Column(

            children: [

              TextField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: "Username",
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  labelText: "Email",
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: _passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Password",
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Age",
                ),
              ),

              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                value: gender,

                decoration: const InputDecoration(
                  labelText: "Gender",
                  border: OutlineInputBorder(),
                ),

                items: const [

                  DropdownMenuItem(
                    value: "Male",
                    child: Text("Male"),
                  ),

                  DropdownMenuItem(
                    value: "Female",
                    child: Text("Female"),
                  ),
                ],

                onChanged: (value) {

                  setState(() {
                    gender = value!;
                  });

                },
              ),

              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                value: learningStyle,

                decoration: const InputDecoration(
                  labelText: "Learning Style",
                  border: OutlineInputBorder(),
                ),

                items: const [

                  DropdownMenuItem(
                    value: "visual",
                    child: Text("Visual"),
                  ),

                  DropdownMenuItem(
                    value: "auditory",
                    child: Text("Auditory"),
                  ),

                  DropdownMenuItem(
                    value: "kinesthetic",
                    child: Text("Kinesthetic"),
                  ),
                ],

                onChanged: (value) {

                  setState(() {
                    learningStyle = value!;
                  });

                },
              ),

              const SizedBox(height: 15),

              DropdownButtonFormField<String>(
                value: difficulty,

                decoration: const InputDecoration(
                  labelText: "Preferred Difficulty",
                  border: OutlineInputBorder(),
                ),

                items: const [

                  DropdownMenuItem(
                    value: "Easy",
                    child: Text("Easy"),
                  ),

                  DropdownMenuItem(
                    value: "Medium",
                    child: Text("Medium"),
                  ),

                  DropdownMenuItem(
                    value: "Hard",
                    child: Text("Hard"),
                  ),
                ],

                onChanged: (value) {

                  setState(() {
                    difficulty = value!;
                  });

                },
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                height: 50,

                child: ElevatedButton(

                  onPressed: isLoading ? null : register,

                  child: isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : const Text("Créer un compte"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}