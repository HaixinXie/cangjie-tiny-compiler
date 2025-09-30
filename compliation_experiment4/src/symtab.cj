package compliation_experiment4
import std.collection.*

struct SymTabItem
{
  public SymTabItem(var refLines : ArrayList<Int64>, var memLoc : Int64) {}
}

// 符号表
var symTab : HashMap<String, SymTabItem> = HashMap<String, SymTabItem>()

// 当前使用的内存位置
var memLoc = 0

// 查找符号表
// 返回内存位置
func st_lookup(name : String) : Int64 {
	if(symTab.contains(name)) {
    return symTab[name].memLoc
  } else {
    return -1
  }
}

// 写入符号表
// 符号名，当前出现行数
func st_insert(name : String, lineNo : Int64) {
  if(symTab.contains(name)) {
    symTab[name].refLines.append(lineNo)
  } else {
    var newArr = ArrayList<Int64>([lineNo])
    symTab.put(name, SymTabItem(newArr, memLoc))
    memLoc ++
  }
}

func printSymTab() {
  println("Variable name\tLocation\tLine Number")
  for((name, item) in symTab) {
    println(name + " " + item.memLoc.toString() + " " + item.refLines.toString())
  }
}