extends Control

@export var ButtonClick : AudioStreamPlayer2D
@export var GoodButtonClick : AudioStreamPlayer2D
var Zone1 = "uid://bkr1sdyy6js2o"
var Zone2 = "uid://6kj8tdp7cr8"
var ZoneOld = "uid://c6qc0x2e23vlc"


func _on_zone_entrance_pressed() -> void:
	GoodButtonClick.play()
	InterfaceComponent.change_scene(Zone1, 1)


func _on_zone_hotel_pressed() -> void:
	GoodButtonClick.play()
	InterfaceComponent.change_scene(Zone2, 1)


func _on_zone_old_pressed() -> void:
	GoodButtonClick.play()
	InterfaceComponent.change_scene(ZoneOld, 1)
