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
@onready var Music : AudioStreamPlayer = $Music
@onready var ButtonSound : AudioStreamPlayer = $ButtonSound
@onready var SubViewPortItem : SubViewport = $ItemVisualContainer/SubViewportContainer/SubViewport
@onready var ErrorModel : Node3D = $ItemVisualContainer/SubViewportContainer/SubViewport/ERROR
@export var InventoryItems : Array[ItemComponent] = []

var CanSwitch : bool = true
signal ItemAdded(Item)

var IsOpen = false :
	set(value) :
		IsOpen = value
		set_process(value)
		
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
			CanOpen = false
			await InterfaceComponent.fadeIn(0.5)
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
			IsOpen = false
			get_tree().paused = false
			FaceLight.light_energy = 0
			ItemLight.light_energy = 0
			visible = false
			var tween = create_tween()
			tween.tween_property(Music,"volume_db", -80, 0.5)
			await InterfaceComponent.fadeOut(0.5)
			Music.stop()
			CanOpen = true
		else:
			CanOpen = false
			await InterfaceComponent.fadeIn(1)
			Music.play()
			visible = true
			get_tree().paused = true
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
			FaceLight.light_energy = 1
			ItemLight.light_energy = 6
			IsOpen = true
			HealthValue.text = str(Player.Health_Component.Health)
			await InterfaceComponent.fadeOut(1)
			var tween = create_tween()
			tween.tween_property(Music,"volume_db", -10, 5)
			await tween.finished
			CanOpen = true
	if Input.is_action_just_pressed("Action_Jump") and visible and CanSwitch :
		Next()

func AddItem(Item : ItemComponent) -> void:
	var NewItem = Item.duplicate()
	var NewModel = NewItem.ItemModel.duplicate()
	InventoryItems.append(NewItem)
	SubViewPortItem.add_child(NewItem)
	NewItem.add_child(NewModel)
	NewItem.ItemModel = NewModel
	
	NewModel.set_layer_mask_value(1, false)
	NewModel.set_layer_mask_value(9, true)
	NewModel.rotation.z += 15
	
	if CheckModel(NewItem) :
		print("wowzie")
		
	ItemAdded.emit(NewItem)
	NewItem.ItemModel.hide()
	pass

func Load() -> void:
	CheckModel(InventoryItems[current])
	InventoryItems[current].ItemModel.show()
	ItemName.text = InventoryItems[current].ItemName
	ItemDesc.text = InventoryItems[current].ItemDesc

func CheckModel(Item : ItemComponent):
	if not Item.ItemModel:
		var DebugModel = ErrorModel.duplicate()
		Item.add_child(DebugModel)
		Item.ItemModel = DebugModel
		return false
	else :
		return true

func Next() -> void:
	ButtonSound.play()
	CanSwitch = false
	await MoveOut(0.1)
	InventoryItems[current].ItemModel.hide()
	current += 1
	if current < InventoryItems.size() :
		CheckModel(InventoryItems[current])
		InventoryItems[current].ItemModel.show()
		ItemName.text = InventoryItems[current].ItemName
		ItemDesc.text = InventoryItems[current].ItemDesc
	else :
		current = 0
		InventoryItems[current].ItemModel.show()
		ItemName.text = InventoryItems[current].ItemName
		ItemDesc.text = InventoryItems[current].ItemDesc
	await MoveIn(1)
	CanSwitch = true
	pass

func MoveIn(duration: float) -> void:
	var tween = create_tween()
	tween.tween_property(ItemVisualContainer,"scale", Vector2(1.0,1.0), duration)
	await tween.finished

func MoveOut(duration: float) -> void:
	var tween = create_tween()
	tween.tween_property(ItemVisualContainer,"scale", Vector2(0.0,0.0), duration)
	await tween.finished
