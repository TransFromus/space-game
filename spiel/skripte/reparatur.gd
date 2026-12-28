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
	Klang.spielen("teil")


## Der Kran hat das Teil aufgeladen oder angehängt.
func aufladen(nummer: int) -> void:
	_setzen(nummer, "geladen", "teil_geladen")


## Legt das getragene Teil beim Raumschiff ab.
func abgeben() -> void:
	if getragen() >= 0:
		_bergen(getragen())


## Lädt das Teil vom Fahrzeug beim Raumschiff ab.
func abladen() -> void:
	if geladen() >= 0:
		_bergen(geladen())


func _bergen(nummer: int) -> void:
	_setzen(nummer, "geborgen", "teil_geborgen")
	Klang.spielen("bauen")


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
	Klang.spielen("teil", 1.2)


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
		_anzeige.scale = Vector3.ONE * 0.22
		_anzeige.position = Vector3(0, -0.75, -1.3)
		spieler.kamera.add_child(_anzeige)
