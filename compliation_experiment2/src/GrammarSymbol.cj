package compliation_experiment2
import std.collection.*

var pGrammarSymbolTable = ArrayList<GrammarSymbol>()
var nonTerminalSymbolList = ArrayList<NonTerminalSymbol>()
var RootSymbol = NonTerminalSymbol("ROOT", 0)
let epsilon = TerminalSymbol("ε", LexemeCategory.NULL)
let endTerminalSymbol = TerminalSymbol("$", LexemeCategory.NULL)
var grammarySymbolNull = GrammarSymbol("NULL", SymbolType.NULL)

enum SymbolType {
  TERMINAL |
  NONTERMINAL |
  NULL

  func isTERMINAL() {
    match(this) {
      case TERMINAL => true
      case _ => false
    }
  }
  func isNONTERMINAL() {
    match(this) {
      case NONTERMINAL => true
      case _ => false
    }
  }
  func isNULL() {
    match(this) {
      case NULL => true
      case _ => false
    }
  }
}

// 文法符
open class GrammarSymbol <: Hashable & Equatable<GrammarSymbol>{
  let name: String
  let symbolType: SymbolType

  public init (name: String, symbolType: SymbolType) {
    this.name = name
    this.symbolType = symbolType
  }

  public func hashCode(): Int64 {
    // 计算哈希值，假设使用字符串的哈希值
    // var temp = 0
    // for (i in 0..this.name.size) {
    //     temp += Int64(UInt32(Rune(this.name[i]))*UInt32(i+1))
    // }
    return name.hashCode()
}

  public operator func ==(right: GrammarSymbol): Bool {
      let a = (this.name == right.name)
      if (a) { return true } else { return false }
  }

  public operator func !=(right: GrammarSymbol): Bool {
      let a = (this.name != right.name)
      if (a) { return true } else { return false }
  }

}

// 终结符
class TerminalSymbol <: GrammarSymbol & Equatable<TerminalSymbol>{
  let category: LexemeCategory
  public init (name: String, category: LexemeCategory) {
    super(name, SymbolType.TERMINAL)
    this.category = category
  }

  public operator func ==(right: TerminalSymbol): Bool {
        let a = (this.name == right.name)
        if (a) { return true } else { return false }
    }

  public operator func !=(right: TerminalSymbol): Bool {
      let a = (this.name != right.name)
      if (a) { return true } else { return false }
  }
}

// 非终结符
class NonTerminalSymbol <: GrammarSymbol & Equatable<NonTerminalSymbol>  {
  var pProductionTable: ArrayList<Production>
  var numOfProductions: Int64
  var pFirstSet: HashSet<TerminalSymbol>
  var pFollowSet: HashSet<TerminalSymbol>
  var pDependentSetInfollow: HashSet<NonTerminalSymbol>

  init (name: String, numOfProductions: Int64) {
    super(name, SymbolType.NONTERMINAL)
    this.pProductionTable = ArrayList<Production>()
    this.numOfProductions = numOfProductions
    this.pFirstSet = HashSet<TerminalSymbol>()
    this.pFollowSet = HashSet<TerminalSymbol>()
    this.pDependentSetInfollow = HashSet<NonTerminalSymbol>()
  }

  public operator func ==(right: NonTerminalSymbol): Bool {
        let a = (this.name == right.name)
        if (a) { return true } else { return false }
    }

  public operator func !=(right: NonTerminalSymbol): Bool {
      let a = (this.name != right.name)
      if (a) { return true } else { return false }
  }
}

