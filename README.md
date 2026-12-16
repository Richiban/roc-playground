# Roc calculator

A small integer calculator written for Roc 0.1.0 (the new compiler).
It takes text like `(1 + 2) * 3`, turns it into tokens, then builds a syntax
tree and evaluates it.

Suggested reading order:

1. `Token.roc`: a nominal tag-union type with methods, and a hand-written `is_eq`
2. `Lexer.roc`: `var`/`for` locals, byte literals, and `?` for early return
3. `Expr.roc`: a recursive type, string interpolation, and or-patterns in `match`
4. `Parser.roc`: recursive descent with list patterns (`[Plus, .. as rest]`) and type aliases
5. `Eval.roc`: tree-walking evaluation with an error in the return type
6. `Calc.roc`: ties the stages together and wraps each stage's errors
7. `main.roc`: the app, which reports on each argument, or on some samples
   when there are none

Every file but `main.roc` ends with top-level `expect`s, which are its tests.

```
roc main.roc                    # run it on the samples
roc main.roc "6 * 7" "1 / 0"    # or on your own (a `--` would be passed on too)
roc build main.roc --output=out\calc.exe
roc test main.roc               # runs every test, since main imports Calc, which imports the rest
roc test Parser.roc             # just the parser, plus the modules it imports
```

`main.roc` has no header, so it runs on Roc's built-in default platform, whose
`echo!` doesn't end the line itself. `../nanyx` is a Nanyx port of this, and
`../time-both.ps1` compares the two.
