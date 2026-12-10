import TagName
import Rgb
import ParserExtra
import parser.Parser

Attr := { id : Str, border : [Unset, Thin, Solid, Double, Shaded, Transparent, Char(Str)], flow : [Unset, Wrap, Column], popup : Bool, border_color : [Unset, Rgb], bg_color : [Unset, Rgb], font_color : [Unset, Rgb] }

Element := { tag : TagName, attrs : Attr, children : Tree }

Tree : List(Node)

Node := [Text(Str), Element]

attr_key = Parser.const(|_| "cats")

attr_value = Parser.const(|_| "dogs")

parse_attr : Parser(input, (Str, Str), p)
parse_attr = Parser.const(|key, value| (key, value))
	.skip(ParserExtra.some_whitespace)
	.keep(attr_key)
	.skip(Parser.Utf8.codeunit('='))
	.skip(Parser.Utf8.codeunit('"'))
	.keep(attr_value)
	.skip(Parser.Utf8.codeunit('"'))

# const parseAttrKey: Parser<string> = wordBy((grapheme) =>
# (/^[a-z-]$/).test(grapheme)
# );
# const parseAttrValue: Parser<string> = wordBy((grapheme) =>
# (/^[a-z0-9#-]$/).test(grapheme)
# );
# const parseAttribute: Parser<[string, string]> = map2(
# right(someWhitespace, parseAttrKey),
# wrap('="', parseAttrValue, '"'),
# (key, value) => [key, value],
# );

# function parseCustomElem(tag: TagName): Parser<Element> {
# return lazy(() => {
# const parseTag = word(tag);
# const parseOpen: Parser<[string, string][]> = wrap(
# "<",
# trimEnd(right(parseTag, zeroOrMore(parseAttribute))),
# ">",
# );
# const parseClose: Parser<string> = wrap("</", parseTag, ">");
# return trim(map2(
# parseOpen,
# left(
# parseML,
# parseClose,
# ),
# (attrs, children): Element => (
# {
# tag,
# attrs: normalizeAttrs(attrs),
# children,
# }
# ),
# ));
# });
# }

# const parseText: Parser<string> = wordBy((c) => c !== "<");
# const parseElem: Parser<Element> = oneOf(
# ...Object.values(TagName).map(parseCustomElem),
# );

# export const parseML: Parser<TML> = trimEnd(
# zeroOrMore(
# oneOf<Node>(parseElem, parseText),
# ),
# );
