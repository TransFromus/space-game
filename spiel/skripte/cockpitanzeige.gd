class_name Cockpitanzeige
extends ColorRect
## Der mittlere Bildschirm auf dem Bedienpult. Links steht, was gerade passiert, rechts stehen drei Messwerte.
## Unten steht über jedem Knopf, was er tut. Wie weit es bis zur Grenze ist, zeigt der Monitor links daneben (frontschirm.gd).
## Er zeichnet sich nur neu, wenn sich etwas geändert hat. So kostet er fast keine Rechenzeit.

enum Art { RUHE, NORMAL, WARNUNG }

var _stand: Array = []

@onready var titel: Label = $Titel
@onready var zeile: Label = $Zeile
@onready var werte: Control = $Werte


## haupt und duesen sind Leistungen von 0 bis 1, hoehe Meter. Unter 0 heißt: nichts anzeigen.
func zeigen(ueberschrift: String, text: String, art: Art, haupt: float, duesen: float, hoehe: float) -> void:
	var neu: Array = [ueberschrift, text, art, roundi(haupt * 100.0), roundi(duesen * 100.0), roundi(hoehe)]
	if neu == _stand:
		return
	_stand = neu
	titel.text = ueberschrift
	zeile.text = text
	color = Farben.SIGNAL if art == Art.WARNUNG else Farben.TINTE
	titel.modulate.a = 0.6 if art == Art.RUHE else 1.0
	zeile.modulate.a = titel.modulate.a
	werte.modulate.a = titel.modulate.a
	_balken("Haupttriebwerk", haupt)
	_balken("Steuerduesen", duesen)
	$Werte/Hoehe/Zahl.text = "%d m" % roundi(hoehe) if hoehe >= 0.0 else "–"
	_neu()


## Der Name eines Knopfs steht genau über ihm, mit einem Strich in seiner Farbe.
func beschriften(knopf: Cockpitknopf, licht: Cockpitknopf.Licht) -> void:
	var feld: Label = $Knopfnamen.get_node(NodePath(knopf.name))
	var deckung := 0.5 if licht == Cockpitknopf.Licht.AUS else 1.0
	if feld.text == knopf.aufschrift and feld.modulate.a == deckung:
		return
	feld.text = knopf.aufschrift
	feld.modulate.a = deckung
	(feld.get_node("Farbe") as ColorRect).color = knopf.farbe
	_neu()


func _neu() -> void:
	(get_viewport() as SubViewport).render_target_update_mode = SubViewport.UPDATE_ONCE


func _balken(name_: String, anteil: float) -> void:
	(werte.get_node(name_ + "/Leiste") as ProgressBar).value = anteil * 100.0
