class_name Reparatur
extends Node
## Weiß von jedem Schiffsteil, wo es gerade ist: verloren, getragen, geborgen oder eingebaut.

signal geaendert

var zustand: Array[String] = []

var _anzeige: Node3D

@onready var spieler: Spieler = $"../Spieler"


func _ready() -> void:
	for teil in Schiffsteile.LISTE:
		zustand.append("verloren")
	spieler.erlebnis.connect(_auf_unfall_achten)
	geaendert.connect(_getragenes_zeigen)
	# Das Raumschiff war schon vor uns bereit und muss jetzt seine fehlenden Teile verstecken.
	geaendert.emit()


## Nummer des Teils in den Händen, oder -1.
func getragen() -> int:
	return zustand.find("getragen")


func anzahl(gesucht: String) -> int:
	return zustand.count(gesucht)


func fertig() -> bool:
	return anzahl("eingebaut") == zustand.size()


func aufheben(nummer: int) -> void:
	if getragen() >= 0 or zustand[nummer] != "verloren":
		return
	_setzen(nummer, "getragen", "teil_gefunden")
	Klang.spielen("teil")


## Legt das getragene Teil beim Raumschiff ab.
func abgeben() -> void:
	if getragen() >= 0:
		_setzen(getragen(), "geborgen", "teil_geborgen")
		Klang.spielen("bauen")


## Baut das günstigste geborgene Teil ein, wenn die Rohstoffe reichen.
func einbauen() -> void:
	var nummer := zustand.find("geborgen")
	if nummer < 0 or not spieler.inventar.bezahlen(Schiffsteile.LISTE[nummer].kosten):
		return
	var letztes := anzahl("eingebaut") == zustand.size() - 1
	_setzen(nummer, "eingebaut", "alle_teile" if letztes else "teil_eingebaut")
	Klang.spielen("teil", 1.2)


func laden(neu: Array) -> void:
	for i in mini(neu.size(), zustand.size()):
		# Was man beim Beenden getragen hat, liegt wieder am Fundort.
		zustand[i] = "verloren" if neu[i] == "getragen" else neu[i]
	geaendert.emit()


func _setzen(nummer: int, neu: String, ereignis: String) -> void:
	zustand[nummer] = neu
	geaendert.emit()
	spieler.erlebnis.emit(ereignis)


## Bei einem Unfall geht das getragene Teil verloren und liegt wieder am Fundort.
func _auf_unfall_achten(ereignis: String) -> void:
	if ereignis in ["erstickt", "abgestuerzt"] and getragen() >= 0:
		_setzen(getragen(), "verloren", "teil_verloren")


func _getragenes_zeigen() -> void:
	spieler.traegt_teil = getragen() >= 0
	if _anzeige:
		_anzeige.queue_free()
		_anzeige = null
	if spieler.traegt_teil:
		_anzeige = Node3D.new()
		_anzeige.add_child(Schiffsteile.einzeln(getragen()))
		_anzeige.scale = Vector3.ONE * 0.35
		_anzeige.position = Vector3(0, -0.75, -1.3)
		spieler.kamera.add_child(_anzeige)
