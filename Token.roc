## The smallest meaningful pieces of an arithmetic expression.
##
## Each file in this project is a *type module*: the file `Token.roc` defines a
## nominal type called `Token`, and the block after `.{` holds its methods.
## Methods can be called either as `Token.to_str(tok)` or as `tok.to_str()`.
Token := [
    Number(I64),
    Plus,
    Minus,
    Star,
    Slash,
    LParen,
    RParen,
].{
    ## Render a token the way it would appear in source text.
    to_str : Token -> Str
    to_str = |token| match token {
        Number(n) => n.to_str()
        Plus => "+"
        Minus => "-"
        Star => "*"
        Slash => "/"
        LParen => "("
        RParen => ")"
    }

    ## Nominal types don't get equality for free. Defining `is_eq` is what
    ## lets us write `a == b` on tokens (and on lists of tokens in tests).
    is_eq : Token, Token -> Bool
    is_eq = |a, b| a.to_str() == b.to_str()

    ## Map a single ASCII byte to an operator or parenthesis token, if it is one.
    from_symbol : U8 -> Try(Token, [NotASymbol])
    from_symbol = |byte| match byte {
        '+' => Ok(Plus)
        '-' => Ok(Minus)
        '*' => Ok(Star)
        '/' => Ok(Slash)
        '(' => Ok(LParen)
        ')' => Ok(RParen)
        _ => Err(NotASymbol)
    }
}

# Top-level `expect`s are tests: `roc test Token.roc` runs them.

expect Token.to_str(Number(42)) == "42"
expect Token.to_str(Slash) == "/"

expect Token.from_symbol('*') == Ok(Star)
expect Token.from_symbol('x') == Err(NotASymbol)

expect Number(7) == Number(7)
expect Number(7) != Number(8)
