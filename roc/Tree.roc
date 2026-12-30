import TagName
import Attrs
import ParserExtra
import parser.Parser
import parser.Parser.Utf8 exposing [Bytes, codeunit, string]
import Utils

Tree := List(Tree.Node).{
	Element := { tag : TagName, attrs : Attrs, children : Tree }
	Node := [Text(Str), Elem(Element)]

	as_list : Tree -> List(Node)
	as_list = |Tree.(attrs)| attrs

	parse = parse_tree
}

parse_open : TagName -> Parser(Bytes, Attrs, _)
parse_open = |tag| Parser.const(|attrs| attrs)
	.skip(codeunit('<'))
	.skip(ParserExtra.any_whitespace)
	.skip(TagName.parse(tag))
	.keep(Attrs.parse)
	.skip(codeunit('>'))

parse_close : TagName -> Parser(Bytes, TagName, _)
parse_close = |tag| ParserExtra.trim(TagName.parse(tag)).between(string("</"), codeunit('>'))

parse_custom_elem : TagName -> Parser(Bytes, Tree.Element, _)
parse_custom_elem = |tag|
	Parser.const(|attrs| |tree| Tree.Element.{ tag, attrs, children: tree })
		.keep(parse_open(tag))
		.keep(parse_tree)
		.skip(parse_close(tag))

parse_elem : Parser(Bytes, Tree.Element, _)
parse_elem = Parser.lazy(|_| Parser.one_of(TagName.keys.map(parse_custom_elem)))

parse_tree : Parser(Bytes, Tree, _)
parse_tree = Parser.many(parse_node).map(|nodes| Tree.(nodes))

parse_node : Parser(Bytes, Tree.Node, _)
parse_node = Parser.alt(parse_elem.map(|e| Elem(e)), parse_text.map(|t| Text(t)))

parse_text : Parser(Bytes, Str, _)
parse_text = Parser.chomp_until('<').map(Str.from_utf8_lossy)
