class_name Bordcomputer
extends Node
## Der Computer des Raumschiffs meldet, was wichtig ist. Er hat eine eigene Stimme, getrennt vom Begleiter.
## Die Aufnahmen heißen assets/audio/voice/computer/<ereignis>.mp3. Fehlt eine, bleibt er bei diesem Ereignis still.

const EREIGNISSE: Array[String] = [
	"schiff_status", "sauerstoff_niedrig", "leben_niedrig", "teil_gefunden", "teil_eingebaut", "weg_aktiv",
]
## Unter diesem Anteil warnt er vor zu wenig Leben. Erst wenn man wieder über ERHOLT war, warnt er noch einmal.
const LEBEN_NIEDRIG := 0.3
const ERHOLT := 0.5
## Den Status sagt er beim Betreten des Schiffs, aber höchstens alle so viele Sekunden.
const STATUSPAUSE := 120.0

var _leben_gemeldet: bool = false
var _war_drinnen: bool = false
var _seit_status: float = INF

@onready var spieler: Spieler = $"../Spieler"
@onready var raumschiff: Raumschiff = $"../Raumschiff"
@onready var abflug: Abflug = $"../Abflug"
@onready var ankunft: Ankunft = $"../Ankunft"
@onready var wegweiser: Wegweiser = $"../Wegweiser"


func _ready() -> void:
	spieler.sauerstoff.wird_knapp.connect(melden.bind("sauerstoff_niedrig"))
	spieler.erlebnis.connect(_auf_erlebnis)
	wegweiser.gestartet.connect(melden.bind("weg_aktiv"))


func melden(ereignis: String) -> void:
	Klang.computer_meldet(ereignis)


func _auf_erlebnis(erlebnis: String) -> void:
	match erlebnis:
		"teil_gefunden", "teil_geladen": melden("teil_gefunden")
		"teil_eingebaut", "alle_teile": melden("teil_eingebaut")


func _process(delta: float) -> void:
	var anteil := spieler.gesundheit.leben / spieler.gesundheit.maximum
	if anteil > ERHOLT:
		_leben_gemeldet = false
	elif anteil < LEBEN_NIEDRIG and not _leben_gemeldet and not spieler.tot:
		_leben_gemeldet = true
		melden("leben_niedrig")
	_seit_status += delta
	var drinnen := raumschiff.ist_drinnen(spieler.global_position) and not abflug.laeuft and not ankunft.laeuft
	if drinnen and not _war_drinnen and _seit_status > STATUSPAUSE:
		_seit_status = 0.0
		melden("schiff_status")
	_war_drinnen = drinnen
