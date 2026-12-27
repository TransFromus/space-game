class_name Rezepte
## Liste von allem, was man bauen kann. Hier lassen sich Kosten ändern und neue Bauteile ergänzen.
##
## art sagt, wie das Bauteil gesetzt wird:
##   werkzeug: landet direkt beim Spieler
##   feld:     steht mitten auf einem Würfel
##   kante:    steht am Rand eines Würfels, so wie eine Wand
##   dach:     liegt oben auf einer Wand oder neben einem anderen Dach
## groesse ist der Platz, den das Bauteil braucht (Breite, Höhe, Tiefe in Metern).

const LISTE: Array[Dictionary] = [
	{"name": "Axt", "art": "werkzeug", "kosten": {"Holz": 5, "Stein": 3}},
	{"name": "Spitzhacke", "art": "werkzeug", "kosten": {"Holz": 3, "Stein": 5}},
	{
		"name": "Generator", "art": "feld", "kosten": {"Holz": 20, "Stein": 20},
		"szene": "res://szenen/bauteile/generator.tscn", "groesse": Vector3(1.0, 1.4, 1.0),
	},
	{
		"name": "Boden", "art": "feld", "kosten": {"Stein": 4},
		"szene": "res://szenen/bauteile/boden.tscn", "groesse": Vector3(2.0, 0.5, 2.0),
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
]


## Macht aus {"Holz": 5, "Stein": 3} den Text "5 Holz, 3 Stein".
static func kosten_text(kosten: Dictionary) -> String:
	var teile: PackedStringArray = []
	for art in kosten:
		teile.append("%d %s" % [kosten[art], art])
	return ", ".join(teile)
