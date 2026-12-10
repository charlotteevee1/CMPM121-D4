# Design

Fill this in as you go. Your partner, future teammates, and the review bot read it
to learn where your project is headed. Replace each _italic prompt_.

## Target

An otter swimming in a body of water filled with rocks to avoid, eating fish, and feeling like a collector with powerups that guide you the fish, spawn more fish, and allow you to ignore collision with yourself.

## Menu choices

Two items from two different groups (see the D4 guide's "The menu" tab).

| Item | Group | Done when (in your words) |
| --- | --- | --- |
   | Levels in text files | Language | Three levels live as text files in `levels/`, one character per cell with a legend that maps characters to tile kinds. Adding a level doesnt need any code!! A test loads every level, and a test checks the otter's start is clear. Eating 5 fish completes a level and loads the next one; a crash retries the same level. |
   | Powerups | Systems | A system is set up where powerups can be added without changing the overall structure. There are at least three powerups that are distinct from each other, each their own subclass of a powerup parent class. Tests are in place to make sure each powerup works as intended |

## Words we use

Each word your project uses, what it means, and where it lives in code. A few are
already here from the starter; keep them accurate as you change things.

| Word | Meaning | In code |
| --- | --- | --- |
| cell | one square of the grid | `Vector2i` |
| session | one run at the game, from the first tick until it ends; owns the board and the dragon | `Session` in `core/session.gd` |
| tick | one step of the rules; the dragon moves one cell | `Session.tick()`, `Dragon.tick()` |
| tile kind | what a cell is made of, such as `floor` or `wall` | `Board.TILES`, `TILES` in `tools/build_art.py` |
| piece | one model in the kit: head, straight, turn, tail | `Kit.Piece`, `PIECES` in `tools/build_art.py` |
| fish / food | the target the otter collects to grow and gain score | `Session.food`, `Session.bonus_foods`, `build_food` in `tools/build_art.py` |
| powerup | an object the otter picks up that grants temporary augments, including `kleptomaniac`, `diver`, and `feast` | `Powerup` in `core/powerup.gd`, subclasses in `core/powerups/` |
| level complete | the run ended by eating enough fish; the next key press loads the next level | `Session.level_complete`, `Session.FISH_TO_CLEAR` in `core/session.gd` |

## Where things live

**Rules (`core/`):** `Session`, `Dragon`, `Board`, `Kit`, `Level`, `Powerup`, and `core/powerups/` hold the rules.
**Drawing/Input (`app/`):** `app/main.gd` listens for keyboard events in `_undhandled_input` and passes them to `session.dragon.turn()`. After each `session.tick()`, `main.gd` updates the 3D meshes `_draw_dragon`, `_draw_food`, `_draw_powerups` and the 2D UI `_update_ui` based on `Session`. `app/stage.gd` builds the lighting and tile meshes.
**Art (`tools/build_art.py`):** Generates all voxel meshes and exports `art/dragon_kit.glb`, which `Stage.load_kit()` loads at startup.

## Adding a tile kind

1. **Add entry in `core/board.gd`:** Add a new entry in `Board.TILES` with its name and whether it's solid or not.
2. **Build 3D mesh in `tools/build_art.py`:** Make a `build_<name>(bm)` function using `voxels()` and add `"<name>": build_<name>` to the `TILES` dictionary.
3. **Update art:** Run `deno task art` to update `art/dragon_kit.glb`.
4. **Add it to a level maybe:** In a levels/*.txt` file, map a character to your new tile and add those characters into the text file.
5. **Run tests:** Run `deno task ci` to make sure all tests pass.

## Patterns, and what they bought us

- **Open/Closed (`core/powerup.gd`, `core/powerups/`):** Made it easier to implement new powerups.

## One idea we carried over

Command Queue

- _**The problem:** Inputs when spammed can overwrite each other or get dropped.
- _**The practice:** Buffer actions in a queue rather than executing them immediately. Time-gate each action to one per tick, and ignore duplicate or impossible actions.
- _**The mechanism:** Inputs are handled in `_unhandled_input()`, which is passed to `Dragon.turn()` and buffers a new direction in a queue. The player changes direction every tick based on the front of the queue. This is different from TypeScript browser `keydown` listeners, since Godot handles event filtering whereas TypeScript does not.

## Sources we relied on

Claims about how Godot or Blender behaves, checked against the documentation for the
versions we run (Godot 4.7, Blender 5.2). Add a row when a decision depends on one.

| Claim | Source (link) | How we checked it |
| --- | --- | --- |
   | Emission set on a Blender material survives export to Godot | Blender manual, glTF 2.0 page, Materials section: https://docs.blender.org/manual/en/latest/addons/scene_gltf2.html | The manual lists Emissive as a supported channel. In `deno task kit` the floor's Sparkle dots appear, but at strength 1.0 they do not visibly glow, so we have not confirmed emission in the game |
