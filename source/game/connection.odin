package game

import "core:fmt"
import "core:math"
import "core:strconv"
import rl "vendor:raylib"

ConnectionState :: struct {
	room_id_buffer:   [10]u8,
	room_id_len:      int,
	room_id_edit:     bool,
	local_errorrrrrr: string,
	cursor_timer:     f32,
}

reset_connection_state :: proc(connection_state: ^ConnectionState) {
	connection_state^ = {
		room_id_edit = true,
	}
}

update_connection_state :: proc(state: ^GameState) {
	connection_state := &state.connection_state
	client := &state.client

	if rl.IsKeyPressed(.ESCAPE) {
		stop_network_client(client)
		switch_scene(state, .MAIN_MENU)
		return
	}

	if client.is_active && client.room_id != -1 && client.is_partner_here {
		switch_scene(state, .GAMEPLAY)
		state.gameplay_state.mode = .ONLINE
		return
	}

	if connection_state.room_id_edit {
		connection_state.cursor_timer += rl.GetFrameTime()

		for {
			key := rl.GetCharPressed()
			if key == 0 do break
			if key >= '0' &&
			   key <= '9' &&
			   connection_state.room_id_len < len(connection_state.room_id_buffer) - 1 {
				connection_state.room_id_buffer[connection_state.room_id_len] = u8(key)
				connection_state.room_id_len += 1
				connection_state.room_id_buffer[connection_state.room_id_len] = 0
				connection_state.local_errorrrrrr = ""
			}
		}

		if (rl.IsKeyPressed(.BACKSPACE) || rl.IsKeyPressedRepeat(.BACKSPACE)) &&
		   connection_state.room_id_len > 0 {
			connection_state.room_id_len -= 1
			connection_state.room_id_buffer[connection_state.room_id_len] = 0
			connection_state.local_errorrrrrr = ""
		}

		if rl.IsKeyPressed(.ENTER) {
			try_join_room(connection_state, client)
		}
	}
}

draw_connection_state :: proc(state: ^GameState) {
	connection_state := &state.connection_state
	client := &state.client

	mouse := rl.Vector2{get_mouse_x(), get_mouse_y()}

	panel_width: f32 = 340
	panel_height: f32 = 120
	panel_x := math.round((VIRTUAL_WIDTH - panel_width) / 2)
	panel_y := math.round((VIRTUAL_HEIGHT - panel_height) / 2)
	panel_rect := rl.Rectangle{panel_x, panel_y, panel_width, panel_height}

	rl.DrawRectangleRec(panel_rect, COLOR_TILE_LIGHT)
	rl.DrawRectangleLinesEx(panel_rect, 2, COLOR_TILE_EDGE)

	control_y := panel_y + 44
	control_height: f32 = 30

	// Host button
	host_rect := rl.Rectangle{panel_x + 20, control_y, 100, control_height}
	if draw_colored_button(host_rect, "Host", COLOR_RED, COLOR_RED_LIGHT, COLOR_RED_DARK, mouse) {
		connection_state.local_errorrrrrr = ""
		if client.is_active || start_network_client(client) {
			host_room(client)
			switch_scene(state, .LOBBY)
		}
	}

	// Join input
	textbox_rect := rl.Rectangle{panel_x + 144, control_y, 112, control_height}
	if rl.IsMouseButtonPressed(.LEFT) {
		connection_state.room_id_edit = rl.CheckCollisionPointRec(mouse, textbox_rect)
	}

	rl.DrawRectangleRec(textbox_rect, COLOR_TILE_LIGHT)
	input_border := COLOR_BLUE if connection_state.room_id_edit else COLOR_TILE_EDGE
	rl.DrawRectangleLinesEx(textbox_rect, 2, input_border)

	input_text: cstring =
		"Room ID" if connection_state.room_id_len == 0 else cstring(&connection_state.room_id_buffer[0])
	input_color := COLOR_TEXT_DIM if connection_state.room_id_len == 0 else COLOR_BACKGROUND
	text_pos := rl.Vector2{textbox_rect.x + 8, textbox_rect.y + 6}
	rl.DrawTextEx(tiny5_font, input_text, text_pos, 18, 0, input_color)

	if connection_state.room_id_edit {
		connection_state.cursor_timer += rl.GetFrameTime()

		digit_keys := [10]rl.KeyboardKey {
			.ZERO,
			.ONE,
			.TWO,
			.THREE,
			.FOUR,
			.FIVE,
			.SIX,
			.SEVEN,
			.EIGHT,
			.NINE,
		}
		numpad_keys := [10]rl.KeyboardKey {
			.KP_0,
			.KP_1,
			.KP_2,
			.KP_3,
			.KP_4,
			.KP_5,
			.KP_6,
			.KP_7,
			.KP_8,
			.KP_9,
		}

		for digit in 0 ..< 10 {
			if (rl.IsKeyPressed(digit_keys[digit]) || rl.IsKeyPressed(numpad_keys[digit])) &&
			   connection_state.room_id_len < len(connection_state.room_id_buffer) - 1 {
				connection_state.room_id_buffer[connection_state.room_id_len] = u8('0' + digit)
				connection_state.room_id_len += 1
				connection_state.room_id_buffer[connection_state.room_id_len] = 0
				connection_state.local_errorrrrrr = ""
			}
		}

		if (rl.IsKeyPressed(.BACKSPACE) || rl.IsKeyPressedRepeat(.BACKSPACE)) &&
		   connection_state.room_id_len > 0 {
			connection_state.room_id_len -= 1
			connection_state.room_id_buffer[connection_state.room_id_len] = 0
			connection_state.local_errorrrrrr = ""
		}

		if rl.IsKeyPressed(.ENTER) || rl.IsKeyPressed(.KP_ENTER) {
			try_join_room(connection_state, client)
		}
	}

	join_rect := rl.Rectangle{panel_x + 262, control_y, 58, control_height}
	if draw_colored_button(join_rect, "Join", COLOR_BLUE, COLOR_BLUE_LIGHT, COLOR_BLUE, mouse) {
		try_join_room(connection_state, client)
	}

	draw_centered_in_span("ONLINE", panel_x, panel_width, panel_y + 16, 18, COLOR_BACKGROUND)

	error_message :=
		connection_state.local_errorrrrrr if connection_state.local_errorrrrrr != "" else client.last_error
	if error_message != "" {
		draw_centered_in_span(
			fmt.ctprintf("%s", error_message),
			panel_x,
			panel_width,
			panel_y + 92,
			9,
			COLOR_RED,
		)
	}

	// Back button
	back_rect := rl.Rectangle{16, VIRTUAL_HEIGHT - 42, 72, 26}
	if draw_colored_button(back_rect, "Back", COLOR_PANEL, COLOR_BORDER, COLOR_PANEL_DARK, mouse) {
		stop_network_client(client)
		switch_scene(state, .MAIN_MENU)
	}
}

draw_colored_button :: proc(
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

try_join_room :: proc(connection_state: ^ConnectionState, client: ^Client) {
	connection_state.local_errorrrrrr = ""
	raw_id := string(cstring(&connection_state.room_id_buffer[0]))
	if room_id, ok := strconv.parse_int(raw_id); ok && room_id >= 0 {
		if client.is_active || start_network_client(client) {
			connect_room(client, i32(room_id))
		}
	} else {
		connection_state.local_errorrrrrr = "Invalid room ID"
	}
}

draw_centered_in_span :: proc(
	text: cstring,
	span_x, span_width, y, font_size: f32,
	color: rl.Color,
) {
	text_width := rl.MeasureTextEx(tiny5_font, text, font_size, 0).x
	text_x := math.round(span_x + (span_width - text_width) / 2)
	rl.DrawTextEx(tiny5_font, text, {text_x, y}, font_size, 0, color)
}
