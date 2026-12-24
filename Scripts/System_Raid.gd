class_name System_Raid
extends Node


var IsRaiding: bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("debug_RaidOnOff"):
		if IsRaiding:
			Stop()
		else:
			Start()

func Start() -> void:
	IsRaiding = true
	get_tree().call_group("Power_Lights","Raid_Start")
	get_tree().call_group("Power_Sounds", "Raid_Start")
	get_tree().set_group("Power_Doors", "IsPowerOn", false)

func Stop() -> void:
	IsRaiding = false
	get_tree().call_group("Power_Lights","Raid_Stop")
	get_tree().call_group("Power_Sounds", "Raid_Stop")
	get_tree().set_group("Power_Doors", "IsPowerOn", true)
