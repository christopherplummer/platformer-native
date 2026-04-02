#ifndef PLATFORMER_NATIVE_GAME_H
#define PLATFORMER_NATIVE_GAME_H

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#define GAME_SCREEN_WIDTH 640
#define GAME_SCREEN_HEIGHT 480
#define GAME_PLATFORM_COUNT 10
#define GAME_MAX_ENEMIES 50

typedef struct PlatformRect {
    int32_t x;
    int32_t y;
    int32_t width;
    int32_t height;
} PlatformRect;

typedef struct EnemyState {
    int32_t active;
    int32_t x;
    int32_t y;
    int32_t width;
    int32_t height;
    int32_t vx;
    int32_t vy;
    int32_t support_left;
    int32_t support_right;
    int32_t support_top;
} EnemyState;

typedef struct GameState {
    int32_t screen_width;
    int32_t screen_height;
    int32_t score;
    int32_t lives;
    int32_t next_extra_life_threshold;
    int32_t game_over;
    int32_t difficulty_tier;
    int32_t tick_count;
    int32_t enemy_spawn_timer;
    int32_t enemy_spawn_interval;
    int32_t max_active_enemies;
    int32_t move_dir;
    int32_t jump_pressed;
    int32_t player_x;
    int32_t player_y;
    int32_t player_width;
    int32_t player_height;
    int32_t player_vx;
    int32_t player_vy;
    int32_t player_on_ground;
    int32_t player_invulnerable_timer;
    int32_t player_facing;
    int32_t floor_y;
    uint32_t random_seed;
    int32_t active_enemy_count;
    PlatformRect platforms[GAME_PLATFORM_COUNT];
    EnemyState enemies[GAME_MAX_ENEMIES];
} GameState;

void game_init(GameState* state);
void game_reset_run(GameState* state);
void game_set_player_input(GameState* state, int move_dir, int jump_pressed);
void game_update(GameState* state);

#ifdef __cplusplus
}
#endif

#endif
