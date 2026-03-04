import 'board.dart';
import 'piece.dart';
import 'move.dart';
import 'ai.dart';

// 🔹 Ajoute ces imports pour FEN et GameStorage
import 'fen.dart';
import 'game_storage.dart';

class GameController {
  Board board = Board();
  bool whiteTurn = true;
  bool isGameOver = false;
  String gameStatus = "Tour des Blancs";

  List<String> moveHistory = [];

  final ChessAI ai = ChessAI();

  bool isHumanPiece(int index) {
    final piece = board.squares[index];
    if (piece == null) return false;
    return piece.isWhite == whiteTurn;
  }

  void playMove(int from, int to) {
    if (isGameOver) return;

    final piece = board.squares[from];
    if (piece == null) return;

    final move = createMove(from, to);
    if (move == null) return;

    makeMove(move);

    if (isCheckmate(!whiteTurn)) {
      isGameOver = true;
      gameStatus = whiteTurn ? "Blanc gagne !" : "Noir gagne !";
      saveGame(); // 🔹 Sauvegarde fin de partie
      return;
    }

    if (isStalemate(!whiteTurn)) {
      isGameOver = true;
      gameStatus = "Pat !";
      saveGame(); // 🔹 Sauvegarde fin de partie
      return;
    }

    whiteTurn = !whiteTurn;
    gameStatus = whiteTurn ? "Tour des Blancs" : "Tour des Noirs";

    saveGame(); // 🔹 Sauvegarde automatique après chaque coup
  }

  void playAIMove() {
    final bestMove = ai.findBestMove(board, false);
    if (bestMove != null) {
      makeMove(bestMove);
      whiteTurn = true;
      gameStatus = "Tour des Blancs";

      saveGame(); // 🔹 Important
    }
  }

  Move? createMove(int from, int to) {
    Piece? piece = board.squares[from];

    // ⚠ Null safety : retourner null si aucune pièce
    if (piece == null) return null;

    final target = board.squares[to];

    bool isPromotion = false;
    if (piece.type == PieceType.pawn) {
      int row = to ~/ 8;
      if ((piece.isWhite && row == 0) || (!piece.isWhite && row == 7)) {
        isPromotion = true;
      }
    }

    return Move(
      from: from,
      to: to,
      capturedPiece: target,
      isPromotion: isPromotion,
      promotionType: isPromotion ? PieceType.queen : null,
    );
  }

  bool isCheckmate(bool white) {
    if (!isCheck(white)) return false;

    for (int i = 0; i < 64; i++) {
      final p = board.squares[i];
      if (p == null || p.isWhite != white) continue;

      for (int j = 0; j < 64; j++) {
        final move = createMove(i, j);
        if (move == null) continue;

        final backup = List<Piece?>.from(board.squares);
        makeMove(move);

        if (!isCheck(white)) {
          board.squares = backup;
          return false;
        }

        board.squares = backup;
      }
    }
    return true;
  }

  void makeMove(Move move) {
    final piece = board.squares[move.from];
    moveHistory.add("${move.from}-${move.to}");

    board.squares[move.to] = piece;
    board.squares[move.from] = null;

    piece?.hasMoved = true;

    if (move.isPromotion) {
      board.squares[move.to] = Piece(move.promotionType!, piece!.isWhite);
    }

    // Gestion en passant
    if (piece?.type == PieceType.pawn) {
      if ((move.to - move.from).abs() == 16) {
        board.enPassantSquare = (move.from + move.to) ~/ 2;
      } else {
        board.enPassantSquare = null;
      }
    } else {
      board.enPassantSquare = null;
    }
  }

  bool isCheck(bool white) {
    int kingIndex = board.squares.indexWhere(
      (p) => p != null && p.type == PieceType.king && p.isWhite == white,
    );

    for (int i = 0; i < 64; i++) {
      final p = board.squares[i];
      if (p == null || p.isWhite == white) continue;

      if (canAttack(i, kingIndex)) {
        return true;
      }
    }
    return false;
  }

  bool canAttack(int from, int to) {
    final piece = board.squares[from];
    if (piece == null) return false;

    int fr = from ~/ 8;
    int fc = from % 8;
    int tr = to ~/ 8;
    int tc = to % 8;

    int dr = tr - fr;
    int dc = tc - fc;

    switch (piece.type) {
      case PieceType.pawn:
        int dir = piece.isWhite ? -1 : 1;
        return dr == dir && dc.abs() == 1;

      case PieceType.knight:
        return (dr.abs() == 2 && dc.abs() == 1) ||
            (dr.abs() == 1 && dc.abs() == 2);

      case PieceType.bishop:
        if (dr.abs() == dc.abs()) {
          return pathClear(fr, fc, tr, tc);
        }
        return false;

      case PieceType.rook:
        if (dr == 0 || dc == 0) {
          return pathClear(fr, fc, tr, tc);
        }
        return false;

      case PieceType.queen:
        if (dr == 0 || dc == 0 || dr.abs() == dc.abs()) {
          return pathClear(fr, fc, tr, tc);
        }
        return false;

      case PieceType.king:
        return dr.abs() <= 1 && dc.abs() <= 1;
    }
  }

  bool pathClear(int fr, int fc, int tr, int tc) {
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

  bool isStalemate(bool white) {
    if (isCheck(white)) return false;

    for (int i = 0; i < 64; i++) {
      final p = board.squares[i];
      if (p == null || p.isWhite != white) continue;

      for (int j = 0; j < 64; j++) {
        final move = createMove(i, j);
        if (move == null) continue;

        final backup = List<Piece?>.from(board.squares);
        makeMove(move);

        if (!isCheck(white)) {
          board.squares = backup;
          return false;
        }

        board.squares = backup;
      }
    }
    return true;
  }

  List<Move> generateLegalMoves(bool white) {
    List<Move> legalMoves = [];

    for (int from = 0; from < 64; from++) {
      final piece = board.squares[from];
      if (piece == null || piece.isWhite != white) continue;

      for (int to = 0; to < 64; to++) {
        Move? move = createMove(from, to);
        if (move == null) continue;

        // if (!isPseudoLegal(move)) continue;

        // Simulation
        final backup = cloneBoard(board);
        makeMove(move);

        if (!isCheck(white)) {
          legalMoves.add(move);
        }

        board = backup;
      }
    }

    return legalMoves;
  }

  Board cloneBoard(Board original) {
    Board newBoard = Board();
    newBoard.squares = original.squares.map((p) {
      if (p == null) return null;
      Piece copy = Piece(p.type, p.isWhite);
      copy.hasMoved = p.hasMoved;
      return copy;
    }).toList();

    newBoard.enPassantSquare = original.enPassantSquare;
    return newBoard;
  }

  bool isPseudoLegal(Move move) {
    final piece = board.squares[move.from];

    // Null-safety
    if (piece == null) return false;

    final target = board.squares[move.to];
    if (target != null && target.isWhite == piece.isWhite) return false;

    int fr = move.from ~/ 8;
    int fc = move.from % 8;
    int tr = move.to ~/ 8;
    int tc = move.to % 8;
    int dr = tr - fr;
    int dc = tc - fc;

    switch (piece.type) {
      case PieceType.pawn:
        int dir = piece.isWhite ? -1 : 1;
        // Avance simple
        if (dc == 0 && dr == dir && target == null) return true;
        // Double avance depuis départ
        if (dc == 0 && dr == 2 * dir && !piece.hasMoved && target == null)
          return true;
        // Capture
        if (dr == dir && dc.abs() == 1 && target != null) return true;
        // En passant
        if (move.to == board.enPassantSquare) return true;
        return false;

      case PieceType.knight:
        return (dr.abs() == 2 && dc.abs() == 1) ||
            (dr.abs() == 1 && dc.abs() == 2);

      case PieceType.bishop:
        if (dr.abs() == dc.abs()) return pathClear(fr, fc, tr, tc);
        return false;

      case PieceType.rook:
        if (dr == 0 || dc == 0) return pathClear(fr, fc, tr, tc);
        return false;

      case PieceType.queen:
        if (dr == 0 || dc == 0 || dr.abs() == dc.abs())
          return pathClear(fr, fc, tr, tc);
        return false;

      case PieceType.king:
        // Déplacement normal
        if (dr.abs() <= 1 && dc.abs() <= 1) return true;

        // Roque
        if (!piece.hasMoved && dr == 0 && dc.abs() == 2) {
          int rookCol = dc > 0 ? 7 : 0;
          int rookIndex = fr * 8 + rookCol;
          final rook = board.squares[rookIndex];
          if (rook != null &&
              rook.type == PieceType.rook &&
              !rook.hasMoved &&
              pathClear(fr, fc, fr, rookCol)) {
            // Vérifier que le roi ne traverse pas de case attaquée
            for (int i = 0; i <= 2; i++) {
              int col = fc + (dc > 0 ? i : -i);
              int square = fr * 8 + col;
              if (isSquareAttacked(square, !piece.isWhite)) return false;
            }
            return true;
          }
        }
        return false;
    }
  }

  bool isSquareAttacked(int square, bool byWhite) {
    for (int i = 0; i < 64; i++) {
      final p = board.squares[i];
      if (p == null || p.isWhite != byWhite) continue;

      if (canAttack(i, square)) return true;
    }
    return false;
  }

  Future<void> saveGame() async {
    String fen = FEN.generate(board, whiteTurn);
    await GameStorage.saveGame(fen, moveHistory);
  }

  Future<bool> loadGame() async {
    String? fen = await GameStorage.loadFEN();
    if (fen != null) {
      FEN.load(fen, board);
      moveHistory = await GameStorage.loadHistory();
      whiteTurn = fen.split(" ")[1] == "w";
      gameStatus = whiteTurn ? "Tour des Blancs" : "Tour des Noirs";
      return true;
    }
    return false;
  }

  Future<void> newGame() async {
    board = Board(); // Nouveau plateau
    whiteTurn = true; // Blanc commence
    isGameOver = false;
    gameStatus = "Tour des Blancs";
    moveHistory.clear(); // Vide historique

    // Supprimer sauvegarde existante
    await GameStorage.clearGame();
  }
}
