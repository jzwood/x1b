import TagName
import Attr
import Rgb
import ParserExtra
import parser.Parser
import Utils

Element := { tag : TagName, attrs : Attr, children : Tree }
Tree : List(Node)
Node := [Text(Str), Elem(Element)]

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

parse_custom_elem : TagName -> Parser(Parser.Utf8.Bytes, Element, _)
parse_custom_elem = |tag|
	Parser.const(|attrs| |tree| Element.{ tag, attrs, children: tree })
		.keep(parse_open(tag))
		.keep(parse_tree)
		.skip(parse_close(tag))

parse_elem : Parser(Parser.Utf8.Bytes, Element, _)
parse_elem = Parser.lazy(|_| Parser.one_of([Box, Italics, Underline, Bold, Strike, Cursor, Text, Button].map(parse_custom_elem)))

parse_tree : Parser(Parser.Utf8.Bytes, Tree, _)
parse_tree = Parser.many(parse_node)

parse_node : Parser(Parser.Utf8.Bytes, Node, _)
parse_node = Parser.alt(parse_elem.map(|e| Elem(e)), parse_text.map(|t| Text(t)))

parse_text : Parser(Parser.Utf8.Bytes, Str, _)
parse_text = Parser.chomp_until('<').map(Str.from_utf8_lossy)

