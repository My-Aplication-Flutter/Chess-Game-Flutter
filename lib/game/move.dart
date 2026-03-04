
import 'piece.dart';

class Move {
  final int from;
  final int to;

  final Piece? capturedPiece;

  final bool isEnPassant;
  final bool isCastling;
  final bool isPromotion;

  final PieceType? promotionType;

  Move({
    required this.from,
    required this.to,
    this.capturedPiece,
    this.isEnPassant = false,
    this.isCastling = false,
    this.isPromotion = false,
    this.promotionType,
  });
}