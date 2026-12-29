import Attrs
import Utf8Extra

Layout := [].{

	Cell := { attrs : Attrs, char : Str }
	Block := { attrs : Attrs, width : U64, height : U64, content : List(List(Cell)) }
}

pad_end : List(a), U64, a -> List(a)
pad_end = |list, width, elem| {
	length = list.len()
	if (length >= width) list else list.concat(List.repeat(elem, width - length))
}

## render_text reformats
##
## |123456789\nABCDEFG|
##
## into
##
## |1234|
## |5678|
## |9   |
## |ABCD|
## |EFG |
render_text : Str, U64, Attrs -> Block
render_text = |text, max_width, attrs| {
	lines = text.split_on("\n").map(Utf8Extra.to_graphemes)
	width = max_width.max(lines.map(|line| line.len()).max() ?? 0)
	content = lines
		# step 1: break up each line of the text block to be shorter than max width
		.join_map(|line| line.chunks_of(width))
		# step 2: pad every line with spaces to max width
		.map(|line| pad_end(line, width, " ").map(|char| Cell.({ attrs, char })))

	Block.({ attrs, width: max_width, height: content.len(), content })
}

# render_element

# render_block_row
# render_block_column

## render_block_row reformats
##
## |12| |56| |7|
## |34|      |8|
##           |9|
##
## into
##
## |12567|
## |34  8|
## |    9|
render_block_row : List(Block), Attrs -> Block
render_block_row = |blocks, attrs| {
	height = blocks.map(|block| block.height).max() ?? 0
	content = (0..<height).iter().map(
		|h|
			blocks.join_map(
				|block|
					List.get(block.content, h)
						|> Try.catch(|_err| pad_end([], block.width, Cell.({ attrs: block.attrs, char: " " })), |row| row),
			),
	).collect()
	width = blocks.map(|block| block.width).sum()

	Block.({ attrs, width, height, content })
}

# function renderBlockRow(blocks: Block[], attrs: Attributes): Block {
# const height: number = maxBy(blocks, (block) => block.height);
# const width: number = sumBy(blocks, (block) => block.width);
# const content = range(height).map((_, h) =>
# blocks.flatMap(({ width, height, content, attrs }) =>
# h >= height ? padLine([], width, attrs) : content[h]
# )
# );

# return { attrs, height, width, content };
# }

# function renderBlockColumn(blocks: Block[], attrs: Attributes): Block {
# const height: number = sumBy(blocks, (block) => block.height);
# const width: number = maxBy(blocks, (block) => block.width);
# const content = blocks.flatMap(({ content }) => content);
# return { attrs, height, width, content };
# }

# render_tree
# render_screen
# screen_to_frame
