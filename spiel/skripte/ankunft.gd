class_name Ankunft
extends CanvasLayer
## Nach dem Absturz: Der Begleiter begrüßt den Spieler, scannt das Schiff und zeigt, welche Teile fehlen.

## Das Intro schaltet das ein. Ohne Intro, zum Beispiel beim Weiterspielen, kommt keine Ankunft.
static var abspielen: bool = false

## Dauer des Scans in Sekunden.
const SCANDAUER := 4.5

var laeuft: bool = false
var _ablauf: Tween
var _zeit: float = 0.0
## 0 heißt nah bei der Kamera, 1 neben dem Lichtring.
var _am_schiff: float = 0.0

@onready var spieler: Spieler = $"../Spieler"
@onready var begleiter: Begleiter = $"../Begleiter"
@onready var raumschiff: Raumschiff = $"../Raumschiff"
@onready var reparatur: Reparatur = $"../Reparatur"
@onready var kamera: Camera3D = $Kamera
@onready var scanner: Node3D = $Scanner
@onready var dunkel: ColorRect = $Dunkel
@onready var tafel: Control = $Tafel
@onready var liste: VBoxContainer = $Tafel/Rand/Liste
@onready var weiter: Label = $Weiter


func _ready() -> void:
	visible = false
	scanner.visible = false
	set_process(false)


func starten() -> void:
	abspielen = false
	laeuft = true
	visible = true
	tafel.visible = false
	weiter.visible = false
	set_process(true)
	spieler.process_mode = Node.PROCESS_MODE_DISABLED
	spieler.anzeige.visible = false
	begleiter.set_process(false)
	begleiter.scale = Vector3.ONE
	begleiter.auftreten(true)
	weiter.text = Tasten.einsetzen("{springen}: weiter")
	var schiff := raumschiff.global_position
	kamera.global_position = schiff + Vector3(9.5, 1.9, 10.0)
	kamera.look_at(schiff + Vector3(0, 1.8, -2.5))
	kamera.current = true
	dunkel.color.a = 1.0

	_ablauf = create_tween()
	_ablauf.tween_interval(1.0)
	_ablauf.tween_property(dunkel, "color:a", 0.0, 2.5)
	_ablauf.tween_callback(begleiter.sagen.bind(Sprueche.geist().ANKUNFT[0]))
	_ablauf.tween_interval(6.0)
	_ablauf.tween_callback(begleiter.sagen.bind(Sprueche.geist().ANKUNFT[1]))
	_ablauf.tween_interval(1.5)
	_ablauf.tween_callback(_scan_beginnen)
	_ablauf.tween_method(_scannen, 0.0, 1.0, SCANDAUER)
	_ablauf.tween_callback(scanner.hide)
	_ablauf.tween_callback(_tafel_zeigen)
	for nummer in Schiffsteile.LISTE.size():
		_ablauf.tween_interval(0.55)
		_ablauf.tween_callback(_zeile_zeigen.bind(nummer))
	_ablauf.tween_interval(0.6)
	_ablauf.tween_callback(begleiter.sagen.bind(Sprueche.geist().ANKUNFT[2]))
	_ablauf.tween_callback(weiter.show)


## Der Begleiter begrüßt den Spieler aus der Nähe. Beim Scan fliegt er neben dem Lichtring am Schiff entlang
## und kommt danach zurück.
func _process(delta: float) -> void:
	_zeit += delta
	_am_schiff = move_toward(_am_schiff, 1.0 if scanner.visible else 0.0, delta / 1.2)
	var nah := kamera.global_transform * Vector3(-2.3, 0.0, -3.4)
	var am_ring := scanner.global_position + Vector3(6.4, 2.2, 0.0)
	begleiter.global_position = nah.lerp(am_ring, smoothstep(0.0, 1.0, _am_schiff)) + Vector3.UP * sin(_zeit * 1.6) * 0.1
	begleiter.look_at(raumschiff.global_position + Raumschiff.MITTE if scanner.visible else kamera.global_position)


func _unhandled_input(event: InputEvent) -> void:
	if laeuft and (event.is_action_pressed("springen") or event.is_action_pressed("menue")):
		get_viewport().set_input_as_handled()
		beenden()


## Gibt dem Spieler die Steuerung. Die Kamera gleitet vorher in seinen Kopf.
func beenden() -> void:
	if not laeuft:
		return
	laeuft = false
	_ablauf.kill()
	scanner.visible = false
	tafel.visible = false
	weiter.visible = false
	dunkel.color.a = 0.0
	spieler.process_mode = Node.PROCESS_MODE_INHERIT
	# Der Spieler schaut am Anfang auf das Schiff. Erst nach einem Bild sitzt sein Kopf richtig.
	await get_tree().process_frame
	var ziel := spieler.kamera.global_transform
	var gleiten := create_tween()
	gleiten.tween_property(kamera, "global_transform", ziel, 1.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	gleiten.tween_callback(_uebergeben)


func _uebergeben() -> void:
	visible = false
	set_process(false)
	spieler.kamera.current = true
	spieler.anzeige.visible = true
	begleiter.set_process(true)
	begleiter.auftreten(false)


func _scan_beginnen() -> void:
	scanner.visible = true
	Klang.spielen("scan")


## Schiebt den Lichtring vom Bug zum Heck und wieder zurück. anteil läuft von 0 bis 1.
func _scannen(anteil: float) -> void:
	var hin_und_her := 1.0 - absf(1.0 - 2.0 * anteil)
	scanner.global_position = raumschiff.global_position + Vector3(0, 1.6, lerpf(-18.5, 5.0, hin_und_her))


func _tafel_zeigen() -> void:
	for zeile in liste.get_children().slice(1):
		zeile.queue_free()
	tafel.visible = true


func _zeile_zeigen(nummer: int) -> void:
	var zeile := Label.new()
	zeile.theme_type_variation = "Ueberschrift"
	zeile.add_theme_color_override("font_color", Farben.SIGNAL_SCHRIFT)
	zeile.text = "%s fehlt: %s" % [Schiffsteile.LISTE[nummer].name, Schiffsteile.lage[nummer].schaden]
	liste.add_child(zeile)
	Klang.spielen("klick")
