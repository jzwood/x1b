import Rgb

Esc :: [].{
	reset = "[0m"
	enable_alt_screen_buffer = "[?1049h"
	disable_alt_screen_buffer = "[?1049l"
	show_cursor = "[?25h"
	hide_cursor = "[?25l"
	set_cursor_pos_00 = "[H"
	clear_screen = "[2J"
	enable_mouse_event_reporting = "[?1002h"
	disable_mouse_event_reporting = "[?1002l"
	enable_vt200_mouse_reporting = "[?1000h"
	disable_vt200_mouse_reporting = "[?1000l"
	enable_sgr_mouse_mode = "[?1006h"
	disable_sgr_mouse_mode = "[?1006l"
	report_cursor_pos = "[6n"
	save_cursor_pos = "[s"
	restore_cursor_pos = "[u"

	set_bg_color : Rgb -> Str
	set_bg_color = |Rgb.{ r, g, b }| "[482${r.to_str()}${g.to_str()}${b.to_str()}m"
	reset_bg_color = "[49m"

	move_cursor_to : U16, U16 -> Str
	move_cursor_to = |x, y| "[${x.to_str()}${y.to_str()}H"

	report_screen_size = [
		save_cursor_pos,
		move_cursor_to(999, 999),
		report_cursor_pos,
		restore_cursor_pos,
	]
}
