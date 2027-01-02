extends Node3D
@export var OpenText : String = "E to Open"
@export var CloseText : String = "E to Close"
@export var IsLocked : bool = false
@export var IsPowerOn : bool = false
@export var NeedsPower : bool = false
@export var Interactable : InteractableComponent
@onready var Animator : AnimationPlayer = $AnimationPlayer

var IsOpen : bool = false
var CanInteract : bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Interactable.InteractLabel.text = OpenText
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_interactable_component_player_in(Player: PlayerCharacter) -> void:
	pass # Replace with function body.


func _on_interactable_component_player_out(Player: PlayerCharacter) -> void:
	pass # Replace with function body.

func _on_interactable_component_interacted() -> void:
	if CanInteract :
		if not IsLocked and not NeedsPower :
			if IsOpen :
				CloseDoor()
			else :
				OpenDoor()
		if NeedsPower and IsPowerOn :
			if IsOpen :
				CloseDoor()
			else :
				OpenDoor()
	

func OpenDoor() -> void:
	Interactable.InteractLabel.text = ""
	CanInteract = false
	Animator.play("Open")
	await Animator.animation_finished
	Interactable.InteractLabel.text = CloseText
	IsOpen = true
	CanInteract = true
	
func CloseDoor() -> void:
	Interactable.InteractLabel.text = ""
	CanInteract = false
	Animator.play("Close")
	await Animator.animation_finished
	Interactable.InteractLabel.text = OpenText
	IsOpen = false
	CanInteract = true
