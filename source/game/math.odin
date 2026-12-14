package game

import rl "vendor:raylib"
import "core:math"

view_transform :: proc() -> (scale: f32, offset: rl.Vector2) {
	sw := f32(rl.GetScreenWidth())
	sh := f32(rl.GetScreenHeight())
	scale = min(sw / VIRTUAL_WIDTH, sh / VIRTUAL_HEIGHT)
	if scale >= 1 {
		scale = math.floor(scale)
	}
	offset = {
		math.floor((sw - VIRTUAL_WIDTH * scale) * 0.5),
		math.floor((sh - VIRTUAL_HEIGHT * scale) * 0.5),
	}
	return
}

get_mouse_x :: proc() -> f32 {
	scale, offset := view_transform()
	return (f32(rl.GetMouseX()) - offset.x) / scale
}

get_mouse_y :: proc() -> f32 {
	scale, offset := view_transform()
	return (f32(rl.GetMouseY()) - offset.y) / scale
}