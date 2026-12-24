import parser.Parser
import ParserExtra
import Utils
import Dbg

Rgb := { r : U8, g : U8, b : U8 }.{
	is_eq : _
	from_hex : Parser(Parser.Utf8.Bytes, Rgb, _)
	from_hex =
		Parser.const(
			|value| match value.rev().map_try(ascii_hex_to_u8_hex) {
				Ok([r, g, b]) => Ok(to_rgb(r, r, g, g, b, b))
				Ok([r1, r2, g1, g2, b1, b2]) => Ok(to_rgb(r1, r2, g1, g2, b1, b2))
				_ => Err(UnexpectedInput)
			},
		)
			.skip(Parser.maybe(Parser.Utf8.codeunit('#')))
			.keep(ParserExtra.repeat(hex_char, 6).alt(ParserExtra.repeat(hex_char, 3)))
			.flatten()

}

is_hex : U8 -> Bool
is_hex = |codeunit| Utils.is_between('0', codeunit, '9') or Utils.is_between('A', codeunit, 'F') or Utils.is_between('a', codeunit, 'f')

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

# xs is list of base 10 representations of each hex column.
# base columns are normal order, so columns right to left are: ones, 16s, 256s, ...
u8_hex_to_u8_dec : List(U8) -> U64
u8_hex_to_u8_dec = |digits| digits.rev().fold_with_index(0.U64, |acc, x, index| acc + (x.to_u64() * (16.U64).pow(index)))

ascii_hex_to_u8_hex : U8 -> Try(U8, Str)
ascii_hex_to_u8_hex = |c| if Utils.is_between('0', c, '9') {
	Ok(c - '0')
} else if Utils.is_between('a', c, 'f') {
	Ok(c - 'a' + 10)
} else if Utils.is_between('A', c, 'F') {
	Ok(c - 'A' + 10)
} else {
	Err("${Str.from_utf8_lossy([c])} is not a hex char")
}

to_rgb : U8, U8, U8, U8, U8, U8 -> Rgb
to_rgb = |r1, r2, g1, g2, b1, b2| {
	to_color = |o1, o16| u8_hex_to_u8_dec([o1, o16]).to_u8_wrap()
	Rgb.{ r: to_color(r1, r2), g: to_color(g1, g2), b: to_color(b1, b2) }
}
