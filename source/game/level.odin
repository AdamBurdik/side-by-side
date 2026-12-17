package game

import "core:log"

LevelId :: enum {
	FIRSTTT,
	SECOND,
	THIRD,
	FOURTH,
	FIFTH,
}

LevelDefinition :: struct {
	layout: []string,
}

// # = Wall

// Y = Yellow Lock
// G = Green lock
// R = Red lock
// T = Blue lock
// O = Orange lock
// P = Pink lock

// y = Yellow trigger
// g = Green trigger
// a = red player exit trigger
// b = blue player exit trigger
// r = Red trigger
// t = Blue trigger
// o = Orange trigger
// p = Pink trigger
// ;  = Orange arrow up
// '  = Orange arrow down
// =  = Orange arrow left
// -  = Orange arrow right
// !  = Pink arrow up
// @  = Pink arrow down
// $ = Pink arrow left
// ^ = Pink arrow right

// % = Green box
// & = Yellow box
// ( = Red box
// ) = Blue box
// + = Brown box
// l = Orange box
// k = Pink box

// ] = Instruction note 1
// [ = Instruction note 2
// ř = Instruction note 2

// 1 = first player spawn
// 2 = second player spawn

// x = reset level


LEVEL_DEFINITIONS := [LevelId]LevelDefinition {
	.FIRSTTT = {
		layout = {
			"###########################",
			"#        #   #   #        #",
			"#        # a # b #        #",
			"#        #   #   #        #",
			"#        ##Y###G##        #",
			"#            #            #",
			"#     1      #       2    #",
			"#       +  g # y  +       #",
			"#            #            #",
			"###########################",
		},
	},
	.SECOND = {
		layout = {
			"###########################",
			"###############           #",
			"###############     b     #",
			"###############           #",
			"###############      g +  #",
			"###############           #",
			"#################### # # ##",
			"#################### # # ##",
			"#################### # # ##",
			"#################### # # ##",
			"#################### # # ##",
			"####################x# #x##",
			"####################g#r#y##",
			"###################       #",
			"###################  ggg  #",
			"###################       #",
			"#################### # # ##",
			"#################### # # ##",
			"#################### # # ##",
			"####################x#x# ##",
			"####################r#g#t##",
			"#################### # # ##",
			"###################       #",
			"###################  ttt  #",
			"###################       #",
			"#################### # # ##",
			"#################### # # ##",
			"#################### # # ##",
			"####################x# #x##",
			"####################y#g#r##",
			"#################### # # ##",
			"###################       #",
			"###################  rrr  #",
			"###################       #",
			"#################### # # ##",
			"#################### # # ##",
			"#################### # # ##",
			"####################x# #x##",
			"####################g#y#t##",
			"#################### # # ##",
			"###################       #",
			"###################  ttt  #",
			"###################       #",
			"#################### # # ##",
			"#################### # # ##",
			"#################### # # ##",
			"#################### # # ##",
			"#################### #x#x##",
			"####################r#g#y##",
			"###       #########       #",
			"###   a   #########  yyy  #",
			"###       #########       #",
			"######G############# # # ##",
			"#            ####### # # ##",
			"# ]          ####### # # ##",
			"#            ####### #x#x##",
			"#            #######t#y#r##",
			"#            ####### # # ##",
			"#     1           #       #",
			"#                 #  ggg  #",
			"#                 #   2   #",
			"###########################",
		},
	},
	.THIRD = {
		layout = {
			"###########################",
			"###       #################",
			"###   a   #################",
			"###       #################",
			"### g  +  #################",
			"###       #################",
			"#### # # ##################",
			"#### # # ##################",
			"#### # # ##################",
			"#### # # ##################",
			"#### # # ##################",
			"####x# #x##################",
			"####t#r#y##################",
			"###       #################",
			"###  yyy  #################",
			"###       #################",
			"#### # # ##################",
			"#### # # ##################",
			"#### # # ##################",
			"####x# #x##################",
			"####r#t#y##################",
			"#### # # ##################",
			"###       #################",
			"###  ggg  #################",
			"###       #################",
			"#### # # ##################",
			"#### # # ##################",
			"#### # # ##################",
			"####x#x# ##################",
			"####r#t#g##################",
			"#### # # ##################",
			"###       #################",
			"###  yyy  #################",
			"###       #################",
			"#### # # ##################",
			"#### # # ##################",
			"#### # # ##################",
			"####x# #x##################",
			"####y#t#g##################",
			"#### # # ##################",
			"###       ######       ####",
			"###  ttt  ######   b   ####",
			"###       ######       ####",
			"#### # # ##########G#######",
			"#### # # #####            #",
			"#### # # ##### [          #",
			"#### # # #####            #",
			"####x#x# #####            #",
			"####g#y#t#####            #",
			"###       ####     2      #",
			"###  rrr  ####            #",
			"###   1   ####            #",
			"###########################",
		},
	},
	.FOURTH = {
		layout = {
			"###########################",
			"#            #            #",
			"#     a      #      b     #",
			"#            #            #",
			"#            #      !     #",
			"#            #     $@^    #",
			"#            #            #",
			"######P#############O######",
			"#            #            #",
			"#          p # o          #",
			"#            #            #",
			"####### ###############   #",
			"#            #            #",
			"## ## #  ## ##            #",
			"#            #   ##########",
			"# #  #  #  # #            #",
			"#            ###  ##  ##  #",
			"#####   ######            #",
			"#       #    #   #  #  #  #",
			"#            #            #",
			"## ########  ##########   #",
			"#            #            #",
			"######  ##   # #  #  #  # #",
			"#        #   #            #",
			"#  ## #  ### #   #  #  #  #",
			"#            #            #",
			"####OOO############   #####",
			"#            #            #",
			"#            #      l     #",
			"#        k   #            #",
			"#            #            #",
			"#    ;       #            #",
			"#   ='-    1 # 2          #",
			"#            #            #",
			"###########################",
		},
	},
	.FIFTH = {
		layout = {
			"###########################",
			"#                         #",
			"#                (        #",
			"#      %              )   #",
			"#                         #",
			"#              +          #",
			"#                         #",
			"# a                     b #",
			"#        ř                #",
			"#                         #",
			"#       1         2       #",
			"#                         #",
			"###########################",
		},
	},
}

load_level :: proc(state: ^GameState, level_id: LevelId) {
	start_random_music()
	level := &LEVEL_DEFINITIONS[level_id]
	state.gameplay_state.current_level = level_id
	game_state.gameplay_state.board_height = i32(len(level.layout))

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
			case 'R':
				state.gameplay_state.locks[coord] = {
					color = .RED,
				}
				state.gameplay_state.tiles[coord] = .EMPTY
			case 'T':
				state.gameplay_state.locks[coord] = {
					color = .BLUE,
				}
				state.gameplay_state.tiles[coord] = .EMPTY
			case 'O':
				state.gameplay_state.locks[coord] = {
					color = .ORANGE,
				}
				state.gameplay_state.tiles[coord] = .EMPTY
			case 'P':
				state.gameplay_state.locks[coord] = {
					color = .PINK,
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
			case 'r':
				state.gameplay_state.triggers[coord] = {
					type      = .BOX,
					box_color = .RED,
				}
				state.gameplay_state.tiles[coord] = .EMPTY
			case 't':
				state.gameplay_state.triggers[coord] = {
					type      = .BOX,
					box_color = .BLUE,
				}
				state.gameplay_state.tiles[coord] = .EMPTY
			case 'x':
				state.gameplay_state.triggers[coord] = {
					type = .RESET_LEVEL,
				}
				state.gameplay_state.tiles[coord] = .EMPTY
			case 'o':
				state.gameplay_state.triggers[coord] = {
					type      = .BOX,
					box_color = .ORANGE,
				}
				state.gameplay_state.tiles[coord] = .EMPTY
			case 'p':
				state.gameplay_state.triggers[coord] = {
					type      = .BOX,
					box_color = .PINK,
				}
				state.gameplay_state.tiles[coord] = .EMPTY
			case ';':
				state.gameplay_state.triggers[coord] = {
					type      = .MOVE_TRIGGER,
					box_color = .ORANGE,
					arrow     = .UP,
				}
				state.gameplay_state.tiles[coord] = .EMPTY
			case '\'':
				state.gameplay_state.triggers[coord] = {
					type      = .MOVE_TRIGGER,
					box_color = .ORANGE,
					arrow     = .DOWN,
				}
				state.gameplay_state.tiles[coord] = .EMPTY
			case '=':
				state.gameplay_state.triggers[coord] = {
					type      = .MOVE_TRIGGER,
					box_color = .ORANGE,
					arrow     = .LEFT,
				}
				state.gameplay_state.tiles[coord] = .EMPTY
			case '-':
				state.gameplay_state.triggers[coord] = {
					type      = .MOVE_TRIGGER,
					box_color = .ORANGE,
					arrow     = .RIGHT,
				}
				state.gameplay_state.tiles[coord] = .EMPTY
			case '!':
				state.gameplay_state.triggers[coord] = {
					type      = .MOVE_TRIGGER,
					box_color = .PINK,
					arrow     = .UP,
				}
				state.gameplay_state.tiles[coord] = .EMPTY
			case '@':
				state.gameplay_state.triggers[coord] = {
					type      = .MOVE_TRIGGER,
					box_color = .PINK,
					arrow     = .DOWN,
				}
				state.gameplay_state.tiles[coord] = .EMPTY
			case '$':
				state.gameplay_state.triggers[coord] = {
					type      = .MOVE_TRIGGER,
					box_color = .PINK,
					arrow     = .LEFT,
				}
				state.gameplay_state.tiles[coord] = .EMPTY
			case '^':
				state.gameplay_state.triggers[coord] = {
					type      = .MOVE_TRIGGER,
					box_color = .PINK,
					arrow     = .RIGHT,
				}
				state.gameplay_state.tiles[coord] = .EMPTY

			// Boxes
			case '%':
				state.gameplay_state.boxes[coord] = {.GREEN}
				state.gameplay_state.tiles[coord] = .EMPTY
			case '&':
				state.gameplay_state.boxes[coord] = {.YELLOW}
				state.gameplay_state.tiles[coord] = .EMPTY
			case '(':
				state.gameplay_state.boxes[coord] = {.RED}
				state.gameplay_state.tiles[coord] = .EMPTY
			case ')':
				state.gameplay_state.boxes[coord] = {.BLUE}
				state.gameplay_state.tiles[coord] = .EMPTY
			case '+':
				state.gameplay_state.boxes[coord] = {.BROWN}
				state.gameplay_state.tiles[coord] = .EMPTY
			case 'l':
				state.gameplay_state.boxes[coord] = {.ORANGE}
				state.gameplay_state.tiles[coord] = .EMPTY
			case 'k':
				state.gameplay_state.boxes[coord] = {.PINK}
				state.gameplay_state.tiles[coord] = .EMPTY


			// Players
			case '1':
				state.gameplay_state.player_a.pos = coord
				state.gameplay_state.tiles[coord] = .EMPTY
			case '2':
				state.gameplay_state.player_b.pos = coord
				state.gameplay_state.tiles[coord] = .EMPTY

			// Other shit
			case ']':
				state.gameplay_state.other_shit[coord] = .INSTRUCTION_NOTE_1
				state.gameplay_state.tiles[coord] = .EMPTY
			case '[':
				state.gameplay_state.other_shit[coord] = .INSTRUCTION_NOTE_2
				state.gameplay_state.tiles[coord] = .EMPTY
			case 'ř':
				state.gameplay_state.other_shit[coord] = .CONGRATULATION_NOTE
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

	for _, &lock in state.gameplay_state.locks {
		lock.is_unlocked = false
	}

	for coord, trigger in state.gameplay_state.triggers {
		if trigger.type == .BOX {
			box, box_exists := state.gameplay_state.boxes[coord]
			if !box_exists {
				continue
			}

			if box.color == trigger.box_color || box.color == .BROWN {
				locks := get_locks_by_color(state, trigger.box_color)
				for &lock in locks {
					lock.is_unlocked = true
				}
			}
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
		next_id := i32(state.gameplay_state.current_level) + 1
		if next_id < len(LevelId) {
			load_level(state, LevelId(next_id))
		} else {
			unload_level(state)
			switch_scene(state, .MAIN_MENU)
		}
	}
}
