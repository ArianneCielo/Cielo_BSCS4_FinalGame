# Expansion Plan — Escape the Facility

## 1. Game Title and Genre
- **Title:** Escape the Facility
- **Genre:** 2D Survival Game

## 2. Midterm Version Summary
In the midterm version, the player explored only one room, collected 5 energy cores, and avoided enemy drones. After collecting all 5 cores, the player could not use the exit portal because there's no next level. The game also had a basic score and save system.

## 3. Finals Expansion Features
For the final period, the project is reorganized to match the official Godot folder/naming standards and expanded with:
- **Complete Scene Flow & UI (`scenes/ui/`):** Added a main menu, loading screen with a progress bar, HUD, pause menu, and Victory/Game Over screens.
- **New Level & New Mechanic (`scenes/levels/level_2.tscn`):** Added a second level with 8 energy cores, faster drones, and laser barriers that turn on and off every 2.6 seconds.
- **Persistent JSON Save System (`autoload/save_manager.gd`):** Created a SaveManager that saves the high score, unlocked level, and total escapes using a JSON file.
- **Memory & Viewport Cleanup (`scenes/enemies/drone.gd`, `scenes/objects/core.gd`):** Added automatic cleanup for drones and collected energy cores to prevent unused objects from staying in the game.


| # | OS concepts |
|---|---|---|---|---|
| 1 | Processes and programs | Yes | `level_1.gd` — `_spawn_core()`, `_spawn_drone()` | Reorganize scenes into `scenes/objects/` & `scenes/enemies/` and mark with `# OS CONCEPT:` |
| 2 | CPU scheduling | Yes | `player.gd` — `_physics_process()`; `level_1.gd` — `_process()` | Add fixed-rate laser hazard cycling in `level_2.gd` `_physics_process()` |
| 3 | Interrupts | Yes | `player.gd` — `player_damaged`; `core.gd` — `core_collected` | Add custom `score_changed` signal in `level_1.gd` and `level_2.gd` connected in code |
| 4 | I/O management | Partial | `player.gd` — `Input.get_vector()`; `level_1.gd` — `_unhandled_input()` | Move input actions into `project.godot` Input Map and add `pause` (`P`/`Esc`) in `hud.gd` |
| 5 | Memory management | Partial | `core.gd` — `_on_body_entered()`; `drone.gd` — `_physics_process()` | Add `VisibleOnScreenNotifier2D` (`screen_exited`) on `drone.tscn` and record before/after monitor stats |
| 6 | File systems | Partial | Previously inline `ConfigFile` in `main.gd` | Create `autoload/save_manager.gd` using `FileAccess` + JSON at `user://save.json` and register Autoload |
| 7 | Threads | Partial | Previously basic threaded transition | Create dedicated `scenes/ui/loading_screen.tscn` with `ProgressBar` and `ResourceLoader.load_threaded_request()` |
| 8 | The OS as a platform | No | External standalone executable | Configure export preset in Godot 4, export without debug, and test `user://save.json` outside editor |
