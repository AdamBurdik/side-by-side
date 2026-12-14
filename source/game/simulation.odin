package game

Action :: enum {
	MOVE_UP,
	MOVE_DOWN,
	MOVE_LEFT,
	MOVE_RIGHT,
}

execute_action :: proc(state: ^GameState, action: Action, player_type: PlayerType) {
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
