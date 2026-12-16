package game

Lock :: struct {
	color:     BoxColor,
	is_unlocked: bool,
}

get_locks_by_color :: proc(state: ^GameState, color: BoxColor) -> [dynamic]^Lock {
	all := make([dynamic]^Lock, context.temp_allocator)

	for coord, &value in state.gameplay_state.locks {
		if value.color == color {
			append(&all, &value)
		}
	}
	return all
}