import parser.Parser
import parser.Parser.Utf8 exposing [Bytes, codeunit, codeunit_satisfies, string, utf8]
import ParserExtra
import Dbg

Utf8Extra :: [].{
	length : Parser(Bytes, U64, _)
	length = one_grapheme.sep_by(grapheme_joiner).ignore().many().map(List.len)
	expect Dbg.check(length.parse_str("éèêëēẽ"), Ok(6))
	expect Dbg.check(length.parse_str("🥕🥔🍅"), Ok(3))
	expect Dbg.check(length.parse_str("hello world"), Ok(11))

	one_grapheme_cluster : Parser(Bytes, Str, _)
	one_grapheme_cluster = one_grapheme.sep_by_one_or_more(grapheme_joiner).map(|graphemes| Str.join_with(graphemes, str_zero_width_joiner))

	expect Dbg.check(one_grapheme_cluster.parse_str("X"), Ok("X"))
	expect Dbg.check(one_grapheme_cluster.one_or_more().parse_str("hello"), Ok(["h", "e", "l", "l", "o"]))
	expect Dbg.check(one_grapheme_cluster.parse_str("😎"), Ok("😎"))
	expect Dbg.check(one_grapheme_cluster.one_or_more().parse_str("🥕🥔🍅"), Ok(["🥕", "🥔", "🍅"]))
	expect Dbg.check(one_grapheme_cluster.one_or_more().parse_str("éèêëēẽÉÈÊËĒ"), Ok(["é", "è", "ê", "ë", "ē", "ẽ", "É", "È", "Ê", "Ë", "Ē"]))
	expect one_grapheme_cluster.parse_str("").is_err()
}

is_continuation_byte : U8 -> Bool
is_continuation_byte = |c| c.shr_wrap(6) == 0b10

grapheme_joiner : Parser(Bytes, {}, _)
grapheme_joiner = utf8(u8_zero_width_joiner).ignore()

u8_zero_width_joiner : List(U8)
u8_zero_width_joiner = [226, 128, 141]

str_zero_width_joiner : Str
str_zero_width_joiner = Str.from_utf8_lossy(u8_zero_width_joiner)

one_grapheme : Parser(Bytes, Str, _)
one_grapheme = Parser.Utf8.any_codeunit({}).and_then(
	|codeunit| {
		leading_ones = codeunit.bitwise_not().count_leading_zero_bits()
		if [0, 2, 3, 4].contains(leading_ones) {
			n = if (leading_ones.is_zero()) 0 else leading_ones - 1
			codeunit_satisfies(is_continuation_byte)
				|> ParserExtra.repeat(n)
				.map(|codeunits| Str.from_utf8_lossy(codeunits.append(codeunit).rev()))
		} else {
			Parser.fail(InvalidUtf8)
		}
	},
)

expect one_grapheme.parse_str("").is_err()
