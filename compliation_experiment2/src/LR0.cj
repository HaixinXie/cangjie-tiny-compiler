package compliation_experiment2
import std.collection.*
import std.fs.*
import std.io.SeekPosition

// LR(0)项目类别
enum ItemCategory{
  CORE |      // 核心项目
  NONCORE     // 非核心项目

  public operator func ==(right: ItemCategory): Bool {
    var flag1 = false
    var flag2 = false
    match (this) {
      case CORE => ()
      case NONCORE => flag1 = true
    }
    match (right) {
      case CORE => ()
      case NONCORE => flag2 = true
    }
    return (flag1 == flag2)
  }

  public operator func !=(right: ItemCategory): Bool {
    var flag1 = false
    var flag2 = false
    match (this) {
      case CORE => ()
      case NONCORE => flag1 = true
    }
    match (right) {
      case CORE => ()
      case NONCORE => flag2 = true
    }
    return (flag1 != flag2)
  }
}

// Action的类别
enum ActionCategory{
  s |    // 移进
  r |    // 归约
  a      // 接受
}

// LR(0)项目
class LR0Item <: Hashable & Equatable<LR0Item>{
  let nonTerminalSymbol: NonTerminalSymbol
  let production: Production
  let dotPosition: Int64
  let categoryType: ItemCategory

  init(nonTerminalSymbol: NonTerminalSymbol, production: Production, dotPosition: Int64, categoryType: ItemCategory) {
    this.nonTerminalSymbol = nonTerminalSymbol
    this.production = production
    this.dotPosition = dotPosition
    this.categoryType = categoryType
  }

  public func hashCode(): Int64 {
    // return (production.productionId, dotPosition).hashCode()
    
    return 31*production.productionId + dotPosition
}

  public operator func ==(right: LR0Item): Bool {
    if(right.production.productionId == this.production.productionId && this.dotPosition == right.dotPosition && this.categoryType == right.categoryType){
      return true
    }else{
      return false
    }
  }

  public operator func !=(right: LR0Item): Bool {
    if(right.production.productionId != this.production.productionId || this.dotPosition != right.dotPosition || this.categoryType != right.categoryType){
      return true
    }else{
      return false
    }
  }
}

// LR(0)项集
class ItemSet {
  let stateId: Int64
  var pItemTable: ArrayList<LR0Item>
  let isAcceptState: Bool

  init(stateId: Int64, pItemTable: ArrayList<LR0Item>) {
    this.stateId = stateId
    this.pItemTable = pItemTable
    this.isAcceptState = false
  }

  init(stateId: Int64, pItemTable: ArrayList<LR0Item>, isAcceptState: Bool) {
    this.stateId = stateId
    this.pItemTable = pItemTable
    this.isAcceptState = isAcceptState
  }
}

// LR(0)变迁边
class TransitionEdge {
  let driverSymbol: GrammarSymbol
  let fromItemSet: ItemSet
  let toItemSet: ItemSet

  init(driverSymbol: GrammarSymbol, fromItemSet: ItemSet, toItemSet: ItemSet) {
    this.driverSymbol = driverSymbol
    this.fromItemSet = fromItemSet
    this.toItemSet = toItemSet
  } 
}

// DFA
class DFA {
  let startupItemSet: ItemSet
  let pEdgeTable: ArrayList<TransitionEdge>

  init(startupItemSet: ItemSet, pEdgeTable: ArrayList<TransitionEdge>) {
    this.startupItemSet = startupItemSet
    this.pEdgeTable = pEdgeTable
  }
}

// LR语法分析表ACTION部分
class ActionCell{
  let stateId: Int64
  let terminalSymbolName: String
  let actionType: ActionCategory
  let id: Int64

  init(stateId: Int64, terminalSymbolName: String, actionType: ActionCategory, id: Int64) {
    this.stateId = stateId
    this.terminalSymbolName = terminalSymbolName
    this.actionType = actionType
    this.id = id
  }
}

// LR语法分析表GOTO部分
class GotoCell{
  let stateId: Int64
  let nonTerminalSymbolName: String
  let nextStateId: Int64

  init(stateId: Int64, nonTerminalSymbolName: String, nextStateId: Int64) {
    this.stateId = stateId
    this.nonTerminalSymbolName = nonTerminalSymbolName
    this.nextStateId = nextStateId
  }
}

// 产生式概述表
class ProductionInfo{
  let indexId: Int64    // 产生式序号
  let headName: String  // 头部非终结符
  let bodySize: Int64   // 产生式体中文法符的个数

  init(indexId: Int64, headName: String, bodySize: Int64) {
    this.indexId = indexId
    this.headName = headName
    this.bodySize = bodySize
  }
}

// 包含所有项集的表
var pItemSetTable: ArrayList<ItemSet> = ArrayList<ItemSet>()

// 包含所有ACTION的表
var pActionCellTable: ArrayList<ActionCell> = ArrayList<ActionCell>()

// 包含所有GOTO的表
var pGotoCellTable: ArrayList<GotoCell> = ArrayList<GotoCell>()

// 包含所有转换边的表
var pTransitionTable: ArrayList<TransitionEdge> = ArrayList<TransitionEdge>()


// 一个项集中LR(0)核心项的闭包求解
func getClosure(itemSet: ItemSet): Unit{
  var index = 0
  var LR0ItemSet = HashSet<LR0Item>()
  for(i in itemSet.pItemTable){
    LR0ItemSet.put(i)
  }
  while (index < itemSet.pItemTable.size) {
    // 获取当前项
    var item = itemSet.pItemTable[index]
    // println(index)
    index++
    // 获取当前项的圆点后对应的的文法符
    if (item.dotPosition >= item.production.pBodySymbolTable.size || item.dotPosition <= 0) {
      // 如果圆点已经到了末尾，则跳过
      continue
    }
    var grammarySymbol = item.production.pBodySymbolTable[item.dotPosition]
    // 如果是终结符，则跳过
    if (grammarySymbol.symbolType.isTERMINAL()) {
      continue
    }
    // 将文法符强转为NonTerminalSymbol
    if(let Some(nonTerminalSymbol) <- grammarySymbol as NonTerminalSymbol){
      // 遍历产生式list，寻找该文法符对应的产生式
      for(i in nonTerminalSymbol.pProductionTable){
        if(i.productionId == item.production.productionId && item.dotPosition != 1){
          continue
        }
        var nonCoreLR0Item = LR0Item(nonTerminalSymbol, i, 1, ItemCategory.NONCORE)
        if(!LR0ItemSet.contains(nonCoreLR0Item)){
          itemSet.pItemTable.append(nonCoreLR0Item)
          LR0ItemSet.put(nonCoreLR0Item)
        }
      }
    }
  }
}

// 获取驱动符的集合
func getDriveSymbolSet(itemSet: ItemSet): HashSet<GrammarSymbol> {
  var driveSymbolSet = HashSet<GrammarSymbol>()
  for(item in itemSet.pItemTable){
    if(item.dotPosition >= item.production.pBodySymbolTable.size) {
      if(item.production.productionId == 1){
        // 句柄形成
        driveSymbolSet.put(endTerminalSymbol)
      }
      continue
    }
    driveSymbolSet.put(item.production.pBodySymbolTable[item.dotPosition])
  }
  return driveSymbolSet
}

// 穷举一个LR(0)项集的变迁，其中包括驱动符的穷举，后继项集的创建，后继项集中核心项的确定，后继项集是否为新项集的判断
func exhaustTransition(itemSet: ItemSet): Unit {
  // 获取驱动符的集合
  let driveSymbolSet = getDriveSymbolSet(itemSet)
  
  for (driveSymbol in driveSymbolSet) {
      // 如果驱动符是终结符
      if(driveSymbol.name == "$"){
        var newItemSet = ItemSet(pItemSetTable.size, ArrayList<LR0Item>(), true)
        // 添加到项集表中
        pItemSetTable.append(newItemSet)
        
        // 创建并添加变迁边到转换边表中
        let transitionEdge = TransitionEdge(
            driveSymbol,
            itemSet,
            newItemSet
        )
        pTransitionTable.append(transitionEdge)
        continue
      }
      // 创建一个新的后继项集
      var newItemSet = ItemSet(pItemSetTable.size, ArrayList<LR0Item>())
      
      // 确定后继项集中的核心项
      for (item in itemSet.pItemTable) {
          if (item.dotPosition < item.production.pBodySymbolTable.size &&
              item.production.pBodySymbolTable[item.dotPosition] == driveSymbol) {
              let newDotPosition = item.dotPosition + 1
              let newItem = LR0Item(
                  item.nonTerminalSymbol,
                  item.production,
                  newDotPosition,
                  ItemCategory.CORE
              )
              newItemSet.pItemTable.append(newItem)
          }
      }
      
      // 对新项集进行闭包运算
      getClosure(newItemSet)
      
      // 判断后继项集是否为新项集
      var isNewItemSet = true
      for (existingItemSet in pItemSetTable) {
          if (existingItemSet.pItemTable.size == newItemSet.pItemTable.size) {
              var isEqual = true
              for (item1 in newItemSet.pItemTable) {
                  var found = false
                  for (item2 in existingItemSet.pItemTable) {
                      if (item1 == item2) {
                          found = true
                          break
                      }
                  }
                  if(!found) {
                      isEqual = false
                      break
                  }
              }
              if (isEqual) {
                  isNewItemSet = false
                  newItemSet = existingItemSet
                  break
              }
          }
      }
      
      // 如果是新项集，则添加到项集表中
      if (isNewItemSet) {
          pItemSetTable.append(newItemSet)
      }
      
      // 创建并添加变迁边到转换边表中
      let transitionEdge = TransitionEdge(
          driveSymbol,
          itemSet,
          newItemSet
      )
      pTransitionTable.append(transitionEdge)
  }
}

// 求解文法的LR(0)型DFA
func getLR0_DFA(startupItemSet: ItemSet): DFA{
  // 对起始项集进行闭包运算
  getClosure(startupItemSet)
  
  // 将起始项集添加到项集表中
  pItemSetTable.append(startupItemSet)
  
  // 继续对新生成的项集进行变迁，直到没有新的项集产生
  var index = 0
  while (index < pItemSetTable.size) {
    exhaustTransition(pItemSetTable[index])
    index++
  }
  
  // 构建DFA对象并返回
  return DFA(startupItemSet, pTransitionTable)
}

// 判断文法是否属于SLR(1)文法
func isSLR1Grammar(dfa: DFA): Bool {
  for(itemSet in pItemSetTable){
    for(item in itemSet.pItemTable){
      if(item.dotPosition == item.production.pBodySymbolTable.size){
        for (edge in dfa.pEdgeTable) {
          if(edge.fromItemSet.stateId == itemSet.stateId && edge.driverSymbol.symbolType.isTERMINAL()){
            if (let Some(terminalSymbol) <- (edge.driverSymbol as TerminalSymbol)) {
              if(item.nonTerminalSymbol.pFollowSet.contains(terminalSymbol)){
                return false
              }
            }
          }
        }
      }
    }
  }
  return true
}

// 生成LR语法分析表
func generateLRSyntaxAnalysisTable(dfa: DFA) {
  // 遍历DFA的每个项集（状态）
  for (edge in dfa.pEdgeTable) {
    if(edge.driverSymbol.symbolType.isTERMINAL()){
      if(edge.driverSymbol.name == "$"){
        pActionCellTable.append(ActionCell(edge.fromItemSet.stateId, "$", ActionCategory.a, edge.toItemSet.stateId))
      }else{
        pActionCellTable.append(ActionCell(edge.fromItemSet.stateId, edge.driverSymbol.name, ActionCategory.s, edge.toItemSet.stateId))
      }
    }

    if(edge.driverSymbol.symbolType.isNONTERMINAL()){
      pGotoCellTable.append(GotoCell(edge.fromItemSet.stateId, edge.driverSymbol.name, edge.toItemSet.stateId))
    }
  }
  for(itemSet in pItemSetTable){
    for(item in itemSet.pItemTable){
      if(item.dotPosition == item.production.pBodySymbolTable.size){
        for(follow in item.nonTerminalSymbol.pFollowSet){
          if(follow.name == "$" && item.production.productionId == 1){
            // pActionCellTable.append(ActionCell(itemSet.stateId, "$", ActionCategory.a, 0))
            continue
          }
          pActionCellTable.append(ActionCell(itemSet.stateId, follow.name, ActionCategory.r, item.production.productionId))
        }
      }
    }
  }
}

// 打印 DFA 详细信息的函数
func printDFA(dfa: DFA) {
    // 打印起始项集
    println("DFA 起始项集:")
    println("状态 ID: ${dfa.startupItemSet.stateId}")
    var index = 1
    for (lr0Item in dfa.startupItemSet.pItemTable) {
        println("  第 ${index} 个 LR(0) 项:")
        println("    非终结符: ${lr0Item.nonTerminalSymbol.name}")
        println("    产生式 ID: ${lr0Item.production.productionId}")
        println("    圆点位置: ${lr0Item.dotPosition}")
        print("    项目类别: ")
        match(lr0Item.categoryType){
          case ItemCategory.CORE =>
            print("核心项目")
          case ItemCategory.NONCORE=>
            print("扩展项目")
        }
        index++
        println()
    }

    index = 1
    // 打印转移边
    println("DFA 转移边信息:")
    for (edge in dfa.pEdgeTable) {
        println("  第 ${index} 条转移边:")
        println("    驱动符: ${edge.driverSymbol.name}")
        println("    起始项集状态 ID: ${edge.fromItemSet.stateId}")
        println("    目标项集状态 ID: ${edge.toItemSet.stateId}")
        index++
    }

    // 打印项集表
    index = 0
    println("所有项集信息:")
    for (itemSet in pItemSetTable) {
        println("  第 ${index} 个项集:")
        println("    状态 ID: ${itemSet.stateId}")
        if(itemSet.isAcceptState){
          println("    接受状态")
        }
        var subIndex = 1
        for (item in itemSet.pItemTable) {
            println("    第 ${subIndex} 个 LR(0) 项:")
            println("      非终结符: ${item.nonTerminalSymbol.name}")
            println("      产生式 ID: ${item.production.productionId}")
            println("      圆点位置: ${item.dotPosition}")
            print("      项目类别: ")
            match(item.categoryType){
              case ItemCategory.CORE =>
                print("核心项目")
              case ItemCategory.NONCORE=>
                print("扩展项目")
            }
            println()
            subIndex++
        }
        index++
        println()
    }

    // 打印动作表
    index = 1
    println("LR 语法分析表 ACTION 部分:")
    for (actionCell in pActionCellTable) {
        println("  第 ${index} 个动作单元格:")
        println("    状态 ID: ${actionCell.stateId}")
        println("    终结符名称: ${actionCell.terminalSymbolName}")
        let actionTypeStr: String
        match (actionCell.actionType) {
        case ActionCategory.s =>
            actionTypeStr = "移进"
        case ActionCategory.r =>
            actionTypeStr = "归约"
        case ActionCategory.a =>
            actionTypeStr = "接受"
        }
        println("    动作类型: ${actionTypeStr}(Action类型为移入时，ID为下一状态ID；Action类型为归约时，ID为产生式序号)")
        println("    ID: ${actionCell.id}")
        index++
    }

    // 打印转移表
    index = 1
    println("LR 语法分析表 GOTO 部分:")
    for (gotoCell in pGotoCellTable) {
        println("  第 ${index} 个转移单元格:")
        println("    状态 ID: ${gotoCell.stateId}")
        println("    非终结符名称: ${gotoCell.nonTerminalSymbolName}")
        println("    下一状态 ID: ${gotoCell.nextStateId}(GOTO表中ID为转移到的下一状态ID)")
        index++
    }

    // 这里假设存在一个 pProductionInfoTable 来存储产生式概述表信息
    // 如果没有，可以根据实际情况修改
    // 示例代码：
    // println("n产生式概述表信息:")
    // for (index, productionInfo) in pProductionInfoTable.enumerated() {
    //     println("  第 ${index + 1} 个产生式概述:")
    //     println("    产生式序号: ${productionInfo.indexId}")
    //     println("    头部非终结符: ${productionInfo.headName}")
    //     println("    产生式体中文法符的个数: ${productionInfo.bodySize}")
    // }
}

func printDFAToFile(dfa: DFA, filePath: Path) {

  if (File.exists(filePath)) {
      File.delete(filePath)
  }

  var file: File = File(filePath, OpenOption.Create(false))

  // DFA 起始项集
  file.write("DFA 起始项集:\n".toArray())
  file.write(("状态 ID: ${dfa.startupItemSet.stateId}\n").toArray())

  var index = 1
  for (lr0Item in dfa.startupItemSet.pItemTable) {
      file.write(("  第 ${index} 个 LR(0) 项:\n").toArray())
      file.write(("    非终结符: ${lr0Item.nonTerminalSymbol.name}\n").toArray())
      file.write(("    产生式 ID: ${lr0Item.production.productionId}\n").toArray())
      file.write(("    圆点位置: ${lr0Item.dotPosition}\n").toArray())
      file.write("    项目类别: ".toArray())
      match (lr0Item.categoryType) {
          case ItemCategory.CORE =>
              file.write("核心项目\n".toArray())
          case ItemCategory.NONCORE =>
              file.write("扩展项目\n".toArray())
      }
      index++
  }

  // 转移边
  index = 1
  file.write("DFA 转移边信息:\n".toArray())
  for (edge in dfa.pEdgeTable) {
      file.write(("  第 ${index} 条转移边:\n").toArray())
      file.write(("    驱动符: ${edge.driverSymbol.name}\n").toArray())
      file.write(("    起始项集状态 ID: ${edge.fromItemSet.stateId}\n").toArray())
      file.write(("    目标项集状态 ID: ${edge.toItemSet.stateId}\n").toArray())
      index++
  }

  // 项集表
  index = 0
  file.write("所有项集信息:\n".toArray())
  for (itemSet in pItemSetTable) {
      file.write(("  第 ${index} 个项集:\n").toArray())
      file.write(("    状态 ID: ${itemSet.stateId}\n").toArray())
      if (itemSet.isAcceptState) {
          file.write("    接受状态\n".toArray())
      }
      var subIndex = 1
      for (item in itemSet.pItemTable) {
          file.write(("    第 ${subIndex} 个 LR(0) 项:\n").toArray())
          file.write(("      非终结符: ${item.nonTerminalSymbol.name}\n").toArray())
          file.write(("      产生式 ID: ${item.production.productionId}\n").toArray())
          file.write(("      圆点位置: ${item.dotPosition}\n").toArray())
          file.write("      项目类别: ".toArray())
          match (item.categoryType) {
              case ItemCategory.CORE =>
                  file.write("核心项目\n".toArray())
              case ItemCategory.NONCORE =>
                  file.write("扩展项目\n".toArray())
          }
          subIndex++
      }
      index++
  }
  // ACTION 表
    index = 1
    file.write("LR 语法分析表 ACTION 部分:\n".toArray())
    for (actionCell in pActionCellTable) {
        file.write(("  第 ${index} 个动作单元格:\n").toArray())
        file.write(("    状态 ID: ${actionCell.stateId}\n").toArray())
        file.write(("    终结符名称: ${actionCell.terminalSymbolName}\n").toArray())
        match (actionCell.actionType) {
            case ActionCategory.s =>
                file.write("    动作类型: 移进(Action类型为移入时，ID为下一状态ID；Action类型为归约时，ID为产生式序号)\n".toArray())
            case ActionCategory.r =>
                file.write("    动作类型: 归约(Action类型为移入时，ID为下一状态ID；Action类型为归约时，ID为产生式序号)\n".toArray())
            case ActionCategory.a =>
                file.write("    动作类型: 接受(Action类型为移入时，ID为下一状态ID；Action类型为归约时，ID为产生式序号)\n".toArray())
        }
        file.write(("    ID: ${actionCell.id}\n").toArray())
        index++
    }

    // GOTO 表
    index = 1
    file.write("LR 语法分析表 GOTO 部分:\n".toArray())
    for (gotoCell in pGotoCellTable) {
        file.write(("  第 ${index} 个转移单元格:\n").toArray())
        file.write(("    状态 ID: ${gotoCell.stateId}\n").toArray())
        file.write(("    非终结符名称: ${gotoCell.nonTerminalSymbolName}\n").toArray())
        file.write(("    下一状态 ID: ${gotoCell.nextStateId}(GOTO表中ID为转移到的下一状态ID)\n").toArray())
        index++
    }

    file.close()

}
    

