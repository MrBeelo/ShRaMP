package main

import rl "raylib"
import "rlo"
import "core:os"
import "core:fmt"

should_close := false
window_size :: [2]i32{1920, 1080}
BUFFER :: 10
files: []os.File_Info

main :: proc() {
	rl.SetConfigFlags({.VSYNC_HINT})
	rl.InitWindow(window_size.x, window_size.y, "ShRaMP")
	defer rl.CloseWindow()
	rl.SetExitKey(.NULL)

	GuiLoadStyleCyber()

	change_dir(".")

	change_dir_window_open: bool

	for !rl.WindowShouldClose() && !should_close {
		rl.BeginDrawing()
		defer rl.EndDrawing()

		rl.ClearBackground(GuiGetStyleColor(.DEFAULT, 19))

		draw_text_centered("ShRaMP", 2, {f32(window_size.x) / 2, 14})

		result := rl.GuiButton({BUFFER, BUFFER, 150, 50}, "Open folder")
		if result == 1 do change_dir_window_open = true

		change_dir_window(&change_dir_window_open, &files)

		free_all(context.temp_allocator)
	}
}

change_dir :: proc(path: string) {
	err: os.Error
	files, err = os.read_directory_by_path(path, 0, context.allocator)
	os.change_directory(path)
	if err != nil do fmt.panicf("got an error lil bro: %v", err)
}

change_dir_window :: proc(open: ^bool, files: ^[]os.File_Info) {
	if !open^ do return

	window_rec := rl.Rectangle{BUFFER, BUFFER, f32(window_size.x) - BUFFER * 2, f32(window_size.y) - BUFFER * 2}
	res := rl.GuiWindowBox(window_rec, fmt.ctprintf("Current Directory - %s", rl.GetWorkingDirectory()))
	if res == 1 do open^ = false

	button_size := rl.Vector2{window_rec.width - BUFFER * 2, 30}

	{
		button_rec := rl.Rectangle{window_rec.x + BUFFER, window_rec.y + BUFFER + 28, button_size.x, button_size.y}
		result := rl.GuiButton(button_rec, "..")
		if result == 1 do change_dir("..")
	}

	index := 1
	for file in files {
		if file.type != .Directory do continue
		button_rec := rl.Rectangle{window_rec.x + BUFFER, window_rec.y + BUFFER + 28 + (button_size.y + BUFFER) * f32(index),
 			button_size.x, button_size.y}
		result := rl.GuiButton(button_rec, fmt.ctprintf("%s", file.name))
		if result == 1 do change_dir(string(fmt.ctprintf("./%s", file.name)))
		index += 1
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