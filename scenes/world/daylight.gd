class_name Daylight
extends Node
## Moves the sun and changes sky, haze and bounce light with the clock. After sunset the same lamp becomes the moon.

## Per moment: sun height and direction in degrees, colours, and strengths. Between two moments everything blends.
const MOMENTS: Array[Dictionary] = [
	{"hour": 17.5, "height": 24.0, "side": 14.0, "sun": Color(1.0, 0.82, 0.54), "power": 2.9, "top": Color(0.06, 0.46, 0.84), "horizon": Color(1.0, 0.80, 0.52),
		"cloud": Color(1.0, 0.90, 0.78), "haze": Color(0.96, 0.82, 0.60), "thick": 0.006, "bounce": 2.1, "sky": 1.0, "stars": 0.0, "bright": 0.92, "fill": 0.3, "disc": 1.0, "cloudy": 1.0},
	{"hour": 18.2, "height": 9.0, "side": 9.0, "sun": Color(1.0, 0.68, 0.38), "power": 2.4, "top": Color(0.13, 0.25, 0.62), "horizon": Color(1.0, 0.71, 0.46),
		"cloud": Color(1.0, 0.58, 0.40), "haze": Color(0.96, 0.66, 0.46), "thick": 0.010, "bounce": 2.5, "sky": 0.9, "stars": 0.0, "bright": 1.2, "fill": 0.36, "disc": 1.0, "cloudy": 1.0},
	{"hour": 18.7, "height": 2.0, "side": 6.0, "sun": Color(1.0, 0.50, 0.30), "power": 0.0, "top": Color(0.10, 0.25, 0.46), "horizon": Color(0.92, 0.66, 0.42),
		"cloud": Color(0.92, 0.58, 0.44), "haze": Color(0.44, 0.46, 0.50), "thick": 0.012, "bounce": 3.2, "sky": 0.62, "stars": 0.12, "bright": 1.75, "fill": 0.34, "disc": 1.0, "cloudy": 1.0},
	{"hour": 18.71, "height": 38.0, "side": -128.0, "sun": Color(0.55, 0.68, 1.0), "power": 0.0, "top": Color(0.10, 0.25, 0.46), "horizon": Color(0.92, 0.66, 0.42),
		"cloud": Color(0.92, 0.58, 0.44), "haze": Color(0.44, 0.46, 0.50), "thick": 0.012, "bounce": 3.2, "sky": 0.62, "stars": 0.12, "bright": 1.75, "fill": 0.34, "disc": 1.0, "cloudy": 1.0},
	{"hour": 19.4, "height": 44.0, "side": -132.0, "sun": Color(0.52, 0.66, 1.0), "power": 0.42, "top": Color(0.030, 0.050, 0.150), "horizon": Color(0.13, 0.14, 0.30),
		"cloud": Color(0.17, 0.19, 0.36), "haze": Color(0.16, 0.19, 0.36), "thick": 0.010, "bounce": 1.5, "sky": 1.25, "stars": 0.8, "bright": 1.55, "fill": 0.24, "disc": 1.0, "cloudy": 0.8},
	{"hour": 21.5, "height": 56.0, "side": -140.0, "sun": Color(0.50, 0.64, 1.0), "power": 0.38, "top": Color(0.016, 0.028, 0.095), "horizon": Color(0.065, 0.085, 0.20),
		"cloud": Color(0.09, 0.11, 0.23), "haze": Color(0.11, 0.14, 0.28), "thick": 0.008, "bounce": 1.5, "sky": 1.2, "stars": 1.0, "bright": 1.6, "fill": 0.21, "disc": 0.0, "cloudy": 0.18},
]

@onready var _sun: DirectionalLight3D = get_node("../Sun")
@onready var _fill: DirectionalLight3D = get_node("../Fill")
@onready var _air: Environment = (get_node("../WorldEnvironment") as WorldEnvironment).environment


func _ready() -> void:
	TimeManager.changed.connect(show_hour)
	show_hour(TimeManager.hour)


func show_hour(hour: float) -> void:
	var next := 1
	while next < MOMENTS.size() - 1 and MOMENTS[next].hour < hour:
		next += 1
	var a := MOMENTS[next - 1]
	var b := MOMENTS[next]
	var t := clampf((hour - a.hour) / (b.hour - a.hour), 0.0, 1.0)
	var now := {}
	for key: String in a:
		now[key] = lerp(a[key], b[key], t)
	_sun.rotation = Vector3(-deg_to_rad(now.height), PI - deg_to_rad(now.side), 0)
	_sun.light_color = now.sun
	_sun.light_energy = now.power
	_sun.visible = now.power > 0.01
	_fill.light_energy = now.fill
	_air.fog_light_color = now.haze
	_air.volumetric_fog_albedo = (now.haze as Color).lerp(Color.WHITE, 0.35)
	_air.volumetric_fog_density = now.thick
	_air.sdfgi_energy = now.bounce
	_air.tonemap_exposure = now.bright
	_air.background_energy_multiplier = now.sky
	var sky := _air.sky.sky_material as ShaderMaterial
	sky.set_shader_parameter("top", now.top)
	sky.set_shader_parameter("horizon", now.horizon)
	sky.set_shader_parameter("cloud", now.cloud)
	sky.set_shader_parameter("stars", now.stars)
	sky.set_shader_parameter("disc", now.disc)
	sky.set_shader_parameter("cloudy", now.cloudy)
	sky.set_shader_parameter("drift", hour * 0.35)
	RenderingServer.global_shader_parameter_set("night", TimeManager.night())
