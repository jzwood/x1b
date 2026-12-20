import parser.Parser
import Utils

ParserExtra :: [].{
	is_utf8_alpha : U8 -> Bool
	is_utf8_alpha = |c| Utils.is_between('a', c, 'z') or Utils.is_between('A', c, 'Z')

	is_utf8_digit : U8 -> Bool
	is_utf8_digit = |c| Utils.is_between('0', c, '9')

	whitespace : Parser(Parser.Utf8.Bytes, U8, _)
	whitespace = Parser.Utf8.codeunit_satisfies(Utils.is_whitespace)

	some_whitespace : Parser(Parser.Utf8.Bytes, List(U8), _)
	some_whitespace = Parser.one_or_more(whitespace)

	any_whitespace : Parser(Parser.Utf8.Bytes, List(U8), _)
	any_whitespace = Parser.many(whitespace)

	repeat : Parser(input, a, p), U8 -> Parser(input, List(a), p)
	repeat = |p, n| if (n <= 0) Parser.const([]) else Parser.map2(p, repeat(p, n - 1), |x, xs| xs.append(x))

	expect repeat(Parser.Utf8.codeunit('X'), 3).parse_str("XXX") == Ok([88, 88, 88])
	expect repeat(Parser.Utf8.codeunit('X'), 3).parse_str("XXXT").is_err()

	word_by : (U8 -> Bool) -> Parser(List(U8), Str, _)
	word_by = |predicate| Parser.one_or_more(Parser.Utf8.codeunit_satisfies(predicate)).map(Str.from_utf8_lossy)

	trim : Parser(Parser.Utf8.Bytes, a, _) -> Parser(Parser.Utf8.Bytes, a, _)
	trim = |p| p.between(any_whitespace, any_whitespace)

	trim_start : Parser(Parser.Utf8.Bytes, a, _) -> Parser(Parser.Utf8.Bytes, a, _)
	trim_start = |p| Parser.const(|x| x)
		.skip(any_whitespace)
		.keep(p)

	trim_end : Parser(Parser.Utf8.Bytes, a, _) -> Parser(Parser.Utf8.Bytes, a, _)
	trim_end = |p| Parser.const(|x| x)
		.keep(p)
		.skip(any_whitespace)

	one_grapheme : Parser(Parser.Utf8.Bytes, Str, _)
	one_grapheme = Parser.Utf8.any_codeunit({}).and_then(
		|codeunit| {
			leading_ones = codeunit.bitwise_not().count_leading_zero_bits()
			if leading_ones <= 4 {
				n = if (leading_ones > 1) leading_ones - 1 else 0
				Parser.Utf8.codeunit_satisfies(Utils.is_utf8_continuation_byte)
					|> repeat(n)
					.map(|codeunits| Str.from_utf8_lossy(codeunits.append(codeunit).rev()))
			} else {
				Parser.fail(InvalidUtf8)
			}
		},
	)

	parse_bool : Parser(Parser.Utf8.Bytes, Bool, _)
	parse_bool = Parser.alt(
		Parser.const(True).skip(Parser.Utf8.string("true")),
		Parser.const(False).skip(Parser.Utf8.string("false")),
	)
}
