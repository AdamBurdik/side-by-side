package game

import "core:log"
import random "core:math/rand"
import rl "vendor:raylib"


BOARD_WIDTH :: 20
BOARD_HEIGHT :: 10
TILE_SIZE :: 24

ModeType :: enum {
	LOCAL,
	ONLINE,
}

PlayerType :: enum {
	PLAYER_A,
	PLAYER_B,
}

GameplayState :: struct {
	player_a_pos:   Coord,
	player_b_pos:   Coord,
	tiles:          map[Coord]i32,
	mode:           ModeType,
	primary_player: PlayerType,
}

Coord :: struct {
	x: i32,
	y: i32,
}

load_level :: proc(state: ^GameState, level_id: i32) {
	clear(&state.gameplay_state.tiles)

	for y: i32 = 0; y < BOARD_HEIGHT; y += 1 {
		for x: i32 = 0; x < BOARD_WIDTH / 2 - 1; x += 1 {
			state.gameplay_state.tiles[{x, y}] = random.int32_range(0, 2)
		}
	}

	for y: i32 = 0; y < BOARD_HEIGHT; y += 1 {
		for x: i32 = BOARD_WIDTH / 2; x < BOARD_WIDTH; x += 1 {
			state.gameplay_state.tiles[{x, y}] = random.int32_range(0, 2)
		}
	}

	// Starting positions
	state.gameplay_state.player_a_pos = {3, 3}
	state.gameplay_state.player_b_pos = {14, 1}
}

draw_tiles :: proc(state: ^GameState) {
	for coord, tile_id in state.gameplay_state.tiles {
		color: rl.Color
		switch tile_id {
		case 0:
			color = rl.GRAY
		case 1:
			color = rl.DARKGRAY
		case 2:
			color = rl.ORANGE
		}

		rl.DrawRectangleRec(
			{
				f32(coord.x * TILE_SIZE),
				f32(coord.y * TILE_SIZE) + TILE_SIZE + 6,
				TILE_SIZE,
				TILE_SIZE,
			},
			color,
		)
	}
}

draw_players :: proc(state: ^GameState) {
	coord_a := state.gameplay_state.player_a_pos

	rl.DrawRectangleRec(
		{
			f32(coord_a.x * TILE_SIZE),
			f32(coord_a.y * TILE_SIZE) + TILE_SIZE + 6,
			TILE_SIZE,
			TILE_SIZE,
		},
		rl.RED,
	)

	coord_b := state.gameplay_state.player_b_pos

	rl.DrawRectangleRec(
		{
			f32(coord_b.x * TILE_SIZE),
			f32(coord_b.y * TILE_SIZE) + TILE_SIZE + 6,
			TILE_SIZE,
			TILE_SIZE,
		},
		rl.BLUE,
	)
}

draw_gameplay_state :: proc(state: ^GameState) {
	draw_tiles(state)
	draw_players(state)
}

update_gameplay_state :: proc(state: ^GameState) {
	if rl.IsKeyPressed(rl.KeyboardKey.W) {
		execute_action(state, .MOVE_UP, state.gameplay_state.primary_player)
	}
	if rl.IsKeyPressed(rl.KeyboardKey.S) {
		execute_action(state, .MOVE_DOWN, state.gameplay_state.primary_player)
	}
	if rl.IsKeyPressed(rl.KeyboardKey.A) {
		execute_action(state, .MOVE_LEFT, state.gameplay_state.primary_player)
	}
	if rl.IsKeyPressed(rl.KeyboardKey.D) {
		execute_action(state, .MOVE_RIGHT, state.gameplay_state.primary_player)
	}

	if state.gameplay_state.mode == .LOCAL {
		if rl.IsKeyPressed(rl.KeyboardKey.UP) {
			execute_action(state, .MOVE_UP, .PLAYER_B)
		}
		if rl.IsKeyPressed(rl.KeyboardKey.DOWN) {
			execute_action(state, .MOVE_DOWN, .PLAYER_B)
		}
		if rl.IsKeyPressed(rl.KeyboardKey.LEFT) {
			execute_action(state, .MOVE_LEFT, .PLAYER_B)
		}
		if rl.IsKeyPressed(rl.KeyboardKey.RIGHT) {
			execute_action(state, .MOVE_RIGHT, .PLAYER_B)
		}
	}
}

get_player_pos :: proc(state: ^GameState, player_type: PlayerType) -> ^Coord {
	switch player_type {
	case .PLAYER_A:
		return &state.gameplay_state.player_a_pos
	case .PLAYER_B:
		return &state.gameplay_state.player_b_pos
	}
	log.panicf("Somehow unhandled player enum type")
}
