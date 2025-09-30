package compliation_experiment2

class Cell {
    let nonTerminalSymbol: NonTerminalSymbol
    let terminalSymbol: TerminalSymbol
    let production: Production

    init(nonTerminalSymbol: NonTerminalSymbol, terminalSymbol: TerminalSymbol, production: Production) {
      this.nonTerminalSymbol = nonTerminalSymbol
      this.terminalSymbol = terminalSymbol
      this.production = production
    }
}