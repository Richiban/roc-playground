import Token
import Expr

## A recursive-descent parser that turns tokens into an `Expr`.
##
## Grammar, from lowest to highest precedence:
##
##     expr   = term   (("+" | "-") term)*
##     term   = factor (("*" | "/") factor)*
##     factor = number | "-" factor | "(" expr ")"
##
## Each rule takes the remaining tokens and returns the parsed expression
## together with whatever tokens it didn't consume.
Parser := {}.{
    Error : [UnexpectedToken(Str), UnexpectedEnd, TrailingInput(Str)]

    ## What every grammar rule returns: the expression it parsed, plus the
    ## tokens that are still left to parse.
    Step : Try({ expr : Expr, rest : List(Token) }, Error)

    ## Parse a complete token list; leftover tokens are an error.
    parse : List(Token) -> Try(Expr, Error)
    parse = |tokens| {
        { expr, rest } = parse_expr(tokens)?

        match rest {
            [] => Ok(expr)
            [next, ..] => Err(TrailingInput(next.to_str()))
        }
    }

    parse_expr : List(Token) -> Step
    parse_expr = |tokens| {
        { expr, rest } = parse_term(tokens)?
        expr_tail(expr, rest)
    }

    ## Keep folding `+` and `-` into the left-hand side. Building the tree
    ## this way makes the operators left-associative: 1 - 2 - 3 = (1 - 2) - 3.
    expr_tail : Expr, List(Token) -> Step
    expr_tail = |left, tokens| match tokens {
        [Plus, .. as after] => {
            { expr: right, rest } = parse_term(after)?
            expr_tail(Add(left, right), rest)
        }
        [Minus, .. as after] => {
            { expr: right, rest } = parse_term(after)?
            expr_tail(Sub(left, right), rest)
        }
        _ => Ok({ expr: left, rest: tokens })
    }

    parse_term : List(Token) -> Step
    parse_term = |tokens| {
        { expr, rest } = parse_factor(tokens)?
        term_tail(expr, rest)
    }

    term_tail : Expr, List(Token) -> Step
    term_tail = |left, tokens| match tokens {
        [Star, .. as after] => {
            { expr: right, rest } = parse_factor(after)?
            term_tail(Mul(left, right), rest)
        }
        [Slash, .. as after] => {
            { expr: right, rest } = parse_factor(after)?
            term_tail(Div(left, right), rest)
        }
        _ => Ok({ expr: left, rest: tokens })
    }

    parse_factor : List(Token) -> Step
    parse_factor = |tokens| match tokens {
        [Number(n), .. as rest] => Ok({ expr: Num(n), rest })
        [Minus, .. as after] => {
            { expr, rest } = parse_factor(after)?
            Ok({ expr: Neg(expr), rest })
        }
        [LParen, .. as after] => {
            { expr, rest } = parse_expr(after)?
            match rest {
                [RParen, .. as rest_after_paren] => Ok({ expr, rest: rest_after_paren })
                [other, ..] => Err(UnexpectedToken(other.to_str()))
                [] => Err(UnexpectedEnd)
            }
        }
        [other, ..] => Err(UnexpectedToken(other.to_str()))
        [] => Err(UnexpectedEnd)
    }
}

# A small helper so the tests below read as "source in, tree out".
# Token lists are written out by hand here, so this module's tests don't
# depend on the lexer.
parses_to : List(Token), Str -> Bool
parses_to = |tokens, expected|
    match Parser.parse(tokens) {
        Ok(expr) => expr.to_str() == expected
        Err(_) => False
    }

expect parses_to([Number(1), Plus, Number(2), Star, Number(3)], "(1 + (2 * 3))")

expect parses_to([Number(1), Minus, Number(2), Minus, Number(3)], "((1 - 2) - 3)")

expect parses_to([LParen, Number(1), Plus, Number(2), RParen, Star, Number(3)], "((1 + 2) * 3)")

expect parses_to([Minus, Minus, Number(5)], "--5")

expect Parser.parse([]) == Err(UnexpectedEnd)

expect Parser.parse([LParen, Number(1)]) == Err(UnexpectedEnd)

expect Parser.parse([Number(1), Number(2)]) == Err(TrailingInput("2"))

expect Parser.parse([Star, Number(2)]) == Err(UnexpectedToken("*"))
