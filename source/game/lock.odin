package game


LockColor :: enum {
	GREEN,
	YELLOW,
}

Lock :: struct {
	color:     LockColor,
	is_unlocked: bool,
}
