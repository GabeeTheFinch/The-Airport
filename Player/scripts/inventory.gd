class_name InventoryComponent extends Control

@onready var AttachedCamera : Camera3D = %Camera3D
@export var CanOpen : bool = true
@export var RemoteTrans : RemoteTransform3D 
@export var Player : PlayerCharacter
@onready var HealthValue : Label = %HealthValue
@onready var ItemName : Label = %ItemName
@onready var ItemDesc : Label = %ItemDesc
@onready var FaceLight : OmniLight3D = %FaceLight
@onready var ItemLight : OmniLight3D = %ItemLight
@onready var PivotPoint : Node3D = $ItemVisualContainer/SubViewportContainer/SubViewport/PivotPoint
@onready var ItemVisualContainer : BoxContainer = $ItemVisualContainer
# Called when the node enters the scene tree for the first time.
var IsOpen = false :
	set(value) :
		IsOpen = value
		set_process(value)

@export var InventoryItems : Array[ItemComponent] = []
var current : float = 0
func _ready() -> void:
	Load()
	IsOpen = false
	visible = false
	HealthValue.text = str(Player.Player_Health)
	if AttachedCamera :
		RemoteTrans.remote_path = AttachedCamera.get_path()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	PivotPoint.rotation.y += 1.0 * delta
	pass

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("Inventory") and CanOpen :
		if visible :
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			IsOpen = false
			get_tree().paused = false
			FaceLight.light_energy = 0
			ItemLight.light_energy = 0
			visible = false
		else:
			IsOpen = true
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			get_tree().paused = true
			FaceLight.light_energy = 1
			ItemLight.light_energy = 6
			visible = true
			HealthValue.text = str(Player.Health_Component.Health)
	if Input.is_action_just_pressed("Action_Jump") and visible :
		Next()

func Load() -> void:
	InventoryItems[current].ItemModel.show()
	ItemName.text = InventoryItems[current].ItemName
	ItemDesc.text = InventoryItems[current].ItemDesc

func Next() -> void:
	await MoveOut(0.1)
	InventoryItems[current].ItemModel.hide()
	current += 1
	if current < InventoryItems.size() :
		print(current)
		InventoryItems[current].ItemModel.show()
		ItemName.text = InventoryItems[current].ItemName
		ItemDesc.text = InventoryItems[current].ItemDesc
	else :
		print("Current not existent, reseting")
		current = 0
		InventoryItems[current].ItemModel.show()
		ItemName.text = InventoryItems[current].ItemName
		ItemDesc.text = InventoryItems[current].ItemDesc
		print(current)
	MoveIn(1)
	pass

func MoveIn(duration: float) -> void:
	var tween = create_tween()
	tween.tween_property(ItemVisualContainer,"scale", Vector2(1.0,1.0), duration)
	await tween.finished

func MoveOut(duration: float) -> void:
	var tween = create_tween()
	tween.tween_property(ItemVisualContainer,"scale", Vector2(0.0,0.0), duration)
	await tween.finished
