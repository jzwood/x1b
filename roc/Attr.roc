import parser.Parser
import ParserExtra
import Utils
import Rgb

Attr := { id : [Unset, Id(Str)], border : [Unset, Thin, Solid, Double, Shaded, Transparent, Char(Str)], flow : [Unset, Wrap, Column], popup : Bool, border_color : [Unset, Color(Rgb)], bg_color : [Unset, Color(Rgb)], font_color : [Unset, Color(Rgb)] }.{

	unset = {
		id: Unset,
		border: Unset,
		flow: Unset,
		popup: False,
		border_color: Unset,
		bg_color: Unset,
		font_color: Unset,
	}

	parse : Parser(Parser.Utf8.Bytes, Attr, _)
	parse = Parser.many(
		Parser.const(|key_val| key_val)
			.skip(ParserExtra.some_whitespace)
			.keep(parse_key_val),
	).map(|key_vals| key_vals.fold(unset, add_key_val))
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
	#("flow", val) => {..attr, flow: }
	("bg-color", val) => {..attr, bg_color: Rgb.from_hex.parse_str(val).map_ok(|rgb| Color(rgb)).ok_or(Unset)}
	_ => attr
}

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
