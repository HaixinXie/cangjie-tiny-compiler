package compliation_experiment2
import std.collection.*

// 产生式
var productionListFirstVisited = ArrayList<Bool>()

// 产生式的FIRST函数求解
func firstOfProduction(production: Production): HashSet<TerminalSymbol> {
  // productionListFirstVisited[production.productionId-1] = true
  var firstSet = production.pFirstSet
  var index = 1
  var symbol = production.pBodySymbolTable[index]
  if (symbol.symbolType.isTERMINAL()) {
    if (let Some(terminalSymbol) <- (symbol as TerminalSymbol)){
      firstSet.put(terminalSymbol)
      return firstSet
    }
  } 
  else if (symbol.symbolType.isNONTERMINAL()) {
    // if(symbol == production.pBodySymbolTable[0]) {
    //   return firstSet
    // }
    var nullStand = true
    while(nullStand && index < production.bodySize){
      // 将文法符强转为NonTerminalSymbol
      if(let Some(nonTerminalSymbol) <- symbol as NonTerminalSymbol){
        for(item in nonTerminalSymbol.pProductionTable){
          if(symbol == item.pBodySymbolTable[1] || production.productionId == item.productionId) {
            continue
            }
          var tempFirst: HashSet<TerminalSymbol> = firstOfProduction(item)
          if(tempFirst.contains(epsilon)){
            index++;
            tempFirst.remove(epsilon)
          }else{
            nullStand = false
          }
          firstSet.putAll(tempFirst)
        }
      }
    }
    if (nullStand && index == production.bodySize) {
      firstSet.put(epsilon)
    }
  }
  return firstSet
}

// 非终结符的FIRST函数求解
func firstOfNonTerminalSymbol(nonTerminalSymbol: NonTerminalSymbol): Unit {
  var firstSet = nonTerminalSymbol.pFirstSet
  for(item in nonTerminalSymbol.pProductionTable){
    firstSet.putAll(item.pFirstSet)
  }
}



// 非终结符的FOLLOW函数求解
func followOfNonTerminalSymbol(nonTerminal: NonTerminalSymbol): Unit {
  // 如果是非终结符是开始符号，将 $ 加入其 FOLLOW 集合
  if (nonTerminal == RootSymbol) {
    nonTerminal.pFollowSet.put(endTerminalSymbol)
  }
  // 遍历所有产生式
  for (prod in productionList) {
    for (i in 1..prod.pBodySymbolTable.size) {
      var symbol = prod.pBodySymbolTable[i]
      if (symbol.symbolType.isNONTERMINAL() && symbol == nonTerminal) {
        if (i < prod.pBodySymbolTable.size - 1) {
          var nextSymbol = prod.pBodySymbolTable[i + 1]
          if (nextSymbol.symbolType.isTERMINAL()) {
            if (let Some(terminalSymbol) <- (nextSymbol as TerminalSymbol)){
              nonTerminal.pFollowSet.put(terminalSymbol)
            }
          } else if (nextSymbol.symbolType.isNONTERMINAL()) {
            if (let Some(nonTerminalSymbol) <- (nextSymbol as NonTerminalSymbol)){
              nonTerminal.pFollowSet.putAll(nonTerminalSymbol.pFirstSet)
              if (nonTerminalSymbol.pFirstSet.contains(epsilon)) {
                nonTerminal.pDependentSetInfollow.put(nonTerminalSymbol)
                nonTerminal.pFollowSet.remove(epsilon)
              }
            }
          }
        } else {
          if(let Some(leftNonTerminal) <- (prod.pBodySymbolTable[0] as NonTerminalSymbol)){
            if (leftNonTerminal != nonTerminal) {
                nonTerminal.pDependentSetInfollow.put(leftNonTerminal)
            }
          }
        }
      }
    }
  }
}

// 处理依赖集合
func handleDependencyCollections(): Unit {
  var changed = true
    while (changed) {
      changed = false
      for (nonTerminal in nonTerminalSymbolList) {
          let oldFollowSize = nonTerminal.pFollowSet.size
          for (dependent in nonTerminal.pDependentSetInfollow) {
              nonTerminal.pFollowSet.putAll(dependent.pFollowSet)
          }
          if (nonTerminal.pFollowSet.size != oldFollowSize) {
              changed = true
          }
      }
    }
}