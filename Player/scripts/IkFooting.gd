@tool
extends Node3D
class_name IKFooting

@export var Skeleton : Skeleton3D 
@export var Left_Foot_Target: Marker3D 
@export var Right_Foot8target: Marker3D 
@export var ray_length: float = 1
@export var foot_offset: float = 0.12  # ankle height above ground

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	Solve_Foot(Left_Foot_Target)
	Solve_Foot(Right_Foot8target)
	pass

func Solve_Foot(target: Node3D) -> void:
	var space := get_world_3d().direct_space_state
	var from := target.global_position + Vector3.UP * ray_length
	var to := target.global_position + Vector3.DOWN * ray_length
	
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collide_with_areas = false
	var hit := space.intersect_ray(query)
	
	if hit:
		target.global_position = hit.position + Vector3.UP * foot_offset
		var normal: Vector3 = hit.normal
		var basisT := Basis()
		basisT.y = normal
		basisT.x = target.global_basis.x.slide(normal).normalized()
		basisT.z = basisT.x.cross(basisT.y).normalized()
		target.global_basis = basisT.orthonormalized()
	pass
