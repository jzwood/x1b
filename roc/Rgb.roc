Rgb := { r : U8, g : U8, b : U8 }.{
	is_eq : _
}

import parser.Parser

is_between : a, a, a -> Bool where [a.is_lte : a, a -> Bool]
is_between = |a, b, c| a.is_lte(b) and b.is_lte(c)

expect is_between(1, 2, 3) == True
expect is_between('a', 'b', 'c') == True
expect is_between(0, 0, 0) == True
expect is_between(0, 2, 1) == False

is_hex : U8 -> Bool
is_hex = |codepoint| is_between('0', codepoint, '9') or is_between('A', codepoint, 'F') or is_between('a', codepoint, 'f')

expect is_hex('A') == True
expect is_hex('4') == True
expect is_hex('f') == True
expect is_hex('g') == False

repeat : Parser(input, a, p), U8 -> Parser(input, List(a), p)
repeat = |p, n| if (n <= 0) Parser.const([]) else Parser.map2(p, repeat(p, n - 1), |x, xs| xs.append(x))

check = |received, expected| {
	equal = received == expected

	if !equal {
		dbg { expected, received }
	}

	equal
}

expect repeat(Parser.Utf8.codeunit('X'), 3).parse_str("XXX") == Ok([88, 88, 88])
expect repeat(Parser.Utf8.codeunit('X'), 3).parse_str("XXXT").is_err()

hex_char : Parser(Parser.Utf8.Bytes, U8, _)
hex_char = Parser.Utf8.codeunit_satisfies(is_hex)

expect hex_char.parse_str("F") == Ok(70)

expect hex_char.parse_str("2") == Ok(50)
expect hex_char.parse_str("3") == Ok(51)
expect hex_char.parse_str("K").is_err()

from_hex : Parser(Parser.Utf8.Bytes, List(U8), _)
from_hex =
	Parser.const(
		|value| match value.rev() {
			[r, g, b] => [r, r, g, g, b, b]
			rgb => rgb
		},
	)
		.skip(Parser.maybe(Parser.Utf8.codeunit('#')))
		.keep(Parser.alt(repeat(hex_char, 6), repeat(hex_char, 3)))

expect from_hex.parse_str("#ABC") == Ok([65, 65, 66, 66, 67, 67])
expect from_hex.parse_str("ABC") == Ok([65, 65, 66, 66, 67, 67])
expect from_hex.parse_str("123456") == Ok([49, 50, 51, 52, 53, 54])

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
