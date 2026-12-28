extends Node
## Die Musik. Zu jedem Zustand gehören ein oder mehrere Stücke in assets/audio/music/, zum Beispiel ruhe und ruhe_2.
## Wechselt der Zustand, wird übergeblendet. Nach einer Weile kommt auch im selben Zustand das nächste Stück.
## Auf dem Planeten wählt musikwahl.gd den Zustand, die anderen Szenen setzen ihn selbst.

## Jeder Zustand und welcher ihn vertritt, solange es für ihn kein Stück gibt. Ohne Vertretung ist es dann still.
const ZUSTAENDE: Dictionary[String, String] = {
	"erkundung": "", "bau": "", "gefahr": "", "ruhe": "", "titel": "lobby", "lobby": "erkundung", "abflug": "ruhe",
	"hoehle": "ruhe",
}
## Diese Stücke fangen jedes Mal von vorn an. Alle anderen machen dort weiter, wo sie zuletzt aufgehört haben.
const VON_VORN: Array[String] = ["titel", "abflug"]
## So viele Sekunden dauert der Wechsel.
const UEBERBLENDEN := 2.0
## Nach so vielen Sekunden kommt das nächste Stück desselben Zustands.
const STUECKDAUER := 200.0
## Etwas leiser als alles andere.
const LAUTSTAERKE := 0.6
## So viel bleibt davon übrig, solange der Begleiter oder der Bordcomputer spricht.
const BEIM_SPRECHEN := 0.5

## Ein leerer Zustand heißt: keine Musik.
var zustand: String = ""
## Die Abspieler, nach dem Namen ihres Stücks.
var spieler: Dictionary[String, AudioStreamPlayer] = {}
## Zu jedem Zustand die Namen seiner Stücke.
var stuecke: Dictionary[String, Array] = {}

## Welches Stück in jedem Zustand an der Reihe ist und wie lange es schon läuft.
var _dran: Dictionary[String, int] = {}
var _laufzeit: Dictionary[String, float] = {}
## Wie weit jedes Stück eingeblendet ist, von 0 bis 1.
var _anteile: Dictionary[String, float] = {}
## Wie laut jedes Stück zuletzt gestellt wurde.
var _lautstaerken: Dictionary[String, float] = {}
var _platz: float = 1.0


func _ready() -> void:
	# Die Musik läuft auch in Menüs weiter.
	process_mode = Node.PROCESS_MODE_ALWAYS
	for name_ in ZUSTAENDE:
		var datei := name_
		while Assets.ton("audio/music/" + datei):
			_anlegen(name_, datei, Assets.ton("audio/music/" + datei))
			datei = "%s_%d" % [name_, stuecke[name_].size() + 1]


func _anlegen(zustand_: String, name_: String, stueck: AudioStream) -> void:
	var abspieler := AudioStreamPlayer.new()
	abspieler.stream = _schleife(stueck)
	abspieler.bus = "Musik"
	abspieler.volume_linear = 0.0
	add_child(abspieler)
	spieler[name_] = abspieler
	stuecke.get_or_add(zustand_, []).append(name_)
	_anteile[name_] = 0.0


## Schaltet die Wiederholung ein. Bei WAV-Dateien heißt sie anders.
func _schleife(stueck: AudioStream) -> AudioStream:
	if stueck is AudioStreamWAV:
		stueck.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stueck.loop_end = roundi(stueck.get_length() * stueck.mix_rate)
	else:
		stueck.loop = true
	return stueck


## Das Stück, das jetzt zu hören sein soll, oder "".
func laufendes() -> String:
	var gemeint := _mit_vertretung()
	return stuecke[gemeint][_dran.get(gemeint, 0)] if stuecke.has(gemeint) else ""


func _mit_vertretung() -> String:
	var gemeint := zustand
	while not stuecke.has(gemeint) and ZUSTAENDE.get(gemeint, "") != "":
		gemeint = ZUSTAENDE[gemeint]
	return gemeint


func _process(delta: float) -> void:
	_weiterschalten(delta)
	var spricht := Klang.geist.playing or Klang.computer.playing
	_platz = move_toward(_platz, BEIM_SPRECHEN if spricht else 1.0, delta)
	var jetzt := laufendes()
	for name_ in spieler:
		var abspieler := spieler[name_]
		_anteile[name_] = move_toward(_anteile[name_], 1.0 if name_ == jetzt else 0.0, delta / UEBERBLENDEN)
		# So bleibt die Musik beim Überblenden gleich laut. Mit einer geraden Linie gäbe es in der Mitte ein Loch.
		var laut := LAUTSTAERKE * _platz * sin(_anteile[name_] * PI / 2.0)
		# Nur bei Änderungen, sonst bekäme der Ton in jedem Bild für jedes Stück einen neuen Auftrag.
		if _lautstaerken.get(name_) != laut:
			_lautstaerken[name_] = laut
			abspieler.volume_linear = laut
		var still := _anteile[name_] == 0.0
		if still and name_ in VON_VORN:
			abspieler.stop()
		if abspieler.stream_paused != still:
			abspieler.stream_paused = still
		if not still and not abspieler.playing:
			abspieler.play()


func _weiterschalten(delta: float) -> void:
	var gemeint := _mit_vertretung()
	if not stuecke.has(gemeint):
		return
	_laufzeit[gemeint] = _laufzeit.get(gemeint, 0.0) + delta
	if _laufzeit[gemeint] > STUECKDAUER:
		_laufzeit[gemeint] = 0.0
		_dran[gemeint] = (_dran.get(gemeint, 0) + 1) % stuecke[gemeint].size()
