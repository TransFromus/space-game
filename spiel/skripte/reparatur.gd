class_name Reparatur
extends Node
## Weiß von jedem Schiffsteil, wo es gerade ist:
## verloren, getragen (in den Händen), geladen (am Fahrzeug), geborgen (beim Schiff) oder eingebaut.

signal geaendert

var zustand: Array[String] = []

var _anzeige: Node3D

@onready var spieler: Spieler = $"../Spieler"


func _ready() -> void:
	for teil in Schiffsteile.LISTE:
		zustand.append("verloren")
	spieler.gesundheit.gestorben.connect(func() -> void: verlieren(getragen()))
	geaendert.connect(_getragenes_zeigen)
	# Das Raumschiff war schon vor uns bereit und muss jetzt seine fehlenden Teile verstecken.
	geaendert.emit()


## Nummer des Teils in den Händen, oder -1.
func getragen() -> int:
	return zustand.find("getragen")


## Nummer des Teils am Fahrzeug, oder -1.
func geladen() -> int:
	return zustand.find("geladen")


func anzahl(gesucht: String) -> int:
	return zustand.count(gesucht)


func fertig() -> bool:
	return anzahl("eingebaut") == zustand.size()


func aufheben(nummer: int) -> void:
	if getragen() >= 0 or zustand[nummer] != "verloren" or Schiffsteile.LISTE[nummer].groesse != "klein":
		return
	_setzen(nummer, "getragen", "teil_gefunden")
	Klang.spielen("teil_hoch")


## Der Kran hat das Teil aufgeladen oder angehängt.
func aufladen(nummer: int) -> void:
	_setzen(nummer, "geladen", "teil_geladen")


## Legt das getragene Teil ab. Nah am Raumschiff kommt es zu den geborgenen, sonst liegt es dort, wo man gerade steht.
func ablegen() -> void:
	var nummer := getragen()
	if nummer < 0:
		return
	if am_schiff():
		_bergen(nummer)
		return
	var platz: Variant = _freie_stelle()
	if platz == null:
		return
	for teil: Schiffsteil in get_tree().get_nodes_in_group("schiffsteile"):
		if teil.nummer == nummer:
			teil.hinlegen(platz)
	_setzen(nummer, "verloren", "teil_abgelegt")
	Klang.spielen("teil_ab")


## Ist der Spieler so nah am Raumschiff, dass ein Teil dort bleiben kann?
func am_schiff() -> bool:
	return Raumschiff.im_weg(Vector2(spieler.global_position.x, spieler.global_position.z), 4.0)


## Geht hier das Ablegen? Im tiefen Wasser und zwischen Wänden nicht.
func kann_ablegen() -> bool:
	return am_schiff() or _freie_stelle() != null


## Eine Stelle auf dem Boden vor dem Spieler, oder daneben, wenn vorn etwas steht. null, wenn nirgends Platz ist.
func _freie_stelle() -> Variant:
	var form := BoxShape3D.new()
	form.size = Vector3(1.3, 1.2, 1.3)
	var frage := PhysicsShapeQueryParameters3D.new()
	frage.shape = form
	frage.exclude = [spieler.get_rid()]
	for seite: Vector3 in [Vector3(0, 0, -1.6), Vector3(1.6, 0, 0), Vector3(-1.6, 0, 0), Vector3(0, 0, 1.6)]:
		var ort := spieler.gelaende.auf_boden(spieler.global_transform * seite)
		if ort.y < Gelaende.WASSER - 0.5 or absf(ort.y - spieler.global_position.y) > 1.5:
			continue
		frage.transform = Transform3D(Basis.IDENTITY, ort + Vector3.UP * 1.0)
		var treffer := spieler.get_world_3d().direct_space_state.intersect_shape(frage)
		if treffer.all(func(eintrag: Dictionary) -> bool: return eintrag.collider.is_in_group("gelaende")):
			return ort
	return null


## Lädt das Teil vom Fahrzeug beim Raumschiff ab.
func abladen() -> void:
	if geladen() >= 0:
		_bergen(geladen())


func _bergen(nummer: int) -> void:
	_setzen(nummer, "geborgen", "teil_geborgen")
	Klang.spielen("teil_ab")


## Das geborgene Teil, das als Nächstes eingebaut wird: das günstigste. -1, wenn keins da ist.
func naechstes() -> int:
	var bestes := -1
	for i in zustand.size():
		if zustand[i] == "geborgen" and (bestes < 0 or _summe(i) < _summe(bestes)):
			bestes = i
	return bestes


func _summe(nummer: int) -> int:
	var summe := 0
	for menge: int in Schiffsteile.kosten(nummer).values():
		summe += menge
	return summe


func einbauen() -> void:
	var nummer := naechstes()
	if nummer < 0 or not spieler.inventar.bezahlen(Schiffsteile.kosten(nummer)):
		return
	var letztes := anzahl("eingebaut") == zustand.size() - 1
	_setzen(nummer, "eingebaut", "alle_teile" if letztes else "teil_eingebaut")
	Klang.spielen("bauen")
	Klang.spielen("geschafft")


func laden(neu: Array) -> void:
	for i in mini(neu.size(), zustand.size()):
		# Was man beim Beenden in den Händen hatte, liegt wieder am Fundort.
		zustand[i] = "verloren" if neu[i] == "getragen" else neu[i]
	geaendert.emit()


## Das Teil liegt wieder an seinem Fundort, zum Beispiel nach dem Tod des Spielers.
func verlieren(nummer: int) -> void:
	if nummer >= 0:
		_setzen(nummer, "verloren", "teil_verloren")


func _setzen(nummer: int, neu: String, ereignis: String) -> void:
	zustand[nummer] = neu
	geaendert.emit()
	spieler.erlebnis.emit(ereignis)


func _getragenes_zeigen() -> void:
	spieler.traegt_teil = getragen() >= 0
	if _anzeige:
		_anzeige.queue_free()
		_anzeige = null
	if spieler.traegt_teil:
		_anzeige = Node3D.new()
		_anzeige.add_child(Schiffsteile.einzeln(getragen()))
		_anzeige.scale = Vector3.ONE * 0.3
		_anzeige.position = Vector3(0, -0.72, -1.3)
		spieler.kamera.add_child(_anzeige)
