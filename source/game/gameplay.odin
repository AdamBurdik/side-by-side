package game

import "core:log"
import random "core:math/rand"
import rl "vendor:raylib"

BOARD_WIDTH :: 27
TILE_SIZE :: 24

HALF_WIDTH :: BOARD_WIDTH / 2
PEEK_TILES :: 5

VISIBLE_HEIGHT :: 10
VERTICAL_MARGIN :: 3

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

OtherShit :: enum {
	INSTRUCTION_NOTE_1,
	INSTRUCTION_NOTE_2,
	CONGRATULATION_NOTE,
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
	board_height:   i32,
	camera_y:       i32,
	other_shit:     map[Coord]OtherShit,
	pepa_history:   [3]Action,
}

Coord :: struct {
	x: i32,
	y: i32,
}

get_view_bounds :: proc(primary: PlayerType) -> (min_x: i32, max_x: i32) {
	if primary == .PLAYER_A {
		return 0, HALF_WIDTH + 1 + PEEK_TILES
	} else {
		return HALF_WIDTH - PEEK_TILES, BOARD_WIDTH
	}
}

get_camera_bounds_y :: proc(state: ^GameState) -> (min_y: i32, max_y: i32) {
	board_h := state.gameplay_state.board_height
	if board_h <= 0 {
		return 0, VISIBLE_HEIGHT
	}
	if board_h <= VISIBLE_HEIGHT {
		return 0, board_h
	}
	min_y = state.gameplay_state.camera_y
	max_y = min(min_y + VISIBLE_HEIGHT, board_h)
	return min_y, max_y
}

get_board_offset_y :: proc(min_y: i32) -> f32 {
	return f32(TILE_SIZE + 6) - f32(min_y * TILE_SIZE)
}

get_board_offset_x :: proc(primary: PlayerType) -> f32 {
	min_x, max_x := get_view_bounds(primary)
	if primary == .PLAYER_A {
		return -f32(min_x * TILE_SIZE)
	} else {
		return f32(VIRTUAL_WIDTH) - f32(max_x * TILE_SIZE)
	}
}

update_camera_y :: proc(state: ^GameState) {
	gs := &state.gameplay_state
	if gs.board_height <= VISIBLE_HEIGHT {
		gs.camera_y = 0
		return
	}

	py := get_primary_player(state).pos.y

	if py - gs.camera_y < VERTICAL_MARGIN {
		gs.camera_y = py - VERTICAL_MARGIN
	}
	if (gs.camera_y + VISIBLE_HEIGHT - 1) - py < VERTICAL_MARGIN {
		gs.camera_y = py + VERTICAL_MARGIN - (VISIBLE_HEIGHT - 1)
	}

	gs.camera_y = clamp(gs.camera_y, 0, gs.board_height - VISIBLE_HEIGHT)
}

draw_tiles :: proc(state: ^GameState) {
	primary := state.gameplay_state.primary_player
	min_x, max_x := get_view_bounds(primary)
	offset_x := get_board_offset_x(primary)

	min_y, max_y := get_camera_bounds_y(state)
	offset_y := get_board_offset_y(min_y)

	for coord, tile_id in state.gameplay_state.tiles {
		if coord.x < min_x || coord.x >= max_x || coord.y < min_y || coord.y >= max_y {
			continue
		}

		x := f32(coord.x * TILE_SIZE) + offset_x
		y := f32(coord.y * TILE_SIZE) + offset_y

		rl.DrawTextureEx(get_tile_texture(tile_id), {x, y}, 0, 1, rl.WHITE)

		if trigger, ok := &state.gameplay_state.triggers[coord]; ok {
			if exists, texture := get_trigger_texture(trigger); exists {
				rl.DrawTextureEx(texture, {x, y}, 0, 1, rl.WHITE)
			}
		}

		if lock, ok := state.gameplay_state.locks[coord]; ok && !lock.is_unlocked {
			rl.DrawTextureEx(get_lock_texture(lock.color), {x, y}, 0, 1, rl.WHITE)
		}

		if box, ok := &state.gameplay_state.boxes[coord]; ok {
			rl.DrawTextureEx(get_box_texture(box), {x, y}, 0, 1, rl.WHITE)
		}
	}

	for coord, other_shit in state.gameplay_state.other_shit {
		x := f32(coord.x * TILE_SIZE) + offset_x
		y := f32(coord.y * TILE_SIZE) + offset_y

		if state.gameplay_state.primary_player == .PLAYER_A && other_shit == .INSTRUCTION_NOTE_1 {
			rl.DrawTextureEx(instruction_note_1_texture, {x, y}, 0, 1, rl.WHITE)
		}
		if state.gameplay_state.primary_player == .PLAYER_B && other_shit == .INSTRUCTION_NOTE_2 {
			rl.DrawTextureEx(instruction_note_2_texture, {x, y}, 0, 1, rl.WHITE)
		}
		if other_shit == .CONGRATULATION_NOTE {
			rl.DrawTextureEx(instruction_note_3_texture, {x, y}, 0, 1, rl.WHITE)
		}
	}
}

draw_players :: proc(state: ^GameState) {
	primary := state.gameplay_state.primary_player
	min_x, max_x := get_view_bounds(primary)
	offset_x := get_board_offset_x(primary)

	min_y, max_y := get_camera_bounds_y(state)
	offset_y := get_board_offset_y(min_y)

	coord_a := state.gameplay_state.player_a.pos
	if coord_a.x >= min_x && coord_a.x < max_x && coord_a.y >= min_y && coord_a.y < max_y {
		rl.DrawTextureEx(
			red_player_texture,
			{f32(coord_a.x * TILE_SIZE) + offset_x, f32(coord_a.y * TILE_SIZE) + offset_y},
			0,
			1,
			rl.WHITE,
		)
	}

	coord_b := state.gameplay_state.player_b.pos
	if coord_b.x >= min_x && coord_b.x < max_x && coord_b.y >= min_y && coord_b.y < max_y {
		rl.DrawTextureEx(
			blue_player_texture,
			{f32(coord_b.x * TILE_SIZE) + offset_x, f32(coord_b.y * TILE_SIZE) + offset_y},
			0,
			1,
			rl.WHITE,
		)
	}
}

draw_gameplay_state :: proc(state: ^GameState) {
	update_camera_y(state)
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
	update_camera_y(state)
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

has_player :: proc(state: ^GameState, coord: Coord) -> bool {
	return state.gameplay_state.player_a.pos == coord ||
	       state.gameplay_state.player_b.pos == coord
}