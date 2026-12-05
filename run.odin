package main

import "core:fmt"
import "shared:ui"
import random "core:math/rand"

import rl "vendor:raylib"

Barrier_Position :: enum {
    Top, Bottom
}

Barrier :: struct {
    bounds: rl.Rectangle,
    beaten: bool,
}

Player :: struct {
    bounds: rl.Rectangle,
    sprite: rl.Texture,
    mass:   f32,
}

main :: proc() {
    window_width, window_height : i32 = 1920, 1080

    rl.InitWindow(window_width, window_height, "Flappy Bird clone")
    rl.SetTargetFPS(200)

    barriers: [dynamic]Barrier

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

    player_velocity_y: f32 = 0.0
    gravity_constant :: 1800.0
    jump_speed :: 800.0

    barrier_unit_width :: 120

    speed: f32 = 400.0
    time_between_obstacles :: 1.5
    time_since_last_obstacle: f32 = 0.0
    physics_tick :: 0.01 // 100 updates per seconds
    time_since_last_physics_tick: f32 = 0.0
    jump_cooldown :: 0.5

    top_bottom_barrier_combined_height: f32 = 6.0
    barrier_width, top_barrier_height, bottom_barrier_height: f32

    barriers_beaten: int = 0;

    for !rl.WindowShouldClose() {
        frame_time = rl.GetFrameTime()

        // Spawn obstacles
        if time_since_last_obstacle > time_between_obstacles {
            top_generated_height := random.float32_range(1.0, top_bottom_barrier_combined_height - 1)

            barrier_width = random.float32_range(1.0, 1.3) * barrier_unit_width
            top_barrier_height = top_generated_height * barrier_unit_width
            bottom_barrier_height = (top_bottom_barrier_combined_height - top_generated_height) * barrier_unit_width

            append(&barriers, Barrier {
                    bounds = rl.Rectangle {
                    x = f32(window_width),
                    y = 0,
                    width = barrier_width,
                    height = top_barrier_height,
                },
                beaten = false
            })
            append(&barriers, Barrier {
                bounds = rl.Rectangle {
                    x = f32(window_width),
                    y = f32(window_height) - bottom_barrier_height,
                    width = barrier_width,
                    height = bottom_barrier_height,
                }
            })
            time_since_last_obstacle = 0.0
        }
        time_since_last_obstacle += frame_time

        // Remove past obstacles, count beaten ones, check for collisions
        #reverse for &barrier, index in barriers {// TODO: Prever zakva tf grem kle u rikverc
            barrier.bounds.x -= speed * frame_time

            if !barrier.beaten && barrier.bounds.x + barrier.bounds.width <= player.bounds.x {
                barriers_beaten += 1
                barrier.beaten = true
            }

            if barrier.bounds.x <= barrier.bounds.width * -1.0 {
                ordered_remove(&barriers, index)
                continue
            }

            // Collision check
            if !game_over && rl.CheckCollisionRecs(player.bounds, barrier.bounds) {
                end_game(&speed, &player_velocity_y, &game_over)
                fmt.println("Yup collision")
            }
        }

        // TODO - loh kle daš -jump speed, ampak v vseh naslednih frame-ih do physics_tick-a se spremeni preden je player.bounds.y spremenjen.
        // To pomen, da je jump drugačen odvisn od kdaj v cajtu do naslednga physics_tick-a si jump-ov...hja...solution TBD
        if rl.IsKeyReleased(.SPACE) && !game_over && player_velocity_y > 0.0 { // player_velocity_y > 0.0 -> moving down
            player_velocity_y = -jump_speed
        }

        // Do physics
        time_since_last_physics_tick += frame_time
        if time_since_last_physics_tick >= physics_tick {
            player_velocity_y += gravity_constant * time_since_last_physics_tick
            player.bounds.y += player_velocity_y * time_since_last_physics_tick

            time_since_last_physics_tick = 0.0
        }

        if player.bounds.y + player.bounds.height >= f32(window_height) {
            game_over = true
            end_game(&speed, &player_velocity_y, &game_over)
        }

        rl.BeginDrawing()
        rl.ClearBackground(game_over ? rl.DARKGRAY : rl.LIGHTGRAY)
        for barrier, index in barriers {
            rl.DrawRectangleRec(barrier.bounds, rl.ColorAlpha(index % 2 == 0 ? rl.RED : rl.BLUE, game_over ? 0.3 : 1.0))
            rl.DrawRectangleLinesEx(barrier.bounds, 3.0, rl.BLACK)
        }
        rl.DrawRectangleLinesEx(player.bounds, 1.0, rl.BLACK)
        rl.DrawTexture(player.sprite, i32(player.bounds.x), i32(player.bounds.y), rl.WHITE)

        if game_over {
            game_over_text: string = fmt.aprintf("It's Joever!\nYou beat %d obstacles!", barriers_beaten / 2)
            ui.draw_text_background(window_width / 2, window_height / 2, rl.PURPLE, rl.WHITE, game_over_text, 48, true, true)
        }
        ui.draw_text_background(24, 24, rl.ORANGE, rl.WHITE, fmt.aprintf("%d", barriers_beaten / 2), 32, false, false)

        rl.DrawFPS(1800, 40)
        rl.EndDrawing()
    }

    end_game :: proc(speed, player_velocity_y: ^f32, game_over: ^bool) {
        speed^ = 0
        player_velocity_y^ = 1000.0
        game_over^ = true
    }
}
