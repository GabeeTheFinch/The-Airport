extends Node3D

@onready var LightsAndSoundsNode: Node3D = $LightsAndSounds
@onready var GoodSound: AudioStreamPlayer3D = $PowerController/ButtonActivationTest
@onready var BadSound: AudioStreamPlayer3D = $PowerController/BadSound
@export var Debug_Mode : bool = false
var PowerIsOn: bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Interface_Component.Debug_Mode = Debug_Mode
	TurnOff()
	pass # Replace with function body.

func _unhandled_input(event: InputEvent) -> void:
	pass
	if Input.is_action_just_pressed("debug_OnOffPower"):
		if PowerIsOn:
			TurnOff()
		else:
			TurnOn()

func TurnOff():
	#BadSound.play()
	get_tree().set_group("Power_Lights", "visible", false)
	get_tree().call_group("Power_Sounds", "stop")
	get_tree().set_group("Power_Doors", "IsPowerOn", false)
	PowerIsOn = false

func TurnOn():
	GoodSound.play()
	get_tree().set_group("Power_Lights", "visible", true)
	get_tree().call_group("Power_Sounds", "play")
	get_tree().set_group("Power_Doors", "IsPowerOn", true)
	PowerIsOn = true

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
