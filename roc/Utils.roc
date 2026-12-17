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

	first_grapheme : Str -> Try(Str, _)
	first_grapheme = |str| {
		codepoints = str.to_utf8()
		codepoint = codepoints.first() ? |err| err
		leading_ones = codepoint.bitwise_not().count_leading_zero_bits().to_u64()
		U64.max(1, leading_ones)
			|> codepoints.take_first()
			|> Str.from_utf8
	}

	is_utf8_continuation_byte : U8 -> Bool
	is_utf8_continuation_byte = |c| c.shr_wrap(6) == 0b10

	expect first_grapheme("hello") == Ok("h")
	expect first_grapheme("") == Err(ListWasEmpty)
	expect first_grapheme("😎") == Ok("😎")
	expect first_grapheme("🥕🥔🍅") == Ok("🥕")
}
