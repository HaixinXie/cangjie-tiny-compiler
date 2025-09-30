package compliation_experiment2
import std.collection.*
import std.fs.*
import std.io.SeekPosition

func regularTest() {
  // 初始化非终结符
  var RootSymbol =  NonTerminalSymbol("RootSymbol", 1);
  var S =  NonTerminalSymbol("S", 3);
  var E =  NonTerminalSymbol("E", 11);

  // 将所有非终结符放入一个nonTerminalSymbolList中
  nonTerminalSymbolList.appendAll([RootSymbol,S,E])

  //初始化终结符
  var leftParenSymbol = TerminalSymbol("(", LexemeCategory.NULL);
  var rightParenSymbol = TerminalSymbol(")", LexemeCategory.NULL);
  var orSymbol = TerminalSymbol("|", LexemeCategory.NULL);
  var tildeSymbol = TerminalSymbol("~", LexemeCategory.NULL);
  var minusSymbol = TerminalSymbol("-", LexemeCategory.NULL);
  var plusSymbol = TerminalSymbol("+", LexemeCategory.NULL);
  var connectSymbol = TerminalSymbol("·", LexemeCategory.NULL);
  var multiplySymbol = TerminalSymbol("*", LexemeCategory.NULL);
  var questionSymbol = TerminalSymbol("?", LexemeCategory.NULL);
  var crlfSymbol = TerminalSymbol("\r\n", LexemeCategory.NULL);
  var atSymbol = TerminalSymbol("@", LexemeCategory.NULL);
  var arrowSymbol = TerminalSymbol("→", LexemeCategory.NULL);
  var idSymbol = TerminalSymbol("id", LexemeCategory.IDENTIFIER);
  var ccSymbol = TerminalSymbol("cc", LexemeCategory.NULL);

  // 将所有文法符号放入pGrammarSymbolTable中
  pGrammarSymbolTable.appendAll([leftParenSymbol,rightParenSymbol,orSymbol,tildeSymbol,minusSymbol,plusSymbol,connectSymbol,multiplySymbol,questionSymbol,crlfSymbol,atSymbol,arrowSymbol,idSymbol,ccSymbol])

  // 产生式
  var production1 = Production(1, 2, ArrayList<GrammarSymbol>([RootSymbol,S]))
  var production2 = Production(2, 3, ArrayList<GrammarSymbol>([S,S,S]))
  var production3 = Production(3, 5, ArrayList<GrammarSymbol>([S,idSymbol, arrowSymbol, E, crlfSymbol]))
  var production4 = Production(4, 3, ArrayList<GrammarSymbol>([S,atSymbol, S]))
  var production5 = Production(5, 4, ArrayList<GrammarSymbol>([E, E, orSymbol, E]))
  var production6 = Production(6, 4, ArrayList<GrammarSymbol>([E, E, tildeSymbol, E]))
  var production7 = Production(7, 4, ArrayList<GrammarSymbol>([E, E, minusSymbol, E]))
  var production8 = Production(8, 4, ArrayList<GrammarSymbol>([E, E, connectSymbol, E]))
  var production9 = Production(9, 3, ArrayList<GrammarSymbol>([E, E, E]))
  var production10 = Production(10, 3, ArrayList<GrammarSymbol>([E, E, multiplySymbol]))
  var production11 = Production(11, 3, ArrayList<GrammarSymbol>([E, E, plusSymbol]))
  var production12 = Production(12, 3, ArrayList<GrammarSymbol>([E, E, questionSymbol]))
  var production13 = Production(13, 4, ArrayList<GrammarSymbol>([E, leftParenSymbol, E, rightParenSymbol]))
  var production14 = Production(14, 2, ArrayList<GrammarSymbol>([E, idSymbol]))
  var production15 = Production(15, 2, ArrayList<GrammarSymbol>([E, ccSymbol]))

  // 将所有产生式放入一个productionList中
  productionList.appendAll([production1,production2,production3,production4,production5,production6,production7,production8,production9,production10,production11,production12,production13,production14,production15])

  RootSymbol.pProductionTable.append(production1);
  S.pProductionTable.appendAll([production2,production3,production4]);
  E.pProductionTable.appendAll([production5,production6,production7,production8,production9,production10,production11,production12,production13,production14,production15]);

  firstOfProduction(production1)
  firstOfProduction(production5)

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

  // 新建起始项目与项集
  var startItem = LR0Item(RootSymbol, productionList[0], 1, ItemCategory.CORE)

  var startItemSet = ItemSet(0, ArrayList<LR0Item>([startItem]))

  // 求解文法的LR0型DFA
  var lr0DFA = getLR0_DFA(startItemSet)

  // 生成语法分析表
  generateLRSyntaxAnalysisTable(lr0DFA)

  let filePath: Path = Path("./RegularLR0File.txt")
  // 打印DFA
  printDFAToFile(lr0DFA, filePath)
}