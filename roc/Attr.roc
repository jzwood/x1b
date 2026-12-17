import parser.Parser
import ParserExtra
import Utils
import Rgb
import Dbg

Attr := { id : [Unset, Id(Str)] ?? Unset, border : [Unset, Thin, Solid, Double, Shaded, Transparent, Char(Str)] ?? Unset, flow : [Unset, Wrap, Column] ?? Unset, popup : Bool ?? False, border_color : [Unset, Color(Rgb)] ?? Unset, bg_color : [Unset, Color(Rgb)] ?? Unset, font_color : [Unset, Color(Rgb)] ?? Unset }.{
	is_eq : _

	parse : Parser(Parser.Utf8.Bytes, Attr, _)
	parse = Parser.many(
		Parser.const(|key_val| key_val)
			.skip(ParserExtra.some_whitespace)
			.keep(parse_key_val),
	).map(|key_vals| key_vals.fold(Attr.{}, add_key_val))

	# expect Dbg.check(parse.parse_str(" id=\"hello\"").map_ok(|attr| attr.id), Ok(Id("hello")))
}

add_key_val : Attr, (Str, Str) -> Attr
add_key_val = |attr, key_val| match key_val {
	("id", val) => { ..attr, id: Id(val) }
	("border", val) => {
		..attr,
		border: match val {
			"thin" => Thin
			"solid" => Solid
			"double" => Double
			"shaded" => Shaded
			"transparent" => Transparent
			str => Utils.first_grapheme(str).map_ok(|c| Char(c)).ok_or(Unset)
		},
	}
	("flow", val) => { ..attr, flow: to_flow(val) }
	("border-color", val) => { ..attr, border_color: hex_to_rgb(val) }
	("bg-color", val) => { ..attr, bg_color: hex_to_rgb(val) }
	("font-color", val) => { ..attr, font_color: hex_to_rgb(val) }
	("popup", "true") => { ..attr, popup: True }
	_ => attr
}

to_flow : Str -> [Unset, Wrap, Column]
to_flow = |flow| match flow {
	"wrap" => Wrap
	"column" => Column
	_ => Unset
}

hex_to_rgb : Str -> [Unset, Color(Rgb)]
hex_to_rgb = |hex| Rgb.from_hex.parse_str(hex).map_ok(|rgb| Color(rgb)).ok_or(Unset)

parse_key : Parser(Parser.Utf8.Bytes, Str, _)
parse_key = Parser.chomp_while(|c| ParserExtra.is_utf8_alpha(c) or c == '-').map(Str.from_utf8_lossy)

expect parse_key.parse_str("hello") == Ok("hello")
expect parse_key.parse_str("font-color") == Ok("font-color")
expect parse_key.parse_str("#invalid").is_err()
expect parse_key.parse_str("no_snake").is_err()
expect parse_key.parse_str(" hello").is_err()

parse_value : Parser(Parser.Utf8.Bytes, Str, _)
parse_value = Parser.chomp_while(|c| ParserExtra.is_utf8_alpha(c) or ParserExtra.is_utf8_digit(c) or c == '-' or c == '#').map(Str.from_utf8_lossy)

expect Dbg.check(parse_value.parse_str("hello"), Ok("hello"))
expect Dbg.check(parse_value.parse_str("font-color"), Ok("font-color"))
expect Dbg.check(parse_value.parse_str("#valid"), Ok("#valid"))
expect parse_value.parse_str("no_snake").is_err()
expect parse_value.parse_str(" hello").is_err()

parse_key_val : Parser(Parser.Utf8.Bytes, (Str, Str), _)
parse_key_val = Parser.const(|key| |value| (key, value))
	.skip(ParserExtra.some_whitespace)
	.keep(parse_key)
	.skip(Parser.Utf8.codeunit('='))
	.skip(Parser.Utf8.codeunit('"'))
	.keep(parse_value)
	.skip(Parser.Utf8.codeunit('"'))
