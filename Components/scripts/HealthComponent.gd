class_name HealthComponent extends Node

@export var Health: float = 100 :
	set(value):
		Health = clamp(value, 0, Max_Health)
		print(Health)
		if Health == 0:
			Died.emit()

@export var Max_Health: float = 100
@export var Entity_Model: MeshInstance3D

signal Damaged(DamageTaken)
signal Healed(HealAmount)
signal Died()
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Health = Health
	#bake_rest_positions_to_custom0(Entity_Model)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func Damage(value) -> void:
	Health -= value
	Damaged.emit(value)

func Heal(value) -> void:
	Health += value
	Healed.emit(value)
