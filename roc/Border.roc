Border := [Thin, Solid, Double, Shaded, Transparent, Char(Str)].{
	is_eq : _
	Style : { north : Str, north_east : Str, east : Str, south_east : Str, south : Str, south_west : Str, west : Str, north_west : Str }

	to_style : Border -> Style
	to_style = |border| match border {
		Thin => { north: "─", north_east: "┐", east: "│", south_east: "┘", south: "─", south_west: "└", west: "│", north_west: "┌" }
		Solid => { north: "━", north_east: "┓", east: "┃", south_east: "┛", south: "━", south_west: "┗", west: "┃", north_west: "┏" }
		Double => { north: "═", north_east: "╗", east: "║", south_east: "╝", south: "═", south_west: "╚", west: "║", north_west: "╔" }
		Shaded => { north: "░", north_east: "░", east: "░", south_east: "░", south: "░", south_west: "░", west: "░", north_west: "░" }
		Transparent => { north: " ", north_east: " ", east: " ", south_east: " ", south: " ", south_west: " ", west: " ", north_west: " " }
		Char(chr) => { north: chr, north_east: chr, east: chr, south_east: chr, south: chr, south_west: chr, west: chr, north_west: chr }
	}
}
