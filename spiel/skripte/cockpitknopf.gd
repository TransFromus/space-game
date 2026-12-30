class_name Cockpitknopf
extends Cockpitteil
## Ein farbiger Taster auf dem Bedienpult. Jeder hat seine eigene Farbe, und auf ihm steht kein Text: Was er tut,
## steht auf dem Bildschirm genau darüber und in der Bildmitte, wenn man ihn ansieht.
## Dunkel heißt gesperrt, langsames Blinken heißt "drück mich als Nächstes", ruhiges Leuchten heißt "läuft".

enum Licht { AUS, FREI, AN }

## So weit geht er beim Drücken hinein, in Metern.
const HUB := 0.013
## So viel Farbe bleibt einem gesperrten Knopf.
const DUNKEL := 0.8

@export var farbe := Color.WHITE

## Wie er gerade heißt. Das steht auf dem Bildschirm.
var aufschrift: String = ""
## Was er gerade tut. Leer heißt: Er ist gesperrt, dann steht der Grund in sperre.
var aufgabe: String = ""
var sperre: String = ""

var _licht: Licht = Licht.AUS
var _zeit: float = 0.0
var _druck: Tween

@onready var kappe: MeshInstance3D = $Kappe
@onready var _ruhelage: float = kappe.position.z


func _process(delta: float) -> void:
	# Der Knopf, der als Nächstes dran ist, wird langsam heller und dunkler.
	if _licht == Licht.FREI:
		_zeit += delta
		kappe.set_instance_shader_parameter("lampen_an", 0.72 + 0.38 * sin(_zeit * 4.0))


## Stellt Namen und Licht ein. Ohne Aufgabe ist er gesperrt, und grund sagt, warum.
func stellen(name_: String, licht: Licht, neue_aufgabe: String, grund: String = "") -> void:
	aufgabe = neue_aufgabe
	sperre = grund
	aufschrift = name_
	pult.anzeige.beschriften(self, licht)
	if licht != _licht or kappe.mesh == null:
		_licht = licht
		_zeit = 0.0
		kappe.mesh = Modelle.netz("knopf_aus" if licht == Licht.AUS else "knopf_an")
		kappe.set_instance_shader_parameter("anstrich", farbe.lerp(Farben.TINTE, 1.0 - DUNKEL) if licht == Licht.AUS else farbe)
		kappe.set_instance_shader_parameter("lampen_an", 1.0)


func hinweis_text(_figur: Node3D) -> String:
	return pult.knopf_hinweis(self)


func benutzen(_figur: Node3D) -> void:
	pult.druecken(self)


## Die Kappe geht hinein und kommt wieder heraus.
func eindruecken() -> void:
	if _druck:
		_druck.kill()
	_druck = create_tween()
	_druck.tween_property(kappe, "position:z", _ruhelage - HUB, 0.05)
	_druck.tween_property(kappe, "position:z", _ruhelage, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
