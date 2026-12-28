class_name Planeten
## Die Planeten des Spiels, was es dort gibt und wo sie im Weltraum der Lobby stehen.
##
## spielbar heißt: Man kann ihn schon spielen. Alle anderen gibt es später als Erweiterung (DLC) zu kaufen.
## Wie viele es werden, wie sie heißen und was sie kosten, ist noch offen. Deshalb stehen dort Platzhalter.
## stil ist die Datei mit Himmel, Nebel und Licht. Erweiterungen bekommen ihre, wenn sie gebaut werden.
## Texte in [eckigen Klammern] sind noch zu füllen.

const LISTE: Array[Dictionary] = [
	{
		"name": "Erster Planet", "spielbar": true, "schild": "Tutorial-Planet, kostenlos",
		"rohstoffe": ["Holz", "Stein", "Eisen", "Kohle"],
		"text": "Der Tutorial-Planet. Er ist kostenlos und immer verfügbar.",
		"vorteile": [
			"Wälder und viele Steine direkt am Landeplatz", "Rund um das Raumschiff ist alles sauber",
			"Zwei Schiffsteile kannst du von Hand tragen",
		],
		"nachteile": [
			"Ohne Generator geht dir draußen die Luft aus", "Weiter weg sind viele Rohstoffe verunreinigt",
			"Vier Schiffsteile sind so schwer, dass du ein Fahrzeug brauchst",
		],
		"werte": {"Schwerkraft": "[noch offen]", "Luft": "[noch offen]", "Regen": "[noch offen]"},
		"ort": Vector3(-90, -40, -900), "radius": 300.0, "farben": {}, "stil": "res://planeten/planet_1.tres",
	},
	{
		"name": "DLC-Planet 1", "spielbar": false, "schild": "Erweiterung (DLC)", "rohstoffe": [],
		"text": "[Platzhalter: Name, Inhalt und Preis der ersten Erweiterung]",
		"ort": Vector3(1900, 520, -4300), "radius": 420.0,
		"farben": {
			"meer_tief": Color(0.23, 0.07, 0.03), "meer_flach": Color(0.42, 0.16, 0.07),
			"land_tief": Color(0.55, 0.26, 0.11), "land_hoch": Color(0.72, 0.45, 0.24),
			"rand": Color(1.0, 0.55, 0.3), "wolken": 0.15, "versatz": 31.0,
		},
	},
	{
		"name": "DLC-Planet 2", "spielbar": false, "schild": "Erweiterung (DLC)", "rohstoffe": [],
		"text": "[Platzhalter: Name, Inhalt und Preis der zweiten Erweiterung]",
		"ort": Vector3(-2700, 260, -4900), "radius": 520.0,
		"farben": {
			"meer_tief": Color(0.10, 0.08, 0.28), "meer_flach": Color(0.20, 0.22, 0.50),
			"land_tief": Color(0.45, 0.55, 0.72), "land_hoch": Color(0.80, 0.86, 0.95),
			"rand": Color(0.65, 0.5, 1.0), "wolken": 0.5, "versatz": 77.0,
		},
	},
]

## Nummer des Planeten, auf dem man gerade ist. Steht auch im Spielstand.
static var aktuell: int = 0


## Himmel, Nebel und Licht des aktuellen Planeten.
static func stil() -> Planetenstil:
	return load(LISTE[aktuell].stil)


## Die Rohstoffe, die man auf dem aktuellen Planeten finden kann.
static func rohstoffe() -> Array:
	return LISTE[aktuell].rohstoffe
