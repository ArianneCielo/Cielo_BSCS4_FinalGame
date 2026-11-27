extends Control

const LOADING_SCREEN := "res://scenes/ui/LoadingScreen.tscn"

func _ready() -> void:
	_build_menu()

func _build_menu() -> void:
	var background := ColorRect.new()
	background.color = Color("cbcbcbff")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var column := VBoxContainer.new()
	column.custom_minimum_size = Vector2(420, 0)
	column.add_theme_constant_override("separation", 18)
	center.add_child(column)

	var title := Label.new()
	title.text = "ESCAPE THE FACILITY"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 34)
	title.add_theme_color_override("font_color", Color("010200ff"))
	column.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "Collect energy cores. Avoid the drones. Find the exit."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 15)
	subtitle.add_theme_color_override("font_color", Color("110300ff"))
	column.add_child(subtitle)

	var start_button := Button.new()
	start_button.text = "START GAME"
	start_button.custom_minimum_size = Vector2(0, 52)
	start_button.pressed.connect(_on_start_pressed)
	column.add_child(start_button)

	var quit_button := Button.new()
	quit_button.text = "QUIT"
	quit_button.custom_minimum_size = Vector2(0, 44)
	quit_button.pressed.connect(_on_quit_pressed)
	column.add_child(quit_button)

	var controls := Label.new()
	controls.text = "Move WASD keys or Arrow Keys          R: Restart"
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.add_theme_font_size_override("font_size", 13)
	controls.add_theme_color_override("font_color", Color("080501ff"))
	column.add_child(controls)

func _on_start_pressed() -> void:
	get_tree().change_scene_to_file(LOADING_SCREEN)

func _on_quit_pressed() -> void:
	get_tree().quit()
