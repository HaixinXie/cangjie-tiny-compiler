package compilation_experiment1
import std.collection.*

// 生成单个字符特殊符号的字符集
func generateSingleSpecialSymbolCharSet(): UInt32 {
    let singleWordSpecialSymbol = ArrayList<Rune>([r'+', r'-', r'*', r'/', r'=', r'<', r'>', r'(', r')', r';'])
    let length = singleWordSpecialSymbol.size
    var charsetId: UInt32 = union(singleWordSpecialSymbol[0], singleWordSpecialSymbol[1])
    for(i in 2..length){
        charsetId = union(charsetId, singleWordSpecialSymbol[i])
    }
    return charsetId
}

// 生成数字的字符集
func generateNumberCharSet(): UInt32 {
    return range(r'0', r'9')
}

// 生成所有字母的字符集
func generateLetterNFA(): UInt32 {
    let lowerLetterId = range(r'a', r'z')
    let upperLetterId = range(r'A', r'Z')
    let letterId = union(lowerLetterId, upperLetterId)
    return letterId
}

// 生成单个特殊符号的NFA
func generateSingleSpecialSymbolNFA(): Graph {
    let singleWordSpecialSymbolCharsetId = generateSingleSpecialSymbolCharSet()
    let resultNFA = generateBasicNFA(DriverType.CHARSET, singleWordSpecialSymbolCharsetId)
    setMatchState(resultNFA, LexemeCategory.SPECIAL_SYMBOL)
    return resultNFA
}

// 生成所有特殊符号的NFA
func generateSpecialSymbolNFA(): Graph {
    let singleWordSpecialSymbolNFA = generateSingleSpecialSymbolNFA()
    let NFA1 = generateBasicNFA(DriverType.CHAR, UInt32(r':'))
    let NFA2 = generateBasicNFA(DriverType.CHAR, UInt32(r'='))
    let NFA3 = product(NFA1, NFA2)
    setMatchState(NFA3, LexemeCategory.SPECIAL_SYMBOL)
    let resultNFA = union(singleWordSpecialSymbolNFA, NFA3)
    return resultNFA
}

// 生成数字的NFA
func generateNumberNFA(): Graph {
    let digitId = generateNumberCharSet()
    let digitNFA = generateBasicNFA(DriverType.CHARSET, digitId)
    let resultNFA = plusClosure(digitNFA)
    setMatchState(resultNFA, LexemeCategory.NUMBER)
    return resultNFA
}

// 生成IDENTIFIER的NFA
func generateIdNFA(): Graph {
    let letterId = generateLetterNFA()
    let letterNFA = generateBasicNFA(DriverType.CHARSET, letterId)
    let resultNFA = plusClosure(letterNFA)
    setMatchState(resultNFA, LexemeCategory.IDENTIFIER)
    return resultNFA
}

// 生成注释的NFA
func generateCommentNFA(): Graph {
    let allSymbolCharsetId = range(Rune(0), Rune(1114111))
    let allSymbolMinusBraceCharsetId = difference(allSymbolCharsetId, r'{')
    let NFA1 = generateBasicNFA(DriverType.CHAR, UInt32(r'{'))
    let NFA2 = generateBasicNFA(DriverType.CHARSET, allSymbolMinusBraceCharsetId)
    let NFA3 = closure(NFA2)
    let NFA4 = generateBasicNFA(DriverType.CHAR, UInt32(r'}'))
    let NFA5 = product(NFA1, NFA3)
    let resultNFA = product(NFA5, NFA4)
    setMatchState(resultNFA, LexemeCategory.COMMENT)
    return resultNFA
}

// 生成保留字的NFA
// 由于性质都差不多，这里只用一个保留字举例
func generateReservedWordNFA(): Graph {
    let NFA1 = generateBasicNFA(DriverType.CHAR, UInt32(r'i'))
    let NFA2 = generateBasicNFA(DriverType.CHAR, UInt32(r'f'))
    let resultNFA = product(NFA1, NFA2)
    setMatchState(resultNFA, LexemeCategory.RESERVED_WORD)
    return resultNFA
}

// 生成空白符的NFA
func generateBlankNFA(): Graph {
    let chartSetid1 = union(r' ', r'\t')
    let chartSetid2 = union(r'\r', r'\n')
    let chartSetid3 = union(chartSetid1, chartSetid2)
    let chartSetid4 = union(chartSetid3, r'\b')
    let resultNFA = generateBasicNFA(DriverType.CHARSET, chartSetid4)
    setMatchState(resultNFA, LexemeCategory.WHITESPACE)
    return resultNFA
}

// Tiny语言词法DFA生成测试函数
func test2(): Unit {
    let singleSymbolNFA = generateSpecialSymbolNFA()
    let numberNFA = generateNumberNFA()
    let idNFA = generateIdNFA()
    let commentNFA = generateCommentNFA()
    let reservedWordNFA = generateReservedWordNFA()
    let blankNFA = generateBlankNFA()
    let NFA1 = union(singleSymbolNFA, numberNFA)
    let NFA2 = union(idNFA, commentNFA)
    let NFA3 = union(NFA1, NFA2)
    let NFA4 = union(NFA3, reservedWordNFA)
    let resultNFA = union(NFA4, blankNFA)
    println("Tiny Language Lexical DFA:")
    printGraph(resultNFA)
    let dfa = NFA_to_DFA(resultNFA)
    println("Tiny Language Lexical DFA:")
    printGraph(dfa)
}