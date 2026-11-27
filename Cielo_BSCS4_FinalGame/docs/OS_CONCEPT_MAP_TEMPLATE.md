# Escape the Facility — OS Concept Map

| # | OS concept | Current code location | Evidence to demonstrate |
|---|---|---|---|
| 1 | Processes and programs | `scripts/main.gd` — `_spawn_core()`, `_spawn_drone()` | Scenes are instantiated at runtime with `instantiate()` |
| 2 | CPU scheduling | `scripts/player.gd` — `_physics_process()`; `scripts/main.gd` — `_process()` | Physics movement is in `_physics_process()`; timers/UI/loading checks are in `_process()` |
| 3 | Interrupts | `scripts/player.gd` — `damaged`; `scripts/core.gd` — `collected`; `scripts/main.gd` signal connections | Signals notify the level when events happen |
| 4 | I/O management | `scripts/player.gd` — `Input.get_vector()`; `scripts/main.gd` — `_unhandled_input()` | Held movement is polled; interact is handled as an input event |
| 5 | Memory management | `scripts/core.gd` — `_on_body_entered()`; `scripts/drone.gd` — `_physics_process()` | Collected cores and expired drones are removed with `queue_free()` |
| 6 | File systems | `scripts/main.gd` — `_save_game()`, `_load_save()` | Best score is stored in `user://save_data.cfg` |
| 7 | Threads | `scripts/ui/loading_screen.gd` — `_ready()`, `_process()` | Level resource is requested and checked through threaded loading |
