package compilation_experiment1
import std.collection.*

var graphId = -1

enum StateType {
  MATCH | UNMATCH
}

enum DriverType {
  NULL | CHAR | CHARSET
}

let Reserved_Word = HashSet<String>([
  "if", "then", "else", "end",   // 条件语句
  "repeat", "until",             // 循环语句
  "read", "write"                // 输入输出
])

class State {
  let stateId:Int64 
  let stateType: StateType
  var category: LexemeCategory

  public init(stateId: Int64, stateType: StateType, category: LexemeCategory) {
      this.stateId = stateId
      this.stateType = stateType
      this.category = category
  }

  public init(stateId: Int64, stateType: StateType) {
      this.stateId = stateId
      this.stateType = stateType
      this.category = LexemeCategory.NULL
  }
}

class Edge {
  let fromState:Int64
  let nextState:Int64
  let driverId:UInt32
  let driverType:DriverType

  public init(fromState:Int64, nextState:Int64, driverId:UInt32, driverType:DriverType) {
      this.fromState = fromState
      this.nextState = nextState
      this.driverId = driverId
      this.driverType = driverType
  }
}

class Graph{
  let graphId:Int64
  let numOfStates:Int64
  var pEdgeTable:ArrayList<Edge>
  var pStateTable:ArrayList<State>

  public init(graphId:Int64, numOfStates:Int64, pEdgeTable:ArrayList<Edge>, pStateTable:ArrayList<State>) {
      this.graphId = graphId
      this.numOfStates = numOfStates
      this.pEdgeTable = pEdgeTable
      this.pStateTable = pStateTable
  }
}

// 获取新图Id
func getNewGraphId(): Int64 {
  graphId++
  return graphId
}

// 最简NFA扩充(并运算)
// 返回一个元组 (ArrayList<Edge>, ArrayList<State>)
func expand_union(pEdgeTable: ArrayList<Edge>, pStateTable: ArrayList<State>, numOfStates: Int64): (ArrayList<Edge>,ArrayList<State>) {
  var new_pEdgeTable:ArrayList<Edge> = ArrayList<Edge>()
  var new_pStateTable:ArrayList<State> = ArrayList<State>()
  var flag1: Bool = false   // 代表有入边
  var flag2: Bool = false   // 代表有出边
  for (i in pEdgeTable){
    if (i.nextState == 0){
      flag1 = true
    }
    if (i.fromState == numOfStates - 1){
      flag2 = true
    }
  }
  match(pStateTable[numOfStates - 1].category){
    case LexemeCategory.NULL => ()
    case _ => flag2 = true
  }
  if (flag1){
    // 初始状态有入边，添加一个空转换
    new_pEdgeTable.append(Edge( 0, 1, 0, DriverType.NULL))
    // 添加一个初始状态
    new_pStateTable.append(State(0, StateType.UNMATCH))
  }
  for (i in pEdgeTable){
    if (flag1){
      new_pEdgeTable.append(Edge(i.fromState+1, i.nextState+1, i.driverId, i.driverType))
    }
    else{
      new_pEdgeTable.append(Edge(i.fromState, i.nextState, i.driverId, i.driverType))
    }
  }
  for(i in 0..numOfStates){
    if(flag1){
      if(i == numOfStates - 1&&flag2){
        new_pStateTable.append(State(pStateTable[i].stateId+1,StateType.UNMATCH,pStateTable[i].category))
      }else{
        new_pStateTable.append(State(pStateTable[i].stateId+1,pStateTable[i].stateType,pStateTable[i].category))
      }
    }
    else{
      if(i == numOfStates - 1&&flag2){
        new_pStateTable.append(State(pStateTable[i].stateId,StateType.UNMATCH,pStateTable[i].category))
      }else{
        new_pStateTable.append(State(pStateTable[i].stateId,pStateTable[i].stateType,pStateTable[i].category))
      }
    }
  }
  if (flag2){
    var fromState: Int64
    var nextState: Int64
    // 终结状态有出边或者终结状态有category属性，添加一个空转换
    // 添加一个新的终止状态
    if(flag1){
      fromState = numOfStates
      nextState = numOfStates+1
    }else{
      fromState = numOfStates-1
      nextState = numOfStates
    }
    new_pEdgeTable.append(Edge(fromState, nextState, 0, DriverType.NULL))
    new_pStateTable.append(State(nextState, StateType.MATCH))
  }
  return (new_pEdgeTable, new_pStateTable)
}

// 创建基本NFA
func generateBasicNFA(driverType: DriverType, driverId: UInt32): Graph {
  let graphId = getNewGraphId()
  let fromState:State = State(0,StateType.UNMATCH)
  let nextState:State = State(1,StateType.MATCH)
  let edge:Edge = Edge(fromState.stateId, nextState.stateId, driverId , driverType)
  let pEdgeTable:ArrayList<Edge> = ArrayList<Edge>()
  pEdgeTable.append(edge)
  let pStateTable:ArrayList<State> = ArrayList<State>()
  pStateTable.append(fromState)
  pStateTable.append(nextState)
  let graph:Graph = Graph(graphId, 2, pEdgeTable, pStateTable)
  return graph
}

// 并运算
func union(pNFA1: Graph, pNFA2: Graph): Graph {
  let graphId = getNewGraphId()
  let pNFA1_numOfStates = pNFA1.numOfStates
  let pNFA2_numOfStates = pNFA2.numOfStates
  // 将两个NFA进行扩展
  var edge_state1 = expand_union(pNFA1.pEdgeTable, pNFA1.pStateTable, pNFA1_numOfStates)
  var edge_state2 = expand_union(pNFA2.pEdgeTable, pNFA2.pStateTable, pNFA2_numOfStates)
  var new_pEdgeTable:ArrayList<Edge> = ArrayList<Edge>()
  var new_pStateTable:ArrayList<State> = ArrayList<State>()
  let new_pNFA1_StableTable_size = edge_state1[1].size
  let new_pNFA2_StableTable_size = edge_state2[1].size

  // 扩展之后进行最简NFA的合并

  // 对第一个 NFA 的边进行合并
  for(i in edge_state1[0]){
    if(i.nextState == new_pNFA1_StableTable_size - 1){
      // 如果边的下一个状态为终止状态，则将边的下一个状态设置为终止状态之前的状态数加上终止状态之前的状态数减去1
      new_pEdgeTable.append(Edge(i.fromState, new_pNFA1_StableTable_size+new_pNFA2_StableTable_size-3, i.driverId, i.driverType))
    }else{
      new_pEdgeTable.append(Edge(i.fromState, i.nextState, i.driverId, i.driverType))
    }
  }
  // 对第二个 NFA 的边进行合并
  for(i in edge_state2[0]){
    if(i.fromState == 0){
      // 如果边的 fromState 为初始状态，则将边的 fromState 设置为0, nextState 设置为第一个 NFA 的状态数加上原来的编号减去2
      new_pEdgeTable.append(Edge(0, i.nextState+new_pNFA1_StableTable_size-2, i.driverId, i.driverType))
    }
    else{
      new_pEdgeTable.append(Edge(i.fromState+new_pNFA1_StableTable_size-2, i.nextState+new_pNFA1_StableTable_size-2, i.driverId, i.driverType))
    }
  }
  // 对第一个 NFA 的状态进行合并
  for(i in edge_state1[1]){
    match(i.stateType){
      case StateType.UNMATCH => new_pStateTable.append(State(i.stateId, i.stateType, i.category))
      case StateType.MATCH => continue    // 表明为终结状态，放到最后添加，以确保 NFA 中 stateList中最后一个总是终结状态
    }
  }
  // 对第二个 NFA 的状态进行合并
  for(i in edge_state2[1]){
    if(i.stateId == 0){
      continue  // 忽略第一个初始状态，已经合并
    }
    match(i.stateType){
      case StateType.UNMATCH => new_pStateTable.append(State(i.stateId+new_pNFA1_StableTable_size-2, i.stateType, i.category))
      case StateType.MATCH => new_pStateTable.append(State(new_pNFA1_StableTable_size+new_pNFA2_StableTable_size-3, StateType.MATCH)) // 将两个NFA的终结状态最后合并，以确保 NFA 中 stateList中最后一个总是终结状态
    }
  }
  return Graph(graphId, new_pNFA1_StableTable_size+new_pNFA2_StableTable_size-2, new_pEdgeTable, new_pStateTable)
}

// 连接运算
func product(pNFA1: Graph, pNFA2: Graph): Graph {
  let graphId = getNewGraphId()
  var new_pEdgeTable:ArrayList<Edge> = ArrayList<Edge>()
  var new_pStateTable:ArrayList<State> = ArrayList<State>() 
  var flag1: Bool = false   // 判断第一个 NFA 初始状态是否有入边
  var flag2: Bool = false   // 判断第二个 NFA 终结状态是否有出边
  for(i in pNFA1.pEdgeTable){
    if(i.fromState == pNFA1.numOfStates - 1){
      flag1 = true
      break
    }
  }
  for(i in pNFA2.pEdgeTable){
    if(i.nextState == 0){
      flag2 = true
      break
    }
  }
  var new_numOfStates:Int64 = 0

  // 有入边有出边表明要添加空转换
  if(flag1&&flag2){
    for(i in pNFA1.pEdgeTable){
      new_pEdgeTable.append(Edge(i.fromState, i.nextState, i.driverId, i.driverType))
    }
    new_pEdgeTable.append(Edge(pNFA1.numOfStates - 1, pNFA1.numOfStates , 0, DriverType.NULL))
    for(i in pNFA2.pEdgeTable){
      new_pEdgeTable.append(Edge(i.fromState+pNFA1.numOfStates, i.nextState+pNFA1.numOfStates, i.driverId, i.driverType))
    }
    for(i in pNFA1.pStateTable){
      if (i.stateId == pNFA1.numOfStates - 1){
        new_pStateTable.append(State(i.stateId, StateType.UNMATCH, i.category))
      }else{
        new_pStateTable.append(State(i.stateId, i.stateType, i.category))
      }
    }
    for(i in pNFA2.pStateTable){
      new_pStateTable.append(State(i.stateId+pNFA1.numOfStates, i.stateType, i.category))
    }
    new_numOfStates = pNFA1.numOfStates + pNFA2.numOfStates
  }
  // 其余情况直接添加
  else{
    for(i in pNFA1.pEdgeTable){
      new_pEdgeTable.append(Edge(i.fromState, i.nextState, i.driverId, i.driverType))
    }
    for(i in pNFA2.pEdgeTable){
      new_pEdgeTable.append(Edge(i.fromState+pNFA1.numOfStates-1, i.nextState+pNFA1.numOfStates-1, i.driverId, i.driverType))
    }
    for(i in pNFA1.pStateTable){
      if (i.stateId == pNFA1.numOfStates - 1){
        new_pStateTable.append(State(i.stateId, StateType.UNMATCH, i.category))
      }else{
        new_pStateTable.append(State(i.stateId, i.stateType, i.category))
      }
    }
    for(i in pNFA2.pStateTable){
      if(i.stateId == 0){
        continue
      }
      new_pStateTable.append(State(i.stateId+pNFA1.numOfStates-1, i.stateType, i.category))
    }
    new_numOfStates = pNFA1.numOfStates + pNFA2.numOfStates - 1
  }
  return Graph(graphId, new_numOfStates, new_pEdgeTable, new_pStateTable)
}

// 正闭包运算
func plusClosure(pNFA: Graph): Graph {
  let graphId = getNewGraphId()
  var new_pEdgeTable:ArrayList<Edge> = ArrayList<Edge>()
  var new_pStateTable:ArrayList<State> = ArrayList<State>()
  for(i in pNFA.pStateTable){
    new_pStateTable.append(State(i.stateId, i.stateType, i.category))
  }
  for(i in pNFA.pEdgeTable){
    new_pEdgeTable.append(Edge(i.fromState, i.nextState, i.driverId, i.driverType))
  }
  new_pEdgeTable.append(Edge(pNFA.numOfStates-1, 0, 0, DriverType.NULL))
  return Graph(graphId, pNFA.numOfStates, new_pEdgeTable, new_pStateTable)
}

// 闭包运算
func closure(pNFA: Graph): Graph {
  let graphId = getNewGraphId()
  var new_pEdgeTable:ArrayList<Edge> = ArrayList<Edge>()
  var new_pStateTable:ArrayList<State> = ArrayList<State>()
  var flag1: Bool = false  // 为真表示有入边
  var flag2: Bool = false  // 为真表示有出边
  for(i in pNFA.pEdgeTable){
    if(i.nextState == 0){
      flag1 = true
    }
    if(i.fromState == pNFA.numOfStates - 1){
      flag2 = true
    }
  }
  var new_numOfStates: Int64 = 0

  // 有入边
  if(flag1){
    // 有入边表明要添加空转换
    new_pEdgeTable.append(Edge(0, 1, 0, DriverType.NULL))
    for(i in pNFA.pEdgeTable){
      new_pEdgeTable.append(Edge(i.fromState+1, i.nextState+1, i.driverId, i.driverType))
    }
    new_pEdgeTable.append(Edge(pNFA.numOfStates , 1, 0, DriverType.NULL))
    if(flag2){
      // 有入边且有出边表明要在末尾再添加一个空转换
      new_numOfStates = pNFA.numOfStates + 2
      new_pEdgeTable.append(Edge(pNFA.numOfStates, pNFA.numOfStates+1, 0, DriverType.NULL))
      new_pEdgeTable.append(Edge(0, pNFA.numOfStates+1, 0, DriverType.NULL))
    }else{
      // 有入边但无出边表则不用在末尾添加空转换
      new_numOfStates = pNFA.numOfStates + 1
      new_pEdgeTable.append(Edge(0, pNFA.numOfStates, 0, DriverType.NULL))
    }
  }else{  // 无入边，不用添加空转换
    for(i in pNFA.pEdgeTable){
      new_pEdgeTable.append(Edge(i.fromState, i.nextState, i.driverId, i.driverType))
    }
    new_pEdgeTable.append(Edge(pNFA.numOfStates-1, 0, 0, DriverType.NULL))
    if(flag2){
      // 有出边表明要在末尾再添加一个空转换
      new_numOfStates = pNFA.numOfStates + 1
      new_pEdgeTable.append(Edge(pNFA.numOfStates-1, pNFA.numOfStates, 0, DriverType.NULL))
      new_pEdgeTable.append(Edge(0, pNFA.numOfStates, 0, DriverType.NULL))
    }else{
      new_numOfStates = pNFA.numOfStates
      new_pEdgeTable.append(Edge(0, pNFA.numOfStates-1, 0, DriverType.NULL))
    }
  }
  if(flag1){
    // 有入边表明要添加初始状态
    new_pStateTable.append(State(0, StateType.UNMATCH))
  }
  for(i in pNFA.pStateTable){
    if(flag1){  // 有入边表明状态编号需要后移
      if(i.stateId == pNFA.numOfStates - 1&&flag2){
        new_pStateTable.append(State(i.stateId+1, StateType.UNMATCH, i.category))
        new_pStateTable.append(State(pNFA.numOfStates+1, StateType.MATCH, LexemeCategory.NULL))
      }else{  // 最后添加终结状态
        new_pStateTable.append(State(i.stateId+1, i.stateType, i.category))
      }
    }else{  // 无入边表明状态编号不变
      if(i.stateId == pNFA.numOfStates - 1&&flag2){
        new_pStateTable.append(State(i.stateId, StateType.UNMATCH, i.category))
        new_pStateTable.append(State(pNFA.numOfStates, StateType.MATCH, LexemeCategory.NULL))
      }else{  // 最后添加终结状态
        new_pStateTable.append(State(i.stateId, i.stateType, i.category))
      }
    }
  }
  return Graph(graphId, new_numOfStates, new_pEdgeTable, new_pStateTable)
}

// 0或者1个运算
func zeroOrOne(pNFA: Graph): Graph{
  let graphId = getNewGraphId()
  var new_pEdgeTable:ArrayList<Edge> = ArrayList<Edge>()
  var new_pStateTable:ArrayList<State> = ArrayList<State>()
  var flag1: Bool = false  // 为真表示有入边
  var flag2: Bool = false  // 为真表示有出边
  for(i in pNFA.pEdgeTable){
    if(i.nextState == 0){
      flag1 = true
    }
    if(i.fromState == pNFA.numOfStates - 1){
      flag2 = true
    }
  }
  var new_numOfStates: Int64 = 0
  if(flag1){
    // 有入边要添加空转换
    new_pEdgeTable.append(Edge(0, 1, 0, DriverType.NULL))
    for(i in pNFA.pEdgeTable){
      new_pEdgeTable.append(Edge(i.fromState+1, i.nextState+1, i.driverId, i.driverType))
    }
    if(flag2){
      // 有出边表明要在末尾再添加一个空转换
      new_numOfStates = pNFA.numOfStates + 2
      new_pEdgeTable.append(Edge(pNFA.numOfStates, pNFA.numOfStates+1, 0, DriverType.NULL))
      new_pEdgeTable.append(Edge(0, pNFA.numOfStates+1, 0, DriverType.NULL))
    }else{
      new_numOfStates = pNFA.numOfStates + 1
      new_pEdgeTable.append(Edge(0, pNFA.numOfStates, 0, DriverType.NULL))
    }
  }else{
    for(i in pNFA.pEdgeTable){
      new_pEdgeTable.append(Edge(i.fromState, i.nextState, i.driverId, i.driverType))
    }
    if(flag2){
      // 有出边表明要在末尾再添加一个空转换
      new_numOfStates = pNFA.numOfStates + 1
      new_pEdgeTable.append(Edge(pNFA.numOfStates-1, pNFA.numOfStates, 0, DriverType.NULL))
      new_pEdgeTable.append(Edge(0, pNFA.numOfStates, 0, DriverType.NULL))
    }else{
      new_numOfStates = pNFA.numOfStates
      new_pEdgeTable.append(Edge(0, pNFA.numOfStates-1, 0, DriverType.NULL))
    }
  }
  if(flag1){
    // 有入边表明要添加初始状态
    new_pStateTable.append(State(0, StateType.UNMATCH))
  }
  for(i in pNFA.pStateTable){
    if(flag1){
      // 有入边表明状态编号需要后移
      if(i.stateId == pNFA.numOfStates - 1&&flag2){
        new_pStateTable.append(State(i.stateId+1, StateType.UNMATCH, i.category))
        new_pStateTable.append(State(pNFA.numOfStates+1, StateType.MATCH, LexemeCategory.NULL))
      }else{
        // 最后添加终结状态
        new_pStateTable.append(State(i.stateId+1, i.stateType, i.category))
      }
    }else{
      if(i.stateId == pNFA.numOfStates - 1&&flag2){
        new_pStateTable.append(State(i.stateId, StateType.UNMATCH, i.category))
        new_pStateTable.append(State(pNFA.numOfStates, StateType.MATCH, LexemeCategory.NULL))
      }else{
        // 最后添加终结状态
        new_pStateTable.append(State(i.stateId, i.stateType, i.category))
      }
    }
  }
  return Graph(graphId, new_numOfStates, new_pEdgeTable, new_pStateTable)
}

// 简单输出 NFA 或 DFA 的状态和边信息
func printGraph(g: Graph) {
    println("Graph ID: ${g.graphId}, Number of States: ${g.numOfStates}\nStates:")
    for (s in g.pStateTable) {
        let stateType : String
        let category : String
        match(s.stateType) {
            case StateType.MATCH => stateType = "MATCH"
            case _ => stateType = "UNMATCH"
        }
        match (s.category) {
            case LexemeCategory.NULL => category = "NULL"
            case LexemeCategory.COMMENT => category = "COMMENT"
            case LexemeCategory.IDENTIFIER => category = "IDENTIFIER"
            case LexemeCategory.NUMBER => category = "NUMBER"
            case LexemeCategory.RESERVED_WORD => category = "RESERVED_WORD"
            case LexemeCategory.SPECIAL_SYMBOL => category = "SPECIAL_SYMBOL"
            case LexemeCategory.WHITESPACE => category = "WHITESPACE"
        }
        println("  State ${s.stateId} - ${stateType} - ${category}")
    }
    println("Edges:")
    for (e in g.pEdgeTable) {
        match (e.driverType) {
            case NULL => println("  Edge from ${e.fromState} to ${e.nextState} via ε")
            case CHAR => 
              println("  Edge from ${e.fromState} to ${e.nextState} via ${Rune(e.driverId)}")
            case CHARSET => 
              println("  Edge from ${e.fromState} to ${e.nextState} via charset:${e.driverId}")
              printCharSet(e.driverId)
        }
    }
    println("--------------------------------------")
}

// 将NFA的终止状态的属性赋值
func setMatchState(pNFA: Graph, category: LexemeCategory): Unit {
  pNFA.pStateTable[pNFA.numOfStates-1].category = category
}

// 根据 currentState 和 inputString 获取下一个状态
func getNextStateInGraph(pDFA: Graph, currentState: Int64, char: Rune): Int64 {
  // println(char)
  var stateId = -1
  for(i in pDFA.pEdgeTable){
    if(i.fromState == currentState){
      match(i.driverType){
        case DriverType.NULL => 
          if(i.driverId == 0){
            stateId = i.nextState
          }
        case DriverType.CHAR => 
          if(Rune(i.driverId) == char){
            stateId = i.nextState
            break
          }
        case DriverType.CHARSET => 
          if(isInCharSet(i.driverId, char)){
            stateId = i.nextState
          }
      }
    }
  }
  return stateId
}

// 判断指定 DFA 中状态是否为匹配状态
func isMatchState(pDFA: Graph, stateId: Int64): Bool {
  for(i in pDFA.pStateTable){
    if(i.stateId == stateId){
      match(i.stateType){
        case StateType.MATCH => return true
        case StateType.UNMATCH => return false
      }
    }
  }
  return false
}

// 基于 DFA 的状态匹配算法
func matchInGraph(pDFA: Graph, input_String: String): Bool {
  var currentState = 0
  var currentIndex = 0
  let inputString = input_String.toRuneArray()
  while(currentIndex < inputString.size){
    currentState = getNextStateInGraph(pDFA, currentState, inputString[currentIndex])
    if(currentState == -1){
      return false
    }
    else{
      currentIndex++
    }
  }
  if(isMatchState(pDFA, currentState)){
    return true
  }else{
    return false
  }
}

// 根据 DFA 和 stateId 返回category的String
func getCategoryInGraph(pDFA: Graph, stateId: Int64): String {
  for(i in pDFA.pStateTable){
    if(i.stateId == stateId){
      match(i.category){
        case LexemeCategory.NULL => return "NULL"
        case LexemeCategory.COMMENT => return "COMMENT"
        case LexemeCategory.IDENTIFIER => return "IDENTIFIER"
        case LexemeCategory.NUMBER => return "NUMBER"
        case LexemeCategory.RESERVED_WORD => return "RESERVED_WORD"
        case LexemeCategory.SPECIAL_SYMBOL => return "SPECIAL_SYMBOL"
        case LexemeCategory.WHITESPACE => return "WHITESPACE"
      }
    }
  }
  return "NULL"
}

// 打印解析到的词
func Lexeme(string: String, category: String) {
  var catogory_new = category
  if(category == "IDENTIFIER"){
    if(Reserved_Word.contains(string)){
      catogory_new = "RESERVED_WORD"
    }
  }
  println("Lexeme: ${string} - ${catogory_new}")
}

// 基于 DFA 的词法分析算法
func lexicalAnalysis(pDFA: Graph, input_String: String): Unit {
  var currentState = 0
  var startIndex = 0
  var currentIndex = 0
  var nextState = 0
  let inputString = input_String.toRuneArray()
  while(currentIndex < inputString.size){
    // println(inputString[currentIndex])
    nextState = getNextStateInGraph(pDFA, currentState, inputString[currentIndex])
    if(nextState == -1){
      if(isMatchState(pDFA, currentState)){
        var category = getCategoryInGraph(pDFA, currentState)
        if(category == "IDENTIFIER" || category == "NUMBER" || category == "RESERVED_WORD" || category == "SPECIAL_SYMBOL" || category == "WHITESPACE" || category == "COMMENT" || category == "NULL"){
          Lexeme(input_String[startIndex..currentIndex], category)
          startIndex = currentIndex
          currentState = 0
        }else{ // 非输出词将其舍弃，继续解析下一个词
          startIndex = currentIndex
          currentState = 0
        }
      }else{
        println("Error: Invalid input string.")
        return
      }
    }else{
      currentIndex++
      currentState = nextState
    }
  }
  if(nextState != -1 && isMatchState(pDFA, currentState)){
    var category = getCategoryInGraph(pDFA, currentState)
    if(category == "IDENTIFIER" || category == "NUMBER" || category == "RESERVED_WORD" || category == "SPECIAL_SYMBOL" || category == "WHITESPACE" || category == "COMMENT" || category == "NULL"){
      Lexeme(input_String[startIndex..currentIndex], category)
    }
  }
}