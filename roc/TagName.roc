TagName := [Box, Italics, Underline, Bold, Strike, Cursor, Text, Button]

to_str : TagName -> Str
to_str = |tag| match tag {
	Box => "box"
	Italics => "i"
	Underline => "u"
	Bold => "b"
	Strike => "s"
	Cursor => "cursor"
	Text => "text"
	Button => "button"
}
