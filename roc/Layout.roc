import Attrs
import Utf8Extra
import Tree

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
## "123456789\nABCDEFG"
##
## into
##
## |1234|
## |5678|
## |9		|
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

render_element : Tree.Element, U64, Attrs -> Block
render_element = |elem, max_width, parent_attrs| {
	# attrs = elem.attrs
	Block.({ attrs: parent_attrs, width: 0, height: 0, content: [] })
}

# function renderElement(
# elem: Element,
# maxWidth: number,
# parentAttrs: Attributes,
# ): Block {
# const isCursor = elem.tag === TagName.Cursor;
# const attrs = clone(elem.attrs);

# attrs.id = isCursor ? TagName.Cursor : attrs.id || parentAttrs.id;
# const toCell = charToCell(attrs);
# const borderKey = elem.attrs.border;
# const border = borderKey ? BORDER_MAP[borderKey] : null;
# const indent = border ? 2 : 0;

# attrs["bg-color"] ||= parentAttrs["bg-color"];
# attrs["font-color"] ||= parentAttrs["font-color"];

# const padding = 2;
# const minWidth = 1 + (border ? padding : 0)

# const block = renderML(elem.children, Math.max(minWidth, maxWidth - indent), attrs);
# let content = block.content.map((line) => padLine(line, block.width, attrs));

# if (border && !isCursor) {
# const north: Cell[] = endJoin(
# border.NW,
# range(block.width, border.N),
# border.NE,
# ).map(toCell);

# const south: Cell[] = endJoin(
# border.SW,
# range(block.width, border.S),
# border.SE,
# ).map(toCell);

# content = endJoin(
# north,
# content.map((line) =>
# endJoin({ char: border.W, id: attrs.id, bg: attrs["bg-color"] }, line, {
# char: border.E,
# id: attrs.id,
# bg: attrs["bg-color"],
# })
# ),
# south,
# );

# block.width += padding;
# block.height += padding;
# }

# block.content = content;

# return block;
# }

## render_block_row reformats
##
## |12| |56| |7|
## |34|			 |8|
##					 |9|
##
## into
##
## |12567|
## |34	8|
## |		9|
render_block_row : List(Block), Attrs -> Block
render_block_row = |blocks, attrs| {
	height = blocks.map(|block| block.height).max() ?? 0
	width = blocks.map(|block| block.width).sum()
	content = (0..<height).iter().map(
		|h|
			blocks.join_map(
				|block|
					List.get(block.content, h)
						|> Try.catch(|_err| pad_end([], block.width, Cell.({ attrs: block.attrs, char: " " })), |row| row),
			),
	).collect()

	Block.({ attrs, width, height, content })
}

render_block_column : List(Block), Attrs -> Block
render_block_column = |blocks, attrs| {
	height = blocks.map(|block| block.height).sum()
	width = blocks.map(|block| block.width).max() ?? 0
	content = blocks.join_map(|block| block.content)

	Block.({ attrs, width, height, content })
}

# render_tree

render_tree : Tree, U64, Attrs -> Block
render_tree = |tree, max_width, attrs| {
	layout = tree.as_list().fold(
		{ x_offset: 0, row: [], blocks: [] },
		|acc, node| {
			{ x_offset, row, blocks } = acc
			block = match node {
				Text(text) => render_text(text, max_width, attrs)
				Elem(elem) => render_element(elem, max_width, attrs)
			}

			if block.width > (max_width - x_offset) {
				{ x_offset: block.width, row: [block], blocks: blocks.append(row) }
			} else {
				{ x_offset: x_offset + block.width, row: row.append(block), blocks }
			}
		},
	)

	layout.blocks.append(layout.row)
		.map(|block_row| render_block_row(block_row, attrs))
		|> render_block_column(attrs)
}

# export function renderML(
# ast: TML,
# maxWidth: number,
# attrs: Attributes,
# ): Block {
# const blocks: Block[][] = [[]];
# const layout = ast.reduce(({ x, r, blocks }, node: Node) => {
# const block: Block = typeof node === "string"
# ? renderText(node, maxWidth, attrs)
# : renderElement(node, maxWidth, attrs);
# if (block.width > (maxWidth - x)) {
# blocks.push([block]);
# return { x: block.width, r: r + 1, blocks };
# } else {
# blocks[r].push(block);
# return { x: x + block.width, r, blocks };
# }
# }, { x: 0, r: 0, blocks });
# if (blocks[0].length === 0) blocks.shift();

# return renderBlockColumn(
# layout.blocks.map((block) => renderBlockRow(block, attrs)),
# attrs,
# );
# }

# render_screen
# screen_to_frame
