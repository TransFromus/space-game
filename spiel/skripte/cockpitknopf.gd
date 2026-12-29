class_name Cockpitknopf
extends StaticBody3D
## Ein Knopf auf dem Bedienpult. Dunkel heißt gesperrt, orange heißt "drück mich als Nächstes", grün heißt "läuft".
## Man sieht ihn an und drückt mit der linken Maustaste oder mit der Taste zum Benutzen.

enum Licht { AUS, FREI, AN }

const MODELLE: Array[String] = ["knopf_aus", "knopf_frei", "knopf_an"]
## So weit geht er beim Drücken hinein, in Metern.
const HUB := 0.013

## Was er gerade tut. Leer heißt: Er ist gesperrt, dann steht der Grund in sperre.
var aufgabe: String = ""
var sperre: String = ""

var _licht: Licht = Licht.AUS
var _zeit: float = 0.0
var _druck: Tween

@onready var pult: Bedienpult = owner
@onready var kappe: MeshInstance3D = $Kappe
@onready var schrift: Label3D = $Kappe/Schrift
@onready var _ruhelage: float = kappe.position.z


func _process(delta: float) -> void:
	# Der Knopf, der als Nächstes dran ist, wird langsam heller und dunkler.
	if _licht == Licht.FREI:
		_zeit += delta
		kappe.set_instance_shader_parameter("lampen_an", 0.86 + 0.24 * sin(_zeit * 4.0))


## Stellt Beschriftung und Licht ein. Ohne Aufgabe ist er gesperrt, und grund sagt, warum.
func stellen(aufschrift: String, licht: Licht, neue_aufgabe: String, grund: String = "") -> void:
	aufgabe = neue_aufgabe
	sperre = grund
	schrift.text = aufschrift
	schrift.modulate = Color(Farben.PAPIER, 0.4) if licht == Licht.AUS else Farben.TINTE_TIEF
	if licht != _licht or kappe.mesh == null:
		_licht = licht
		_zeit = 0.0
		kappe.mesh = Modelle.netz(MODELLE[licht])
		kappe.set_instance_shader_parameter("lampen_an", 1.0)


## Schaut jemand mit diesen Augen genau auf den Knopf?
func getroffen(augen: Transform3D) -> bool:
	var von_hier: Transform3D = $Form.global_transform.affine_inverse() * augen
	var groesse: Vector3 = $Form.shape.size
	return AABB(-groesse / 2.0, groesse).intersects_ray(von_hier.origin, -von_hier.basis.z) != null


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
