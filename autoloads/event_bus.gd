extends Node
## Signals between systems that do not know each other.

## The boy used something: talked, took, sat down. "at" is where.
signal used(what: String, at: Vector3)
## A short thought or remark at the bottom of the screen.
signal thought(text: String)
## Play a sound once, somewhere in the town.
signal noise(sound: String, at: Vector3)
