package main

import "core:fmt"
import rl "raylib"
import "rlo"

should_close := false
window_size :: [2]i32{1920, 1080}

main :: proc() {
	rl.SetConfigFlags({.VSYNC_HINT})
	rl.InitWindow(window_size.x, window_size.y, "ShRaMP")
	defer rl.CloseWindow()
	
	GuiLoadStyleCyber()

	text := "hellope!"
	
	for !rl.WindowShouldClose() && !should_close {
		rl.BeginDrawing()
		defer rl.EndDrawing()
		
		rl.ClearBackground(GuiGetStyleColor(.DEFAULT, 19))

		result := rl.GuiButton({10, 80, 150, 50}, "Open folder")
		if result == 1 do text = "wow!"

		draw_text(text, 2, {10, 0})
     	draw_text_centered(text, 2, {f32(window_size.x) / 2, 14})
	
       	free_all(context.temp_allocator)
	}
}

draw_text :: proc(text: string, size_mult: int, pos: rl.Vector2) {
	size := cast(f32)rl.GuiGetFont().baseSize
	color := GuiGetStyleColor(.DEFAULT, 2)
	rlo.DrawTextEx(rl.GuiGetFont(), text, pos, size * f32(size_mult), 1, color)
}

draw_text_centered :: proc(text: string, size_mult: int, center: rl.Vector2) {
	size := cast(f32)rl.GuiGetFont().baseSize
	color := GuiGetStyleColor(.DEFAULT, 2)
	rlo.DrawTextCentered(rl.GuiGetFont(), text, center, size * f32(size_mult), 1, color)
}