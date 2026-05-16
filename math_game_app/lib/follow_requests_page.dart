// ignore_for_file: use_build_context_synchronously

import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../api_constants.dart';

class FollowRequestsPage extends StatefulWidget {

  const FollowRequestsPage({super.key});

  @override
  State<FollowRequestsPage> createState() =>
      _FollowRequestsPageState();
}

class _FollowRequestsPageState
    extends State<FollowRequestsPage> {

  bool isLoading = true;

  List requests = [];

  @override
  void initState() {

    super.initState();

    loadRequests();
  }

  // ============================================================
  // LOAD REQUESTS
  // ============================================================
  Future<void> loadRequests() async {

    try {

      final prefs =
          await SharedPreferences.getInstance();

      final childId =
          prefs.getInt('user_id');

      final response = await http.get(

        Uri.parse(
          "${ApiConstants.baseUrl}/child-follow-requests/$childId",
        ),
      );

      print(response.body);

      if (response.statusCode == 200) {

        final data =
            jsonDecode(response.body);

        setState(() {

          requests = data['requests'];

        });

      }

    } catch (e) {

      print(e);

    } finally {

      setState(() {

        isLoading = false;

      });
    }
  }

  // ============================================================
  // ACCEPT REQUEST
  // ============================================================
  Future<void> acceptRequest(
    int requestId,
  ) async {

    try {

      final response = await http.post(

        Uri.parse(
          "${ApiConstants.baseUrl}/accept-follow-request",
        ),

        headers: {
          "Content-Type": "application/json",
        },

        body: jsonEncode({

          "request_id": requestId,

        }),
      );

      if (response.statusCode == 200) {

        ScaffoldMessenger.of(context)
            .showSnackBar(

          const SnackBar(
            content: Text(
              "Request accepted",
            ),
          ),
        );

        setState(() {

          requests.removeWhere(

            (request) =>
                request['request_id']
                == requestId,
          );
        });
      }

    } catch (e) {

      print(e);
    }
  }

  // ============================================================
  // REJECT REQUEST
  // ============================================================
  Future<void> rejectRequest(
    int requestId,
  ) async {

    try {

      final response = await http.post(

        Uri.parse(
          "${ApiConstants.baseUrl}/reject-follow-request",
        ),

        headers: {
          "Content-Type": "application/json",
        },

        body: jsonEncode({

          "request_id": requestId,

        }),
      );

      if (response.statusCode == 200) {

        ScaffoldMessenger.of(context)
            .showSnackBar(

          const SnackBar(
            content: Text(
              "Request rejected",
            ),
          ),
        );

        setState(() {

          requests.removeWhere(

            (request) =>
                request['request_id']
                == requestId,
          );
        });
      }

    } catch (e) {

      print(e);
    }
  }

  // ============================================================
  // UI
  // ============================================================
  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor:
          const Color(0xFFE8F5E9),

      appBar: AppBar(

        backgroundColor:
            const Color(0xFFE8F5E9),

        title: const Text(
          "Follow Requests",
        ),
      ),

      body: isLoading

          ? const Center(
              child:
                  CircularProgressIndicator(),
            )

          : requests.isEmpty

              ? const Center(
                  child: Text(
                    "No requests",
                  ),
                )

              : ListView.builder(

                  padding:
                      const EdgeInsets.all(20),

                  itemCount: requests.length,

                  itemBuilder:
                      (context, index) {

                    final request =
                        requests[index];

                    return Card(

                      elevation: 3,

                      margin:
                          const EdgeInsets.only(
                        bottom: 15,
                      ),

                      shape:
                          RoundedRectangleBorder(

                        borderRadius:
                            BorderRadius.circular(
                          16,
                        ),
                      ),

                      child: Padding(

                        padding:
                            const EdgeInsets.all(
                          16,
                        ),

                        child: Column(

                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            Row(

                              children: [

                                const CircleAvatar(

                                  backgroundColor:
                                      Colors.black,

                                  child: Icon(
                                    Icons.person,
                                    color:
                                        Colors.white,
                                  ),
                                ),

                                const SizedBox(
                                  width: 12,
                                ),

                                Expanded(

                                  child: Text(

                                    request[
                                        'parent_name'],

                                    style:
                                        const TextStyle(
                                      fontSize: 18,
                                      fontWeight:
                                          FontWeight
                                              .bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(
                              height: 15,
                            ),

                            Text(

                              "Date: ${request['created_at']}",

                              style: TextStyle(
                                color:
                                    Colors.grey.shade700,
                              ),
                            ),

                            const SizedBox(
                              height: 20,
                            ),

                            Row(

                              children: [

                                Expanded(

                                  child:
                                      ElevatedButton(

                                    style:
                                        ElevatedButton.styleFrom(

                                      backgroundColor:
                                          Colors.green,

                                      foregroundColor:
                                          Colors.white,

                                      shape:
                                          RoundedRectangleBorder(

                                        borderRadius:
                                            BorderRadius.circular(
                                          12,
                                        ),
                                      ),
                                    ),

                                    onPressed: () {

                                      acceptRequest(

                                        request[
                                            'request_id'],
                                      );
                                    },

                                    child: const Text(
                                      "Accept",
                                    ),
                                  ),
                                ),

                                const SizedBox(
                                  width: 12,
                                ),

                                Expanded(

                                  child:
                                      ElevatedButton(

                                    style:
                                        ElevatedButton.styleFrom(

                                      backgroundColor:
                                          Colors.red,

                                      foregroundColor:
                                          Colors.white,

                                      shape:
                                          RoundedRectangleBorder(

                                        borderRadius:
                                            BorderRadius.circular(
                                          12,
                                        ),
                                      ),
                                    ),

                                    onPressed: () {

                                      rejectRequest(

                                        request[
                                            'request_id'],
                                      );
                                    },

                                    child: const Text(
                                      "Reject",
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}