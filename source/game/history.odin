package game

import "core:log"

push_action :: proc(state: ^GameState, action: Action) {
	state.gameplay_state.pepa_history[0] = state.gameplay_state.pepa_history[1]
	state.gameplay_state.pepa_history[1] = state.gameplay_state.pepa_history[2]
	state.gameplay_state.pepa_history[2] = action
}

pop_action :: proc(state: ^GameState) -> (ok: bool, action: Action) {
	action = state.gameplay_state.pepa_history[2]
	if action == {} {
		return false, {}
	}

    if action != .MOVE_UP && action != .MOVE_DOWN && action != .MOVE_LEFT && action != .MOVE_RIGHT {
        return
    }

	state.gameplay_state.pepa_history[2] = state.gameplay_state.pepa_history[1]
	state.gameplay_state.pepa_history[1] = state.gameplay_state.pepa_history[0]
	state.gameplay_state.pepa_history[0] = {}
	return true, action
}

undo_move :: proc(state: ^GameState) {
	exist, action := pop_action(state)
	if !exist {
		log.info("No action to undo")
		return
	}

	#partial switch action {
	case .MOVE_UP:
		execute_action(state, .MOVE_DOWN, state.gameplay_state.primary_player)
	case .MOVE_DOWN:
		execute_action(state, .MOVE_UP, state.gameplay_state.primary_player)
	case .MOVE_LEFT:
		execute_action(state, .MOVE_RIGHT, state.gameplay_state.primary_player)
	case .MOVE_RIGHT:
		execute_action(state, .MOVE_LEFT, state.gameplay_state.primary_player)
    case:

	}
}
