extends Node
## Spielt alle Töne ab. Von überall aufrufbar, zum Beispiel mit Klang.spielen("holz").
## Woher die Aufnahmen stammen, steht in vault/areas/space-game-quellen.md.

## Name des Tons und wie viele Varianten es gibt. Bei 0 heißt die Datei wie der Ton,
## sonst holz_1.ogg, holz_2.ogg und so weiter.
const TOENE: Dictionary[String, int] = {
	"holz": 3, "baum_faellt": 0, "stein": 4, "stein_bricht": 0, "holz_nachlegen": 0,
	"schritt_gras": 4, "schritt_fels": 4, "schritt_bau": 3, "schritt_wasser": 3,
	"bauen": 0, "abreissen": 0, "kaufen": 0, "teil": 0, "knapp": 0, "ersticken": 0, "klick": 0,
	"scan": 0, "absturz": 0, "stoerung": 0, "alarm": 0,
	"husten": 3, "schmerz": 2, "kran": 0, "kraftfeld": 0, "tuer": 0,
}

var _varianten: Dictionary[String, Array] = {}
var _spieler: Array[AudioStreamPlayer] = []
var _naechster: int = 0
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


## hoehe verändert die Tonhöhe. Ein bisschen Zufall sorgt dafür, dass nichts eintönig klingt.
func spielen(ton: String, hoehe: float = 1.0) -> void:
	var abspieler := _spieler[_naechster]
	_naechster = (_naechster + 1) % _spieler.size()
	abspieler.stream = _varianten[ton].pick_random()
	abspieler.pitch_scale = hoehe * randf_range(0.94, 1.06)
	abspieler.play()


## Der Begleiter sagt einen Satz. Gibt zurück, nach wie vielen Sekunden er fertig ist, oder 0 ohne Aufnahme.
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


## Der Bordcomputer meldet ein Ereignis. Die Aufnahme heißt wie das Ereignis.
func computer_meldet(ereignis: String, ersatztext: String = "") -> void:
	var aufnahme := Assets.ton("audio/voice/computer/" + ereignis)
	computer.sprechen(ereignis, aufnahme if aufnahme else _vorlaeufig(ersatztext))


func _geist_aufnahme(text: String) -> AudioStream:
	var aufnahme := Assets.ton("audio/voice/geist/" + Sprueche.schluessel(text))
	return aufnahme if aufnahme else _vorlaeufig(text)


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
	var stueck: AudioStreamOggVorbis = load("res://klaenge/%s.ogg" % ton)
	stueck.loop = true
	abspieler.stream = stueck
	abspieler.bus = "Effekte"
	return abspieler
