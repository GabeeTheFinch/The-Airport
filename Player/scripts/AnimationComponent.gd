class_name AnimationComponent extends Node

@export var Animator : AnimationPlayer
@export var AnimatorTree : AnimationTree
@export var Camera : Camera3D
@export var LookAt3D : LookAtModifier3D
@export var Animation_Blend_Speed : float = 0.5 :
	set(value):
		Animation_Blend_Speed = value
		Animator.playback_default_blend_time = Animation_Blend_Speed
		pass

enum STATE {IDLE,WALKING,RUNNING,FALLING}
var Current_Player_State : STATE = STATE.IDLE

signal StateChanged(state)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	LookAt3D.target_node = Camera.get_path()
	match Current_Player_State:
		STATE.WALKING:
			Animator.play("Global/Walk")
			StateChanged.emit(STATE.WALKING)
		STATE.IDLE:
			Animator.play("Global/Idle")
			StateChanged.emit(STATE.IDLE)
		STATE.RUNNING:
			Animator.play("Global/Sprint")
			StateChanged.emit(STATE.RUNNING)
