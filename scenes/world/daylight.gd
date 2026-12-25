class_name Daylight
extends Node
## Moves the sun and changes sky, haze and bounce light with the clock. After sunset the same lamp becomes the moon.

## Per moment: sun height and direction in degrees, colours, and strengths. Between two moments everything blends.
const MOMENTS: Array[Dictionary] = [
	{"hour": 4.0, "height": 40.0, "side": -100.0, "sun": Color(0.50, 0.64, 1.0), "power": 0.38, "top": Color(0.016, 0.028, 0.095), "horizon": Color(0.065, 0.085, 0.20),
		"cloud": Color(0.09, 0.11, 0.23), "haze": Color(0.11, 0.14, 0.28), "thick": 0.008, "bounce": 1.5, "sky": 1.2, "stars": 1.0, "bright": 1.6, "fill": 0.21, "disc": 0.0, "cloudy": 0.25},
	{"hour": 5.0, "height": 34.0, "side": -96.0, "sun": Color(0.50, 0.64, 1.0), "power": 0.34, "top": Color(0.022, 0.040, 0.130), "horizon": Color(0.12, 0.12, 0.26),
		"cloud": Color(0.13, 0.14, 0.28), "haze": Color(0.13, 0.16, 0.30), "thick": 0.011, "bounce": 1.5, "sky": 1.2, "stars": 0.8, "bright": 1.6, "fill": 0.22, "disc": 0.0, "cloudy": 0.5},
	{"hour": 5.8, "height": 30.0, "side": -94.0, "sun": Color(0.55, 0.66, 1.0), "power": 0.0, "top": Color(0.10, 0.20, 0.42), "horizon": Color(0.86, 0.52, 0.46),
		"cloud": Color(0.80, 0.46, 0.46), "haze": Color(0.44, 0.42, 0.52), "thick": 0.016, "bounce": 2.8, "sky": 0.62, "stars": 0.10, "bright": 1.75, "fill": 0.34, "disc": 0.0, "cloudy": 1.0},
	{"hour": 5.81, "height": 3.0, "side": 168.0, "sun": Color(1.0, 0.56, 0.38), "power": 0.0, "top": Color(0.10, 0.20, 0.42), "horizon": Color(0.86, 0.52, 0.46),
		"cloud": Color(0.80, 0.46, 0.46), "haze": Color(0.44, 0.42, 0.52), "thick": 0.016, "bounce": 2.8, "sky": 0.62, "stars": 0.10, "bright": 1.75, "fill": 0.34, "disc": 1.0, "cloudy": 1.0},
	{"hour": 6.6, "height": 14.0, "side": 162.0, "sun": Color(1.0, 0.76, 0.52), "power": 2.3, "top": Color(0.12, 0.40, 0.74), "horizon": Color(1.0, 0.80, 0.62),
		"cloud": Color(1.0, 0.78, 0.66), "haze": Color(0.96, 0.80, 0.68), "thick": 0.015, "bounce": 2.3, "sky": 0.95, "stars": 0.0, "bright": 1.05, "fill": 0.32, "disc": 1.0, "cloudy": 1.0},
	{"hour": 9.0, "height": 42.0, "side": 146.0, "sun": Color(1.0, 0.93, 0.80), "power": 2.7, "top": Color(0.07, 0.40, 0.82), "horizon": Color(0.80, 0.90, 0.96),
		"cloud": Color(1.0, 0.98, 0.95), "haze": Color(0.86, 0.90, 0.92), "thick": 0.005, "bounce": 2.0, "sky": 1.0, "stars": 0.0, "bright": 0.72, "fill": 0.30, "disc": 1.0, "cloudy": 0.9},
	{"hour": 12.5, "height": 64.0, "side": 90.0, "sun": Color(1.0, 0.97, 0.90), "power": 3.0, "top": Color(0.05, 0.38, 0.84), "horizon": Color(0.78, 0.90, 0.98),
		"cloud": Color(1.0, 1.0, 1.0), "haze": Color(0.86, 0.92, 0.95), "thick": 0.004, "bounce": 2.0, "sky": 1.0, "stars": 0.0, "bright": 0.66, "fill": 0.30, "disc": 1.0, "cloudy": 0.9},
	{"hour": 15.5, "height": 46.0, "side": 34.0, "sun": Color(1.0, 0.92, 0.74), "power": 3.0, "top": Color(0.06, 0.43, 0.84), "horizon": Color(0.92, 0.88, 0.76),
		"cloud": Color(1.0, 0.96, 0.88), "haze": Color(0.92, 0.88, 0.76), "thick": 0.005, "bounce": 2.0, "sky": 1.0, "stars": 0.0, "bright": 0.74, "fill": 0.30, "disc": 1.0, "cloudy": 1.0},
	{"hour": 17.5, "height": 24.0, "side": 14.0, "sun": Color(1.0, 0.82, 0.54), "power": 2.9, "top": Color(0.06, 0.46, 0.84), "horizon": Color(1.0, 0.80, 0.52),
		"cloud": Color(1.0, 0.90, 0.78), "haze": Color(0.96, 0.82, 0.60), "thick": 0.008, "bounce": 2.1, "sky": 1.0, "stars": 0.0, "bright": 0.92, "fill": 0.3, "disc": 1.0, "cloudy": 1.0},
	{"hour": 18.2, "height": 9.0, "side": 9.0, "sun": Color(1.0, 0.68, 0.38), "power": 2.4, "top": Color(0.13, 0.25, 0.62), "horizon": Color(1.0, 0.71, 0.46),
		"cloud": Color(1.0, 0.58, 0.40), "haze": Color(0.96, 0.66, 0.46), "thick": 0.012, "bounce": 2.5, "sky": 0.9, "stars": 0.0, "bright": 1.2, "fill": 0.36, "disc": 1.0, "cloudy": 1.0},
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
## The same sun without shadows, only for the mirrors in the water: shadows cannot be seen in ripples, and cost 2 ms.
var _sun_in_water: DirectionalLight3D
@onready var _fill: DirectionalLight3D = get_node("../Fill")
@onready var _air: Environment = (get_node("../WorldEnvironment") as WorldEnvironment).environment


func _ready() -> void:
	_sun_in_water = _sun.duplicate()
	_sun_in_water.name = "SunInWater"
	_sun_in_water.shadow_enabled = false
	_sun_in_water.layers = Water.ONLY_MIRROR
	_sun_in_water.light_bake_mode = Light3D.BAKE_DISABLED
	_sun.layers = 2
	_sun.add_sibling.call_deferred(_sun_in_water)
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
	for sun: DirectionalLight3D in [_sun, _sun_in_water]:
		sun.rotation = Vector3(-deg_to_rad(now.height), PI - deg_to_rad(now.side), 0)
		sun.light_color = now.sun
		sun.light_energy = now.power
		sun.visible = now.power > 0.01
	_fill.light_energy = now.fill
	_air.fog_light_color = now.haze
	_air.volumetric_fog_albedo = (now.haze as Color).lerp(Color.WHITE, 0.35)
	_air.volumetric_fog_density = now.thick
	_air.sdfgi_energy = now.bounce
	_air.tonemap_exposure = now.bright
	_air.background_energy_multiplier = now.sky
	Materials.great_tower().set_shader_parameter("haze", now.haze)
	var sky := _air.sky.sky_material as ShaderMaterial
	sky.set_shader_parameter("top", now.top)
	sky.set_shader_parameter("horizon", now.horizon)
	sky.set_shader_parameter("cloud", now.cloud)
	sky.set_shader_parameter("stars", now.stars)
	sky.set_shader_parameter("disc", now.disc)
	sky.set_shader_parameter("cloudy", now.cloudy)
	sky.set_shader_parameter("drift", hour * 0.35)
	RenderingServer.global_shader_parameter_set("night", TimeManager.night())
	RenderingServer.global_shader_parameter_set("lamps", TimeManager.lamps())
