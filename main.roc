import Calc

## Run the calculator on each argument, or on some samples when there are none:
##
##     roc main.roc "1 + 2 * 3" "4 / 0"
main! = |args| {
    sources = if args.is_empty() samples else args

    # `echo!` doesn't end the line itself.
    echo!("${Calc.report_all(sources)}\n")
    Ok({})
}

## One input for each way a calculation can end.
samples : List(Str)
samples = [
    "1 + 2 * 3",
    "(1 + 2) * 3",
    "100 / 7 / 2",
    "-(3 - 10)",
    "2 ^ 3",
    "(1 + 2",
    "1 + * 2",
    "3 3",
    "4 / (2 - 2)",
]
