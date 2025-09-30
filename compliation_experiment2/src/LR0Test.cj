package compliation_experiment2
import std.collection.*
import std.fs.*
import std.io.SeekPosition

// 算术运算表达式文法测试
func ArithmeticOperationsLR0Test() {
  ArithmeticOperationsInit()

  // 新建起始项目与项集
  var startItem = LR0Item(RootSymbol, productionList[0], 1, ItemCategory.CORE)

  var startItemSet = ItemSet(0, ArrayList<LR0Item>([startItem]))

  // 求解文法的LR0型DFA
  var lr0DFA = getLR0_DFA(startItemSet)

  // 生成语法分析表
  generateLRSyntaxAnalysisTable(lr0DFA)

  let filePath: Path = Path("./ArithmeticOperationsLR0File.txt")

  // 打印DFA
  printDFAToFile(lr0DFA, filePath)
}