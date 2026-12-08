Rgb := { r : U8, g : U8, b : U8 }.{
	is_eq : _
}

import parser.Parser

is_between : a, a, a -> Bool where [a.is_lte : a, a -> Bool]
is_between = |a, b, c| a.is_lte(b) and b.is_lte(c)

is_hex : U8 -> Bool
is_hex = |codepoint| is_between('0', codepoint, '9') or is_between('A', codepoint, 'F') or is_between('a', codepoint, 'f')

repeat : Parser(input, a, p), U8 -> Parser(input, List(a), p)
repeat = |p, n| if (n <= 0) Parser.const([]) else Parser.map2(p, repeat(p, n - 1), |x, xs| xs.append(x))

from_hex : Parser(Parser.Utf8.Bytes, List(U8), _)
from_hex =
	Parser.Utf8.codeunit('#')
		.and_then(
			|_|
				Parser.Utf8.codeunit_satisfies(is_hex)
					|> repeat(6),
		)

from_hex2 : Parser(Parser.Utf8.Bytes, List(U8), _)
from_hex2 =
	Parser.const(|value| value)
		.skip(Parser.Utf8.codeunit('#'))
		.keep(Parser.Utf8.codeunit_satisfies(is_hex) |> repeat(6))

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
