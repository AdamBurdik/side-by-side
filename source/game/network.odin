package game

import "core:fmt"
import "core:log"
import "core:strconv"
import "core:strings"

DEFAULT_WS_ENDPOINT :: #config(SIDE_BY_SIDE_WS_ADDRESS, "wss://dev.kersonik.me/ws")
DEFAULT_TCP_ENDPOINT :: "92.5.10.239:4644"

DEFAULT_ENDPOINT :: DEFAULT_WS_ENDPOINT when ODIN_OS == .JS else DEFAULT_TCP_ENDPOINT

Client :: struct {
	is_active:       bool,
	room_id:         i32,
	is_partner_here: bool,
	last_error:      string,
	platform:        Platform_Net,
}

start_network_client :: proc(client: ^Client, endpoint := DEFAULT_ENDPOINT) -> bool {
	if client.is_active do stop_network_client(client)
	return platform_net_connect(client, endpoint)
}

stop_network_client :: proc(client: ^Client) {
	if !client.is_active do return
	platform_net_close(client)
	client^ = Client {
		room_id = -1,
	}
}

host_room :: proc(client: ^Client) {
	net_send_line(client, "HOST")
	// ahoj
}

connect_room :: proc(client: ^Client, id: i32) {
	net_send_line(client, fmt.tprintf("JOIN %d", id))
}

send_action :: proc(client: ^Client, action: Action) {
	if !client.is_active || client.room_id == -1 do return
	net_send_line(client, fmt.tprintf("ACTION %d", i32(action)))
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
	if !client.is_active do return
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
		if id, ok := strconv.parse_int(parts[1]); ok {
			client.room_id = i32(id)
		}
		if len(parts) >= 3 {
			role := parts[2]
			if role == "A" {
				state.gameplay_state.primary_player = .PLAYER_A
			} else {
				state.gameplay_state.primary_player = .PLAYER_B
				client.is_partner_here = true
			}
		}
		state.gameplay_state.mode = .ONLINE

	case "PARTNER_JOINED":
		client.is_partner_here = true
		switch_scene(state, .GAMEPLAY)

	case "PARTNER_LEFT":
		client.is_partner_here = false
		// client.room_id = -1
		client.last_error = "Partner disconnected"
		switch_scene(state, .LOBBY)

	case "ACTION":
		if len(parts) < 2 do return
		if raw_action, ok := strconv.parse_int(parts[1]); ok {
			action := Action(raw_action)
			player_type: PlayerType =
				.PLAYER_A if state.gameplay_state.primary_player == .PLAYER_B else .PLAYER_B
			apply_action(state, action, player_type)
		}

	case "PING":
		if len(parts) < 3 do return
		px, ok_x := strconv.parse_int(parts[1])
		py, ok_y := strconv.parse_int(parts[2])
		if ok_x && ok_y {
			_ = px
			_ = py
		}
	case "LEVEL_ID":
		if len(parts) < 3 do return
		level_id, ok := strconv.parse_int(parts[1])
		if ok {
			state.gameplay_state.current_level = LevelId(level_id)
		}

	case "ERR":
		if len(parts) >= 2 {
			client.last_error = strings.clone(parts[1], context.temp_allocator)
		}
	}
}
