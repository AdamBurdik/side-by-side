package game

BoxColor :: enum {
    BROWN,
    YELLOW,
    GREEN,
    BLUE,
    RED,
    ORANGE,
    PINK,
}

Box :: struct {
    color: BoxColor,
}

has_box :: proc(state: ^GameState, coord: Coord) -> bool {
	_, exists := state.gameplay_state.boxes[coord]
	return exists
}

is_pushable :: proc(state: ^GameState, coord: Coord) -> bool {
    box, exists := &state.gameplay_state.boxes[coord]
    if !exists do return false

    return box.color != .ORANGE && box.color != .PINK
}