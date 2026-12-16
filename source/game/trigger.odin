package game

TriggerType :: enum {
    BOX,
}

Trigger :: struct {
    type: TriggerType,
    box_color: BoxColor,
}