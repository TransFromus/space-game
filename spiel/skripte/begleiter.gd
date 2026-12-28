class_name Begleiter
extends Node3D
## Der Begleiter schwebt mit etwas Abstand mit und sagt nur selten von selbst etwas.
## Mit Tab ruft man ihn: Dann kommt er ins Bild und sagt, was als Nächstes hilft.

## Mindestens so viele Sekunden Ruhe zwischen zwei zufälligen Sprüchen.
@export var redepause: float = 150.0
## Auch wenn etwas zum ersten Mal passiert, wartet er so viele Sekunden nach dem letzten Spruch.
@export var kurze_pause: float = 25.0
## Nach so vielen Sekunden Stillstand wird er ungeduldig.
@export var geduld: float = 180.0
## So lange bleibt er in der Nähe, nachdem er auf einen Ruf geantwortet hat.
@export var besuchszeit: float = 4.0

## Plätze vom Kopf des Spielers aus: rechts, hoch, nach vorn (negativ).
const PLATZ_FERN := Vector3(5.0, 2.2, -7.5)
const PLATZ_NAH := Vector3(0.75, -0.05, -2.3)

## Diese Ereignisse sind so wichtig, dass sie einen anderen Spruch unterbrechen dürfen.
const WICHTIG: Array[String] = [
	"start", "zurueck", "luft_knapp", "erstickt", "teil_eingebaut", "alle_teile",
]

## Gemeinsame Spielzeit in Sekunden. Davon hängt ab, wie viel er von sich erzählt.
var gemeinsame_zeit: float = 0.0
## So viele Teile seiner Geschichte hat er schon erzählt.
var erzaehlt: int = 0
## Was schon einmal passiert ist, damit er Erstes und Wiederholtes unterscheidet.
var erlebt: Array[String] = []

## Sekunden seit dem letzten Spruch.
var _ruhe: float = INF
## So lange bleibt er noch beim Spieler. Bei 0 schwebt er wieder weiter weg.
var _besuch: float = 0.0
var _stillstand: float = 0.0
var _letzter_spruch: String = ""

@onready var spieler: Spieler = $"../Spieler"
@onready var koerper: Node3D = $Koerper
@onready var sprechblase: Control = $Sprechblase/Kasten
@onready var text: Label = $Sprechblase/Kasten/Rand/Text
@onready var ausblenden: Timer = $Ausblenden


func _ready() -> void:
	sprechblase.visible = false
	ausblenden.timeout.connect(sprechblase.hide)
	spieler.erlebnis.connect(reagieren)
	spieler.sauerstoff.wird_knapp.connect(reagieren.bind("luft_knapp"))
	spieler.inventar.geaendert.connect(_auf_erste_funde_achten)
	global_position = _wunschplatz()


func _process(delta: float) -> void:
	gemeinsame_zeit += delta
	_ruhe += delta
	_besuch = maxf(_besuch - delta, 0.0)
	_schweben(delta)
	_auf_ferne_achten()
	_auf_stillstand_achten(delta)
	_geschichte_erzaehlen()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("begleiter") and is_processing():
		get_viewport().set_input_as_handled()
		if ist_da():
			_besuch = 0.0
		else:
			rufen()


## Ist er gerade beim Spieler, weil der ihn gerufen hat?
func ist_da() -> bool:
	return _besuch > 0.0


## Kommt ins Bild und sagt, was als Nächstes hilft. Noch einmal Tab schickt ihn wieder weg.
func rufen() -> void:
	sagen(Sprueche.ZIELE[spieler.anzeige.naechstes_ziel()].rat)
	_besuch = ausblenden.time_left + besuchszeit


## Sagt etwas zu einem Ereignis, falls es wichtig ist oder er lange genug still war.
func reagieren(ereignis: String) -> void:
	if not Sprueche.SITUATIONEN.has(ereignis):
		return
	var pause := redepause if erlebt.has(ereignis) else kurze_pause
	if WICHTIG.has(ereignis):
		pause = 0.0
	if _ruhe < pause:
		return
	if not erlebt.has(ereignis):
		erlebt.append(ereignis)
	var auswahl: Array = Sprueche.SITUATIONEN[ereignis].duplicate()
	if auswahl.size() > 1:
		auswahl.erase(_letzter_spruch)
	sagen(auswahl.pick_random())


## Zeigt einen Spruch an und spricht ihn, wenn es eine Aufnahme davon gibt.
func sagen(spruch: String) -> void:
	_letzter_spruch = spruch
	_ruhe = 0.0
	text.text = "%s: %s" % [Sprueche.NAME, spruch]
	sprechblase.visible = true
	# Längere Texte bleiben länger stehen.
	ausblenden.start(maxf(2.5 + spruch.length() * 0.06, Klang.sprechen(spruch) + 0.8))


## Meist schwebt er weiter weg am Rand. Ist er gerufen, kommt er schräg vor den Spieler.
func _wunschplatz() -> Vector3:
	var platz := spieler.kopf.global_position + spieler.basis * (PLATZ_NAH if ist_da() else PLATZ_FERN)
	platz.y = maxf(platz.y, spieler.gelaende.hoehe(platz.x, platz.z) + 0.8)
	return platz


func _schweben(delta: float) -> void:
	var platz := _wunschplatz()
	if global_position.distance_to(platz) > 25.0:
		global_position = platz
	global_position = global_position.lerp(platz, 1.0 - exp(-2.5 * delta))
	koerper.position.y = sin(gemeinsame_zeit * 2.0) * 0.12
	var blickziel := spieler.global_position + Vector3.UP * 1.6
	if global_position.distance_to(blickziel) > 0.3:
		look_at(blickziel)


func _auf_ferne_achten() -> void:
	if spieler.sauerstoff.entfernung() > 45.0 and not erlebt.has("weit_draussen"):
		reagieren("weit_draussen")


func _auf_stillstand_achten(delta: float) -> void:
	_stillstand = 0.0 if spieler.velocity.length() > 0.5 else _stillstand + delta
	if _stillstand > geduld:
		_stillstand = 0.0
		reagieren("herumstehen")


func _auf_erste_funde_achten() -> void:
	if spieler.inventar.mengen["Holz"] > 0 and not erlebt.has("erstes_holz"):
		reagieren("erstes_holz")
	elif spieler.inventar.mengen["Stein"] > 0 and not erlebt.has("erster_stein"):
		reagieren("erster_stein")


func _geschichte_erzaehlen() -> void:
	if erzaehlt >= Sprueche.GESCHICHTE.size() or _ruhe < redepause or spieler.sauerstoff.ist_knapp():
		return
	var teil := Sprueche.GESCHICHTE[erzaehlt]
	if gemeinsame_zeit >= teil.minute * 60.0:
		erzaehlt += 1
		sagen(teil.text)
