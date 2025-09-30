package compliation_experiment2
import std.collection.*
import std.fs.*
import std.io.SeekPosition

// program->stmt_seq
// stmt_seq->stmt_seq;stmt
// stmt_seq->stmt
// stmt->if_stmt
// stmt->repeat_stmt
// stmt->assign_stmt
// stmt->read_stmt
// stmt->write_stmt
// stmt->error
// if_stmt->IF exp THEN stmt_seq END
// if_stmt->IF exp THEN stmt_seq ELSE stmt_seq END
// repeat_stmt->REPEAT stmt_seq UNTIL exp
// assign_stmt->ID:=exp
// read_stmt->READ ID
// write_stmt->WRITE exp
// exp->simple_exp<simple_exp
// exp->simple_exp=simple_exp
// simple_exp->simple_exp+term
// simple_exp->simple_exp-term
// term->term*factor
// term->term/factor
// factor->(exp)
// factor->NUM
// factor->ID
// factor->error

// Tiny语言文法测试
// 初始化
func TinyInit() {
  // 初始化非终结符
  var RootSymbol =  NonTerminalSymbol("program", 1);
  var stmt_seq =  NonTerminalSymbol("stmt_seq", 2);
  var stmt =  NonTerminalSymbol("stmt", 6);
  var if_stmt =  NonTerminalSymbol("if_stmt", 2);
  var repeat_stmt =  NonTerminalSymbol("repeat_stmt", 1);
  var assign_stmt =  NonTerminalSymbol("assign_stmt", 1);
  var read_stmt =  NonTerminalSymbol("read_stmt", 1);
  var write_stmt =  NonTerminalSymbol("write_stmt", 1);
  var exp =  NonTerminalSymbol("exp", 2);
  var simple_exp =  NonTerminalSymbol("simple_exp", 2);
  var term =  NonTerminalSymbol("term", 2);
  var factor =  NonTerminalSymbol("factor", 4);

  // 将所有非终结符放入一个nonTerminalSymbolList中
  nonTerminalSymbolList.appendAll([RootSymbol, stmt_seq, stmt, if_stmt, repeat_stmt, assign_stmt, read_stmt, write_stmt, exp, simple_exp, term, factor])

  // 初始化特殊符号终结符
  var plusSymbol = TerminalSymbol("+", LexemeCategory.SPECIAL_SYMBOL);
  var multiplySymbol = TerminalSymbol("*", LexemeCategory.SPECIAL_SYMBOL);
  var leftParenSymbol = TerminalSymbol("(", LexemeCategory.SPECIAL_SYMBOL);
  var rightParenSymbol = TerminalSymbol(")", LexemeCategory.SPECIAL_SYMBOL);
  var idSymbol = TerminalSymbol("id", LexemeCategory.IDENTIFIER);
  var minusSymbol = TerminalSymbol("-", LexemeCategory.SPECIAL_SYMBOL);
  var divideSymbol = TerminalSymbol("/", LexemeCategory.SPECIAL_SYMBOL);

  // 初始化保留字终结符
  var ifSymbol = TerminalSymbol("if", LexemeCategory.RESERVED_WORD);
  var thenSymbol = TerminalSymbol("then", LexemeCategory.RESERVED_WORD);
  var elseSymbol = TerminalSymbol("else", LexemeCategory.RESERVED_WORD);
  var endSymbol = TerminalSymbol("end", LexemeCategory.RESERVED_WORD);
  var repeatSymbol = TerminalSymbol("repeat", LexemeCategory.RESERVED_WORD);
  var untilSymbol = TerminalSymbol("until", LexemeCategory.RESERVED_WORD);
  var readSymbol = TerminalSymbol("read", LexemeCategory.RESERVED_WORD);
  var writeSymbol = TerminalSymbol("write", LexemeCategory.RESERVED_WORD);

  // 初始化其他可能的终结符
  var semicolonSymbol = TerminalSymbol(";", LexemeCategory.SPECIAL_SYMBOL);
  var colonEqualSymbol = TerminalSymbol(":=", LexemeCategory.SPECIAL_SYMBOL);
  var lessThanSymbol = TerminalSymbol("<", LexemeCategory.SPECIAL_SYMBOL);
  var equalSymbol = TerminalSymbol("=", LexemeCategory.SPECIAL_SYMBOL);
  var numberSymbol = TerminalSymbol("NUM", LexemeCategory.NUMBER);

  // 初始化 error 终结符
  var errorSymbol = TerminalSymbol("error", LexemeCategory.ERROR);

  // 将所有文法符号放入pGrammarSymbolTable中
  pGrammarSymbolTable.appendAll([RootSymbol, stmt_seq, stmt, if_stmt, repeat_stmt, assign_stmt, read_stmt, write_stmt, exp, simple_exp, term, factor,plusSymbol,multiplySymbol,leftParenSymbol,rightParenSymbol,idSymbol,ifSymbol,thenSymbol,elseSymbol,endSymbol,repeatSymbol,untilSymbol,readSymbol,writeSymbol,semicolonSymbol,colonEqualSymbol,lessThanSymbol,equalSymbol,numberSymbol])

  // 产生式 1: program -> stmt_seq
  var production1 = Production(1, 2, ArrayList<GrammarSymbol>([RootSymbol, stmt_seq]));

  // 产生式 2: stmt_seq -> stmt_seq;stmt
  var production2 = Production(2, 4, ArrayList<GrammarSymbol>([stmt_seq, stmt_seq, semicolonSymbol, stmt]));

  // 产生式 3: stmt_seq -> stmt
  var production3 = Production(3, 2, ArrayList<GrammarSymbol>([stmt_seq, stmt]));

  // 产生式 4: stmt -> if_stmt
  var production4 = Production(4, 2, ArrayList<GrammarSymbol>([stmt, if_stmt]));

  // 产生式 5: stmt -> repeat_stmt
  var production5 = Production(5, 2, ArrayList<GrammarSymbol>([stmt, repeat_stmt]));

  // 产生式 6: stmt -> assign_stmt
  var production6 = Production(6, 2, ArrayList<GrammarSymbol>([stmt, assign_stmt]));

  // 产生式 7: stmt -> read_stmt
  var production7 = Production(7, 2, ArrayList<GrammarSymbol>([stmt, read_stmt]));

  // 产生式 8: stmt -> write_stmt
  var production8 = Production(8, 2, ArrayList<GrammarSymbol>([stmt, write_stmt]));

  // 产生式 9: stmt -> error
  var production9 = Production(9, 2, ArrayList<GrammarSymbol>([stmt, errorSymbol]));

  // 产生式 10: if_stmt -> IF exp THEN stmt_seq END
  var production10 = Production(10, 6, ArrayList<GrammarSymbol>([if_stmt, ifSymbol, exp, thenSymbol, stmt_seq, endSymbol]));

  // 产生式 11: if_stmt -> IF exp THEN stmt_seq ELSE stmt_seq END
  var production11 = Production(11, 8, ArrayList<GrammarSymbol>([if_stmt, ifSymbol, exp, thenSymbol, stmt_seq, elseSymbol, stmt_seq, endSymbol]));

  // 产生式 12: repeat_stmt -> REPEAT stmt_seq UNTIL exp
  var production12 = Production(12, 5, ArrayList<GrammarSymbol>([repeat_stmt, repeatSymbol, stmt_seq, untilSymbol, exp]));

  // 产生式 13: assign_stmt -> ID:=exp
  var production13 = Production(13, 4, ArrayList<GrammarSymbol>([assign_stmt, idSymbol, colonEqualSymbol, exp]));

  // 产生式 14: read_stmt -> READ ID
  var production14 = Production(14, 3, ArrayList<GrammarSymbol>([read_stmt, readSymbol, idSymbol]));

  // 产生式 15: write_stmt -> WRITE exp
  var production15 = Production(15, 3, ArrayList<GrammarSymbol>([write_stmt, writeSymbol, exp]));

  // 产生式 16: exp -> simple_exp<simple_exp
  var production16 = Production(16, 4, ArrayList<GrammarSymbol>([exp, simple_exp, lessThanSymbol, simple_exp]));

  // 产生式 17: exp -> simple_exp=simple_exp
  var production17 = Production(17, 4, ArrayList<GrammarSymbol>([exp, simple_exp, equalSymbol, simple_exp]));

  // 产生式 18: simple_exp -> simple_exp+term
  var production18 = Production(18, 4, ArrayList<GrammarSymbol>([simple_exp, simple_exp, plusSymbol, term]));

  // 产生式 19: simple_exp -> simple_exp - term
  var production19 = Production(19, 4, ArrayList<GrammarSymbol>([simple_exp, simple_exp, minusSymbol, term]));

  // 产生式 20: term -> term*factor
  var production20 = Production(20, 4, ArrayList<GrammarSymbol>([term, term, multiplySymbol, factor]));

  // 产生式 21: term -> term/factor
  var production21 = Production(21, 4, ArrayList<GrammarSymbol>([term, term, divideSymbol, factor]));

  // 产生式 22: factor -> (exp)
  var production22 = Production(22, 4, ArrayList<GrammarSymbol>([factor, leftParenSymbol, exp, rightParenSymbol]));

  // 产生式 23: factor -> NUM
  var production23 = Production(23, 2, ArrayList<GrammarSymbol>([factor, numberSymbol]));

  // 产生式 24: factor -> ID
  var production24 = Production(24, 2, ArrayList<GrammarSymbol>([factor, idSymbol]));

  // 产生式 25: factor -> error
  var production25 = Production(25, 2, ArrayList<GrammarSymbol>([factor, errorSymbol]));

  // 将所有产生式放入一个productionList中
  productionList.appendAll([production1, production2, production3, production4, production5,
    production6, production7, production8, production9, production10,
    production11, production12, production13, production14, production15,
    production16, production17, production18, production19, production20,
    production21, production22, production23, production24, production25])

    RootSymbol.pProductionTable.append(production1);
    stmt_seq.pProductionTable.append(production2);
    stmt_seq.pProductionTable.append(production3);
    stmt.pProductionTable.append(production4);
    stmt.pProductionTable.append(production5);
    stmt.pProductionTable.append(production6);
    stmt.pProductionTable.append(production7);
    stmt.pProductionTable.append(production8);
    stmt.pProductionTable.append(production9);
    if_stmt.pProductionTable.append(production10);
    if_stmt.pProductionTable.append(production11);
    repeat_stmt.pProductionTable.append(production12);
    assign_stmt.pProductionTable.append(production13);
    read_stmt.pProductionTable.append(production14);
    write_stmt.pProductionTable.append(production15);
    exp.pProductionTable.append(production16);
    exp.pProductionTable.append(production17);
    simple_exp.pProductionTable.append(production18);
    simple_exp.pProductionTable.append(production19);
    term.pProductionTable.append(production20);
    term.pProductionTable.append(production21);
    factor.pProductionTable.append(production22);
    factor.pProductionTable.append(production23);
    factor.pProductionTable.append(production24);
    factor.pProductionTable.append(production25);

    firstOfProduction(production1)
    firstOfProduction(production16)
    firstOfProduction(production20)
    firstOfProduction(production22)
    firstOfProduction(production23)
    firstOfProduction(production24)
    firstOfProduction(production25)

    // 求所有的非终结符的FIRST集合
    for (nonTerminalSymbol in nonTerminalSymbolList) {
      firstOfNonTerminalSymbol(nonTerminalSymbol)
    }

    // 求所有的非终结符的FOLLOW集合
    for (nonTerminalSymbol in nonTerminalSymbolList) {
      followOfNonTerminalSymbol(nonTerminalSymbol)
    }

    // 处理依赖集合
    handleDependencyCollections()
    
}

func TinyFirst(){
  TinyInit()
  // 打印所有产生式的FIRST集合
  for (production in productionList) {
    print("production: ${production.pBodySymbolTable[0].name} -> ")
    for(i in 1..production.bodySize){
      print(production.pBodySymbolTable[i].name + " ")
    }
    print("   FIRST: {")
    var count = 0
    var firstLength = production.pFirstSet.size
    for (symbol in production.pFirstSet) {
      count++
      if(count == firstLength){
        print(symbol.name)
      }else{
        print(symbol.name + ", ")
      }
    }
    print("}")
    println()
  }

  // 打印所有非终结符的FIRST集合
  for (nonTerminalSymbol in nonTerminalSymbolList) {
    print("${nonTerminalSymbol.name}   FIRST: {")
    var count = 0
    var firstLength = nonTerminalSymbol.pFirstSet.size
    for (symbol in nonTerminalSymbol.pFirstSet) {
      count++
      if(count == firstLength){
        print(symbol.name)
      }else{
       print(symbol.name + ", ")
      }
    }
    print("}")
    println()
  }
}

func TinyFollow(){
  TinyInit()
  // 打印所有非终结符的FOLLOW集合
  for (nonTerminalSymbol in nonTerminalSymbolList) {
    print("${nonTerminalSymbol.name}   FOLLOW: {")
    var count = 0
    var firstLength = nonTerminalSymbol.pFollowSet.size
    for (symbol in nonTerminalSymbol.pFollowSet) {
      count++
      if(count == firstLength){
        print(symbol.name)
      }else{
       print(symbol.name + ", ")
      }
    }
    print("}")
    println()
  }
}

func TinyTest(){
  TinyInit()
  // 新建起始项目与项集
  var startItem = LR0Item(RootSymbol, productionList[0], 1, ItemCategory.CORE)

  var startItemSet = ItemSet(0, ArrayList<LR0Item>([startItem]))

  // 求解文法的LR0型DFA
  var lr0DFA = getLR0_DFA(startItemSet)

  // 生成语法分析表
  generateLRSyntaxAnalysisTable(lr0DFA)

  let filePath: Path = Path("./TinyLR0File.txt")
  // 打印DFA
  printDFAToFile(lr0DFA, filePath)
}