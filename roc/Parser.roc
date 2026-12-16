import TagName
import Attr
import Rgb
import ParserExtra
import parser.Parser
import Utils

Element := { tag : TagName, attrs : Attr, children : Tree }

Tree : List(Node)

Node := [Text(Str), Element]

is_utf8_alpha : U8 -> Bool
is_utf8_alpha = |c| Utils.is_between('a', c, 'z') or Utils.is_between('A', c, 'Z')

is_utf8_digit : U8 -> Bool
is_utf8_digit = |c| Utils.is_between('0', c, '9')

parse_open : TagName -> Parser(Parser.Utf8.Bytes, Attr, _)
parse_open = |tag| Parser.const(|attrs| attrs)
	.skip(Parser.Utf8.codeunit('<'))
	.skip(ParserExtra.any_whitespace)
	.skip(TagName.parse(tag))
	.keep(Attr.parse)
	.skip(Parser.Utf8.codeunit('>'))

parse_close : TagName -> Parser(Parser.Utf8.Bytes, TagName, _)
parse_close = |tag| ParserExtra.trim(TagName.parse(tag)).between(Parser.Utf8.string("</"), Parser.Utf8.codeunit('>'))

parse_elem : TagName -> Parser(Parser.Utf8.Bytes, Element, _)
parse_elem = |tag| Parser.lazy(
	|_| {
		Parser.const(|attrs| |tree| Element.{ tag, attrs, children: tree })
			.keep(parse_open(tag))
			.keep(parse_tree)
			.skip(parse_close(tag))
	},
)

# TODO
parse_tree : Parser(Parser.Utf8.Bytes, Tree, _)
parse_tree = Parser.const([])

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
