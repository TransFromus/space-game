extends StaticBody3D
## Der Kleiderschrank im Raumschiff. Geht er auf, öffnet sich der Charakter-Editor (kleiderschrankfenster.gd).
## Der Anzug und der Helm im Schrank sehen so aus, wie man sie ausgesucht hat.

## Dieselbe Zahl steht in werkzeuge/schiff.py (SCHRANK_OFFEN, in Grad), dort für das Licht auf den offenen Türen.
const OEFFNUNG := deg_to_rad(92.0)
const HELM_ORT := Vector3(-0.25, 0.3675, -0.33)
const HELM_GROESSE := 0.85

var offen: bool = false
## Beide gibt es erst, wenn der Schrank zum ersten Mal aufgeht.
var fenster: Kleiderschrankfenster
var _helm: MeshInstance3D

@onready var lichter: Raumlicht = $"../Raumlicht"


func _ready() -> void:
	lichter.verteilt.connect(_beleuchten)
	Raumlicht.fest_legen($Anzug, false)


## Anzug und Helm bekommen das Licht, das im offenen Schrank ankommt.
func _beleuchten() -> void:
	Raumlicht.licht_geben($Anzug, lichter.gitter.im_schrank(0, lichter))
	if _helm:
		Raumlicht.licht_geben(_helm, lichter.gitter.im_schrank(1, lichter))


func hinweis_text(_figur: Node3D) -> String:
	return "" if offen else "{benutzen}: Kleiderschrank öffnen und Aussehen ändern"


func benutzen(figur: Node3D) -> void:
	if offen:
		return
	if fenster == null:
		_einrichten()
	# Das Spiel läuft weiter, aber wer sich umzieht, bleibt stehen.
	figur.beschaeftigt = true
	await _tueren(true)
	fenster.traeger = figur
	if fenster.darf_auf():
		fenster.aufmachen()
	else:
		figur.beschaeftigt = false
		_tueren(false)


func _einrichten() -> void:
	fenster = Kleiderschrankfenster.new()
	fenster.geschlossen.connect(_tueren.bind(false))
	add_child(fenster)
	_helm = MeshInstance3D.new()
	_helm.position = HELM_ORT
	_helm.scale = Vector3.ONE * HELM_GROESSE
	_helm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_helm)
	Raumlicht.fest_legen(_helm, false)
	Kleidung.geaendert.connect(_helm_zeigen)
	_helm_zeigen()
	_beleuchten()


func _helm_zeigen() -> void:
	_helm.mesh = Modelle.netz(Kleidung.helmmodell())


func _tueren(auf: bool) -> void:
	offen = auf
	Klang.spielen("tuer_auf" if auf else "tuer_zu", 1.2)
	var ablauf := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	ablauf.tween_property($TuerLinks, "rotation:y", OEFFNUNG if auf else 0.0, 0.5)
	ablauf.tween_property($TuerRechts, "rotation:y", -OEFFNUNG if auf else 0.0, 0.5)
	await ablauf.finished
