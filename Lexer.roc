import Token

## Turns source text into a list of tokens.
##
## This module shows Roc's imperative-looking escape hatches: `var` declares a
## reassignable local (its name must start with `$`), and `for` loops over a
## list. Both are purely local, so `tokenize` is still a pure function.
Lexer := {}.{
    tokenize : Str -> Try(List(Token), [UnexpectedChar(Str)])
    tokenize = |source| {
        var $tokens = []
        var $digits = [] # bytes of the number currently being read, if any

        for byte in source.to_utf8() {
            if is_digit(byte) {
                $digits = $digits.append(byte)
            } else {
                # Any non-digit ends the current number.
                $tokens = flush_number($tokens, $digits)
                $digits = []

                if !is_space(byte) {
                    token = Token.from_symbol(byte).map_err(|_| UnexpectedChar(char_to_str(byte)))?
                    $tokens = $tokens.append(token)
                }
            }
        }

        Ok(flush_number($tokens, $digits))
    }

    ## If we were in the middle of reading a number, emit it.
    flush_number : List(Token), List(U8) -> List(Token)
    flush_number = |tokens, digits|
        if digits.is_empty() {
            tokens
        } else {
            value = digits.fold(0, |acc, d| acc * 10 + (d - '0').to_i64())
            tokens.append(Number(value))
        }

    is_digit : U8 -> Bool
    is_digit = |byte| byte >= '0' and byte <= '9'

    is_space : U8 -> Bool
    is_space = |byte| byte == ' ' or byte == '\t' or byte == '\n'

    char_to_str : U8 -> Str
    char_to_str = |byte| Str.from_utf8([byte]) ?? "?"
}

expect Lexer.tokenize("") == Ok([])

expect Lexer.tokenize("12+3") == Ok([Number(12), Plus, Number(3)])

expect
    Lexer.tokenize(" (1 - 20) * 300 / 4 ")
    == Ok([LParen, Number(1), Minus, Number(20), RParen, Star, Number(300), Slash, Number(4)])

expect Lexer.tokenize("2 % 3") == Err(UnexpectedChar("%"))
