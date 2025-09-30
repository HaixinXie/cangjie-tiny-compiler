package compliation_experiment4

var tokenString : String = ""

var EOF = Rune(UInt32(0))

// DFA的状态
enum StateType {
  START | INASSIGN | INCOMMENT | INNUM | INID | DONE
}

var pos = 0
var EOF_flag = FALSE

func getNextChar() : Rune {
  if( pos >= sourceRuneArray.size - 1 ) {
    EOF_flag = TRUE
    return EOF
  }
  var ch = sourceRuneArray[pos]
  pos++
  return ch
}

func ungetNextChar() {
  if (EOF_flag == FALSE) {
    pos--
  }
}

struct reservedWord {
  var str : String
  var tokenType : TokenType

  public init(str : String, tokenType : TokenType) {
    this.str = str
    this.tokenType = tokenType
  }
}

let reservedWords = [
  reservedWord("if", TokenType.IF),
  reservedWord("then", TokenType.THEN),
  reservedWord("else", TokenType.ELSE),
  reservedWord("end", TokenType.END),
  reservedWord("repeat", TokenType.REPEAT),
  reservedWord("until", TokenType.UNTIL),
  reservedWord("read", TokenType.READ),
  reservedWord("write", TokenType.WRITE)
]

func reservedLookup (s : String) : TokenType {
  for (rw in reservedWords) {
    if (rw.str == s) {
      return rw.tokenType
    }
  }
  return TokenType.ID
}

func isAlpha(ch : Rune) : Bool {
  return (ch >= r'a' && ch <= r'z') || (ch >= r'A' && ch <= r'Z')
}

func isDigit(ch : Rune) : Bool {
  return ch >= r'0' && ch <= r'9'
}

func isStateDone(state : StateType) : Bool {
  match (state) {
    case StateType.DONE => return true
    case _ => return false
  }
}

func isTokenTypeENDFILE(tokenType : TokenType) : Bool {
  match (tokenType) {
    case TokenType.ENDFILE => return true
    case _ => return false
  }
}

func isTokenTypeID(tokenType : TokenType) : Bool {
  match (tokenType) {
    case TokenType.ID => return true
    case _ => return false
  }
}

func getToken() : TokenType { 
  // var tokenStringIndex = 0
  tokenString = ""
  var currentToken : TokenType = TokenType.ERROR
  var state = StateType.START
  var save = 0
  while(!isStateDone(state)) {
    var ch = getNextChar()
    
    // println(ch)
    // println(UInt32(ch))
    save = TRUE
    match (state) {
      case StateType.START => 
        if(isDigit(ch)) {
          state = StateType.INNUM
        } 
        else if(isAlpha(ch)) {
          state = StateType.INID
        } 
        else if (ch == r':'){
          state = StateType.INASSIGN;
        }
        else if ((ch == r' ') || (ch == r'\t') || (ch == r'\n') || (ch == r'\r')){
          save = FALSE;
          if(ch == r'\n') {
            lineno++
          }
        }
        else if (ch == r'{')
        { 
          save = FALSE;
          state = StateType.INCOMMENT;
        } 
        else {
          state = StateType.DONE;
          match(ch) {
            case r'=' => 
              currentToken = TokenType.EQ
            case r'<' => 
              currentToken = TokenType.LT
            case r'(' => 
              currentToken = TokenType.LPAREN
            case r')' => 
              currentToken = TokenType.RPAREN
            case r'+' => 
              currentToken = TokenType.PLUS
            case r'-' => 
             currentToken = TokenType.MINUS
            case r'*' => 
              currentToken = TokenType.TIMES
            case r'/' => 
              currentToken = TokenType.OVER
            case r';' => 
              currentToken = TokenType.SEMI
            case EOF =>
              save = FALSE
              currentToken = TokenType.ENDFILE
          }
        }
      case StateType.INCOMMENT => 
        save = FALSE
        if (ch == EOF) {
          state = StateType.DONE
          currentToken = TokenType.ENDFILE
        } else if (ch == r'}') {
          state = StateType.START
        } else if (ch == r'\n') {
          lineno++
        }
      case StateType.INASSIGN => 
        state = StateType.DONE
        if (ch == r'=') {
          currentToken = TokenType.ASSIGN
        } 
        else {
          ungetNextChar()
          save = FALSE
          currentToken = TokenType.ERROR
        }
      case StateType.INNUM => 
        if (!isDigit(ch)) {
          ungetNextChar()
          save = FALSE
          state = StateType.DONE
          currentToken = TokenType.NUM
        }
      case StateType.INID => 
        if (!isAlpha(ch)) {
          ungetNextChar()
          save = FALSE
          state = StateType.DONE
          currentToken = TokenType.ID
        }
      case _ => 
        state = StateType.DONE
        currentToken = TokenType.ERROR
    }
    if (save == TRUE) {
      tokenString += ch.toString()
    }
    if (isStateDone(state)) {
      if(isTokenTypeID(currentToken)) {
        currentToken = reservedLookup(tokenString)
      }
    }
  }
  if (TraceScan == TRUE) {
    printToken(currentToken, tokenString)
    printTokenToFile(currentToken, tokenString)
  }
  // printToken(currentToken, tokenString)
  return currentToken
}



