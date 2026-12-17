package game

import "core:fmt"
import "core:math"
import rl "vendor:raylib"

update_lobby_state :: proc(state: ^GameState) {
	if rl.IsKeyPressed(.ESCAPE) {
		stop_network_client(&state.client)
		switch_scene(state, .CONNECTION)
		return
	}

	if state.client.is_active && state.client.room_id != -1 && state.client.is_partner_here {
		switch_scene(state, .GAMEPLAY)
		state.gameplay_state.mode = .ONLINE
	}
}

draw_lobby_state :: proc(state: ^GameState) {
	mouse := rl.Vector2{get_mouse_x(), get_mouse_y()}

	panel_width: f32 = 240
	panel_height: f32 = 112
	panel_x := math.round((VIRTUAL_WIDTH - panel_width) / 2)
	panel_y := math.round((VIRTUAL_HEIGHT - panel_height) / 2)
	panel_rect := rl.Rectangle{panel_x, panel_y, panel_width, panel_height}

	rl.DrawRectangleRec(panel_rect, COLOR_TILE_LIGHT)
	rl.DrawRectangleLinesEx(panel_rect, 2, COLOR_TILE_EDGE)

	dots_count := int(rl.GetTime() * 2) % 4
	dots := ""
	switch dots_count {
	case 0:
		dots = ""
	case 1:
		dots = "."
	case 2:
		dots = ".."
	case 3:
		dots = "..."
	}

	waiting_text := fmt.ctprintf("WAITING%s", dots)
	draw_lobby_centered(waiting_text, panel_x, panel_width, panel_y + 18, 9, COLOR_PANEL)

	badge_rect := rl.Rectangle{panel_x + 48, panel_y + 38, 144, 40}
	rl.DrawRectangleRec(badge_rect, COLOR_GREEN)

	room_id_text := fmt.ctprintf("%d", state.client.room_id)
	id_size := rl.MeasureTextEx(tiny5_font, room_id_text, 27, 0)
	rl.DrawTextEx(
		tiny5_font,
		room_id_text,
		{
			math.round(badge_rect.x + (badge_rect.width - id_size.x) / 2),
			math.round(badge_rect.y + (badge_rect.height - id_size.y) / 2),
		},
		27,
		0,
		COLOR_BACKGROUND,
	)

	draw_lobby_centered("Room ID", panel_x, panel_width, panel_y + 88, 9, COLOR_PANEL)

	// Cancel button
	cancel_rect := rl.Rectangle{16, VIRTUAL_HEIGHT - 42, 84, 26}
	if draw_lobby_button(
		cancel_rect,
		"Cancel",
		COLOR_PANEL,
		COLOR_BORDER,
		COLOR_PANEL_DARK,
		mouse,
	) {
		stop_network_client(&state.client)
		switch_scene(state, .CONNECTION)
	}
}

draw_lobby_button :: proc(
	rect: rl.Rectangle,
	label: cstring,
	base, hover, pressed: rl.Color,
	mouse: rl.Vector2,
) -> bool {
	is_hovered := rl.CheckCollisionPointRec(mouse, rect)
	is_down := is_hovered && rl.IsMouseButtonDown(.LEFT)
	clicked := is_hovered && rl.IsMouseButtonPressed(.LEFT)

	bg := pressed if is_down else (hover if is_hovered else base)
	rl.DrawRectangleRec(rect, bg)

	text_size := rl.MeasureTextEx(tiny5_font, label, 18, 0)
	text_pos := rl.Vector2 {
		math.round(rect.x + (rect.width - text_size.x) / 2),
		math.round(rect.y + (rect.height - text_size.y) / 2),
	}
	rl.DrawTextEx(tiny5_font, label, text_pos, 18, 0, COLOR_TEXT)

	return clicked
}

draw_lobby_centered :: proc(
	text: cstring,
	span_x, span_width, y, font_size: f32,
	color: rl.Color,
) {
	text_width := rl.MeasureTextEx(tiny5_font, text, font_size, 0).x
	text_x := math.round(span_x + (span_width - text_width) / 2)
	rl.DrawTextEx(tiny5_font, text, {text_x, y}, font_size, 0, color)
}
