import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:math';

class EcoMemoryGame extends StatefulWidget {
  const EcoMemoryGame({super.key});

  @override
  State<EcoMemoryGame> createState() => _EcoMemoryGameState();
}

class _EcoMemoryGameState extends State<EcoMemoryGame> {
  final List<String> ecoIcons = [
    "♻️", "🌿", "🌍", "🌳", "☀️", "💧",
    "🐝", "🍃", "🌱", "🔥", "🌾", "🦋",
    "🍀", "🪵", "🌡️", "🪴"
  ];

  int level = 1;
  int score = 0;

  int seconds = 0;
  Timer? timer;

  bool waiting = false;
  _CardModel? firstCard;
  List<_CardModel> cards = [];

  @override
  void initState() {
    super.initState();
    loadLevel(level);
  }

  void loadLevel(int newLevel) {
    timer?.cancel();

    setState(() {
      level = newLevel;
      firstCard = null;
      waiting = false;
      score = 0;
      seconds = 0;
    });

    int pairs = 4 * level;
    List<String> selected = ecoIcons.take(pairs).toList();

    List<String> allCards = [...selected, ...selected];
    allCards.shuffle(Random());

    cards = allCards.map((icon) => _CardModel(icon: icon)).toList();

    startTimer();
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => seconds++);
    });
  }

  String formatTime(int s) {
    int m = s ~/ 60;
    int sec = s % 60;
    return "${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}";
  }

  void onCardTap(_CardModel card) {
    if (waiting || card.revealed || card.matched) return;

    setState(() => card.revealed = true);

    if (firstCard == null) {
      firstCard = card;
      return;
    }

    if (firstCard!.icon == card.icon) {
      setState(() {
        firstCard!.matched = true;
        card.matched = true;
        score++;
      });

      firstCard = null;

      if (score == cards.length ~/ 2) {
        timer?.cancel();
        Future.delayed(const Duration(milliseconds: 400), showWinDialog);
      }
    } else {
      waiting = true;

      Timer(const Duration(milliseconds: 700), () {
        setState(() {
          firstCard!.revealed = false;
          card.revealed = false;
          firstCard = null;
          waiting = false;
        });
      });
    }
  }

  int getStars() {
    int maxPairs = cards.length ~/ 2;

    int perfect = maxPairs * 4;
    int good = maxPairs * 6;
    int okay = maxPairs * 8;

    if (seconds <= perfect) return 3;
    if (seconds <= good) return 2;
    if (seconds <= okay) return 1;
    return 0;
  }

  void showWinDialog() {
    int stars = getStars();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          "Niveau terminé 🎉",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Temps : ${formatTime(seconds)}"),
            const SizedBox(height: 12),
            const Text("Étoiles obtenues :"),
            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                3,
                (i) => Icon(
                  Icons.star,
                  size: 32,
                  color: (i < stars) ? Colors.amber : Colors.grey,
                ),
              ),
            )
          ],
        ),
        actions: [
          if (level < 4)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                loadLevel(level + 1);
              },
              child: Text("Niveau ${level + 1} →"),
            ),

          TextButton(
            onPressed: () {
              Navigator.pop(context);
              loadLevel(level);
            },
            child: const Text("Rejouer"),
          ),

          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text("Quitter"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    int crossAxisCount =
        (level == 1) ? 3 : (level == 2) ? 4 : 4;

    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E20),
        title: Text("Eco Memory — Niveau $level"),
      ),

      body: Column(
        children: [
          const SizedBox(height: 10),

          Text(
            "Score: $score / ${cards.length ~/ 2}",
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          Text("Temps: ${formatTime(seconds)}"),

          const SizedBox(height: 10),

          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: cards.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
              itemBuilder: (context, index) {
                final card = cards[index];

                return GestureDetector(
                  onTap: () => onCardTap(card),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: card.revealed || card.matched
                          ? Colors.white
                          : const Color(0xFF1B5E20),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Center(
                      child: Text(
                        card.revealed || card.matched ? card.icon : "",
                        style: const TextStyle(fontSize: 30),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CardModel {
  String icon;
  bool revealed;
  bool matched;

  _CardModel({
    required this.icon,
    this.revealed = false,
    this.matched = false,
  });
}