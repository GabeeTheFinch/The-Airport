extends Node3D

@export var IsLocked = false
@export var IsPowerOn = false
@onready var Animator = $AnimationPlayer

func _on_detector_body_entered(body) -> void:
	Open_Door()


func _on_detector_body_exited(body) -> void:
	Close_Door()

func Open_Door():
	if !IsLocked and IsPowerOn:
		Animator.play("Open")

func Close_Door():
	if IsPowerOn:
		Animator.play("Close")
