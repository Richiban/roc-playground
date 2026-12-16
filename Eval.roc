import Expr

## Evaluates an expression tree down to a single integer.
Eval := {}.{
    ## Division by zero is the only way evaluation can fail, and the type says
    ## so: callers can't get at the I64 without handling `DivideByZero`.
    eval : Expr -> Try(I64, [DivideByZero])
    eval = |expr| match expr {
        Num(n) => Ok(n)
        Neg(inner) => Ok(-(eval(inner)?))
        Add(a, b) => Ok(eval(a)? + eval(b)?)
        Sub(a, b) => Ok(eval(a)? - eval(b)?)
        Mul(a, b) => Ok(eval(a)? * eval(b)?)
        Div(a, b) => {
            numerator = eval(a)?
            denominator = eval(b)?

            if denominator == 0 {
                Err(DivideByZero)
            } else {
                # `//` is integer division, rounding toward zero.
                Ok(numerator // denominator)
            }
        }
    }
}

expect Eval.eval(Num(7)) == Ok(7)

expect Eval.eval(Add(Num(1), Mul(Num(2), Num(3)))) == Ok(7)

expect Eval.eval(Sub(Sub(Num(10), Num(4)), Num(3))) == Ok(3)

expect Eval.eval(Neg(Div(Num(7), Num(2)))) == Ok(-3)

expect Eval.eval(Div(Num(1), Sub(Num(2), Num(2)))) == Err(DivideByZero)

# The error short-circuits even when it's buried deep in the tree.
expect Eval.eval(Add(Num(1), Mul(Num(5), Div(Num(1), Num(0))))) == Err(DivideByZero)
