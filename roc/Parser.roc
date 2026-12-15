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

parse_open : Parser(Parser.Utf8.Bytes, Attr, _)
parse_open = Parser.const(|attrs| )
	.skip(Parser.Utf8.codeunit('<'))
	.skip(parse_tag(tag))
	.keep(
		Parser.many(
			Parser.const(|x| x)
				.skip(ParserExtra.some_whitespace)
				.keep(parse_attr),
		)
	)
	.skip(Parser.Utf8.codeunit('>'))

parse_close : TagName -> Parser(Parser.Utf8.Bytes, TagName, _)
parse_close = |tag| parse_tag(tag).between(Parser.Utf8.string("</"), Parser.Utf8.codeunit('>'))

parse_elem : TagName -> Parser(Parser.Utf8.Bytes, Element, _)
parse_elem = |tag| Parser.lazy(
	|_| {
		Parser.const(|elem| |tree| )
		.keep(parse_open)
		.keep(parse_tree)
		.skip(parse_close)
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
