package compliation_experiment4
import std.fs.*

var emitLoc = 0
var highEmitLoc = 0

// 输出注释
//
// * <comment>
func emitComment(comment : String) {
	//File.writeTo(outputFilePath, "* ${comment}\n".toArray(), openOption: OpenOption.Append)
}


func formatPrintType1(op : String, target : Int64, reg1 : Int64, reg2 : Int64) {
  var str_Left = "${emitLoc}".padLeft(3, padding: " ")
  var str_Right = "${op}".padLeft(5, padding: " ")
  File.writeTo(outputFilePath, "${str_Left}:${str_Right}  ${target},${reg1},${reg2}\n".toArray(), openOption: OpenOption.Append)
}

func formatPrintType2(op : String, target : Int64, reg1 : Int64, reg2 : Int64) {
  var str_Left = "${emitLoc}".padLeft(3, padding: " ")
  var str_Right = "${op}".padLeft(5, padding: " ")
  File.writeTo(outputFilePath, "${str_Left}:${str_Right}  ${target},${reg1}(${reg2})\n".toArray(), openOption: OpenOption.Append)
}

// 寄存器间的操作(register only)，不含注释的输出
//
// <emitLoc>: <op> <target>,<reg1>,<reg2>
func emitRO(op : String, target : Int64, reg1 : Int64, reg2 : Int64) {
  formatPrintType1(op, target, reg1, reg2)
	emitLoc++
	if (highEmitLoc < emitLoc) {
		highEmitLoc = emitLoc
	}
}

// 寄存器和内存的操作(register & memory)，不含注释的输出
//
// <emitLoc>: <op> <target>,<offset>(<base>)
func emitRM(op : String, target : Int64, offset : Int64, base : Int64) {
  formatPrintType2(op, target, offset, base)
	emitLoc++
	if (highEmitLoc < emitLoc) {
		highEmitLoc = emitLoc
	}
}

// 寄存器和内存的操作，但引用内存中的绝对地址
func emitAbsRM(op : String, target : Int64, loc : Int64) {
  formatPrintType2(op, target, loc-(emitLoc+1), PROGRAM_COUNTER)
	emitLoc++
	if (highEmitLoc < emitLoc) {
		highEmitLoc = emitLoc
	}
}

// 留出特定长度的汇编代码空间，并返回跳过前的输出位置
func emitSkip(len : Int64) : Int64 {
	var i = emitLoc
	emitLoc += len
	if (highEmitLoc < emitLoc) {
		highEmitLoc = emitLoc
	}
	return i
}

// 回填
func emitBackup(loc : Int64) {
	if (loc > highEmitLoc) {
		emitComment("BUG in emitBackup") // 不能回填到没达到的
	}
	emitLoc = loc
}

// 恢复
func emitRestore() {
	emitLoc = highEmitLoc
}