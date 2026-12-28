class_name Verdichterfenster
extends Fenster
## Das Fenster des Kohleverdichters. Hier füllt man Kohle ein, sieht, wie weit er ist, nimmt die fertigen Stücke heraus
## und baut ihn aus.

## So viel Kohle füllt der erste Knopf auf einmal ein.
const PORTION := 10

var verdichter: Kohleverdichter
var _lage := schild("")
var _fortschritt := ProgressBar.new()
var _kohle := schild("")
var _fertig := schild("")
var _portion: Button
var _alles: Button
var _entnehmen: Button
var _ausbau: Dictionary = Verbesserungen.finden("Stärkere Presse")
var _karte: Karte


func _ready() -> void:
	super()
	titel.text = "Kohleverdichter"
	inhalt.add_child(_lage)
	_fortschritt.show_percentage = false
	_fortschritt.max_value = 1.0
	_fortschritt.step = 0.0
	_fortschritt.custom_minimum_size = Vector2(620, 20)
	inhalt.add_child(_fortschritt)
	var hinein := _zeile(Kohleverdichter.ROHSTOFF, _kohle)
	_portion = knopf(hinein, func() -> void: verdichter.einfuellen(PORTION))
	_alles = knopf(hinein, func() -> void: verdichter.einfuellen(Kohleverdichter.FASSUNG))
	var heraus := _zeile(Kohleverdichter.ERZEUGNIS, _fertig)
	_entnehmen = knopf(heraus, func() -> void: verdichter.entnehmen())
	inhalt.add_child(schild("Kohleverdichter verbessern", "Ueberschrift"))
	_karte = karte_anlegen(galerie(1), _ausbau.text, func() -> void: spieler.verbesserungen.kaufen(_ausbau))


## Eine Zeile mit Bild, Name und Menge. Die Knöpfe kommen rechts daneben.
func _zeile(art: String, menge: Label) -> HBoxContainer:
	var zeile := HBoxContainer.new()
	zeile.add_theme_constant_override("separation", 12)
	zeile.add_child(Karte.icon(art, 34))
	var name_ := schild(art)
	name_.custom_minimum_size.x = 170
	zeile.add_child(name_)
	menge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	zeile.add_child(menge)
	inhalt.add_child(zeile)
	return zeile


func zeigen(neuer: Kohleverdichter) -> void:
	verdichter = neuer
	aufmachen()


func standardinfo() -> String:
	return "Aus 1 Kohle wird 1 verdichtete Kohle. Sie brennt im Generator doppelt so lange."


func auffrischen() -> void:
	super()
	_lage.text = verdichter.lage()
	_fortschritt.value = verdichter.fortschritt
	_kohle.text = "%d von %d" % [verdichter.kohle, Kohleverdichter.FASSUNG]
	_fertig.text = "%d fertig" % verdichter.fertig
	var passt := verdichter.passt()
	_portion.text = "%d einfüllen" % mini(PORTION, maxi(passt, 1))
	_portion.disabled = passt < 1
	_alles.text = "Alles einfüllen (%d)" % passt
	_alles.disabled = passt <= PORTION
	_entnehmen.text = "Herausnehmen"
	_entnehmen.disabled = verdichter.fertig == 0
	verbesserung_zeigen(_karte, _ausbau, spieler.verbesserungen.stufe(_ausbau.name))
