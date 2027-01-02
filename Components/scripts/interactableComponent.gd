class_name InteractableComponent extends Area3D

@onready var InteractLabel : Label3D = $InteractLabel
var IsIn : bool = false

signal PlayerIn(Player : PlayerCharacter)
signal PlayerOut(Player : PlayerCharacter)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_body_entered(body: Node3D) -> void:
	if body is PlayerCharacter :
		print("entered")
		print(InteractLabel.text)
		IsIn = true
		InteractLabel.show()
		PlayerIn.emit(body)
	else :
		pass


func _on_body_exited(body: Node3D) -> void:
	if body is PlayerCharacter :
		print("exited")
		InteractLabel.hide()
		IsIn = false
		PlayerOut.emit(body)
	pass # Replace with function body.
