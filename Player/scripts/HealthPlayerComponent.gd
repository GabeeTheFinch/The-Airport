class_name HealthPlayerComponent extends Node

@export var Health: float = 100 :
	set(value):
		Health = clamp(value, 0, Max_Health)
		print(Health)
		if Health == 0:
			Died.emit()
		Set_Blood_Coverage(value)
@export var Max_Health: float = 100
@export var Entity_Model: MeshInstance3D
@export var BloodShader: ShaderMaterial
@export var BloodParticle1: GPUParticles3D
@export var BloodParticle2: GPUParticles3D
@export var BloodParticle3: GPUParticles3D
@export var BloodParticle4: GPUParticles3D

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
	
func Set_Blood_Coverage(value) -> void:
	var ChangedAmount = 1 - (value / 100)
	if Entity_Model:
		Entity_Model.get_surface_override_material(0).get_next_pass().set_shader_parameter("blood_amount", clamp(ChangedAmount, 0, 0.9))
		
		if Health > 80:
			BloodParticle1.emitting = true
			BloodParticle2.emitting = false
			BloodParticle3.emitting = false
			BloodParticle4.emitting = false
		if Health <= 80:
			BloodParticle1.emitting = true
			BloodParticle2.emitting = true
			BloodParticle3.emitting = false
			BloodParticle4.emitting = false
		if Health <= 50:
			BloodParticle1.emitting = true
			BloodParticle2.emitting = true
			BloodParticle3.emitting = true
			BloodParticle4.emitting = false
		if Health <= 50:
			BloodParticle1.emitting = true
			BloodParticle2.emitting = true
			BloodParticle3.emitting = true
			BloodParticle4.emitting = true
			
		print("blooding")

func Damage(value) -> void:
	Health -= value
	Damaged.emit(value)

func Heal(value) -> void:
	Health += value
	Healed.emit(value)
