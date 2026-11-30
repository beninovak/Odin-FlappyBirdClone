package main

import "core:fmt"

import rl "vendor:raylib"

main :: proc() {
    window_width, window_height := 1920, 1080
    time_between_obstacles : f32 = 2.0

    rl.InitWindow(i32(window_width), i32(window_height), "Flappy Bird clone")
    rl.SetTargetFPS(200)

    total_time : f32 = 0.0
    for !rl.WindowShouldClose() {
        rl.BeginDrawing()
        rl.DrawFPS(1800, 40)
        rl.EndDrawing()

        total_time += rl.GetFrameTime()
    }
}
