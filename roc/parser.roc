import TagName
import Rgb

Attr := {
	id: Str,
	border: [Unset, Thin, Solid, Double, Shaded, Transparent, Char(Str)],
	flow: [Unset, Wrap, Column],
	popup: Bool,
	border_color: [Unset, Rgb],
	bg_color: [Unset, Rgb],
	font_color: [Unset, Rgb]
}

Element := { tag : TagName, attrs: Attr, children: Tree }
Tree : List(Node)
Node := [Text(Str), Element]
