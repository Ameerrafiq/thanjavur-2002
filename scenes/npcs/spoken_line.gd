class_name SpokenLine
extends Resource
## One recorded line: the voice, and how the face moves with it. Made by tools/make_voices.py.

const FPS := 30.0

@export var sound: AudioStreamWAV
## One byte for every movement in PersonModel.FACE, 30 times a second.
@export var face: PackedByteArray


## The face at this moment of the line, in seconds.
func at(time: float) -> PackedFloat32Array:
	var now := PackedFloat32Array()
	var wide := PersonModel.FACE.size()
	var frame := maxf(time, 0.0) * FPS
	var first := int(frame) * wide
	if first + 2 * wide > face.size():
		return now
	now.resize(wide)
	for i in wide:
		now[i] = lerpf(face[first + i], face[first + wide + i], fposmod(frame, 1.0)) / 255.0 * 1.2
	return now
