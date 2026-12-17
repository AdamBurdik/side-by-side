#+feature dynamic-literals

package game

import "core:c"
import "core:fmt"
import "core:log"
import "core:strings"
import rl "vendor:raylib"

run: bool

// Global generic contants
DISPLAY_WIDTH :: 1920
DISPLAY_HEIGHT :: 1080

VIRTUAL_WIDTH :: 480
VIRTUAL_HEIGHT :: 270


// Later initialized stuff
virtual_texture: rl.RenderTexture
game_state: GameState

GameState :: struct {
	dt:               f32,
	scene:            Scene,
	gameplay_state:   GameplayState,
	connection_state: ConnectionState,
	client:           Client,
}

init :: proc() {
	init_assets()

	run = true
	when ODIN_OS == .JS {
		rl.SetConfigFlags({.WINDOW_RESIZABLE, .VSYNC_HINT})
		rl.InitWindow(960, 540, "Side By Side")
	} else {
		rl.SetConfigFlags({.FULLSCREEN_MODE, .WINDOW_RESIZABLE, .VSYNC_HINT})
		rl.InitWindow(DISPLAY_WIDTH, DISPLAY_HEIGHT, "Side By Side")
	}
	rl.SetExitKey(.KEY_NULL)
	rl.InitAudioDevice()

	load_assets()

	virtual_texture = rl.LoadRenderTexture(VIRTUAL_WIDTH, VIRTUAL_HEIGHT)
	rl.SetTextureFilter(virtual_texture.texture, .POINT)
	switch_scene(&game_state, .MAIN_MENU)
}

update :: proc() {
	game_state.dt = rl.GetFrameTime()
	update_music(game_state.dt)

	if game_state.client.is_active {
		network_update(&game_state)
	}

	switch game_state.scene {
	case .MAIN_MENU:

	// update_main_menu(dt, &game_state)
	case .GAMEPLAY:
		update_gameplay_state(&game_state)
	case .CONNECTION:
		update_connection_state(&game_state)
	case .LOBBY:
		update_lobby_state(&game_state)
	}

	// -- Virtual Drawing --
	rl.BeginTextureMode(virtual_texture)
	{
		rl.ClearBackground(COLOR_BACKGROUND)
		switch game_state.scene {
		case .MAIN_MENU:
			draw_main_menu_state(&game_state)
		case .GAMEPLAY:
			draw_gameplay_state(&game_state)
		case .CONNECTION:
			draw_connection_state(&game_state)
		case .LOBBY:
			draw_lobby_state(&game_state)
		}
	}
	rl.EndTextureMode()

	// -- Actual Drawing --
	rl.BeginDrawing()
	{
		rl.ClearBackground(COLOR_BACKGROUND)

		scale, offset := view_transform()
		sourceRec := rl.Rectangle{0, 0, VIRTUAL_WIDTH, -VIRTUAL_HEIGHT}
		destRec := rl.Rectangle{offset.x, offset.y, VIRTUAL_WIDTH * scale, VIRTUAL_HEIGHT * scale}
		rl.DrawTexturePro(virtual_texture.texture, sourceRec, destRec, {0, 0}, 0, rl.WHITE)

		when ODIN_DEBUG {
			rl.DrawFPS(10, 10)
		}
	}

	rl.EndDrawing()

	// Anything allocated using temp allocator is invalid after this.
	free_all(context.temp_allocator)
}

// In a web build, this is called when browser changes size. Remove the
// `rl.SetWindowSize` call if you don't want a resizable game.
parent_window_size_changed :: proc(w, h: int) {
	rl.SetWindowSize(c.int(w), c.int(h))
}

shutdown :: proc() {
	unload_assets()
	rl.CloseWindow()
}

should_run :: proc() -> bool {
	when ODIN_OS != .JS {
		// Never run this proc in browser. It contains a 16 ms sleep on web!
		if rl.WindowShouldClose() {
			run = false
		}
	}

	return run
}
