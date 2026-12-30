class_name Baumeister
extends Node3D
## Bauen: Im Baumenü (Q) wählt man ein Rezept, ein durchsichtiges Vorschaubild zeigt den Platz.
## Linksklick baut. Hält man die Taste und zieht, entstehen Bodenplatten und Dächer in einer Fläche und Wände in einer Reihe.
## Rechtsklick bricht ab, X reißt das angesehene Bauteil ab, R dreht.
## Die mittlere Maustaste nimmt das angesehene Gebäude als Vorlage in die Hand.
## Ist nichts ausgewählt, öffnet der Rechtsklick das angesehene Gerät, dann den Farbroller. Sonst schaltet er den Laser ein.

const FELD := 2.0
const REICHWEITE := 6.0
const WANDHOEHE := 2.5
## So hoch schaut eine Bodenplatte aus der Erde.
const PLATTENDICKE := 0.3
## Beim Ziehen darf man weiter schauen. So viele Teile gehen höchstens in einem Zug und so viele in eine Richtung.
const ZIEHWEITE := 24.0
const HOECHSTENS := 64
const REIHE := 12
## So viele Meter darf der Boden beim Ziehen tiefer oder höher sein als das neue Teil.
const ZU_TIEF := 2.2
const ZU_HOCH := 0.35

## Das gerade gewählte Rezept. Leer heißt: Es wird nicht gebaut.
var auswahl: Dictionary = {}
## Warum man hier nicht bauen kann. Leer heißt: Es geht.
var hindernis: String = ""
## Wie oft man das Teil mit der Taste gedreht hat, in Vierteln.
var drehung: int = 0
## Der Anstrich des Gebäudes, das man kopiert hat.
var anstrich: Dictionary = {}
## Das erste Gerät, wenn man gerade ein Kabel zieht.
var kabel_von: Bauteil

var _vorschau: Node3D
## Beim Ziehen: weitere Vorschaubilder und zu jedem, ob das Teil dort hinpasst.
var _reihe: Array[Node3D] = []
var _passt: Array[bool] = []
## Wo das Ziehen begonnen hat, oder null.
var _anfang: Variant = null
## Welchen Punkt man dabei angeschaut hat, und in welcher Höhe.
var _zugpunkt := Vector3.ZERO
var _zughoehe: float = 0.0
var _farbe := StandardMaterial3D.new()
var _rot := StandardMaterial3D.new()

@onready var spieler: Spieler = get_parent()
@onready var kamera: Camera3D = $"../Kopf/Kamera"
@onready var inventar: Inventar = $"../Inventar"
## Fehlt im Testraum.
@onready var stromnetz: Stromnetz = get_node_or_null("../../Stromnetz")


func _ready() -> void:
	# Die Vorschau soll frei in der Welt stehen und sich nicht mit der Figur mitdrehen.
	top_level = true
	global_transform = Transform3D.IDENTITY
	for stoff: StandardMaterial3D in [_farbe, _rot]:
		stoff.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		stoff.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_rot.albedo_color = Color(Farben.SIGNAL, 0.45)


func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED or spieler.tot or spieler.sitzt():
		return
	if event.is_action_pressed("abreissen"):
		abreissen()
	elif event.is_action_pressed("drehen") and _drehbar():
		drehung = posmod(drehung + 1, 4)
		Klang.spielen("klick")
	elif event.is_action_pressed("laserrad") and spieler.hotbar.aktuelles() != Laser.GERAET and not spieler.traegt_teil:
		kopieren()
	elif event.is_action_pressed("abbauen"):
		if auswahl.get("art", "") == "kabel":
			_kabel_klicken()
		elif auswahl.get("reihe", false):
			if hindernis.is_empty():
				_anfang = _vorschau.global_transform
				_zugpunkt = _blickpunkt(_anfang)
		else:
			bauen()
	elif event.is_action_released("abbauen"):
		if _anfang != null:
			bauen()
	elif event.is_action_pressed("abbrechen"):
		if _anfang != null:
			_ziehen_beenden()
		elif kabel_von:
			kabel_von = null
			Klang.spielen("klick")
		elif not auswahl.is_empty():
			abbrechen()
		elif not spieler.geraet_oeffnen():
			if spieler.maler.in_der_hand():
				(get_node("../../Malfenster") as Malfenster).aufmachen()
			else:
				spieler.laser.einschalten()


func _physics_process(_delta: float) -> void:
	if auswahl.is_empty():
		return
	if auswahl.art == "kabel":
		_kabel_schauen()
		return
	if _anfang != null:
		_ziehen()
		return
	var platz: Variant = _platz_suchen()
	if platz == null:
		hindernis = "Schau auf den Boden"
		_vorschau.visible = false
		return
	_vorschau.global_transform = platz
	_vorschau.visible = true
	hindernis = "" if inventar.reicht_fuer(auswahl.kosten) else "Zu wenig Rohstoffe"
	if hindernis.is_empty():
		hindernis = _hindernis_pruefen(platz)
	_farbe.albedo_color = Color(Farben.MOOS, 0.6) if hindernis.is_empty() else Color(Farben.SIGNAL, 0.6)


## Was auf dem Bildschirm steht, solange man baut.
func hinweis() -> String:
	if auswahl.art == "kabel":
		if hindernis.is_empty():
			return "{abbauen}: %s, {abbrechen}: abbrechen" % _kabeltext()
		return hindernis + " ({abbrechen}: abbrechen)"
	if _anfang != null:
		var zahl := _passt.count(true)
		if zahl == 0:
			return "Hier passt nichts hin ({abbrechen}: abbrechen)"
		return "Loslassen: %d × %s setzen (%s), {abbrechen}: abbrechen" % [zahl, auswahl.name, Rezepte.kosten_text(_kosten(zahl))]
	if not hindernis.is_empty():
		return hindernis + " ({abbrechen}: abbrechen)"
	var text := "{abbauen}: %s setzen" % auswahl.name
	if auswahl.get("reihe", false):
		text += ", ziehen: mehrere"
	if _drehbar():
		text += ", {drehen}: drehen"
	return text + ", {abbrechen}: abbrechen"


## Wände drehen sich von selbst zum nächsten Rand. Alles andere kann man drehen.
func _drehbar() -> bool:
	return auswahl.get("art", "") in ["feld", "dach"] and auswahl.name not in ["Boden", "Dach", "Glasdach"]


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
	drehung = 0
	hindernis = "Schau auf den Boden"
	if rezept.art != "kabel":
		_vorschau = _neue_vorschau()


## Ein durchsichtiges Bild des gewählten Bauteils.
func _neue_vorschau() -> Node3D:
	var bild: Node3D = load(auswahl.szene).instantiate()
	# Nur das Aussehen zählt: Ohne Skript ist die Vorschau kein echtes Bauteil und macht nichts.
	bild.set_script(null)
	bild.process_mode = Node.PROCESS_MODE_DISABLED
	bild.visible = false
	for form: CollisionShape3D in bild.find_children("*", "CollisionShape3D"):
		form.disabled = true
	for netz: MeshInstance3D in bild.find_children("*", "MeshInstance3D", true, false):
		netz.material_override = _farbe
	add_child(bild)
	if bild.is_in_group("bauteile"):
		bild.remove_from_group("bauteile")
	for zone: Luftzone in bild.find_children("*", "Luftzone"):
		zone.aktiv = false
	return bild


func abbrechen() -> void:
	_ziehen_beenden()
	if _vorschau:
		_vorschau.queue_free()
		_vorschau = null
	if kabel_von:
		kabel_von = null
	if stromnetz:
		stromnetz.vorschau_aus()
	auswahl = {}
	anstrich = {}
	hindernis = ""


## Was man anschaut, etwas weiter weg als beim Benutzen.
func _anvisiert() -> Object:
	var start := kamera.global_position
	return Spieler.ganzes(_strahl(start, start - kamera.global_basis.z * REICHWEITE).get("collider"))


## Nimmt das angesehene Gebäude als Vorlage: Baumodus an, gleiche Richtung, gleicher Anstrich. Gebaut wird erst mit Klick.
func kopieren() -> void:
	var ding := _anvisiert()
	if not (ding is Bauteil or ding is Fahrzeug) or ding.rezept.is_empty():
		return
	if schon_da(ding.rezept):
		spieler.anzeige.melden("Von %s darf es nur %d geben" % [ding.rezept.name, ding.rezept.hoechstens])
		return
	abbrechen()
	waehlen(ding.rezept)
	drehung = posmod(roundi((ding as Node3D).global_rotation.y / (PI / 2.0)), 4) if _drehbar() else 0
	anstrich = ding.anstrich.duplicate() if ding is Bauteil else {}
	Klang.spielen("klick")


func _kosten(zahl: int) -> Dictionary:
	var summe := {}
	for art: String in auswahl.kosten:
		summe[art] = auswahl.kosten[art] * zahl
	return summe


func bauen() -> void:
	if auswahl.is_empty() or not hindernis.is_empty():
		return
	var lagen: Array[Transform3D] = [_vorschau.global_transform]
	if _anfang != null:
		_ziehen()
		lagen.clear()
		for i in _passt.size():
			if _passt[i]:
				lagen.append(_reihe[i].global_transform)
		_ziehen_beenden()
	if lagen.is_empty() or not inventar.bezahlen(_kosten(lagen.size())):
		return
	for lage in lagen:
		setzen(auswahl, lage, anstrich)
	Klang.spielen("kraftfeld" if auswahl.name == "Kraftfeldgenerator" else "bauen")
	match auswahl.name:
		"Generator": spieler.erlebnis.emit("generator_gebaut")
		"Drohnenstation": spieler.erlebnis.emit("drohne")
		_: spieler.erlebnis.emit("wand" if auswahl.art == "kante" else "Dach" if auswahl.art == "dach" else auswahl.name)
	# Bis zum nächsten Physik-Schritt sperren, damit ein Doppelklick nicht zweimal baut.
	hindernis = "Hier ist kein Platz"
	if schon_da(auswahl):
		abbrechen()


## Stellt ein Bauteil in die Welt, ohne zu prüfen oder zu bezahlen. Auch das Laden benutzt das.
func setzen(rezept: Dictionary, lage: Transform3D, farbe: Dictionary = {}) -> Node3D:
	var bauteil: Node3D = load(rezept.szene).instantiate()
	bauteil.rezept = rezept
	if bauteil is Bauteil:
		bauteil.anstrich = farbe.duplicate()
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
	if bauteil is Bauteil and stromnetz:
		var kabelkosten: Dictionary = Rezepte.finden(Stromnetz.REZEPT).kosten
		for i in stromnetz.abnehmen(bauteil):
			for art: String in kabelkosten:
				inventar.hinzufuegen(art, kabelkosten[art])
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
	_zughoehe = punkt.y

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
	return Transform3D(Basis(Vector3.UP, drehung * PI / 2.0) if _drehbar() else Basis.IDENTITY, mitte)


## Legt Vorschaubilder vom Anfang bis zu dem Feld, auf das man jetzt schaut.
func _ziehen() -> void:
	var anfang: Transform3D = _anfang
	var schritte := _schritte_bis(anfang)
	var lagen: Array[Transform3D] = []
	for x: int in range(0, schritte.x + signi(schritte.x) if schritte.x else 1, signi(schritte.x) if schritte.x else 1):
		for z: int in range(0, schritte.y + signi(schritte.y) if schritte.y else 1, signi(schritte.y) if schritte.y else 1):
			if lagen.size() < HOECHSTENS:
				lagen.append(Transform3D(anfang.basis, anfang.origin + Vector3(x * FELD, 0, z * FELD)))
	if auswahl.name == "Boden":
		_eben_machen(lagen)
	while _reihe.size() < lagen.size():
		_reihe.append(_neue_vorschau())
	_passt.clear()
	var bezahlt := 0
	for i in _reihe.size():
		_reihe[i].visible = i < lagen.size()
		if i >= lagen.size():
			continue
		_reihe[i].global_transform = lagen[i]
		var geht := inventar.reicht_fuer(_kosten(bezahlt + 1)) and _hindernis_pruefen(lagen[i], true).is_empty()
		bezahlt += int(geht)
		_passt.append(geht)
		for netz: MeshInstance3D in _reihe[i].find_children("*", "MeshInstance3D", true, false):
			netz.material_override = _farbe if geht else _rot
	_farbe.albedo_color = Color(Farben.MOOS, 0.6)
	_vorschau.visible = false


func _ziehen_beenden() -> void:
	_anfang = null
	for bild in _reihe:
		bild.queue_free()
	_reihe.clear()
	_passt.clear()


## Wie viele Felder man vom Anfang aus gezogen hat. Wände gehen nur in ihre eigene Richtung.
func _schritte_bis(anfang: Transform3D) -> Vector2i:
	var weg := Vector2i(_raster(_blickpunkt(anfang)) - _raster(_zugpunkt)).clampi(1 - REIHE, REIHE - 1)
	if auswahl.art == "kante":
		return Vector2i(0, weg.y) if _quer(anfang) else Vector2i(weg.x, 0)
	return weg


static func _raster(punkt: Vector3) -> Vector2:
	return (Vector2(punkt.x, punkt.z) / FELD).round()


## Steht diese Wand entlang der z-Achse?
static func _quer(lage: Transform3D) -> bool:
	return absf(lage.basis.x.z) > 0.5


## Wohin man beim Ziehen schaut. Bei Wänden zählt die Ebene der Wand, sonst eine waagerechte Ebene
## in der Höhe, in der man angefangen hat.
func _blickpunkt(anfang: Transform3D) -> Vector3:
	var start := kamera.global_position
	var blick := -kamera.global_basis.z
	var ebene := Plane(Vector3.UP, _zughoehe)
	if auswahl.art == "kante":
		ebene = Plane(Vector3.RIGHT if _quer(anfang) else Vector3.BACK, anfang.origin)
	var treffer: Variant = ebene.intersects_ray(start, blick)
	if treffer == null or start.distance_to(treffer) > ZIEHWEITE:
		return start + blick * ZIEHWEITE
	return treffer


## Alle Bodenplatten in einem Zug liegen gleich hoch: so hoch wie die höchste Stelle, damit nichts durch den Boden schaut.
## Schließt der Zug an eine Platte an, bleibt es bei deren Höhe.
func _eben_machen(lagen: Array[Transform3D]) -> void:
	for bauteil: Bauteil in get_tree().get_nodes_in_group("bauteile"):
		var weg := bauteil.global_position - (_anfang as Transform3D).origin
		if bauteil.rezept.name == "Boden" and absf(weg.y) < 0.05 and Vector2(weg.x, weg.z).length() < FELD * 1.1:
			return
	var hoehe := -INF
	for lage in lagen:
		hoehe = maxf(hoehe, _boden_hoehen(lage.origin).y)
	hoehe = minf(hoehe, (_anfang as Transform3D).origin.y + 1.5)
	for i in lagen.size():
		lagen[i].origin.y = maxf(hoehe, lagen[i].origin.y)


## Die tiefste und die höchste Stelle des Geländes unter einem Feld.
func _boden_hoehen(mitte: Vector3) -> Vector2:
	var tief := INF
	var hoch := -INF
	for ecke: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1), Vector2.ZERO]:
		var hoehe := spieler.gelaende.hoehe(mitte.x + ecke.x * FELD / 2.0, mitte.z + ecke.y * FELD / 2.0)
		tief = minf(tief, hoehe)
		hoch = maxf(hoch, hoehe)
	return Vector2(tief, hoch)


## Sucht das Gerät, auf das man schaut, und zeigt das Kabel dorthin.
func _kabel_schauen() -> void:
	if kabel_von and not Stromnetz.hat_anschluss(kabel_von):
		kabel_von = null
	var ziel := _anvisiert()
	hindernis = ""
	if not Stromnetz.hat_anschluss(ziel) or ziel == kabel_von:
		hindernis = "Schau das zweite Gerät an" if kabel_von else "Schau einen Generator oder ein Gerät an, das Strom braucht"
	elif kabel_von and stromnetz.zwischen(kabel_von, ziel) < 0:
		if stromnetz.zu_weit(kabel_von, ziel):
			hindernis = "Das Kabel reicht nur %d Meter weit" % roundi(Stromnetz.LAENGE)
		elif not inventar.reicht_fuer(auswahl.kosten):
			hindernis = "Zu wenig Rohstoffe"
	if kabel_von == null:
		stromnetz.vorschau_aus()
		return
	_farbe.albedo_color = Color(Farben.MOOS, 0.75) if hindernis.is_empty() else Color(Farben.SIGNAL, 0.75)
	var ende := kamera.global_position - kamera.global_basis.z * 2.5
	stromnetz.vorschau_zeigen(kabel_von, Stromnetz.stecker(ziel) if hindernis.is_empty() else ende, _farbe)


func _kabeltext() -> String:
	var ziel := _anvisiert()
	if kabel_von == null:
		return "Kabel an %s anstecken" % ziel.rezept.name if ziel is Bauteil else "Kabel anstecken"
	if ziel is Bauteil and stromnetz.zwischen(kabel_von, ziel) >= 0:
		return "dieses Kabel wegnehmen"
	return "mit %s verbinden (%s)" % [ziel.rezept.name if ziel is Bauteil else "", Rezepte.kosten_text(auswahl.kosten)]


func _kabel_klicken() -> void:
	_kabel_schauen()
	if not hindernis.is_empty():
		return
	var ziel := _anvisiert() as Bauteil
	if kabel_von == null:
		kabel_von = ziel
		Klang.spielen("klick")
		return
	var schon := stromnetz.zwischen(kabel_von, ziel)
	if schon >= 0:
		stromnetz.trennen(schon)
		for art: String in auswahl.kosten:
			inventar.hinzufuegen(art, auswahl.kosten[art])
		Klang.spielen("abreissen")
	elif inventar.bezahlen(auswahl.kosten):
		stromnetz.verbinden(kabel_von, ziel)
		Klang.spielen("teil", 1.3)
		spieler.erlebnis.emit("kabel")
	kabel_von = null


## Auf unebenem Boden zählt die höchste Ecke des Feldes. Liegt nebenan schon eine Bodenplatte,
## übernimmt das neue Teil deren Höhe, damit alles eben wird.
func _hoehe_am_boden(mitte: Vector3) -> float:
	var hoehe := _boden_hoehen(mitte).y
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


## Beim Ziehen zählt auch, ob der Boden dort passt. Ein Dach hält schon, wenn das erste Stück eine Wand hat.
func _hindernis_pruefen(platz: Transform3D, gezogen := false) -> String:
	if gezogen and auswahl.art != "dach":
		var boden := _boden_hoehen(platz.origin)
		if boden.x < platz.origin.y - ZU_TIEF or spieler.gelaende.hoehe(platz.origin.x, platz.origin.z) > platz.origin.y + ZU_HOCH:
			return "Der Boden ist hier zu uneben"
	if Raumschiff.im_weg(Vector2(platz.origin.x, platz.origin.z), 0.6):
		return "Zu nah am Raumschiff"
	if Hoehlen.im_weg(Vector2(platz.origin.x, platz.origin.z), 0.0) or (spieler.hoehlen and spieler.hoehlen.bei(platz.origin)):
		return "In und vor Höhlen lässt sich nicht bauen"
	if auswahl.art == "dach" and not gezogen and is_inf(_dachstuetze(platz.origin - Vector3.UP * WANDHOEHE)):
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
