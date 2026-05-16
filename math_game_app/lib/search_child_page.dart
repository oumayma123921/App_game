// ignore_for_file: use_build_context_synchronously

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'api_constants.dart';
class SearchChildPage extends StatefulWidget {

  const SearchChildPage({super.key});

  @override
  State<SearchChildPage> createState() =>
      _SearchChildPageState();
}

class _SearchChildPageState
    extends State<SearchChildPage> {

  final _searchController =
      TextEditingController();

  bool isLoading = false;

  List children = [];

  // ============================================================
  // SEARCH CHILD
  // ============================================================
  Future<void> searchChild() async {

    if (_searchController.text.isEmpty) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {

      final response = await http.get(

        Uri.parse(
          "${ApiConstants.baseUrl}/search-child?query=${_searchController.text}",
        ),
      );

      print(response.body);

      if (response.statusCode == 200) {

        final data =
            jsonDecode(response.body);

        setState(() {

          children = [data];

        });

      } else {

        setState(() {
          children = [];
        });

        ScaffoldMessenger.of(context)
            .showSnackBar(

          const SnackBar(
            content: Text(
              "Aucun enfant trouvé",
            ),
          ),
        );
      }

    } catch (e) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          content: Text("Erreur: $e"),
        ),
      );

    } finally {

      setState(() {
        isLoading = false;
      });
    }
  }

  // ============================================================
  // SEND FOLLOW REQUEST
  // ============================================================
  Future<void> sendFollowRequest(
    int childId,
  ) async {

    try {

      final prefs =
          await SharedPreferences.getInstance();

      final parentId =
          prefs.getInt('parent_id');

      final response = await http.post(

        Uri.parse(
          "${ApiConstants.baseUrl}/send-follow-request",
        ),

        headers: {
          "Content-Type": "application/json",
        },

        body: jsonEncode({

          "parent_id": parentId,
          "child_user_id": childId,

        }),
      );

      print(response.body);

      if (response.statusCode == 200) {

        ScaffoldMessenger.of(context)
            .showSnackBar(

          const SnackBar(
            content: Text(
              "Demande envoyée !",
            ),
          ),
        );

      } else {

        final data =
            jsonDecode(response.body);

        ScaffoldMessenger.of(context)
            .showSnackBar(

          SnackBar(
            content: Text(
              data['detail'],
            ),
          ),
        );
      }

    } catch (e) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          content: Text("Erreur: $e"),
        ),
      );
    }
  }

  // ============================================================
  // UI
  // ============================================================
  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          "Search Child",
        ),
      ),

      body: Padding(

        padding: const EdgeInsets.all(20),

        child: Column(

          children: [

            // ================= SEARCH =================
            TextField(

              controller:
                  _searchController,

              decoration: InputDecoration(

                hintText:
                    "Username or Share Code",

                border:
                    OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(
                    12,
                  ),
                ),

                suffixIcon: IconButton(

                  onPressed:
                      isLoading
                          ? null
                          : searchChild,

                  icon: const Icon(
                    Icons.search,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // ================= LOADING =================
            if (isLoading)
              const CircularProgressIndicator(),

            // ================= RESULTS =================
            Expanded(

              child: ListView.builder(

                itemCount: children.length,

                itemBuilder:
                    (context, index) {

                  final child =
                      children[index];

                  return Card(

                    margin:
                        const EdgeInsets.only(
                      bottom: 15,
                    ),

                    child: Padding(

                      padding:
                          const EdgeInsets.all(
                        15,
                      ),

                      child: Column(

                        crossAxisAlignment:
                            CrossAxisAlignment
                                .start,

                        children: [

                          Text(

                            child['username'],

                            style:
                                const TextStyle(
                              fontSize: 18,
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),

                          const SizedBox(
                            height: 8,
                          ),

                          Text(
                            child['email'],
                          ),

                          const SizedBox(
                            height: 8,
                          ),

                          Text(

                            "Code: ${child['share_code']}",

                            style:
                                const TextStyle(
                              fontWeight:
                                  FontWeight
                                      .bold,
                            ),
                          ),

                          const SizedBox(
                            height: 15,
                          ),

                          SizedBox(

                            width:
                                double.infinity,

                            child:
                                ElevatedButton(

                              onPressed: () {

                                sendFollowRequest(
                                  child['id'],
                                );
                              },

                              child: const Text(
                                "Follow",
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}