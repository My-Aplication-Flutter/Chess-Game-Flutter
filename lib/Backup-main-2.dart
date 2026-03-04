
import 'dart:math';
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
      home: ChessScreen(),
    );
  }
}

/* =======================
        MODEL
======================= */

enum PieceType { pawn, rook, knight, bishop, queen, king }

class Piece {
  final PieceType type;
  final bool white;
  bool moved = false;

  Piece(this.type, this.white);

  String get symbol {
    const whiteSymbols = ["♙","♖","♘","♗","♕","♔"];
    const blackSymbols = ["♟","♜","♞","♝","♛","♚"];
    return white
        ? whiteSymbols[type.index]
        : blackSymbols[type.index];
  }

  Piece clone() {
    Piece p = Piece(type, white);
    p.moved = moved;
    return p;
  }
}

class Move {
  final int from;
  final int to;
  Move(this.from, this.to);
}

/* =======================
        GAME ENGINE
======================= */

class ChessEngine {
  List<Piece?> board = List.filled(64, null);
  bool whiteTurn = true;
  int? enPassant;

  ChessEngine() {
    initBoard();
  }

  void initBoard() {
    board = List.filled(64, null);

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
      board[i] = Piece(back[i], false);
      board[8+i] = Piece(PieceType.pawn, false);

      board[48+i] = Piece(PieceType.pawn, true);
      board[56+i] = Piece(back[i], true);
    }
  }

  bool inBounds(int r,int c)=>r>=0&&r<8&&c>=0&&c<8;

  List<Move> generateLegalMoves(bool white) {
    List<Move> moves = [];

    for(int i=0;i<64;i++){
      final p=board[i];
      if(p==null||p.white!=white)continue;

      for(int j=0;j<64;j++){
        if(isPseudoLegal(i,j)){
          ChessEngine clone=cloneEngine();
          clone.makeMove(Move(i,j));
          if(!clone.isCheck(white)){
            moves.add(Move(i,j));
          }
        }
      }
    }
    return moves;
  }

  bool isPseudoLegal(int from,int to){
    if(from==to)return false;
    final p=board[from];
    if(p==null)return false;

    final target=board[to];
    if(target!=null&&target.white==p.white)return false;

    int fr=from~/8,fc=from%8;
    int tr=to~/8,tc=to%8;
    int dr=tr-fr,dc=tc-fc;

    switch(p.type){
      case PieceType.pawn:
        int dir=p.white?-1:1;

        if(dc==0&&dr==dir&&target==null)return true;
        if(dc==0&&dr==2*dir&&!p.moved&&target==null)return true;
        if(dr==dir&&dc.abs()==1&&target!=null)return true;
        if(to==enPassant)return true;
        return false;

      case PieceType.knight:
        return (dr.abs()==2&&dc.abs()==1)||(dr.abs()==1&&dc.abs()==2);

      case PieceType.bishop:
        if(dr.abs()==dc.abs())return pathClear(fr,fc,tr,tc);
        return false;

      case PieceType.rook:
        if(dr==0||dc==0)return pathClear(fr,fc,tr,tc);
        return false;

      case PieceType.queen:
        if(dr==0||dc==0||dr.abs()==dc.abs())
          return pathClear(fr,fc,tr,tc);
        return false;

      case PieceType.king:
        if(dr.abs()<=1&&dc.abs()<=1)return true;

        if(!p.moved&&dr==0&&dc.abs()==2){
          int rookCol=dc>0?7:0;
          int rookIndex=fr*8+rookCol;
          final rook=board[rookIndex];
          if(rook!=null&&!rook.moved&&rook.type==PieceType.rook){
            return pathClear(fr,fc,fr,rookCol);
          }
        }
        return false;
    }
  }

  bool pathClear(int fr,int fc,int tr,int tc){
    int dr=(tr-fr).sign;
    int dc=(tc-fc).sign;
    fr+=dr;fc+=dc;
    while(fr!=tr||fc!=tc){
      if(board[fr*8+fc]!=null)return false;
      fr+=dr;fc+=dc;
    }
    return true;
  }

  void makeMove(Move m){
    final p=board[m.from];
    board[m.to]=p;
    board[m.from]=null;

    if(p!=null){
      if(p.type==PieceType.pawn){
        if((m.to-m.from).abs()==16){
          enPassant=(m.from+m.to)~/2;
        }else{
          enPassant=null;
        }

        int row=m.to~/8;
        if((p.white&&row==0)||(!p.white&&row==7)){
          board[m.to]=Piece(PieceType.queen,p.white);
        }
      }else{
        enPassant=null;
      }
      p.moved=true;
    }

    whiteTurn=!whiteTurn;
  }

  bool isCheck(bool white){
    int kingIndex=board.indexWhere(
      (p)=>p!=null&&p.type==PieceType.king&&p.white==white
    );

    for(int i=0;i<64;i++){
      final p=board[i];
      if(p==null||p.white==white)continue;
      if(isPseudoLegal(i,kingIndex))return true;
    }
    return false;
  }

  bool isCheckmate(bool white){
    if(!isCheck(white))return false;
    return generateLegalMoves(white).isEmpty;
  }

  ChessEngine cloneEngine(){
    ChessEngine c=ChessEngine();
    c.board=board.map((p)=>p?.clone()).toList();
    c.whiteTurn=whiteTurn;
    c.enPassant=enPassant;
    return c;
  }
}

/* =======================
        AI
======================= */

class ChessAI {
  int depth=3;

  Move? findBestMove(ChessEngine engine,bool white){
    int bestScore=white?-999999:999999;
    Move? best;

    for(var move in engine.generateLegalMoves(white)){
      ChessEngine clone=engine.cloneEngine();
      clone.makeMove(move);
      int score=minimax(clone,depth-1,!white,-1000000,1000000);

      if(white&&score>bestScore){
        bestScore=score;best=move;
      }
      if(!white&&score<bestScore){
        bestScore=score;best=move;
      }
    }
    return best;
  }

  int minimax(ChessEngine engine,int d,bool white,int alpha,int beta){
    if(d==0)return evaluate(engine);

    var moves=engine.generateLegalMoves(white);
    if(moves.isEmpty)return evaluate(engine);

    if(white){
      int maxEval=-999999;
      for(var m in moves){
        var clone=engine.cloneEngine();
        clone.makeMove(m);
        int eval=minimax(clone,d-1,false,alpha,beta);
        maxEval=max(maxEval,eval);
        alpha=max(alpha,eval);
        if(beta<=alpha)break;
      }
      return maxEval;
    }else{
      int minEval=999999;
      for(var m in moves){
        var clone=engine.cloneEngine();
        clone.makeMove(m);
        int eval=minimax(clone,d-1,true,alpha,beta);
        minEval=min(minEval,eval);
        beta=min(beta,eval);
        if(beta<=alpha)break;
      }
      return minEval;
    }
  }

  int evaluate(ChessEngine engine){
    int score=0;
    for(var p in engine.board){
      if(p==null)continue;
      int val;
      switch(p.type){
        case PieceType.pawn:val=100;break;
        case PieceType.knight:
        case PieceType.bishop:val=300;break;
        case PieceType.rook:val=500;break;
        case PieceType.queen:val=900;break;
        case PieceType.king:val=10000;break;
      }
      score+=p.white?val:-val;
    }
    return score;
  }
}

/* =======================
        UI
======================= */

class ChessScreen extends StatefulWidget {
  const ChessScreen({super.key});
  @override
  State<ChessScreen> createState()=>_ChessScreenState();
}

class _ChessScreenState extends State<ChessScreen>{
  final engine=ChessEngine();
  final ai=ChessAI();
  int? selected;

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar:AppBar(title:Text(engine.whiteTurn?"Blanc":"Noir")),
      body:AspectRatio(
        aspectRatio:1,
        child:GridView.builder(
          itemCount:64,
          gridDelegate:
          const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:8),
          itemBuilder:(c,i){
            final piece=engine.board[i];
            return GestureDetector(
              onTap:()async{
                if(selected==null){
                  if(piece!=null&&piece.white==engine.whiteTurn){
                    selected=i;
                  }
                }else{
                  engine.makeMove(Move(selected!,i));
                  selected=null;

                  if(!engine.whiteTurn){
                    await Future.delayed(const Duration(milliseconds:300));
                    var best=ai.findBestMove(engine,false);
                    if(best!=null){
                      engine.makeMove(best);
                    }
                  }
                }
                setState((){});
              },
              child:Container(
                color:(i~/8+i%8)%2==0?
                Colors.brown[200]:Colors.brown[700],
                child:Center(
                  child:Text(
                    piece?.symbol??"",
                    style:const TextStyle(fontSize:32),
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