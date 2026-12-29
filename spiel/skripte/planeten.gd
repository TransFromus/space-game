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
			"meer_tief": Color(0.62, 0.36, 0.33), "meer_flach": Color(0.80, 0.51, 0.42),
			"land_tief": Color(0.88, 0.62, 0.45), "land_hoch": Color(0.95, 0.79, 0.60),
			"rand": Color(1.0, 0.76, 0.58), "wolken": 0.15, "versatz": 31.0,
		},
	},
	{
		"name": "DLC-Planet 2", "spielbar": false, "schild": "Erweiterung (DLC)", "rohstoffe": [],
		"text": "[Platzhalter: Name, Inhalt und Preis der zweiten Erweiterung]",
		"ort": Vector3(-2700, 260, -4900), "radius": 520.0,
		"farben": {
			"meer_tief": Color(0.42, 0.40, 0.64), "meer_flach": Color(0.58, 0.59, 0.80),
			"land_tief": Color(0.70, 0.77, 0.88), "land_hoch": Color(0.92, 0.93, 0.97),
			"rand": Color(0.85, 0.76, 0.96), "wolken": 0.5, "versatz": 77.0,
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


## Eine Planetenkugel aus gleich großen, ebenen Dreiecken. Sie entsteht aus einem Zwanzigflächner, dessen Dreiecke
## mehrmals geviertelt werden.
static func kugel(radius: float, farbe: Material, stufen: int = 4) -> ArrayMesh:
	var g := (1.0 + sqrt(5.0)) / 2.0
	var ecken: Array[Vector3] = [
		Vector3(-1, g, 0), Vector3(1, g, 0), Vector3(-1, -g, 0), Vector3(1, -g, 0), Vector3(0, -1, g), Vector3(0, 1, g),
		Vector3(0, -1, -g), Vector3(0, 1, -g), Vector3(g, 0, -1), Vector3(g, 0, 1), Vector3(-g, 0, -1), Vector3(-g, 0, 1),
	]
	var punkte := PackedVector3Array()
	for nummer: int in [
		0, 11, 5, 0, 5, 1, 0, 1, 7, 0, 7, 10, 0, 10, 11, 1, 5, 9, 5, 11, 4, 11, 10, 2, 10, 7, 6, 7, 1, 8,
		3, 9, 4, 3, 4, 2, 3, 2, 6, 3, 6, 8, 3, 8, 9, 4, 9, 5, 2, 4, 11, 6, 2, 10, 8, 6, 7, 9, 8, 1,
	]:
		punkte.append(ecken[nummer].normalized())
	for stufe in stufen:
		var feiner := PackedVector3Array()
		for i in range(0, punkte.size(), 3):
			var a := punkte[i]
			var b := punkte[i + 1]
			var c := punkte[i + 2]
			var ab := (a + b).normalized()
			var bc := (b + c).normalized()
			var ca := (c + a).normalized()
			feiner.append_array([a, ab, ca, ab, b, bc, ca, bc, c, ab, bc, ca])
		punkte = feiner
	var senkrechte := PackedVector3Array()
	senkrechte.resize(punkte.size())
	for i in range(0, punkte.size(), 3):
		# Godot zählt die Ecken einer Vorderseite im Uhrzeigersinn.
		var b := punkte[i + 1]
		punkte[i + 1] = punkte[i + 2]
		punkte[i + 2] = b
		var mitte := (punkte[i] + punkte[i + 1] + b).normalized()
		for k in 3:
			punkte[i + k] *= radius
			senkrechte[i + k] = mitte
	var felder := []
	felder.resize(Mesh.ARRAY_MAX)
	felder[Mesh.ARRAY_VERTEX] = punkte
	felder[Mesh.ARRAY_NORMAL] = senkrechte
	var netz := ArrayMesh.new()
	netz.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, felder)
	netz.surface_set_material(0, farbe)
	return netz
