import 'package:flutter/material.dart';

import 'login_page.dart';
import 'parent_login_page.dart';

void main() {

  runApp(
    const BrainPathApp(),
  );
}

class BrainPathApp extends StatelessWidget {

  const BrainPathApp({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(

      debugShowCheckedModeBanner: false,

      home: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {

  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFDCE5E2),

      body: Center(

        child: Padding(

          padding: const EdgeInsets.symmetric(
            horizontal: 30,
          ),

          child: Column(

            mainAxisAlignment:
                MainAxisAlignment.center,

            children: [

              const Icon(

                Icons.psychology,

                size: 90,

                color: Colors.black,
              ),

              const SizedBox(height: 20),

              const Text(

                "Brain Path",

                style: TextStyle(

                  fontSize: 32,

                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 10),

              const Text(

                "Choose your space",

                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),

              const SizedBox(height: 60),

              // ====================================================
              // PARENT SPACE
              // ====================================================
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

                    shape:
                        RoundedRectangleBorder(

                      borderRadius:
                          BorderRadius.circular(
                        14,
                      ),
                    ),
                  ),

                  onPressed: () {

                    Navigator.push(

                      context,

                      MaterialPageRoute(

                        builder: (_) =>
                            const ParentLoginPage(),
                      ),
                    );
                  },

                  child: const Text(

                    "Espace Parents",

                    style: TextStyle(
                      fontSize: 17,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ====================================================
              // CHILD SPACE
              // ====================================================
              SizedBox(

                width: double.infinity,
                height: 55,

                child: ElevatedButton(

                  style:
                      ElevatedButton.styleFrom(

                    backgroundColor:
                        Colors.white,

                    foregroundColor:
                        Colors.black,

                    elevation: 0,

                    shape:
                        RoundedRectangleBorder(

                      borderRadius:
                          BorderRadius.circular(
                        14,
                      ),

                      side: const BorderSide(
                        color: Colors.black12,
                      ),
                    ),
                  ),

                  onPressed: () {

                    Navigator.push(

                      context,

                      MaterialPageRoute(

                        builder: (_) =>
                            const LoginPage(
                          userType: "Enfant",
                        ),
                      ),
                    );
                  },

                  child: const Text(

                    "Espace Enfants",

                    style: TextStyle(
                      fontSize: 17,
                      fontWeight:
                          FontWeight.bold,
                    ),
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