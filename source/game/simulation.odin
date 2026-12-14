package game

Action :: enum {
	MOVE_UP,
	MOVE_DOWN,
	MOVE_LEFT,
	MOVE_RIGHT,
}

execute_action :: proc(state: ^GameState, action: Action) {
	switch action {
	case .MOVE_UP:
	case .MOVE_DOWN:
	case .MOVE_LEFT:
	case .MOVE_RIGHT:
	}
}
