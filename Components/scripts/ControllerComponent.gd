class_name ControllerComponent extends Node

@export var walk_speed : float = 1
@export var run_speed : float = 7
@export var acceleration : float = 15
@export var jump_strength : float = 3
@export var flashlight_Intensity : float = 7
@export var Sping_Camera_Length : float = -0.9:
	set(value):
		Sping_Camera_Length = value
		Set_Spring_Camera_Length(value)
@export var Can_Run : bool = false
@export var Can_Jump : bool = false
@export var Can_Use_Light : bool = false
@export var Debug_Mode : bool = false

@export var Character : CharacterBody3D
@export var CharacterModel : Node3D
@export var Flashlight : SpotLight3D
@export var Flashlight_Indirect : OmniLight3D
@export var Flashlight_audio : AudioStreamPlayer3D
@export var Animation_Component: AnimationComponent
@export var Health_Component: HealthPlayerComponent
@export var SpringCamera: SpringArm3D
@export var Camera: Camera3D
@export var CameraPivot : Node3D

var speed = walk_speed
var IsRunning = false
var IsPaused = false
var IsLightOn = false
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var mouse_sens = ProjectSettings.get_setting("Player/Mouse_sensitivity")
var controller_sens = ProjectSettings.get_setting("Player/Controller_sensitivity")

var CameraInputDirection := Vector2.ZERO
var Rotation_input := Vector2.ZERO

signal FlashlightInteract(IsLightOn)
signal Interacting
signal Sprinting(IsRunning)
signal Pause(IsPaused)
signal CameraZoomIn
signal CameraZoomOut

func _ready() -> void:
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	actions_Handler(delta)
	#LookAt3D.target_node = Camera.get_path()
	CameraPivot.rotation.x += CameraInputDirection.y * delta
	CameraPivot.rotation.x += deg_to_rad(Rotation_input.y * delta)
	
	CameraPivot.rotation.x = clamp(CameraPivot.rotation.x, deg_to_rad(-90), deg_to_rad(90))
	
	CameraPivot.rotation.y -= CameraInputDirection.x * delta
	CameraPivot.rotation.y -= deg_to_rad(Rotation_input.y * delta)
	
	
	CameraInputDirection = Vector2.ZERO
	Rotation_input = Vector2.ZERO
	
	Character.move_and_slide()

func _unhandled_input(event: InputEvent) -> void:	
	var is_camera_motion := (
		event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED
	)
	var is_controller_montion := (
		event is InputEventJoypadMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED
	)
	
	if is_camera_motion:
		CameraInputDirection = event.screen_relative * mouse_sens	
	if is_controller_montion:
		Rotation_input = Input.get_vector("Camera_Left", "Camera_Right", "Camera_Up", "Camera_Down") * controller_sens

func actions_Handler(delta) -> void:
	var Input_Vect := Input.get_vector("Move_Left","Move_Right","Move_Forward","Move_Backward")
	var Direction = Vector3(Camera.global_transform.basis * Vector3(Input_Vect.x, 0, Input_Vect.y)).normalized()

	if Character.is_on_floor():
		Character.velocity = Character.velocity.move_toward(Direction * speed * Input_Vect.length(), acceleration * delta)
	else:
		Character.velocity.y -= gravity * delta
		
	if Direction.length() > 0.5:
		var last_Direction = Direction
		CharacterModel.global_rotation.y = lerp_angle(CharacterModel.global_rotation.y, Vector3.BACK.signed_angle_to(last_Direction, Vector3.UP), 5 * delta)
	
	if Character.velocity.length() > 0.5 and !IsRunning :
		Animation_Component.Current_Player_State = Animation_Component.STATE.WALKING
	elif IsRunning and Character.velocity.length() > 0.5 :
		Animation_Component.Current_Player_State = Animation_Component.STATE.RUNNING
	else:
		Animation_Component.Current_Player_State = Animation_Component.STATE.IDLE

	
	if Input.is_action_pressed("Action_Interact") and !!Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		Interacting.emit()
		
	if Input.is_action_pressed("Action_Sprint") and Can_Run:
		IsRunning = true
		speed = run_speed
		Sprinting.emit(IsRunning)
	if Input.is_action_just_released("Action_Sprint") and Can_Run:
		IsRunning = false
		speed = walk_speed
		Sprinting.emit(IsRunning)
	
	if Input.is_action_just_pressed("Game_Pause"):
		Pause.emit(IsPaused)
		if IsPaused:
			IsPaused = false
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		else:
			IsPaused = true
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	if Input.is_action_just_pressed("Action_Flashlight") and Can_Use_Light:
		if IsLightOn:
			Flashlight_audio.play()
			IsLightOn = false
			Flashlight.light_energy = 0
			Flashlight_Indirect.light_energy = 0
			FlashlightInteract.emit()
		else:
			Flashlight_audio.play()
			IsLightOn = true
			Flashlight_Indirect.light_energy = 0.1
			Flashlight.light_energy = flashlight_Intensity
			FlashlightInteract.emit()
	
	if Input.is_action_just_pressed("Camera_ZoomIn") and Debug_Mode:
		CameraZoomIn.emit()
		Sping_Camera_Length -= 0.1
	
	if Input.is_action_just_pressed("Camera_ZoomOut") and Debug_Mode:
		CameraZoomOut.emit()
		Sping_Camera_Length += 0.1
		
	if Input.is_action_just_pressed("Damage") and Debug_Mode:
		Health_Component.Damage(10)
	if Input.is_action_just_pressed("Heal") and Debug_Mode:
		Health_Component.Heal(10)

func Set_Spring_Camera_Length(value) -> void:
	if SpringCamera:
		print(value)
		SpringCamera.spring_length = value
