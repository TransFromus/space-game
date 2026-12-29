class_name Begleiter
extends Node3D
## Der Begleiter ist normalerweise nicht zu sehen, man hört ihn nur ab und zu.
## Mit Tab hebt der Spieler die linke Hand, und der Begleiter erscheint darüber. Er sagt, was als Nächstes hilft,
## und zeigt auf Wunsch den Weg zum Raumschiff. Noch einmal Tab schickt ihn weg.
## Nur man selbst sieht und hört ihn: Er liegt mit der Hand auf einer eigenen Bildebene, und die Kamera eines
## Mitspielers lässt diese Ebene weg (siehe verbergen_vor). Noch gibt es keinen Mehrspielermodus.

## Mindestens so viele Sekunden Ruhe zwischen zwei zufälligen Sprüchen.
@export var redepause: float = 150.0
## Auch wenn etwas zum ersten Mal passiert, wartet er so viele Sekunden nach dem letzten Spruch.
@export var kurze_pause: float = 25.0
## Nach so vielen Sekunden Stillstand wird er ungeduldig.
@export var geduld: float = 180.0
## So klein ist er, wenn er über der Hand schwebt.
const GROESSE_AUF_DER_HAND := 0.5
## Bildebene 11: Hier liegt alles, was nur der eigene Spieler sehen darf.
const EIGENE_EBENE := 1 << 10

## Diese Ereignisse sind so wichtig, dass sie einen anderen Spruch unterbrechen dürfen.
const WICHTIG: Array[String] = [
	"start", "zurueck", "luft_knapp", "gestorben", "teil_eingebaut", "alle_teile",
]
## Diese kommen immer wieder vor. Dazwischen wartet er so viele Sekunden.
const WIEDERKEHREND: Dictionary[String, float] = {"husten": 12.0, "sturz": 15.0, "voll": 45.0, "teil_geladen": 20.0}

## Gemeinsame Spielzeit in Sekunden. Davon hängt ab, wie viel er von sich erzählt.
var gemeinsame_zeit: float = 0.0
## So viele Teile seiner Geschichte hat er schon erzählt.
var erzaehlt: int = 0
## Was schon einmal passiert ist, damit er Erstes und Wiederholtes unterscheidet.
var erlebt: Array[String] = []

## Sekunden seit dem letzten Spruch.
var _ruhe: float = INF
## Hat ihn der Spieler gerade gerufen?
var _gerufen: bool = false
## Ist der Spieler im letzten Bild gerannt?
var _rannte: bool = false
var _auftritt: Tween
var _stillstand: float = 0.0
var _letzter_spruch: String = ""

@onready var spieler: Spieler = $"../Spieler"
@onready var wegweiser: Wegweiser = $"../Wegweiser"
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
	koerper.visible = false
	for bild: MeshInstance3D in koerper.find_children("*", "MeshInstance3D"):
		bild.layers = EIGENE_EBENE
		bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Für den Mehrspielermodus: Die Kamera eines Mitspielers zeigt weder den Begleiter noch die gehobene Hand.
static func verbergen_vor(kamera: Camera3D) -> void:
	kamera.cull_mask &= ~EIGENE_EBENE


func _process(delta: float) -> void:
	gemeinsame_zeit += delta
	_ruhe += delta
	if koerper.visible:
		_schweben()
	_auf_sprint_achten()
	_auf_ferne_achten()
	_auf_hoehlen_achten()
	_auf_stillstand_achten(delta)
	_geschichte_erzaehlen()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("begleiter") and is_processing() and not spieler.tot:
		get_viewport().set_input_as_handled()
		if ist_da():
			wegschicken()
		else:
			rufen()


## Schwebt er gerade über der Hand des Spielers?
func ist_da() -> bool:
	return _gerufen


## Erscheint über der linken Hand und sagt, was als Nächstes hilft.
func rufen() -> void:
	# Im Fahrzeug hat man die Hände am Lenkrad, und ein Schiffsteil braucht beide. Da antwortet er nur.
	if spieler.sitzt() or spieler.traegt_teil:
		sagen(Sprueche.geist().RAT[spieler.anzeige.naechstes_ziel()])
		return
	_gerufen = true
	Klang.spielen("begleiter_da")
	spieler.linke_hand.heben(true)
	auftreten(true)
	sagen(Sprueche.geist().RAT[spieler.anzeige.naechstes_ziel()])


func wegschicken() -> void:
	_gerufen = false
	spieler.linke_hand.heben(false)
	auftreten(false)


## Lässt ihn aus einem Punkt heraus erscheinen oder wieder verschwinden.
func auftreten(da: bool) -> void:
	if _auftritt:
		_auftritt.kill()
	if da and not koerper.visible:
		koerper.scale = Vector3.ONE * 0.01
		koerper.visible = true
	_auftritt = create_tween()
	_auftritt.tween_property(koerper, "scale", Vector3.ONE * (1.0 if da else 0.01), 0.35) \
			.set_trans(Tween.TRANS_BACK if da else Tween.TRANS_SINE)
	if not da:
		_auftritt.tween_callback(koerper.hide)


## Den Weg zeigt er nur, wenn er da ist und die Hände frei sind: kein Schiffsteil und kein Bauteil. Ein Werkzeug stört nicht.
func kann_weg_zeigen() -> bool:
	return ist_da() and not spieler.traegt_teil and spieler.baumeister.auswahl.is_empty()


## Zeigt eine leuchtende Spur zum Raumschiff.
func weg_zeigen() -> void:
	if spieler.sauerstoff.entfernung() < Wegweiser.ANGEKOMMEN:
		sagen(Sprueche.geist().SITUATIONEN["weg_schon_da"].pick_random())
		return
	wegweiser.zeigen()
	sagen(Sprueche.geist().SITUATIONEN["weg_zum_schiff"].pick_random())


## Sagt etwas zu einem Ereignis, falls es wichtig ist oder er lange genug still war.
func reagieren(ereignis: String) -> void:
	if not Sprueche.geist().SITUATIONEN.has(ereignis):
		return
	var pause := redepause if erlebt.has(ereignis) else kurze_pause
	if WICHTIG.has(ereignis):
		pause = 0.0
	elif WIEDERKEHREND.has(ereignis):
		pause = WIEDERKEHREND[ereignis]
	if _ruhe < pause:
		return
	if not erlebt.has(ereignis):
		erlebt.append(ereignis)
	var auswahl: Array = Sprueche.geist().SITUATIONEN[ereignis].duplicate()
	if auswahl.size() > 1:
		auswahl.erase(_letzter_spruch)
	sagen(auswahl.pick_random())


## Zeigt einen Spruch an und spricht ihn, wenn es eine Aufnahme davon gibt.
func sagen(spruch: String) -> void:
	_letzter_spruch = spruch
	_ruhe = 0.0
	text.text = "%s: %s" % [Sprueche.ueber_geist(Kleidung.wahl.person, "name"), spruch]
	sprechblase.visible = true
	# Längere Texte bleiben länger stehen.
	ausblenden.start(maxf(2.5 + spruch.length() * 0.06, Klang.geist_sagt(spruch) + 0.8))


func _schweben() -> void:
	var hand := spieler.linke_hand
	var platz := hand.global_position + hand.global_basis.y * (LinkeHand.SCHWEBEHOEHE + sin(gemeinsame_zeit * 2.0) * 0.012)
	var kamera := spieler.kamera.global_transform
	# Er schaut in die Kamera und bleibt im Bild aufrecht, egal wohin man blickt.
	var blick := Basis.looking_at(kamera.origin - platz, kamera.basis.y)
	global_transform = Transform3D(blick.scaled(Vector3.ONE * GROESSE_AUF_DER_HAND), platz)


## Rennt der Spieler los, endet die Wegweisung, und die Hand geht herunter. Beim Gehen bleibt die Spur,
## sonst könnte man ihr nicht folgen.
func _auf_sprint_achten() -> void:
	if spieler.rennt and not _rannte:
		wegweiser.ausblenden()
		if ist_da():
			wegschicken()
	_rannte = spieler.rennt


## Wer im Raumschiff sitzt, ist nicht weit weg davon, egal wo es fliegt.
func _auf_ferne_achten() -> void:
	if spieler.sitz == null and spieler.sauerstoff.entfernung() > 45.0 and not erlebt.has("weit_draussen"):
		reagieren("weit_draussen")


func _auf_hoehlen_achten() -> void:
	if spieler.hoehlen and spieler.hoehlen.drinnen > 0.5 and not erlebt.has("erste_hoehle"):
		reagieren("erste_hoehle")


func _auf_stillstand_achten(delta: float) -> void:
	_stillstand = 0.0 if spieler.velocity.length() > 0.5 or spieler.sitzt() else _stillstand + delta
	if _stillstand > geduld:
		_stillstand = 0.0
		reagieren("herumstehen")


func _auf_erste_funde_achten() -> void:
	for art: String in Planeten.rohstoffe():
		var fund: String = Rohstoffe.LISTE[art].erster_fund
		if spieler.inventar.rucksack.anzahl(art) > 0 and not erlebt.has(fund):
			reagieren(fund)
			return
		if spieler.inventar.rucksack.anzahl(art + Rohstoffe.UNREIN) > 0 and not erlebt.has("unrein"):
			reagieren("unrein")
			return


func _geschichte_erzaehlen() -> void:
	if erzaehlt >= Sprueche.geist().GESCHICHTE.size() or _ruhe < redepause or spieler.sauerstoff.ist_knapp():
		return
	var teil: Dictionary = Sprueche.geist().GESCHICHTE[erzaehlt]
	if gemeinsame_zeit >= teil.minute * 60.0:
		erzaehlt += 1
		sagen(teil.text)
