extends Control

@export var ButtonClick : AudioStreamPlayer2D
@export var GoodButtonClick : AudioStreamPlayer2D
var Zone1 = "res://Levels/Zone1_blocky.tscn"
var Testing = "res://Levels/map_player_testing.tscn"
var Node3DM = "res://Levels/node_3d.tscn"


func _on_zone_1_pressed():
	GoodButtonClick.play()
	InterfaceComponent.change_scene(Zone1, 1)


func _on_testing_pressed():
	GoodButtonClick.play()
	InterfaceComponent.change_scene(Testing, 1)


func _on_node_3d_pressed():
	GoodButtonClick.play()
	InterfaceComponent.change_scene(Node3DM, 1)
