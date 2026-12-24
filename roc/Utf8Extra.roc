import parser.Parser
import parser.Parser.Utf8 exposing [Bytes, codeunit, codeunit_satisfies, string, utf8]
import ParserExtra

Utf8Extra :: [].{

	is_continuation_byte : U8 -> Bool
	is_continuation_byte = |c| c.shr_wrap(6) == 0b10

	grapheme_joiner : Parser(Bytes, {}, _)
	grapheme_joiner = utf8([226, 128, 141]).ignore()

	length : Parser(Bytes, U64, _)
	length = grapheme_cluster.many().map(|clusters| clusters.len())

	grapheme_cluster : Parser(Bytes, List(Str), _)
	grapheme_cluster = one_grapheme.sep_by(grapheme_joiner)

	one_grapheme : Parser(Bytes, Str, _)
	one_grapheme = Parser.Utf8.any_codeunit({}).and_then(
		|codeunit| {
			leading_ones = codeunit.bitwise_not().count_leading_zero_bits()
			if leading_ones <= 4 {
				n = if (leading_ones > 1) leading_ones - 1 else 0
				codeunit_satisfies(is_continuation_byte)
					|> ParserExtra.repeat(n)
					.map(|codeunits| Str.from_utf8_lossy(codeunits.append(codeunit).rev()))
			} else {
				Parser.fail(InvalidUtf8)
			}
		},
	)
}
