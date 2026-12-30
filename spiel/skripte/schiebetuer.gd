extends Griff
## Die Tür der Toilette. Man öffnet und schließt sie mit E, am Blatt, am Rahmen oder am Taster daneben.
##
## Früher ging sie von selbst auf, sobald jemand näher als 1,70 Meter war. Der Gang davor ist nur zwei Meter breit, deshalb war
## man dauernd in Reichweite. Und weil dieselbe Entfernung für Auf und Zu galt, klappte sie an der Grenze ständig hin und her.

## So weit fährt sie zur Seite, und so viele Sekunden dauert das.
@export var weg: float = 0.88
const DAUER := 0.5
## Der Rahmen für den Blick, zuerst im Gang, dann im Bad. Neben der Tür sitzt auf jeder Seite ein Lichtschalter. Dort ist der
## Rahmen schmaler, damit er den Schalter nicht verdeckt.
const RAHMEN: Array[AABB] = [
	AABB(Vector3(0.0, 0.0, 0.44), Vector3(0.075, 2.15, 0.055)), AABB(Vector3(0.0, 0.0, -0.58), Vector3(0.075, 2.15, 0.14)),
	AABB(Vector3(-0.075, 0.0, 0.44), Vector3(0.075, 2.15, 0.14)), AABB(Vector3(-0.075, 0.0, -0.495), Vector3(0.075, 2.15, 0.055)),
]
## Die Taster im Gang und im Bad: Ort im Schiff und wohin sie schauen.
const TASTER: Array[Array] = [[Vector3(-0.922, 1.25, -8.02), -90.0], [Vector3(-1.078, 1.25, -6.765), 90.0]]

## Diese Figur wird nicht eingeklemmt.
var figur: Node3D
var offen: bool = false

var _anteil: float = 0.0

@onready var lichter: Raumlicht = $"../Raumlicht"
@onready var _zu: Vector3 = position


func _ready() -> void:
	hinweis = func() -> String: return "{benutzen}: Tür %s" % ("schließen" if offen else "öffnen")
	aktion = umschalten
	# Rahmen und Taster bleiben stehen, wenn das Blatt zur Seite fährt.
	var rahmen_ := Griff.aus_kaesten(RAHMEN, hinweis, aktion)
	rahmen_.position = _zu
	get_parent().add_child.call_deferred(rahmen_)
	for eintrag in TASTER:
		var taster := Tuertaster.new(hinweis, aktion)
		taster.an_die_wand(eintrag[0], eintrag[1])
		get_parent().add_child.call_deferred(taster)
		lichter.fest_beleuchten.call_deferred(taster, taster.position + taster.basis.y * 0.15)


func umschalten() -> void:
	offen = not offen
	Klang.spielen("tuer_auf" if offen else "tuer_zu", 1.1)


## Wer in der Tür steht, wird nicht eingeklemmt: Dann wartet sie.
func _frei() -> bool:
	if figur == null:
		return true
	# Auf dem Planeten liegt das Schiff schief. Deshalb zählt, wo die Figur vom Schiff aus gesehen ist.
	var ort: Vector3 = get_parent().to_local(figur.global_position) - _zu
	return absf(ort.x) > 0.42 or absf(ort.z) > 0.8


func _physics_process(delta: float) -> void:
	var ziel := 1.0 if offen else 0.0
	if _anteil == ziel or not (offen or _frei()):
		return
	_anteil = move_toward(_anteil, ziel, delta / DAUER)
	position = _zu + Vector3(0, 0, weg * smoothstep(0.0, 1.0, _anteil))
	lichter.bad_offen = _anteil
