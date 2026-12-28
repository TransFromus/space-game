class_name Rezepte
## Liste von allem, was man bauen kann. Hier lassen sich Kosten ändern und neue Bauteile ergänzen.
##
## art sagt, wie das Bauteil gesetzt wird:
##   werkzeug: landet direkt beim Spieler
##   feld:     steht mitten auf einem Feld
##   kante:    steht am Rand eines Feldes, so wie eine Wand
##   dach:     liegt oben auf einer Wand oder neben einem anderen Dach
## groesse ist der Platz, den das Bauteil braucht (Breite, Höhe, Tiefe in Metern).
## hoechstens sagt, wie viele Stück man davon haben darf. Fehlt es, gibt es keine Grenze.
## text steht unten im Baumenü.
## Neue Rezepte kommen ans Ende.

const LISTE: Array[Dictionary] = [
	{"name": "Holzaxt", "art": "werkzeug", "text": "Fällt Bäume mit 4 Schlägen statt 5.", "kosten": {"Holz": 5}},
	{"name": "Holzspitzhacke", "art": "werkzeug", "text": "Baut Steine, Eisen und Kohle mit 4 Schlägen ab statt 5.", "kosten": {"Holz": 8}},
	{"name": "Steinaxt", "art": "werkzeug", "text": "Fällt Bäume mit 3 Schlägen.", "kosten": {"Holz": 10, "Stein": 10}},
	{"name": "Steinspitzhacke", "art": "werkzeug", "text": "Baut Steine, Eisen und Kohle mit 3 Schlägen ab.", "kosten": {"Holz": 10, "Stein": 15}},
	{
		"name": "Generator", "text": "Verbrennt Holz oder Kohle und macht in seiner Kuppel Luft und Strom.",
		"art": "feld", "kosten": {"Holz": 20, "Stein": 20},
		"szene": "res://szenen/bauteile/generator.tscn", "groesse": Vector3(1.6, 1.0, 1.1),
	},
	{
		"name": "Boden", "text": "Eine ebene Platte.",
		"art": "feld", "kosten": {"Stein": 4},
		"szene": "res://szenen/bauteile/boden.tscn", "groesse": Vector3(2.0, 0.3, 2.0),
	},
	{
		"name": "Wand", "text": "Eine Wand.",
		"art": "kante", "kosten": {"Holz": 4},
		"szene": "res://szenen/bauteile/wand.tscn", "groesse": Vector3(2.0, 2.5, 0.15),
	},
	{
		"name": "Türrahmen", "text": "Eine Wand mit Durchgang.",
		"art": "kante", "kosten": {"Holz": 4},
		"szene": "res://szenen/bauteile/tuerrahmen.tscn", "groesse": Vector3(2.0, 2.5, 0.15),
	},
	{
		"name": "Dach", "text": "Liegt auf Wänden. Darunter verbrauchst du weniger Sauerstoff.",
		"art": "dach", "kosten": {"Stein": 4},
		"szene": "res://szenen/bauteile/dach.tscn", "groesse": Vector3(2.0, 0.2, 2.0),
	},
	{
		"name": "Reinigungsmaschine", "text": "Macht aus unreinen Rohstoffen saubere.",
		"art": "feld", "kosten": {"Holz": 40, "Stein": 60}, "hoechstens": 1,
		"szene": "res://szenen/bauteile/reinigungsmaschine.tscn", "groesse": Vector3(2.1, 1.7, 2.1),
	},
	{
		"name": "Fahrzeug", "text": "Fährt schnell und hebt mit dem Kran schwere Schiffsteile.",
		"art": "feld", "kosten": {"Holz": 90, "Stein": 90}, "hoechstens": 1,
		"szene": "res://szenen/fahrzeug.tscn", "groesse": Vector3(2.2, 2.2, 4.8),
	},
	{
		"name": "Kraftfeldgenerator", "text": "Macht in einer großen Kuppel Luft, ganz ohne Brennstoff.",
		"art": "feld", "kosten": {"Holz": 180, "Stein": 220}, "hoechstens": 1,
		"szene": "res://szenen/bauteile/kraftfeldgenerator.tscn", "groesse": Vector3(2.0, 2.2, 1.6),
	},
	{
		"name": "Lager", "text": "Hier lagerst du Material. Nach deinem Tod ist es noch da.",
		"art": "feld", "kosten": {"Holz": 30, "Stein": 20}, "hoechstens": 1,
		"szene": "res://szenen/bauteile/lager.tscn", "groesse": Vector3(1.7, 1.0, 1.2),
	},
	{
		"name": "Drohnenstation", "text": "Eine Drohne sammelt für dich. Braucht Holz und Strom aus einer Generator-Kuppel.",
		"art": "feld", "kosten": {"Holz": 40, "Stein": 40}, "hoechstens": 5,
		"szene": "res://szenen/bauteile/drohnenstation.tscn", "groesse": Vector3(1.8, 1.5, 1.8),
	},
	{"name": "Eisenaxt", "art": "werkzeug", "text": "Fällt Bäume mit 2 Schlägen. Eisen findest du vor allem in Höhlen.", "kosten": {"Holz": 20, "Eisen": 15}},
	{"name": "Eisenspitzhacke", "art": "werkzeug", "text": "Baut Steine, Eisen und Kohle mit 2 Schlägen ab. Eisen findest du vor allem in Höhlen.", "kosten": {"Holz": 20, "Eisen": 15}},
	{
		"name": "Kohleverdichter", "text": "Presst Kohle, damit sie im Generator doppelt so lange brennt. Braucht Strom aus einer Generator-Kuppel.",
		"art": "feld", "kosten": {"Stein": 60, "Eisen": 20}, "hoechstens": 1,
		"szene": "res://szenen/bauteile/kohleverdichter.tscn", "groesse": Vector3(1.8, 2.0, 1.5),
	},
]


static func finden(titel: String) -> Dictionary:
	for rezept in LISTE:
		if rezept.name == titel:
			return rezept
	return {}


## Macht aus {"Holz": 5, "Stein": 3} den Text "5 Holz, 3 Stein".
static func kosten_text(kosten: Dictionary) -> String:
	var teile: PackedStringArray = []
	for art in kosten:
		teile.append("%d %s" % [kosten[art], art])
	return ", ".join(teile)
