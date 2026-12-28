class_name Baumeister
extends Node3D
## Bauen: Im Baumenü (Q) wählt man ein Rezept, ein durchsichtiges Vorschaubild zeigt den Platz.
## Linksklick baut, Rechtsklick bricht ab, X reißt das angesehene Bauteil ab.
## Ist nichts ausgewählt, öffnet der Rechtsklick das angesehene Gerät. Sieht man keins an, schaltet er den Laser ein.

const FELD := 2.0
const REICHWEITE := 6.0
const WANDHOEHE := 2.5
## So hoch schaut eine Bodenplatte aus der Erde.
const PLATTENDICKE := 0.3

## Das gerade gewählte Rezept. Leer heißt: Es wird nicht gebaut.
var auswahl: Dictionary = {}
## Warum man hier nicht bauen kann. Leer heißt: Es geht.
var hindernis: String = ""

var _vorschau: Node3D
var _farbe := StandardMaterial3D.new()

@onready var spieler: Spieler = get_parent()
@onready var kamera: Camera3D = $"../Kopf/Kamera"
@onready var inventar: Inventar = $"../Inventar"


func _ready() -> void:
	# Die Vorschau soll frei in der Welt stehen und sich nicht mit der Figur mitdrehen.
	top_level = true
	global_transform = Transform3D.IDENTITY
	_farbe.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_farbe.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED


func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED or spieler.tot or spieler.fahrzeug:
		return
	if event.is_action_pressed("abreissen"):
		abreissen()
	elif event.is_action_pressed("abbauen"):
		bauen()
	elif event.is_action_pressed("abbrechen"):
		if not auswahl.is_empty():
			abbrechen()
		elif not spieler.geraet_oeffnen():
			spieler.laser.einschalten()


func _physics_process(_delta: float) -> void:
	if auswahl.is_empty():
		return
	var platz: Variant = _platz_suchen()
	if platz == null:
		hindernis = "Schau auf den Boden"
		_vorschau.visible = false
		return
	_vorschau.global_transform = platz
	_vorschau.visible = true
	hindernis = _hindernis_pruefen(platz)
	_farbe.albedo_color = Color(Farben.MOOS, 0.6) if hindernis.is_empty() else Color(Farben.SIGNAL, 0.6)


## Von manchen Geräten darf man nur eine bestimmte Anzahl haben.
func schon_da(rezept: Dictionary) -> bool:
	return rezept.has("hoechstens") and anzahl(rezept.name) >= rezept.hoechstens


## Steht so ein Bauteil oder Gerät schon irgendwo?
func gebaut(titel: String) -> bool:
	return anzahl(titel) > 0


func anzahl(titel: String) -> int:
	return (get_tree().get_nodes_in_group("bauteile") + get_tree().get_nodes_in_group("fahrzeuge")).filter(
			func(ding: Node) -> bool: return not ding.is_queued_for_deletion() and ding.rezept.get("name", "") == titel).size()


## Werkzeuge werden sofort hergestellt, für alles andere erscheint die Vorschau.
func waehlen(rezept: Dictionary) -> void:
	var schon_gewaehlt := auswahl == rezept
	abbrechen()
	if schon_gewaehlt:
		return
	if rezept.art == "werkzeug":
		if not inventar.hat_mindestens(rezept.name) and inventar.bezahlen(rezept.kosten):
			inventar.werkzeug_geben(rezept.name)
			Klang.spielen("kaufen")
			spieler.erlebnis.emit(rezept.name)
		return
	if schon_da(rezept):
		return
	auswahl = rezept
	hindernis = "Schau auf den Boden"
	_vorschau = load(rezept.szene).instantiate()
	# Nur das Aussehen zählt: Ohne Skript ist die Vorschau kein echtes Bauteil und macht nichts.
	_vorschau.set_script(null)
	_vorschau.process_mode = Node.PROCESS_MODE_DISABLED
	_vorschau.visible = false
	for form: CollisionShape3D in _vorschau.find_children("*", "CollisionShape3D"):
		form.disabled = true
	for netz: MeshInstance3D in _vorschau.find_children("*", "MeshInstance3D"):
		netz.material_override = _farbe
	add_child(_vorschau)
	if _vorschau.is_in_group("bauteile"):
		_vorschau.remove_from_group("bauteile")
	for zone: Luftzone in _vorschau.find_children("*", "Luftzone"):
		zone.aktiv = false


func abbrechen() -> void:
	if _vorschau:
		_vorschau.queue_free()
		_vorschau = null
	auswahl = {}
	hindernis = ""


func bauen() -> void:
	if auswahl.is_empty() or not hindernis.is_empty() or not inventar.bezahlen(auswahl.kosten):
		return
	setzen(auswahl, _vorschau.global_transform)
	Klang.spielen("kraftfeld" if auswahl.name == "Kraftfeldgenerator" else "bauen")
	match auswahl.name:
		"Generator": spieler.erlebnis.emit("generator_gebaut")
		"Wand", "Türrahmen": spieler.erlebnis.emit("wand")
		"Drohnenstation": spieler.erlebnis.emit("drohne")
		_: spieler.erlebnis.emit(auswahl.name)
	# Bis zum nächsten Physik-Schritt sperren, damit ein Doppelklick nicht zweimal baut.
	hindernis = "Hier ist kein Platz"
	if schon_da(auswahl):
		abbrechen()


## Stellt ein Bauteil in die Welt, ohne zu prüfen oder zu bezahlen. Auch das Laden benutzt das.
func setzen(rezept: Dictionary, lage: Transform3D) -> Node3D:
	var bauteil: Node3D = load(rezept.szene).instantiate()
	bauteil.rezept = rezept
	bauteil.transform = lage
	spieler.get_parent().add_child(bauteil)
	if bauteil is Generator:
		bauteil.ausgegangen.connect(func() -> void: spieler.erlebnis.emit("generator_aus"))
	return bauteil


## Reißt das angesehene Bauteil ab und gibt alle Rohstoffe zurück.
func abreissen() -> void:
	var bauteil := spieler.angesehenes() as Node3D
	if not (bauteil is Bauteil or bauteil is Fahrzeug) or bauteil.is_queued_for_deletion():
		return
	if bauteil is Bauteil and not bauteil.darf_weg():
		return
	bauteil.abgerissen(spieler)
	for art in bauteil.rezept.kosten:
		inventar.hinzufuegen(art, bauteil.rezept.kosten[art])
	bauteil.queue_free()
	Klang.spielen("abreissen")
	spieler.erlebnis.emit("abgerissen")


## Sucht die Stelle, auf die der Spieler schaut, und rastet sie in einem Raster aus 2-Meter-Feldern ein.
## Gibt null zurück, wenn dort kein Boden ist.
func _platz_suchen() -> Variant:
	var start := kamera.global_position
	var ende := start - kamera.global_basis.z * REICHWEITE
	var treffer := _strahl(start, ende)
	var punkt := ende
	if treffer:
		punkt = treffer.position
	if treffer.is_empty() or treffer.normal.y < 0.7:
		# Kein Boden getroffen, sondern Luft oder eine Seite: von dort senkrecht nach unten schauen.
		if treffer:
			punkt += treffer.normal * 0.1
		treffer = _strahl(punkt, punkt + Vector3.DOWN * REICHWEITE)
		if treffer.is_empty():
			return null
		punkt = treffer.position

	var mitte := Vector3(roundf(punkt.x / FELD) * FELD, punkt.y, roundf(punkt.z / FELD) * FELD)
	if treffer.collider == spieler.gelaende:
		mitte.y = _hoehe_am_boden(mitte)
	match auswahl.art:
		"kante":
			# Die Wand kommt an den Rand des Feldes, der dem Blickpunkt am nächsten liegt.
			var abstand := punkt - mitte
			if absf(abstand.x) > absf(abstand.z):
				mitte.x += signf(abstand.x) * FELD / 2.0
				return Transform3D(Basis(Vector3.UP, PI / 2.0), mitte)
			mitte.z += (1.0 if abstand.z >= 0.0 else -1.0) * FELD / 2.0
		"dach":
			var stuetze := _dachstuetze(mitte)
			mitte.y = stuetze if stuetze != -INF else mitte.y + WANDHOEHE
	return Transform3D(Basis.IDENTITY, mitte)


## Auf unebenem Boden zählt die höchste Ecke des Feldes. Liegt nebenan schon eine Bodenplatte,
## übernimmt das neue Teil deren Höhe, damit alles eben wird.
func _hoehe_am_boden(mitte: Vector3) -> float:
	var hoehe := -INF
	for ecke: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2.ZERO]:
		hoehe = maxf(hoehe, spieler.gelaende.hoehe(mitte.x + ecke.x * FELD / 2.0, mitte.z + ecke.y * FELD / 2.0))
	var naechste := FELD * 1.1
	for bauteil: Bauteil in get_tree().get_nodes_in_group("bauteile"):
		if bauteil.rezept.name != "Boden":
			continue
		var weg := bauteil.global_position - mitte
		var seitlich := Vector2(weg.x, weg.z).length()
		if seitlich < naechste and absf(bauteil.global_position.y - hoehe) < 1.2:
			naechste = seitlich
			hoehe = bauteil.global_position.y
			if auswahl.name != "Boden":
				hoehe += PLATTENDICKE
	return hoehe


## Höhe, auf der ein Dach über diesem Feld liegen kann, oder -INF ohne Wand und Nachbardach.
func _dachstuetze(mitte: Vector3) -> float:
	var hoehe := -INF
	for bauteil: Bauteil in get_tree().get_nodes_in_group("bauteile"):
		var weg := bauteil.global_position - mitte
		var seitlich := Vector2(weg.x, weg.z).length()
		if bauteil.rezept.art == "kante" and seitlich < FELD * 0.55 and absf(weg.y) < 1.1:
			hoehe = maxf(hoehe, bauteil.global_position.y + WANDHOEHE)
		elif bauteil.rezept.art == "dach" and seitlich < FELD * 1.05 and absf(weg.y - WANDHOEHE) < 1.1:
			hoehe = maxf(hoehe, bauteil.global_position.y)
	return hoehe


func _hindernis_pruefen(platz: Transform3D) -> String:
	if not inventar.reicht_fuer(auswahl.kosten):
		return "Zu wenig Rohstoffe"
	if Raumschiff.im_weg(Vector2(platz.origin.x, platz.origin.z), 0.6):
		return "Zu nah am Raumschiff"
	if Hoehlen.im_weg(Vector2(platz.origin.x, platz.origin.z), 0.0) or (spieler.hoehlen and spieler.hoehlen.bei(platz.origin)):
		return "In und vor Höhlen lässt sich nicht bauen"
	if auswahl.art == "dach" and is_inf(_dachstuetze(platz.origin - Vector3.UP * WANDHOEHE)):
		return "Ein Dach braucht eine Wand"
	var form := BoxShape3D.new()
	# Etwas kleiner prüfen, damit sich Nachbarteile berühren dürfen.
	form.size = (auswahl.groesse - Vector3(0.2, 0.1, 0.2)).max(Vector3.ONE * 0.05)
	var frage := PhysicsShapeQueryParameters3D.new()
	frage.shape = form
	frage.transform = platz.translated(Vector3.UP * auswahl.groesse.y / 2.0)
	for treffer in get_world_3d().direct_space_state.intersect_shape(frage):
		if not treffer.collider.is_in_group("gelaende"):
			return "Hier ist kein Platz"
	return ""


func _strahl(von: Vector3, bis: Vector3) -> Dictionary:
	var frage := PhysicsRayQueryParameters3D.create(von, bis, 0xFFFFFFFF, [spieler.get_rid()])
	return get_world_3d().direct_space_state.intersect_ray(frage)
