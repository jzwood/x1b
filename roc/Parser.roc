import TagName
import Rgb
import ParserExtra
import parser.Parser
import Utils

Attr := { id : Str, border : [Unset, Thin, Solid, Double, Shaded, Transparent, Char(Str)], flow : [Unset, Wrap, Column], popup : Bool, border_color : [Unset, Rgb], bg_color : [Unset, Rgb], font_color : [Unset, Rgb] }

Element := { tag : TagName, attrs : Attr, children : Tree }

Tree : List(Node)

Node := [Text(Str), Element]

is_utf8_abc : U8 -> Bool
is_utf8_abc = |c| Utils.is_between('a', c, 'z') or Utils.is_between('A', c, 'Z')

is_utf8_digit : U8 -> Bool
is_utf8_digit = |c| Utils.is_between('0', c, '9')

attr_key : Parser(Parser.Utf8.Bytes, Str, _)
attr_key = ParserExtra.word_by(|c| is_utf8_abc(c) or c == '-')

attr_value : Parser(Parser.Utf8.Bytes, Str, _)
attr_value = ParserExtra.word_by(|c| is_utf8_abc(c) or is_utf8_digit(c) or c == '-' or c == '#')

parse_attr : Parser(Parser.Utf8.Bytes, (Str, Str), _)
parse_attr = Parser.const(|key| |value| (key, value))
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
