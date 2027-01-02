class_name PlayerCharacter extends CharacterBody3D

@export_category("Player Settings")
@export var Player_Health : float = 100 
@export var Max_Health : float = 100
@export var walk_speed : float = 1
@export var run_speed : float = 7
@export var acceleration : float = 15
@export var jump_strength : float = 3
@export var flashlight_Intensity : float = 7
@export var Can_Run : bool = false
@export var Can_Jump : bool = false
@export var Can_Use_Light : bool = false

@export_group("Advanced Settings")
@export var Animation_Blend_Speed : float = 0.5
@export var Sping_Camera_Length : float = -0.9
@export var Debug_Mode : bool = false
@export var Intro : bool = false
@export var Health_Component : HealthPlayerComponent
@export var Controller_Component : ControllerComponent
@export var Animation_Component : AnimationComponent
@export var Inventory_Component : InventoryComponent

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Handle_Health()
	Handle_Controller()
	Handle_Animator()

func Handle_Health() -> void:
	Health_Component.Health = Player_Health
	print(Player_Health)
	print(Health_Component.Health)
	Health_Component.Max_Health = Max_Health

func Handle_Controller() -> void:
	Controller_Component.walk_speed = walk_speed
	Controller_Component.run_speed = run_speed
	Controller_Component.acceleration = acceleration
	Controller_Component.jump_strength = jump_strength
	Controller_Component.flashlight_Intensity = flashlight_Intensity
	Controller_Component.Can_Jump = Can_Jump
	Controller_Component.Can_Run = Can_Run
	Controller_Component.Can_Use_Light = Can_Use_Light
	Controller_Component.Debug_Mode = Debug_Mode

func Handle_Animator() -> void:
	Animation_Component.Animation_Blend_Speed = Animation_Blend_Speed
	if Intro and not Debug_Mode:
		Animation_Component.Intro()
		$AudioStreamPlayer.play()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
