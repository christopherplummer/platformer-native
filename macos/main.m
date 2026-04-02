#import <Foundation/Foundation.h>

/*
macOS scaffold only.

Future directions:
- Call the shared NASM gameplay core through ../common/game.h.
- Use SDL2 for the simplest cross-platform path.
- Or build a native Cocoa/AppKit window and render with Metal, OpenGL, or a
  software buffer.

Expected future flow:
1. Create an NSApplication/NSWindow game loop.
2. Translate keyboard state into move_dir/jump_pressed.
3. Call game_init/game_set_player_input/game_update from the shared core.
4. Draw GameState with simple shapes on macOS-specific rendering code.
*/

int main(int argc, const char * argv[]) {
    @autoreleasepool {
        NSLog(@"platformer-native macOS scaffold");
        NSLog(@"Implement SDL2 or AppKit rendering/input here and wire it to common/game.asm.");
    }
    return 0;
}
