package game

TriggerType :: enum {
    BOX,
    PLAYER_EXIT,
    RESET_LEVEL,
    MOVE_TRIGGER,
}

TriggerArrow :: enum {
    NONE,
    LEFT,
    RIGHT,
    UP,
    DOWN,
}

Trigger :: struct {
    type: TriggerType,
    box_color: BoxColor,
    arrow: TriggerArrow,
}