package compliation_experiment4
import std.collection.*


const TRUE = 1
const FALSE = 0

const MAXCHILDREN = 3

enum  TokenType { 
  /* book-keeping tokens */
  ENDFILE | ERROR |
  /*  保留字 */
  IF | THEN | ELSE | END | REPEAT | UNTIL | READ | WRITE |
  /* multicharacter tokens */
  ID | NUM |
  /* single-character tokens */
   ASSIGN | EQ | LT | PLUS | MINUS | TIMES | OVER | LPAREN | RPAREN | SEMI | NULL

  func getTokenType() : String {
    match (this) {
      case ENDFILE => return "ENDFILE"
      case ERROR => return "ERROR"
      case IF => return "IF"
      case THEN => return "THEN"
      case ELSE => return "ELSE"
      case END => return "END"
      case REPEAT => return "REPEAT"
      case UNTIL => return "UNTIL"
      case READ => return "READ"
      case WRITE => return "WRITE"
      case ID => return "ID"
      case NUM => return "NUM"
      case ASSIGN => return "ASSIGN"
      case EQ => return "EQ"
      case LT => return "LT"
      case PLUS => return "PLUS"
      case MINUS => return "MINUS"
      case TIMES => return "TIMES"
      case OVER => return "OVER"
      case LPAREN => return "LPAREN"
      case RPAREN => return "RPAREN"
      case SEMI => return "SEMI"
      case NULL => return "NULL"
    }
  }
}

enum NodeKind {
  StmtK | ExpK | NULL

  func getNodeKindName(): String {
    match (this) {
      case StmtK => return "StmtK"
      case ExpK => return "ExpK"
      case NULL => return "NULL"
    }
  }
}

enum StmtKind {
  IfK | RepeatK | AssignK | ReadK | WriteK | NULL
}

enum ExpKind {
  OpK | ConstK | IdK | NULL
}

enum ExpType {
  Void | Integer | Boolean | NULL

  func getExpTypeName(): String {
    match (this) {
      case Void => return "Void"
      case Integer => return "Integer"
      case Boolean => return "Boolean"
      case NULL => return "NULL"
    }
  }
}


class treeNode {
  public treeNode(
                var child!: ArrayList<treeNode> = ArrayList<treeNode>(3), 
                var sibling!: ?treeNode = None, 
                var lineno!: Int64 = 0, 
                var nodeKind!: NodeKind = NULL, 
                var stmt!: StmtKind = NULL, 
                var exp!: ExpKind = NULL, 
                var op!: TokenType = NULL, 
                var val!: Int64 = 0, 
                var name!: String = "", 
                var expType!: ExpType = NULL) { }

  public func traverse(): Unit {
        sibling?.traverse()
    }
}

let treeNodeNull = treeNode(name: "NULL")