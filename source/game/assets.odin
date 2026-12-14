package game

import rl "vendor:raylib"

COLOR_BACKGROUND :: rl.Color{0, 0, 0, 255}

tiny5_font: rl.Font

load_assets :: proc() {
    tiny5_font = rl.LoadFontEx("./assets/fonts/Tiny5-Regular.ttf", 9, nil, 0)
    rl.SetTextureFilter(tiny5_font.texture, rl.TextureFilter.POINT)
}