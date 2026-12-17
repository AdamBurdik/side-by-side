package game

import "base:runtime"
import "core:fmt"
import "core:log"
import "core:strings"
import rl "vendor:raylib"

COLOR_BACKGROUND :: rl.Color{34, 34, 38, 255}
COLOR_PANEL :: rl.Color{54, 54, 58, 255}
COLOR_PANEL_DARK :: rl.Color{44, 44, 48, 255}
COLOR_BORDER :: rl.Color{86, 86, 94, 255}
COLOR_TILE_LIGHT :: rl.Color{250, 250, 252, 255}
COLOR_TILE_EDGE :: rl.Color{198, 210, 228, 255}
COLOR_TEXT :: rl.Color{245, 245, 248, 255}
COLOR_TEXT_DIM :: rl.Color{170, 174, 184, 255}
COLOR_RED :: rl.Color{198, 52, 48, 255}
COLOR_RED_DARK :: rl.Color{148, 36, 32, 255}
COLOR_RED_LIGHT :: rl.Color{224, 78, 72, 255}
COLOR_BLUE :: rl.Color{66, 96, 218, 255}
COLOR_BLUE_LIGHT :: rl.Color{96, 126, 240, 255}
COLOR_GREEN :: rl.Color{132, 218, 62, 255}
COLOR_YELLOW :: rl.Color{230, 214, 72, 255}

color_to_hex :: proc(color: rl.Color) -> i32 {
	return i32((u32(color.r) << 24) | (u32(color.g) << 16) | (u32(color.b) << 8) | u32(color.a))
}

apply_raygui_theme :: proc() {
	rl.GuiSetFont(tiny5_font)
	rl.GuiSetStyle(.DEFAULT, i32(rl.GuiDefaultProperty.TEXT_SIZE), 18)
	rl.GuiSetStyle(.DEFAULT, i32(rl.GuiDefaultProperty.TEXT_SPACING), 0)
	rl.GuiSetStyle(
		.DEFAULT,
		i32(rl.GuiDefaultProperty.BACKGROUND_COLOR),
		color_to_hex(COLOR_BACKGROUND),
	)
	rl.GuiSetStyle(.DEFAULT, i32(rl.GuiDefaultProperty.LINE_COLOR), color_to_hex(COLOR_BORDER))
	rl.GuiSetStyle(
		.DEFAULT,
		i32(rl.GuiControlProperty.BASE_COLOR_NORMAL),
		color_to_hex(COLOR_PANEL),
	)
	rl.GuiSetStyle(
		.DEFAULT,
		i32(rl.GuiControlProperty.BASE_COLOR_FOCUSED),
		color_to_hex(COLOR_BORDER),
	)
	rl.GuiSetStyle(
		.DEFAULT,
		i32(rl.GuiControlProperty.BASE_COLOR_PRESSED),
		color_to_hex(COLOR_RED),
	)
	rl.GuiSetStyle(
		.DEFAULT,
		i32(rl.GuiControlProperty.BORDER_COLOR_NORMAL),
		color_to_hex(COLOR_BORDER),
	)
	rl.GuiSetStyle(
		.DEFAULT,
		i32(rl.GuiControlProperty.BORDER_COLOR_FOCUSED),
		color_to_hex(COLOR_TILE_EDGE),
	)
	rl.GuiSetStyle(
		.DEFAULT,
		i32(rl.GuiControlProperty.BORDER_COLOR_PRESSED),
		color_to_hex(COLOR_RED_LIGHT),
	)
	rl.GuiSetStyle(
		.DEFAULT,
		i32(rl.GuiControlProperty.TEXT_COLOR_NORMAL),
		color_to_hex(COLOR_TEXT),
	)
	rl.GuiSetStyle(
		.DEFAULT,
		i32(rl.GuiControlProperty.TEXT_COLOR_FOCUSED),
		color_to_hex(COLOR_TEXT),
	)
	rl.GuiSetStyle(
		.DEFAULT,
		i32(rl.GuiControlProperty.TEXT_COLOR_PRESSED),
		color_to_hex(COLOR_TEXT),
	)
	rl.GuiSetStyle(.DEFAULT, i32(rl.GuiControlProperty.BORDER_WIDTH), 2)
}

ASSET_MAP: map[string][]byte
ASSETS_ROOT: []runtime.Load_Directory_File = #load_directory("../../assets")

tiny5_font: rl.Font
tile_texture: rl.Texture
blocked_tile_texture: rl.Texture

red_player_texture: rl.Texture
blue_player_texture: rl.Texture

// Boxes
brown_box_texture: rl.Texture
green_box_texture: rl.Texture
yellow_box_texture: rl.Texture
blue_box_texture: rl.Texture
red_box_texture: rl.Texture
orange_box_texture: rl.Texture
pink_box_texture: rl.Texture

// Locks
green_lock_texture: rl.Texture
yellow_lock_texture: rl.Texture
red_lock_texture: rl.Texture
blue_lock_texture: rl.Texture
orange_lock_texture: rl.Texture
pink_lock_texture: rl.Texture

// Triggers
green_trigger_texture: rl.Texture
yellow_trigger_texture: rl.Texture
red_trigger_texture: rl.Texture
blue_trigger_texture: rl.Texture
orange_trigger_texture: rl.Texture
pink_trigger_texture: rl.Texture
orange_arrow_up_trigger_texture: rl.Texture
orange_arrow_down_trigger_texture: rl.Texture
orange_arrow_left_trigger_texture: rl.Texture
orange_arrow_right_trigger_texture: rl.Texture
pink_arrow_up_trigger_texture: rl.Texture
pink_arrow_down_trigger_texture: rl.Texture
pink_arrow_left_trigger_texture: rl.Texture
pink_arrow_right_trigger_texture: rl.Texture

instruction_note_1_texture: rl.Texture
instruction_note_2_texture: rl.Texture
instruction_note_3_texture: rl.Texture

music_tracks: [2]rl.Music
current_music_index: int = -1
music_wait_timer: f32 = 0
MUSIC_GAP_SECONDS :: 5.0

init_assets :: proc() {
	add_assets("root", ASSETS_ROOT)
}

load_music :: proc(name: string) -> rl.Music {
	data := get_asset_data(name)
	music := rl.LoadMusicStreamFromMemory(".mp3", raw_data(data), i32(len(data)))
	music.looping = false
	rl.SetMusicVolume(music, 0.3)
	return music
}

unload_assets :: proc() {
	for i in 0 ..< len(music_tracks) {
		rl.UnloadMusicStream(music_tracks[i])
	}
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
	green_box_texture = load_texture("root/green_box.png")
	yellow_box_texture = load_texture("root/yellow_box.png")
	blue_box_texture = load_texture("root/blue_box.png")
	red_box_texture = load_texture("root/red_box.png")
	orange_box_texture = load_texture("root/orange_box.png")
	pink_box_texture = load_texture("root/pink_box.png")

	green_lock_texture = load_texture("root/green_lock.png")
	yellow_lock_texture = load_texture("root/yellow_lock.png")
	blue_lock_texture = load_texture("root/blue_lock.png")
	red_lock_texture = load_texture("root/red_lock.png")
	orange_lock_texture = load_texture("root/orange_lock.png")
	pink_lock_texture = load_texture("root/pink_lock.png")

	green_trigger_texture = load_texture("root/green_trigger.png")
	yellow_trigger_texture = load_texture("root/yellow_trigger.png")
	red_trigger_texture = load_texture("root/red_trigger.png")
	blue_trigger_texture = load_texture("root/blue_trigger.png")
	orange_trigger_texture = load_texture("root/orange_trigger.png")
	pink_trigger_texture = load_texture("root/pink_trigger.png")
	orange_arrow_up_trigger_texture = load_texture("root/orange_arrow_up.png")
	orange_arrow_down_trigger_texture = load_texture("root/orange_arrow_down.png")
	orange_arrow_left_trigger_texture = load_texture("root/orange_arrow_left.png")
	orange_arrow_right_trigger_texture = load_texture("root/orange_arrow_right.png")
	pink_arrow_up_trigger_texture = load_texture("root/pink_arrow_up.png")
	pink_arrow_down_trigger_texture = load_texture("root/pink_arrow_down.png")
	pink_arrow_left_trigger_texture = load_texture("root/pink_arrow_left.png")
	pink_arrow_right_trigger_texture = load_texture("root/pink_arrow_right.png")

	instruction_note_1_texture = load_texture("root/instruction_note_1.png")
	instruction_note_2_texture = load_texture("root/instruction_note_2.png")
	instruction_note_3_texture = load_texture("root/congratulation_note.png")

	music_tracks[0] = load_music("root/frog_1.mp3")
	music_tracks[1] = load_music("root/experiment.mp3")

	apply_raygui_theme()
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

get_tile_texture :: proc(tile_id: TileId) -> rl.Texture {
	switch tile_id {
	case .EMPTY:
		return tile_texture
	case .WALL:
		return blocked_tile_texture
	}
	log.panicf("Unhandled TileId case")
}

get_box_texture :: proc(box: ^Box) -> rl.Texture {
	switch box.color {
	case .YELLOW:
		return yellow_box_texture
	case .GREEN:
		return green_box_texture
	case .BROWN:
		return brown_box_texture
	case .RED:
		return red_box_texture
	case .BLUE:
		return blue_box_texture
	case .ORANGE:
		return orange_box_texture
	case .PINK:
		return pink_box_texture
	}
	log.panicf("Unhandled BoxColor case")
}

get_lock_texture :: proc(lock: BoxColor) -> rl.Texture {
	switch lock {
	case .GREEN:
		return green_lock_texture
	case .YELLOW:
		return yellow_lock_texture
	case .BROWN:
	// Does not exist
	case .RED:
		return red_lock_texture
	case .BLUE:
		return blue_lock_texture
	case .ORANGE:
		return orange_lock_texture
	case .PINK:
		return pink_lock_texture
	}
	log.panicf("Unhandled LockColor case")
}

get_trigger_texture :: proc(trigger: ^Trigger) -> (exists: bool, texture: rl.Texture) {
	if trigger.type == .BOX || trigger.type == .PLAYER_EXIT {
		switch trigger.box_color {
		case .BROWN:
		// Does not exist
		case .YELLOW:
			return true, yellow_trigger_texture
		case .GREEN:
			return true, green_trigger_texture
		case .RED:
			return true, red_trigger_texture
		case .BLUE:
			return true, blue_trigger_texture
		case .ORANGE:
			return true, orange_trigger_texture
		case .PINK:
			return true, pink_trigger_texture
		}
	}
	if trigger.type == .RESET_LEVEL {
		return false, {}
	}
	if trigger.type == .MOVE_TRIGGER {
		if trigger.box_color == .ORANGE {
			switch trigger.arrow {
			case .NONE:
			case .UP:
				return true, orange_arrow_up_trigger_texture
			case .DOWN:
				return true, orange_arrow_down_trigger_texture
			case .LEFT:
				return true, orange_arrow_left_trigger_texture
			case .RIGHT:
				return true, orange_arrow_right_trigger_texture
			}
		} else if trigger.box_color == .PINK {
			switch trigger.arrow {
			case .NONE:
			case .UP:
				return true, pink_arrow_up_trigger_texture
			case .DOWN:
				return true, pink_arrow_down_trigger_texture
			case .LEFT:
				return true, pink_arrow_left_trigger_texture
			case .RIGHT:
				return true, pink_arrow_right_trigger_texture
			}
		}
	}

	log.panicf("Unhandled TriggerType case")
}
