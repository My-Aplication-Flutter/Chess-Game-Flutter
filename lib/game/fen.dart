import 'board.dart';
import 'piece.dart';

class FEN {
  static String generate(Board board, bool whiteTurn) {
    String fen = "";

    for (int row = 0; row < 8; row++) {
      int empty = 0;
      for (int col = 0; col < 8; col++) {
        final piece = board.squares[row * 8 + col];

        if (piece == null) {
          empty++;
        } else {
          if (empty > 0) {
            fen += empty.toString();
            empty = 0;
          }
          fen += _pieceToChar(piece);
        }
      }
      if (empty > 0) fen += empty.toString();
      if (row != 7) fen += "/";
    }

    fen += whiteTurn ? " w " : " b ";

    fen += _castlingRights(board);
    fen += " ";

    fen += board.enPassantSquare != null
        ? _squareToAlgebraic(board.enPassantSquare!)
        : "-";

    fen += " 0 1"; // halfmove + fullmove (simplifié)

    return fen;
  }

  static void load(String fen, Board board) {
    List<String> parts = fen.split(" ");
    List<String> rows = parts[0].split("/");

    board.squares = List.filled(64, null);

    for (int r = 0; r < 8; r++) {
      int col = 0;
      for (int i = 0; i < rows[r].length; i++) {
        String char = rows[r][i];
        if (int.tryParse(char) != null) {
          col += int.parse(char);
        } else {
          board.squares[r * 8 + col] = _charToPiece(char);
          col++;
        }
      }
    }

    if (parts[3] != "-") {
      board.enPassantSquare = _algebraicToSquare(parts[3]);
    } else {
      board.enPassantSquare = null;
    }
  }

  static String _pieceToChar(Piece p) {
    const map = {
      PieceType.pawn: 'p',
      PieceType.rook: 'r',
      PieceType.knight: 'n',
      PieceType.bishop: 'b',
      PieceType.queen: 'q',
      PieceType.king: 'k',
    };

    String c = map[p.type]!;
    return p.isWhite ? c.toUpperCase() : c;
  }

  static Piece _charToPiece(String c) {
    bool white = c == c.toUpperCase();
    switch (c.toLowerCase()) {
      case 'p':
        return Piece(PieceType.pawn, white);
      case 'r':
        return Piece(PieceType.rook, white);
      case 'n':
        return Piece(PieceType.knight, white);
      case 'b':
        return Piece(PieceType.bishop, white);
      case 'q':
        return Piece(PieceType.queen, white);
      case 'k':
        return Piece(PieceType.king, white);
      default:
        throw Exception("Invalid FEN");
    }
  }

  static String _squareToAlgebraic(int square) {
    int row = 8 - (square ~/ 8);
    int col = square % 8;
    return "${String.fromCharCode(97 + col)}$row";
  }

  static int _algebraicToSquare(String alg) {
    int col = alg.codeUnitAt(0) - 97;
    int row = 8 - int.parse(alg[1]);
    return row * 8 + col;
  }

  static String _castlingRights(Board board) {
    return "-"; // simplifié, extensible
  }
}
