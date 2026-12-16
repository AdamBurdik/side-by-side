#+feature dynamic-literals

package game

import rl "vendor:raylib"

Scene :: enum {
	MAIN_MENU,
	GAMEPLAY,
	CONNECTION,
	LOBBY,
}

SceneState :: union {
	GameplayState,
}

switch_scene :: proc(state: ^GameState, scene: Scene) {
	state.scene = scene
	switch scene {
	case .MAIN_MENU:
	case .GAMEPLAY:
		state.gameplay_state.player_a.type = .PLAYER_A
		state.gameplay_state.player_b.type = .PLAYER_B

		state.gameplay_state.current_level = 1
		load_level(state, .FIRSTTT)
		// load_level_1(state)
	case .CONNECTION:
	case .LOBBY:

	}
}
