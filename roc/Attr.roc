import parser.Parser
import ParserExtra
import Utils
import Rgb
import Dbg

Border : [Thin, Solid, Double, Shaded, Transparent, Char(Str)]

Flow : [Wrap, Column]

Attr := [Id(Str), Border(Border), Flow(Flow), Popup(Bool), BorderColor(Rgb), BgColor(Rgb), FontColor(Rgb)]

Attrs := List(Attr).{
	is_eq : _

	parse : Parser(Parser.Utf8.Bytes, Attrs, _)
	parse = Parser.one_of([
		parse_attr("id", parse_id.map(|id| Id(id))),
		parse_attr("border", parse_border.map(|border| Border(border))),
		parse_attr("popup", ParserExtra.parse_bool.map(|bool| Popup(bool))),
		parse_attr("flow", parse_flow.map(|flow| Flow(flow))),
		parse_attr("border-color", Rgb.from_hex.map(|rgb| BorderColor(rgb))),
		parse_attr("bg-color", Rgb.from_hex.map(|rgb| BgColor(rgb))),
		parse_attr("font-color", Rgb.from_hex.map(|rgb| FontColor(rgb))),
	]).many().map(|attrs| Attrs.(attrs))

	expect Dbg.check(parse.parse_str(" id=\"hello\""), Ok(Attrs.([Id("hello")])))
	expect Dbg.check(
		parse.parse_str(" border=\"solid\" flow=\"column\" popup=\"true\""),
		Ok(Attrs.([Border(Solid), Flow(Column), Popup(True)])),
	)
}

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

expect Dbg.check(parse_id.parse_str("cat"), Ok("cat"))
expect parse_id.parse_str("cat man").is_err()
expect parse_id.parse_str("_invalid").is_err()

parse_flow : Parser(Parser.Utf8.Bytes, Flow, _)
parse_flow = Parser.alt(
	Parser.const(Wrap).skip(Parser.Utf8.string("wrap")),
	Parser.const(Column).skip(Parser.Utf8.string("column")),
)

expect Dbg.check(parse_flow.parse_str("wrap"), Ok(Wrap))
expect Dbg.check(parse_flow.parse_str("column"), Ok(Column))
expect parse_flow.parse_str("columnar").is_err()

parse_border : Parser(Parser.Utf8.Bytes, Border, _)
parse_border = Parser.one_of([
	Parser.const(Thin).skip(Parser.Utf8.string("thin")),
	Parser.const(Solid).skip(Parser.Utf8.string("solid")),
	Parser.const(Double).skip(Parser.Utf8.string("double")),
	Parser.const(Shaded).skip(Parser.Utf8.string("shaded")),
	Parser.const(Transparent).skip(Parser.Utf8.string("transparent")),
	Parser.const(|c| Char(c)).keep(ParserExtra.one_grapheme),
])

expect Dbg.check(parse_border.parse_str("thin"), Ok(Thin))
expect Dbg.check(parse_border.parse_str("solid"), Ok(Solid))
expect Dbg.check(parse_border.parse_str("x"), Ok(Char("x")))
expect Dbg.check(parse_border.parse_str("🥕"), Ok(Char("🥕")))
expect Dbg.check(parse_border.parse_str("🍅"), Ok(Char("🍅")))
expect parse_border.parse_str("invalid").is_err()
