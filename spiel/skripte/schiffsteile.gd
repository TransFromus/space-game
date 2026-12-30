class_name Schiffsteile
## Die sechs verlorenen Teile des Raumschiffs, wo sie liegen können und wie kaputt sie sind.
##
## groesse sagt, wie man ein Teil zum Raumschiff bekommt:
##   klein:  mit den Händen tragen
##   mittel: der Kran hebt es auf die Ladefläche des Fahrzeugs
##   gross:  zu groß für die Ladefläche, das Fahrzeug zieht es hinter sich her
## kosten gilt für ein beschädigtes Teil, siehe SCHAEDEN.

const LISTE: Array[Dictionary] = [
	{"name": "Antenne", "modell": "schiff_antenne", "groesse": "klein", "kosten": {"Holz": 30, "Stein": 30}},
	{"name": "Cockpitscheibe", "modell": "schiff_cockpitscheibe", "groesse": "klein", "kosten": {"Holz": 50, "Stein": 50}},
	{"name": "Heckflosse", "modell": "schiff_heckflosse", "groesse": "mittel", "kosten": {"Holz": 90, "Stein": 90}},
	{"name": "Tragfläche", "modell": "schiff_tragflaeche", "groesse": "gross", "kosten": {"Holz": 140, "Stein": 140}},
	{"name": "Treibstofftank", "modell": "schiff_treibstofftank", "groesse": "mittel", "kosten": {"Holz": 190, "Stein": 190}},
	{"name": "Triebwerk", "modell": "schiff_triebwerk", "groesse": "gross", "kosten": {"Holz": 250, "Stein": 250}},
]

## Wie schwer ein Teil beschädigt ist und womit die Reparaturkosten malgenommen werden.
const SCHAEDEN: Dictionary[String, float] = {"leicht beschädigt": 0.5, "beschädigt": 1.0, "Totalschaden": 2.0}

## Vier Möglichkeiten, wo die Teile liegen (x und z in Metern, das Raumschiff liegt bei 0, 0).
## In jeder liegen manche nah und manche weit weg. Welches Teil wo liegt, wird ausgelost.
const SZENARIEN: Array[Array] = [
	[Vector2(18, -16), Vector2(-26, 30), Vector2(80, -22), Vector2(-104, 34), Vector2(20, -125), Vector2(-40, 150)],
	[Vector2(-22, -20), Vector2(30, 28), Vector2(-20, 74), Vector2(96, 40), Vector2(-120, -10), Vector2(10, 180)],
	[Vector2(26, 6), Vector2(-14, -38), Vector2(-74, -36), Vector2(66, 96), Vector2(110, -40), Vector2(-150, 60)],
	[Vector2(-30, 8), Vector2(12, 40), Vector2(24, -78), Vector2(-84, 104), Vector2(140, 30), Vector2(-20, -165)],
]

## Für jedes Teil in der Liste: ort (x und z) und schaden. Gilt für das laufende Spiel und wird gespeichert.
## Hat man ein Teil abgelegt, steht unter liegt, wo es jetzt ist, und unter richtung, wie es gedreht ist (in Radiant).
## ort bleibt gleich, denn danach richtet sich, wo Bäume und Steine stehen.
static var lage: Array[Dictionary] = []


## Lost aus, wo die Teile diesmal liegen und wie kaputt sie sind.
static func auslosen() -> void:
	var orte: Array = SZENARIEN.pick_random().duplicate()
	orte.shuffle()
	# Jede Stufe kommt zweimal vor, so ist jedes Spiel anders, aber gleich schwer.
	var schaeden := SCHAEDEN.keys() + SCHAEDEN.keys()
	schaeden.shuffle()
	lage.clear()
	for i in LISTE.size():
		lage.append({"ort": orte[i], "schaden": schaeden[i]})


## Aus dem Spielstand.
static func lage_laden(daten: Array) -> void:
	lage.clear()
	for eintrag: Dictionary in daten:
		lage.append({"ort": Vector2(eintrag.ort[0], eintrag.ort[1]), "schaden": eintrag.schaden})
		if eintrag.has("liegt"):
			lage[-1].liegt = Vector2(eintrag.liegt[0], eintrag.liegt[1])
			lage[-1].richtung = float(eintrag.get("richtung", 0.0))


static func lage_als_daten() -> Array:
	return lage.map(func(eintrag: Dictionary) -> Dictionary:
		var daten := {"ort": [eintrag.ort.x, eintrag.ort.y], "schaden": eintrag.schaden}
		if eintrag.has("liegt"):
			daten.liegt = [eintrag.liegt.x, eintrag.liegt.y]
			daten.richtung = eintrag.richtung
		return daten)


## Was der Einbau kostet. Das hängt vom Schaden ab.
static func kosten(nummer: int) -> Dictionary:
	var ergebnis := {}
	for art in LISTE[nummer].kosten:
		ergebnis[art] = roundi(LISTE[nummer].kosten[art] * SCHAEDEN[lage[nummer].schaden])
	return ergebnis


## Zum Beispiel "Antenne (leicht beschädigt)".
static func titel(nummer: int) -> String:
	return "%s (%s)" % [LISTE[nummer].name, lage[nummer].schaden]


## Breite, Höhe und Länge in Metern.
static func masse(nummer: int) -> Vector3:
	return Modelle.netz(LISTE[nummer].modell).get_aabb().size


## Wie hoch das Teil ist, in Metern.
static func hoehe(nummer: int) -> float:
	return masse(nummer).y


## Ein einzelnes Teil. Der Nullpunkt liegt unten in der Mitte und nicht wie im Modell am Schiff.
static func einzeln(nummer: int) -> MeshInstance3D:
	var bild := MeshInstance3D.new()
	bild.mesh = Modelle.netz(LISTE[nummer].modell)
	var platz := bild.mesh.get_aabb()
	var mitte := platz.get_center()
	bild.position = -Vector3(mitte.x, platz.position.y, mitte.z)
	return bild
