class_name Raumlicht
extends Node3D
## Das Licht in den Räumen des Schiffs. Jeder Raum hat seinen eigenen Lichtschalter an der Wand (lichtschalter.gd).
##
## Das Licht der Lampen ist in den Modellen schon eingerechnet (werkzeuge/schiff.py). Hier steht nur, wie viel davon
## in welchem Raum gerade zählt. Wände und Möbel rechnen das im Shader aus (lack.gdshader), einzelne Geräte bekommen eine Zahl.
## Ganz dunkel wird es nie: Bildschirme leuchten weiter, und durch offene Türen fällt Licht aus dem Raum daneben.

signal geschaltet

## Dieselbe Reihenfolge steht in lack.gdshader.
enum Raum { SCHLEUSE, TECHNIK, WOHNEN, GANG, BAD, KABINE_LINKS, PFLANZEN, KABINE_RECHTS, BRUECKE }

const NAMEN: Array[String] = ["in der Schleuse", "im Technikdeck", "im Gemeinschaftsraum", "im Gang", "im Bad", "in der linken Kabine", "im Pflanzenraum", "in der rechten Kabine", "auf der Brücke"]
## Jeder Schalter: Raum, Ort an der Wand und wohin er schaut (in Grad um die Hochachse, 0 ist nach vorn).
const SCHALTER: Array[Array] = [
	[Raum.SCHLEUSE, Vector3(1.05, 1.25, 0.497), 180.0],
	[Raum.TECHNIK, Vector3(1.05, 1.25, 0.303), 0.0],
	[Raum.TECHNIK, Vector3(2.0, 1.25, -2.253), 180.0],
	[Raum.WOHNEN, Vector3(2.0, 1.25, -2.547), 0.0],
	[Raum.WOHNEN, Vector3(1.25, 1.25, -6.453), 180.0],
	[Raum.GANG, Vector3(-0.923, 1.25, -6.82), -90.0],
	[Raum.GANG, Vector3(-0.923, 1.25, -10.2), -90.0],
	[Raum.BAD, Vector3(-1.077, 1.25, -8.03), 90.0],
	[Raum.KABINE_LINKS, Vector3(-1.077, 1.25, -8.72), 90.0],
	[Raum.PFLANZEN, Vector3(1.75, 1.25, -8.173), 180.0],
	[Raum.KABINE_RECHTS, Vector3(1.077, 1.25, -8.72), -90.0],
	[Raum.BRUECKE, Vector3(1.25, 1.25, -10.747), 0.0],
]
## Geräte, die ein eigenes Modell haben, und der Raum, in dem sie stehen.
const EINZELN: Dictionary[String, Raum] = {
	"Werkbank": Raum.TECHNIK, "Kleiderschrank": Raum.SCHLEUSE, "Tuer": Raum.GANG, "Steuerhorn": Raum.BRUECKE,
	"Schleuse/InnenRechts": Raum.TECHNIK, "Schleuse/InnenLinks": Raum.TECHNIK,
	"Schleuse/AussenRechts": Raum.SCHLEUSE, "Schleuse/AussenLinks": Raum.SCHLEUSE,
}
## Die echten Lampen für alles, was sich bewegt.
const LAMPEN: Dictionary[String, Raum] = {
	"Technik1": Raum.SCHLEUSE, "Technik2": Raum.TECHNIK, "Wohnen": Raum.WOHNEN, "Gang": Raum.GANG, "Bruecke": Raum.BRUECKE,
}
## So viel Licht bleibt, wenn es aus ist, und so viele Sekunden dauert der Wechsel.
const REST := 0.04
const DAUER := 0.25

## Fällt im Schiff der Strom aus, werden alle Räume und Bildschirme auf einmal dunkler (cockpit.gd).
var bordlicht: float = 1.0:
	set(neu):
		bordlicht = neu
		_verteilen()
## Der Regler am Bedienpult.
var schirme_der_bruecke: float = 1.0:
	set(neu):
		schirme_der_bruecke = neu
		_verteilen()

var _an: Array[bool] = []
var _hell: PackedFloat32Array = []
var _stoff: ShaderMaterial
var _staerken: Dictionary[String, float] = {}

@onready var raum: Innenraum = get_parent()


func _ready() -> void:
	for nummer in NAMEN.size():
		_an.append(true)
		_hell.append(1.0)
	for lampe in LAMPEN:
		_staerken[lampe] = (raum.get_node("Lichter/" + lampe) as OmniLight3D).light_energy
	# Nur Wände und Möbel rechnen nach Räumen. Beide teilen sich dafür ein eigenes Material.
	_stoff = load("res://szenen/material/lack.tres").duplicate()
	for bild: MeshInstance3D in raum.get_node("Raum").find_children("*", "MeshInstance3D", true, false):
		for flaeche in bild.mesh.get_surface_count():
			if (bild.mesh.surface_get_material(flaeche) as ShaderMaterial).shader == _stoff.shader:
				bild.set_surface_override_material(flaeche, _stoff)
	for eintrag in SCHALTER:
		var schalter := Lichtschalter.new()
		schalter.nummer = eintrag[0]
		schalter.lichter = self
		schalter.position = eintrag[1]
		schalter.rotation.y = deg_to_rad(eintrag[2])
		add_child(schalter)
	set_process(false)
	_verteilen()


func ist_an(nummer: Raum) -> bool:
	return _an[nummer]


func schalten(nummer: Raum, an: bool) -> void:
	if _an[nummer] == an:
		return
	_an[nummer] = an
	set_process(true)
	geschaltet.emit()


func _process(delta: float) -> void:
	var fertig := true
	for nummer in _an.size():
		var ziel := 1.0 if _an[nummer] else REST
		_hell[nummer] = move_toward(_hell[nummer], ziel, delta / DAUER)
		fertig = fertig and _hell[nummer] == ziel
	_verteilen()
	if fertig:
		set_process(false)


func _verteilen() -> void:
	if _stoff == null:
		return
	_stoff.set_shader_parameter("raumweise", _an.has(false) or is_processing() or schirme_der_bruecke < 1.0)
	_stoff.set_shader_parameter("raumlicht", _hell)
	_stoff.set_shader_parameter("schirme_vorn", schirme_der_bruecke)
	Modelle.beleuchten(raum.get_node("Raum"), bordlicht, bordlicht)
	for weg in EINZELN:
		Modelle.beleuchten(raum.get_node(weg), _hell[EINZELN[weg]] * bordlicht, bordlicht)
	for lampe in LAMPEN:
		(raum.get_node("Lichter/" + lampe) as OmniLight3D).light_energy = _staerken[lampe] * _hell[LAMPEN[lampe]] * bordlicht
	var pult := raum.get_node_or_null("../Bedienpult")
	if pult:
		for teil: String in ["Gehaeuse", "Ablage"]:
			Modelle.beleuchten(pult.get_node(teil), _hell[Raum.BRUECKE] * bordlicht, bordlicht)


## Für den Spielstand.
func daten() -> Array:
	return _an.duplicate()


func laden(gespeichert: Array) -> void:
	for nummer in _an.size():
		_an[nummer] = bool(gespeichert[nummer]) if nummer < gespeichert.size() else true
		_hell[nummer] = 1.0 if _an[nummer] else REST
	_verteilen()
	geschaltet.emit()
