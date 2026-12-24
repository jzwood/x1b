import parser.Parser
import parser.Parser.Utf8 exposing [Bytes, utf8, codeunit, codeunit_satisfies, string]
import Utils

ParserExtra :: [].{
	is_utf8_alpha : U8 -> Bool
	is_utf8_alpha = |c| Utils.is_between('a', c, 'z') or Utils.is_between('A', c, 'Z')

	is_utf8_digit : U8 -> Bool
	is_utf8_digit = |c| Utils.is_between('0', c, '9')

	whitespace : Parser(Bytes, U8, _)
	whitespace = codeunit_satisfies(Utils.is_whitespace)

	some_whitespace : Parser(Bytes, List(U8), _)
	some_whitespace = Parser.one_or_more(whitespace)

	any_whitespace : Parser(Bytes, List(U8), _)
	any_whitespace = Parser.many(whitespace)

	repeat : Parser(input, a, p), U8 -> Parser(input, List(a), p)
	repeat = |p, n| if (n <= 0) Parser.const([]) else Parser.map2(p, repeat(p, n - 1), |x, xs| xs.append(x))

	expect repeat(codeunit('X'), 3).parse_str("XXX") == Ok([88, 88, 88])
	expect repeat(codeunit('X'), 3).parse_str("XXXT").is_err()

	word_by : (U8 -> Bool) -> Parser(List(U8), Str, _)
	word_by = |predicate| Parser.one_or_more(codeunit_satisfies(predicate)).map(Str.from_utf8_lossy)

	trim : Parser(Bytes, a, _) -> Parser(Bytes, a, _)
	trim = |p| p.between(any_whitespace, any_whitespace)

	trim_start : Parser(Bytes, a, _) -> Parser(Bytes, a, _)
	trim_start = |p| Parser.const(|x| x)
		.skip(any_whitespace)
		.keep(p)

	trim_end : Parser(Bytes, a, _) -> Parser(Bytes, a, _)
	trim_end = |p| Parser.const(|x| x)
		.keep(p)
		.skip(any_whitespace)

	parse_bool : Parser(Bytes, Bool, _)
	parse_bool = Parser.alt(
		Parser.const(True).skip(string("true")),
		Parser.const(False).skip(string("false")),
	)
}
