package main

import "core:fmt"
import "shared:ui"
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
    bounds: rl.Rectangle,
    sprite: rl.Texture,
    mass:   f32,
}

main :: proc() {
    window_width, window_height : i32 = 1920, 1080

    rl.InitWindow(window_width, window_height, "Flappy Bird clone")
    rl.SetTargetFPS(200)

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
        mass = 1.0
    }

    frame_time: f32
    game_over := false
    game_over_text: cstring = "It's Joever!"
    game_over_text_size := rl.MeasureText(game_over_text, 48)

    jump_pending := false
    gravity_constant :: 500.0
    jump_acceleration :: -1000.0

    barrier_unit_width :: 120

    speed :: 400.0
    time_between_obstacles :: 1.5
    time_since_last_obstacle: f32 = 0.0
    physics_tick :: 0.01 // 100 updates per seconds
    time_since_last_physics_tick: f32 = 0.0
    jump_cooldown :: 0.5
    time_since_last_jump: f32 = jump_cooldown

    top_bottom_barrier_combined_height: f32 = 6.0
    barrier_width, top_barrier_height, bottom_barrier_height: f32

    beaten_obstacles_count: int = 0;

    for !rl.WindowShouldClose() {
        frame_time = rl.GetFrameTime()

        if time_since_last_obstacle > time_between_obstacles {
            top_generated_height := random.float32_range(1.0, top_bottom_barrier_combined_height - 1)

            barrier_width = random.float32_range(1.0, 1.3) * barrier_unit_width
            top_barrier_height = top_generated_height * barrier_unit_width
            bottom_barrier_height = (top_bottom_barrier_combined_height - top_generated_height) * barrier_unit_width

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
        time_since_last_obstacle += frame_time

        for i: int = len(barriers) - 1; i >= 0; i -= 1 {
            barriers[i].x -= speed * frame_time

            if barriers[i].x <= player.bounds.x - player.bounds.width / 2 {
                beaten_obstacles_count += 1
            }

            if barriers[i].x <= barriers[i].width * -1.0 {
                ordered_remove(&barriers, i)
                continue
            }

            if rl.CheckCollisionRecs(player.bounds, barriers[i]) {
                fmt.println("Yup collision")
            }
        }

        if rl.IsKeyDown(.SPACE) && !jump_pending {
            jump_pending = true
            time_since_last_jump = 0.0
        }

        if jump_pending {
            time_since_last_jump += frame_time
            if time_since_last_jump >= jump_cooldown {
                jump_pending = false
            }
        }

        // Do physics
        time_since_last_physics_tick += frame_time
        if time_since_last_physics_tick >= physics_tick {
            player.bounds.y += gravity_constant * physics_tick

            if jump_pending {
                player.bounds.y += jump_acceleration * physics_tick
            }
            time_since_last_physics_tick = 0.0
        }

        if player.bounds.y + player.bounds.height >= f32(window_height) {
            game_over = true
        }

        rl.BeginDrawing()
        rl.ClearBackground(game_over ? rl.DARKGRAY : rl.LIGHTGRAY)
        for barrier, index in barriers {
            rl.DrawRectangleRec(barrier, rl.ColorAlpha(index % 2 == 0 ? rl.RED : rl.BLUE, game_over ? 0.3 : 1.0))
            rl.DrawRectangleLinesEx(barrier, 3.0, rl.BLACK)
        }
        rl.DrawTexture(player.sprite, i32(player.bounds.x), i32(player.bounds.y), rl.WHITE)

        if game_over {
            // rl.DrawRectangle(0, 0, window_width, window_height, rl.DARKGRAY)
            text_bg: rl.Rectangle = {f32((window_width / 2) - 250), f32((window_height / 2) - 50), 500, 100}
            rl.DrawRectangleRec(text_bg, rl.PURPLE)
            rl.DrawRectangleLinesEx(text_bg, 3.0, rl.BLACK)
            rl.DrawText(game_over_text, (window_width / 2) - (game_over_text_size / 2), (window_height / 2) - 24, 48, rl.WHITE)
        }

        rl.DrawFPS(1800, 40)
        rl.EndDrawing()
    }
}
