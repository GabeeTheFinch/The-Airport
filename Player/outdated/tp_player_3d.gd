class_name PlayerCharacterOld extends CharacterBody3D

@export_category("Player Settings")
@export var Player_Health : float = 100 :
	set(value):
		Player_Health = clamp(value, 0, PlayerMaxHealth)
		Set_Blood_Coverage(value)
@export var walk_speed : float = 1
@export var run_speed : float = 7
@export var crouch_speed : float = 1
@export var crouch_height : float = 1.0
@export var acceleration : float = 15
@export var jump_strength : float = 3
@export var flashlight_Intensity : float = 7
@export var Can_Run : bool = false
@export var Can_Crouch : bool = false
@export var Can_Jump : bool = false
@export var Can_Use_Light : bool = false

@onready var Controller_Component : ControllerComponent = $ControllerComponent

@export_group("Advanced Settings")
@export var PlayerMaxHealth : float = 100
@export var Animation_Blend_Speed : float = 0.5
@export var Sping_Camera_Length : float = -0.9:
	set(value):
		Sping_Camera_Length = value
		Set_Spring_Camera_Length(value)

@export var Debug_Mode : bool = false
@onready var CameraPivot := $CameraPivot
@onready var SpringCamera := $CameraPivot/SpringArm3D
@onready var Camera := $CameraPivot/SpringArm3D/Camera3D
@onready var RoofDetect := 0
@onready var Collision := $CollisionShape3D
@onready var Flashlight := $UAL1_Standard/Armature/GeneralSkeleton/BoneAttachment3D/SpotLight3D
@onready var Flashlight_audio := $UAL1_Standard/Armature/GeneralSkeleton/BoneAttachment3D/AudioStreamPlayer3D
@onready var PlayerAnimator := $UAL1_Standard/Armature/GeneralSkeleton/AnimationPlayer
@onready var PlayerModel := $UAL1_Standard
@onready var PlayerModelMannequin := $UAL1_Standard/Armature/GeneralSkeleton/Mannequin
@onready var BloodShader: ShaderMaterial = $UAL1_Standard/Armature/GeneralSkeleton/Mannequin.get_surface_override_material(0).get_next_pass()
@onready var LookAt3D : LookAtModifier3D = $UAL1_Standard/Armature/GeneralSkeleton/LookAtModifier3D

enum PLAYER_STATE {IDLE,WALKING,RUNNING,FALLING}
var Current_Player_State : PLAYER_STATE = PLAYER_STATE.IDLE

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var mouse_sens = ProjectSettings.get_setting("Player/Mouse_sensitivity")
var controller_sens = ProjectSettings.get_setting("Player/Controller_sensitivity")

var speed = walk_speed
var IsLightOn = false
var IsCrouched = false
var IsRunning = false
var IsPaused = false
var normal_fov:float  = ProjectSettings.get_setting("Player/FOV")
var run_fov: float = normal_fov + 10
var crouch_fov: float = normal_fov - 15

var CameraInputDirection := Vector2.ZERO
var Rotation_input := Vector2.ZERO

func _ready():
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	Player_Health = Player_Health
	PlayerAnimator.playback_default_blend_time = Animation_Blend_Speed
	bake_rest_positions_to_custom0(PlayerModelMannequin)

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

func _physics_process(delta: float) -> void:
	actions_Handler(delta)
	LookAt3D.target_node = Camera.get_path()
	CameraPivot.rotation.x += CameraInputDirection.y * delta
	CameraPivot.rotation.x += deg_to_rad(Rotation_input.y * delta)
	
	CameraPivot.rotation.x = clamp(CameraPivot.rotation.x, deg_to_rad(-90), deg_to_rad(90))
	
	CameraPivot.rotation.y -= CameraInputDirection.x * delta
	CameraPivot.rotation.y -= deg_to_rad(Rotation_input.y * delta)
	
	
	CameraInputDirection = Vector2.ZERO
	Rotation_input = Vector2.ZERO
	
	match Current_Player_State:
		PLAYER_STATE.WALKING:
			PlayerAnimator.play("Global/Walk")
		PLAYER_STATE.IDLE:
			PlayerAnimator.play("Global/Idle")
		PLAYER_STATE.RUNNING:
			PlayerAnimator.play("Global/Sprint")
	
	move_and_slide()

func actions_Handler(delta):
	var Input_Vect := Input.get_vector("Move_Left","Move_Right","Move_Forward","Move_Backward")
	var Direction = Vector3(Camera.global_transform.basis * Vector3(Input_Vect.x, 0, Input_Vect.y)).normalized()

	if is_on_floor():
		velocity = velocity.move_toward(Direction * speed * Input_Vect.length(), acceleration * delta)
	else:
		velocity.y -= gravity * delta
		
	if Direction.length() > 0.2:
		var last_Direction = Direction
		PlayerModel.global_rotation.y = lerp_angle(PlayerModel.global_rotation.y, Vector3.BACK.signed_angle_to(last_Direction, Vector3.UP), 5 * delta)
	
	var Ground_Speed := velocity.length()
	
	if Ground_Speed > 0.2:
		Current_Player_State = PLAYER_STATE.WALKING
	else:
		Current_Player_State = PLAYER_STATE.IDLE
	if IsRunning:
		Current_Player_State = PLAYER_STATE.RUNNING
	
	if Input.is_action_pressed("Action_Interact") and !!Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		
	if Input.is_action_pressed("Action_Sprint") and Can_Run:
		IsRunning = true
		speed = run_speed
	if Input.is_action_just_released("Action_Sprint") and Can_Run:
		IsRunning = false
		speed = walk_speed
	
	if Input.is_action_just_pressed("Game_Pause"):
		if IsPaused:
			IsPaused = false
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		else:
			IsPaused = true
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	
	if Input.is_action_just_pressed("Camera_ZoomIn") and Debug_Mode:
		Sping_Camera_Length -= 0.1
	
	if Input.is_action_just_pressed("Camera_ZoomOut") and Debug_Mode:
		Sping_Camera_Length += 0.1
	
	if Input.is_action_just_pressed("Damage") and Debug_Mode:
		Player_Health -= 10
		print(Player_Health)
	
	if Input.is_action_just_pressed("Heal") and Debug_Mode:
		Player_Health += 10
		print(Player_Health)
	
	if Input.is_action_just_pressed("Action_Flashlight") and Can_Use_Light:
		if IsLightOn:
			Flashlight_audio.play()
			IsLightOn = false
			Flashlight.light_energy = 0
		else:
			Flashlight_audio.play()
			IsLightOn = true
			Flashlight.light_energy = flashlight_Intensity

func Set_Spring_Camera_Length(value) -> void:
	if SpringCamera:
		print(value)
		SpringCamera.spring_length = value

func Set_Blood_Coverage(value) -> void:
	var ChangedAmount = 1 - (value / 100)
	if BloodShader:
		BloodShader.set_shader_parameter("blood_amount", clamp(ChangedAmount, 0, 1))

func bake_rest_positions_to_custom0(mesh_inst: MeshInstance3D) -> void:
	if not mesh_inst.mesh:
		return
		
	var old_mesh := mesh_inst.mesh
	var new_mesh := ArrayMesh.new()
	
	# Preserve blend shapes if the model has any
	if old_mesh is ArrayMesh:
		for i in range(old_mesh.get_blend_shape_count()):
			new_mesh.add_blend_shape(old_mesh.get_blend_shape_name(i))
		new_mesh.blend_shape_mode = old_mesh.blend_shape_mode
	
	for surface_idx in range(old_mesh.get_surface_count()):
		var arrays := old_mesh.surface_get_arrays(surface_idx)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		
		# Pack rest-pose XYZ into CUSTOM0
		var custom0 := PackedFloat32Array()
		custom0.resize(vertices.size() * 4)
		for i in range(vertices.size()):
			var v := vertices[i]
			custom0[i * 4 + 0] = v.x
			custom0[i * 4 + 1] = v.y
			custom0[i * 4 + 2] = v.z
			custom0[i * 4 + 3] = 1.0
			
		arrays[Mesh.ARRAY_CUSTOM0] = custom0
		
		var blend_shapes := old_mesh.surface_get_blend_shape_arrays(surface_idx)
		var format := Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		
		var mat := old_mesh.surface_get_material(surface_idx)
		new_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, blend_shapes, {}, format)
		if mat:
			new_mesh.surface_set_material(surface_idx, mat)
			
	mesh_inst.mesh = new_mesh


#func _input(event):
#	if event is InputEventMouseMotion:
#		CameraPivot.rotation.x += CameraInputDirection.relative.y * mouse_sens
#		CameraPivot.rotation.x = clamp(CameraPivot.rotation.x, deg_to_rad(-90), deg_to_rad(90))
#		CameraPivot.rotation.y -= CameraInputDirection.relative.x * mouse_sens
