class_name Hand
extends Node3D
## Zeigt im Bild, was man in der Hotbar gewählt hat, und lässt es beim Sammeln schwingen.

var _bewegung: Tween
var _gezeigt: String = ""
var _bild := MeshInstance3D.new()

@onready var spieler: Spieler = owner


func _ready() -> void:
	_bild.position.y = -0.25
	_bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_bild)
	(owner.get_node("Verbesserungen") as Verbesserungen).geaendert.connect(_auffrischen)


## Zeigt dieses Werkzeug. Ein leerer Name heißt: nichts in der Hand.
func zeigen(werkzeug: String) -> void:
	if werkzeug != _gezeigt:
		_gezeigt = werkzeug
		_auffrischen()


func _auffrischen() -> void:
	_bild.visible = not _gezeigt.is_empty()
	if not _bild.visible:
		return
	_bild.mesh = Modelle.netz(Werkzeuge.LISTE[_gezeigt].modell)
	_bild.material_overlay = Anbauten.glanz(_gezeigt, spieler.verbesserungen.stufen)
	# Äxte und Hacken zeigen mit der Schneide nach vorn, das Lasergerät mit der Mündung.
	_bild.rotation.y = 0.0 if _gezeigt == Laser.GERAET else -PI / 2.0
	_bild.position.y = -0.15 if _gezeigt == Laser.GERAET else -0.25


func schwingen() -> void:
	if _bewegung:
		_bewegung.kill()
	_bewegung = create_tween()
	_bewegung.tween_property(self, "rotation:x", -0.9, 0.1)
	_bewegung.tween_property(self, "rotation:x", 0.0, 0.2)
