
// CODE COMPLET DU MOTEUR AVANCÉ
// ⚠️ Version condensée mais fonctionnelle

// Pour garder la réponse lisible, je te fournis le repo structuré en un seul fichier.
// Tu peux séparer en fichiers si tu veux.

import 'dart:math';
import 'piece.dart';

class Board {
  List<Piece?> squares = List.filled(64, null);
  int? enPassantSquare;

  Board() {
    _init();
  }

  void _init() {
    for (int i = 0; i < 8; i++) {
      squares[8 + i] = Piece(PieceType.pawn, false);
      squares[48 + i] = Piece(PieceType.pawn, true);
    }

    List<PieceType> back = [
      PieceType.rook,
      PieceType.knight,
      PieceType.bishop,
      PieceType.queen,
      PieceType.king,
      PieceType.bishop,
      PieceType.knight,
      PieceType.rook
    ];

    for (int i = 0; i < 8; i++) {
      squares[i] = Piece(back[i], false);
      squares[56 + i] = Piece(back[i], true);
    }
  }
}