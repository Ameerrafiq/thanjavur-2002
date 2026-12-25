extends Node
## How far the story is: one step after the other, and what is in the bag.

enum Step { ARRIVE, AMMA, SHOP, PAY, HOME, KARTHI, PLATE, PROFESSOR, WAIT, APPA, TERRACE, SKY, BATH, SWEET, STAR, PAATI, MEMORY, TELL, MILKMAN, CRATER, DONE }

signal changed(step: Step)
signal item_taken(item: String)

const ITEMS: Array[String] = ["Milk packet", "Coriander", "Mysore pak"]
const GOALS := {
	Step.ARRIVE: "Karthi waits at the bus stop",
	Step.AMMA: "Go home to Amma: through the alley, then up the lane towards the temple",
	Step.SHOP: "Get everything on Amma's list from the maligai kadai at the corner",
	Step.PAY: "Pay Annachi at the counter",
	Step.HOME: "Bring the bag home to Amma",
	Step.KARTHI: "Karthi is waiting in the lane, near the shop",
	Step.PLATE: "Bring something out of the dark house at the end of the temple street",
	Step.PROFESSOR: "Show the copper plate to Professor Raghavan. He sits in front of his house in the temple street",
	Step.WAIT: "Go home and sit on the thinnai until Appa comes, at eight",
	Step.APPA: "Appa is here! Go to him",
	Step.TERRACE: "Take the parotta up to the terrace, through the front door",
	Step.SKY: "Lie down on the paai",
	Step.BATH: "Four in the morning. Paati waits with the oil",
	Step.SWEET: "The adhirasam are on the terrace. Nobody counts them... or do they?",
	Step.STAR: "",
	Step.PAATI: "Good morning. Paati wants to talk to you",
	Step.MEMORY: "Eat an adhirasam next to Paati",
	Step.TELL: "Ask Paati about the sandals",
	Step.MILKMAN: "Somebody in the lane argues with a cow",
	Step.CRATER: "Look at the place next to the bus stop where the star fell. Chew there",
	Step.DONE: "",
}

var step := Step.AMMA
var bag: Array[String] = []


func start(first := Step.AMMA) -> void:
	bag.clear()
	step = first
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
