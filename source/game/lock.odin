package game

Lock :: struct {
	color:     BoxColor,
	is_unlocked: bool,
}

get_lock_by_color :: proc(state: ^GameState, color: BoxColor) -> (exists: bool, lock: ^Lock) {
	for coord, &value in state.gameplay_state.locks {
		if value.color == color {
			return true, &value
		}
	}
	return false, nil
}