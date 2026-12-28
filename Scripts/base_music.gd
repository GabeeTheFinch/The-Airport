extends AudioStreamPlayer3D

@export_category("SETTINGS")
@export var IsBroken: bool = false :
	set(value):
		IsBroken = value
		set_process(IsBroken)
@export var LightIntensity:float = 7
@export var MAX_OFF_TIME: float = 4
@export var MIN_OFF_TIME: float = 0
@export var MAX_ON_TIME: float = 5
@export var MIN_ON_TIME: float = 0
var MUSIC_STATE: float = 1
var T: float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_process(IsBroken)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	T += delta
	var RandomOFFtime := randf_range(MIN_OFF_TIME, MAX_OFF_TIME)
	var RandomONtime := randf_range(MIN_ON_TIME, MAX_ON_TIME)
	
	if MUSIC_STATE == 1 and T >= RandomONtime:
		MUSIC_STATE = 0
		T = 0.0
		stream_paused = true
	elif MUSIC_STATE == 0 and T >= RandomOFFtime:
		MUSIC_STATE = 1
		T = 0.0
		stream_paused = false

func Raid_Start():
	MIN_OFF_TIME = 0.1
	MAX_OFF_TIME = 0.2
	
	MIN_ON_TIME = 0
	MAX_ON_TIME = 1.2
	
	IsBroken = true

func Raid_Stop():
	IsBroken = false
	stream_paused = false
