class_name Kohleverdichter
extends Bauteil
## Presst Kohle zu Blöcken, die im Generator doppelt so lange brennen. Rechtsklick öffnet ihn.
## Strom bekommt er über ein Kabel von einem laufenden Generator. Ohne Strom oder Kohle steht der Stempel still.

const ROHSTOFF := "Kohle"
const ERZEUGNIS := "Verdichtete Kohle"
## So viel passt höchstens hinein, von der Kohle und von den fertigen Blöcken.
const FASSUNG := 50
## Sekunden für einen Block. Das Upgrade "Stärkere Presse" macht es schneller.
const DAUER := 8.0
## So viele Sekunden dauert ein Hub des Stempels, passend zum Geräusch, und so viele Meter fährt er dabei herunter.
const TAKT := 2.0
const HUB := 0.3
## So hell ist die Anzeige, wenn er arbeitet, wenn er wartet und wenn er keinen Strom hat.
const LICHT_AN := 1.0
const LICHT_RUHE := 0.35
const LICHT_AUS := 0.1

var kohle: int = 0
var fertig: int = 0
## Wie weit der Block in der Presse ist, von 0 bis 1.
var fortschritt: float = 0.0
## Wo im Hub der Stempel gerade ist, in Sekunden. 0 heißt: ganz oben.
var _takt: float = 0.0
var _oben: float
var _licht: float = -1.0

@onready var stempel: Node3D = $Stempel
@onready var geraeusch: AudioStreamPlayer3D = $Geraeusch
@onready var spieler: Spieler = get_tree().get_first_node_in_group("spieler")


func _ready() -> void:
	super()
	_oben = stempel.position.y
	_fuellung_zeigen()


func _process(delta: float) -> void:
	var strom := hat_strom()
	var arbeitet := strom and kohle > 0 and fertig < FASSUNG
	if arbeitet:
		_pressen(delta)
	_stempeln(delta, arbeitet)
	var licht := LICHT_AN if arbeitet else LICHT_RUHE if strom else LICHT_AUS
	if licht != _licht:
		_licht = licht
		Modelle.beleuchten($Modell, 1.0, licht)


func _pressen(delta: float) -> void:
	fortschritt += delta / dauer()
	if fortschritt < 1.0:
		return
	fortschritt = 0.0
	kohle -= 1
	fertig += 1
	_fuellung_zeigen()


## Bewegt den Stempel im Takt des Geräuschs: langsam hinunter, kurz drücken, mit einem Zischen wieder hinauf.
## Einen angefangenen Hub macht er immer zu Ende.
func _stempeln(delta: float, arbeitet: bool) -> void:
	if _takt == 0.0:
		if not arbeitet:
			return
		geraeusch.pitch_scale = 1.0 + 0.1 * spieler.verbesserungen.stufe("Stärkere Presse")
		geraeusch.play()
	_takt += delta * geraeusch.pitch_scale
	if _takt >= TAKT:
		_takt = 0.0
	stempel.position.y = _oben - HUB * (smoothstep(0.1, 1.0, _takt) - smoothstep(1.35, 1.85, _takt))


## Die Kohle im Trichter und die ersten Blöcke auf der Rutsche sieht man auch von außen.
func _fuellung_zeigen() -> void:
	$Kohle.visible = kohle > 0
	for block: Node3D in $Bloecke.get_children():
		block.visible = block.get_index() < fertig


## So viele Sekunden braucht er für einen Block.
func dauer() -> float:
	return DAUER / (1.0 + 0.5 * spieler.verbesserungen.stufe("Stärkere Presse"))


## So viele Sekunden dauert es noch, bis alle Kohle gepresst ist.
func restzeit() -> float:
	return (kohle - fortschritt) * dauer()


## So viel Kohle passt noch hinein und ist auch da.
func passt() -> int:
	return mini(FASSUNG - kohle, spieler.inventar.verfuegbar(ROHSTOFF))


func einfuellen(menge: int) -> void:
	menge = mini(menge, passt())
	if menge > 0 and spieler.inventar.bezahlen({ROHSTOFF: menge}):
		kohle += menge
		Klang.spielen("holz_nachlegen", 0.75)
		_fuellung_zeigen()


## Was nicht mehr in den Rucksack passt, bleibt liegen.
func entnehmen() -> void:
	fertig = spieler.inventar.hinzufuegen(ERZEUGNIS, fertig)
	Klang.spielen("teil", 1.3)
	_fuellung_zeigen()


func daten() -> Dictionary:
	return {"kohle": kohle, "fertig": fertig, "fortschritt": fortschritt}


func daten_laden(neu: Dictionary) -> void:
	kohle = int(neu.get("kohle", 0))
	fertig = int(neu.get("fertig", 0))
	fortschritt = neu.get("fortschritt", 0.0)
	_fuellung_zeigen()


## Beim Abreißen kommt auch der Inhalt zurück.
func abgerissen(wer: Spieler) -> void:
	for ware: Array in [[ROHSTOFF, kohle], [ERZEUGNIS, fertig]]:
		if ware[1] > 0:
			wer.inventar.hinzufuegen(ware[0], ware[1])


## Was gerade los ist, für das Fenster und den Hinweis.
func lage() -> String:
	if not hat_strom():
		return "Kein Strom. Verbinde den Kohleverdichter per Stromkabel mit einem laufenden Generator."
	if fertig >= FASSUNG:
		return "Die Rutsche ist voll. Nimm die fertigen Stücke heraus."
	if kohle == 0:
		return "Er wartet auf Kohle."
	return "Er presst noch %d Kohle, das dauert %s." % [kohle, Fenster.dauer_text(restzeit())]


func hinweis_text(_spieler: Spieler) -> String:
	return "%s\n{abbrechen}: Kohleverdichter öffnen, {abreissen}: abreißen" % lage()


func oeffnen(wer: Spieler) -> void:
	(wer.get_node("../Verdichterfenster") as Verdichterfenster).zeigen(self)
