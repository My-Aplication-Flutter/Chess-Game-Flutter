enum PieceType { pawn, rook, knight, bishop, queen, king }

class Piece {
  final PieceType type;
  final bool isWhite;
  bool hasMoved = false;

  Piece(this.type, this.isWhite);

  String get symbol {
    if (isWhite) {
      switch (type) {
        case PieceType.pawn:
          return "♙";
        case PieceType.rook:
          return "♖";
        case PieceType.knight:
          return "♘";
        case PieceType.bishop:
          return "♗";
        case PieceType.queen:
          return "♕";
        case PieceType.king:
          return "♔";
      }
    } else {
      switch (type) {
        case PieceType.pawn:
          return "♟";
        case PieceType.rook:
          return "♜";
        case PieceType.knight:
          return "♞";
        case PieceType.bishop:
          return "♝";
        case PieceType.queen:
          return "♛";
        case PieceType.king:
          return "♚";
      }
    }
  }
}
