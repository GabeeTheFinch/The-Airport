extends Node3D

@export var InteractText : String = "E to take"
@export var Item : ItemComponent
var Character : PlayerCharacter

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$InteractableComponent.InteractLabel.text = InteractText
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_interactable_component_interacted() -> void:
	Character.Controller_Component.Can_Use_Light = true
	GiveFlashLight()
	hide()
	queue_free()
	pass # Replace with function body.


func _on_interactable_component_player_in(Player: PlayerCharacter) -> void:
	Character = Player
	pass # Replace with function body.


func _on_interactable_component_player_out(Player: PlayerCharacter) -> void:
	Character = null
	pass # Replace with function body.

func GiveFlashLight() -> void:
	Character.Inventory_Component.AddItem(Item)
	Character.Controller_Component.Can_Use_Light = true
