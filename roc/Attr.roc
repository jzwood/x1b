import parser.Parser
import ParserExtra
import Utils
import Rgb

Attr := { id : [Unset, Id(Str)], border : [Unset, Thin, Solid, Double, Shaded, Transparent, Char(Str)], flow : [Unset, Wrap, Column], popup : Bool, border_color : [Unset, Color(Rgb)], bg_color : [Unset, Color(Rgb)], font_color : [Unset, Color(Rgb)] }.{

	parse : Parser(Parser.Utf8.Bytes, Attr, _)
	parse = Parser.many(
		Parser.const(|key_val| key_val)
			.skip(ParserExtra.some_whitespace)
			.keep(parse_key_val),
	).map(|key_vals| key_vals.fold(unset, add_key_val))
}

unset : Attr
unset = {
	id: Unset,
	border: Unset,
	flow: Unset,
	popup: False,
	border_color: Unset,
	bg_color: Unset,
	font_color: Unset,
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
parse_key = ParserExtra.word_by(|c| ParserExtra.is_utf8_alpha(c) or c == '-')

parse_value : Parser(Parser.Utf8.Bytes, Str, _)
parse_value = ParserExtra.word_by(|c| ParserExtra.is_utf8_alpha(c) or ParserExtra.is_utf8_digit(c) or c == '-' or c == '#')

parse_key_val : Parser(Parser.Utf8.Bytes, (Str, Str), _)
parse_key_val = Parser.const(|key| |value| (key, value))
	.skip(ParserExtra.some_whitespace)
	.keep(parse_key)
	.skip(Parser.Utf8.codeunit('='))
	.skip(Parser.Utf8.codeunit('"'))
	.keep(parse_value)
	.skip(Parser.Utf8.codeunit('"'))
