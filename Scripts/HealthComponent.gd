class_name HealthComponent extends Node


@export var Health: float = 100 :
	set(value):
		Health = clamp(value, 0, Max_Health)
		print(Health)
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
