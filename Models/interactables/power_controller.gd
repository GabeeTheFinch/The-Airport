extends Node3D

@onready var interact_label: Label3D = $Label3D
@onready var interact_range: Area3D = $InteractRange
@onready var interact_range_shape: CollisionShape3D = $InteractRange/CollisionShape3D
@export var Can_Interact: bool = true
@export var interact_text: String = "E to interact"
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	interact_range.body_entered.connect(AreaEntered)
	interact_range.body_exited.connect(AreaExited)
	pass # Replace with function body.
	
func AreaEntered(Body) -> void:
	print("entered")
	interact_label.text = interact_text
	
func AreaExited(Body) -> void:
	print("exited")
	interact_label.text = ""
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
