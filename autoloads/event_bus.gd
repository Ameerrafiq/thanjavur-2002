extends Node
## Signals between systems that do not know each other.

## The boy used something: talked, took, sat down. "at" is where.
signal used(what: String, at: Vector3)
## A short thought or remark at the bottom of the screen.
signal thought(text: String)
## Somebody calls out, near enough to hear.
signal overheard(who: String, words: String)
## Words from the past, in English and in Tamil.
signal remembered(english: String, tamil: String)
## A sound somewhere in the town. Soundscape plays it.
signal noise(sound: String, at: Vector3, loud: float, pitch: float)


## Asks for a sound. Without a place it is heard as if it were on the screen.
func play(sound: String, at := Vector3.INF, loud := 1.0, pitch := 1.0) -> void:
	noise.emit(sound, at, loud, pitch)
