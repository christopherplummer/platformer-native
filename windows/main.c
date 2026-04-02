#include <stdio.h>

/*
Windows scaffold only.

Future directions:
- Call the shared NASM gameplay core through ../common/game.h.
- Use SDL2 on Windows for the fastest path to parity with Linux.
- Alternatively use Win32 for the native window/event loop and render with
  GDI, Direct2D, Direct3D, or a small software framebuffer.

Expected future flow:
1. Create a window and frame loop.
2. Gather keyboard input into move_dir/jump_pressed.
3. Call game_init/game_set_player_input/game_update from the shared core.
4. Render the GameState using platform-specific primitives.
*/

int main(void) {
    puts("platformer-native Windows scaffold");
    puts("Implement SDL2 or Win32 rendering/input here and wire it to common/game.asm.");
    return 0;
}
