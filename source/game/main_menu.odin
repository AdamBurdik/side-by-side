package game

import rl "vendor:raylib"

draw_main_menu_state :: proc(state: ^GameState) {
	mouse_x := get_mouse_x()
	mouse_y := get_mouse_y()

	text_size := rl.MeasureTextEx(tiny5_font, "Play COOP", 18, 0)

	rl.DrawRectangleRec({40, 140, text_size.x + 10, text_size.y + 4}, rl.RED)
	rl.DrawTextEx(tiny5_font, "Play COOP", {40 + 5, 140 + 2}, 18, 0, rl.WHITE)
	if rl.CheckCollisionPointRec(
		   {mouse_x, mouse_y},
		   {40, 140, text_size.x + 10, text_size.y + 4},
	   ) &&
	   rl.IsMouseButtonPressed(.LEFT) {
		switch_scene(state, .GAMEPLAY)
		state.gameplay_state.mode = .LOCAL
	}

	text_size = rl.MeasureTextEx(tiny5_font, "Play Online", 18, 0)

	rl.DrawRectangleRec({40, 175, text_size.x + 10, text_size.y + 4}, rl.RED)
	rl.DrawTextEx(tiny5_font, "Play Online", {40 + 5, 175 + 2}, 18, 0, rl.WHITE)
	if rl.CheckCollisionPointRec(
		   {mouse_x, mouse_y},
		   {40, 175, text_size.x + 10, text_size.y + 4},
	   ) &&
	   rl.IsMouseButtonPressed(.LEFT) {
		switch_scene(state, .CONNECTION)
		state.gameplay_state.mode = .ONLINE
	}
}
