package compliation_experiment4
import std.collection.*


var token = TokenType.ERROR

func syntaxError(message : String) {
  println("Syntax error at line ${lineno} : ${message}")
  Error = TRUE;
}

func matchToken(expected : TokenType) {
  if(token.getTokenType() == expected.getTokenType()) {
    token = getToken()
  } else {
    syntaxError("Expected $expected")
    printToken(token,tokenString);
  }
}

func stmt_sequence() : treeNode {
  var t : treeNode = statement()
  var p : treeNode = t
  while(token.getTokenType() != "ENDFILE" && token.getTokenType() != "END" && token.getTokenType() != "ELSE" && token.getTokenType() != "UNTIL") {
    matchToken(TokenType.SEMI)
    var q = statement()
    if(q.name != "NULL") {
      if(t.name == "NULL") {
        p = q
        t = q
      } else {
        p.sibling = q
        p = q
      }
    }
  }
  return t
}

func statement() :  treeNode {
  match (token) {
    case IF =>
      var t = if_stmt()
      return t
    case REPEAT =>
      var t = repeat_stmt()
      return t
    case ID =>
      var t = assign_stmt()
      return t
    case READ =>
      var t = read_stmt()
      return t
    case WRITE =>
      var t = write_stmt()
      return t
    case _ =>
      syntaxError("Expected statement")
      printToken(token,tokenString)
      token = getToken()
      return treeNodeNull
  }
}

func if_stmt() : treeNode {
  var t = newStmtNode(StmtKind.IfK)
  matchToken(TokenType.IF)
  t.child.append(exp())
  matchToken(TokenType.THEN)
  t.child.append(stmt_sequence())
  if(token.getTokenType() == "ELSE") {
    matchToken(TokenType.ELSE)
    t.child.append(stmt_sequence())
  }
  return t
}

func repeat_stmt() : treeNode {
  var t = newStmtNode(StmtKind.RepeatK)
  matchToken(TokenType.REPEAT)
  t.child.append(stmt_sequence())
  matchToken(TokenType.UNTIL)
  t.child.append(exp())
  return t
}

func assign_stmt() : treeNode {
  var t = newStmtNode(StmtKind.AssignK)
  if(token.getTokenType() == "ID") {
    t.name = tokenString
  }
  matchToken(TokenType.ID)
  matchToken(TokenType.ASSIGN)
  t.child.append(exp())
  return t
}

func read_stmt() : treeNode { 
  var t = newStmtNode(StmtKind.ReadK)
  matchToken(TokenType.READ)
  if(token.getTokenType() == "ID") {
    t.name = tokenString
  }
  matchToken(TokenType.ID)
  return t
}

func write_stmt() : treeNode { 
  var t = newStmtNode(StmtKind.WriteK)
  matchToken(TokenType.WRITE)
  t.child.append(exp())
  return t
}


func exp() : treeNode { 
  var t = simple_exp()
  if(token.getTokenType() == "LT" || token.getTokenType() == "EQ") {
    var p = newExpNode(ExpKind.OpK)
    p.child.append(t)
    p.op = token
    t = p
    matchToken(token)
    t.child.append(simple_exp())
  }
  return t
}

func simple_exp() : treeNode {
  var t = term()
  while(token.getTokenType() == "PLUS" || token.getTokenType() == "MINUS") {
    var p = newExpNode(ExpKind.OpK)
    p.child.append(t)
    p.op = token
    t = p
    matchToken(token)
    t.child.append(term())
  }
  return t
}

func term() : treeNode {
  var t = factor()
  while(token.getTokenType() == "TIMES" || token.getTokenType() == "OVER") {
    var p = newExpNode(ExpKind.OpK)
    p.child.append(t)
    p.op = token
    t = p
    matchToken(token)
    p.child.append(factor())
  }
  return t
}

func factor() : treeNode{
  match (token) {
    case NUM => 
      var t = newExpNode(ExpKind.ConstK)
      if(token.getTokenType() == "NUM") {
        t.val = stringToInt(tokenString)
      }
      matchToken(TokenType.NUM)
      return t
    case ID =>
      var t = newExpNode(ExpKind.IdK)
      if(token.getTokenType() == "ID") {
        t.name = tokenString
      }
      matchToken(TokenType.ID)
      return t
    case LPAREN =>
      matchToken(TokenType.LPAREN)
      var t = exp()
      matchToken(TokenType.RPAREN)
      return t
    case _ => 
      syntaxError("unexpected token -> ");
      printToken(token,tokenString);
      token = getToken();
      return treeNodeNull
  }
}

func parse() : treeNode {
  token = getToken()
  var t = stmt_sequence()
  if(token.getTokenType() == "ENDFILE") {
    syntaxError("Code ends before file");
  }
  return t
}