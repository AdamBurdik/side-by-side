package game

Action :: enum {
	MOVE_UP,
	MOVE_DOWN,
	MOVE_LEFT,
	MOVE_RIGHT,
}

apply_action :: proc(state: ^GameState, action: Action, player_type: PlayerType) {
	coord := get_player_pos(state, player_type)

	switch action {
	case .MOVE_UP:
		coord.y -= 1
	case .MOVE_DOWN:
		coord.y += 1
	case .MOVE_LEFT:
		coord.x -= 1
	case .MOVE_RIGHT:
		coord.x += 1
	}
}

execute_action :: proc(state: ^GameState, action: Action, player_type: PlayerType) {
	apply_action(state, action, player_type)

	if state.client.is_active && state.gameplay_state.mode == .ONLINE {
		send_action(&game_state.client, action)
	}
}
