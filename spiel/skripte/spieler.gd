class_name Spieler
extends CharacterBody3D
## Spielfigur mit Ego-Kamera.
## Laufen: WASD oder Pfeiltasten. Umsehen: Maus. Springen: Leertaste. Sammeln: E (gedrückt halten).
## Gebaut wird im Skript baumeister.gd.

## Meldet, wenn etwas Besonderes passiert. Der Begleiter hört darauf.
signal erlebnis(name: String)

## Laufgeschwindigkeit in Metern pro Sekunde.
@export var tempo: float = 5.0
## Wie schnell die Figur ihr Tempo ändert (Meter pro Sekunde, pro Sekunde).
@export var beschleunigung: float = 40.0
## Absprung-Tempo in Metern pro Sekunde. 5 ergibt etwa 1,3 Meter Sprunghöhe.
@export var sprungkraft: float = 5.0
## Drehung in Radiant pro Pixel Mausbewegung.
@export var maus_empfindlichkeit: float = 0.0025
## Wie weit man nach oben und unten schauen kann, in Grad.
@export var max_blickwinkel: float = 85.0

## Sekunden zwischen zwei Schlägen beim Sammeln.
@export var schlagpause: float = 0.35
## So viel gibt ein Schlag mit dem passenden Werkzeug. Ohne Werkzeug ist es immer 1.
@export var ausbeute_mit_werkzeug: int = 3
## Im Wasser kommt man langsamer voran.
@export var wasser_faktor: float = 0.55
## So tief steht man im Wasser, bevor man anfängt zu schwimmen.
@export var schwimmtiefe: float = 1.1
## Weiter als so viele Meter vom Raumschiff kommt man nicht, dort ist nur noch Meer.
@export var weltrand: float = 192.0
## Fällt die Figur tiefer als dieser Wert, kommt sie zurück zum Startpunkt.
@export var absturz_hoehe: float = -20.0

var startpunkt: Transform3D
## Mit einem Schiffsteil in den Händen läuft man langsamer.
var traegt_teil: bool = false
var _pause: float = 0.0
var _schrittweg: float = 0.0

@onready var gelaende: Gelaende = $"../Boden"
@onready var kopf: Node3D = $Kopf
@onready var kamera: Camera3D = $Kopf/Kamera
@onready var anzeige: CanvasLayer = $Anzeige
@onready var greifstrahl: RayCast3D = $Kopf/Kamera/Greifstrahl
@onready var dachstrahl: RayCast3D = $Dachstrahl
@onready var hand: Hand = $Kopf/Kamera/Hand
@onready var inventar: Inventar = $Inventar
@onready var sauerstoff: Sauerstoff = $Sauerstoff
@onready var verbesserungen: Verbesserungen = $Verbesserungen
@onready var baumeister: Baumeister = $Baumeister


func _ready() -> void:
	# Schritt 1: Die Maus im Fenster festhalten, damit sie nur den Blick steuert.
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	global_position = gelaende.auf_boden(global_position) + Vector3.UP * 0.1
	startpunkt = global_transform
	# An Bäumen und Felsen vorbeigleiten, statt an ihnen hängen zu bleiben.
	floor_block_on_wall = false
	greifstrahl.add_exception(self)
	dachstrahl.add_exception(self)
	sauerstoff.leer.connect(_ersticken)


func _unhandled_input(event: InputEvent) -> void:
	# Schritt 2: Umsehen. Links/rechts dreht die ganze Figur, hoch/runter nur den Kopf.
	# So läuft "vorwärts" immer dorthin, wohin die Figur schaut, ohne vom Boden abzuheben.
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var empfindlichkeit := maus_empfindlichkeit * Einstellungen.maus
		rotate_y(-event.screen_relative.x * empfindlichkeit)
		var grenze := deg_to_rad(max_blickwinkel)
		kopf.rotation.x = clampf(
			kopf.rotation.x - event.screen_relative.y * empfindlichkeit, -grenze, grenze
		)
	elif event.is_action_pressed("sammeln"):
		_benutzen()
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	# Schritt 3: Schwerkraft zieht die Figur nach unten, solange sie in der Luft ist.
	# In tiefem Wasser trägt stattdessen der Auftrieb.
	if global_position.y < Gelaende.WASSER - schwimmtiefe:
		var auftrieb := (Gelaende.WASSER - schwimmtiefe - global_position.y) * 3.0
		velocity.y = move_toward(velocity.y, minf(auftrieb, 2.5), 15.0 * delta)
	elif not is_on_floor():
		velocity += get_gravity() * delta
	elif Input.is_action_just_pressed("springen"):
		velocity.y = sprungkraft

	# Schritt 4: Tasten lesen und in eine Richtung aus Sicht der Figur umrechnen.
	# In Godot zeigt -Z nach vorn, deshalb ist "vorwaerts" die negative Y-Achse.
	var eingabe := Input.get_vector("links", "rechts", "vorwaerts", "zurueck")
	var richtung := transform.basis * Vector3(eingabe.x, 0.0, eingabe.y)

	# Schritt 5: Das Tempo weich an das Ziel angleichen. Ohne Eingabe bremst die Figur.
	var ziel := richtung * tempo * (0.6 if traegt_teil else 1.0)
	if im_wasser():
		ziel *= wasser_faktor
	velocity.x = move_toward(velocity.x, ziel.x, beschleunigung * delta)
	velocity.z = move_toward(velocity.z, ziel.z, beschleunigung * delta)

	# Schritt 6: Bewegen. Godot lässt die Figur dabei an Wänden entlanggleiten.
	move_and_slide()
	global_position = Vector3(0, global_position.y, 0) + (global_position * Vector3(1, 0, 1)).limit_length(weltrand)

	if global_position.y < absturz_hoehe:
		zurueck_zum_start()
		erlebnis.emit("abgestuerzt")

	_sammeln(delta)
	_schritte(delta)

	var ueber_kopf := dachstrahl.get_collider() as Bauteil
	sauerstoff.unter_dach = ueber_kopf != null and ueber_kopf.rezept.art == "dach"


## Mindestens bis zu den Knien im Wasser.
func im_wasser() -> bool:
	return global_position.y < Gelaende.WASSER - 0.3


## Gibt zurück, was die Figur gerade aus der Nähe ansieht, oder null.
func angesehenes() -> Object:
	return greifstrahl.get_collider()


## Schlägt auf den angesehenen Rohstoff, solange E gedrückt ist.
func _sammeln(delta: float) -> void:
	_pause = maxf(_pause - delta, 0.0)
	var rohstoff := angesehenes() as Rohstoff
	var hat_werkzeug := rohstoff != null and inventar.werkzeuge.has(rohstoff.werkzeug)
	hand.zeigen(rohstoff.werkzeug if hat_werkzeug else "")
	if rohstoff == null or _pause > 0.0 or not Input.is_action_pressed("sammeln"):
		return
	if rohstoff.abbauen():
		_pause = schlagpause
		hand.schwingen()
		if rohstoff.uebrig == 0:
			Klang.spielen("baum_faellt" if rohstoff.art == "Holz" else "stein_bricht")
		else:
			Klang.spielen("holz" if rohstoff.art == "Holz" else "stein")
		inventar.hinzufuegen(rohstoff.art, ausbeute_mit_werkzeug if hat_werkzeug else 1)


## Benutzt das Angesehene, zum Beispiel den Generator oder das Raumschiff.
func _benutzen() -> void:
	var ding := angesehenes()
	if ding and ding.has_method("benutzen"):
		ding.benutzen(self)


## Spielt alle zwei Meter ein Schrittgeräusch, passend zum Untergrund.
func _schritte(delta: float) -> void:
	if is_on_floor() or im_wasser():
		_schrittweg += velocity.length() * delta
	if _schrittweg > 2.2:
		_schrittweg = 0.0
		Klang.spielen("schritt_" + _untergrund())


func _untergrund() -> String:
	if global_position.y < Gelaende.WASSER - 0.05:
		return "wasser"
	var kontakt := get_last_slide_collision()
	if kontakt and kontakt.get_collider() is Bauteil:
		return "bau"
	if get_floor_normal().y < 0.8 or global_position.y > 18.0:
		return "fels"
	return "gras"


func _ersticken() -> void:
	zurueck_zum_start()
	Klang.spielen("ersticken")
	erlebnis.emit("erstickt")


## Setzt die Figur an den Startpunkt und füllt den Sauerstoff auf. Das Inventar bleibt erhalten.
func zurueck_zum_start() -> void:
	global_transform = startpunkt
	velocity = Vector3.ZERO
	sauerstoff.auffuellen()
