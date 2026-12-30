extends Node
## Spielt alle Töne ab. Von überall aufrufbar, zum Beispiel mit Klang.spielen("holz").
## Woher die Aufnahmen stammen, steht in vault/areas/space-game-quellen.md.

## Der Bordcomputer spricht gerade diesen Text, und nach so vielen Sekunden ist er fertig.
signal computer_sagt(text: String, dauer: float)

## Name des Tons und wie viele Varianten es gibt. Bei 0 heißt die Datei wie der Ton,
## sonst holz_1.ogg, holz_2.ogg und so weiter.
const TOENE: Dictionary[String, int] = {
	"holz": 3, "baum_faellt": 0, "stein": 4, "stein_bricht": 0, "holz_nachlegen": 0,
	"schritt_gras": 4, "schritt_fels": 4, "schritt_bau": 3, "schritt_wasser": 3,
	"bauen": 0, "abreissen": 0, "kaufen": 0, "teil": 0, "knapp": 0, "ersticken": 0, "klick": 0,
	"scan": 0, "absturz": 0, "stoerung": 0, "alarm": 0,
	"husten": 3, "schmerz": 2, "kran": 0, "kraftfeld": 0, "tuer_auf": 0, "tuer_zu": 0, "gurt_zu": 0, "gurt_auf": 0, "druck_sinkt": 0, "druck_steigt": 0,
	"cockpit_an": 0, "cockpit_aus": 0, "sitz_rastet": 0,
}

## Töne aus assets/audio/effekte/ und daneben ihr Ersatz aus klaenge/. Der Ersatz spielt, solange die Datei
## oder ihr Eintrag in assets/LIZENZ.md fehlt.
const EFFEKTE: Dictionary[String, String] = {
	"laser_stein": "reinigung", "laser_holz": "reinigung", "drohne": "reinigung", "schiffsraum": "triebwerk",
	"teil_hoch": "teil", "teil_ab": "teil", "begleiter_da": "klick", "geschafft": "kaufen", "hoehle": "hoehle",
	"triebwerk_start": "triebwerk_start", "triebwerk_aus": "triebwerk_aus", "ausfall": "ausfall", "warnton": "warnton",
}

var _varianten: Dictionary[String, Array] = {}
var _spieler: Array[AudioStreamPlayer] = []
var _naechster: int = 0
## Welchen Satz der Bordcomputer zu jedem Ereignis zuletzt gesagt hat.
var _zuletzt: Dictionary[String, int] = {}
## Der Begleiter und der Bordcomputer haben jeder eine eigene Stimme und einen eigenen Bus.
var geist := Sprecher.new("Sprache_Begleiter")
var computer := Sprecher.new("Sprache_Computer")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for ton in TOENE:
		_varianten[ton] = []
		if TOENE[ton] == 0:
			_varianten[ton].append(load("res://klaenge/%s.ogg" % ton))
		for i in TOENE[ton]:
			_varianten[ton].append(load("res://klaenge/%s_%d.ogg" % [ton, i + 1]))
	for ton in EFFEKTE:
		_varianten[ton] = [tondatei(ton)]
	# Acht Abspieler reichen, damit sich mehrere Töne überlagern können.
	for i in 8:
		var abspieler := AudioStreamPlayer.new()
		abspieler.bus = "Effekte"
		add_child(abspieler)
		_spieler.append(abspieler)
	geist.andere = computer
	computer.andere = geist
	add_child(geist)
	add_child(computer)
	Einstellungen.anwenden()
	# Beim Schließen des Fensters soll erst spiel_beenden() laufen.
	get_tree().auto_accept_quit = false


func _notification(was: int) -> void:
	if was == NOTIFICATION_WM_CLOSE_REQUEST:
		spiel_beenden()


## Beendet das Spiel. Laufen dabei noch Töne, meldet Godot am Ende Fehler im Log. Deshalb wird es vorher still.
func spiel_beenden() -> void:
	# In der Pause fängt kein Ton mehr neu an.
	Musik.process_mode = Node.PROCESS_MODE_DISABLED
	get_tree().paused = true
	schweigen()
	for art in ["AudioStreamPlayer", "AudioStreamPlayer3D"]:
		for abspieler in get_tree().root.find_children("*", art, true, false):
			abspieler.stop()
	# So lange braucht die Tonausgabe höchstens, um die Dateien loszulassen.
	await get_tree().create_timer(0.15, true, false, true).timeout
	get_tree().quit()


## Die Datei zu einem Ton oder zu einem Effekt.
func tondatei(ton: String) -> AudioStream:
	var effekt := Assets.ton("audio/effekte/" + ton) if EFFEKTE.has(ton) else null
	return effekt if effekt else load("res://klaenge/%s.ogg" % EFFEKTE.get(ton, ton))


## hoehe verändert die Tonhöhe. Ein bisschen Zufall sorgt dafür, dass nichts eintönig klingt.
func spielen(ton: String, hoehe: float = 1.0) -> void:
	var abspieler := _spieler[_naechster]
	_naechster = (_naechster + 1) % _spieler.size()
	abspieler.stream = _varianten[ton].pick_random()
	abspieler.pitch_scale = hoehe * randf_range(0.94, 1.06)
	abspieler.play()


## Der Begleiter sagt einen Satz. Fehlt die Aufnahme seiner Persönlichkeit, bleibt er still. Gibt zurück, nach wie vielen Sekunden er fertig ist, oder 0 ohne Aufnahme.
func geist_sagt(text: String) -> float:
	var aufnahme := _geist_aufnahme(text)
	if aufnahme == null:
		# Auch ohne Aufnahme ist der alte Satz vorbei.
		geist.schweigen()
	return geist.sprechen(text, aufnahme)


## So viele Sekunden dauert die Aufnahme. 0, wenn es keine gibt.
func sprechdauer(text: String) -> float:
	var aufnahme := _geist_aufnahme(text)
	return aufnahme.get_length() if aufnahme else 0.0


## Der Bordcomputer meldet ein Ereignis. Was er dazu sagt, steht in sprueche.gd unter COMPUTER, oder man gibt
## den Text gleich mit. Meldet er dasselbe gerade schon, passiert nichts. Gibt zurück, wie viele Sekunden es dauert.
func computer_meldet(ereignis: String, text: String = "") -> float:
	if computer.satz == ereignis and computer.beschaeftigt():
		return computer.rest()
	var texte: Array = [text] if text else Sprueche.COMPUTER[ereignis]
	# Der Reihe nach, damit er nicht zweimal hintereinander dasselbe sagt.
	var nummer: int = _zuletzt.get(ereignis, -1) + 1
	nummer = 0 if nummer >= texte.size() else nummer
	_zuletzt[ereignis] = nummer
	var aufnahme := Assets.ton("audio/voice/computer/" + (ereignis if nummer == 0 else "%s_%d" % [ereignis, nummer + 1]))
	var dauer := computer.sprechen(ereignis, aufnahme if aufnahme else _vorlaeufig(texte[nummer]))
	computer_sagt.emit(texte[nummer], maxf(dauer, 3.0))
	return dauer


## Jede Persönlichkeit hat ihren eigenen Ordner.
func _geist_aufnahme(text: String) -> AudioStream:
	return Assets.ton("audio/voice/%s/%s" % [Kleidung.wahl.person, Sprueche.schluessel(text)])


## Die bisherige Stimme spricht, bis es eine neue Aufnahme gibt. Sie macht werkzeuge/stimme.py,
## der Dateiname ist eine Prüfsumme des Textes.
func _vorlaeufig(text: String) -> AudioStream:
	var pfad := "res://stimme/%s.ogg" % text.md5_text().left(12)
	return load(pfad) if ResourceLoader.exists(pfad) else null


## Beide Stimmen hören sofort auf, zum Beispiel beim Überspringen.
func schweigen() -> void:
	geist.schweigen()
	computer.schweigen()


## Ein Abspieler für einen Ton, der sich endlos wiederholt.
func dauerton(ton: String) -> AudioStreamPlayer:
	var abspieler := AudioStreamPlayer.new()
	abspieler.stream = _endlos(ton)
	abspieler.bus = "Effekte"
	return abspieler


## Dasselbe für einen Ton, der aus einer Richtung kommt und in der Ferne leiser wird. weite sind Meter.
func dauerton_im_raum(ton: String, weite: float) -> AudioStreamPlayer3D:
	var abspieler := AudioStreamPlayer3D.new()
	abspieler.stream = _endlos(ton)
	abspieler.bus = "Effekte"
	abspieler.unit_size = weite / 8.0
	abspieler.max_distance = weite
	return abspieler


func _endlos(ton: String) -> AudioStream:
	var stueck := tondatei(ton)
	# Dateien in den Formaten ogg und mp3 haben beide diesen Schalter.
	stueck.set("loop", true)
	return stueck
