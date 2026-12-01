package main

import "core:fmt"
import random "core:math/rand"

import rl "vendor:raylib"

Barrier_Position :: enum {
    Top, Bottom
}

// Barrier :: struct {
//     pos_x: f32,
//     width: f32,
//     height: f32,
//     position: Barrier_Position,
// }

Player :: struct {
    bounds : rl.Rectangle,
    sprite : rl.Texture,
}

main :: proc() {
    window_width, window_height : i32 = 1920, 1080

    rl.InitWindow(window_width, window_height, "Flappy Bird clone")
    rl.SetTargetFPS(200)

    time_since_last_obstacle : f32 = 0.0
    time_between_obstacles : f32 = 2.5
    speed: f32 = 200.0

    BARRIER_UNIT_WIDTH :: 120
    barrier_width, top_barrier_height, bottom_barrier_height : f32
    top_bottom_barrier_combined_height : f32 = 6.0

    // barriers: [dynamic]Barrier
    barriers: [dynamic]rl.Rectangle

    // TODO: Prever če rabm dt Image v Texture al loh zloadam sam Image direkt?
    player_image: rl.Image = rl.LoadImage("birb.png")
    player_texture : rl.Texture = rl.LoadTextureFromImage(player_image)
    player: Player = {
        bounds = rl.Rectangle {
            x = (f32(window_width) / 2) - (f32(player_texture.width) / 2),
            y = (f32(window_height) / 2) - (f32(player_texture.height) / 2),
            width = f32(player_texture.width),
            height = f32(player_texture.height),
        },
        sprite = player_texture,
    }

    for !rl.WindowShouldClose() {
        if time_since_last_obstacle > time_between_obstacles {
            top_generated_height := random.float32_range(1.0, top_bottom_barrier_combined_height - 1)

            barrier_width = random.float32_range(1.0, 1.3) * BARRIER_UNIT_WIDTH
            top_barrier_height = top_generated_height * BARRIER_UNIT_WIDTH
            bottom_barrier_height = (top_bottom_barrier_combined_height - top_generated_height) * BARRIER_UNIT_WIDTH

            append(&barriers, rl.Rectangle {
                x = f32(window_width),
                y = 0,
                width = barrier_width,
                height = top_barrier_height,
            })
            append(&barriers, rl.Rectangle {
                x = f32(window_width),
                y = f32(window_height) - bottom_barrier_height,
                width = barrier_width,
                height = bottom_barrier_height,
            })
            time_since_last_obstacle = 0.0
        }

        time_since_last_obstacle += rl.GetFrameTime()

        for i : int = len(barriers) - 1; i >= 0; i -= 1 {
            barriers[i].x -= speed * rl.GetFrameTime()

            if barriers[i].x <= barriers[i].width * -1.0 {
                ordered_remove(&barriers, i)
                continue
            }

            if rl.CheckCollisionRecs(player.bounds, barriers[i]) {
                fmt.println("Yup collision")
            }
        }

        rl.BeginDrawing()
        rl.ClearBackground(rl.LIGHTGRAY)

        temp := true
        for barrier in barriers {
            rl.DrawRectangle(i32(barrier.x), i32(barrier.y), i32(barrier.width), i32(barrier.height), temp ? rl.RED : rl.BLUE)
            temp = !temp
        }
        rl.DrawTexture(player.sprite, i32(player.bounds.x), i32(player.bounds.y), rl.WHITE)

        rl.DrawFPS(1800, 40)
        rl.EndDrawing()
    }
}
