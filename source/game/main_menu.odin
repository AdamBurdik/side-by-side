package game

import "core:math"
import rl "vendor:raylib"

draw_main_menu_state :: proc(state: ^GameState) {
	mouse := rl.Vector2{get_mouse_x(), get_mouse_y()}

	panel_width: f32 = 240
	panel_height: f32 = 112
	panel_x := math.round((VIRTUAL_WIDTH - panel_width) / 2)
	panel_y := math.round((VIRTUAL_HEIGHT - panel_height) / 2)
	panel_rect := rl.Rectangle{panel_x, panel_y, panel_width, panel_height}

	rl.DrawRectangleRec(panel_rect, COLOR_TILE_LIGHT)
	rl.DrawRectangleLinesEx(panel_rect, 2, COLOR_TILE_EDGE)

	title: cstring = "SIDE BY SIDE"
	title_font_size: f32 = 27
	title_width := rl.MeasureTextEx(tiny5_font, title, title_font_size, 0).x
	rl.DrawTextEx(
		tiny5_font,
		title,
		{math.round(panel_x + (panel_width - title_width) / 2), panel_y + 20},
		title_font_size,
		0,
		COLOR_BACKGROUND,
	)

	button_width: f32 = 160
	button_height: f32 = 30
	button_x := math.round(panel_x + (panel_width - button_width) / 2)

	play_rect := rl.Rectangle{button_x, panel_y + 62, button_width, button_height}
	if draw_menu_button(play_rect, "Play", COLOR_BLUE, COLOR_BLUE_LIGHT, COLOR_BLUE, mouse) {
		switch_scene(state, .CONNECTION)
		state.gameplay_state.mode = .ONLINE
	}
}

draw_menu_button :: proc(
	rect: rl.Rectangle,
	label: cstring,
	base, hover, pressed: rl.Color,
	mouse: rl.Vector2,
) -> bool {
	is_hovered := rl.CheckCollisionPointRec(mouse, rect)
	is_down := is_hovered && rl.IsMouseButtonDown(.LEFT)
	clicked := is_hovered && rl.IsMouseButtonPressed(.LEFT)

	background := pressed if is_down else (hover if is_hovered else base)
	rl.DrawRectangleRec(rect, background)

	text_size := rl.MeasureTextEx(tiny5_font, label, 18, 0)
	text_pos := rl.Vector2 {
		math.round(rect.x + (rect.width - text_size.x) / 2),
		math.round(rect.y + (rect.height - text_size.y) / 2),
	}
	rl.DrawTextEx(tiny5_font, label, text_pos, 18, 0, COLOR_TEXT)

	return clicked
}
