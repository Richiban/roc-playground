## The abstract syntax tree for an arithmetic expression.
##
## `Expr` is recursive: most variants hold further `Expr`s inside them.
Expr := [
    Num(I64),
    Neg(Expr),
    Add(Expr, Expr),
    Sub(Expr, Expr),
    Mul(Expr, Expr),
    Div(Expr, Expr),
].{
    ## Print the tree fully parenthesised, which makes precedence and
    ## associativity visible. Handy for testing the parser.
    to_str : Expr -> Str
    to_str = |expr| match expr {
        Num(n) => n.to_str()
        Neg(inner) => "-${inner.to_str()}"
        Add(a, b) => binary(a, "+", b)
        Sub(a, b) => binary(a, "-", b)
        Mul(a, b) => binary(a, "*", b)
        Div(a, b) => binary(a, "/", b)
    }

    binary : Expr, Str, Expr -> Str
    binary = |a, op, b| "(${a.to_str()} ${op} ${b.to_str()})"

    is_eq : Expr, Expr -> Bool
    is_eq = |a, b| a.to_str() == b.to_str()

    ## How many numbers appear in the expression.
    count_numbers : Expr -> U64
    count_numbers = |expr| match expr {
        Num(_) => 1
        Neg(inner) => count_numbers(inner)
        Add(a, b) | Sub(a, b) | Mul(a, b) | Div(a, b) => count_numbers(a) + count_numbers(b)
    }
}

expect Expr.to_str(Add(Num(1), Mul(Num(2), Num(3)))) == "(1 + (2 * 3))"
expect Expr.to_str(Neg(Sub(Num(4), Num(5)))) == "-(4 - 5)"

expect Expr.count_numbers(Div(Neg(Num(1)), Add(Num(2), Num(3)))) == 3
