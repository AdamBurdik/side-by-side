package game

import "core:log"

LevelId :: enum {
	FIRSTTT,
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


LEVEL_DEFINITIONS := [LevelId]LevelDefinition {
	.FIRSTTT = {
		layout = {
			"###########################",
			"#        #   #   #        #",
			"#        #   #   #        #",
			"#        #   #   #        #",
			"#        ##Y###G##        #",
			"#            #            #",
			"#     A      #       B    #",
			"#       %  g # y  &       #",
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

reset_level :: proc(state: ^GameState) {
	unload_level(state)
	load_level(state, state.gameplay_state.current_level)
}

update_level :: proc(state: ^GameState) {
	for coord, trigger in state.gameplay_state.triggers {
		exists, lock := get_lock_by_color(state, trigger.box_color)
		if !exists do continue
		
		box, box_exists := state.gameplay_state.boxes[coord]

		lock.is_unlocked = trigger.box_color == lock.color if box_exists else false
		
	}
}
