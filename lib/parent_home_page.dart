import 'package:flutter/material.dart';

import 'search_child_page.dart';
import 'parent_profile_page.dart';
import 'parent_dashboard_page.dart';

class ParentHomePage extends StatefulWidget {

  const ParentHomePage({super.key});

  @override
  State<ParentHomePage> createState() =>
      _ParentHomePageState();
}

class _ParentHomePageState
    extends State<ParentHomePage> {

  int currentIndex = 0;

  // ============================================================
  // PAGES
  // ============================================================
  final List<Widget> pages = [

    const DashboardTab(),

    const SearchChildTab(),

    const NotificationsTab(),

    const ParentProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFE8F1ED),

      body: pages[currentIndex],

      bottomNavigationBar: BottomNavigationBar(

        currentIndex: currentIndex,

        selectedItemColor: Colors.black,

        unselectedItemColor: Colors.grey,

        type: BottomNavigationBarType.fixed,

        onTap: (index) {

          setState(() {

            currentIndex = index;
          });
        },

        items: const [

          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: "Dashboard",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: "Search",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.notifications),
            label: "Alerts",
          ),

          BottomNavigationBarItem(
            icon: Icon(Icons.person),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}

//
// ============================================================
// DASHBOARD TAB
// ============================================================
//
class DashboardTab extends StatelessWidget {

  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {

    return SafeArea(

      child: Padding(

        padding: const EdgeInsets.all(20),

        child: Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            const Text(

              "Dashboard",

              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            // ==================================================
            // OPEN ANALYTICS BUTTON
            // ==================================================
            SizedBox(

              width: double.infinity,
              height: 60,

              child: ElevatedButton(

                style:
                    ElevatedButton.styleFrom(

                  backgroundColor: Colors.black,

                  foregroundColor: Colors.white,

                  shape:
                      RoundedRectangleBorder(

                    borderRadius:
                        BorderRadius.circular(
                      16,
                    ),
                  ),
                ),

                onPressed: () {

                  Navigator.push(

                    context,

                    MaterialPageRoute(

                      builder: (_) =>
                          const ParentDashboardPage(),
                    ),
                  );
                },

                child: const Text(

                  "Open Analytics Dashboard",

                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            // ==================================================
            // INFO CARD
            // ==================================================
            Container(

              width: double.infinity,

              padding: const EdgeInsets.all(20),

              decoration: BoxDecoration(

                color: Colors.white,

                borderRadius:
                    BorderRadius.circular(20),

                boxShadow: const [

                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 5,
                  ),
                ],
              ),

              child: const Column(

                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  Text(

                    "Parent Analytics",

                    style: TextStyle(
                      fontSize: 20,
                      fontWeight:
                          FontWeight.bold,
                    ),
                  ),

                  SizedBox(height: 15),

                  Text(
                    "Track children progress, scores, accuracy and learning performance.",
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

//
// ============================================================
// SEARCH CHILD TAB
// ============================================================
//
class SearchChildTab extends StatelessWidget {

  const SearchChildTab({super.key});

  @override
  Widget build(BuildContext context) {

    return const SearchChildPage();
  }
}

//
// ============================================================
// NOTIFICATIONS TAB
// ============================================================
//
class NotificationsTab extends StatelessWidget {

  const NotificationsTab({super.key});

  @override
  Widget build(BuildContext context) {

    return SafeArea(

      child: Padding(

        padding: const EdgeInsets.all(20),

        child: Column(

          crossAxisAlignment:
              CrossAxisAlignment.start,

          children: [

            const Text(

              "Notifications",

              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            Expanded(

              child: ListView.builder(

                itemCount: 5,

                itemBuilder: (context, index) {

                  return Container(

                    margin:
                        const EdgeInsets.only(
                      bottom: 15,
                    ),

                    padding:
                        const EdgeInsets.all(
                      16,
                    ),

                    decoration: BoxDecoration(

                      color: Colors.white,

                      borderRadius:
                          BorderRadius.circular(
                        16,
                      ),
                    ),

                    child: const Row(

                      children: [

                        Icon(
                          Icons.notifications,
                          color: Colors.black,
                        ),

                        SizedBox(width: 15),

                        Expanded(

                          child: Text(
                            "New child activity notification",
                          ),
                        ),
                      ],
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

//
// ============================================================
// PROFILE TAB
// ============================================================
//
class ParentProfileTab extends StatelessWidget {

  const ParentProfileTab({super.key});

  @override
  Widget build(BuildContext context) {

    return const ParentProfilePage();
  }
}