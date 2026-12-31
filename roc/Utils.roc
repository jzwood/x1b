Utils :: [].{
	is_between : a, a, a -> Bool where [a.is_lte : a, a -> Bool]
	is_between = |a, b, c| a.is_lte(b) and b.is_lte(c)

	is_whitespace : U8 -> Bool
	is_whitespace = |chr| chr == ' ' or chr == '\t' or chr == '\n'

	cross : List(a), List(b) -> List((a, b))
	cross = |xs, ys| xs.join_map(|x| ys.map(|y| (x, y)))

	# first_grapheme : Str -> Try(Str, _)
	# first_grapheme = |str| {
	# units = str.to_utf8()
	# unit = units.first() ? |err| err
	# leading_ones = unit.bitwise_not().count_leading_zero_bits().to_u64()
	# U64.max(1, leading_ones)
	# |> units.take_first()
	# |> Str.from_utf8
	# }

	# expect first_grapheme("hello") == Ok("h")
	# expect first_grapheme("") == Err(ListWasEmpty)
	# expect first_grapheme("😎") == Ok("😎")
	# expect first_grapheme("🥕🥔🍅") == Ok("🥕")
}
