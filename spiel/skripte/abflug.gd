class_name Abflug
extends CanvasLayer
## Das Ende: Das Raumschiff fliegt in den Orbit, die Kamera steigt hoch über die Insel, das Bild wird schwarz,
## und der Abspann rollt. Danach geht es zurück ins Hauptmenü. Das Schiff bewegt cockpit.gd.

## Von wann bis wann das Bild schwarz wird, in Sekunden. Danach kommt der Abspann.
const SCHWARZ_AB := 9.0
const SCHWARZ_BIS := 12.0
## Wo die Kamera anfängt, vom Schiff aus gesehen. So hoch bleibt sie mindestens über dem Boden.
const KAMERAPLATZ := Vector3(9.0, 3.5, 17.0)
const BODENABSTAND := 4.0
## Wie schnell sie dem Schiff folgt, nach oben und nach vorn. Bei 1 ist sie genauso schnell: Erst steigt sie etwas
## schneller als das Schiff und schaut auf die Insel hinunter, am Ende zieht es an ihr vorbei in den Himmel.
const FOLGT_AM_ANFANG := Vector2(1.25, 0.6)
const FOLGT_AM_ENDE := Vector2(0.95, 0.42)

var laeuft: bool = false
## Bleibt im Spielstand gespeichert.
var geschafft: bool = false

var _zeit: float = 0.0
## Wo die Kamera und die Mitte des Schiffs am Anfang waren.
var _start: Vector3
var _schiff_am_start: Vector3
var _ablauf: Tween

@onready var spieler: Spieler = $"../Spieler"
@onready var begleiter: Begleiter = $"../Begleiter"
@onready var raumschiff: Raumschiff = $"../Raumschiff"
@onready var kamera: Camera3D = $Kamera
@onready var dunkel: ColorRect = $Dunkel
@onready var abspann: Abspann = $Abspann


func _ready() -> void:
	visible = false
	set_process(false)
	abspann.fertig.connect(_zum_hauptmenue)


func starten() -> void:
	if laeuft:
		return
	laeuft = true
	geschafft = true
	$"../Spielstand".speichern()
	spieler.process_mode = Node.PROCESS_MODE_DISABLED
	spieler.anzeige.visible = false
	begleiter.set_process(false)
	begleiter.scale = Vector3.ONE
	begleiter.auftreten(true)
	_start = raumschiff.global_transform * (Raumschiff.MITTE + KAMERAPLATZ)
	_schiff_am_start = raumschiff.global_transform * Raumschiff.MITTE
	kamera.current = true
	$Hinweis.text = Tasten.einsetzen("{springen}: überspringen")
	visible = true
	set_process(true)
	_process(0.0)

	# Der zweite Satz wartet, bis der erste zu Ende ist.
	_ablauf = create_tween()
	_ablauf.tween_interval(1.0)
	_ablauf.tween_callback(begleiter.sagen.bind(Sprueche.geist().ENDE[0]))
	_ablauf.tween_interval(maxf(4.0, Klang.sprechdauer(Sprueche.geist().ENDE[0]) + 0.4))
	_ablauf.tween_callback(begleiter.sagen.bind(Sprueche.geist().ENDE[1]))


## Die Kamera steigt mit dem Schiff, bis man die ganze Insel unter sich sieht. Dann fliegt es ihr davon.
func _process(delta: float) -> void:
	_zeit += delta
	var schiff := raumschiff.get_global_transform_interpolated()
	var mitte := schiff * Raumschiff.MITTE
	var weg := mitte - _schiff_am_start
	var folgt := FOLGT_AM_ANFANG.lerp(FOLGT_AM_ENDE, smoothstep(3.0, SCHWARZ_BIS, _zeit))
	var ort := _start + Vector3(weg.x * folgt.y, weg.y * folgt.x, weg.z * folgt.y)
	ort.y = maxf(ort.y, spieler.gelaende.hoehe(ort.x, ort.z) + BODENABSTAND)
	kamera.global_position = ort
	# Das Schiff steht etwas über der Bildmitte, so bleibt unten die Insel im Bild.
	kamera.look_at(mitte + Vector3.DOWN * ort.distance_to(mitte) * 0.14)
	begleiter.global_position = schiff * Vector3(5.4, 3.6, -0.45)
	begleiter.look_at(kamera.global_position)
	dunkel.color.a = maxf(1.0 - _zeit / 0.8, smoothstep(SCHWARZ_AB, SCHWARZ_BIS, _zeit))
	if _zeit >= SCHWARZ_BIS:
		_abspann_zeigen()


func _unhandled_input(event: InputEvent) -> void:
	if not laeuft or not (event.is_action_pressed("springen") or event.is_action_pressed("menue")):
		return
	if abspann.visible:
		_zum_hauptmenue()
	else:
		_abspann_zeigen()


func _abspann_zeigen() -> void:
	set_process(false)
	_ablauf.kill()
	dunkel.color.a = 1.0
	begleiter.sprechblase.hide()
	Klang.geist.schweigen()
	Klang.computer_meldet("im_weltraum")
	abspann.rollen("Spielzeit: %d Minuten\nDrohnen: %d\nBauteile: %d" % [roundi(begleiter.gemeinsame_zeit / 60.0),
			spieler.baumeister.anzahl("Drohnenstation"), get_tree().get_nodes_in_group("bauteile").size()])


func _zum_hauptmenue() -> void:
	set_process_unhandled_input(false)
	Klang.schweigen()
	get_tree().change_scene_to_file("res://szenen/titel.tscn")
