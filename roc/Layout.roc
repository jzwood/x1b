import Attrs
import Utf8Extra

Layout := [].{

	Cell := { attrs : Attrs, char : Str }
	Block := { attrs : Attrs, width : U64, height : U64, content : List(List(Cell)) }
}

render_text : Str, U64, Attrs -> Block
render_text = |text, max_width, attrs| {
	lines = text.split_on("\n")
	width = max_width.max(lines.map(|line| Utf8Extra.length(line)).max() ? |_| 0)
  content = lines.join_map(|line| line.chunks_of(width)).map(|line| pad_end(width))

}
#Block.({ attrs, width: max_width, height: 0, content: [] })


  #const lines = text.split("\n");
  #const width = Math.min(maxWidth, maxBy(lines, (line) => line.length));
  const content = lines.flatMap((line) => chunkEvery(line, width))
    .map((line) => Array.from(line.padEnd(width)).map(charToCell(attrs)));

  return {
    attrs,
    width,
    height: content.length,
    content,
  };



# render_element
# render_block_column
# render_block_row
# render_tree
# render_screen
# screen_to_frame
