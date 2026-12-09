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
		_ => Err("malformed")
	} ? |err| err

	rgb = chrs.map_try(|cs| U8.from_str("0x".concat(Str.from_utf8_lossy(cs)))) ? |_| "malformed"

	match rgb {
		[r, g, b] => Ok(Rgb.{ r, g, b })
		_ => Err("malformed")
	}
}

# export function hexToRGB(hex: string): null | RGB {
# const is3digit = hex.replace("#", "").length === 3;
# const rgb = hex
# .replace("#", "")
# .split("")
# .map((c) => (is3digit ? c + c : c))
# .join("")
# .match(/.{1,2}/g)
# ?.map((rgb) => parseInt(rgb, 16));

# return isRGB(rgb) ? rgb : null;
# }
