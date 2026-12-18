package game

Action :: enum {
	MOVE_UP,
	MOVE_DOWN,
	MOVE_LEFT,
	MOVE_RIGHT,
	RESET_LEVEL,
}

is_out_of_bounds :: proc(state: ^GameState, coord: Coord) -> bool {
	return(
		coord.x < 0 ||
		coord.y < 0 ||
		coord.x >= BOARD_WIDTH ||
		coord.y >= state.gameplay_state.board_height \
	)
}

is_out_of_bounds_for_player :: proc(
	state: ^GameState,
	coord: Coord,
	player_type: PlayerType,
) -> bool {
	if is_out_of_bounds(state, coord) {
		return true
	}

	if player_type == .PLAYER_A {
		return coord.x >= HALF_WIDTH
	} else {
		return coord.x < HALF_WIDTH + 1
	}
}

is_tile_blocked :: proc(state: ^GameState, coord: Coord) -> bool {
	if is_out_of_bounds(state, coord) do return true
	if state.gameplay_state.tiles[coord] != .EMPTY do return true

	lock, lock_exists := &state.gameplay_state.locks[coord]
	if lock_exists && !lock.is_unlocked {
		return true
	}

	return false
}

move :: proc(state: ^GameState, player: ^Player, offset_x: i32, offset_y: i32) {
	target_coord := Coord{player.pos.x + offset_x, player.pos.y + offset_y}

	// if is_out_of_bounds_for_player(state, target_coord, player.type) do return
	if is_tile_blocked(state, target_coord) do return
	if has_player(state, target_coord) do return

	if box, exists := state.gameplay_state.boxes[target_coord]; exists {
		box_target := Coord{target_coord.x + offset_x, target_coord.y + offset_y}

		if has_box(state, box_target) ||
		   is_tile_blocked(state, box_target) ||
		   has_player(state, box_target) {
			return
		}

		if !is_pushable(state, target_coord) {
			return
		}

		delete_key(&state.gameplay_state.boxes, target_coord)
		state.gameplay_state.boxes[box_target] = box
	}

	if trigger, exists := state.gameplay_state.triggers[target_coord]; exists {
		if trigger.type == .RESET_LEVEL {
			reset_level(state)
			return
		}
		if trigger.type == .MOVE_TRIGGER {
			if trigger.box_color == .ORANGE || trigger.box_color == .PINK {
				dx, dy: i32
				switch trigger.arrow {
				case .NONE:
				case .UP:
					dy = -1
				case .DOWN:
					dy = 1
				case .LEFT:
					dx = -1
				case .RIGHT:
					dx = 1
				}

				if dx != 0 || dy != 0 {
					coords_to_move := make([dynamic]Coord, context.temp_allocator)
					for coord, box in state.gameplay_state.boxes {
						if box.color == trigger.box_color {
							append(&coords_to_move, coord)
						}
					}

					moved := true
					for moved && len(coords_to_move) > 0 {
						moved = false
						for i := len(coords_to_move) - 1; i >= 0; i -= 1 {
							coord := coords_to_move[i]
							box_target := Coord{coord.x + dx, coord.y + dy}

							if is_out_of_bounds(state, box_target) ||
							   has_box(state, box_target) ||
							   is_tile_blocked(state, box_target) ||
							   has_player(state, box_target) ||
							   box_target == target_coord {
								continue
							}

							box := state.gameplay_state.boxes[coord]
							delete_key(&state.gameplay_state.boxes, coord)
							state.gameplay_state.boxes[box_target] = box
							unordered_remove(&coords_to_move, i)
							moved = true
						}
					}
				}
			}
		}
	}

	player.pos = target_coord
}

apply_action :: proc(state: ^GameState, action: Action, player_type: PlayerType) {
	player := get_player(state, player_type)

	switch action {
	case .MOVE_UP:
		move(state, player, 0, -1)
	case .MOVE_DOWN:
		move(state, player, 0, 1)
	case .MOVE_LEFT:
		move(state, player, -1, 0)
	case .MOVE_RIGHT:
		move(state, player, 1, 0)
	case .RESET_LEVEL:
		reset_level(state)
	}
}

execute_action :: proc(state: ^GameState, action: Action, player_type: PlayerType) {
	action_level := state.gameplay_state.current_level
	apply_action(state, action, player_type)
	update_level(state)

	if state.client.is_active &&
	   state.gameplay_state.mode == .ONLINE &&
	   state.client.room_id != -1 {
		send_action(&state.client, action, action_level)
		if action == .RESET_LEVEL || state.gameplay_state.current_level != action_level {
			send_level_id(&state.client, state.gameplay_state.current_level)
		}
	}
}
