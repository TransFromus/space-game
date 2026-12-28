class_name Cockpitanzeige
extends ColorRect
## Der Bildschirm auf dem Bedienpult. Links steht, was gerade passiert, rechts stehen vier Messwerte.
## Er zeichnet sich nur neu, wenn sich etwas geändert hat. So kostet er fast keine Rechenzeit.

enum Art { RUHE, NORMAL, WARNUNG }

var _stand: Array = []

@onready var titel: Label = $Titel
@onready var zeile: Label = $Zeile
@onready var werte: Control = $Werte


## haupt und duesen sind Leistungen von 0 bis 1, hoehe und grenze Meter. Unter 0 heißt: nichts anzeigen.
func zeigen(ueberschrift: String, text: String, art: Art, haupt: float, duesen: float, hoehe: float, grenze: float) -> void:
	var neu: Array = [ueberschrift, text, art, roundi(haupt * 100.0), roundi(duesen * 100.0), roundi(hoehe), roundi(grenze)]
	if neu == _stand:
		return
	_stand = neu
	titel.text = ueberschrift
	zeile.text = text
	color = Farben.SIGNAL if art == Art.WARNUNG else Farben.TINTE
	modulate = Color(1, 1, 1, 0.55) if art == Art.RUHE else Color.WHITE
	_balken("Haupttriebwerk", haupt)
	_balken("Steuerduesen", duesen)
	$Werte/Hoehe/Zahl.text = "%d m" % roundi(hoehe) if hoehe >= 0.0 else "–"
	$Werte/Grenze/Zahl.text = "%d m" % roundi(grenze) if grenze >= 0.0 else "–"
	(get_viewport() as SubViewport).render_target_update_mode = SubViewport.UPDATE_ONCE


func _balken(name_: String, anteil: float) -> void:
	(werte.get_node(name_ + "/Leiste") as ProgressBar).value = anteil * 100.0
