extends Node3D

@onready var interact_label: Label3D = $Label3D
@onready var interact_range: Area3D = $InteractRange
@onready var interact_range_shape: CollisionShape3D = $InteractRange/CollisionShape3D
@export var OffText : String = "E to turn off"
@export var OnText : String = "E to turn on"
@export var InteractComponent : InteractableComponent
@export var GoodSound : AudioStreamPlayer3D
@export var Can_Interact: bool = true
#@export var interact_text: String = "E to interact"
@export var Item : ItemComponent

var PowerIsOn : bool = false
var IsIn : bool = false
var FlashlightGiven : bool = false
var Character : PlayerCharacter

signal Interacted
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if PowerIsOn :
		TurnOn()
	else :
		TurnOff()
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("Action_Use") and InteractComponent.IsIn :
		Interact()

func Interact() -> void:
	Interacted.emit()
	if PowerIsOn :
		TurnOff()
	else :
		TurnOn()
	if not FlashlightGiven and Item:
		GiveFlashLight()
	print("INTERACTED")
	pass

func GiveFlashLight() -> void:
	var Newitem = Item.duplicate()
	Character.Inventory_Component.AddItem(Newitem)
	Character.Controller_Component.Can_Use_Light = true
	FlashlightGiven = true

func TurnOff():
	InteractComponent.InteractLabel.text = OnText
	get_tree().set_group("Power_Lights", "visible", false)
	get_tree().call_group("Power_Sounds", "stop")
	get_tree().set_group("Power_Doors", "IsPowerOn", false)
	PowerIsOn = false

func TurnOn():
	InteractComponent.InteractLabel.text = OffText
	if GoodSound :
		GoodSound.play()
	get_tree().set_group("Power_Lights", "visible", true)
	get_tree().call_group("Power_Sounds", "play")
	get_tree().set_group("Power_Doors", "IsPowerOn", true)
	PowerIsOn = true

func _on_interactable_component_player_in(Player: PlayerCharacter) -> void:
	Character = Player
	pass

func _on_interactable_component_player_out(Player: PlayerCharacter) -> void:
	Character = null
	pass # Replace with function body.
