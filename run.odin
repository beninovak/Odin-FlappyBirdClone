package main

import "core:fmt"
import random "core:math/rand"

import rl "vendor:raylib"

Barrier_Position :: enum {
    Top, Bottom
}

Barrier :: struct {
    pos_x: f32,
    width: f32,
    height: f32,
    position: Barrier_Position,
}

main :: proc() {
    window_width, window_height : i32 = 1920, 1080

    rl.InitWindow(window_width, window_height, "Flappy Bird clone")
    rl.SetTargetFPS(200)

    time_since_last_obstacle : f32 = 0.0
    time_between_obstacles : f32 = 2.5
    speed: f32 = 200.0

    BARRIER_UNIT_WIDTH :: 120;
    top_barrier_width, top_barrier_height, bottom_barrier_width, bottom_barrier_height : f32;

    barriers: [dynamic]Barrier;

    // TODO: Prever če rabm dt Image v Texture al loh zloadam sam Image direkt?
    player_image: rl.Image = rl.LoadImage("birb.png")
    player_texture : rl.Texture = rl.LoadTextureFromImage(player_image)

    for !rl.WindowShouldClose() {

        if time_since_last_obstacle > time_between_obstacles {
            top_barrier_width = random.float32_range(1.0, 1.3) * BARRIER_UNIT_WIDTH
            top_barrier_height = random.float32_range(1.0, 3.0) * BARRIER_UNIT_WIDTH
            bottom_barrier_width = random.float32_range(1.0, 1.3) * BARRIER_UNIT_WIDTH
            bottom_barrier_height = random.float32_range(1.0, 3.0) * BARRIER_UNIT_WIDTH
            append(&barriers, Barrier {
                pos_x = f32(window_width),
                width = top_barrier_width,
                height = top_barrier_height,
                position = .Top
            })
            append(&barriers, Barrier {
                pos_x = f32(window_width),
                width = bottom_barrier_width,
                height = bottom_barrier_height,
                position = .Bottom
            })
            time_since_last_obstacle = 0.0
        }

        rl.BeginDrawing()
        rl.ClearBackground(rl.LIGHTGRAY)
        rl.DrawFPS(1800, 40)

        rl.DrawTexture(player_texture, (window_width / 2) - (player_texture.width / 2), (window_height / 2) - (player_texture.height / 2), rl.WHITE)

        // DRAW
        for barrier in barriers {
            switch barrier.position {
                case .Top:
                    rl.DrawRectangle(i32(barrier.pos_x), 0, i32(barrier.width), i32(barrier.height), rl.RED)
                    break;

                case .Bottom:
                    rl.DrawRectangle(i32(barrier.pos_x), window_height - i32(barrier.height), i32(barrier.width), i32(barrier.height), rl.RED)
                    break;
            }
        }
        rl.EndDrawing()

        time_since_last_obstacle += rl.GetFrameTime()

        for i : int = len(barriers) - 1; i >= 0; i -= 1 {
            barriers[i].pos_x -= speed * rl.GetFrameTime()

            if barriers[i].pos_x <= barriers[i].width * -1.0 {
                ordered_remove(&barriers, i)
            }
        }
    }
}
