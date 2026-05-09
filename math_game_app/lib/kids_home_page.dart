import 'package:flutter/material.dart';

import 'game_math.dart';

import 'screens/eco_memory.dart';
import 'screens/eco_quiz_screen.dart';
import 'screens/eco_energy_game.dart';
import 'screens/tri_express_screen.dart';
import 'screens/eco_puzzle.dart';

import 'Profile_utili.dart';

import 'follow_requests_page.dart';

class KidsHomePage extends StatelessWidget {

  const KidsHomePage({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xFFE8F5E9),

      appBar: AppBar(

        backgroundColor: Colors.green,

        title: const Text('Kids Home'),

        actions: [

          // ================= HOME =================
          IconButton(

            icon: const Icon(Icons.home),

            onPressed: () {

              Navigator.push(

                context,

                MaterialPageRoute(

                  builder: (context) =>
                      const KidsHomePage(),
                ),
              );
            },
          ),

          // ================= FOLLOW REQUESTS =================
          IconButton(

            icon: const Icon(
              Icons.notifications,
            ),

            onPressed: () {

              Navigator.push(

                context,

                MaterialPageRoute(

                  builder: (_) =>
                      const FollowRequestsPage(),
                ),
              );
            },
          ),

          // ================= PROFILE =================
          IconButton(

            icon: const Icon(Icons.person),

            onPressed: () {

              Navigator.push(

                context,

                MaterialPageRoute(

                  builder: (context) =>
                      const UserProfilePage(),
                ),
              );
            },
          ),
        ],
      ),

      body: SafeArea(

        child: SingleChildScrollView(

          child: Column(

            crossAxisAlignment:
                CrossAxisAlignment.start,

            children: [

              // ============================================================
              // SEARCH
              // ============================================================
              Padding(

                padding: const EdgeInsets.all(16),

                child: TextField(

                  decoration: InputDecoration(

                    hintText: 'Search games...',

                    prefixIcon:
                        const Icon(Icons.search),

                    filled: true,

                    fillColor: Colors.white,

                    border: OutlineInputBorder(

                      borderRadius:
                          BorderRadius.circular(15),

                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              // ============================================================
              // BANNER
              // ============================================================
              SizedBox(

                height: 180,

                child: ListView(

                  scrollDirection: Axis.horizontal,

                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),

                  children: [

                    _bannerItem(
                      "assets/images/game1.jpg",
                    ),

                    _bannerItem(
                      "assets/images/game2.jpg",
                    ),
                  ],
                ),
              ),

              // ============================================================
              // RECOMMENDED
              // ============================================================
              _sectionHeader(
                "Jeux recommandés",
              ),

              SizedBox(

                height: 120,

                child: ListView.builder(

                  scrollDirection:
                      Axis.horizontal,

                  padding:
                      const EdgeInsets.symmetric(
                    horizontal: 16,
                  ),

                  itemCount: 5,

                  itemBuilder: (context, i) {

                    return _circleGameItem(
                      "Game ${i + 1}",
                    );
                  },
                ),
              ),

              // ============================================================
              // GAMES
              // ============================================================
              _sectionHeader("Jeux"),

              Padding(

                padding:
                    const EdgeInsets.symmetric(
                  horizontal: 16,
                ),

                child: GridView.count(

                  shrinkWrap: true,

                  physics:
                      const NeverScrollableScrollPhysics(),

                  crossAxisCount: 2,

                  crossAxisSpacing: 12,

                  mainAxisSpacing: 12,

                  childAspectRatio: 1.4,

                  children: [

                    _squareGameCard(

                      context,

                      "Math Kids",

                      Colors.orange,

                      const GameMath(),
                    ),

                    _squareGameCard(

                      context,

                      "Quiz Eco",

                      Colors.green,

                      const EcoQuizScreen(),
                    ),

                    _squareGameCard(

                      context,

                      "Memory",

                      Colors.purple,

                      const EcoMemoryGame(),
                    ),

                    _squareGameCard(

                      context,

                      "Puzzle",

                      Colors.blue,

                      const EcoPuzzle(),
                    ),

                    _squareGameCard(

                      context,

                      "Energy",

                      Colors.red,

                      const EcoEnergyGame(),
                    ),

                    _squareGameCard(

                      context,

                      "Sorting",

                      Colors.teal,

                      const TriExpressScreen(),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BANNER ITEM
  // ============================================================
  Widget _bannerItem(String path) {

    return Container(

      width: 300,

      margin: const EdgeInsets.only(
        right: 10,
      ),

      decoration: BoxDecoration(

        borderRadius:
            BorderRadius.circular(20),

        image: DecorationImage(

          image: AssetImage(path),

          fit: BoxFit.cover,
        ),
      ),
    );
  }

  // ============================================================
  // SECTION HEADER
  // ============================================================
  Widget _sectionHeader(String title) {

    return Padding(

      padding: const EdgeInsets.fromLTRB(
        16,
        20,
        16,
        10,
      ),

      child: Text(

        title,

        style: const TextStyle(

          fontSize: 18,

          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  // ============================================================
  // CIRCLE GAME
  // ============================================================
  Widget _circleGameItem(String title) {

    return Padding(

      padding: const EdgeInsets.only(
        right: 15,
      ),

      child: Column(

        children: [

          const CircleAvatar(

            radius: 35,

            backgroundColor: Colors.white,

            child: Icon(

              Icons.videogame_asset,

              color: Colors.blue,
            ),
          ),

          const SizedBox(height: 5),

          Text(title),
        ],
      ),
    );
  }

  // ============================================================
  // GAME CARD
  // ============================================================
  Widget _squareGameCard(

    BuildContext context,

    String title,

    Color color,

    Widget page,

  ) {

    return GestureDetector(

      onTap: () {

        debugPrint("Open $title");

        Navigator.push(

          context,

          MaterialPageRoute(
            builder: (_) => page,
          ),
        );
      },

      child: Container(

        decoration: BoxDecoration(

          gradient: LinearGradient(

            colors: [

              color.withValues(alpha: 0.8),

              color.withValues(alpha: 0.4),
            ],

            begin: Alignment.topLeft,

            end: Alignment.bottomRight,
          ),

          borderRadius:
              BorderRadius.circular(15),

          boxShadow: [

            BoxShadow(

              color:
                  color.withValues(alpha: 0.3),

              blurRadius: 8,

              offset: const Offset(0, 4),
            ),
          ],
        ),

        child: Center(

          child: Text(

            title,

            textAlign: TextAlign.center,

            style: const TextStyle(

              fontSize: 16,

              fontWeight: FontWeight.bold,

              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}