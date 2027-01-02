extends Node3D

@onready var interact_label: Label3D = $Label3D
@onready var interact_range: Area3D = $InteractRange
@onready var interact_range_shape: CollisionShape3D = $InteractRange/CollisionShape3D
@export var GoodSound : AudioStreamPlayer3D
@export var Can_Interact: bool = true
@export var interact_text: String = "E to interact"
@export var Item : ItemComponent

var PowerIsOn : bool = false
var IsIn : bool = false
var FlashlightGiven : bool = false
var Character : PlayerCharacter

signal Interacted
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	interact_range.body_entered.connect(AreaEntered)
	interact_range.body_exited.connect(AreaExited)
	pass # Replace with function body.
	
func AreaEntered(Body) -> void:
	if Body is PlayerCharacter :
		print("entered")
		IsIn = true
		interact_label.text = interact_text
		Character = Body
	else :
		pass

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("Action_Use") and IsIn :
		Interacted.emit()
		if PowerIsOn :
			TurnOff()
		else :
			TurnOn()
		if not FlashlightGiven and Item:
			var Newitem = Item.duplicate()
			#Character.Inventory_Component.SubViewPortItem.add_child(Newitem)
			Character.Inventory_Component.AddItem(Newitem)
			Character.Controller_Component.Can_Use_Light = true
			FlashlightGiven = true
			pass
		print("INTERACTED")

func TurnOff():
	#BadSound.play()
	get_tree().set_group("Power_Lights", "visible", false)
	get_tree().call_group("Power_Sounds", "stop")
	get_tree().set_group("Power_Doors", "IsPowerOn", false)
	PowerIsOn = false

func TurnOn():
	if GoodSound :
		GoodSound.play()
	get_tree().set_group("Power_Lights", "visible", true)
	get_tree().call_group("Power_Sounds", "play")
	get_tree().set_group("Power_Doors", "IsPowerOn", true)
	PowerIsOn = true

func AreaExited(Body) -> void:
	print("exited")
	IsIn = false
	interact_label.text = ""
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
