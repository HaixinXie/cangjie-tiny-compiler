package compliation_experiment2
import std.collection.*

// 产生式表
var productionList = ArrayList<Production>()

// productionId
var productionId = 0

// // recordFirst表
// var recordFirst = ArrayList<recordFirstCell>()

// class recordFirstCell {
//   var symbol: TerminalSymbol       // 头部文法符
//   var dependent: NonTerminalSymbol // 被依赖的非终结符
//   var firstSet: TerminalSymbol   // 包含的终结符

//   init(symbol: TerminalSymbol, dependent: NonTerminalSymbol) {
//     this.symbol = symbol
//     this.dependent = dependent
//   }
// }

class Production {
    var productionId: Int64
    var bodySize: Int64
    var pBodySymbolTable: ArrayList<GrammarSymbol>
    var pFirstSet: HashSet<TerminalSymbol>

    init(productionId: Int64, bodysize: Int64, pBodySymbolTable: ArrayList<GrammarSymbol>) {
      this.productionId = productionId
      this.bodySize = bodysize
      this.pBodySymbolTable = pBodySymbolTable
      this.pFirstSet = HashSet<TerminalSymbol>()
    }

    init(productionId: Int64, bodysize: Int64, pBodySymbolTable: ArrayList<GrammarSymbol>, pFirstSet: HashSet<TerminalSymbol>) {
      this.productionId = productionId
      this.bodySize = bodysize
      this.pBodySymbolTable = pBodySymbolTable
      this.pFirstSet = pFirstSet
    }
}

// 获取productionId的函数
func getProductionId(): Int64{
  productionId++
  return productionId
}

// 检查是否有左递归
func isLeftRecursion(production: Production): Bool{
  if(production.pBodySymbolTable[0] == production.pBodySymbolTable[1]){
    return true
  }
  return false
}

// 消除左递归
func eliminateLeftRecursion(grammarSymbol: GrammarSymbol): Unit{
  let new_grammarSymbol_name = grammarSymbol.name + "'"
  var new_grammarSymbol = GrammarSymbol(new_grammarSymbol_name, SymbolType.NONTERMINAL)
  pGrammarSymbolTable.append(new_grammarSymbol)
  var includeLeftRecursion = ArrayList<Production>()
  var noIncludeLeftRecursion = ArrayList<Production>()
  for(i in productionList){
    if(i.pBodySymbolTable[0] == grammarSymbol){
      if(isLeftRecursion(i)){
        // 包含左递归
        i.pBodySymbolTable[0] = new_grammarSymbol
        i.pBodySymbolTable.remove(1)
        i.pBodySymbolTable.append(new_grammarSymbol)
      }else{
        // 不包含左递归的情况
        i.pBodySymbolTable.append(new_grammarSymbol)
        i.bodySize++
      }
    }
  }
  var pBodySymbolTable_null = ArrayList<GrammarSymbol>()
  pBodySymbolTable_null.append(new_grammarSymbol)
  pBodySymbolTable_null.append(grammarySymbolNull)
  productionList.append(Production(getProductionId(), 1, pBodySymbolTable_null))
}

// 产生式的firstSet是否有交集
func isIntersection(production1: Production, production2: Production): Bool{
  for(i in production1.pFirstSet){
    for(j in production2.pFirstSet){
      if(i == j){
        return true
      }
    }
  }
  return false
}

// 非终结符对应的产生式是否存在左公因式
func isLeftCommonFactor(nonTerminalSymbol: NonTerminalSymbol): Bool{
  let nonTerminalSymbol_production_length = nonTerminalSymbol.pProductionTable.size
  for(i in 0..nonTerminalSymbol_production_length){
    for(j in 0..nonTerminalSymbol_production_length){
      if(i == j){
        continue
      }else{
        if(isIntersection(nonTerminalSymbol.pProductionTable[i], nonTerminalSymbol.pProductionTable[j])){
          return true
        }
      }
    }
  }
  return true
}

// 左公因子的提取