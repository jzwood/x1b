Utils :: [].{
	is_between : a, a, a -> Bool where [a.is_lte : a, a -> Bool]
	is_between = |a, b, c| a.is_lte(b) and b.is_lte(c)

	is_whitespace : U8 -> Bool
	is_whitespace = |chr| chr == ' ' or chr == '\t' or chr == '\n'

	utf8_hex_to_u8_hex : U8 -> Try(U8, Str)
	utf8_hex_to_u8_hex = |c| if is_between('0', c, '9') {
		Ok(c - '0')
	} else if is_between('a', c, 'f') {
		Ok(c - 'a' + 10)
	} else if is_between('A', c, 'F') {
		Ok(c - 'A' + 10)
	} else {
		Err("${Str.from_utf8_lossy([c])} is not a hex char")
	}

	# xs is list of base 10 representations of each hex column.
	# base columns are normal order, so columns right to left are: ones, 16s, 256s, ...
	u8_hex_to_u8_dec : List(U8) -> U64
	u8_hex_to_u8_dec = |digits| digits.rev().fold_with_index(0.U64, |acc, x, index| acc + (x.to_u64() * (16.U64).pow(index)))

	uncons : Str -> Try(Str, _)
	uncons = |str| {
		codepoints = str.to_utf8()
		leading_ones = codepoints.first().map_ok(|cp| cp.bitwise_not().count_leading_zero_bits()) ? |err| err
		codepoints.take_first(U64.max(1, leading_ones.to_u64())) |> Str.from_utf8
	}

	expect uncons("hello") == Ok("h")
	expect uncons("") == Err(ListWasEmpty)
	expect uncons("😎") == Ok("😎")
	expect uncons("🥕🥔🍅") == Ok("🥕")
}
