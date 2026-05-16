// ignore: file_names
// ignore_for_file: use_build_context_synchronously

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_constants.dart';

class UserProfilePage extends StatefulWidget {

  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() =>
      _UserProfilePageState();
}

class _UserProfilePageState
    extends State<UserProfilePage> {

  String username = "";
  String email = "";
  String learningStyle = "";
  String difficulty = "";
  String shareCode = "";

  bool isLoadingParents = true;

  List parents = [];

  @override
  void initState() {

    super.initState();

    loadUserData();

    loadParents();
  }

  // ============================================================
  // LOAD USER DATA
  // ============================================================
  Future<void> loadUserData() async {

    final prefs =
        await SharedPreferences.getInstance();

    setState(() {

      username =
          prefs.getString('username') ??
              "Utilisateur";

      email =
          prefs.getString('email') ??
              "email@domain.com";

      learningStyle =
          prefs.getString(
                'learning_style',
              ) ??
              "visual";

      difficulty =
          prefs.getString(
                'preferred_difficulty',
              ) ??
              "Easy";

      shareCode =
          prefs.getString(
                'share_code',
              ) ??
              "BP-00000";
    });
  }

  // ============================================================
  // LOAD PARENTS
  // ============================================================
  Future<void> loadParents() async {

    try {

      final prefs =
          await SharedPreferences.getInstance();

      final childId =
          prefs.getInt('user_id');

      final response = await http.get(

        Uri.parse(
          "${ApiConstants.baseUrl}/child-parents/$childId",
        ),
      );

      print(response.body);

      if (response.statusCode == 200) {

        final data =
            jsonDecode(response.body);

        setState(() {

          parents = data['parents'];

        });
      }

    } catch (e) {

      print(e);

    } finally {

      setState(() {

        isLoadingParents = false;

      });
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          const Color(0xFFE8F5E9),

      appBar: AppBar(

        title: const Text('Profile'),

        centerTitle: true,

        backgroundColor:
            const Color(0xFFE8F5E9),

        elevation: 0,

        leading: IconButton(

          icon: const Icon(
            Icons.arrow_back,
            color: Colors.black,
          ),

          onPressed: () {

            Navigator.pop(context);

          },
        ),
      ),

      body: SingleChildScrollView(

        child: Padding(

          padding:
              const EdgeInsets.all(16.0),

          child: Column(

            crossAxisAlignment:
                CrossAxisAlignment.center,

            children: [

              // ==================================================
              // AVATAR
              // ==================================================
              const CircleAvatar(

                radius: 50,

                backgroundColor:
                    Colors.black,

                child: Icon(
                  Icons.person,
                  size: 50,
                  color: Colors.white,
                ),
              ),

              const SizedBox(height: 16),

              Text(

                username,

                style: const TextStyle(
                  fontSize: 22,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              // ==================================================
              // BUTTONS
              // ==================================================
              Row(

                mainAxisAlignment:
                    MainAxisAlignment.center,

                children: [

                  ElevatedButton(

                    onPressed: () {},

                    style:
                        ElevatedButton.styleFrom(
                      backgroundColor:
                          Colors.black,
                    ),

                    child: const Text(

                      'Modifier',

                      style: TextStyle(
                        color:
                            Colors.white,
                      ),
                    ),
                  ),

                  const SizedBox(width: 16),

                  ElevatedButton(

                    onPressed: () {},

                    style:
                        ElevatedButton.styleFrom(
                      backgroundColor:
                          Colors.black,
                    ),

                    child: const Text(

                      'Partager',

                      style: TextStyle(
                        color:
                            Colors.white,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // ==================================================
              // PROFILE INFOS
              // ==================================================
              const Align(

                alignment:
                    Alignment.centerLeft,

                child: Text(

                  'Informations du profil',

                  style: TextStyle(
                    fontSize: 20,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              _buildInfoTile(

                icon: Icons.person,

                title: "Username",

                value: username,
              ),

              _buildInfoTile(

                icon: Icons.email,

                title: "Email",

                value: email,
              ),

              _buildInfoTile(

                icon: Icons.share,

                title: "Share Code",

                value: shareCode,
              ),

              _buildInfoTile(

                icon: Icons.school,

                title: "Learning Style",

                value: learningStyle,
              ),

              _buildInfoTile(

                icon: Icons.bar_chart,

                title: "Difficulty",

                value: difficulty,
              ),

              const SizedBox(height: 30),

              // ==================================================
              // LEARNING PREFERENCES
              // ==================================================
              Container(

                padding:
                    const EdgeInsets.all(16),

                decoration: BoxDecoration(

                  color: Colors.white,

                  borderRadius:
                      BorderRadius.circular(
                    16,
                  ),

                  boxShadow: const [

                    BoxShadow(
                      color:
                          Colors.black12,
                      blurRadius: 5,
                    ),
                  ],
                ),

                child: Column(

                  crossAxisAlignment:
                      CrossAxisAlignment
                          .start,

                  children: [

                    const Text(

                      "Préférences d'apprentissage",

                      style: TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 15),

                    Row(

                      children: [

                        const Icon(
                          Icons.psychology,
                        ),

                        const SizedBox(
                          width: 10,
                        ),

                        Text(
                          "Style : $learningStyle",
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Row(

                      children: [

                        const Icon(
                          Icons.trending_up,
                        ),

                        const SizedBox(
                          width: 10,
                        ),

                        Text(
                          "Niveau : $difficulty",
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // ==================================================
              // PARENTS SECTION
              // ==================================================
              const Align(

                alignment:
                    Alignment.centerLeft,

                child: Text(

                  "Parents liés",

                  style: TextStyle(
                    fontSize: 20,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 20),

              isLoadingParents

                  ? const CircularProgressIndicator()

                  : parents.isEmpty

                      ? Container(

                          width:
                              double.infinity,

                          padding:
                              const EdgeInsets.all(
                            20,
                          ),

                          decoration:
                              BoxDecoration(

                            color:
                                Colors.white,

                            borderRadius:
                                BorderRadius.circular(
                              16,
                            ),
                          ),

                          child: const Text(

                            "Aucun parent connecté",

                            textAlign:
                                TextAlign.center,
                          ),
                        )

                      : ListView.builder(

                          shrinkWrap: true,

                          physics:
                              const NeverScrollableScrollPhysics(),

                          itemCount:
                              parents.length,

                          itemBuilder:
                              (context, index) {

                            final parent =
                                parents[index];

                            return Container(

                              margin:
                                  const EdgeInsets.only(
                                bottom: 15,
                              ),

                              padding:
                                  const EdgeInsets.all(
                                16,
                              ),

                              decoration:
                                  BoxDecoration(

                                color:
                                    Colors.white,

                                borderRadius:
                                    BorderRadius.circular(
                                  16,
                                ),

                                boxShadow: const [

                                  BoxShadow(
                                    color:
                                        Colors.black12,
                                    blurRadius: 4,
                                  ),
                                ],
                              ),

                              child: Row(

                                children: [

                                  const CircleAvatar(

                                    backgroundColor:
                                        Colors.black,

                                    child: Icon(
                                      Icons.family_restroom,
                                      color:
                                          Colors.white,
                                    ),
                                  ),

                                  const SizedBox(
                                    width: 15,
                                  ),

                                  Expanded(

                                    child: Column(

                                      crossAxisAlignment:
                                          CrossAxisAlignment
                                              .start,

                                      children: [

                                        Text(

                                          parent[
                                              'username'],

                                          style:
                                              const TextStyle(
                                            fontSize:
                                                17,
                                            fontWeight:
                                                FontWeight.bold,
                                          ),
                                        ),

                                        const SizedBox(
                                          height: 5,
                                        ),

                                        Text(
                                          parent[
                                              'email'],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),

      bottomNavigationBar:
          BottomNavigationBar(

        currentIndex: 1,

        items: const [

          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],

        onTap: (index) {

          if (index == 0) {

            Navigator.pop(context);

          }
        },
      ),
    );
  }

  // ============================================================
  // INFO TILE
  // ============================================================
  Widget _buildInfoTile({

    required IconData icon,
    required String title,
    required String value,

  }) {

    return Container(

      margin:
          const EdgeInsets.only(
        bottom: 15,
      ),

      padding:
          const EdgeInsets.all(16),

      decoration: BoxDecoration(

        color: Colors.white,

        borderRadius:
            BorderRadius.circular(16),

        boxShadow: const [

          BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
          ),
        ],
      ),

      child: Row(

        children: [

          Icon(
            icon,
            color: Colors.black,
          ),

          const SizedBox(width: 15),

          Expanded(

            child: Column(

              crossAxisAlignment:
                  CrossAxisAlignment.start,

              children: [

                Text(

                  title,

                  style: const TextStyle(
                    fontWeight:
                        FontWeight.bold,
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 5),

                Text(

                  value,

                  style: const TextStyle(
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}