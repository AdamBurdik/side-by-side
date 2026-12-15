package game

import random "core:math/rand"

load_level_1 :: proc(state: ^GameState) {
	// Player A side
	for y: i32 = 0; y < BOARD_HEIGHT; y += 1 {
		for x: i32 = 0; x < HALF_WIDTH; x += 1 {
			state.gameplay_state.tiles[{x, y}] = 0
		}
	}

	for y: i32 = 0; y < BOARD_HEIGHT; y += 1 {
		state.gameplay_state.tiles[{HALF_WIDTH, y}] = 1
	}

	// Player B side
	for y: i32 = 0; y < BOARD_HEIGHT; y += 1 {
		for x: i32 = HALF_WIDTH + 1; x < BOARD_WIDTH; x += 1 {
			state.gameplay_state.tiles[{x, y}] = 0
		}
	}

	// Boxes
	state.gameplay_state.boxes[{9, 7}] = {0, .BROWN}
	state.gameplay_state.boxes[{17, 7}] = {1, .BROWN}

	// Locks
	state.gameplay_state.locks[{11, 4}] = {.GREEN, false}
	state.gameplay_state.locks[{15, 4}] = {.YELLOW, false}

	// Starting positions
	state.gameplay_state.player_a.pos = {4, 6}
	state.gameplay_state.player_b.pos = {17, 6}
}

update_level_1 :: proc(state: ^GameState) {
	for coord, box in state.gameplay_state.boxes {
		if box.id == 0 {
			yellow_lock := &state.gameplay_state.locks[{15, 4}]
			yellow_lock.is_unlocked = coord == {11, 7}
		}
		if box.id == 1 {
			green_lock := &state.gameplay_state.locks[{11, 4}]
			green_lock.is_unlocked = coord == {15, 7}
		}
	}
}
