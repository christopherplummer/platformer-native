default rel

section .text

global game_init
global game_reset_run
global game_set_player_input
global game_update

%define SCREEN_WIDTH 0
%define SCREEN_HEIGHT 4
%define SCORE 8
%define LIVES 12
%define NEXT_EXTRA 16
%define GAME_OVER 20
%define DIFFICULTY_TIER 24
%define TICK_COUNT 28
%define ENEMY_SPAWN_TIMER 32
%define ENEMY_SPAWN_INTERVAL 36
%define MAX_ACTIVE_ENEMIES 40
%define MOVE_DIR 44
%define JUMP_PRESSED 48
%define PLAYER_X 52
%define PLAYER_Y 56
%define PLAYER_W 60
%define PLAYER_H 64
%define PLAYER_VX 68
%define PLAYER_VY 72
%define PLAYER_ON_GROUND 76
%define PLAYER_INVULN 80
%define PLAYER_FACING 84
%define FLOOR_Y 88
%define RANDOM_SEED 92
%define ACTIVE_ENEMY_COUNT 96
%define PLATFORMS 100
%define ENEMIES 260

%define PLATFORM_SIZE 16
%define PLATFORM_X 0
%define PLATFORM_Y 4
%define PLATFORM_W 8
%define PLATFORM_H 12

%define ENEMY_SIZE 40
%define ENEMY_ACTIVE 0
%define ENEMY_X 4
%define ENEMY_Y 8
%define ENEMY_W 12
%define ENEMY_H 16
%define ENEMY_VX 20
%define ENEMY_VY 24
%define ENEMY_SUPPORT_LEFT 28
%define ENEMY_SUPPORT_RIGHT 32
%define ENEMY_SUPPORT_TOP 36

%define GAMESTATE_SIZE 2260

%define INITIAL_SPAWN_INTERVAL 110
%define INITIAL_MAX_ACTIVE 8
%define FLOOR_TOP 444
%define PLAYER_START_X 48
%define PLAYER_START_Y 396
%define PLAYER_WIDTH_VALUE 24
%define PLAYER_HEIGHT_VALUE 36
%define PLAYER_SPEED 4
%define PLAYER_JUMP_VY -12
%define PLAYER_BOUNCE_VY -8
%define GRAVITY 1
%define MAX_FALL_SPEED 14
%define MAX_ENEMY_FALL_SPEED 10
%define ENEMY_WIDTH_VALUE 24
%define ENEMY_HEIGHT_VALUE 20

game_init:
    push rbp
    mov rbp, rsp
    push rbx
    mov rbx, rdi

    xor eax, eax
    mov ecx, GAMESTATE_SIZE / 8
.zero_loop:
    mov qword [rbx], rax
    add rbx, 8
    loop .zero_loop

    mov rbx, rdi
    mov dword [rbx + SCREEN_WIDTH], 640
    mov dword [rbx + SCREEN_HEIGHT], 480
    mov dword [rbx + FLOOR_Y], FLOOR_TOP
    mov dword [rbx + RANDOM_SEED], 0x00C0FFEE

    ; Traversal flow: lower ledges feed into a center route, then into high
    ; side ledges and a top bridge. The jump height is tuned around this chain.
    mov dword [rbx + PLATFORMS + 0 * PLATFORM_SIZE + PLATFORM_X], 40
    mov dword [rbx + PLATFORMS + 0 * PLATFORM_SIZE + PLATFORM_Y], 382
    mov dword [rbx + PLATFORMS + 0 * PLATFORM_SIZE + PLATFORM_W], 90
    mov dword [rbx + PLATFORMS + 0 * PLATFORM_SIZE + PLATFORM_H], 12

    mov dword [rbx + PLATFORMS + 1 * PLATFORM_SIZE + PLATFORM_X], 160
    mov dword [rbx + PLATFORMS + 1 * PLATFORM_SIZE + PLATFORM_Y], 346
    mov dword [rbx + PLATFORMS + 1 * PLATFORM_SIZE + PLATFORM_W], 84
    mov dword [rbx + PLATFORMS + 1 * PLATFORM_SIZE + PLATFORM_H], 12

    mov dword [rbx + PLATFORMS + 2 * PLATFORM_SIZE + PLATFORM_X], 292
    mov dword [rbx + PLATFORMS + 2 * PLATFORM_SIZE + PLATFORM_Y], 382
    mov dword [rbx + PLATFORMS + 2 * PLATFORM_SIZE + PLATFORM_W], 84
    mov dword [rbx + PLATFORMS + 2 * PLATFORM_SIZE + PLATFORM_H], 12

    mov dword [rbx + PLATFORMS + 3 * PLATFORM_SIZE + PLATFORM_X], 436
    mov dword [rbx + PLATFORMS + 3 * PLATFORM_SIZE + PLATFORM_Y], 350
    mov dword [rbx + PLATFORMS + 3 * PLATFORM_SIZE + PLATFORM_W], 90
    mov dword [rbx + PLATFORMS + 3 * PLATFORM_SIZE + PLATFORM_H], 12

    mov dword [rbx + PLATFORMS + 4 * PLATFORM_SIZE + PLATFORM_X], 90
    mov dword [rbx + PLATFORMS + 4 * PLATFORM_SIZE + PLATFORM_Y], 286
    mov dword [rbx + PLATFORMS + 4 * PLATFORM_SIZE + PLATFORM_W], 88
    mov dword [rbx + PLATFORMS + 4 * PLATFORM_SIZE + PLATFORM_H], 12

    mov dword [rbx + PLATFORMS + 5 * PLATFORM_SIZE + PLATFORM_X], 228
    mov dword [rbx + PLATFORMS + 5 * PLATFORM_SIZE + PLATFORM_Y], 252
    mov dword [rbx + PLATFORMS + 5 * PLATFORM_SIZE + PLATFORM_W], 92
    mov dword [rbx + PLATFORMS + 5 * PLATFORM_SIZE + PLATFORM_H], 12

    mov dword [rbx + PLATFORMS + 6 * PLATFORM_SIZE + PLATFORM_X], 392
    mov dword [rbx + PLATFORMS + 6 * PLATFORM_SIZE + PLATFORM_Y], 288
    mov dword [rbx + PLATFORMS + 6 * PLATFORM_SIZE + PLATFORM_W], 96
    mov dword [rbx + PLATFORMS + 6 * PLATFORM_SIZE + PLATFORM_H], 12

    mov dword [rbx + PLATFORMS + 7 * PLATFORM_SIZE + PLATFORM_X], 150
    mov dword [rbx + PLATFORMS + 7 * PLATFORM_SIZE + PLATFORM_Y], 190
    mov dword [rbx + PLATFORMS + 7 * PLATFORM_SIZE + PLATFORM_W], 88
    mov dword [rbx + PLATFORMS + 7 * PLATFORM_SIZE + PLATFORM_H], 12

    mov dword [rbx + PLATFORMS + 8 * PLATFORM_SIZE + PLATFORM_X], 336
    mov dword [rbx + PLATFORMS + 8 * PLATFORM_SIZE + PLATFORM_Y], 176
    mov dword [rbx + PLATFORMS + 8 * PLATFORM_SIZE + PLATFORM_W], 88
    mov dword [rbx + PLATFORMS + 8 * PLATFORM_SIZE + PLATFORM_H], 12

    mov dword [rbx + PLATFORMS + 9 * PLATFORM_SIZE + PLATFORM_X], 246
    mov dword [rbx + PLATFORMS + 9 * PLATFORM_SIZE + PLATFORM_Y], 112
    mov dword [rbx + PLATFORMS + 9 * PLATFORM_SIZE + PLATFORM_W], 116
    mov dword [rbx + PLATFORMS + 9 * PLATFORM_SIZE + PLATFORM_H], 12

    mov rdi, rbx
    call game_reset_run

    pop rbx
    leave
    ret

game_reset_run:
    push rbp
    mov rbp, rsp
    push rbx
    mov rbx, rdi

    mov dword [rbx + SCORE], 0
    mov dword [rbx + LIVES], 3
    mov dword [rbx + NEXT_EXTRA], 100
    mov dword [rbx + GAME_OVER], 0
    mov dword [rbx + DIFFICULTY_TIER], 0
    mov dword [rbx + TICK_COUNT], 0
    mov dword [rbx + RANDOM_SEED], 0x00C0FFEE

    call setup_runtime_state

    pop rbx
    leave
    ret

game_set_player_input:
    mov [rdi + MOVE_DIR], esi
    mov [rdi + JUMP_PRESSED], edx
    ret

game_update:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15
    sub rsp, 8

    mov rbx, rdi
    cmp dword [rbx + GAME_OVER], 0
    jne .done

    add dword [rbx + TICK_COUNT], 1

    mov eax, [rbx + SCORE]
    cdq
    mov ecx, 25
    idiv ecx
    cmp eax, 10
    jle .tier_ok
    mov eax, 10
.tier_ok:
    mov [rbx + DIFFICULTY_TIER], eax
    mov ecx, eax
    imul ecx, 8
    mov eax, INITIAL_SPAWN_INTERVAL
    sub eax, ecx
    cmp eax, 28
    jge .spawn_interval_ok
    mov eax, 28
.spawn_interval_ok:
    mov [rbx + ENEMY_SPAWN_INTERVAL], eax

    mov eax, [rbx + DIFFICULTY_TIER]
    imul eax, 4
    add eax, INITIAL_MAX_ACTIVE
    cmp eax, 50
    jle .max_active_ok
    mov eax, 50
.max_active_ok:
    mov [rbx + MAX_ACTIVE_ENEMIES], eax

    cmp dword [rbx + PLAYER_INVULN], 0
    jle .skip_invuln
    sub dword [rbx + PLAYER_INVULN], 1
.skip_invuln:

    mov r12d, [rbx + PLAYER_Y]
    add r12d, [rbx + PLAYER_H]

    mov eax, [rbx + MOVE_DIR]
    test eax, eax
    jz .skip_facing
    mov [rbx + PLAYER_FACING], eax
.skip_facing:
    imul eax, PLAYER_SPEED
    mov [rbx + PLAYER_VX], eax

    cmp dword [rbx + JUMP_PRESSED], 0
    je .no_jump
    cmp dword [rbx + PLAYER_ON_GROUND], 0
    je .no_jump
    mov dword [rbx + PLAYER_VY], PLAYER_JUMP_VY
    mov dword [rbx + PLAYER_ON_GROUND], 0
.no_jump:
    mov dword [rbx + JUMP_PRESSED], 0

    mov eax, [rbx + PLAYER_X]
    add eax, [rbx + PLAYER_VX]
    cmp eax, 0
    jge .player_x_nonnegative
    xor eax, eax
.player_x_nonnegative:
    mov ecx, [rbx + SCREEN_WIDTH]
    sub ecx, [rbx + PLAYER_W]
    cmp eax, ecx
    jle .player_x_clamped
    mov eax, ecx
.player_x_clamped:
    mov [rbx + PLAYER_X], eax

    mov eax, [rbx + PLAYER_VY]
    add eax, GRAVITY
    cmp eax, MAX_FALL_SPEED
    jle .player_fall_ok
    mov eax, MAX_FALL_SPEED
.player_fall_ok:
    mov [rbx + PLAYER_VY], eax
    add [rbx + PLAYER_Y], eax
    mov dword [rbx + PLAYER_ON_GROUND], 0

    mov r13d, [rbx + PLAYER_X]
    mov r14d, r13d
    add r14d, [rbx + PLAYER_W]
    mov r15d, [rbx + PLAYER_Y]
    add r15d, [rbx + PLAYER_H]

    xor ecx, ecx
.platform_landing_loop:
    cmp ecx, 10
    jge .check_floor_landing
    mov edx, ecx
    shl rdx, 4
    lea rdx, [rbx + PLATFORMS + rdx]
    mov eax, [rdx + PLATFORM_Y]
    cmp r12d, eax
    jg .next_platform_landing
    cmp r15d, eax
    jl .next_platform_landing
    mov esi, [rdx + PLATFORM_X]
    mov edi, esi
    add edi, [rdx + PLATFORM_W]
    cmp r14d, esi
    jle .next_platform_landing
    cmp r13d, edi
    jge .next_platform_landing
    sub eax, [rbx + PLAYER_H]
    mov [rbx + PLAYER_Y], eax
    mov dword [rbx + PLAYER_VY], 0
    mov dword [rbx + PLAYER_ON_GROUND], 1
    jmp .player_vertical_done
.next_platform_landing:
    add ecx, 1
    jmp .platform_landing_loop

.check_floor_landing:
    mov eax, [rbx + FLOOR_Y]
    cmp r12d, eax
    jg .floor_can_land
    cmp r15d, eax
    jl .player_vertical_done
.floor_can_land:
    sub eax, [rbx + PLAYER_H]
    cmp [rbx + PLAYER_Y], eax
    jle .floor_snap
    mov [rbx + PLAYER_Y], eax
    mov dword [rbx + PLAYER_VY], 0
    mov dword [rbx + PLAYER_ON_GROUND], 1
    jmp .player_vertical_done
.floor_snap:
    mov [rbx + PLAYER_Y], eax
    mov dword [rbx + PLAYER_VY], 0
    mov dword [rbx + PLAYER_ON_GROUND], 1

.player_vertical_done:
    xor r13d, r13d
    mov rsi, rbx
    add rsi, ENEMIES

.enemy_update_loop:
    cmp r13d, 50
    jge .enemies_done
    cmp dword [rsi + ENEMY_ACTIVE], 0
    je .next_enemy_update

    mov eax, [rsi + ENEMY_VY]
    add eax, GRAVITY
    cmp eax, MAX_ENEMY_FALL_SPEED
    jle .enemy_fall_ok
    mov eax, MAX_ENEMY_FALL_SPEED
.enemy_fall_ok:
    mov [rsi + ENEMY_VY], eax
    add [rsi + ENEMY_Y], eax

    mov eax, [rsi + ENEMY_SUPPORT_TOP]
    sub eax, [rsi + ENEMY_H]
    cmp [rsi + ENEMY_Y], eax
    jle .enemy_position_ok
    mov [rsi + ENEMY_Y], eax
    mov dword [rsi + ENEMY_VY], 0
.enemy_position_ok:
    mov eax, [rsi + ENEMY_X]
    add eax, [rsi + ENEMY_VX]
    mov [rsi + ENEMY_X], eax

    mov ecx, [rsi + ENEMY_SUPPORT_LEFT]
    cmp eax, ecx
    jge .check_enemy_right_bound
    mov [rsi + ENEMY_X], ecx
    mov eax, [rsi + ENEMY_VX]
    test eax, eax
    jge .next_enemy_update
    neg eax
    mov [rsi + ENEMY_VX], eax
    jmp .next_enemy_update

.check_enemy_right_bound:
    mov edx, [rsi + ENEMY_SUPPORT_RIGHT]
    sub edx, [rsi + ENEMY_W]
    cmp eax, edx
    jle .next_enemy_update
    mov [rsi + ENEMY_X], edx
    mov eax, [rsi + ENEMY_VX]
    test eax, eax
    jle .next_enemy_update
    neg eax
    mov [rsi + ENEMY_VX], eax

.next_enemy_update:
    add rsi, ENEMY_SIZE
    add r13d, 1
    jmp .enemy_update_loop

.enemies_done:
    xor r13d, r13d
    xor r14d, r14d
    mov rsi, rbx
    add rsi, ENEMIES

.collision_loop:
    cmp r13d, 50
    jge .after_collisions
    cmp dword [rsi + ENEMY_ACTIVE], 0
    je .collision_next
    add r14d, 1

    mov eax, [rbx + PLAYER_X]
    mov ecx, [rbx + PLAYER_W]
    add ecx, eax
    mov edx, [rsi + ENEMY_X]
    cmp ecx, edx
    jle .collision_next
    mov edi, [rsi + ENEMY_W]
    add edi, edx
    cmp eax, edi
    jge .collision_next

    mov eax, [rbx + PLAYER_Y]
    mov ecx, [rbx + PLAYER_H]
    add ecx, eax
    mov edx, [rsi + ENEMY_Y]
    cmp ecx, edx
    jle .collision_next
    mov edi, [rsi + ENEMY_H]
    add edi, edx
    cmp eax, edi
    jge .collision_next

    cmp dword [rbx + PLAYER_INVULN], 0
    jg .collision_next

    mov eax, [rbx + PLAYER_VY]
    cmp eax, 0
    jle .player_hit

    mov eax, [rbx + PLAYER_Y]
    add eax, [rbx + PLAYER_H]
    mov ecx, [rsi + ENEMY_Y]
    mov edx, [rsi + ENEMY_H]
    sar edx, 1
    add ecx, edx
    cmp eax, ecx
    jg .player_hit

    cmp r12d, [rsi + ENEMY_Y]
    jg .player_hit

    mov dword [rsi + ENEMY_ACTIVE], 0
    sub r14d, 1
    add dword [rbx + SCORE], 5
    mov dword [rbx + PLAYER_VY], PLAYER_BOUNCE_VY
    mov dword [rbx + PLAYER_ON_GROUND], 0

.extra_life_loop:
    mov eax, [rbx + SCORE]
    cmp eax, [rbx + NEXT_EXTRA]
    jl .collision_next
    add dword [rbx + LIVES], 1
    add dword [rbx + NEXT_EXTRA], 100
    jmp .extra_life_loop

.player_hit:
    sub dword [rbx + LIVES], 1
    cmp dword [rbx + LIVES], 0
    jg .reset_after_death
    mov dword [rbx + LIVES], 0
    mov dword [rbx + GAME_OVER], 1
    jmp .after_collisions

.reset_after_death:
    mov rdi, rbx
    call setup_runtime_state
    jmp .after_collisions

.collision_next:
    add rsi, ENEMY_SIZE
    add r13d, 1
    jmp .collision_loop

.after_collisions:
    mov [rbx + ACTIVE_ENEMY_COUNT], r14d
    cmp dword [rbx + GAME_OVER], 0
    jne .done

    add dword [rbx + ENEMY_SPAWN_TIMER], 1
    mov eax, [rbx + ENEMY_SPAWN_TIMER]
    cmp eax, [rbx + ENEMY_SPAWN_INTERVAL]
    jl .done
    mov dword [rbx + ENEMY_SPAWN_TIMER], 0
    mov eax, [rbx + ACTIVE_ENEMY_COUNT]
    cmp eax, [rbx + MAX_ACTIVE_ENEMIES]
    jge .done

    mov rdi, rbx
    call spawn_enemy

.done:
    add rsp, 8
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    leave
    ret

setup_runtime_state:
    push rbx
    push rcx
    mov rbx, rdi

    mov dword [rbx + GAME_OVER], 0
    mov dword [rbx + ENEMY_SPAWN_TIMER], 0
    mov dword [rbx + ENEMY_SPAWN_INTERVAL], INITIAL_SPAWN_INTERVAL
    mov dword [rbx + MAX_ACTIVE_ENEMIES], INITIAL_MAX_ACTIVE
    mov dword [rbx + MOVE_DIR], 0
    mov dword [rbx + JUMP_PRESSED], 0
    mov dword [rbx + PLAYER_X], PLAYER_START_X
    mov dword [rbx + PLAYER_Y], PLAYER_START_Y
    mov dword [rbx + PLAYER_W], PLAYER_WIDTH_VALUE
    mov dword [rbx + PLAYER_H], PLAYER_HEIGHT_VALUE
    mov dword [rbx + PLAYER_VX], 0
    mov dword [rbx + PLAYER_VY], 0
    mov dword [rbx + PLAYER_ON_GROUND], 1
    mov dword [rbx + PLAYER_INVULN], 0
    mov dword [rbx + PLAYER_FACING], 1
    mov dword [rbx + ACTIVE_ENEMY_COUNT], 0

    lea rdi, [rbx + ENEMIES]
    mov ecx, 50
.clear_enemy_loop:
    mov dword [rdi + ENEMY_ACTIVE], 0
    add rdi, ENEMY_SIZE
    loop .clear_enemy_loop

    pop rcx
    pop rbx
    ret

spawn_enemy:
    push rbp
    mov rbp, rsp
    push rbx
    push r12
    push r13
    push r14
    push r15

    mov rbx, rdi
    lea r12, [rbx + ENEMIES]
    xor r13d, r13d

.find_slot_loop:
    cmp r13d, 50
    jge .spawn_done
    cmp dword [r12 + ENEMY_ACTIVE], 0
    je .slot_found
    add r12, ENEMY_SIZE
    add r13d, 1
    jmp .find_slot_loop

.slot_found:
    mov rdi, rbx
    call next_random
    xor edx, edx
    mov ecx, 11
    div ecx
    mov r14d, edx

    cmp r14d, 10
    je .use_floor_support

    mov r15d, r14d
    shl r15, 4
    lea r15, [rbx + PLATFORMS + r15]
    mov eax, [r15 + PLATFORM_X]
    mov [r12 + ENEMY_SUPPORT_LEFT], eax
    add eax, [r15 + PLATFORM_W]
    mov [r12 + ENEMY_SUPPORT_RIGHT], eax
    mov eax, [r15 + PLATFORM_Y]
    mov [r12 + ENEMY_SUPPORT_TOP], eax
    jmp .support_ready

.use_floor_support:
    mov dword [r12 + ENEMY_SUPPORT_LEFT], 0
    mov eax, [rbx + SCREEN_WIDTH]
    mov [r12 + ENEMY_SUPPORT_RIGHT], eax
    mov eax, [rbx + FLOOR_Y]
    mov [r12 + ENEMY_SUPPORT_TOP], eax

.support_ready:
    mov dword [r12 + ENEMY_ACTIVE], 1
    mov dword [r12 + ENEMY_W], ENEMY_WIDTH_VALUE
    mov dword [r12 + ENEMY_H], ENEMY_HEIGHT_VALUE
    mov dword [r12 + ENEMY_VY], 0

    mov eax, [r12 + ENEMY_SUPPORT_RIGHT]
    sub eax, [r12 + ENEMY_SUPPORT_LEFT]
    sub eax, ENEMY_WIDTH_VALUE
    add eax, 1
    cmp eax, 1
    jge .spawn_width_ok
    mov eax, 1
.spawn_width_ok:
    mov r8d, eax
    mov rdi, rbx
    call next_random
    xor edx, edx
    mov ecx, r8d
    div ecx
    add edx, [r12 + ENEMY_SUPPORT_LEFT]
    mov [r12 + ENEMY_X], edx

    mov eax, [r12 + ENEMY_SUPPORT_TOP]
    sub eax, ENEMY_HEIGHT_VALUE
    mov [r12 + ENEMY_Y], eax

    mov rdi, rbx
    call next_random
    test eax, 1
    jz .enemy_face_right
    mov dword [r12 + ENEMY_VX], -2
    jmp .spawn_finish
.enemy_face_right:
    mov dword [r12 + ENEMY_VX], 2

.spawn_finish:
    add dword [rbx + ACTIVE_ENEMY_COUNT], 1

.spawn_done:
    pop r15
    pop r14
    pop r13
    pop r12
    pop rbx
    leave
    ret

next_random:
    mov eax, [rdi + RANDOM_SEED]
    imul eax, eax, 1664525
    add eax, 1013904223
    mov [rdi + RANDOM_SEED], eax
    ret
