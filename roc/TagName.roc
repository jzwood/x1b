import parser.Parser

TagName := [Box, Italics, Underline, Bold, Strike, Cursor, Text, Button].{

  keys : List(TagName)
  keys = [Box, Italics, Underline, Bold, Strike, Cursor, Text, Button]

  parse : TagName -> Parser(Parser.Utf8.Bytes, TagName, _)
  parse = |tag| Parser.const(tag).skip(Parser.Utf8.string(tag.to_str()))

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
}

# from_str : Str -> Try(TagName, Str)
# from_str = |name| match name {
# "box" => Ok(Box)
# "i" => Ok(Italics)
# "u" => Ok(Underline)
# "b" => Ok(Bold)
# "s" => Ok(Strike)
# "cursor" => Ok(Cursor)
# "text" => Ok(Text)
# "button" => Ok(Button)
# _ => Err("invalid tag ${name}")
# }
