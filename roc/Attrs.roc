import parser.Parser
import parser.Parser.Utf8 exposing [Bytes, codeunit, digits, string]
import ParserExtra
import Utf8Extra
import Utils exposing [cross]
import Rgb
import Dbg
import Border

Flow : [Wrap, Column]

Attrs := List(Attr).{
	Attr := [
		Id(Str),
		Border(Border),
		Flow(Flow),
		Popup(Bool),
		BorderColor(Rgb),
		BgColor(Rgb),
		FontColor(Rgb),
		MaxWidth(U64),
		MaxHeight(U64),
		Cursor(Bool),
	]
	is_eq : _

	as_list : Attrs -> List(Attr)
	as_list = |Attrs.(attrs)| attrs

	# TODO rewrite to have nested match -- that way we get exhaustive checking
	tag_eq : Attr, Attr -> Bool
	tag_eq = |a1, a2| match (a1, a2) {
		(Id(_), Id(_)) => True
		(Border(_), Border(_)) => True
		(Flow(_), Flow(_)) => True
		(Popup(_), Popup(_)) => True
		(BorderColor(_), BorderColor(_)) => True
		(BgColor(_), BgColor(_)) => True
		(FontColor(_), FontColor(_)) => True
		(MaxWidth(_), MaxWidth(_)) => True
		(MaxHeight(_), MaxHeight(_)) => True
		(Cursor(_), Cursor(_)) => True
		_ => False
	}

	inheritable : Attr -> Bool
	inheritable = |attr| match attr {
		Id(_) => True
		Border(_) => True
		BorderColor(_) => True
		BgColor(_) => True
		FontColor(_) => True
		_ => False
	}

	inherit : Attrs, Attrs -> Attrs
	inherit = |Attrs.(parent_attrs), Attrs.(child_attrs)|
		Attrs.(
			parent_attrs
				.keep_if(inheritable)
				.fold(
					child_attrs,
					|acc_attrs, parent_attr| {
						child_has_attr = acc_attrs.any(|child_attr| tag_eq(child_attr, parent_attr))
						if (child_has_attr) acc_attrs else acc_attrs.append(parent_attr)
					},
				),
		)

	parse : Parser(Bytes, Attrs, _)
	parse = Parser.one_of([
		parse_attr("id", parse_id.map(|id| Id(id))),
		parse_attr("border", parse_border.map(|border| Border(border))),
		parse_attr("popup", ParserExtra.parse_bool.map(|bool| Popup(bool))),
		parse_attr("flow", parse_flow.map(|flow| Flow(flow))),
		parse_attr("border-color", Rgb.from_hex.map(|rgb| BorderColor(rgb))),
		parse_attr("bg-color", Rgb.from_hex.map(|rgb| BgColor(rgb))),
		parse_attr("font-color", Rgb.from_hex.map(|rgb| FontColor(rgb))),
		parse_attr("max-width", digits({}).map(|num| MaxWidth(num))),
		parse_attr("max-height", digits({}).map(|num| MaxHeight(num))),
	]).many().map(|attrs| Attrs.(attrs))

	expect Dbg.check(parse.parse_str(" id=\"hello\""), Ok(Attrs.([Id("hello")])))
	expect Dbg.check(
		parse.parse_str(" border=\"solid\" flow=\"column\" popup=\"true\""),
		Ok(Attrs.([Border(Solid), Flow(Column), Popup(True)])),
	)
	expect Dbg.check(
		parse.parse_str(" font-color=\"000\"		 border=\"🙂\""),
		Ok(Attrs.([FontColor(Rgb.{ r: 0, g: 0, b: 0 }), Border(Char("🙂"))])),
	)
}

parse_attr : Str, Parser(Bytes, Attr, _) -> Parser(Bytes, Attr, _)
parse_attr = |key, parse_value| Parser.const(|attr| attr)
	.skip(ParserExtra.some_whitespace)
	.skip(string(key))
	.skip(codeunit('='))
	.skip(codeunit('"'))
	.keep(parse_value)
	.skip(codeunit('"'))

parse_id : Parser(Bytes, Str, _)
parse_id = Parser.chomp_while(ParserExtra.is_utf8_alpha).map(Str.from_utf8_lossy)

expect Dbg.check(parse_id.parse_str("cat"), Ok("cat"))
expect parse_id.parse_str("cat man").is_err()
expect parse_id.parse_str("_invalid").is_err()

parse_flow : Parser(Bytes, Flow, _)
parse_flow = Parser.alt(
	Parser.const(Wrap).skip(string("wrap")),
	Parser.const(Column).skip(string("column")),
)

expect Dbg.check(parse_flow.parse_str("wrap"), Ok(Wrap))
expect Dbg.check(parse_flow.parse_str("column"), Ok(Column))
expect parse_flow.parse_str("columnar").is_err()

parse_border : Parser(Bytes, Border, _)
parse_border = Parser.one_of([
	Parser.const(Thin).skip(string("thin")),
	Parser.const(Solid).skip(string("solid")),
	Parser.const(Double).skip(string("double")),
	Parser.const(Shaded).skip(string("shaded")),
	Parser.const(Transparent).skip(string("transparent")),
	Parser.const(|c| Char(c)).keep(Utf8Extra.one_grapheme_cluster),
])

expect Dbg.check(parse_border.parse_str("thin"), Ok(Thin))
expect Dbg.check(parse_border.parse_str("solid"), Ok(Solid))
expect Dbg.check(parse_border.parse_str("x"), Ok(Char("x")))
expect Dbg.check(parse_border.parse_str("🥕"), Ok(Char("🥕")))
expect Dbg.check(parse_border.parse_str("🍅"), Ok(Char("🍅")))
expect parse_border.parse_str("invalid").is_err()
