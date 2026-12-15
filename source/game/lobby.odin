package game

import "core:fmt"
import "core:strings"
import "core:log"
import rl "vendor:raylib"

draw_lobby_state :: proc(state: ^GameState) {
	rl.DrawTextEx(tiny5_font, "waiting for players...", {100, 100}, 18, 0, rl.WHITE)
	rl.DrawTextEx(
		tiny5_font,
		strings.clone_to_cstring(
			fmt.tprintf("room id: %d", state.client.room_id),
			context.temp_allocator,
		),
		{100, 120},
		18,
		0,
		rl.WHITE,
	)
}

update_lobby_state :: proc(state: ^GameState) {
}