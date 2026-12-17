package game

import "core:math/rand"
import rl "vendor:raylib"

start_random_music :: proc() {
	if current_music_index >= 0 && rl.IsMusicStreamPlaying(music_tracks[current_music_index]) {
		return
	}
	current_music_index = int(rand.int31_max(i32(len(music_tracks))))
	music_wait_timer = 0
	rl.PlayMusicStream(music_tracks[current_music_index])
}

update_music :: proc(dt: f32) {
	if current_music_index < 0 {
		return
	}

	music := &music_tracks[current_music_index]
	if rl.IsMusicStreamPlaying(music^) {
		rl.UpdateMusicStream(music^)
		return
	}

	music_wait_timer += dt
	if music_wait_timer >= MUSIC_GAP_SECONDS {
		music_wait_timer = 0
		current_music_index = 1 - current_music_index
		rl.PlayMusicStream(music_tracks[current_music_index])
	}
}
