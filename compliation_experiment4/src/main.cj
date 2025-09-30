package compliation_experiment4
import std.fs.*
import std.collection.*

const NO_PARSE = FALSE
const NO_ANALYZE = FALSE
const NO_CODE = FALSE

let source : Path = Path("./SAMPLE.TNY")
var allByteArray = File.readFrom(source)
var sourceRuneArray = String.fromUtf8(allByteArray).toRuneArray()

let tokensSavePath : Path = Path("./sampleTokens.txt")
let outputFilePath : Path = Path("./SAMPLE.TM")

var lineno = 1

var TraceScan = TRUE
var TraceParse = TRUE
var TraceAnalyze = TRUE
var TraceCode = FALSE

var Error = FALSE;

main(): Int64 {
    if(File.exists(tokensSavePath)) {
        File.delete(tokensSavePath)
    }
    var tokensSavePathFile = File.create(tokensSavePath)
    tokensSavePathFile.close()
    if(File.exists(outputFilePath)) {
        File.delete(outputFilePath)
    }
    var outputFile = File.create(outputFilePath)
    outputFile.close()

    if(NO_PARSE == TRUE) {
        while(!isTokenTypeENDFILE(getToken())) {}
    } else {
        var syntaxTree = parse()
        if (TraceParse == TRUE) {
            printTree(syntaxTree);
        }
        if(NO_ANALYZE == FALSE) {
            if(Error == FALSE) {
                if(TraceAnalyze == TRUE) {
                    println("Building Symbol Table...")
                    buildSymtab(syntaxTree)
                }
                if(TraceAnalyze == TRUE) {
                    println("Checking Types...")
                    typeCheck(syntaxTree)
                }
                if(TraceAnalyze == TRUE) {
                    println("Type Checking Finished")
                }
            }
        }
        if(NO_CODE == FALSE) {
            if(Error == FALSE) {
                CodeGen(syntaxTree)
            }
        }
    }
    return 0
}