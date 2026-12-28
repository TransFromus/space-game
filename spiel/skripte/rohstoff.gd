class_name Rohstoff
extends StaticBody3D
## Etwas zum Sammeln, zum Beispiel ein Baum oder ein Stein. Wächst nach einer Weile nach.

## Name im Inventar. Muss in rohstoffe.gd stehen.
@export var art: String = "Holz"
## Mit diesem Werkzeug bekommt man mehr.
@export var werkzeug: String = "Axt"
## Wie oft man hier zuschlagen kann, bevor nichts mehr übrig ist.
@export var schlaege: int = 3
## Sekunden, bis der Rohstoff wieder da ist.
@export var nachwachsen: float = 60.0

## Name des Modells und seine Größe. Beides sucht insel.gd aus.
var modell: String
var groesse: float = 1.0
## Wie schnell er nachwächst. 2.0 heißt doppelt so schnell.
var wachstum: float = 1.0
## Eine Drohne ist schon unterwegs hierher.
var vergeben: bool = false
var uebrig: int
var _wartezeit: float = 0.0
var _bewegung: Tween

@onready var netz: MeshInstance3D = $Netz
@onready var kollision: CollisionShape3D = $Kollision


func _ready() -> void:
	add_to_group("rohstoffe")
	uebrig = schlaege
	netz.mesh = Modelle.netz(modell)
	netz.scale = Vector3.ONE * groesse
	if not Rohstoffe.LISTE[art].faellt_um:
		kollision.shape = Modelle.form(netz.mesh)
		kollision.scale = Vector3.ONE * groesse
	set_physics_process(false)


func hinweis_text(_spieler: Spieler) -> String:
	return "{abbauen}: %s abbauen" % art


## Ein Schlag. Gibt false zurück, wenn schon alles abgebaut ist.
func abbauen() -> bool:
	if uebrig <= 0:
		return false
	uebrig -= 1
	if uebrig == 0:
		# Ohne Kollision und unsichtbar warten, bis der Rohstoff nachgewachsen ist.
		_verschwinden()
		kollision.set_deferred("disabled", true)
		_wartezeit = nachwachsen
		set_physics_process(true)
	else:
		_wackeln()
	return true


## Ein kurzes Zittern nach jedem Schlag. Steine werden dabei auch kleiner.
func _wackeln() -> void:
	if not Rohstoffe.LISTE[art].faellt_um:
		netz.scale *= 0.85
	_neue_bewegung()
	_bewegung.tween_property(netz, "rotation:z", 0.035, 0.05)
	_bewegung.tween_property(netz, "rotation:z", -0.025, 0.08)
	_bewegung.tween_property(netz, "rotation:z", 0.0, 0.1)


## Ein Baum kippt um, ein Stein zerbröselt.
func _verschwinden() -> void:
	_neue_bewegung()
	if Rohstoffe.LISTE[art].faellt_um:
		_bewegung.tween_property(netz, "rotation:z", PI / 2.0, 1.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		_bewegung.tween_interval(0.5)
	_bewegung.tween_property(netz, "scale", Vector3.ONE * 0.01, 0.2)
	_bewegung.tween_callback(netz.hide)


func _neue_bewegung() -> void:
	if _bewegung:
		_bewegung.kill()
	netz.rotation.z = 0.0
	_bewegung = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)


func _physics_process(delta: float) -> void:
	_wartezeit -= delta * wachstum
	if _wartezeit > 0.0:
		return
	if _platz_belegt():
		# Dort steht jetzt ein Bauteil oder der Spieler. In fünf Sekunden noch einmal schauen.
		_wartezeit = 5.0
		return
	uebrig = schlaege
	netz.visible = true
	_neue_bewegung()
	_bewegung.tween_property(netz, "scale", Vector3.ONE * groesse, 1.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	kollision.disabled = false
	set_physics_process(false)


func _platz_belegt() -> bool:
	var frage := PhysicsShapeQueryParameters3D.new()
	frage.shape = kollision.shape
	frage.transform = kollision.global_transform
	for treffer in get_world_3d().direct_space_state.intersect_shape(frage):
		if not treffer.collider.is_in_group("gelaende"):
			return true
	return false
