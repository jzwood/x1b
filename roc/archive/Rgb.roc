Rgb := { r : U8, g : U8, b : U8 }.{
	is_eq : _
}

hex_to_rgb : Str -> Try(Rgb, Str)
hex_to_rgb = |str_hex| {
	hex = str_hex.drop_prefix("#")
	bytes = hex.to_utf8()
	chrs : List(List(U8))
	chrs = match hex.count_utf8_bytes() {
		3 => Ok(bytes.map(|chr| [chr, chr]))
		6 => Ok(bytes.chunks_of(2))
		_ => Err("wrong length")
	} ? |err| err

	rgb = chrs.map_try(|cs| U8.from_str("0x".concat(Str.from_utf8_lossy(cs)))) ? |_| "not hex chars"

	match rgb {
		[r, g, b] => Ok(Rgb.{ r, g, b })
		_ => Err("unreachable code")
	}
}

check = |received, expected| {
	equal = received == expected

	if !equal {
		dbg { expected, received }
	}

	equal
}

expect hex_to_rgb("#fffeee") == Ok({ b: 238, g: 254, r: 255 })
expect hex_to_rgb("#fff") == Ok({ b: 255, g: 255, r: 255 })
expect hex_to_rgb("fff") == Ok({ b: 255, g: 255, r: 255 })
expect hex_to_rgb("#Ab4") == Ok({ b: 68, g: 187, r: 170 })
expect hex_to_rgb("Ab4") == Ok({ b: 68, g: 187, r: 170 })
