import parser.Parser

ParserExtra :: [].{
	is_between : a, a, a -> Bool where [a.is_lte : a, a -> Bool]
	is_between = |a, b, c| a.is_lte(b) and b.is_lte(c)

	is_whitespace : U8 -> Bool
	is_whitespace = |chr| chr == ' ' or chr == '\t' or chr == '\n'

	whitespace : Parser(Parser.Utf8.Bytes, U8, _)
	whitespace = Parser.Utf8.codeunit_satisfies(is_whitespace)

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
	# export function wordBy(
	# predicate: (grapheme: P.Grapheme) => boolean,
	# ): Parser<string> {
	# return P.map(P.oneOrMore(P.satisfy(predicate)), join);
	# }
}
