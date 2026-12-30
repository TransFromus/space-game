class_name Hand
extends Node3D
## Zeigt im Bild, was man in der Hotbar gewählt hat, und lässt es beim Sammeln schwingen.

## Das Lasergerät hat seine eigenen Leuchten, seinen Bildschirm und den Strahl.
var lasergeraet := Lasergeraet.new()

var _bewegung: Tween
var _gezeigt: String = ""
## Daran hängen Werkzeug und Faust. Er steht etwas schräg, wie man eine Axt wirklich hält.
var _griff := Node3D.new()
var _bild := MeshInstance3D.new()
var _faust := MeshInstance3D.new()

@onready var spieler: Spieler = owner


func _ready() -> void:
	_faust.mesh = Modelle.netz("rechte_hand")
	add_child(_griff)
	for bild: MeshInstance3D in [_bild, _faust]:
		bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_griff.add_child(bild)
	lasergeraet.position.y = -0.15
	_griff.add_child(lasergeraet)
	(owner.get_node("Verbesserungen") as Verbesserungen).geaendert.connect(_auffrischen)


func auffrischen() -> void:
	_auffrischen()


## Zeigt dieses Werkzeug. Ein leerer Name heißt: nichts in der Hand.
func zeigen(werkzeug: String) -> void:
	if werkzeug != _gezeigt:
		_gezeigt = werkzeug
		_auffrischen()


func _auffrischen() -> void:
	_griff.visible = not _gezeigt.is_empty()
	if not _griff.visible:
		return
	# Äxte und Hacken zeigen mit der Schneide nach vorn, das Lasergerät mit der Mündung.
	var laser := _gezeigt == Laser.GERAET
	var roller := _gezeigt == Maler.GERAET
	lasergeraet.visible = laser
	_bild.visible = not laser
	if not laser:
		_bild.mesh = Modelle.netz(Werkzeuge.LISTE[_gezeigt].modell)
		_bild.material_overlay = Anbauten.glanz(_gezeigt, spieler.verbesserungen.stufen)
	_griff.rotation = Vector3.ZERO if laser else Vector3(-0.2, 0.15, 0.2)
	# Etwas weiter in die Mitte, damit die Hinweise rechts den kleinen Bildschirm nicht verdecken.
	_griff.position = Vector3(-0.06, 0.02, 0) if laser else Vector3.ZERO
	_bild.rotation.y = 0.0 if roller else -PI / 2.0
	if roller:
		# Auf der Walze sieht man die gewählte Farbe.
		Anstrich.zeigen(_griff, spieler.maler.wahl)
	_bild.position.y = -0.25
	# Die Faust sitzt am Griff: beim Lasergerät hinten und schräg, sonst unten am Stiel.
	_faust.position = Vector3(0, -0.075, 0.08) if laser else Vector3(0, -0.13, 0)
	_faust.rotation.x = -0.35 if laser else 0.0


func schwingen() -> void:
	if _bewegung:
		_bewegung.kill()
	_bewegung = create_tween()
	_bewegung.tween_property(self, "rotation:x", -0.9, 0.1)
	_bewegung.tween_property(self, "rotation:x", 0.0, 0.2)
