package compilation_experiment1
import std.collection.*

// 由当前状态集合空转换的下一个状态集合
func nullTransition(pNFA: Graph, currentStateSet: HashSet<Int64>): HashSet<Int64> {
  var newStateSet = HashSet<Int64>()
  for(state in currentStateSet) {
      for(edge in pNFA.pEdgeTable){
        if(edge.fromState == state){
          match (edge.driverType) {
            case NULL => newStateSet.put(edge.nextState)
            case _ => continue
          }
        }
      }
  }
  return newStateSet
}

// 求状态集合的空闭包
func epsilonClosure(pNFA: Graph, inputStateSet: HashSet<Int64>): HashSet<Int64> {
  var resultStateSet:HashSet<Int64> = inputStateSet.clone()
  var currentStateSet = inputStateSet.clone()
  while(!currentStateSet.isEmpty()){
    var nextStateSet:HashSet<Int64> = nullTransition(pNFA, currentStateSet)
    if(resultStateSet.containsAll(nextStateSet)){   // 表明已经求出了所有的空闭包
      return resultStateSet
    } else{
      resultStateSet.putAll(nextStateSet)
      currentStateSet = nextStateSet
    }
  }
  return resultStateSet
}

// 在NFA中就当前状态集合和当前驱动字符求下一状态集合
func move(pNFA: Graph, currentStateSet: HashSet<Int64>,currentDriverCharOrCharSet: UInt32, driverType: DriverType): HashSet<Int64>{
  var resultStateSet:HashSet<Int64> = HashSet<Int64>()
  let driverType_string: String = match (driverType) {
      case NULL => "NULL"
      case CHAR => "CHAR"
      case CHARSET => "CHARSET"
  }
  for(state in currentStateSet){
    for(edge in pNFA.pEdgeTable){
      if(edge.fromState == state){
        match (edge.driverType){
          case CHAR => (if(edge.driverId == currentDriverCharOrCharSet && driverType_string == "CHAR"){
            resultStateSet.put(edge.nextState)
          })
          case CHARSET => (if(edge.driverId == currentDriverCharOrCharSet && driverType_string == "CHARSET"){
            resultStateSet.put(edge.nextState)
          })
          case NULL => (if(edge.driverId == currentDriverCharOrCharSet && driverType_string == "NULL"){
            resultStateSet.put(edge.nextState)
          })
        }
      }
    }
  }
  return resultStateSet
}

// 针对当前状态集合和当前驱动字符求下一状态集合
func DTran(pNFA: Graph, currentStateSet: HashSet<Int64>, currentDriverChar: UInt32, driverType: DriverType): HashSet<Int64>{
  var nextStateSet = move(pNFA, currentStateSet, currentDriverChar, driverType)
  return epsilonClosure(pNFA,nextStateSet)
}

// 获取驱动字符或者驱动字符集的集合（两者分开）
func getDriverSet(pNFA: Graph): (HashSet<UInt32>, HashSet<UInt32>){
  var driverChar = HashSet<UInt32>()
  var driverCharSet = HashSet<UInt32>()
  for (edge in pNFA.pEdgeTable){
    match(edge.driverType){
      case CHAR => driverChar.put(edge.driverId)
      case CHARSET => driverCharSet.put(edge.driverId)
      case _ => continue
    }
  }
  return (driverChar, driverCharSet)
}

// 检查DFA状态(NFA状态集合)是否在状态ArrayList中
func isStateInArrayList(pState: HashSet<Int64>, pStateArrayList: ArrayList<HashSet<Int64>>, pStateArrayListSize: Int64): Int64{
  for (i in 0..pStateArrayListSize){
    if(pStateArrayList[i] == pState){
      return i 
    }
  }
  return -1
}

// 将新的state加入DFA
func addNewState(pState: HashSet<Int64>, pNFAStateArrayList: ArrayList<State>, pDFAStateArrayList: ArrayList<State>, stateId: Int64){
  var stateType: StateType = StateType.UNMATCH
  var category: LexemeCategory = LexemeCategory.NULL
  // 遍历查找状态类型和分类，再添加进状态表中
  for(i in pNFAStateArrayList){
    for(j in pState){
      if(i.stateId == j){
        match (i.stateType){
          case MATCH => stateType = StateType.MATCH
          case _ => ()
        }
        match (i.category){
          case LexemeCategory.NULL => ()
          case _ => category = i.category
        }
      }
    }
  }
  pDFAStateArrayList.append(State(stateId, stateType, category))
}


// 将NFA转换为DFA
func NFA_to_DFA(pNFA: Graph): Graph{
  let graphId = getNewGraphId()
  var pDFA_edgeStable = ArrayList<Edge>()
  var pDFA_stableTable = ArrayList<State>()
  var (driverChar, driverCharSet) = getDriverSet(pNFA)
  var initialDFAstate = HashSet<Int64>()
  initialDFAstate.put(0)
  initialDFAstate = epsilonClosure(pNFA, initialDFAstate)
  var DFA_States = ArrayList<HashSet<Int64>>()
  DFA_States.append(initialDFAstate)
  pDFA_stableTable.append(State(0, StateType.UNMATCH, LexemeCategory.NULL))

  var current_state = 0
  var DFA_States_size = 1

  while(current_state < DFA_States_size){
    var current_state_set = DFA_States[current_state]
    for(i in driverChar){
      var nextState = move(pNFA, current_state_set, i, DriverType.CHAR)
      var DFANextState = epsilonClosure(pNFA, nextState)

      if(!DFANextState.isEmpty()){
        // 判断是否是已经有的集合
        let DFANextStateId = isStateInArrayList(DFANextState, DFA_States, DFA_States_size)
        if(DFANextStateId == -1){
          // 不是已有的集合就添加进集合，之后进行穷举求下一个集合
          DFA_States.append(DFANextState)
          pDFA_edgeStable.append(Edge(current_state, DFA_States_size, i, DriverType.CHAR))
          addNewState(DFANextState, pNFA.pStateTable, pDFA_stableTable, DFA_States_size)
          DFA_States_size++
        }else{
          // 不然就添加进边表
          pDFA_edgeStable.append(Edge(current_state, DFANextStateId, i, DriverType.CHAR))
        }
      }
    }
    // 对charset是一样的操作
    for(i in driverCharSet){
      var nextState = move(pNFA, current_state_set, i, DriverType.CHARSET)
      var DFANextState = epsilonClosure(pNFA, nextState)

      if(!DFANextState.isEmpty()){
        let DFANextStateId = isStateInArrayList(DFANextState, DFA_States, DFA_States_size)
        if(DFANextStateId == -1){
          DFA_States.append(DFANextState)
          pDFA_edgeStable.append(Edge(current_state, DFA_States_size, i, DriverType.CHARSET))
          addNewState(DFANextState, pNFA.pStateTable, pDFA_stableTable, DFA_States_size)
          DFA_States_size++
        }else{
          pDFA_edgeStable.append(Edge(current_state, DFANextStateId, i, DriverType.CHARSET))
        }
      }
    }
    current_state++
  }
  return Graph(graphId, DFA_States_size, pDFA_edgeStable, pDFA_stableTable)
}