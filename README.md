# platformer-native

`platformer-native` is a small native desktop 2D platformer starter project with a shared assembly gameplay core and thin platform frontends. The Linux target is the first complete implementation. Windows and macOS are scaffolded to show how future native entry points can call the same gameplay logic.

The project stays intentionally small:

- Core gameplay rules, collision, difficulty, spawning, score, lives, and deterministic randomness live in shared NASM assembly.
- Rendering, timing, keyboard input, and platform integration live outside the assembly core.
- The Linux build uses SDL2 because it is practical, widely available, and easy to carry forward to other desktop platforms later.

## Repository layout

```text
platformer-native/
  README.md
  common/
    game.asm
    game.h
  linux/
    detect_linux_ui.sh
    main_sdl.c
    build.sh
    run.sh
  windows/
    main.c
  macos/
    main.m
  Makefile
```

## What the shared assembly core does

The shared core in `common/game.asm` owns the game state and all gameplay rules:

- Initializes the single-screen level.
- Hardcodes exactly 10 non-floor platforms plus the floor.
- Updates player movement, jumping, gravity, and platform collisions.
- Spawns enemies endlessly from a fixed pool of up to 50 active enemies.
- Chooses spawn points from valid locations only:
  - floor, or
  - the top of one of the 10 platforms.
- Handles enemy movement and platform-edge turning.
- Applies stomp-to-kill rules.
- Applies player death and life loss on side/body collisions.
- Awards 5 points per enemy kill.
- Awards 1 extra life every 100 points.
- Increases difficulty every 25 points by:
  - lowering spawn interval
  - increasing the allowed active enemy count
- Uses an internal deterministic pseudo-random generator instead of relying on platform RNG.

The C header in `common/game.h` defines the `GameState` layout that the Linux frontend reads to render the world.

## Why the platform code is separate

Window creation, rendering, keyboard polling, frame pacing, and event-loop details vary by operating system and toolkit. Keeping them outside the assembly core has two benefits:

- The gameplay rules stay shared and portable.
- Each platform can adopt a practical native or semi-native rendering/input layer without rewriting game behavior.

In this starter project, Linux uses SDL2 to keep the first supported platform small and actually runnable.

## Linux status

Linux is the primary supported target and is intended to be playable now.

The Linux implementation provides:

- a 640x480 window titled `Platformer Native`
- a fixed-step SDL2 main loop
- keyboard input mapping
- primitive rectangle-based rendering for the player, enemies, platforms, floor, and HUD
- integration with the shared NASM core

No external art assets or text libraries are required. The HUD uses a tiny built-in bitmap font renderer in C.

## Windows and macOS status

These are scaffold-only targets for now.

- `windows/main.c` describes how a future SDL2 or Win32 renderer can call into the shared gameplay core.
- `macos/main.m` describes how a future SDL2 or AppKit renderer can call into the shared gameplay core.

They are intentionally lightweight and clearly marked as future work.

## Game rules and current feature set

- Screen size starts at `640x480`.
- The level is a single screen.
- There is a flat ground area at the bottom.
- There are exactly 10 hardcoded non-floor platforms.
- The platform layout is designed as a reachable traversal chain with modest jumps between lower, middle, and upper routes.
- The player is a simple boy with a cap rendered from primitive shapes.
- Enemies are simple green blobs with eyes rendered from primitive shapes.
- The player starts with 3 lives.
- The player gains 1 extra life every 100 points.
- Each enemy kill gives 5 points.
- Enemies spawn endlessly.
- Maximum active enemies is capped at 50.
- Every 25 points, difficulty increases:
  - enemies spawn more often
  - the active-enemy limit increases
- Enemies spawn only in valid locations on the floor or on top of platforms.
- Enemies move left or right and turn at the limits of their current support surface.
- If the player lands on the upper portion of an enemy while moving downward, the enemy dies.
- Stomping an enemy causes a small upward bounce for the player.
- If the player touches an enemy from the side, below, or otherwise not as a stomp, the player dies and loses 1 life.
- When lives reach 0, the game enters `game over`.

## Death and reset behavior

This project uses a simple, documented death flow:

- On a non-fatal death, the player loses 1 life.
- Score is preserved.
- The player is respawned at the starting position.
- Active enemies are cleared to keep the restart readable and fair.
- On game over, pressing `R` resets the full run:
  - score back to 0
  - lives back to 3
  - next extra life threshold back to 100
  - difficulty back to the starting tier

This keeps the assembly logic straightforward while still making repeated play practical.

## Controls

- `A` or `Left Arrow`: move left
- `D` or `Right Arrow`: move right
- `Space`, `W`, or `Up Arrow`: jump
- `Escape`: quit
- `R`: restart after game over

## Level structure

The level is intentionally hardcoded and readable. It includes:

- 1 floor strip across the bottom
- 10 non-floor platforms spread across the screen

The platform placements create a simple upward route:

- low left and low right platforms near the floor
- mid platforms toward center and sides
- upper-middle platforms
- a top bridge near the upper center

Jump physics are tuned for practical traversal rather than realism or polish.

## Enemy spawning and difficulty scaling

Enemy spawning uses a fixed-size array and a deterministic internal pseudo-random generator.

Spawn flow:

1. Each update increments a spawn timer.
2. When the timer reaches the current spawn interval, the game tries to spawn one enemy.
3. The spawn is allowed only if the number of active enemies is below the current limit.
4. A support surface is chosen randomly from 11 valid surfaces:
   - 10 platforms
   - 1 floor
5. A valid x-position is then chosen across that support surface.

Difficulty scaling:

- `tier = score / 25`
- Spawn interval decreases by a fixed amount per tier, down to a floor value.
- Allowed active enemies increase by a fixed amount per tier.
- The total active enemy count is still capped at 50.

This scaling is intentionally simple and easy to modify.

## Assembly and SDL interaction

The Linux frontend includes `common/game.h` and uses the shared functions:

- `game_init`
- `game_reset_run`
- `game_set_player_input`
- `game_update`

The assembly core owns state mutation. The SDL frontend does not decide gameplay outcomes. It only:

- gathers input
- passes input into the state
- advances the simulation
- reads state fields to render shapes and HUD text

This keeps the boundary clear and makes the shared core easier to reuse on Windows or macOS later.

## Linux detection script

`linux/detect_linux_ui.sh` reports the current Linux environment and validates the required framework choice.

It reports:

- distro name when available from `/etc/os-release`
- `XDG_CURRENT_DESKTOP`
- `DESKTOP_SESSION`
- `XDG_SESSION_TYPE`
- optional GTK and Qt development package presence for information

It then checks whether `pkg-config --exists sdl2` succeeds.

Important detail:

- The script does not choose a framework based only on GNOME, KDE, X11, or Wayland.
- It chooses SDL2 because this project is a game starter and SDL2 is the practical installed tooling dependency for that job.

If SDL2 development files are missing, the script exits with a clear error and example install commands.

## Required tools and dependencies

Linux build requirements:

- `nasm`
- `gcc`
- `make`
- `pkg-config` or `pkgconf`
- `SDL2` development packages

### Example Linux package installs

Fedora:

```bash
sudo dnf install nasm gcc make pkgconf-pkg-config SDL2-devel
```

Ubuntu or Debian:

```bash
sudo apt install nasm gcc make pkg-config libsdl2-dev
```

Arch Linux:

```bash
sudo pacman -S nasm gcc make pkgconf sdl2
```

## Building and running on Linux

From the repository root:

```bash
cd platformer-native
./linux/build.sh
./linux/run.sh
```

Or use the top-level Makefile:

```bash
cd platformer-native
make
make run
```

The build script:

1. Runs `linux/detect_linux_ui.sh`
2. Assembles `common/game.asm` with NASM
3. Compiles and links `linux/main_sdl.c` with SDL2 flags from `pkg-config`
4. Produces `linux/build/platformer_native`

## Troubleshooting

### `SDL2 development files were not found`

Install the SDL2 development package and make sure `pkg-config` or `pkgconf` is available.

### `nasm is required but was not found`

Install NASM and verify `nasm -v` works in your shell.

### Window opens but controls do nothing

The game uses keyboard state polling from SDL. Make sure the game window has focus.

### Game feels too fast or too slow

The Linux frontend uses a fixed-step loop. If needed, tune player speed, gravity, jump velocity, or the fixed step inside `common/game.asm` and `linux/main_sdl.c`.

### The Linux target builds but Windows/macOS do not

That is expected in this starter project. Windows and macOS are scaffolds only and are documented as future work.

## Future steps

- Add Windows SDL2 or Win32 rendering/input implementation.
- Add macOS SDL2 or AppKit rendering/input implementation.
- Add sound effects.
- Add more enemy types or platform variations.
- Add title, pause, and life-transition screens.
- Add optional sprite art later while keeping the assembly gameplay core unchanged.
