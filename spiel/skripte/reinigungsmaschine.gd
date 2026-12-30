class_name Reinigungsmaschine
extends Bauteil
## Macht aus verunreinigten Rohstoffen rohe. Man füllt sie ein, wartet und holt sie sauber wieder ab.
## Strom bekommt sie über ein Kabel von einem laufenden Generator.

## So viel passt höchstens hinein.
const FASSUNG := 200
## Sekunden, bis ein Stück sauber ist. Das Upgrade "Reinigungsfilter" macht es schneller.
const DAUER := 1.5
## So hell ist die Anzeige, wenn sie nichts zu tun hat.
const RUHELICHT := 0.35

## Was noch schmutzig ist und was schon sauber ist, nach Art.
var schmutzig: Dictionary = {}
var sauber: Dictionary = {}
var _zeit: float = 0.0

@onready var summen: AudioStreamPlayer3D = $Summen
@onready var spieler: Spieler = get_tree().get_first_node_in_group("spieler")


func _ready() -> void:
	super()
	(summen.stream as AudioStreamOggVorbis).loop = true
	Modelle.beleuchten($Modell, 1.0, RUHELICHT)


func _process(delta: float) -> void:
	var arbeitet := _summe(schmutzig) > 0 and hat_strom()
	if arbeitet != summen.playing:
		summen.playing = arbeitet
		Modelle.beleuchten($Modell, 1.0, 1.0 if arbeitet else RUHELICHT)
	if not arbeitet:
		return
	_zeit += delta * (1.0 + 0.5 * spieler.verbesserungen.stufe("Reinigungsfilter"))
	while _zeit >= DAUER and _summe(schmutzig) > 0:
		_zeit -= DAUER
		var art: String = schmutzig.keys()[0]
		schmutzig[art] -= 1
		sauber[art] = sauber.get(art, 0) + 1
		if schmutzig[art] == 0:
			schmutzig.erase(art)


func _summe(inhalt: Dictionary) -> int:
	var summe := 0
	for menge: int in inhalt.values():
		summe += menge
	return summe


func hinweis_text(wer: Spieler) -> String:
	var teile: PackedStringArray = []
	if _summe(sauber) > 0:
		teile.append("%d saubere entnehmen" % _summe(sauber))
	if _unreines_dabei(wer) > 0 and _summe(schmutzig) < FASSUNG:
		teile.append("%d unreine einfüllen" % mini(_unreines_dabei(wer), FASSUNG - _summe(schmutzig)))
	var text := "Hier werden unreine Rohstoffe sauber" if teile.is_empty() else "{benutzen}: " + " und ".join(teile)
	if _summe(schmutzig) > 0:
		text += " (noch %d in Arbeit)" % _summe(schmutzig)
	if not hat_strom():
		text = "Kein Strom. Verbinde sie per Stromkabel mit einem laufenden Generator\n" + text
	return text + ", {abreissen}: abreißen"


func _unreines_dabei(wer: Spieler) -> int:
	var summe := 0
	for art: String in Planeten.rohstoffe():
		summe += wer.inventar.rucksack.anzahl(art + Rohstoffe.UNREIN)
	return summe


## Erst das Saubere herausnehmen, dann das Unreine einfüllen.
func benutzen(wer: Spieler) -> void:
	for art: String in sauber.keys():
		sauber[art] = wer.inventar.hinzufuegen(art, sauber[art])
		if sauber[art] == 0:
			sauber.erase(art)
	for art: String in Planeten.rohstoffe():
		var menge := wer.inventar.rucksack.herausnehmen(art + Rohstoffe.UNREIN, FASSUNG - _summe(schmutzig))
		if menge > 0:
			schmutzig[art] = schmutzig.get(art, 0) + menge
	Klang.spielen("teil", 1.3)


func daten() -> Dictionary:
	return {"schmutzig": schmutzig, "sauber": sauber}


func daten_laden(neu: Dictionary) -> void:
	for art: String in neu.get("schmutzig", {}):
		schmutzig[art] = int(neu.schmutzig[art])
	for art: String in neu.get("sauber", {}):
		sauber[art] = int(neu.sauber[art])


## Beim Abreißen kommt auch der Inhalt zurück.
func abgerissen(wer: Spieler) -> void:
	for art: String in sauber:
		wer.inventar.hinzufuegen(art, sauber[art])
	for art: String in schmutzig:
		wer.inventar.hinzufuegen(art + Rohstoffe.UNREIN, schmutzig[art])
