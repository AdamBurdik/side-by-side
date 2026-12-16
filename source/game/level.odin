package game

import "core:log"

LevelId :: enum {
	FIRSTTT,
	SECOND,
}

LevelDefinition :: struct {
	layout: [10]string,
}

// # = Wall
// Y = Yellow Lock
// G = Green lock

// y = Yellow trigger
// g = Green trigger

// % = Green box
// & = Yellow box

// A = first player spawn
// B = second player spawn


LEVEL_DEFINITIONS := [LevelId]LevelDefinition {
	.FIRSTTT = {
		layout = {
			"###########################",
			"#        #   #   #        #",
			"#        # a # b #        #",
			"#        #   #   #        #",
			"#        ##Y###G##        #",
			"#            #            #",
			"#     A      #       B    #",
			"#       %  g # y  &       #",
			"#            #            #",
			"###########################",
		},
	},
	.SECOND = {
		layout = {
			"###########################",
			"#        #   #   #        #",
			"#        # a # b #        #",
			"#        #   #   #        #",
			"#        ##Y###G##        #",
			"#            #            #",
			"#     A      #       B    #",
			"#            #            #",
			"#            #            #",
			"###########################",
		},
	},
}

load_level :: proc(state: ^GameState, level_id: LevelId) {
	state.gameplay_state.current_level = level_id

	level := &LEVEL_DEFINITIONS[level_id]

	for row, y in level.layout {
		for c, x in row {
			coord := Coord{i32(x), i32(y)}

			switch c {
			case ' ':
				state.gameplay_state.tiles[coord] = .EMPTY
			case '#':
				state.gameplay_state.tiles[coord] = .WALL

			// Locks
			case 'Y':
				state.gameplay_state.locks[coord] = {
					color = .YELLOW,
				}
				state.gameplay_state.tiles[coord] = .EMPTY
			case 'G':
				state.gameplay_state.locks[coord] = {
					color = .GREEN,
				}
				state.gameplay_state.tiles[coord] = .EMPTY

			// Triggers
			case 'y':
				state.gameplay_state.triggers[coord] = {
					type      = .BOX,
					box_color = .YELLOW,
				}
				state.gameplay_state.tiles[coord] = .EMPTY
			case 'g':
				state.gameplay_state.triggers[coord] = {
					type      = .BOX,
					box_color = .GREEN,
				}
				state.gameplay_state.tiles[coord] = .EMPTY
			case 'a':
				state.gameplay_state.triggers[coord] = {
					type      = .PLAYER_EXIT,
					box_color = .RED,
				}
				state.gameplay_state.tiles[coord] = .EMPTY
			case 'b':
				state.gameplay_state.triggers[coord] = {
					type      = .PLAYER_EXIT,
					box_color = .BLUE,
				}
				state.gameplay_state.tiles[coord] = .EMPTY

			// Boxes
			case '%':
				state.gameplay_state.boxes[coord] = {.BROWN}
				state.gameplay_state.tiles[coord] = .EMPTY
			case '&':
				state.gameplay_state.boxes[coord] = {.BROWN}
				state.gameplay_state.tiles[coord] = .EMPTY


			// Players
			case 'A':
				state.gameplay_state.player_a.pos = coord
				state.gameplay_state.tiles[coord] = .EMPTY
			case 'B':
				state.gameplay_state.player_b.pos = coord
				state.gameplay_state.tiles[coord] = .EMPTY
			}
		}
	}
}

unload_level :: proc(state: ^GameState) {
	clear(&state.gameplay_state.tiles)
	clear(&state.gameplay_state.boxes)
	clear(&state.gameplay_state.locks)
	clear(&state.gameplay_state.triggers)
}

reset_level :: proc(state: ^GameState) {
	unload_level(state)
	load_level(state, state.gameplay_state.current_level)
}

update_level :: proc(state: ^GameState) {
	red_at_exit := false
	blue_at_exit := false

	for coord, trigger in state.gameplay_state.triggers {
		if trigger.type == .BOX {
			exists, lock := get_lock_by_color(state, trigger.box_color)
			if !exists do continue

			box, box_exists := state.gameplay_state.boxes[coord]

			lock.is_unlocked = trigger.box_color == lock.color if box_exists else false
		} else if trigger.type == .PLAYER_EXIT {
			if trigger.box_color == .RED && coord == state.gameplay_state.player_a.pos {
				red_at_exit = true	
			}
			if trigger.box_color == .BLUE && coord == state.gameplay_state.player_b.pos {
				blue_at_exit = true	
			}
		}
	}

	if red_at_exit && blue_at_exit {
		unload_level(state)
		next_level_id := LevelId(i32(state.gameplay_state.current_level) + 1)
		load_level(state, next_level_id)
	}
}
