import Lexer
import Parser
import Eval

## The public face of the calculator: source text in, answer out.
##
## Run every test in the project with `roc test Calc.roc`. Because this module
## imports all the others, their `expect`s are run too.
Calc := {}.{
    ## Each stage has its own error type. Wrapping them in a tag per stage
    ## keeps track of where a failure happened.
    Error : [
        LexError([UnexpectedChar(Str)]),
        ParseError(Parser.Error),
        EvalError([DivideByZero]),
    ]

    calculate : Str -> Try(I64, Error)
    calculate = |source| {
        tokens = Lexer.tokenize(source).map_err(|e| LexError(e))?
        expr = Parser.parse(tokens).map_err(|e| ParseError(e))?
        Eval.eval(expr).map_err(|e| EvalError(e))
    }

    ## A human-readable explanation of what went wrong.
    describe_error : Error -> Str
    describe_error = |err| match err {
        LexError(UnexpectedChar(c)) => "I don't know what '${c}' means."
        ParseError(UnexpectedToken(t)) => "I didn't expect '${t}' there."
        ParseError(UnexpectedEnd) => "The expression ended too soon."
        ParseError(TrailingInput(t)) => "Unexpected '${t}' after a complete expression."
        EvalError(DivideByZero) => "You can't divide by zero."
    }

    ## Format the answer (or the error) for one line of input, e.g.
    ## "1 + 2 = 3" or "1 / 0 → You can't divide by zero."
    report : Str -> Str
    report = |source| match calculate(source) {
        Ok(answer) => "${source} = ${answer.to_str()}"
        Err(err) => "${source} → ${describe_error(err)}"
    }

    ## Report on several inputs at once, one per line.
    report_all : List(Str) -> Str
    report_all = |sources| Str.join_with(sources.map(report), "\n")
}

# End-to-end tests: these exercise the lexer, parser and evaluator together.

expect Calc.calculate("1 + 2 * 3") == Ok(7)
expect Calc.calculate("(1 + 2) * 3") == Ok(9)
expect Calc.calculate("100 / 7 / 2") == Ok(7)
expect Calc.calculate("-(3 - 10)") == Ok(7)
expect Calc.calculate("  42  ") == Ok(42)

expect Calc.calculate("2 ^ 3") == Err(LexError(UnexpectedChar("^")))
expect Calc.calculate("(1 + 2") == Err(ParseError(UnexpectedEnd))
expect Calc.calculate("1 + * 2") == Err(ParseError(UnexpectedToken("*")))
expect Calc.calculate("4 / (2 - 2)") == Err(EvalError(DivideByZero))

expect Calc.report("6 * 7") == "6 * 7 = 42"
expect Calc.report("1 / 0") == "1 / 0 → You can't divide by zero."

expect {
    output = Calc.report_all(["1 + 1", "3 3"])
    output == "1 + 1 = 2\n3 3 → Unexpected '3' after a complete expression."
}
