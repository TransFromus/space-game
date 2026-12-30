class_name Startplatz
extends Node3D
## Der Platz vor dem Raumschiff: Leuchten am Weg zur Schleuse, ausgeladene Fracht, ein kleines Lager und Trümmer vom Absturz.
## Alles steht auf dem Gelände. Rechts vor der Rampe bleibt alles frei, dort fährt das Fahrzeug vor und liegt der Reparaturpunkt.

## Modell, Ort auf der Insel (x und z) und Drehung in Grad. schief: true legt es passend zum Hang.
const DINGE: Array[Dictionary] = [
	{"modell": "wegleuchte", "ort": Vector2(-1.7, 4.6), "drehung": 0.0},
	{"modell": "wegleuchte", "ort": Vector2(1.7, 4.6), "drehung": 40.0},
	{"modell": "wegleuchte", "ort": Vector2(-1.9, 8.2), "drehung": 80.0},
	{"modell": "wegleuchte", "ort": Vector2(1.9, 8.2), "drehung": 10.0},
	{"modell": "frachtstapel", "ort": Vector2(-4.7, 4.7), "drehung": -24.0, "schief": true},
	{"modell": "notlager", "ort": Vector2(-8.8, 5.6), "drehung": 118.0},
	{"modell": "truemmer_a", "ort": Vector2(10.4, -8.0), "drehung": 35.0, "schief": true},
	{"modell": "truemmer_b", "ort": Vector2(-11.8, -1.0), "drehung": -20.0, "schief": true},
	{"modell": "truemmer_a", "ort": Vector2(-9.8, -8.5), "drehung": 200.0, "schief": true},
]
## Die oberen Leuchten geben echtes Licht, damit der Weg auch im Schatten des Schiffs warm wirkt.
const LICHT := 0.9

@onready var gelaende: Gelaende = $"../Boden"


func _ready() -> void:
	for eintrag in DINGE:
		_aufstellen(eintrag)


func _aufstellen(eintrag: Dictionary) -> void:
	var netz := Modelle.netz(eintrag.modell)
	var ort := gelaende.auf_boden(Vector3(eintrag.ort.x, 0, eintrag.ort.y))
	var basis_ := Basis(Vector3.UP, deg_to_rad(eintrag.drehung))
	if eintrag.get("schief", false):
		var hoch := gelaende.normale(ort.x, ort.z)
		basis_ = Basis(Quaternion(Vector3.UP, hoch)) * basis_
	var ding := StaticBody3D.new()
	ding.transform = Transform3D(basis_, ort)
	var bild := MeshInstance3D.new()
	bild.mesh = netz
	ding.add_child(bild)
	# An den dünnen Leuchten bleibt nichts hängen, sonst klemmt das Fahrzeug zwischen ihnen fest.
	if eintrag.modell != "wegleuchte":
		var form := CollisionShape3D.new()
		form.shape = netz.create_trimesh_shape()
		ding.add_child(form)
	add_child(ding)
	var groesse := netz.get_aabb().size
	(func() -> void: ($"../Bewuchs" as Bewuchs).verdecken(ding, Vector3(groesse.x, 0.5, groesse.z) * Vector3(0.8, 1.0, 0.8))).call_deferred()
	if eintrag.modell == "wegleuchte":
		var licht := OmniLight3D.new()
		licht.position.y = 0.95
		licht.light_color = Color(1.0, 0.78, 0.5)
		licht.light_energy = LICHT
		licht.light_specular = 0.0
		licht.omni_range = 3.5
		licht.distance_fade_enabled = true
		licht.distance_fade_begin = 30.0
		Innenraum.aussperren(licht)
		ding.add_child(licht)
