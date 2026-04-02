#include <SDL2/SDL.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>

#include "../common/game.h"

static void set_color(SDL_Renderer* renderer, SDL_Color color) {
    SDL_SetRenderDrawColor(renderer, color.r, color.g, color.b, color.a);
}

static void fill_rect(SDL_Renderer* renderer, int x, int y, int w, int h, SDL_Color color) {
    SDL_Rect rect = {x, y, w, h};
    set_color(renderer, color);
    SDL_RenderFillRect(renderer, &rect);
}

static void draw_rect(SDL_Renderer* renderer, int x, int y, int w, int h, SDL_Color color) {
    SDL_Rect rect = {x, y, w, h};
    set_color(renderer, color);
    SDL_RenderDrawRect(renderer, &rect);
}

static const uint8_t* glyph_for_char(char c) {
    static const uint8_t blank[7] = {0, 0, 0, 0, 0, 0, 0};
    static const uint8_t colon[7] = {0x00, 0x04, 0x04, 0x00, 0x04, 0x04, 0x00};
    static const uint8_t dash[7] = {0x00, 0x00, 0x00, 0x0E, 0x00, 0x00, 0x00};
    static const uint8_t digits[10][7] = {
        {0x0E, 0x11, 0x13, 0x15, 0x19, 0x11, 0x0E},
        {0x04, 0x0C, 0x04, 0x04, 0x04, 0x04, 0x0E},
        {0x0E, 0x11, 0x01, 0x02, 0x04, 0x08, 0x1F},
        {0x1E, 0x01, 0x01, 0x06, 0x01, 0x01, 0x1E},
        {0x02, 0x06, 0x0A, 0x12, 0x1F, 0x02, 0x02},
        {0x1F, 0x10, 0x10, 0x1E, 0x01, 0x01, 0x1E},
        {0x06, 0x08, 0x10, 0x1E, 0x11, 0x11, 0x0E},
        {0x1F, 0x01, 0x02, 0x04, 0x08, 0x08, 0x08},
        {0x0E, 0x11, 0x11, 0x0E, 0x11, 0x11, 0x0E},
        {0x0E, 0x11, 0x11, 0x0F, 0x01, 0x02, 0x0C}
    };
    static const uint8_t letters[26][7] = {
        {0x0E, 0x11, 0x11, 0x1F, 0x11, 0x11, 0x11},
        {0x1E, 0x11, 0x11, 0x1E, 0x11, 0x11, 0x1E},
        {0x0E, 0x11, 0x10, 0x10, 0x10, 0x11, 0x0E},
        {0x1C, 0x12, 0x11, 0x11, 0x11, 0x12, 0x1C},
        {0x1F, 0x10, 0x10, 0x1E, 0x10, 0x10, 0x1F},
        {0x1F, 0x10, 0x10, 0x1E, 0x10, 0x10, 0x10},
        {0x0E, 0x11, 0x10, 0x17, 0x11, 0x11, 0x0F},
        {0x11, 0x11, 0x11, 0x1F, 0x11, 0x11, 0x11},
        {0x0E, 0x04, 0x04, 0x04, 0x04, 0x04, 0x0E},
        {0x01, 0x01, 0x01, 0x01, 0x11, 0x11, 0x0E},
        {0x11, 0x12, 0x14, 0x18, 0x14, 0x12, 0x11},
        {0x10, 0x10, 0x10, 0x10, 0x10, 0x10, 0x1F},
        {0x11, 0x1B, 0x15, 0x15, 0x11, 0x11, 0x11},
        {0x11, 0x11, 0x19, 0x15, 0x13, 0x11, 0x11},
        {0x0E, 0x11, 0x11, 0x11, 0x11, 0x11, 0x0E},
        {0x1E, 0x11, 0x11, 0x1E, 0x10, 0x10, 0x10},
        {0x0E, 0x11, 0x11, 0x11, 0x15, 0x12, 0x0D},
        {0x1E, 0x11, 0x11, 0x1E, 0x14, 0x12, 0x11},
        {0x0F, 0x10, 0x10, 0x0E, 0x01, 0x01, 0x1E},
        {0x1F, 0x04, 0x04, 0x04, 0x04, 0x04, 0x04},
        {0x11, 0x11, 0x11, 0x11, 0x11, 0x11, 0x0E},
        {0x11, 0x11, 0x11, 0x11, 0x11, 0x0A, 0x04},
        {0x11, 0x11, 0x11, 0x15, 0x15, 0x15, 0x0A},
        {0x11, 0x11, 0x0A, 0x04, 0x0A, 0x11, 0x11},
        {0x11, 0x11, 0x0A, 0x04, 0x04, 0x04, 0x04},
        {0x1F, 0x01, 0x02, 0x04, 0x08, 0x10, 0x1F}
    };

    if (c >= '0' && c <= '9') {
        return digits[c - '0'];
    }
    if (c >= 'A' && c <= 'Z') {
        return letters[c - 'A'];
    }
    if (c == ':') {
        return colon;
    }
    if (c == '-') {
        return dash;
    }
    return blank;
}

static void draw_text(SDL_Renderer* renderer, int x, int y, int scale, SDL_Color color, const char* text) {
    for (const char* p = text; *p; ++p) {
        if (*p == ' ') {
            x += 6 * scale;
            continue;
        }
        const uint8_t* glyph = glyph_for_char(*p);
        for (int row = 0; row < 7; ++row) {
            for (int col = 0; col < 5; ++col) {
                if (glyph[row] & (1u << (4 - col))) {
                    fill_rect(renderer, x + col * scale, y + row * scale, scale, scale, color);
                }
            }
        }
        x += 6 * scale;
    }
}

static void draw_number(SDL_Renderer* renderer, int x, int y, int scale, SDL_Color color, int value) {
    char buffer[32];
    snprintf(buffer, sizeof(buffer), "%d", value);
    draw_text(renderer, x, y, scale, color, buffer);
}

static void draw_player(SDL_Renderer* renderer, const GameState* state) {
    const int x = state->player_x;
    const int y = state->player_y;

    const SDL_Color skin = {244, 204, 168, 255};
    const SDL_Color shirt = {48, 122, 214, 255};
    const SDL_Color pants = {62, 71, 92, 255};
    const SDL_Color cap = {196, 49, 49, 255};
    const SDL_Color outline = {18, 26, 39, 255};

    fill_rect(renderer, x + 7, y + 2, 10, 8, skin);
    fill_rect(renderer, x + 5, y, 14, 4, cap);
    if (state->player_facing < 0) {
        fill_rect(renderer, x + 3, y + 3, 5, 2, cap);
    } else {
        fill_rect(renderer, x + 16, y + 3, 5, 2, cap);
    }
    fill_rect(renderer, x + 5, y + 10, 14, 14, shirt);
    fill_rect(renderer, x + 7, y + 24, 4, 10, pants);
    fill_rect(renderer, x + 13, y + 24, 4, 10, pants);
    draw_rect(renderer, x + 5, y + 10, 14, 14, outline);
}

static void draw_enemy(SDL_Renderer* renderer, const EnemyState* enemy) {
    SDL_Color body = {104, 196, 99, 255};
    SDL_Color eye = {255, 255, 255, 255};
    SDL_Color pupil = {30, 30, 30, 255};
    SDL_Color outline = {22, 56, 19, 255};

    fill_rect(renderer, enemy->x, enemy->y + 4, enemy->width, enemy->height - 4, body);
    fill_rect(renderer, enemy->x + 2, enemy->y + 2, enemy->width - 4, enemy->height - 2, body);
    fill_rect(renderer, enemy->x + 5, enemy->y + 6, 4, 4, eye);
    fill_rect(renderer, enemy->x + 15, enemy->y + 6, 4, 4, eye);
    fill_rect(renderer, enemy->x + 6, enemy->y + 7, 2, 2, pupil);
    fill_rect(renderer, enemy->x + 16, enemy->y + 7, 2, 2, pupil);
    draw_rect(renderer, enemy->x + 1, enemy->y + 2, enemy->width - 2, enemy->height - 2, outline);
}

static void render_scene(SDL_Renderer* renderer, const GameState* state) {
    SDL_Color sky = {157, 211, 247, 255};
    SDL_Color hill = {198, 232, 182, 255};
    SDL_Color floor = {120, 86, 54, 255};
    SDL_Color platform = {90, 71, 51, 255};
    SDL_Color platform_top = {171, 123, 79, 255};
    SDL_Color hud = {20, 27, 34, 255};
    SDL_Color game_over = {120, 22, 22, 255};

    set_color(renderer, sky);
    SDL_RenderClear(renderer);

    fill_rect(renderer, 0, 300, 220, 180, hill);
    fill_rect(renderer, 380, 320, 260, 160, hill);

    for (int i = 0; i < GAME_PLATFORM_COUNT; ++i) {
        const PlatformRect* p = &state->platforms[i];
        fill_rect(renderer, p->x, p->y, p->width, p->height, platform);
        fill_rect(renderer, p->x, p->y, p->width, 3, platform_top);
    }

    fill_rect(renderer, 0, state->floor_y, state->screen_width, state->screen_height - state->floor_y, floor);
    fill_rect(renderer, 0, state->floor_y, state->screen_width, 4, platform_top);

    draw_player(renderer, state);
    for (int i = 0; i < GAME_MAX_ENEMIES; ++i) {
        if (state->enemies[i].active) {
            draw_enemy(renderer, &state->enemies[i]);
        }
    }

    draw_text(renderer, 12, 12, 2, hud, "SCORE:");
    draw_number(renderer, 84, 12, 2, hud, state->score);
    draw_text(renderer, 12, 32, 2, hud, "LIVES:");
    draw_number(renderer, 84, 32, 2, hud, state->lives);
    draw_text(renderer, 12, 52, 2, hud, "TIER:");
    draw_number(renderer, 72, 52, 2, hud, state->difficulty_tier);

    if (state->game_over) {
        fill_rect(renderer, 148, 166, 344, 98, (SDL_Color){250, 239, 220, 230});
        draw_rect(renderer, 148, 166, 344, 98, game_over);
        draw_text(renderer, 210, 186, 3, game_over, "GAME OVER");
        draw_text(renderer, 186, 224, 2, hud, "PRESS R TO RESTART");
    }
}

int main(void) {
    if (SDL_Init(SDL_INIT_VIDEO | SDL_INIT_EVENTS | SDL_INIT_TIMER) != 0) {
        fprintf(stderr, "SDL_Init failed: %s\n", SDL_GetError());
        return 1;
    }

    SDL_Window* window = SDL_CreateWindow(
        "Platformer Native",
        SDL_WINDOWPOS_CENTERED,
        SDL_WINDOWPOS_CENTERED,
        GAME_SCREEN_WIDTH,
        GAME_SCREEN_HEIGHT,
        SDL_WINDOW_SHOWN
    );
    if (!window) {
        fprintf(stderr, "SDL_CreateWindow failed: %s\n", SDL_GetError());
        SDL_Quit();
        return 1;
    }

    SDL_Renderer* renderer = SDL_CreateRenderer(
        window,
        -1,
        SDL_RENDERER_ACCELERATED | SDL_RENDERER_PRESENTVSYNC
    );
    if (!renderer) {
        renderer = SDL_CreateRenderer(window, -1, SDL_RENDERER_SOFTWARE);
    }
    if (!renderer) {
        fprintf(stderr, "SDL_CreateRenderer failed: %s\n", SDL_GetError());
        SDL_DestroyWindow(window);
        SDL_Quit();
        return 1;
    }

    GameState state;
    game_init(&state);

    uint64_t perf_freq = SDL_GetPerformanceFrequency();
    uint64_t previous = SDL_GetPerformanceCounter();
    uint64_t accumulator = 0;
    const uint64_t step = perf_freq / 60u;

    int running = 1;
    while (running) {
        SDL_Event event;
        while (SDL_PollEvent(&event)) {
            if (event.type == SDL_QUIT) {
                running = 0;
            } else if (event.type == SDL_KEYDOWN && !event.key.repeat) {
                if (event.key.keysym.sym == SDLK_ESCAPE) {
                    running = 0;
                } else if (event.key.keysym.sym == SDLK_r && state.game_over) {
                    game_reset_run(&state);
                }
            }
        }

        const uint8_t* keys = SDL_GetKeyboardState(NULL);
        int move_dir = 0;
        if (keys[SDL_SCANCODE_A] || keys[SDL_SCANCODE_LEFT]) {
            move_dir -= 1;
        }
        if (keys[SDL_SCANCODE_D] || keys[SDL_SCANCODE_RIGHT]) {
            move_dir += 1;
        }
        int jump_pressed = keys[SDL_SCANCODE_SPACE] || keys[SDL_SCANCODE_W] || keys[SDL_SCANCODE_UP];

        uint64_t now = SDL_GetPerformanceCounter();
        accumulator += now - previous;
        previous = now;

        if (accumulator > step * 4u) {
            accumulator = step * 4u;
        }

        while (accumulator >= step) {
            game_set_player_input(&state, move_dir, jump_pressed);
            game_update(&state);
            accumulator -= step;
        }

        render_scene(renderer, &state);
        SDL_RenderPresent(renderer);
        SDL_Delay(1);
    }

    SDL_DestroyRenderer(renderer);
    SDL_DestroyWindow(window);
    SDL_Quit();
    return 0;
}
