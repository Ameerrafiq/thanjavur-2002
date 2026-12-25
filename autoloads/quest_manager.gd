extends Node
## How far the story is: one step after the other, and what is in the bag.

enum Step {
	ARRIVE, AMMA, SHOP, PAY, HOME, KARTHI, PLATE, PROFESSOR, WAIT, APPA, TERRACE, SKY, BATH, SWEET, STAR, PAATI, MEMORY, TELL, MILKMAN, CRATER,
	NEWS, JEWELLER, SAFE, BANK, COW, BARBER, PHOTO, WARN, NINE, TEA,
	POLICE, CELL, TORCH, COMB, RELEASED, TAPE, RADIO, SONG, THINK,
	WINDOW, KUPPAN, KEY, CLOTH, BAIT, HIDE, TRAP, RUN, DONE }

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
	Step.NEWS: "Karthi shouts something in the lane",
	Step.JEWELLER: "Annai Jewellers in Bazaar Street: ask Durai, the watchman",
	Step.SAFE: "Chew in front of the jeweller. What happened here in the night?",
	Step.BANK: "The money machine of Ponni Bank is empty too, further down Bazaar Street. Chew there",
	Step.COW: "Lakshmi slept in front of the bank that night. Ask Govindan in Home Lane what she saw",
	Step.BARBER: "Everybody talks about Murugesan, the barber in Bazaar Street",
	Step.PHOTO: "Sundar waves from Kalai Studio, next to the barber",
	Step.WARN: "Tell Professor Raghavan in the temple street what you have seen",
	Step.NINE: "The professor waits for you at nine, in the temple street",
	Step.TEA: "Where is the professor? Look around, and chew",
	Step.POLICE: "Tell the police. The station is on the main road, behind the bus stop",
	Step.CELL: "Murugesan the barber sits in the cell. Talk to him",
	Step.TORCH: "Durai begins his watch at the jeweller at nine",
	Step.COMB: "Where is Durai? Look around, and chew",
	Step.RELEASED: "Murugesan is back in his shop. Show him the comb",
	Step.TAPE: "Selvam of Selvam Radios has something on tape",
	Step.RADIO: "Be at Selvam Radios before nine",
	Step.SONG: "Where is Selvam? Look around, and chew",
	Step.THINK: "",
	Step.WINDOW: "Whose portrait hangs in the window of Kalai Studio today?",
	Step.KUPPAN: "Kuppan Thatha at the temple tank knows where the key of the dark house is",
	Step.KEY: "Go down the steps of the tank, and give the red fish something sweet",
	Step.CLOTH: "Fetch the cloth from the professor's mirror, in the temple street",
	Step.BAIT: "Tell Sundar where you will be tonight",
	Step.HIDE: "Karthi waits at the dark house, at the end of the temple street. Go in before nine",
	Step.TRAP: "First hide. Then cover the great mirror. Then run, and lock the door",
	Step.RUN: "He is locked in! Run to the police station on the main road",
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
