package compilation_experiment1

class regularExpression {
  let regularId: Int64
  let name: String
  let operatorSymbol: Rune      //正则运算符，共有7种：‘=’, ‘~’，‘-’, ‘|’，‘.’, ‘*’,  ‘+’,  ‘?’ 
  let operandId1: Int64         //左操作数
  let operandId2: Int64        //右操作数
  let type1: OperandType        //左操作数的类型
  let type2: OperandType        //右操作数的类型
  let resultType: OperandType   //运算结果的类型
  let category: LexemeCategory  // 词的category属性值
  let pNFA: Graph               //对应的NFA

  public init(regularId: Int64, name: String , operatorSymbol: Rune , 
  operandId1: Int64, operandId2: Int64, 
  type1: OperandType, type2: OperandType, 
  resultType: OperandType, category: LexemeCategory, 
  pNFA: Graph) {
    this.regularId = regularId
    this.name = name
    this.operatorSymbol = operatorSymbol
    this.operandId1 = operandId1
    this.operandId2 = operandId2
    this.type1 = type1
    this.type2 = type2
    this.resultType = resultType
    this.category = category
    this.pNFA = pNFA
  }
}  