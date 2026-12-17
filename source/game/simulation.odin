package game

import "core:fmt"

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

	// Check if there is box on the target tile
	if box, exists := state.gameplay_state.boxes[target_coord]; exists {
		box_target := Coord{target_coord.x + offset_x, target_coord.y + offset_y}

		if (has_box(state, box_target) || is_tile_blocked(state, box_target)) {
			return
		}

		if !is_pushable(state, target_coord) {
			return
		}

		// Move the box in the map and update its internal position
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

					for coord in coords_to_move {
						box := state.gameplay_state.boxes[coord]
						box_target := Coord{coord.x + dx, coord.y + dy}

						if (is_out_of_bounds(state, box_target) ||
							   has_box(state, box_target) ||
							   is_tile_blocked(state, box_target) ||
							   has_player(state, box_target)) {
							continue
						}

						delete_key(&state.gameplay_state.boxes, coord)
						state.gameplay_state.boxes[box_target] = box
					}
				}
			}
		}
	}

	player.pos = target_coord
}

apply_action :: proc(state: ^GameState, action: Action, player_type: PlayerType) {
	player := get_player(state, player_type)
	coord := player.pos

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
	apply_action(state, action, player_type)

	if state.client.is_active && state.gameplay_state.mode == .ONLINE {
		send_action(&game_state.client, action)
	}
	if action == .RESET_LEVEL {
		net_send_line(&state.client, fmt.tprintf("LEVEL_ID %d", i32(state.gameplay_state.current_level)))
	}
}
