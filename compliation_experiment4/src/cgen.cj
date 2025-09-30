package compliation_experiment4

const PROGRAM_COUNTER = 7 // 程序计数器寄存器
const MEMORY_POINTER = 6  // 临时内存访问寄存器 / 地址寄存器
const GLOBAL_POINTER = 5  // 变量寄存器
const ACCUMULATOR1 = 0    // 累加器寄存器
const ACCUMULATOR2 = 1    // 累加器寄存器

var tmpOffset = 0

func CodeGen(tree : treeNode) {
	// 初始化
	emitRM("LD", MEMORY_POINTER, 0, ACCUMULATOR1)
	emitComment("Load maxaddress from location 0")
	emitRM("ST", ACCUMULATOR1, 0, ACCUMULATOR1)
	emitComment("Clear location 0")
	// 对根节点开始遍历，生成代码
	cGen(tree)
	// 结束
	emitRO("HALT", 0, 0, 0)
}

func cGen(t : treeNode) : Unit {
	if (t.name == "NULL") {
		return
	}
	match (t.nodeKind) {
    case StmtK =>
      genStmt(t)
    case ExpK =>
      genExp(t)
    case _ => ()
	}
  var t_sibling =  t.sibling.getOrDefault({ => treeNodeNull})
	cGen(t_sibling)
}

// 对一个语句节点，生成代码
func genStmt(t : treeNode) {
  var savedLoc1 : Int64
  var savedLoc2 : Int64
  var currentLoc : Int64
	match (t.stmt) {
	case IfK =>
		// if <expr> then <stmt1> else <stmt2> end
		// 或 if <expr> then <stmt1> end
		if (TraceCode == TRUE) {
      emitComment("-> if")
    }
    var p1 : treeNode
    var p2 : treeNode
    var p3 : treeNode
    p1 = t.child[0]
    p2 = t.child[1]
    if(t.child.size > 2) {
      p3 = t.child[2]
    } else {
      p3 = treeNodeNull
    }
		
		// 生成条件表达式的代码
		cGen(p1)
		// 空一个跳转 stmt1 末尾的位置
		savedLoc1 = emitSkip(1)
		emitComment("if: jump to else belongs here")
		// 生成 stmt1 的代码
		cGen(p2)
		// 空一个指令，供跳转到 stmt2 结束
		savedLoc2 = emitSkip(1)
		emitComment("if: jump to end belongs here")
		// 获得 stmt2 的开始位置
		currentLoc = emitSkip(0)
		// 回到 expr 判断结束处，写入条件跳转语句
		emitBackup(savedLoc1)
		emitAbsRM("JEQ", ACCUMULATOR1, currentLoc)
		emitComment("if: jmp to else")
		// 回到 stmt2 开始处
		emitRestore()
		// 生成 stmt2 语句的代码
		cGen(p3)
		// 获得 stmt2 结束后的位置
		currentLoc = emitSkip(0)
		// 回到 stmt1 结束处，无条件跳转到 stmt2 结束处
		emitBackup(savedLoc2)
		emitAbsRM("LDA", PROGRAM_COUNTER, currentLoc)
		emitComment("if: jmp to end")
		// 回到 stmt2 结束处
		emitRestore()
		if (TraceCode == TRUE) {
      emitComment("<- if")
    }
	case RepeatK =>
		// repeat <stmt1> until <expr>
		if (TraceCode == TRUE) {
      emitComment("-> repeat")
    }
		var p1 = t.child[0]
		var p2 = t.child[1]
		// 保存循环前的位置
		savedLoc1 = emitSkip(0)
		emitComment("repeat: jump after body comes back here")
		// 执行语句
		cGen(p1)
		// 判断条件
		cGen(p2)
		// 如果符合，跳转到 savedLoc1，即循环前
		emitAbsRM("JEQ", ACCUMULATOR1, savedLoc1)
		if (TraceCode ==TRUE) {
      emitComment("<- repeat")
    }
	case AssignK =>
		// <id> = <expr>
		if (TraceCode == TRUE) {
      emitComment("-> assign")
    }
		// 计算表达式的值，存入 ACCUMULATOR1
		cGen(t.child[0])
		// 找到 id 的内存偏移
		var loc = st_lookup(t.name)
		// 将表达式的值存入 id 的内存偏移
		emitRM("ST", ACCUMULATOR1, loc, GLOBAL_POINTER)
		if (TraceCode == TRUE) {
      emitComment("<- assign")
    }
	case ReadK =>
		// read <id>
		if (TraceCode == TRUE) {
      emitComment("-> read")
    }
		// 读取输入，存入 ACCUMULATOR1
		emitRO("IN", ACCUMULATOR1, 0, 0)
		var loc = st_lookup(t.name)
		// 将输入的值存入 id 的内存偏移
		emitRM("ST", ACCUMULATOR1, loc, GLOBAL_POINTER)
		if (TraceCode == TRUE) {
      emitComment("<- read")
    }
	case WriteK =>
		if (TraceCode == TRUE) {
      emitComment("-> write")
    }
		// 计算表达式的值，存入 ACCUMULATOR1
		cGen(t.child[0])
		// 将 ACCUMULATOR1 的值输出
		emitRO("OUT", ACCUMULATOR1, 0, 0)
		if (TraceCode == TRUE) {
      emitComment("<- write")
    }
  case _ =>
    emitComment("BUG Unknown stmt")
	}
}

func genExp(t : treeNode) {
	match (t.exp) {
	case ConstK =>
		if (TraceCode == TRUE) {
      emitComment("-> Const")
    }
		// 将常量存入 ACCUMULATOR1
		emitRM("LDC", ACCUMULATOR1, t.val, 0)
		emitComment("load const")
		if (TraceCode == TRUE) {
      emitComment("<- Const")
    }
	case IdK =>
		if (TraceCode == TRUE) {
      emitComment("-> Id")
    }
		// 找到 id 的内存偏移
		var loc = st_lookup(t.name)
		// 将该地址对应的值存入 ACCUMULATOR1
		emitRM("LD", ACCUMULATOR1, loc, GLOBAL_POINTER)
		emitComment("load id value")
		if (TraceCode == TRUE) {
      emitComment("<- Id") 
    }
	case OpK =>
		if (TraceCode == TRUE) {
      emitComment("-> Op")
    }
		// 求左子表达式的值，存入 ACCUMULATOR1
		cGen(t.child[0])
		// 将 ACCUMULATOR1 的值存入内存偏移 tmpOffset
		emitRM("ST", ACCUMULATOR1, tmpOffset, MEMORY_POINTER)
		// 将 tmpOffset 加 1，即指向下一个内存偏移（当然后面存的不能重合了）
		tmpOffset--
		emitComment("op: push left")
		// 求右子表达式的值，存入 ACCUMULATOR1
		cGen(t.child[1])
		tmpOffset++
		// 将左子表达式的值存入 ACCUMULATOR2
		emitRM("LD", ACCUMULATOR2, tmpOffset, MEMORY_POINTER)
		emitComment("op: load left")
		match (t.op) {
		case PLUS =>
			// AC1 = AC2 + AC1
			emitRO("ADD", ACCUMULATOR1, ACCUMULATOR2, ACCUMULATOR1)
			emitComment("op +")
		case MINUS=>
			// AC1 = AC2 - AC1
			emitRO("SUB", ACCUMULATOR1, ACCUMULATOR2, ACCUMULATOR1)
			emitComment("op -")
		case TIMES=>
			// AC1 = AC2 * AC1
			emitRO("MUL", ACCUMULATOR1, ACCUMULATOR2, ACCUMULATOR1)
			emitComment("op *")
		case OVER=>
			// AC1 = AC2 / AC1
			emitRO("DIV", ACCUMULATOR1, ACCUMULATOR2, ACCUMULATOR1)
			emitComment("op /")
		case LT=>
			// AC1 = AC2 - AC1
			emitRO("SUB", ACCUMULATOR1, ACCUMULATOR2, ACCUMULATOR1)
			emitComment("op <")
			// 若 AC1<AC2（新 AC1<0），则往后跳两个指令
			emitRM("JLT", ACCUMULATOR1, 2, PROGRAM_COUNTER)
			emitComment("br if true")
			// 若 AC1>=AC2，则 AC1=0
			emitRM("LDC", ACCUMULATOR1, 0, ACCUMULATOR1)
			emitComment("false case")
			// 无条件跳一条指令
			emitRM("LDA", PROGRAM_COUNTER, 1, PROGRAM_COUNTER)
			emitComment("unconditional jmp")
			// 若 AC1<AC2，则 AC1=1
			emitRM("LDC", ACCUMULATOR1, 1, ACCUMULATOR1)
			emitComment("true case")
		case EQ=>
			emitRO("SUB", ACCUMULATOR1, ACCUMULATOR2, ACCUMULATOR1)
			emitComment("op ==")
			emitRM("JEQ", ACCUMULATOR1, 2, PROGRAM_COUNTER)
			emitComment("br if true")
			emitRM("LDC", ACCUMULATOR1, 0, ACCUMULATOR1)
			emitComment("false case")
			emitRM("LDA", PROGRAM_COUNTER, 1, PROGRAM_COUNTER)
			emitComment("unconditional jmp")
			emitRM("LDC", ACCUMULATOR1, 1, ACCUMULATOR1)
			emitComment("true case")
		case _ =>
			emitComment("BUG Unknown operator")
		}
		if (TraceCode == TRUE) {
      emitComment("<- Op")
    }
  case _ => 
    emitComment("BUG Unknown expression")
	}
}