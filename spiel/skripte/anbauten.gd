class_name Anbauten
## Was man von einer gekauften Verbesserung sieht. Jede Stufe bringt ein weiteres Stück an.
##
##   an:      Gerät, Werkzeug oder "Figur", an dem die Stücke sitzen
##   modell: das Stück aus res://modelle/ (gebaut von werkzeuge/geraete.py)
##   glanz:   Statt eines Stücks bekommt das ganze Werkzeug diese Farbe, mit jeder Stufe stärker
##   orte:    wo das Stück für Stufe 1, 2, 3 ... sitzt. paar: true setzt es links und rechts

const LISTE: Dictionary[String, Dictionary] = {
	"Lagerraum": {
		"an": "Lager", "modell": "anbau_kiste",
		"orte": [Vector3(-0.54, 1.165, 0), Vector3(0, 1.165, 0), Vector3(0.54, 1.165, 0), Vector3(-0.27, 1.495, 0)],
	},
	"Sparsamer Generator": {
		"an": "Generator", "modell": "anbau_rippen",
		"orte": [Vector3(0.3, 1.005, 0.04), Vector3(0.1, 1.005, 0.04), Vector3(-0.1, 1.005, 0.04), Vector3(0.73, 1.005, 0.04), Vector3(-0.62, 0.935, -0.06)],
	},
	"Reinigungsfilter": {
		"an": "Reinigungsmaschine", "modell": "anbau_filter",
		"orte": [Vector3(0.91, 0.47, 0.02), Vector3(0.91, 0.7, 0.02), Vector3(0.91, 0.93, 0.02), Vector3(0.91, 1.16, 0.02)],
	},
	"Dünger": {
		"an": "Reinigungsmaschine", "modell": "anbau_duenger",
		"orte": [Vector3(-0.36, 0.44, -0.94), Vector3(-0.08, 0.44, -0.94), Vector3(0.2, 0.44, -0.94), Vector3(0.48, 0.44, -0.94), Vector3(0.76, 0.44, -0.94)],
	},
	"Stärkerer Motor": {
		"an": "Fahrzeug", "modell": "anbau_energiezelle", "paar": true,
		"orte": [Vector3(0.84, 1.5, -0.85), Vector3(0.84, 1.5, -0.7), Vector3(0.84, 1.5, -0.55), Vector3(0.69, 1.5, -0.85)],
	},
	"Größeres Kraftfeld": {
		"an": "Kraftfeldgenerator", "modell": "anbau_ring",
		"orte": [Vector3(0, 2.38, 0), Vector3(0, 2.54, 0), Vector3(0, 2.7, 0), Vector3(0, 2.86, 0)],
	},
	"Speicher": {
		"an": "Drohnenstation", "modell": "anbau_speicher",
		"orte": [Vector3(-0.93, 0.39, -0.6), Vector3(0.93, 0.39, -0.6), Vector3(-0.93, 0.81, -0.6), Vector3(0.93, 0.81, -0.6)],
	},
	"Stärkere Presse": {
		"an": "Kohleverdichter", "modell": "anbau_druck",
		"orte": [Vector3(-0.04, 1.7, -0.12), Vector3(0.64, 1.7, -0.12), Vector3(-0.04, 1.7, -0.39), Vector3(0.64, 1.7, -0.39)],
	},
	"Drohnenmotor": {
		"an": "Drohne", "modell": "anbau_duese",
		"orte": [Vector3(0, 0.1, 0.36), Vector3(-0.2, 0.13, 0.36), Vector3(0.2, 0.13, 0.36), Vector3(-0.09, 0.345, 0.3), Vector3(0.09, 0.345, 0.3)],
	},
	"Drohnengreifer": {
		"an": "Drohne", "modell": "anbau_greifer",
		"orte": [Vector3(0, 0.05, -0.44), Vector3(-0.1, 0.06, -0.41), Vector3(0.1, 0.06, -0.41), Vector3(-0.17, 0.1, -0.37), Vector3(0.17, 0.1, -0.37)],
	},
	"Rucksack": {
		"an": "Figur", "modell": "anbau_rucksack",
		"orte": [Vector3(0, 0.78, 0.29), Vector3(0, 1.04, 0.43), Vector3(0, 1.22, 0.43), Vector3(0, 1.4, 0.43)],
	},
	"Leichte Stiefel": {
		"an": "Figur", "modell": "anbau_sohle", "paar": true,
		"orte": [Vector3(0.14, 0.036, 0), Vector3(0.14, 0.106, 0), Vector3(0.14, 0.176, 0), Vector3(0.14, 0.246, 0), Vector3(0.14, 0.316, 0)],
	},
	"Sauerstoffflasche": {
		"an": "Figur", "modell": "anbau_flasche", "paar": true,
		"orte": [
			Vector3(0.24, 1.27, 0.23), Vector3(0.24, 0.93, 0.23), Vector3(0.24, 1.27, 0.37), Vector3(0.24, 0.93, 0.37),
			Vector3(0.38, 1.27, 0.3), Vector3(0.38, 0.93, 0.3), Vector3(0.24, 0.57, 0.3), Vector3(0.38, 0.57, 0.3),
		],
	},
	"Helmlampen": {
		"an": "Figur", "modell": "anbau_helmlampe", "paar": true,
		"orte": [Vector3(0.222, 1.765, -0.02)],
	},
	"Scharfe Klingen": {"an": "Werkzeug", "glanz": Color(1.0, 0.95, 0.75, 0.07)},
	"Gehärtetes Eisen": {"an": "Werkzeug", "glanz": Color(Farben.LUFT, 0.4)},
}


## Bringt alles an, was es für dieses Gerät schon gibt.
static func auffrischen(ziel: Node3D, geraet: String, stufen: Dictionary) -> void:
	for titel in LISTE:
		if LISTE[titel].an == geraet:
			_anbringen(ziel, titel, stufen.get(titel, 0))


static func _anbringen(ziel: Node3D, titel: String, stufe: int) -> void:
	var halter := ziel.get_node_or_null(titel) as Node3D
	if halter == null:
		if stufe == 0:
			return
		halter = Node3D.new()
		halter.name = titel
		ziel.add_child(halter)
	var teil := LISTE[titel]
	var seiten: Array[float] = [1.0]
	if teil.get("paar", false):
		seiten.append(-1.0)
	for i in range(halter.get_child_count() / seiten.size(), stufe):
		for seite in seiten:
			var bild := MeshInstance3D.new()
			bild.mesh = Modelle.netz(teil.modell)
			bild.position = teil.orte[i] * Vector3(seite, 1, 1)
			halter.add_child(bild)


## Der Schimmer auf Werkzeugen: geschärft hell, gehärtet blau. Gibt null zurück, wenn es keinen gibt.
static func glanz(werkzeug: String, stufen: Dictionary) -> Material:
	var titel := "Gehärtetes Eisen" if werkzeug.begins_with("Eisen") and stufen.get("Gehärtetes Eisen", 0) > 0 else "Scharfe Klingen"
	var stufe: int = stufen.get(titel, 0)
	if stufe == 0 or not werkzeug.ends_with("axt") and not werkzeug.ends_with("hacke"):
		return null
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var farbe: Color = LISTE[titel].glanz
	material.albedo_color = Color(farbe, farbe.a * stufe)
	return material
