class_name Inventarfenster
extends Fenster
## Rucksack, Hotbar und die Verbesserungen des Spielers. Öffnet man das Lagergerät, steht statt der Verbesserungen das Lager da.
## Stapel schiebt man mit der Maus. Rechtsklick nimmt die Hälfte oder legt ein Stück ab, Umschalt und Klick
## schiebt einen Stapel auf die andere Seite. Ein Klick neben das Fenster wirft weg.

const SPALTEN := 9

## Was gerade am Mauszeiger hängt: leer oder art und anzahl.
var gehalten: Dictionary = {}
var _mit_lager: bool = false
## Das Fach, in dem die Maustaste gedrückt wurde. Lässt man woanders los, landet der Stapel dort.
var _gegriffen: Fach
var _lagerbereich := VBoxContainer.new()
var _lagergitter := GridContainer.new()
var _rucksackgitter := GridContainer.new()
var _spielerbereich := VBoxContainer.new()
var _figur := Vorschau.new(Vector2(210, 268))
var _hotbar: Hotbarleiste
## Der Platz in der Hotbar, den man zum Tauschen angeklickt hat, oder -1.
var _tauschplatz: int = -1
var _angebote: Array[Dictionary] = []
var _karten: Array[Karte] = []
var _zeiger := Fach.new(false)


func _ready() -> void:
	super()
	dunkel.gui_input.connect(_wegwerfen)
	_lagerbereich.add_child(schild("Lager", "Ueberschrift"))
	var rollen := ScrollContainer.new()
	rollen.custom_minimum_size = Vector2(0, 188)
	rollen.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rollen.add_child(_lagergitter)
	_lagerbereich.add_child(rollen)
	inhalt.add_child(_lagerbereich)
	inhalt.add_child(schild("Rucksack", "Ueberschrift"))
	inhalt.add_child(_rucksackgitter)
	for gitter: GridContainer in [_lagergitter, _rucksackgitter]:
		gitter.columns = SPALTEN
	_spieler_aufbauen()
	_zeiger.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_zeiger)


## Links die Figur mit allem, was sie anhat, rechts Hotbar und Verbesserungen.
func _spieler_aufbauen() -> void:
	_hotbar = Hotbarleiste.new(spieler)
	_hotbar.geklickt.connect(_hotbar_geklickt)
	_spielerbereich.add_child(schild("Hotbar", "Ueberschrift"))
	_spielerbereich.add_child(_hotbar)
	var reihe := HBoxContainer.new()
	reihe.add_theme_constant_override("separation", 16)
	reihe.add_child(_figur)
	var rechts_ := VBoxContainer.new()
	rechts_.add_child(schild("Dich selbst verbessern", "Ueberschrift"))
	var gitter := galerie(3, rechts_)
	for eintrag in Verbesserungen.LISTE:
		if eintrag.ort == "spieler":
			_angebote.append(eintrag)
			_karten.append(karte_anlegen(gitter, eintrag.text, spieler.verbesserungen.kaufen.bind(eintrag)))
	reihe.add_child(rechts_)
	_spielerbereich.add_child(reihe)
	inhalt.add_child(_spielerbereich)


func _input(event: InputEvent) -> void:
	if not visible and event.is_action_pressed("inventar") and darf_auf():
		get_viewport().set_input_as_handled()
		oeffnen(false)
	else:
		super(event)


func oeffnen(mit_lager: bool) -> void:
	_mit_lager = mit_lager
	_tauschplatz = -1
	titel.text = "Lager" if mit_lager else "Inventar"
	aufmachen()


func schliessen() -> void:
	# Was noch am Mauszeiger hängt, kommt zurück in den Rucksack oder ins Lager.
	if not gehalten.is_empty():
		var rest := spieler.inventar.rucksack.hineinlegen(gehalten.art, gehalten.anzahl)
		if rest > 0 and _mit_lager:
			spieler.inventar.lager.hineinlegen(gehalten.art, rest)
		gehalten = {}
	super()


func _process(_delta: float) -> void:
	_zeiger.visible = visible and not gehalten.is_empty()
	_zeiger.position = _zeiger.get_global_mouse_position() - Fach.GROESSE / 2.0


func standardinfo() -> String:
	if _mit_lager:
		return "Stapel mit der Maus hinüberschieben, oder Umschalt und Klick. Rechtsklick: Hälfte nehmen oder ein Stück legen."
	return "Hotbar: zwei Plätze anklicken tauscht sie. Klick neben das Fenster wirft weg, was am Mauszeiger hängt."


func auffrischen() -> void:
	super()
	_lagerbereich.visible = _mit_lager
	_spielerbereich.visible = not _mit_lager
	_gitter_zeichnen(_rucksackgitter, spieler.inventar.rucksack)
	_gitter_zeichnen(_lagergitter, spieler.inventar.lager)
	_zeiger.zeigen(gehalten)
	if _mit_lager:
		return
	_hotbar.markiert = _tauschplatz
	_hotbar.auffrischen()
	var stufen := spieler.verbesserungen.stufen
	_figur.zeigen("figur %s %s" % [stufen, Kleidung.merkmal()], Aussehen.figur.bind(stufen), Vector3(1.0, 0.25, -0.45))
	for i in _karten.size():
		var eintrag := _angebote[i]
		verbesserung_zeigen(_karten[i], eintrag, spieler.verbesserungen.stufe(eintrag.name),
				"" if spieler.verbesserungen.ist_frei(eintrag) else eintrag.braucht)


func _hotbar_geklickt(platz: int) -> void:
	if _tauschplatz < 0:
		_tauschplatz = platz
	else:
		spieler.hotbar.tauschen(_tauschplatz, platz)
		_tauschplatz = -1
	Klang.spielen("klick")
	auffrischen()


func _gitter_zeichnen(gitter: GridContainer, faecher: Faecher) -> void:
	while gitter.get_child_count() < faecher.inhalt.size():
		var fach := Fach.new()
		fach.gui_input.connect(_fach_geklickt.bind(fach, faecher))
		gitter.add_child(fach)
	for i in faecher.inhalt.size():
		(gitter.get_child(i) as Fach).zeigen(faecher.inhalt[i])


func _fach_geklickt(event: InputEvent, fach: Fach, faecher: Faecher) -> void:
	if not event is InputEventMouseButton:
		return
	var nummer := fach.get_index()
	if event.button_index == MOUSE_BUTTON_LEFT:
		if not event.pressed:
			_loslassen()
		elif event.shift_pressed:
			hinueber(faecher, nummer)
		else:
			_gegriffen = fach if gehalten.is_empty() else null
			links(faecher, nummer)
	elif event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		rechts(faecher, nummer)
	faecher.geaendert.emit()
	auffrischen()


## Ziehen: Lässt man die Taste über einem anderen Fach los, landet der Stapel dort.
func _loslassen() -> void:
	var unten := get_viewport().gui_get_hovered_control() as Fach
	if _gegriffen and unten and unten != _gegriffen and not gehalten.is_empty():
		var ziel := spieler.inventar.lager if unten.get_parent() == _lagergitter else spieler.inventar.rucksack
		links(ziel, unten.get_index())
		ziel.geaendert.emit()
	_gegriffen = null


## Linksklick: Stapel nehmen, ablegen, zusammenlegen oder tauschen.
func links(faecher: Faecher, nummer: int) -> void:
	var fach := faecher.inhalt[nummer]
	if not gehalten.is_empty() and not fach.is_empty() and fach.art == gehalten.art:
		var dazu := mini(gehalten.anzahl, Faecher.STAPEL - fach.anzahl)
		fach.anzahl += dazu
		_vom_zeiger_nehmen(dazu)
		return
	faecher.inhalt[nummer] = gehalten
	gehalten = fach


## Rechtsklick: die Hälfte nehmen oder ein Stück ablegen.
func rechts(faecher: Faecher, nummer: int) -> void:
	var fach := faecher.inhalt[nummer]
	if gehalten.is_empty():
		if fach.is_empty():
			return
		var haelfte := ceili(fach.anzahl / 2.0)
		gehalten = {"art": fach.art, "anzahl": haelfte}
		fach.anzahl -= haelfte
		if fach.anzahl == 0:
			faecher.inhalt[nummer] = {}
	elif fach.is_empty():
		faecher.inhalt[nummer] = {"art": gehalten.art, "anzahl": 1}
		_vom_zeiger_nehmen(1)
	elif fach.art == gehalten.art and fach.anzahl < Faecher.STAPEL:
		fach.anzahl += 1
		_vom_zeiger_nehmen(1)


## Umschalt und Klick: den Stapel auf die andere Seite schieben.
func hinueber(faecher: Faecher, nummer: int) -> void:
	var fach := faecher.inhalt[nummer]
	if fach.is_empty() or not _mit_lager:
		return
	var inventar := spieler.inventar
	var andere := inventar.lager if faecher == inventar.rucksack else inventar.rucksack
	var rest := andere.hineinlegen(fach.art, fach.anzahl)
	faecher.inhalt[nummer] = {} if rest == 0 else {"art": fach.art, "anzahl": rest}


func _vom_zeiger_nehmen(menge: int) -> void:
	gehalten.anzahl -= menge
	if gehalten.anzahl <= 0:
		gehalten = {}


func _wegwerfen(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not gehalten.is_empty():
		gehalten = {}
		Klang.spielen("abreissen")
		auffrischen()
