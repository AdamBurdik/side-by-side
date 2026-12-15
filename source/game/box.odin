package game

BoxColor :: enum {
    BROWN,
}

Box :: struct {
	id:  i32,
    color: BoxColor,
}

has_box :: proc(state: ^GameState, coord: Coord) -> bool {
	_, exists := state.gameplay_state.boxes[coord]
	return exists
}
