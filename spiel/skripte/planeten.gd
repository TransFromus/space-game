class_name Planeten
## Die Planeten des Spiels und welche Rohstoffe es dort gibt.
## Bisher gibt es nur den ersten. Wie viele es am Anfang werden, ist noch offen.

const LISTE: Array[Dictionary] = [
	{"rohstoffe": ["Holz", "Stein"]},
]

## Nummer des Planeten, auf dem man gerade ist. Steht auch im Spielstand.
static var aktuell: int = 0


## Die Rohstoffe, die man auf dem aktuellen Planeten finden kann.
static func rohstoffe() -> Array:
	return LISTE[aktuell].rohstoffe
