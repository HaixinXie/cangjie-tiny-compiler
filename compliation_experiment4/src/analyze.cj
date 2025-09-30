package compliation_experiment4
import std.collection.*

func traverse(t: treeNode, preProc : (treeNode) -> Unit, postProc : (treeNode) -> Unit) : Unit {
  if(t.name != "NULL") {
    preProc(t)
    for(i in 0..t.child.size) {
      traverse(t.child[i], preProc, postProc)
    }
    postProc(t)
    var t_sibling : treeNode = t.sibling.getOrDefault({ => treeNodeNull})
    traverse(t_sibling, preProc, postProc)
  }
}

func nullProc(t : treeNode) : Unit {
  if(t.name == "NULL") {
    return
  } else {
    return
  }
}

func insertNode(t : treeNode) {
  match (t.nodeKind) {
    case StmtK => 
      match (t.stmt) {
        case AssignK | ReadK =>
          st_insert(t.name, t.lineno)
        case _ => ()
      }
    case ExpK => 
      match (t.exp) {
        case IdK =>
          st_insert(t.name, t.lineno)
        case _ => ()
      }
    case _ => ()
  }
}

func buildSymtab(syntaxTree : treeNode) {
  traverse(syntaxTree,insertNode,nullProc)
  if(TraceAnalyze == TRUE) {
    println("Symbol table:")
    println()
    printSymTab()
  }
}

func typeError(t : treeNode, message : String) {
  println("Type error at line ${t.lineno} : ${message}")
}

func checkNode(t : treeNode) {
  match (t.nodeKind) {
    case ExpK =>
      match (t.exp)
      { case OpK =>
          if ((t.child[0].expType.getExpTypeName() != "Integer") ||
              (t.child[1].expType.getExpTypeName() != "Integer")) {
                typeError(t,"Op applied to non-integer")
              }
          if ((t.op.getTokenType() == "EQ") || (t.op.getTokenType() == "LT")) {
            t.expType = Boolean
          }
          else {
            t.expType = Integer
          }
        case ConstK | IdK =>
          t.expType = Integer;
        case _ => ()
      }
    case StmtK =>
      match (t.stmt)
      { case IfK =>
          if (t.child[0].expType.getExpTypeName() == "Integer") {
            typeError(t.child[0],"if test is not Boolean");
          }
        case AssignK =>
          if (t.child[0].expType.getExpTypeName() != "Integer") {
            typeError(t.child[0],"assignment of non-integer value");
          }
               
        case WriteK =>
          if (t.child[0].expType.getExpTypeName() != "Integer") {
            typeError(t.child[0],"write of non-integer value");
          }         
        case RepeatK =>
          if (t.child[1].expType.getExpTypeName() == "Integer") {
            typeError(t.child[1],"repeat test is not Boolean"); 
          } 
        case _ => ()
      }
    case _ => ()
  }
}

func typeCheck(syntaxTree : treeNode) {
  traverse(syntaxTree,nullProc,checkNode)
}

