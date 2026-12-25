extends Node
## How far the evening is: one step after the other, and what is in the bag.

enum Step { AMMA, SHOP, PAY, HOME, WAIT, APPA, TERRACE, SKY, DONE }

signal changed(step: Step)
signal item_taken(item: String)

const ITEMS: Array[String] = ["Milk packet", "Coriander", "Mysore pak"]
const GOALS := {
	Step.AMMA: "Talk to Amma",
	Step.SHOP: "Get everything on Amma's list from the maligai kadai at the corner",
	Step.PAY: "Pay Annachi at the counter",
	Step.HOME: "Bring the bag home to Amma",
	Step.WAIT: "Play outside, or sit on the thinnai, until Appa comes home",
	Step.APPA: "Appa is here! Go to him",
	Step.TERRACE: "Take the parotta up to the terrace, through the front door",
	Step.SKY: "Lie down on the paai",
	Step.DONE: "",
}

var step := Step.AMMA
var bag: Array[String] = []


func start() -> void:
	bag.clear()
	step = Step.AMMA
	changed.emit(step)


func go_to(next: Step) -> void:
	step = next
	changed.emit(step)


func take(item: String) -> void:
	if item in bag:
		return
	bag.append(item)
	item_taken.emit(item)
	if step == Step.SHOP and bag.size() == ITEMS.size():
		go_to(Step.PAY)


func goal() -> String:
	return GOALS[step]
