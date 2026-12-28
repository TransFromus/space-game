class_name Anbauten
## Was man von einer gekauften Verbesserung sieht. Jede Stufe bringt ein weiteres Stück an.
##
##   an:      Gerät, Werkzeug oder "Figur", an dem die Stücke sitzen
##   form:    kasten, rohr oder ring. glanz färbt stattdessen das ganze Modell ein
##   groesse: Breite, Höhe und Tiefe. Beim Ring zählt nur die Breite
##   orte:    wo das Stück für Stufe 1, 2, 3 ... sitzt. paar: true setzt es links und rechts

const LISTE: Dictionary[String, Dictionary] = {
	"Lagerraum": {
		"an": "Lager", "form": "kasten", "groesse": Vector3(0.5, 0.34, 0.62), "farbe": Color(0.72, 0.5, 0.28),
		"orte": [Vector3(-0.54, 1.18, 0), Vector3(0, 1.18, 0), Vector3(0.54, 1.18, 0), Vector3(-0.27, 1.53, 0)],
	},
	"Sparsamer Generator": {
		"an": "Generator", "form": "kasten", "groesse": Vector3(0.2, 0.2, 0.4), "farbe": Color(0.35, 0.9, 0.4), "leuchtet": true,
		"orte": [Vector3(-0.6, 1.08, 0), Vector3(-0.3, 1.08, 0), Vector3(0, 1.08, 0), Vector3(0.3, 1.08, 0), Vector3(0.6, 1.08, 0)],
	},
	"Reinigungsfilter": {
		"an": "Reinigungsmaschine", "form": "kasten", "groesse": Vector3(0.14, 0.24, 1.0), "farbe": Color(0.45, 0.85, 1.0), "leuchtet": true,
		"orte": [Vector3(1.12, 0.35, 0), Vector3(1.12, 0.67, 0), Vector3(1.12, 0.99, 0), Vector3(1.12, 1.31, 0)],
	},
	"Dünger": {
		"an": "Reinigungsmaschine", "form": "rohr", "groesse": Vector3(0.36, 0.55, 0.36), "farbe": Color(0.4, 0.62, 0.22),
		"orte": [Vector3(-1.25, 0.3, -0.8), Vector3(-1.25, 0.3, -0.4), Vector3(-1.25, 0.3, 0), Vector3(-1.25, 0.3, 0.4), Vector3(-1.25, 0.3, 0.8)],
	},
	"Stärkerer Motor": {
		"an": "Fahrzeug", "form": "rohr", "groesse": Vector3(0.13, 1.3, 0.13), "farbe": Color(0.93, 0.5, 0.16), "paar": true,
		"orte": [Vector3(1.0, 1.7, -0.35), Vector3(1.0, 1.7, -0.15), Vector3(1.0, 1.7, 0.05), Vector3(1.0, 1.7, 0.25)],
	},
	"Größeres Kraftfeld": {
		"an": "Kraftfeldgenerator", "form": "ring", "groesse": Vector3(1.5, 0, 0), "farbe": Color(0.4, 0.8, 1.0), "leuchtet": true,
		"orte": [Vector3(0, 2.3, 0), Vector3(0, 2.5, 0), Vector3(0, 2.7, 0), Vector3(0, 2.9, 0)],
	},
	"Speicher": {
		"an": "Drohnenstation", "form": "kasten", "groesse": Vector3(0.3, 0.42, 0.42), "farbe": Color(0.93, 0.5, 0.16),
		"orte": [Vector3(-1.02, 0.25, -0.6), Vector3(1.02, 0.25, -0.6), Vector3(-1.02, 0.25, -0.12), Vector3(1.02, 0.25, -0.12)],
	},
	"Drohnenmotor": {
		"an": "Drohne", "form": "kasten", "groesse": Vector3(0.12, 0.1, 0.3), "farbe": Color(0.3, 0.85, 1.0), "leuchtet": true,
		"orte": [Vector3(0, 0.34, 0.5), Vector3(-0.17, 0.3, 0.5), Vector3(0.17, 0.3, 0.5), Vector3(-0.34, 0.24, 0.5), Vector3(0.34, 0.24, 0.5)],
	},
	"Drohnengreifer": {
		"an": "Drohne", "form": "kasten", "groesse": Vector3(0.05, 0.05, 0.34), "farbe": Color(0.93, 0.5, 0.16),
		"orte": [Vector3(0, 0.06, -0.75), Vector3(-0.13, 0.08, -0.72), Vector3(0.13, 0.08, -0.72), Vector3(-0.26, 0.12, -0.66), Vector3(0.26, 0.12, -0.66)],
	},
	"Rucksack": {
		"an": "Figur", "form": "kasten", "groesse": Vector3(0.56, 0.17, 0.26), "farbe": Color(0.62, 0.42, 0.24),
		"orte": [Vector3(0, 0.72, 0.42), Vector3(0, 0.9, 0.42), Vector3(0, 1.08, 0.42), Vector3(0, 1.26, 0.42)],
	},
	"Leichte Stiefel": {
		"an": "Figur", "form": "kasten", "groesse": Vector3(0.27, 0.045, 0.36), "farbe": Color(0.45, 1.0, 0.55), "leuchtet": true, "paar": true,
		"orte": [Vector3(0.17, 0.05, 0.02), Vector3(0.17, 0.12, 0.02), Vector3(0.17, 0.19, 0.02), Vector3(0.17, 0.26, 0.02), Vector3(0.17, 0.33, 0.02)],
	},
	"Sauerstoffflasche": {
		"an": "Figur", "form": "rohr", "groesse": Vector3(0.13, 0.34, 0.13), "farbe": Color(0.35, 0.7, 1.0), "paar": true,
		"orte": [
			Vector3(0.36, 1.2, 0.36), Vector3(0.36, 0.84, 0.36), Vector3(0.36, 1.2, 0.5), Vector3(0.36, 0.84, 0.5),
			Vector3(0.5, 1.2, 0.42), Vector3(0.5, 0.84, 0.42), Vector3(0.36, 0.48, 0.36), Vector3(0.5, 0.48, 0.42),
		],
	},
	"Scharfe Klingen": {"an": "Werkzeug", "form": "glanz", "farbe": Color(1.0, 0.95, 0.75), "stark": 0.07},
	"Gehärtetes Eisen": {"an": "Werkzeug", "form": "glanz", "farbe": Color(0.25, 0.5, 1.0), "stark": 0.4},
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
			bild.mesh = _netz(teil)
			bild.position = teil.orte[i] * Vector3(seite, 1, 1)
			halter.add_child(bild)


static func _netz(teil: Dictionary) -> Mesh:
	var netz: PrimitiveMesh
	match teil.form:
		"kasten":
			netz = BoxMesh.new()
			netz.size = teil.groesse
		"rohr":
			netz = CylinderMesh.new()
			netz.top_radius = teil.groesse.x / 2.0
			netz.bottom_radius = teil.groesse.x / 2.0
			netz.height = teil.groesse.y
			netz.radial_segments = 10
			netz.rings = 1
		"ring":
			netz = TorusMesh.new()
			netz.outer_radius = teil.groesse.x / 2.0
			netz.inner_radius = teil.groesse.x / 2.0 - 0.07
			netz.rings = 20
			netz.ring_segments = 6
	var material := StandardMaterial3D.new()
	material.albedo_color = teil.farbe
	material.roughness = 0.8
	if teil.get("leuchtet", false):
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	netz.material = material
	return netz


## Der Schimmer auf Werkzeugen: geschärft hell, gehärtet blau. Gibt null zurück, wenn es keinen gibt.
static func glanz(werkzeug: String, stufen: Dictionary) -> Material:
	var titel := "Gehärtetes Eisen" if werkzeug.begins_with("Eisen") and stufen.get("Gehärtetes Eisen", 0) > 0 else "Scharfe Klingen"
	var stufe: int = stufen.get(titel, 0)
	if stufe == 0 or not werkzeug.ends_with("axt") and not werkzeug.ends_with("hacke"):
		return null
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(LISTE[titel].farbe, LISTE[titel].stark * stufe)
	return material
