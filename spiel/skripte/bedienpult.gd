class_name Bedienpult
extends Node3D
## Das Pult vor dem Pilotensitz: drei Bildschirme, vier farbige Knöpfe, und links und rechts ein paar Schalter.
## Was die Knöpfe tun und wann sie frei sind, entscheidet cockpit.gd. Die Schalter sind Beiwerk, ohne sie fliegt man genauso.

## So hell sind die Bildschirme bei jeder Stufe des Reglers.
const HELLIGKEIT: Array[float] = [0.45, 0.72, 1.0]

## Das Cockpit auf dem Planeten. Im Titelbild und im Intro gibt es keins, dort ist das Pult nur Dekoration.
var steuer: Cockpit

@onready var anzeige: Cockpitanzeige = $Bildschirm/Anzeige
@onready var starten: Cockpitknopf = $Knoepfe/Starten
@onready var abheben: Cockpitknopf = $Knoepfe/Abheben
@onready var rundflug: Cockpitknopf = $Knoepfe/Rundflug
@onready var orbit: Cockpitknopf = $Knoepfe/Orbit
@onready var karte: Frontschirm = $Kartenbild/Karte
@onready var systeme: Frontschirm = $Systembild/Systeme
@onready var kabinenlicht: Cockpitschalter = $Ablage/Kabinenlicht
@onready var scheinwerfer: Cockpitschalter = $Ablage/Scheinwerfer
@onready var helligkeit: Cockpitschalter = $Ablage/Helligkeit
@onready var schub: Cockpitschalter = $Ablage/Schub


func _ready() -> void:
	for bild: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Das Bild aus dem Bildschirm kommt als Textur auf die Scheibe.
	_bild_geben($Scheibe, $Bildschirm)
	_bild_geben($Kartenscheibe, $Kartenbild)
	_bild_geben($Systemscheibe, $Systembild)
	helligkeit.gestellt.connect(schirme_stellen)
	starten.stellen("Start", Cockpitknopf.Licht.AUS, "")
	abheben.stellen("Abheben", Cockpitknopf.Licht.AUS, "")
	rundflug.stellen("Rundflug", Cockpitknopf.Licht.AUS, "")
	orbit.stellen("Orbit", Cockpitknopf.Licht.AUS, "")


func _bild_geben(scheibe: MeshInstance3D, bild: SubViewport) -> void:
	(scheibe.material_override as StandardMaterial3D).albedo_texture = bild.get_texture()


## Der Drehregler macht alle Bildschirme der Brücke heller oder dunkler.
func schirme_stellen(stufe: int) -> void:
	var hell := HELLIGKEIT[stufe]
	for scheibe: MeshInstance3D in [$Scheibe, $Kartenscheibe, $Systemscheibe]:
		(scheibe.material_override as StandardMaterial3D).albedo_color = Color(hell, hell, hell)
	if steuer:
		steuer.raumschiff.raum.lichter.schirme_der_bruecke = hell


## Alles, was man vom Sitz aus bedienen kann.
func teile() -> Array[Node]:
	return $Knoepfe.get_children() + $Ablage.get_children().filter(func(teil: Node) -> bool: return teil is Cockpitteil)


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
