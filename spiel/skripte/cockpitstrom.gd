class_name Cockpitstrom
extends Node
## Der Strom im Cockpit. Ohne ihn ist alles dunkel: die Bildschirme, alle Tasten und die kleinen Lampen an Schaltern, Regler, Hebel
## und Steuerhorn. Nur der Startknopf blinkt.
##
## Drückt man ihn, wacht das Cockpit auf, einmal bei jedem Start: Vom Startknopf aus läuft eine Welle aus Licht über alle
## Bedienelemente, danach blinken ihre Lampen zum Test. Die Bildschirme gehen nacheinander an, prüfen sich und lassen ihre
## Anzeigen hochlaufen (bordbild.gd). Am Ende zeigt jede Lampe, was wirklich an ist.
##
## Wann das Cockpit an- und ausgeht, bestimmen cockpit.gd auf dem Planeten und lobby.gd im Weltraum. Im Titelbild und im
## Vorspann ist es immer an.

## Das Cockpit ist an- oder ausgegangen, oder es ist fertig aufgewacht.
signal geaendert

## Alle Zeiten sind in Sekunden. So lange dauert das Aufwachen im Ganzen.
const DAUER := 3.8
## Dann läuft die Welle los, mit so vielen Metern pro Sekunde.
const VORLAUF := 0.12
const WELLE := 2.8
## So oft in der Sekunde blinken die Lampen beim Test. Ab TESTENDE geht es über in das, was wirklich an ist.
const BLINKEN := 2.2
const TESTENDE := 2.3
## Ein Bildschirm geht umso später an, je weiter er vom Startknopf weg ist: so viele Sekunden je Meter. Dann braucht er so lange.
const SCHIRMBEGINN := 0.25
const SCHIRMPAUSE := 0.4
const SCHIRMDAUER := 1.9
## So lange dauert das Ausgehen.
const AUSGEHEN := 0.6

## Ist das Cockpit an? Das gilt vom Druck auf den Startknopf an, auch schon beim Aufwachen.
var wach: bool = true
## Das steht in der Bildmitte, wenn man eine Taste ansieht und das Cockpit aus ist.
var grund: String = "Das Cockpit ist aus. Drück erst den Startknopf am Pilotensitz"
## Wo der Startknopf im Schiff ist. Das trägt bedienpult.gd ein.
var startknopf := Vector3.ZERO

var _seit: float = DAUER
## Beim Ausgehen werden alle Lampen zusammen dunkler, von 1 bis 0.
var _kraft: float = 1.0

@onready var raum: Innenraum = get_parent()
@onready var lichter: Raumlicht = $"../Raumlicht"


## Das Cockpit wacht auf. War es schon an, startet es neu.
func starten() -> void:
	wach = true
	_seit = 0.0
	_kraft = 1.0
	Klang.spielen("cockpit_an")
	geaendert.emit()


## Ab jetzt ist es aus. Mit sofort sieht man das Ausgehen nicht, zum Beispiel nach dem Laden.
func ausschalten(sofort: bool = false) -> void:
	if not wach:
		return
	wach = false
	_seit = DAUER
	if sofort:
		_kraft = 0.0
		_raum_beleuchten()
	else:
		Klang.spielen("cockpit_aus")
	geaendert.emit()


## Wacht das Cockpit gerade auf?
func laeuft() -> bool:
	return _seit < DAUER


## Ändert sich gerade etwas, auch ohne dass jemand etwas schaltet? Dann müssen die Lampen in jedem Schritt neu gemalt werden.
func unruhig() -> bool:
	return laeuft() or _kraft != (1.0 if wach else 0.0)


## Wie weit eine Lampe vom Startknopf weg ist, in Metern.
func weg(ort: Vector3) -> float:
	return raum.to_local(ort).distance_to(startknopf)


## Wie hell eine Lampe gerade ist, von 0 bis 1. weit sind die Meter bis zum Startknopf, zustand ist, wie hell sie sonst wäre.
func licht(weit: float, zustand: float) -> float:
	var hell := zustand * _kraft
	if laeuft():
		var seit_welle := _seit - VORLAUF - weit / WELLE
		if seit_welle < 0.0:
			return 0.0
		var blitz := exp(-4.0 * seit_welle)
		var test := 0.45 - 0.45 * cos(TAU * BLINKEN * seit_welle)
		hell = maxf(blitz, lerpf(test, zustand, smoothstep(TESTENDE, DAUER, _seit)))
	# Fällt der Strom im Schiff aus, werden auch die Lampen dunkel (cockpit.gd).
	return hell * lichter.bordlicht


## Wie weit ein Bildschirm schon hochgefahren ist: 0 ist aus, 1 ist fertig.
func schirm(weit: float) -> float:
	if not wach:
		return 1.0 if _kraft > 0.5 else 0.0
	return clampf((_seit - SCHIRMBEGINN - weit * SCHIRMPAUSE) / SCHIRMDAUER, 0.0, 1.0) if laeuft() else 1.0


func _physics_process(delta: float) -> void:
	if not unruhig():
		return
	_kraft = move_toward(_kraft, 1.0 if wach else 0.0, delta / AUSGEHEN)
	_seit += delta
	_raum_beleuchten()
	if not unruhig():
		geaendert.emit()


## Die Bildschirme beleuchten auch Pult und Wände. Mit jedem, der angeht, wird es auf der Brücke etwas heller.
func _raum_beleuchten() -> void:
	var hell := _kraft if not laeuft() else smoothstep(SCHIRMBEGINN, DAUER - 0.6, _seit)
	# In Stufen, denn jede Änderung rechnet das Licht im ganzen Schiff neu aus.
	hell = snappedf(hell, 0.05)
	if hell != lichter.cockpit:
		lichter.cockpit = hell
