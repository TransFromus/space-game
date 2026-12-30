class_name Innenraum
extends Node3D
## Die Räume des Raumschiffs mit allem, was darin steht. Die Lobby und das Schiff auf dem Planeten benutzen beide diese Szene.
##
## Sie startet auch allein: in Godot innenraum.tscn öffnen und F6 drücken. Dann stellt sie selbst eine Figur hinein.

const EINGANG := Vector3(0, 0.05, -0.9)
## Wo die Augen sind, wenn man im Pilotensitz sitzt, und wo man nach dem Aufstehen steht.
const AUGEN_IM_SITZ := Vector3(0, 1.5, -12.75)
const HINTER_DEM_SITZ := Vector3(0, 0.05, -11.5)
## Mitten in der Schleuse. Hier wacht man auf, wenn man draußen keine Luft mehr hatte.
const IN_DER_SCHLEUSE := Vector3(0, 0.05, 1.5)
## Der Platz in allen Räumen zusammen.
const PLATZ := AABB(Vector3(-3.2, -0.4, -14.6), Vector3(6.4, 3.4, 17.2))
## Auf dieser Ebene liegen alle Modelle des Schiffs. Das Licht der Lampen ist in ihnen schon eingerechnet
## (werkzeuge/schiff.py). Die Lichter in dieser Szene lassen die Ebene aus und beleuchten nur, was sich bewegt.
const EBENE := 1 << 11
## So laut ist das Rauschen der Lüftung.
const RAUSCHEN := 0.45

## Bestimmt, was der Pilotensitz tut: die Lobby oder das Raumschiff.
## Dieser Knoten braucht die Funktionen sitz_hinweis() und hinsetzen().
var steuer: Node
## Für diese Figur gehen die Türen auf.
var figur: Node3D:
	set(neu):
		figur = neu
		$Tuer.figur = neu
		schleuse.figur = neu
var _rauschen: AudioStreamPlayer

@onready var schleuse: Schleuse = $Schleuse
@onready var lichter: Raumlicht = $Raumlicht
## Bewegt sich beim Fliegen mit (cockpit.gd).
@onready var steuerhorn: Node3D = $Steuerhorn


func _ready() -> void:
	auf_ebene_legen(self)
	# Die Außenhaut hält die Sonne ab. Was drinnen steht, muss deshalb nicht noch einmal in jeden Schatten.
	for bild: GeometryInstance3D in find_children("*", "MeshInstance3D", true, false):
		bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if get_tree().current_scene == self:
		_allein_starten()


## Gibt Wänden und Möbeln eine Kollision. Im Titelbild geht niemand hinein, dort fehlt sie.
func begehbar_machen() -> void:
	fest_machen($Raum, "innen_kollision")
	_rauschen = Klang.dauerton("schiffsraum")
	_rauschen.volume_linear = 0.0
	add_child(_rauschen)
	_rauschen.play()


## Drinnen hört man die Lüftung, draußen nicht.
func _process(delta: float) -> void:
	if _rauschen and figur:
		var ziel := RAUSCHEN if ist_drinnen(figur.global_position) else 0.0
		_rauschen.volume_linear = move_toward(_rauschen.volume_linear, ziel, delta * 0.6)


## Ist dieser Punkt in einem der Räume?
func ist_drinnen(punkt: Vector3) -> bool:
	return PLATZ.has_point(to_local(punkt))


## Gibt einem Körper eine Kollision mit der Form eines Modells aus res://modelle/.
static func fest_machen(koerper: CollisionObject3D, modell: String) -> void:
	var form := CollisionShape3D.new()
	form.shape = Modelle.netz(modell).create_trimesh_shape()
	koerper.add_child(form)


static func auf_ebene_legen(knoten: Node) -> void:
	for bild: VisualInstance3D in knoten.find_children("*", "MeshInstance3D", true, false):
		bild.layers = EBENE


## Ein Stück Weltraum, eine Figur und eine verriegelte Schleuse, mehr braucht es nicht.
func _allein_starten() -> void:
	begehbar_machen()
	var himmel: Umgebung = load("res://szenen/umgebung.tscn").instantiate()
	himmel.stil = load("res://planeten/weltraum.tres")
	add_child(himmel)
	schleuse.verriegelt = true
	var neue: Lobbyfigur = load("res://szenen/lobbyfigur.tscn").instantiate()
	neue.position = EINGANG
	add_child(neue)
	figur = neue
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
