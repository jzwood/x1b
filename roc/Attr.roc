import parser.Parser
import ParserExtra
import Utils
import Rgb
import Dbg

Border : [Thin, Solid, Double, Shaded, Transparent, Char(Str)]

Flow : [Wrap, Column]

BorderColor : Rgb

BgColor : Rgb

FontColor : Rgb

Attr := [Id(Str), Border(Border), Flow(Flow), Popup(Bool), BorderColor(BorderColor), BgColor(BgColor), FontColor(FontColor)]

Attrs := List(Attr).{
	is_eq : _

	# parse : Parser(Parser.Utf8.Bytes, Attr, _)
	# parse = Parser.many(
	# Parser.const(|key_val| key_val)
	# .skip(ParserExtra.some_whitespace)
	# .keep(parse_key_val),
	# ).map(|key_vals| key_vals.fold(Attr.{}, add_key_val))

	# expect Dbg.check(parse.parse_str(" id=\"hello\"").map_ok(|attr| attr.id), Ok(Id("hello")))
}

# add_key_val : Attr, (Str, Str) -> Attr
# add_key_val = |attr, key_val| match key_val {
# ("id", val) => { ..attr, id: Id(val) }
# ("border", val) => {
# ..attr,
# border: match val {
# "thin" => Thin
# "solid" => Solid
# "double" => Double
# "shaded" => Shaded
# "transparent" => Transparent
# str => Utils.first_grapheme(str).map_ok(|c| Char(c)).ok_or(Unset)
# },
# }
# ("flow", val) => { ..attr, flow: to_flow(val) }
# ("border-color", val) => { ..attr, border_color: hex_to_rgb(val) }
# ("bg-color", val) => { ..attr, bg_color: hex_to_rgb(val) }
# ("font-color", val) => { ..attr, font_color: hex_to_rgb(val) }
# ("popup", "true") => { ..attr, popup: True }
# _ => attr
# }

hex_to_rgb : Str -> [Unset, Color(Rgb)]
hex_to_rgb = |hex| Rgb.from_hex.parse_str(hex).map_ok(|rgb| Color(rgb)).ok_or(Unset)

parse_attr : Str, Parser(Parser.Utf8.Bytes, Attr, _) -> Parser(Parser.Utf8.Bytes, Attr, _)
parse_attr = |key, parse_value| Parser.const(|attr| attr)
	.skip(ParserExtra.some_whitespace)
	.skip(Parser.Utf8.string(key))
	.skip(Parser.Utf8.codeunit('='))
	.skip(Parser.Utf8.codeunit('"'))
	.keep(parse_value)
	.skip(Parser.Utf8.codeunit('"'))

parse_id : Parser(Parser.Utf8.Bytes, Str, _)
parse_id = Parser.chomp_while(ParserExtra.is_utf8_alpha).map(Str.from_utf8_lossy)

parse_bool : Parser(Parser.Utf8.Bytes, Bool, _)
parse_bool = Parser.alt(
	Parser.const(True).skip(Parser.Utf8.string("true")),
	Parser.const(False).skip(Parser.Utf8.string("false")),
)

parse_flow : Parser(Parser.Utf8.Bytes, Flow, _)
parse_flow = Parser.alt(
	Parser.const(Wrap).skip(Parser.Utf8.string("wrap")),
	Parser.const(Column).skip(Parser.Utf8.string("column")),
)

parse_border : Parser(Parser.Utf8.Bytes, Border, _)
parse_border = Parser.one_of([
	Parser.const(Thin).skip(Parser.Utf8.string("thin")),
	Parser.const(Solid).skip(Parser.Utf8.string("solid")),
	Parser.const(Double).skip(Parser.Utf8.string("double")),
	Parser.const(Shaded).skip(Parser.Utf8.string("shaded")),
	Parser.const(Transparent).skip(Parser.Utf8.string("transparent")),
	Parser.const(|c| Char(c)).keep(ParserExtra.one_grapheme),
])

parse_attrs : Parser(Parser.Utf8.Bytes, List(Attr), _)
parse_attrs = Parser.one_of([
	parse_attr("id", parse_id.map(|id| Id(id))),
	parse_attr("border", parse_border.map(|border| Border(border))),
	parse_attr("popup", parse_bool.map(|bool| Popup(bool))),
	parse_attr("border-color", Rgb.from_hex.map(|rgb| BorderColor(rgb))),
	parse_attr("bg-color", Rgb.from_hex.map(|rgb| BgColor(rgb))),
	parse_attr("font-color", Rgb.from_hex.map(|rgb| FontColor(rgb))),
]).many()
