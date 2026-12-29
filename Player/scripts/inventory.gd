class_name InventoryComponent extends Control

@onready var AttachedCamera : Camera3D = %Camera3D
@export var CanOpen : bool = true
@export var RemoteTrans : RemoteTransform3D 
@export var Player : PlayerCharacter
@onready var HealthValue : Label = %HealthValue
@onready var FaceLight : OmniLight3D = %OmniLight3D
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	visible = false
	HealthValue.text = str(Player.Player_Health)
	if AttachedCamera :
		RemoteTrans.remote_path = AttachedCamera.get_path()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_pressed("Inventory") and CanOpen :
		if visible :
			get_tree().paused = false
			FaceLight.light_energy = 0
			visible = false
		else:
			get_tree().paused = true
			FaceLight.light_energy = 1
			visible = true
			HealthValue.text = str(Player.Health_Component.Health)
	pass
