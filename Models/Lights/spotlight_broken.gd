extends SpotLight3D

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
@onready var BaseOmniLight := $OmniLight3D
@onready var BaseOmniIntensity = BaseOmniLight.light_energy
var LIGHT_STATE: float = 1
var T: float = 0.0
var OldState
var Old_MAX_ON 
var Old_MIN_ON 
var Old_Max_Off
var Old_MIN_Off

func _ready():
	set_process(IsBroken)
	OldState = IsBroken
	Old_MAX_ON = MAX_ON_TIME
	Old_MIN_ON = MIN_ON_TIME
	Old_Max_Off = MAX_OFF_TIME
	Old_MIN_Off = MIN_ON_TIME
	BaseOmniLight.light_color = light_color

func _process(delta):
	T += delta
	var RandomOFFtime := randf_range(MIN_OFF_TIME, MAX_OFF_TIME)
	var RandomONtime := randf_range(MIN_ON_TIME, MAX_ON_TIME)
	
	if LIGHT_STATE == 1 and T >= RandomONtime:
		LIGHT_STATE = 0
		T = 0.0
		light_energy = 0
		BaseOmniLight.light_energy = 0
	elif LIGHT_STATE == 0 and T >= RandomOFFtime:
		LIGHT_STATE = 1
		T = 0.0
		light_energy = LightIntensity
		BaseOmniLight.light_energy = BaseOmniIntensity

func Raid_Start():
	MIN_OFF_TIME = 0.1
	MAX_OFF_TIME = 0.5
	
	MIN_ON_TIME = 0.1
	MAX_ON_TIME = 1.2
	
	IsBroken = true

func Raid_Stop():
	IsBroken = OldState
	MIN_OFF_TIME = Old_MIN_Off
	MAX_OFF_TIME = Old_Max_Off
	
	MIN_ON_TIME = Old_MIN_ON
	MAX_ON_TIME = Old_MAX_ON
	light_energy = LightIntensity
	BaseOmniLight.light_energy = BaseOmniIntensity
