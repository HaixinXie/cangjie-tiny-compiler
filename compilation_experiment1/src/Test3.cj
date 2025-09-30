package compilation_experiment1
import std.collection.*

func test3(): Unit {
    let singleSymbolNFA = generateSpecialSymbolNFA()
    let numberNFA = generateNumberNFA()
    let idNFA = generateIdNFA()
    let commentNFA = generateCommentNFA()
    let blankNFA = generateBlankNFA()
    let NFA1 = union(singleSymbolNFA, numberNFA)
    let NFA2 = union(idNFA, commentNFA)
    let NFA3 = union(NFA1, NFA2)
    let resultNFA = union(NFA3, blankNFA)
    println("Tiny Language Lexical DFA:")
    printGraph(resultNFA)
    let dfa = NFA_to_DFA(resultNFA)
    println("Tiny Language Lexical DFA:")
    printGraph(dfa)
    let testString1 = '''
{ Sample program in TINY language - computes factorial}
read x; { input an integer }
if 0 < x then { don't compute if x <= 0 }
    fact123 := 1;
    repeat
        fact := fact * x;
        x := x - 1
    until x = 0;
    write fact  { output factorial of x }
end'''
    lexicalAnalysis(dfa, testString1)
    
//     let testString2 = '''
// { Tiny Language Example: Compute Fibonacci(n) }
// read n;   { Read user input n }
// if n < 2 then
//     write n  { If n < 2, directly output n }
// else
//     { Compute Fibonacci(n) }
//     a := 0;
//     b := 1;
//     i := 2;
//     while i <= n do
//     begin
//         temp := a + b;
//         a := b;
//         b := temp;
//         i := i + 1
//     end;
//     write b   { Output Fibonacci(n) }
// end
// '''
//     lexicalAnalysis(dfa, testString2)
}