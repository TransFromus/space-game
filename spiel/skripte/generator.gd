class_name Generator
extends Bauteil
## Verbrennt Holz oder Kohle und erzeugt dabei eine Luftzone. Rechtsklick öffnet ihn, dort legt man den Brennstoff ein.
## Solange etwas darin liegt, läuft er. Zuerst verbrennt immer, was in BRENNSTOFFE weiter vorn steht.

## Wird gesendet, wenn der ganze Brennstoff verbraucht ist.
signal ausgegangen

## So viele Sekunden brennt ein Stück. Das Upgrade "Sparsamer Generator" verlängert alle gleich.
const BRENNSTOFFE: Dictionary[String, float] = {"Holz": 20.0, "Kohle": 60.0}
## So viele Stücke passen von jeder Sorte hinein. Das Stück im Feuer zählt nicht mit.
const FASSUNG := 10

## Was bereitliegt, aber noch nicht brennt, nach Art.
var vorrat: Dictionary[String, int] = {}
## Was gerade im Feuer liegt und wie viele Sekunden es noch brennt.
var im_feuer: String = ""
var brennrest: float = 0.0
var _auslaufen: Tween
var _glut: float = -1.0

@onready var luftzone: Luftzone = $Luftzone
@onready var brummen: AudioStreamPlayer3D = $Brummen
@onready var spieler: Spieler = get_tree().get_first_node_in_group("spieler")


func _ready() -> void:
	super()
	(brummen.stream as AudioStreamOggVorbis).loop = true


func _process(delta: float) -> void:
	if brennrest > 0.0:
		brennrest -= delta
		if brennrest <= 0.0 and not _nachlegen():
			brennrest = 0.0
			ausgegangen.emit()
	luftzone.aktiv = laeuft()
	_glut_zeigen()
	if luftzone.aktiv:
		if _auslaufen:
			_auslaufen.kill()
			_auslaufen = null
			brummen.pitch_scale = 1.0
		if not brummen.playing:
			brummen.play()
	elif brummen.playing and _auslaufen == null:
		_auslaufen_lassen()


## Holt das nächste Stück aus dem Vorrat ins Feuer. Gibt false zurück, wenn nichts mehr da ist.
func _nachlegen() -> bool:
	for art in BRENNSTOFFE:
		if vorrat.get(art, 0) > 0:
			vorrat[art] -= 1
			im_feuer = art
			brennrest += brenndauer(art)
			return true
	return false


## Brennt er, flackert das Feuer hinter dem Gitter, und die Anzeige leuchtet.
func _glut_zeigen() -> void:
	var zeit := Time.get_ticks_msec() / 1000.0
	var glut := 1.0 + 0.16 * sin(zeit * 11.0) * sin(zeit * 4.3) if luftzone.aktiv else 0.0
	if glut != _glut:
		_glut = glut
		Modelle.beleuchten($Modell, glut, 1.0 if luftzone.aktiv else 0.12)


## Ohne Brennstoff dreht er langsam aus, statt plötzlich zu schweigen.
func _auslaufen_lassen() -> void:
	_auslaufen = create_tween()
	_auslaufen.tween_property(brummen, "pitch_scale", 0.3, 1.6).set_trans(Tween.TRANS_SINE)
	_auslaufen.tween_callback(brummen.stop)


func laeuft() -> bool:
	return brennrest > 0.0


## So viele Sekunden brennt ein Stück davon.
func brenndauer(art: String) -> float:
	return BRENNSTOFFE[art] * spieler.verbesserungen.brennfaktor()


## So viele Sekunden läuft er mit allem, was darin liegt.
func restzeit() -> float:
	var summe := brennrest
	for art in vorrat:
		summe += vorrat[art] * brenndauer(art)
	return summe


func daten() -> Dictionary:
	return {"vorrat": vorrat, "im_feuer": im_feuer, "brennrest": brennrest}


func daten_laden(neu: Dictionary) -> void:
	for art: String in neu.get("vorrat", {}):
		if BRENNSTOFFE.has(art):
			vorrat[art] = int(neu.vorrat[art])
	im_feuer = neu.get("im_feuer", "")
	brennrest = neu.get("brennrest", 0.0)


## Beim Abreißen kommt zurück, was noch nicht im Feuer liegt.
func abgerissen(wer: Spieler) -> void:
	for art in vorrat:
		if vorrat[art] > 0:
			wer.inventar.hinzufuegen(art, vorrat[art])


func hinweis_text(_spieler: Spieler) -> String:
	return "%s\n{abbrechen}: Generator öffnen, {abreissen}: abreißen" % lage()


## Was gerade los ist, für das Fenster und den Hinweis.
func lage() -> String:
	if not laeuft():
		return "Der Generator ist aus. Er braucht Holz oder Kohle"
	var sekunden := ceili(restzeit())
	if sekunden < 100:
		return "Läuft noch %d Sekunden" % sekunden
	return "Läuft noch %d:%02d Minuten" % [floori(sekunden / 60.0), sekunden % 60]


func oeffnen(wer: Spieler) -> void:
	(wer.get_node("../Generatorfenster") as Generatorfenster).zeigen(self)


## So viele Stücke dieser Sorte nimmt er noch an.
func platz(art: String) -> int:
	return maxi(FASSUNG - vorrat.get(art, 0), 0)


## Legt Brennstoff ein und gibt zurück, wie viel es wirklich war.
func einlegen(wer: Spieler, art: String, menge: int) -> int:
	menge = mini(menge, platz(art))
	if menge < 1 or not wer.inventar.bezahlen({art: menge}):
		return 0
	vorrat[art] = vorrat.get(art, 0) + menge
	if not laeuft():
		_nachlegen()
		wer.erlebnis.emit("generator_an")
	Klang.spielen("holz_nachlegen", 1.0 if art == "Holz" else 0.75)
	return menge
