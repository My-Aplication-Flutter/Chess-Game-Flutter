import 'dart:math';
import 'board.dart';
import 'piece.dart';
import 'move.dart';
import 'game_controller.dart';

class ChessAI {
  int maxDepth = 3;

  final controller = GameController();

  Move? findBestMove(Board board, bool whiteToMove) {
    int bestScore = whiteToMove ? -999999 : 999999;
    Move? bestMove;

    List<Move> moves = controller.generateLegalMoves(whiteToMove);

    for (var move in moves) {
      Board newBoard = cloneBoard(board);
      applyMove(newBoard, move);

      int score = minimax(
        newBoard,
        maxDepth - 1,
        !whiteToMove,
        -1000000,
        1000000,
      );

      if (whiteToMove) {
        if (score > bestScore) {
          bestScore = score;
          bestMove = move;
        }
      } else {
        if (score < bestScore) {
          bestScore = score;
          bestMove = move;
        }
      }
    }

    return bestMove;
  }

  int minimax(Board board, int depth, bool whiteToMove, int alpha, int beta) {
    if (depth == 0) return evaluate(board);

    List<Move> moves = generateMoves(board, whiteToMove);

    if (moves.isEmpty) return evaluate(board);

    if (whiteToMove) {
      int maxEval = -999999;
      for (var move in moves) {
        Board newBoard = cloneBoard(board);
        applyMove(newBoard, move);

        int eval = minimax(newBoard, depth - 1, false, alpha, beta);
        maxEval = max(maxEval, eval);
        alpha = max(alpha, eval);
        if (beta <= alpha) break;
      }
      return maxEval;
    } else {
      int minEval = 999999;
      for (var move in moves) {
        Board newBoard = cloneBoard(board);
        applyMove(newBoard, move);

        int eval = minimax(newBoard, depth - 1, true, alpha, beta);
        minEval = min(minEval, eval);
        beta = min(beta, eval);
        if (beta <= alpha) break;
      }
      return minEval;
    }
  }

  int evaluate(Board board) {
    int score = 0;

    for (var piece in board.squares) {
      if (piece == null) continue;

      int value;
      switch (piece.type) {
        case PieceType.pawn:
          value = 100;
          break;
        case PieceType.knight:
        case PieceType.bishop:
          value = 300;
          break;
        case PieceType.rook:
          value = 500;
          break;
        case PieceType.queen:
          value = 900;
          break;
        case PieceType.king:
          value = 10000;
          break;
      }

      score += piece.isWhite ? value : -value;
    }

    return score;
  }

  List<Move> generateMoves(Board board, bool whiteToMove) {
    List<Move> moves = [];

    for (int i = 0; i < 64; i++) {
      final piece = board.squares[i];
      if (piece == null || piece.isWhite != whiteToMove) continue;

      for (int j = 0; j < 64; j++) {
        if (isLegalMove(board, i, j)) {
          moves.add(Move(
            from: i,
            to: j,
            capturedPiece: board.squares[j],
          ));
        }
      }
    }

    return moves;
  }

  bool isLegalMove(Board board, int from, int to) {
    if (from == to) return false;
    final piece = board.squares[from];
    if (piece == null) return false;

    final target = board.squares[to];
    if (target != null && target.isWhite == piece.isWhite) return false;

    int fr = from ~/ 8;
    int fc = from % 8;
    int tr = to ~/ 8;
    int tc = to % 8;

    int dr = tr - fr;
    int dc = tc - fc;

    switch (piece.type) {
      case PieceType.pawn:
        int dir = piece.isWhite ? -1 : 1;
        if (dc == 0 && dr == dir && target == null) return true;
        if (dr == dir && dc.abs() == 1 && target != null) return true;
        return false;

      case PieceType.knight:
        return (dr.abs() == 2 && dc.abs() == 1) ||
            (dr.abs() == 1 && dc.abs() == 2);

      case PieceType.bishop:
        if (dr.abs() == dc.abs()) return pathClear(board, fr, fc, tr, tc);
        return false;

      case PieceType.rook:
        if (dr == 0 || dc == 0) return pathClear(board, fr, fc, tr, tc);
        return false;

      case PieceType.queen:
        if (dr == 0 || dc == 0 || dr.abs() == dc.abs()) {
          return pathClear(board, fr, fc, tr, tc);
        }
        return false;

      case PieceType.king:
        return dr.abs() <= 1 && dc.abs() <= 1;
    }
  }

  bool pathClear(Board board, int fr, int fc, int tr, int tc) {
    int dr = (tr - fr).sign;
    int dc = (tc - fc).sign;

    fr += dr;
    fc += dc;

    while (fr != tr || fc != tc) {
      if (board.squares[fr * 8 + fc] != null) return false;
      fr += dr;
      fc += dc;
    }
    return true;
  }

  void applyMove(Board board, Move move) {
    board.squares[move.to] = board.squares[move.from];
    board.squares[move.from] = null;
  }

  Board cloneBoard(Board board) {
    Board newBoard = Board();
    newBoard.squares = board.squares.map((p) {
      if (p == null) return null;
      Piece copy = Piece(p.type, p.isWhite);
      copy.hasMoved = p.hasMoved;
      return copy;
    }).toList();
    return newBoard;
  }
}
