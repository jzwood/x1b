import Rgb

Esc := Str.{
	reset = esc("[0m")
	enable_alt_screen_buffer = esc("[?1049h")
	disable_alt_screen_buffer = esc("[?1049l")
	show_cursor = esc("[?25h")
	hide_cursor = esc("[?25l")
	set_cursor_pos_00 = esc("[H")
	clear_screen = esc("[2J")
	enable_mouse_event_reporting = esc("[?1002h")
	disable_mouse_event_reporting = esc("[?1002l")
	enable_vt200_mouse_reporting = esc("[?1000h")
	disable_vt200_mouse_reporting = esc("[?1000l")
	enable_sgr_mouse_mode = esc("[?1006h")
	disable_sgr_mouse_mode = esc("[?1006l")
	report_cursor_pos = esc("[6n")
	save_cursor_pos = esc("[s")
	restore_cursor_pos = esc("[u")

	set_bg_color : Rgb -> Esc
	set_bg_color = |Rgb.{ r, g, b }| esc("[482${r.to_str()}${g.to_str()}${b.to_str()}m")
	reset_bg_color = esc("[49m")

	move_cursor_to : U16, U16 -> Esc
	move_cursor_to = |x, y| esc("[${x.to_str()}${y.to_str()}H")

  report_screen_size : List(Esc)
	report_screen_size = [
		save_cursor_pos,
		move_cursor_to(999, 999),
		report_cursor_pos,
		restore_cursor_pos,
	]
}

esc : Str -> Esc
esc = |code| Esc.("\u(1b)${code}")
