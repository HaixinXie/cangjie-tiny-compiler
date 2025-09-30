package compilation_experiment1
import std.collection.*

// 字符集indexId 从0开始
var indexId:UInt32 = 0
// 全局字符集表
var pCharSetTable = ArrayList<CharSet>()

class CharSet {
    let indexId: UInt32    // 字符集id
    let segmentId: UInt32  // 字符集中的段id。一个字符集可以包含多个段
    let fromChar: Rune    // 字符集的起始字符
    let toChar: Rune      // 字符集的结束字符

    public init(indexId: UInt32, segmentId: UInt32, fromChar: Rune, toChar: Rune) {
        this.indexId = indexId
        this.segmentId = segmentId
        this.fromChar = fromChar
        this.toChar = toChar
    }
}

// 生成新的字符集 ID
func getNewCharSetIndexId(): UInt32 {
  indexId++
  return indexId
}

// ArrayList<CharSet>的比较函数
func comparator(c1: CharSet, c2: CharSet): Ordering{
  if (c1.fromChar > c2.fromChar) {
    return Ordering.GT
  } else if (c1.fromChar < c2.fromChar) {
    return Ordering.LT
  } else {
    return Ordering.EQ
  }
}

// 字符的范围运算
func range(fromChar: Rune, toChar: Rune): UInt32 {
  let indexId = getNewCharSetIndexId()
  pCharSetTable.append(CharSet(indexId, 0,  fromChar,  toChar))
  return indexId
}

// 字符的并运算
func union(c1: Rune, c2: Rune): UInt32 {
  let indexId = getNewCharSetIndexId()
  if(c1 < c2 && UInt32(c1) + 1 == UInt32(c2)){
    pCharSetTable.append(CharSet(indexId, 0,  c1,  c2))
  }else if(c1 > c2 && UInt32(c2) + 1 == UInt32(c1)){
    pCharSetTable.append(CharSet(indexId, 0,  c2,  c1))
  }else if(c1 == c2){
    pCharSetTable.append(CharSet(indexId, 0,  c1,  c1))
  }else{
    pCharSetTable.append(CharSet(indexId, 0,  c1,  c1))
    pCharSetTable.append(CharSet(indexId, 1,  c2,  c2))
  }
  return indexId
}

// 字符集与字符之间的并运算
func union(charSetId:UInt32, c:Rune): UInt32 {
  let indexId = getNewCharSetIndexId()
  var flag:Bool = false
  var segments:UInt32 = 0
  let pCharSetTable_size = pCharSetTable.size
  for (i in 0..pCharSetTable_size){
    if (pCharSetTable[i].indexId == charSetId){
      segments++
      if (pCharSetTable[i].fromChar <= c && c <= pCharSetTable[i].toChar){
        pCharSetTable.append(CharSet(indexId, pCharSetTable[i].segmentId, pCharSetTable[i].fromChar, pCharSetTable[i].toChar))
        flag = true
      }
      else if (UInt32(pCharSetTable[i].fromChar) == UInt32(c)+1){
        pCharSetTable.append(CharSet(indexId, pCharSetTable[i].segmentId, c, pCharSetTable[i].toChar))
        flag = true
      }
      else if (UInt32(pCharSetTable[i].toChar)+1 == UInt32(c)){
        pCharSetTable.append(CharSet(indexId, pCharSetTable[i].segmentId, pCharSetTable[i].fromChar, c))
        flag = true
      }else {
        pCharSetTable.append(CharSet(indexId, pCharSetTable[i].segmentId, pCharSetTable[i].fromChar, pCharSetTable[i].toChar))
      }
    }
  }
  if (!flag) {
    pCharSetTable.append(CharSet(indexId, segments, c, c))
  }
  return indexId
}

// 字符集与字符集之间的并运算
func union(charSetId1:UInt32, charSetId2:UInt32): UInt32 {
  let indexId = getNewCharSetIndexId()
  var tempCharSetTable = ArrayList<CharSet>()
  var len:Int64 = 0
  for (i in pCharSetTable){
    if (i.indexId == charSetId1 || i.indexId == charSetId2){
      tempCharSetTable.append(i)
      len++
    }
  }
  tempCharSetTable.sortBy(stable: true, comparator: comparator)
  var segmentCount:UInt32 = 0
  var left:Rune = tempCharSetTable[0].fromChar
  var right:Rune = tempCharSetTable[0].toChar
  for (i in 1..len){
    if(tempCharSetTable[i].fromChar > right){
      pCharSetTable.append(CharSet(indexId, segmentCount, left, right))
      segmentCount++
      left = tempCharSetTable[i].fromChar
      right = tempCharSetTable[i].toChar
    }
    else {
      if(tempCharSetTable[i].toChar > right) {
        right = tempCharSetTable[i].toChar
      }
    }
  }
  pCharSetTable.append(CharSet(indexId, segmentCount, left, right))
  return indexId
}

// 字符集与字符直接的差运算
func difference(charSetId: UInt32 , c: Rune): UInt32 {
  let indexId = getNewCharSetIndexId()
  var segmentCount:UInt32 = 0
  var flag:Bool = true
  let pCharSetTable_size = pCharSetTable.size
  for (i in 0..pCharSetTable_size){
    if (pCharSetTable[i].indexId == charSetId){
      if (pCharSetTable[i].fromChar < c && c < pCharSetTable[i].toChar){
        pCharSetTable.append(CharSet(indexId, segmentCount, pCharSetTable[i].fromChar, Rune(UInt32(c) - 1)))
        segmentCount++
        pCharSetTable.append(CharSet(indexId, segmentCount, Rune(UInt32(c) + 1), pCharSetTable[i].toChar))
        segmentCount++
        flag = false
      }
      else if (pCharSetTable[i].fromChar == c){
        pCharSetTable.append(CharSet(indexId, segmentCount, Rune(UInt32(c) + 1), pCharSetTable[i].toChar))
        segmentCount++
        flag = false
      }
      else if (pCharSetTable[i].toChar == c){
        pCharSetTable.append(CharSet(indexId, segmentCount, pCharSetTable[i].fromChar, Rune(UInt32(c) - 1)))
        segmentCount++
        flag = false
      }
      else {
        pCharSetTable.append(CharSet(indexId, segmentCount, pCharSetTable[i].fromChar, pCharSetTable[i].toChar))
        segmentCount++
      }
    }
  }
  if(flag){
    pCharSetTable.append(CharSet(indexId, segmentCount, c, c))
  }
  return indexId
}

// 打印CharSetTable
func printCharSetTable() {
  println("indexId segmentId fromChar toChar")
  for(i in pCharSetTable){
    println("${i.indexId} ${i.segmentId} ${i.fromChar} ${i.toChar}")
  }
}

// 打印所有字符集
func printAllCharSet() {
  println("indexId segmentId fromChar toChar")
  for(i in pCharSetTable){
    println("${i.indexId} ${i.segmentId} ${i.fromChar} ${i.toChar}")
  }
}

// 打印指定字符集
func printCharSet(indexId: UInt32) {
  println("indexId segmentId fromChar toChar")
  for(i in pCharSetTable){
    if(i.indexId == indexId){
      println("${i.indexId} ${i.segmentId} ${i.fromChar} ${i.toChar}")
    }
  }
}

// 判断字符是否在指定字符集中
func isInCharSet(charSetId: UInt32, c: Rune): Bool {
  for(i in pCharSetTable){
    if(i.indexId == charSetId){
      if(i.fromChar <= c && c <= i.toChar){
        return true
      }
    }
  }
  return false
}