extends Control

const LEVEL_PATH := "res://scenes/Main.tscn"

var progress: Array = []
var load_started := false
var status_label: Label
var progress_bar: ProgressBar

func _ready() -> void:
    _build_loading_ui()
    # OS CONCEPT: Threads. Request the level resource on a background thread.
    var error := ResourceLoader.load_threaded_request(LEVEL_PATH)
    if error == OK:
        load_started = true
    else:
        status_label.text = "Unable to start loading. Please return to the menu."

func _process(_delta: float) -> void:
    if not load_started:
        return

    # OS CONCEPT: Threads. Poll background loading progress without blocking the main thread.
    var status := ResourceLoader.load_threaded_get_status(LEVEL_PATH, progress)
    if not progress.is_empty():
        progress_bar.value = progress[0] * 100.0

    if status == ResourceLoader.THREAD_LOAD_LOADED:
        var packed_scene := ResourceLoader.load_threaded_get(LEVEL_PATH)
        if packed_scene:
            get_tree().change_scene_to_packed(packed_scene)
        else:
            load_started = false
            status_label.text = "The level could not be opened."
    elif status == ResourceLoader.THREAD_LOAD_FAILED or status == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
        load_started = false
        status_label.text = "Loading failed. Please return to the menu."

func _build_loading_ui() -> void:
    var background := ColorRect.new()
    background.color = Color("#101b2b")
    background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(background)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)

    var column := VBoxContainer.new()
    column.custom_minimum_size = Vector2(440, 0)
    column.add_theme_constant_override("separation", 16)
    center.add_child(column)

    var title := Label.new()
    title.text = "PREPARING FACILITY"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 28)
    title.add_theme_color_override("font_color", Color("#55d9ff"))
    column.add_child(title)

    status_label = Label.new()
    status_label.text = "Loading level resources..."
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_label.add_theme_color_override("font_color", Color("#d8e7ff"))
    column.add_child(status_label)

    progress_bar = ProgressBar.new()
    progress_bar.min_value = 0
    progress_bar.max_value = 100
    progress_bar.value = 0
    progress_bar.custom_minimum_size = Vector2(0, 24)
    column.add_child(progress_bar)
