
import 'package:flutter/material.dart';

void main() {
  runApp(const ChessApp());
}

class ChessApp extends StatelessWidget {
  const ChessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ChessGame(),
    );
  }
}

class ChessGame extends StatefulWidget {
  const ChessGame({super.key});

  @override
  State<ChessGame> createState() => _ChessGameState();
}

class _ChessGameState extends State<ChessGame> {
  List<List<String?>> board = [];
  bool whiteTurn = true;
  int? selectedRow;
  int? selectedCol;

  @override
  void initState() {
    super.initState();
    initBoard();
  }

  void initBoard() {
    board = List.generate(8, (_) => List.generate(8, (_) => null));

    // Pièces noires
    board[0] = ["r", "n", "b", "q", "k", "b", "n", "r"];
    board[1] = List.generate(8, (_) => "p");

    // Pièces blanches
    board[6] = List.generate(8, (_) => "P");
    board[7] = ["R", "N", "B", "Q", "K", "B", "N", "R"];
  }

  bool isWhite(String piece) => piece == piece.toUpperCase();
  bool isBlack(String piece) => piece == piece.toLowerCase();

  void selectPiece(int row, int col) {
    setState(() {
      if (selectedRow == null) {
        if (board[row][col] != null) {
          String piece = board[row][col]!;
          if ((whiteTurn && isWhite(piece)) || (!whiteTurn && isBlack(piece))) {
            selectedRow = row;
            selectedCol = col;
          }
        }
      } else {
        movePiece(row, col);
      }
    });
  }

  void movePiece(int newRow, int newCol) {
    if (selectedRow == null || selectedCol == null) return;

    String? piece = board[selectedRow!][selectedCol!];

    if (piece == null) return;

    if (isValidMove(piece, selectedRow!, selectedCol!, newRow, newCol)) {
      board[newRow][newCol] = piece;
      board[selectedRow!][selectedCol!] = null;
      whiteTurn = !whiteTurn;
    }

    selectedRow = null;
    selectedCol = null;
  }

  bool isValidMove(String piece, int r, int c, int nr, int nc) {
    if (nr < 0 || nr > 7 || nc < 0 || nc > 7) return false;

    String? target = board[nr][nc];

    if (target != null) {
      if (isWhite(piece) == isWhite(target)) return false;
    }

    int dr = nr - r;
    int dc = nc - c;

    switch (piece.toLowerCase()) {
      case 'p':
        int direction = isWhite(piece) ? -1 : 1;
        if (dc == 0 && dr == direction && target == null) return true;
        if (dc == 0 &&
            dr == 2 * direction &&
            ((r == 6 && isWhite(piece)) || (r == 1 && isBlack(piece))) &&
            board[r + direction][c] == null &&
            target == null) return true;
        if (dr == direction && dc.abs() == 1 && target != null) return true;
        return false;

      case 'r':
        if (dr == 0 || dc == 0) return isPathClear(r, c, nr, nc);
        return false;

      case 'n':
        return (dr.abs() == 2 && dc.abs() == 1) ||
            (dr.abs() == 1 && dc.abs() == 2);

      case 'b':
        if (dr.abs() == dc.abs()) return isPathClear(r, c, nr, nc);
        return false;

      case 'q':
        if (dr == 0 || dc == 0 || dr.abs() == dc.abs())
          return isPathClear(r, c, nr, nc);
        return false;

      case 'k':
        return dr.abs() <= 1 && dc.abs() <= 1;
    }

    return false;
  }

  bool isPathClear(int r, int c, int nr, int nc) {
    int dr = (nr - r).sign;
    int dc = (nc - c).sign;

    int currentR = r + dr;
    int currentC = c + dc;

    while (currentR != nr || currentC != nc) {
      if (board[currentR][currentC] != null) return false;
      currentR += dr;
      currentC += dc;
    }
    return true;
  }

  String getPieceSymbol(String piece) {
    switch (piece) {
      case 'P':
        return "♙";
      case 'R':
        return "♖";
      case 'N':
        return "♘";
      case 'B':
        return "♗";
      case 'Q':
        return "♕";
      case 'K':
        return "♔";
      case 'p':
        return "♟";
      case 'r':
        return "♜";
      case 'n':
        return "♞";
      case 'b':
        return "♝";
      case 'q':
        return "♛";
      case 'k':
        return "♚";
    }
    return "";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(whiteTurn ? "Tour des Blancs" : "Tour des Noirs"),
        centerTitle: true,
      ),
      body: AspectRatio(
        aspectRatio: 1,
        child: GridView.builder(
          itemCount: 64,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 8,
          ),
          itemBuilder: (context, index) {
            int row = index ~/ 8;
            int col = index % 8;

            bool isSelected = row == selectedRow && col == selectedCol;

            return GestureDetector(
              onTap: () => selectPiece(row, col),
              child: Container(
                decoration: BoxDecoration(
                  color: (row + col) % 2 == 0
                      ? Colors.brown[200]
                      : Colors.brown[600],
                  border: isSelected
                      ? Border.all(color: Colors.red, width: 3)
                      : null,
                ),
                child: Center(
                  child: Text(
                    board[row][col] != null
                        ? getPieceSymbol(board[row][col]!)
                        : "",
                    style: const TextStyle(
                      fontSize: 32,
                    ),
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
