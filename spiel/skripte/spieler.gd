extends CharacterBody3D
## Spielfigur mit Ego-Kamera.
## Laufen: WASD oder Pfeiltasten. Umsehen: Maus. Springen: Leertaste. Sammeln: E.
## Esc gibt die Maus frei, ein Klick fängt sie wieder.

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

## Fällt die Figur tiefer als dieser Wert, kommt sie zurück zum Startpunkt.
@export var absturz_hoehe: float = -20.0

var startpunkt: Transform3D

@onready var kopf: Node3D = $Kopf
@onready var greifstrahl: RayCast3D = $Kopf/Kamera/Greifstrahl
@onready var inventar: Inventar = $Inventar
@onready var sauerstoff: Sauerstoff = $Sauerstoff


func _ready() -> void:
	# Schritt 1: Die Maus im Fenster festhalten, damit sie nur den Blick steuert.
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	startpunkt = global_transform
	greifstrahl.add_exception(self)
	sauerstoff.leer.connect(zurueck_zum_start)


func _unhandled_input(event: InputEvent) -> void:
	# Schritt 2: Umsehen. Links/rechts dreht die ganze Figur, hoch/runter nur den Kopf.
	# So läuft "vorwärts" immer dorthin, wohin die Figur schaut, ohne vom Boden abzuheben.
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.screen_relative.x * maus_empfindlichkeit)
		var grenze := deg_to_rad(max_blickwinkel)
		kopf.rotation.x = clampf(
			kopf.rotation.x - event.screen_relative.y * maus_empfindlichkeit, -grenze, grenze
		)
	elif event.is_action_pressed("sammeln"):
		sammeln()
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	# Schritt 3: Schwerkraft zieht die Figur nach unten, solange sie in der Luft ist.
	if not is_on_floor():
		velocity += get_gravity() * delta
	elif Input.is_action_just_pressed("springen"):
		velocity.y = sprungkraft

	# Schritt 4: Tasten lesen und in eine Richtung aus Sicht der Figur umrechnen.
	# In Godot zeigt -Z nach vorn, deshalb ist "vorwaerts" die negative Y-Achse.
	var eingabe := Input.get_vector("links", "rechts", "vorwaerts", "zurueck")
	var richtung := transform.basis * Vector3(eingabe.x, 0.0, eingabe.y)

	# Schritt 5: Das Tempo weich an das Ziel angleichen. Ohne Eingabe bremst die Figur.
	var ziel := richtung * tempo
	velocity.x = move_toward(velocity.x, ziel.x, beschleunigung * delta)
	velocity.z = move_toward(velocity.z, ziel.z, beschleunigung * delta)

	# Schritt 6: Bewegen. Godot lässt die Figur dabei an Wänden entlanggleiten.
	move_and_slide()

	if global_position.y < absturz_hoehe:
		zurueck_zum_start()


## Gibt den Rohstoff zurück, den die Figur gerade ansieht, oder null.
func angesehener_rohstoff() -> Rohstoff:
	return greifstrahl.get_collider() as Rohstoff


## Nimmt ein Stück vom angesehenen Rohstoff und legt es ins Inventar.
func sammeln() -> void:
	var rohstoff := angesehener_rohstoff()
	if rohstoff and rohstoff.abbauen():
		inventar.hinzufuegen(rohstoff.art)


## Setzt die Figur an den Startpunkt und füllt den Sauerstoff auf. Das Inventar bleibt erhalten.
func zurueck_zum_start() -> void:
	global_transform = startpunkt
	velocity = Vector3.ZERO
	sauerstoff.auffuellen()
