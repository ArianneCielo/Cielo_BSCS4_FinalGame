extends Node2D

const PLAYER_SCENE := preload("res://scenes/Player.tscn")
const DRONE_SCENE := preload("res://scenes/Drone.tscn")
const CORE_SCENE := preload("res://scenes/Core.tscn")

# Sector 2 is intentionally harder: more energy is required and drones are faster
# and appear more often than in Sector 1.
const CORES_NEEDED := 8
const ENERGY_PER_CORE := 10
const DRONE_SPAWN_INTERVAL := 3.5
const CORE_SPAWN_INTERVAL := 6.0

var player: CharacterBody2D
var score := 0
var health := 2
var won := false
var lost := false
var drone_timer := 0.0
var core_timer := 0.0
var ui_label: Label
var hint_label: Label
var exit_area: Area2D
var exit_unlocked := false

func _ready() -> void:
	randomize()
	_setup_input()
	_build_sector()
	_spawn_player()
	_build_ui()
	_spawn_initial_cores()
	_spawn_drone(Vector2(830, 90))
	_spawn_drone(Vector2(120, 500))
	_update_ui()

func _setup_input() -> void:
	if not InputMap.has_action("move_up"):
		InputMap.add_action("move_up")
	if not InputMap.has_action("move_down"):
		InputMap.add_action("move_down")
	if not InputMap.has_action("move_left"):
		InputMap.add_action("move_left")
	if not InputMap.has_action("move_right"):
		InputMap.add_action("move_right")
	if not InputMap.has_action("interact"):
		InputMap.add_action("interact")
	if not InputMap.has_action("restart"):
		InputMap.add_action("restart")
	_add_key_if_missing("move_up", KEY_W)
	_add_key_if_missing("move_up", KEY_UP)
	_add_key_if_missing("move_down", KEY_S)
	_add_key_if_missing("move_down", KEY_DOWN)
	_add_key_if_missing("move_left", KEY_A)
	_add_key_if_missing("move_left", KEY_LEFT)
	_add_key_if_missing("move_right", KEY_D)
	_add_key_if_missing("move_right", KEY_RIGHT)
	_add_key_if_missing("interact", KEY_E)
	_add_key_if_missing("restart", KEY_R)

func _add_key_if_missing(action: String, keycode: int) -> void:
	for existing in InputMap.action_get_events(action):
		if existing is InputEventKey and existing.physical_keycode == keycode:
			return
	var event := InputEventKey.new()
	event.physical_keycode = keycode
	InputMap.action_add_event(action, event)

func _build_sector() -> void:
	var walls := [
		Rect2(0, 0, 960, 24), Rect2(0, 576, 960, 24),
		Rect2(0, 0, 24, 600), Rect2(936, 0, 24, 600),
		Rect2(145, 80, 24, 270), Rect2(290, 24, 24, 145),
		Rect2(430, 170, 24, 260), Rect2(575, 24, 24, 160),
		Rect2(720, 170, 24, 260), Rect2(145, 430, 220, 24),
		Rect2(535, 450, 250, 24), Rect2(800, 70, 24, 100)
	]
	for rect in walls:
		var body := StaticBody2D.new()
		body.position = rect.position + rect.size / 2.0
		var shape_node := CollisionShape2D.new()
		var shape := RectangleShape2D.new()
		shape.size = rect.size
		shape_node.shape = shape
		body.add_child(shape_node)
		add_child(body)
		body.z_index = 1

	exit_area = Area2D.new()
	exit_area.position = Vector2(870, 510)
	var exit_shape_node := CollisionShape2D.new()
	var exit_shape := CircleShape2D.new()
	exit_shape.radius = 28.0
	exit_shape_node.shape = exit_shape
	exit_area.add_child(exit_shape_node)
	add_child(exit_area)
	exit_area.body_entered.connect(_on_exit_body_entered)

func _spawn_player() -> void:
	player = PLAYER_SCENE.instantiate()
	player.name = "Player"
	player.position = Vector2(70, 75)
	# Slightly faster drones make this sector more challenging, not the player.
	add_child(player)
	player.damaged.connect(_on_player_damaged)

func _build_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	var panel := ColorRect.new()
	panel.color = Color(0.025, 0.055, 0.10, 0.92)
	panel.position = Vector2(20, 20)
	panel.size = Vector2(0, 118)
	canvas.add_child(panel)

	ui_label = Label.new()
	ui_label.position = Vector2(36, 28)
	ui_label.add_theme_font_size_override("font_size", 18)
	ui_label.add_theme_color_override("font_color", Color("#f4f7ff"))
	canvas.add_child(ui_label)

	hint_label = Label.new()
	hint_label.position = Vector2(25, 520)
	hint_label.size = Vector2(850, 60)
	hint_label.add_theme_font_size_override("font_size", 16)
	hint_label.add_theme_color_override("font_color", Color("#d8e7ff"))
	canvas.add_child(hint_label)

	var restart_button := Button.new()
	restart_button.text = "Restart (R)"
	restart_button.position = Vector2(795, 25)
	restart_button.pressed.connect(_restart_sector)
	canvas.add_child(restart_button)

func _spawn_initial_cores() -> void:
	var positions := [
		Vector2(230, 65), Vector2(370, 90), Vector2(660, 95),
		Vector2(840, 230), Vector2(235, 365), Vector2(365, 520),
		Vector2(650, 360), Vector2(830, 480)
	]
	for pos in positions:
		_spawn_core(pos)

# OS CONCEPT: Processes and programs. Each energy core is instantiated at runtime.
func _spawn_core(pos: Vector2) -> void:
	var core := CORE_SCENE.instantiate()
	core.position = pos
	core.collected.connect(_on_core_collected)
	add_child(core)

func _spawn_drone(pos: Vector2 = Vector2(-1, -1)) -> void:
	if won or lost or not is_instance_valid(player):
		return
	var drone := DRONE_SCENE.instantiate()
	if pos == Vector2(-1, -1):
		var spawn_points := [Vector2(850, 80), Vector2(600, 520), Vector2(480, 280), Vector2(80, 500)]
		pos = spawn_points[randi() % spawn_points.size()]
	drone.position = pos
	drone.target = player
	drone.speed = 105.0
	add_child(drone)

# OS CONCEPT: CPU scheduling. Timers and UI updates use frame delta in _process.
func _process(delta: float) -> void:
	if not won and not lost:
		drone_timer += delta
		core_timer += delta
		if drone_timer >= DRONE_SPAWN_INTERVAL:
			drone_timer = 0.0
			_spawn_drone()
		if core_timer >= CORE_SPAWN_INTERVAL and get_tree().get_nodes_in_group("cores").size() < 4:
			core_timer = 0.0
			var spawn_positions := [Vector2(90, 300), Vector2(350, 220), Vector2(650, 250), Vector2(850, 350)]
			_spawn_core(spawn_positions[randi() % spawn_positions.size()])
	if Input.is_action_just_pressed("restart"):
		_restart_sector()

# OS CONCEPT: I/O management. Event-driven input handles a single interact press.
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not event.is_echo():
		if is_instance_valid(player) and player.global_position.distance_to(exit_area.global_position) < 80:
			_try_finish_sector()

# OS CONCEPT: Interrupts. The core's custom signal fires when it is collected.
func _on_core_collected(points: int) -> void:
	if won or lost:
		return
	score += points
	_update_ui()

func _on_player_damaged() -> void:
	if won or lost:
		return
	health -= 1
	_update_ui()
	if health <= 0:
		lost = true
		hint_label.text = "SYSTEM FAILURE — Stage 2 was too difficult. Press R to retry."

func _on_exit_body_entered(body: Node2D) -> void:
	if body == player and score >= CORES_NEEDED * ENERGY_PER_CORE:
		_try_finish_sector()

func _try_finish_sector() -> void:
	if score < CORES_NEEDED * ENERGY_PER_CORE:
		hint_label.text = "EXIT LOCKED! Collect 8 energy cores to power the green portal."
		return
	if won or lost:
		return
	won = true
	exit_unlocked = true
	hint_label.text = "STAGE 2 CLEARED! You escaped the facility. Press R to play again."
	_update_ui()

func _update_ui() -> void:
	if ui_label:
		ui_label.text = "STAGE 2               Energy: %d / %d                  Lives: %d" % [score / ENERGY_PER_CORE, CORES_NEEDED, health]
	if hint_label and not won and not lost:
		hint_label.text = "Collect 8 energy cores. Drones are faster and spawn more often! Enter the GREEN portal to WIN."
	queue_redraw()

func _restart_sector() -> void:
	get_tree().reload_current_scene()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 960, 600), Color("#0d1725"))
	for x in range(24, 936, 40):
		draw_line(Vector2(x, 24), Vector2(x, 576), Color(0.20, 0.34, 0.48, 0.32), 1)
	for y in range(24, 576, 40):
		draw_line(Vector2(24, y), Vector2(936, y), Color(0.20, 0.34, 0.48, 0.32), 1)
	var walls := [
		Rect2(0, 0, 960, 24), Rect2(0, 576, 960, 24),
		Rect2(0, 0, 24, 600), Rect2(936, 0, 24, 600),
		Rect2(145, 80, 24, 270), Rect2(290, 24, 24, 145),
		Rect2(430, 170, 24, 260), Rect2(575, 24, 24, 160),
		Rect2(720, 170, 24, 260), Rect2(145, 430, 220, 24),
		Rect2(535, 450, 250, 24), Rect2(800, 70, 24, 100)
	]
	for rect in walls:
		draw_rect(rect, Color("#3b526b"))
		draw_rect(rect.grow(-4), Color("#1b2c40"))
	var portal_color := Color("#4cff9a") if score >= CORES_NEEDED * ENERGY_PER_CORE else Color("#586a8a")
	draw_circle(Vector2(870, 510), 29, portal_color)
	draw_circle(Vector2(870, 510), 19, Color("#0d1725"))
	draw_circle(Vector2(870, 510), 10, portal_color)
