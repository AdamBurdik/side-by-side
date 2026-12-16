package game

TriggerType :: enum {
    BOX,
    PLAYER_EXIT,
    RESET_LEVEL,
}

Trigger :: struct {
    type: TriggerType,
    box_color: BoxColor,
}