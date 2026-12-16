package game

TriggerType :: enum {
    BOX,
    PLAYER_EXIT,
}

Trigger :: struct {
    type: TriggerType,
    box_color: BoxColor,
}