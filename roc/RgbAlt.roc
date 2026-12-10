RgbAlt := { r : U8, g : U8, b : U8 }.{
	is_eq : _
}

import parser.Parser
import ParserExtra
import Utils

is_hex : U8 -> Bool
is_hex = |codepoint| Utils.is_between('0', codepoint, '9') or Utils.is_between('A', codepoint, 'F') or Utils.is_between('a', codepoint, 'f')

expect is_hex('A') == True
expect is_hex('4') == True
expect is_hex('f') == True
expect is_hex('g') == False

hex_char : Parser(Parser.Utf8.Bytes, U8, _)
hex_char = Parser.Utf8.codeunit_satisfies(is_hex)

expect hex_char.parse_str("F") == Ok(70)

expect hex_char.parse_str("2") == Ok(50)
expect hex_char.parse_str("3") == Ok(51)
expect hex_char.parse_str("K").is_err()

from_hex : Parser(Parser.Utf8.Bytes, Try(RgbAlt, _), _)
from_hex =
	Parser.const(
		|value| match value.rev().map_try(Utils.utf8_hex_to_dec) {
			Ok([r, g, b]) => Ok(to_rgb(r, r, g, g, b, b))
			Ok([r1, r2, g1, g2, b1, b2]) => Ok(to_rgb(r1, r2, g1, g2, b1, b2))
			_ => Err("bad")
		},
	)
		.skip(Parser.maybe(Parser.Utf8.codeunit('#')))
		.keep(ParserExtra.repeat(hex_char, 6).alt(ParserExtra.repeat(hex_char, 3)))

to_rgb : U8, U8, U8, U8, U8, U8 -> RgbAlt
to_rgb = |r1, r2, g1, g2, b1, b2| {
	r = Utils.u8_hex_to_dec([r1, r2]).to_u8_wrap()
	g = Utils.u8_hex_to_dec([g1, g2]).to_u8_wrap()
	b = Utils.u8_hex_to_dec([b1, b2]).to_u8_wrap()
	RgbAlt.{ r, g, b }
}

# expect from_hex.parse_str("#ABC") == Ok([65, 65, 66, 66, 67, 67])
# expect from_hex.parse_str("ABC") == Ok([65, 65, 66, 66, 67, 67])
# expect from_hex.parse_str("123456") == Ok([49, 50, 51, 52, 53, 54])

# export function hexToRGB(hex: string): null | RGB {
# const is3digit = hex.replace("#", "").length === 3;
# const rgb = hex
# .replace("#", "")
# .split("")
# .map((c) => (is3digit ? c + c : c))
# .join("")
# .match(/.{1,2}/g)
# ?.map((rgb) => parseInt(rgb, 16));

# return isRGB(rgb) ? rgb : null;
# }
