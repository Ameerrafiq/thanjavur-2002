extends Node3D
## The whole town. Switches on the smoothing of the picture, because the project setting for it is not applied at the start.


func _ready() -> void:
	var device := RenderingServer.get_rendering_device()
	var temporal := device != null and device.has_feature(RenderingDevice.SUPPORTS_METALFX_TEMPORAL)
	get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_METALFX_TEMPORAL if temporal else Viewport.SCALING_3D_MODE_FSR2
