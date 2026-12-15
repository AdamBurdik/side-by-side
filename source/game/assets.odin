package game

import "base:runtime"
import "core:fmt"
import "core:log"
import "core:strings"
import rl "vendor:raylib"

COLOR_BACKGROUND :: rl.Color{0, 0, 0, 255}

ASSET_MAP: map[string][]byte
ASSETS_ROOT: []runtime.Load_Directory_File = #load_directory("../../assets")

tiny5_font: rl.Font
tile_texture: rl.Texture
blocked_tile_texture: rl.Texture

red_player_texture: rl.Texture
blue_player_texture: rl.Texture

// Boxes
brown_box_texture: rl.Texture

// Locks
green_lock_texture: rl.Texture
yellow_lock_texture: rl.Texture

level1_texture: rl.Texture

init_assets :: proc() {
	add_assets("root", ASSETS_ROOT)
}

add_assets :: proc(folder: string, files: []runtime.Load_Directory_File) {
	for file in files {
		key := fmt.aprintf("%s/%s", folder, file.name)
		ASSET_MAP[key] = file.data
	}
}

load_assets :: proc() {
	tiny5_font = rl.LoadFontEx("./assets/fonts/Tiny5-Regular.ttf", 9, nil, 0)
	rl.SetTextureFilter(tiny5_font.texture, rl.TextureFilter.POINT)

	tile_texture = load_texture("root/tile.png")
	blocked_tile_texture = load_texture("root/blocked_tile.png")
	red_player_texture = load_texture("root/player_red.png")
	blue_player_texture = load_texture("root/player_blue.png")
	brown_box_texture = load_texture("root/brown_box.png")

	green_lock_texture = load_texture("root/green_lock.png")
	yellow_lock_texture = load_texture("root/yellow_lock.png")

	level1_texture = load_texture("root/level1.png")
}

get_asset_data :: proc(name: string) -> []u8 {
	return ASSET_MAP[name]
}

load_texture :: proc(name: string) -> rl.Texture {
	data := get_asset_data(name)
	img := rl.LoadImageFromMemory(".png", raw_data(data), i32(len(data)))
	texture := rl.LoadTextureFromImage(img)
	rl.UnloadImage(img)
	return texture
}

get_box_texture :: proc(box: ^Box) -> rl.Texture {
	switch box.color {
	case .BROWN:
		return brown_box_texture
	}
	log.panicf("Unhandled BoxColor case")
}

get_lock_texture :: proc(lock: LockColor) -> rl.Texture {
	switch lock {
	case .GREEN:
		return green_lock_texture
	case .YELLOW:
		return yellow_lock_texture
	}
	log.panicf("Unhandled LockColor case")
}
