class_name Bedienpult
extends Node3D
## Das Pult vor dem Pilotensitz: oben ein Bildschirm, darunter vier Knöpfe.
## Was die Knöpfe tun und wann sie frei sind, entscheidet cockpit.gd.

## Das Cockpit auf dem Planeten. Im Titelbild und im Intro gibt es keins, dort ist das Pult nur Dekoration.
var steuer: Cockpit

@onready var anzeige: Cockpitanzeige = $Bildschirm/Anzeige
@onready var starten: Cockpitknopf = $Knoepfe/Starten
@onready var abheben: Cockpitknopf = $Knoepfe/Abheben
@onready var rundflug: Cockpitknopf = $Knoepfe/Rundflug
@onready var orbit: Cockpitknopf = $Knoepfe/Orbit


func _ready() -> void:
	for bild: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Das Bild aus dem Bildschirm kommt als Textur auf die Scheibe.
	($Scheibe.material_override as StandardMaterial3D).albedo_texture = $Bildschirm.get_texture()
	starten.stellen("Triebwerke\nstarten", Cockpitknopf.Licht.AUS, "")
	abheben.stellen("Abheben", Cockpitknopf.Licht.AUS, "")
	rundflug.stellen("Rundflug", Cockpitknopf.Licht.AUS, "")
	orbit.stellen("In den\nOrbit", Cockpitknopf.Licht.AUS, "")


func knopf_hinweis(knopf: Cockpitknopf) -> String:
	if steuer == null:
		return ""
	if not steuer.besetzt():
		return "Setz dich erst in den Pilotensitz"
	return knopf.sperre if knopf.aufgabe.is_empty() else "{abbauen} oder {benutzen}: " + knopf.aufgabe


## Ein gesperrter Knopf lässt sich drücken, aber es passiert nichts.
func druecken(knopf: Cockpitknopf) -> void:
	if steuer == null or not steuer.besetzt():
		return
	knopf.eindruecken()
	if knopf.aufgabe.is_empty():
		Klang.spielen("klick", 0.7)
		return
	Klang.spielen("klick")
	steuer.gedrueckt(knopf)
