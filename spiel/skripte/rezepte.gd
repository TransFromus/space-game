class_name Rezepte
## Liste von allem, was man bauen kann. Hier lassen sich Kosten ändern und neue Bauteile ergänzen.
##
## art sagt, wie das Bauteil gesetzt wird:
##   werkzeug: landet direkt beim Spieler
##   feld:     steht mitten auf einem Feld
##   kante:    steht am Rand eines Feldes, so wie eine Wand
##   dach:     liegt oben auf einer Wand oder neben einem anderen Dach
## groesse ist der Platz, den das Bauteil braucht (Breite, Höhe, Tiefe in Metern).
## einmalig heißt: Davon darf man nur ein Stück haben.

const LISTE: Array[Dictionary] = [
	{"name": "Holzaxt", "art": "werkzeug", "kosten": {"Holz": 5}},
	{"name": "Holzspitzhacke", "art": "werkzeug", "kosten": {"Holz": 8}},
	{"name": "Steinaxt", "art": "werkzeug", "kosten": {"Holz": 10, "Stein": 10}},
	{"name": "Steinspitzhacke", "art": "werkzeug", "kosten": {"Holz": 10, "Stein": 15}},
	{
		"name": "Generator", "art": "feld", "kosten": {"Holz": 20, "Stein": 20},
		"szene": "res://szenen/bauteile/generator.tscn", "groesse": Vector3(1.3, 1.0, 1.1),
	},
	{
		"name": "Boden", "art": "feld", "kosten": {"Stein": 4},
		"szene": "res://szenen/bauteile/boden.tscn", "groesse": Vector3(2.0, 0.3, 2.0),
	},
	{
		"name": "Wand", "art": "kante", "kosten": {"Holz": 4},
		"szene": "res://szenen/bauteile/wand.tscn", "groesse": Vector3(2.0, 2.5, 0.15),
	},
	{
		"name": "Türrahmen", "art": "kante", "kosten": {"Holz": 4},
		"szene": "res://szenen/bauteile/tuerrahmen.tscn", "groesse": Vector3(2.0, 2.5, 0.15),
	},
	{
		"name": "Dach", "art": "dach", "kosten": {"Stein": 4},
		"szene": "res://szenen/bauteile/dach.tscn", "groesse": Vector3(2.0, 0.2, 2.0),
	},
	{
		"name": "Reinigungsmaschine", "art": "feld", "kosten": {"Holz": 40, "Stein": 60}, "einmalig": true,
		"szene": "res://szenen/bauteile/reinigungsmaschine.tscn", "groesse": Vector3(2.1, 1.7, 2.1),
	},
	{
		"name": "Fahrzeug", "art": "feld", "kosten": {"Holz": 90, "Stein": 90}, "einmalig": true,
		"szene": "res://szenen/fahrzeug.tscn", "groesse": Vector3(2.2, 2.2, 4.8),
	},
	{
		"name": "Kraftfeldgenerator", "art": "feld", "kosten": {"Holz": 180, "Stein": 220}, "einmalig": true,
		"szene": "res://szenen/bauteile/kraftfeldgenerator.tscn", "groesse": Vector3(2.0, 2.2, 1.6),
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
