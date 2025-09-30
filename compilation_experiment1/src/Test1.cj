package compilation_experiment1

func test1(): Unit {
    // 1. 生成基本 NFA，匹配字符 'a' 
    let nfa_a = generateBasicNFA(DriverType.CHAR, UInt32(r'a'))
    println("Basic NFA for 'a':")
    printGraph(nfa_a)

    // 2. 生成基本 NFA，匹配字符 'b'
    let nfa_b = generateBasicNFA(DriverType.CHAR, UInt32(r'b'))
    println("Basic NFA for 'b':")
    printGraph(nfa_b)

    // 3. 并运算 (a|b)
    let nfa_union_nfb = union(nfa_a, nfa_b)
    println("Union NFA for (a|b):")
    printGraph(nfa_union_nfb)

    // 4. 闭包运算 ((a|b)*)
    let nfa_union_nfb_closure = closure(nfa_union_nfb)
    println("Closure NFA for ((a|b)*):")
    printGraph(nfa_union_nfb_closure)

    // 5. 连接运算 ((a|b)*abb)
    let nfa_union_nfb_closure_a = product(nfa_union_nfb_closure, nfa_a)
    let nfa_union_nfb_closure_a_b = product(nfa_union_nfb_closure_a, nfa_b)
    let nfa_union_nfb_closure_a_b_b = product(nfa_union_nfb_closure_a_b, nfa_b)
    let dfa_union_nfb_closure_a_b_b = NFA_to_DFA(nfa_union_nfb_closure_a_b_b)
    println("Concat NFA for ((a|b)*abb):")

    // 6. NFA -> DFA
    printGraph(nfa_union_nfb_closure_a_b_b)
    println("DFA for ((a|b)*abb):")
    printGraph(dfa_union_nfb_closure_a_b_b)

    // 测试字符串
    let testStrings = [
        "abb",      // ✅ 符合
        "aabb",     // ✅ 符合
        "bababb",   // ✅ 符合
        "aaaabb",   // ✅ 符合
        "babababb", // ✅ 符合
        "aab",      // ❌ 不符合
        "ba",       // ❌ 不符合
        "abbba",    // ❌ 不符合
        "abcabb",   // ❌ 不符合
        ""          // ❌ 不符合
    ]

    // 遍历测试
    for (testString in testStrings) {
        let result = matchInGraph(dfa_union_nfb_closure_a_b_b, testString)
        println("输入: ${testString}, 匹配结果: ${result}")
    }
}