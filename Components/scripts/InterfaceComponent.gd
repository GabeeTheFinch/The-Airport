extends Control

@export var BlackScreen : ColorRect
@export var FpsLabel : Label
@export var Debug_Mode : bool = false :
	set(value):
		Debug_Mode = value
		set_process(Debug_Mode)

var counter : float

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	set_process(Debug_Mode)
	counter += delta
	# Hide FPS label until it's initially updated by the engine (this can take up to 1 second).
	FpsLabel.visible = counter >= 1.0
	FpsLabel.text = "%d FPS (%.2f mspf)" % [Engine.get_frames_per_second(), 1000.0 / Engine.get_frames_per_second()]

func fadeIn(duration: float) -> void:
	BlackScreen.mouse_filter = MouseFilter.MOUSE_FILTER_STOP
	BlackScreen.modulate.a = 0
	var tween = create_tween()
	tween.tween_property(BlackScreen,"modulate:a", 1.0, duration)
	await tween.finished

func fadeOut(duration: float) -> void:
	BlackScreen.modulate.a = 1
	var tween = create_tween()
	tween.tween_property(BlackScreen,"modulate:a", 0.0, duration)
	await tween.finished
	BlackScreen.mouse_filter = MouseFilter.MOUSE_FILTER_PASS

func change_scene(path: String, duration: float = 1) -> void:
	await fadeIn(duration)
	get_tree().change_scene_to_file(path)
	await fadeOut(duration)
	BlackScreen.mouse_filter = MouseFilter.MOUSE_FILTER_IGNORE
