package game

BoxColor :: enum {
    BROWN,
    YELLOW,
    GREEN,
}

Box :: struct {
    color: BoxColor,
}

has_box :: proc(state: ^GameState, coord: Coord) -> bool {
	_, exists := state.gameplay_state.boxes[coord]
	return exists
}
