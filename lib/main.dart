/*
https://chatgpt.com/c/69a74676-2a8c-832b-9294-09ba4414ade7
*/
import 'package:flutter/material.dart';
import 'game/game_controller.dart';

void main() {
  runApp(const ChessApp());
}

class ChessApp extends StatelessWidget {
  const ChessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ChessScreen(),
    );
  }
}

class ChessScreen extends StatefulWidget {
  const ChessScreen({super.key});

  @override
  State<ChessScreen> createState() => _ChessScreenState();
}

class _ChessScreenState extends State<ChessScreen> {
  late GameController controller;
  int? selected;

  @override
  void initState() {
    super.initState();
    controller = GameController();
    controller.loadGame();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(controller.gameStatus),
      ),
      body: AspectRatio(
        aspectRatio: 1,
        child: GridView.builder(
          itemCount: 64,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 8),
          itemBuilder: (context, index) {
            final piece = controller.board.squares[index];

            return GestureDetector(
              onTap: () async {
                setState(() {
                  if (selected == null) {
                    if (controller.isHumanPiece(index)) {
                      selected = index;
                    }
                  } else {
                    controller.playMove(selected!, index);
                    selected = null;
                  }
                });

                if (!controller.whiteTurn && !controller.isGameOver) {
                  await Future.delayed(const Duration(milliseconds: 300));
                  controller.playAIMove();
                  setState(() {});
                }
              },
              child: Container(
                color: (index ~/ 8 + index % 8) % 2 == 0
                    ? Colors.brown[200]
                    : Colors.brown[700],
                child: Center(
                  child: Text(
                    piece?.symbol ?? "",
                    style: const TextStyle(fontSize: 32),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
