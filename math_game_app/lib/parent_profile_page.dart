// parent_profile_page.dart

// ignore_for_file: use_build_context_synchronously

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'api_constants.dart';

class ParentProfilePage extends StatefulWidget {

  const ParentProfilePage({super.key});

  @override
  State<ParentProfilePage> createState() =>
      _ParentProfilePageState();
}

class _ParentProfilePageState
    extends State<ParentProfilePage> {

  String username = "";
  String email = "";

  bool isLoadingChildren = true;

  List children = [];

  @override
  void initState() {

    super.initState();

    loadParentData();

    loadChildren();
  }

  // ============================================================
  // LOAD PARENT DATA
  // ============================================================
  Future<void> loadParentData() async {

    final prefs =
        await SharedPreferences.getInstance();

    setState(() {

      username =
          prefs.getString(
                'parent_username',
              ) ??
              "Parent";

      email =
          prefs.getString(
                'parent_email',
              ) ??
              "parent@email.com";
    });
  }

  // ============================================================
  // LOAD CHILDREN
  // ============================================================
  Future<void> loadChildren() async {

    try {

      final prefs =
          await SharedPreferences.getInstance();

      final parentId =
          prefs.getInt('parent_id');

      final response = await http.get(

        Uri.parse(
          "${ApiConstants.baseUrl}/parent-children/$parentId",
        ),
      );

      print(response.body);

      if (response.statusCode == 200) {

        final data =
            jsonDecode(response.body);

        setState(() {

          children = data['children'];

        });
      }

    } catch (e) {

      print(e);

    } finally {

      setState(() {

        isLoadingChildren = false;

      });
    }
  }

  // ============================================================
  // UI
  // ============================================================
  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          const Color(0xFFE8F1ED),

      appBar: AppBar(

        backgroundColor:
            const Color(0xFFE8F1ED),

        elevation: 0,

        centerTitle: true,

        title: const Text(

          "Parent Profile",

          style: TextStyle(
            color: Colors.black,
          ),
        ),
      ),

      body: SingleChildScrollView(

        child: Padding(

          padding:
              const EdgeInsets.all(20),

          child: Column(

            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              // ==================================================
              // HEADER
              // ==================================================
              Center(

                child: Column(

                  children: [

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

                    const SizedBox(height: 15),

                    Text(

                      username,

                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      email,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 35),

              // ==================================================
              // PROFILE INFOS
              // ==================================================
              const Text(

                "Informations",

                style: TextStyle(
                  fontSize: 22,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              _buildInfoCard(

                icon: Icons.person,

                title: "Username",

                value: username,
              ),

              _buildInfoCard(

                icon: Icons.email,

                title: "Email",

                value: email,
              ),

              const SizedBox(height: 35),

              // ==================================================
              // CHILDREN SECTION
              // ==================================================
              const Text(

                "Mes Enfants",

                style: TextStyle(
                  fontSize: 22,
                  fontWeight:
                      FontWeight.bold,
                ),
              ),

              const SizedBox(height: 20),

              isLoadingChildren

                  ? const Center(
                      child:
                          CircularProgressIndicator(),
                    )

                  : children.isEmpty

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

                            "Aucun enfant connecté",

                            textAlign:
                                TextAlign.center,
                          ),
                        )

                      : ListView.builder(

                          shrinkWrap: true,

                          physics:
                              const NeverScrollableScrollPhysics(),

                          itemCount:
                              children.length,

                          itemBuilder:
                              (context, index) {

                            final child =
                                children[index];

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
                                      Icons.child_care,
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

                                          child[
                                              'username'],

                                          style:
                                              const TextStyle(
                                            fontSize:
                                                18,
                                            fontWeight:
                                                FontWeight.bold,
                                          ),
                                        ),

                                        const SizedBox(
                                          height: 5,
                                        ),

                                        Text(
                                          child[
                                              'email'],
                                        ),

                                        const SizedBox(
                                          height: 8,
                                        ),

                                        Text(
                                          "Learning Style: ${child['learning_style']}",
                                        ),

                                        Text(
                                          "Difficulty: ${child['difficulty']}",
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // INFO CARD
  // ============================================================
  Widget _buildInfoCard({

    required IconData icon,
    required String title,
    required String value,

  }) {

    return Container(

      width: double.infinity,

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
                  ),
                ),

                const SizedBox(height: 5),

                Text(value),
              ],
            ),
          ),
        ],
      ),
    );
  }
}