package compliation_experiment4
import std.fs.*
import std.collection.*

func printToken(tokenType : TokenType, tokenString : String) {
  print("line: ${lineno} ")
  match(tokenType) {
    case IF | THEN | ELSE | END | REPEAT | UNTIL | READ | WRITE =>
      println("reserved word: ${tokenString}")
    case ID =>
      println("ID: name = ${tokenString}")
    case NUM =>
      println("NUM: value = ${tokenString}")
    case ERROR =>
      println("ERROR: ${tokenString}")
    case ASSIGN | LT | EQ | LPAREN | RPAREN | SEMI | PLUS | MINUS | TIMES | OVER =>
      println("special word: ${tokenString}")
    case ENDFILE =>
      println("ENDFILE EOF")
    case NULL =>
      println("NULL")
  }
}

func printTokenToFile(tokenType : TokenType, tokenString : String) {
  match(tokenType) {
    case IF | THEN | ELSE | END | REPEAT | UNTIL | READ | WRITE =>
      File.writeTo(tokensSavePath, "reserved word: ${tokenString}\n".toArray(), openOption: OpenOption.Append)
    case ID =>
      File.writeTo(tokensSavePath, "ID: name = ${tokenString}\n".toArray(), openOption: OpenOption.Append)
    case NUM =>
      File.writeTo(tokensSavePath, "NUM: value = ${tokenString}\n".toArray(), openOption: OpenOption.Append)
    case ERROR =>
      File.writeTo(tokensSavePath, "ERROR: ${tokenString}\n".toArray(), openOption: OpenOption.Append)
    case ASSIGN | LT | EQ | LPAREN | RPAREN | SEMI | PLUS | MINUS | TIMES | OVER =>
      File.writeTo(tokensSavePath, "special word: ${tokenString}\n".toArray(), openOption: OpenOption.Append)
    case ENDFILE =>
      File.writeTo(tokensSavePath, "ENDFILE EOF\n".toArray(), openOption: OpenOption.Append)
    case NULL =>
      File.writeTo(tokensSavePath, "NULL: ${tokenString}\n".toArray(), openOption: OpenOption.Append)
  }
}

func newStmtNode(kind : StmtKind) : treeNode {
  // var child = ArrayList<treeNode>(MAXCHILDREN)
  var t = treeNode(nodeKind : NodeKind.StmtK, stmt : kind, lineno : lineno)
  return t
}

func newExpNode(kind : ExpKind) : treeNode {
  // var child = ArrayList<treeNode>(MAXCHILDREN)
  var t = treeNode(nodeKind : NodeKind.ExpK, exp : kind, lineno : lineno, expType : ExpType.Void)
  return t
}

func stringToInt(s : String) : Int {
  if(s == "") {
    return 0
  }
  var i = 0
  var n = 0
  var length = s.size
  for(i in 0..length) {
    n = n * 10 + Int64(s[i]) - 48
  }
  return n
}

var indentno = 0

func indent() {
  indentno += 2
}

func dedent() {
  indentno -= 2
}

func printSpaces() {
  var i = 0
  for(i in 0..indentno) {
    print(" ")
  }
}

func printTree(tree : treeNode) : Unit {
  var t = tree
  var i : Int64
  indent()
  while(true) {
    printSpaces()
    if(t.nodeKind.getNodeKindName() == "StmtK") {
      match (t.stmt) {
        case IfK => 
          println("If")
        case RepeatK => 
          println("Repeat")
        case AssignK => 
          println("Assign to: ${t.name}")
        case ReadK => 
          println("Read: ${t.name}")
        case WriteK => 
          println("Write")
        case _ =>
          println("Unknown ExpNode kind")

      }
    } else if (t.nodeKind.getNodeKindName() == "ExpK") {
      match (t.exp) {
        case OpK =>
          println("Op: ");
          // printToken(t.op,"\0");
        case ConstK =>
          println("Const: ${t.val}");  
        case IdK =>
          println("Id: ${t.name}");    
        case _ =>
          println("Unknown ExpNode kind");  
      }
    } else {
      println("Unknown node kind")
    }
    // println("childSize: ${t.child.size}")
    for(i in 0..t.child.size) {
      printTree(t.child[i])
    }
    if(t.sibling.isNone()) {
      // println("sibling: None")
      break
    }
    // 正确示例：使用箭头函数语法创建一个返回treeNodeNull的函数
    t = t.sibling.getOrDefault({ => treeNodeNull})
  }
  dedent
}