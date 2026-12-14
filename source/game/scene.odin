#+feature dynamic-literals

package game

import rl "vendor:raylib"

Scene :: enum {
	MAIN_MENU,
	GAMEPLAY,
}

SceneState :: union {
	GameplayState,
}

switch_scene :: proc(state: ^GameState, scene: Scene) {
	state.scene = scene
	switch scene {
	case .MAIN_MENU:
	case .GAMEPLAY:
		state.gameplay_state = {}

		load_level(state, 0)
	}
}
