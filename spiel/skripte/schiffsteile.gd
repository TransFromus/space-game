class_name Schiffsteile
## Die sechs verlorenen Teile des Raumschiffs, sortiert nach Reparaturkosten.
## insel ist die Nummer aus insel.gd (0 ist die Hauptinsel), feld der ungefähre Fundort dort.

const LISTE: Array[Dictionary] = [
	{"name": "Antenne", "szene": "res://szenen/teile/antenne.tscn", "insel": 0, "feld": Vector2i(7, -6), "kosten": {"Holz": 40, "Stein": 40}},
	{"name": "Cockpitscheibe", "szene": "res://szenen/teile/cockpitscheibe.tscn", "insel": 0, "feld": Vector2i(-7, 6), "kosten": {"Holz": 80, "Stein": 80}},
	{"name": "Heckflosse", "szene": "res://szenen/teile/heckflosse.tscn", "insel": 1, "feld": Vector2i.ZERO, "kosten": {"Holz": 150, "Stein": 150}},
	{"name": "Tragfläche", "szene": "res://szenen/teile/tragflaeche.tscn", "insel": 2, "feld": Vector2i.ZERO, "kosten": {"Holz": 250, "Stein": 250}},
	{"name": "Treibstofftank", "szene": "res://szenen/teile/treibstofftank.tscn", "insel": 3, "feld": Vector2i.ZERO, "kosten": {"Holz": 400, "Stein": 400}},
	{"name": "Triebwerk", "szene": "res://szenen/teile/triebwerk.tscn", "insel": 4, "feld": Vector2i.ZERO, "kosten": {"Holz": 600, "Stein": 600}},
]
