package game

import "core:log"
import random "core:math/rand"
import rl "vendor:raylib"

BOARD_WIDTH :: 27
BOARD_HEIGHT :: 10
TILE_SIZE :: 24

HALF_WIDTH :: BOARD_WIDTH / 2
PEEK_TILES :: 5

ModeType :: enum {
	LOCAL,
	ONLINE,
}

PlayerType :: enum {
	PLAYER_A,
	PLAYER_B,
}

Player :: struct {
	type: PlayerType,
	pos:  Coord,
}

TileId :: enum {
	EMPTY,
	WALL,
}

GameplayState :: struct {
	player_a:       Player,
	player_b:       Player,
	tiles:          map[Coord]TileId,
	mode:           ModeType,
	primary_player: PlayerType,
	boxes:          map[Coord]Box,
	current_level:  LevelId,
	locks:          map[Coord]Lock,
	triggers:       map[Coord]Trigger,
}

Coord :: struct {
	x: i32,
	y: i32,
}

unload_level :: proc(state: ^GameState) {
	clear(&state.gameplay_state.tiles)
	clear(&state.gameplay_state.boxes)
	clear(&state.gameplay_state.locks)
}

get_view_bounds :: proc(primary: PlayerType) -> (min_x: i32, max_x: i32) {
	if primary == .PLAYER_A {
		return 0, HALF_WIDTH + 1 + PEEK_TILES
	} else {
		return HALF_WIDTH - PEEK_TILES, BOARD_WIDTH
	}
}

get_board_offset_x :: proc(primary: PlayerType) -> f32 {
	min_x, max_x := get_view_bounds(primary)
	if primary == .PLAYER_A {
		return -f32(min_x * TILE_SIZE)
	} else {
		return f32(VIRTUAL_WIDTH) - f32(max_x * TILE_SIZE)
	}
}

draw_tiles :: proc(state: ^GameState) {
	primary := state.gameplay_state.primary_player
	min_x, max_x := get_view_bounds(primary)
	tile_offset := get_board_offset_x(primary)

	for coord, tile_id in state.gameplay_state.tiles {
		if coord.x < min_x || coord.x >= max_x {
			continue
		}

		x := f32(coord.x * TILE_SIZE) + tile_offset
		y := f32(coord.y * TILE_SIZE) + TILE_SIZE + 6

		rl.DrawTextureEx(get_tile_texture(tile_id), {x, y}, 0, 1, rl.WHITE)

		trigger, trigger_exist := &state.gameplay_state.triggers[coord]
		if trigger_exist {
			rl.DrawTextureEx(get_trigger_texture(trigger), {x, y}, 0, 1, rl.WHITE)
		}

		lock, lock_exists := state.gameplay_state.locks[coord]
		if lock_exists {
			if !lock.is_unlocked {
				rl.DrawTextureEx(get_lock_texture(lock.color), {x, y}, 0, 1, rl.WHITE)
			}
		}

		box, exists := &state.gameplay_state.boxes[coord]
		if exists {
			rl.DrawTextureEx(get_box_texture(box), {x, y}, 0, 1, rl.WHITE)
		}
	}
}

draw_players :: proc(state: ^GameState) {
	primary := state.gameplay_state.primary_player
	min_x, max_x := get_view_bounds(primary)
	tile_offset := get_board_offset_x(primary)

	coord_a := state.gameplay_state.player_a.pos
	if coord_a.x >= min_x && coord_a.x < max_x {
		rl.DrawTextureEx(
			red_player_texture,
			{f32(coord_a.x * TILE_SIZE) + tile_offset, f32(coord_a.y * TILE_SIZE) + TILE_SIZE + 6},
			0,
			1,
			rl.WHITE,
		)
	}

	coord_b := state.gameplay_state.player_b.pos
	if coord_b.x >= min_x && coord_b.x < max_x {
		rl.DrawTextureEx(
			blue_player_texture,
			{f32(coord_b.x * TILE_SIZE) + tile_offset, f32(coord_b.y * TILE_SIZE) + TILE_SIZE + 6},
			0,
			1,
			rl.WHITE,
		)
	}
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
	if rl.IsKeyPressed(.R) {
		execute_action(state, .RESET_LEVEL, state.gameplay_state.primary_player)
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

	update_level(state)
}

get_player :: proc(state: ^GameState, player_type: PlayerType) -> ^Player {
	if player_type == .PLAYER_A {
		return &state.gameplay_state.player_a
	} else {
		return &state.gameplay_state.player_b
	}
}

get_primary_player :: proc(state: ^GameState) -> ^Player {
	if state.gameplay_state.primary_player == .PLAYER_A {
		return &state.gameplay_state.player_a
	} else {
		return &state.gameplay_state.player_b
	}
}
