import 'package:flutter/material.dart';

class GameMath extends StatefulWidget {
  const GameMath({super.key});

  @override
  State<GameMath> createState() => _GameMathState();
}

class _GameMathState extends State<GameMath> {
  int score = 0;
  int questionIndex = 0;

  final List<Map<String, dynamic>> questions = [
    {
      "question": "5 + 3 = ?",
      "answers": ["5", "8", "10", "12"],
      "correct": 1,
    },
    {
      "question": "10 - 4 = ?",
      "answers": ["6", "5", "7", "4"],
      "correct": 0,
    },
    {
      "question": "2 × 3 = ?",
      "answers": ["5", "6", "8", "9"],
      "correct": 1,
    },
  ];

  void answerQuestion(int index) {
    final currentQuestion = questions[questionIndex];

    if (index == currentQuestion["correct"]) {
      score++;
    }

    setState(() {
      questionIndex++;
    });

    if (questionIndex >= questions.length) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultPage(score: score),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = questions[questionIndex];

    final List<String> answers =
        List<String>.from(q["answers"] as List);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Math Game 🎮"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            // QUESTION
            Text(
              q["question"].toString(),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 30),

            // ANSWERS
            ...List.generate(answers.length, (i) {
              return Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                child: ElevatedButton(
                  onPressed: () => answerQuestion(i),
                  child: Text(answers[i]),
                ),
              );
            }),

            const SizedBox(height: 20),

            // SCORE
            Text(
              "Score: $score",
              style: const TextStyle(fontSize: 20),
            ),
          ],
        ),
      ),
    );
  }
}

class ResultPage extends StatelessWidget {
  final int score;

  const ResultPage({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            const Text(
              "🎉 Game Finished!",
              style: TextStyle(fontSize: 30),
            ),

            const SizedBox(height: 20),

            Text(
              "Your Score: $score",
              style: const TextStyle(fontSize: 24),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Play Again"),
            ),
          ],
        ),
      ),
    );
    }
}