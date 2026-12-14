package game

import "core:fmt"
import "core:math"
import "core:strconv"
import rl "vendor:raylib"

ConnectionState :: struct {
	room_id_buffer: [10]u8,
	room_id_edit:   bool,
	local_error:    string,
	role:           PlayerType,
}

reset_connection_state :: proc(connection_state: ^ConnectionState) {
	connection_state^ = {
		role = .PLAYER_A,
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
		role := connection_state.role
		switch_scene(state, .GAMEPLAY)
		state.gameplay_state.mode = .ONLINE
		state.gameplay_state.primary_player = role
	}
}

draw_connection_state :: proc(state: ^GameState) {
	connection_state := &state.connection_state
	client := &state.client

	scale, offset := view_transform()
	rl.SetMouseOffset(i32(-offset.x), i32(-offset.y))
	rl.SetMouseScale(1 / scale, 1 / scale)
	defer {
		rl.SetMouseOffset(0, 0)
		rl.SetMouseScale(1, 1)
	}

	rl.GuiSetFont(tiny5_font)
	rl.GuiSetStyle(.DEFAULT, i32(rl.GuiDefaultProperty.TEXT_SIZE), 18)
	rl.GuiSetStyle(.DEFAULT, i32(rl.GuiDefaultProperty.TEXT_SPACING), 0)

	column_width: f32 = 160
	column_gap: f32 = 28
	total_width := column_width * 2 + column_gap
	host_column_x := math.round((VIRTUAL_WIDTH - total_width) / 2)
	join_column_x := host_column_x + column_width + column_gap
	divider_x := i32(host_column_x + column_width + column_gap / 2)

	label_y: f32 = 100
	control_y: f32 = 114
	control_height: f32 = 28

	draw_centered_in_span("HOST", host_column_x, column_width, label_y, 9, rl.LIGHTGRAY)
	if rl.GuiButton({host_column_x, control_y, column_width, control_height}, "Host Room") {
		connection_state.local_error = ""
		if client.is_active || start_network_client(client) {
			host_room(client)
			switch_scene(state, .LOBBY)
		}
	}

	rl.DrawLine(divider_x, i32(label_y), divider_x, i32(control_y + control_height), rl.GRAY)

	draw_centered_in_span("JOIN", join_column_x, column_width, label_y, 9, rl.LIGHTGRAY)

	textbox_width: f32 = 102
	join_button_width: f32 = 52
	input_gap := column_width - textbox_width - join_button_width

	if rl.GuiTextBox(
		{join_column_x, control_y, textbox_width, control_height},
		cstring(&connection_state.room_id_buffer[0]),
		len(connection_state.room_id_buffer),
		connection_state.room_id_edit,
	) {
		connection_state.room_id_edit = !connection_state.room_id_edit
	}
	filter_digits_only(connection_state.room_id_buffer[:])

	join_clicked := rl.GuiButton(
		{join_column_x + textbox_width + input_gap, control_y, join_button_width, control_height},
		"Join",
	)
	submit_pressed := connection_state.room_id_edit && rl.IsKeyPressed(.ENTER)

	if join_clicked || submit_pressed {
		connection_state.local_error = ""
		raw_id := string(cstring(&connection_state.room_id_buffer[0]))
		if room_id, ok := strconv.parse_int(raw_id); ok && room_id >= 0 {
			if client.is_active || start_network_client(client) {
				connect_room(client, i32(room_id))
			}
		} else {
			connection_state.local_error = "Invalid room ID"
		}
	}

	error_message :=
		connection_state.local_error if connection_state.local_error != "" else client.last_error
	if error_message != "" {
		draw_centered_in_span(fmt.ctprintf("%s", error_message), 0, VIRTUAL_WIDTH, 160, 9, rl.RED)
	}

	back_text_size := rl.MeasureTextEx(tiny5_font, "Back", 18, 0)
	back_button_width := back_text_size.x + 16
	back_button_height: f32 = 24
	if rl.GuiButton(
		{16, VIRTUAL_HEIGHT - back_button_height - 16, back_button_width, back_button_height},
		"Back",
	) {
		stop_network_client(client)
		switch_scene(state, .MAIN_MENU)
	}
}

@(private = "file")
draw_centered_in_span :: proc(
	text: cstring,
	span_x, span_width, y, font_size: f32,
	color: rl.Color,
) {
	text_width := rl.MeasureTextEx(tiny5_font, text, font_size, 0).x
	text_x := math.round(span_x + (span_width - text_width) / 2)
	rl.DrawTextEx(tiny5_font, text, {text_x, y}, font_size, 0, color)
}

@(private = "file")
filter_digits_only :: proc(buffer: []u8) {
	write_index := 0
	for char in buffer[:len(buffer) - 1] {
		if char == 0 do break
		if char >= '0' && char <= '9' {
			buffer[write_index] = char
			write_index += 1
		}
	}
	for &char in buffer[write_index:] {
		char = 0
	}
}
