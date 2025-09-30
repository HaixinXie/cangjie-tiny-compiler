package compliation_experiment2
import std.collection.*

// 初始化
func ArithmeticOperationsInit(){
  RootSymbol = NonTerminalSymbol("S", 1)
  var E = NonTerminalSymbol("E", 2)
  var T = NonTerminalSymbol("T", 2)
  var F = NonTerminalSymbol("F", 2)

  // 将所有非终结符放入一个nonTerminalSymbolList中
  nonTerminalSymbolList.appendAll([RootSymbol, E, T, F])

  var symbol1 = TerminalSymbol("+", LexemeCategory.NULL)
  var symbol2 = TerminalSymbol("*", LexemeCategory.NULL)
  var symbol3 = TerminalSymbol("(", LexemeCategory.NULL)
  var symbol4 = TerminalSymbol(")", LexemeCategory.NULL)
  var symbol5 = TerminalSymbol("id", LexemeCategory.NULL)

  // 将所有文法符号放入pGrammarSymbolTable中
  pGrammarSymbolTable.appendAll([RootSymbol, E, T, F, symbol1, symbol2, symbol3, symbol4, symbol5])

  var production1 =  Production(1, 2, ArrayList<GrammarSymbol>([RootSymbol, E])) 
  var production2 =  Production(2, 4, ArrayList<GrammarSymbol>([E, E, symbol1, T]))
  var production3 =  Production(3, 2, ArrayList<GrammarSymbol>([E, T]))
  var production4 =  Production(4, 4, ArrayList<GrammarSymbol>([T, T, symbol2, F]))
  var production5 =  Production(5, 2, ArrayList<GrammarSymbol>([T, F]))
  var production6 =  Production(6, 4, ArrayList<GrammarSymbol>([F, symbol3, E, symbol4]))
  var production7 =  Production(7, 2, ArrayList<GrammarSymbol>([F, symbol5]))

  // 将所有产生式放入一个productionList中
  productionList.appendAll([production1, production2, production3, production4, production5, production6, production7])

  RootSymbol.pProductionTable.append(production1)
  E.pProductionTable.append(production2)
  E.pProductionTable.append(production3)
  T.pProductionTable.append(production4)
  T.pProductionTable.append(production5)
  F.pProductionTable.append(production6)
  F.pProductionTable.append(production7)

  let length = productionList.size
  for(i in 0..length){
    productionListFirstVisited.append(false)
  }
  for(i in 0..length){
    if(!productionListFirstVisited[i]){
      firstOfProduction(productionList[i])
    }
  }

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

// FIRST test函数
func FIRST_test() {
  ArithmeticOperationsInit()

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

// FOLLOW_test函数
func FOLLOW_test() {
  ArithmeticOperationsInit()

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