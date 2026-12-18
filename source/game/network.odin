package game

import "core:fmt"
import "core:log"
import "core:strconv"
import "core:strings"

DEFAULT_WS_ENDPOINT :: #config(SIDE_BY_SIDE_WS_ADDRESS, "wss://dev.kersonik.me/ws")
DEFAULT_TCP_ENDPOINT :: "92.5.10.239:4644"

DEFAULT_ENDPOINT :: DEFAULT_WS_ENDPOINT when ODIN_OS == .JS else DEFAULT_TCP_ENDPOINT

Client :: struct {
	is_active:          bool,
	room_id:            i32,
	is_partner_here:    bool,
	disconnect_pending: bool,
	last_error:         string,
	last_error_owned:   bool,
	platform:           Platform_Net,
}

clear_client_error :: proc(client: ^Client) {
	if client.last_error_owned && len(client.last_error) > 0 {
		delete(client.last_error)
	}
	client.last_error = ""
	client.last_error_owned = false
}

set_client_error :: proc(client: ^Client, msg: string, clone := false) {
	if !clone &&
	   raw_data(msg) == raw_data(client.last_error) &&
	   len(msg) == len(client.last_error) {
		return
	}

	if clone {
		copied := strings.clone(msg)
		clear_client_error(client)
		client.last_error = copied
		client.last_error_owned = true
	} else {
		clear_client_error(client)
		client.last_error = msg
		client.last_error_owned = false
	}
}

start_network_client :: proc(client: ^Client, endpoint := DEFAULT_ENDPOINT) -> bool {
	if client.is_active do stop_network_client(client)
	clear_client_error(client)
	return platform_net_connect(client, endpoint)
}

stop_network_client :: proc(client: ^Client) {
	if !client.is_active do return
	platform_net_close(client)
	last_error := client.last_error
	last_error_owned := client.last_error_owned
	client^ = Client {
		room_id          = -1,
		last_error       = last_error,
		last_error_owned = last_error_owned,
	}
}

handle_disconnect :: proc(state: ^GameState, reason: string) {
	client := &state.client
	set_client_error(client, reason)
	stop_network_client(client)
	switch_scene(state, .CONNECTION)
}

host_room :: proc(client: ^Client) {
	net_send_line(client, "HOST")
}

connect_room :: proc(client: ^Client, id: i32) {
	net_send_line(client, fmt.tprintf("JOIN %d", id))
}

send_action :: proc(client: ^Client, action: Action, level_id: LevelId) {
	if !client.is_active || client.room_id == -1 do return
	net_send_line(client, fmt.tprintf("ACTION %d %d", i32(action), i32(level_id)))
}

send_level_id :: proc(client: ^Client, level_id: LevelId) {
	if !client.is_active || client.room_id == -1 do return
	net_send_line(client, fmt.tprintf("LEVEL_ID %d", i32(level_id)))
}

send_restart :: proc(client: ^Client) {
	if !client.is_active || client.room_id == -1 do return
	net_send_line(client, "RESTART")
}

send_ping :: proc(client: ^Client, pos: Coord) {
	if !client.is_active || client.room_id == -1 do return
	net_send_line(client, fmt.tprintf("PING %d %d", pos.x, pos.y))
}

net_send_line :: proc(client: ^Client, msg: string) {
	if !client.is_active || client.disconnect_pending do return
	platform_net_send(client, msg)
}

network_update :: proc(state: ^GameState) {
	client := &state.client
	if !client.is_active do return
	platform_net_poll(state)
}

handle_packet :: proc(client: ^Client, state: ^GameState, line: string) {
	parts := strings.split(line, " ", context.temp_allocator)
	if len(parts) == 0 do return

	log.infof("Got network message: %s", line)

	switch parts[0] {
	case "ROOM":
		if len(parts) < 3 do return
		id, ok := strconv.parse_int(parts[1])
		if !ok do return
		client.room_id = i32(id)
		role := parts[2]
		if role == "A" {
			state.gameplay_state.primary_player = .PLAYER_A
			client.is_partner_here = false
		} else {
			state.gameplay_state.primary_player = .PLAYER_B
			client.is_partner_here = true
		}
		state.gameplay_state.mode = .ONLINE

	case "PARTNER_JOINED":
		client.is_partner_here = true
		clear_client_error(client)
		switch_scene(state, .GAMEPLAY)

	case "PARTNER_LEFT":
		client.is_partner_here = false
		set_client_error(client, "Partner disconnected")
		switch_scene(state, .LOBBY)

	case "ACTION":
		if len(parts) < 2 do return
		raw_action, ok := strconv.parse_int(parts[1])
		if !ok do return
		if raw_action < int(min(Action)) || raw_action > int(max(Action)) {
			return
		}
		if len(parts) >= 3 {
			if raw_level, ok_level := strconv.parse_int(parts[2]);
			   ok_level && LevelId(raw_level) != state.gameplay_state.current_level {
				return
			}
		}
		action := Action(raw_action)
		player_type: PlayerType =
			.PLAYER_A if state.gameplay_state.primary_player == .PLAYER_B else .PLAYER_B
		apply_action(state, action, player_type)
		update_level(state)

	case "PING":
		if len(parts) < 3 do return
		px, ok_x := strconv.parse_int(parts[1])
		py, ok_y := strconv.parse_int(parts[2])
		if ok_x && ok_y {
			_ = px
			_ = py
		}

	case "LEVEL_ID":
		if len(parts) < 2 do return
		if raw_level, ok := strconv.parse_int(parts[1]); ok {
			target_level := LevelId(raw_level)
			if state.gameplay_state.current_level != target_level {
				state.gameplay_state.current_level = target_level
				reset_level(state)
				update_level(state)
			}
		}

	case "ERR":
		if len(parts) >= 2 {
			err_msg := strings.join(parts[1:], " ", context.temp_allocator)
			set_client_error(client, err_msg, clone = true)
		}
	}
}
