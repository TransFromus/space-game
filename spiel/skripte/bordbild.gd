class_name Bordbild
extends Control
## Ein Bild auf einem Bildschirm der Brücke. Die meisten Bildschirme zeigen, was man mit den Tasten daneben auswählt.
## Neu gemalt wird nur, wenn sich eine Zahl geändert hat, die man darauf sieht. Das prüft bedienpult.gd zehnmal in der Sekunde.
##
## Geht das Cockpit an (cockpitstrom.gd), blitzt jeder Bildschirm auf, prüft sich selbst, und dann laufen seine Anzeigen hoch:
## Balken schlagen einmal ganz aus, Felder und Räume leuchten nacheinander auf, die Karte wächst aus der Mitte.
##
## Alle Maße sind Anteile der Höhe. So sieht ein Bild auf jedem Bildschirm gleich aus.

## Die ersten sechs kann man wählen. MELDUNG und TASTEN stehen fest auf dem Pult, der KARTENTISCH ist rund.
enum Seite { TRIEBWERK, SCHIFF, SYSTEME, KARTE, LUFT, LAGE, MELDUNG, TASTEN, KARTENTISCH }

## So heißen die wählbaren Bilder in der Bildmitte, und so farbig sind ihre Tasten.
const NAMEN: Array[String] = ["Triebwerke", "Räume", "Systeme", "Karte", "Luft", "Fluglage"]
const TASTENFARBEN: Array[Color] = [Farben.SIGNAL, Farben.PAPIER, Farben.MOOS, Farben.LUFT, Farben.TINTE_RAND, Farben.SIGNAL_SCHRIFT]
## So heißen die anderen, wenn sie sich beim Einschalten prüfen. Der Kartentisch zeigt dabei nur einen Ring.
const FESTE_NAMEN: Dictionary[Seite, String] = {Seite.MELDUNG: "Bordcomputer", Seite.TASTEN: "Steuerung"}
## Bis zu diesen Anteilen von lauf dauern der Blitz und die Prüfung. Danach laufen die Anzeigen hoch.
const BLITZ := 0.14
const PRUEFUNG := 0.5
## In so vielen Stücken füllt sich der Balken bei der Prüfung.
const STUECKE := 14
const RAND := 0.08
## So hoch ist unten der Streifen mit den Namen der großen Tasten.
const STREIFEN := 0.3
## Der Grundriss: jeder Raum als Rechteck, x und z in Metern wie im Schiff (raumlicht.gd).
const RAEUME: Dictionary[Raumlicht.Kreis, Rect2] = {
	Raumlicht.Kreis.SCHLEUSE: Rect2(-1.55, 2.5, 3.1, 2.2),
	Raumlicht.Kreis.LAGER: Rect2(-3.2, -2.4, 6.4, 4.9),
	Raumlicht.Kreis.WOHNEN: Rect2(-3.2, -6.6, 6.4, 4.2),
	Raumlicht.Kreis.GANG: Rect2(-1.0, -10.6, 2.0, 4.0),
	Raumlicht.Kreis.BAD: Rect2(-3.2, -8.25, 2.2, 1.65),
	Raumlicht.Kreis.KABINE_LINKS: Rect2(-3.2, -10.6, 2.2, 2.35),
	Raumlicht.Kreis.UMKLEIDE: Rect2(1.0, -8.25, 2.2, 1.65),
	Raumlicht.Kreis.KABINE_RECHTS: Rect2(1.0, -10.6, 2.2, 2.35),
	Raumlicht.Kreis.BRUECKE: Rect2(-2.5, -14.4, 5.0, 3.8),
}

var seite: Seite
var pult: Bedienpult
## Wie weit der Bildschirm hochgefahren ist: 0 ist aus, 1 ist fertig.
var lauf: float = 1.0

var _stand: Array = []


func _init(pult_: Bedienpult, seite_: Seite) -> void:
	pult = pult_
	seite = seite_


## Hat sich etwas geändert, das man auf diesem Bild sieht? Dann muss es neu gemalt werden.
func veraltet() -> bool:
	var neu := _werte()
	if neu == _stand:
		return false
	_stand = neu
	return true


## Alle Zahlen und Texte, die gerade auf dem Bild stehen, so genau, wie man sie lesen kann.
func _werte() -> Array:
	if lauf < 1.0:
		return [seite, lauf]
	var w := pult.werte
	match seite:
		Seite.TRIEBWERK: return [seite, roundi(w.haupt * 50.0), roundi(w.duesen * 50.0), roundi(w.hoehe), roundi(w.tempo)]
		Seite.SCHIFF:
			var lichter := pult.raum.lichter
			var an := RAEUME.keys().map(func(nummer: Raumlicht.Kreis) -> bool: return lichter.ist_an(nummer))
			return [seite, an, lichter.innen_offen > 0.0, lichter.aussen_offen > 0.0, lichter.bad_offen > 0.0, _wo_man_steht().snappedf(0.1)]
		Seite.SYSTEME: return [seite, w.systeme]
		Seite.TASTEN: return [seite, w.systeme, _tastenstand([pult.grenze, pult.orbit])]
		Seite.MELDUNG: return [seite, w.titel, w.text, w.warnung, _tastenstand([pult.starten, pult.abheben])]
		Seite.KARTE, Seite.KARTENTISCH:
			var kueste := w.zone.kueste().size() if w.zone else 0
			var planeten := w.planeten.map(func(p: Array) -> Vector2: return (p[1] / 20.0).round())
			return [seite, w.ort.round(), roundi(rad_to_deg(w.lage.y)), roundi(w.rest), w.warnung, kueste, planeten]
		Seite.LUFT: return [seite, roundi(pult.raum.schleuse.druck * 50.0), roundi(w.anzug * 50.0)]
		Seite.LAGE: return [seite, (w.lage * 90.0).round()]
	return [seite]


func _draw() -> void:
	if lauf <= 0.0:
		_glas()
		return
	draw_rect(Rect2(Vector2.ZERO, size), Farben.TINTE_TIEF)
	if lauf < BLITZ:
		_blitz(lauf / BLITZ)
		return
	if lauf < PRUEFUNG:
		_pruefen((lauf - BLITZ) / (PRUEFUNG - BLITZ))
		return
	match seite:
		Seite.TRIEBWERK: _triebwerk()
		Seite.SCHIFF: _schiff()
		Seite.SYSTEME: _systeme(1.0)
		Seite.KARTE: _karte()
		Seite.LUFT: _luft()
		Seite.LAGE: _lage()
		Seite.MELDUNG: _meldung()
		Seite.TASTEN:
			_systeme(1.0 - STREIFEN)
			_tastennamen([pult.grenze, pult.orbit])
		Seite.KARTENTISCH: _kartentisch()


# Einschalten

## Der Bildschirm ist aus: dunkles Glas, auf dem sich schräg das Fenster spiegelt.
func _glas() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Farben.TINTE_TIEF.darkened(0.5))
	for streifen: Vector2 in [Vector2(0.18, 0.2), Vector2(0.46, 0.07)]:
		var links := streifen.x * size.x
		var breit := streifen.y * size.x
		draw_colored_polygon(PackedVector2Array([Vector2(links + size.y * 0.4, 0.0), Vector2(links + breit + size.y * 0.4, 0.0),
				Vector2(links + breit, size.y), Vector2(links, size.y)]), Farben.TINTE_TIEF.darkened(0.36))


## Ein heller Strich läuft auseinander und wird dann so hoch wie das ganze Bild.
func _blitz(anteil: float) -> void:
	var breit := smoothstep(0.0, 0.5, anteil) * size.x
	var hoch := maxf(smoothstep(0.45, 1.0, anteil), 0.03) * size.y
	draw_rect(Rect2((size - Vector2(breit, hoch)) / 2.0, Vector2(breit, hoch)), Farben.PAPIER.lerp(Farben.LUFT, smoothstep(0.5, 1.0, anteil)))


## Der Bildschirm prüft sich: sein Name, ein Balken aus Stücken und die Prozentzahl. Der Kartentisch zeigt einen Ring.
func _pruefen(anteil: float) -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(Farben.LUFT, 0.35 * (1.0 - smoothstep(0.0, 0.3, anteil))))
	if seite == Seite.KARTENTISCH:
		var halb := size.x / 2.0
		draw_arc(size / 2.0, halb * 0.6, -PI / 2.0, -PI / 2.0 + TAU * anteil, 48, Farben.LUFT, halb * 0.12)
		draw_line(size / 2.0, size / 2.0 + Vector2.from_angle(-PI / 2.0 + TAU * anteil) * halb * 0.92, Farben.PAPIER, halb * 0.03)
		return
	_schreiben(FESTE_NAMEN.get(seite, NAMEN[mini(seite, NAMEN.size() - 1)]), Vector2(RAND, 0.4), 0.2, Farben.PAPIER)
	_schreiben("Selbsttest", Vector2(RAND, 0.88), 0.12, Farben.TINTE_RAND.lerp(Farben.PAPIER, 0.4))
	_schreiben("%d %%" % roundi(anteil * 100.0), Vector2(RAND, 0.88), 0.12, Farben.PAPIER, 0.0, HORIZONTAL_ALIGNMENT_RIGHT)
	var breit := (_breit() - 2.0 * RAND) / STUECKE
	for i in STUECKE:
		var voll := anteil * STUECKE > i
		draw_rect(Rect2(Vector2(RAND + i * breit, 0.54) * size.y, Vector2(breit * 0.78, 0.15) * size.y), Farben.LUFT if voll else Farben.TINTE)


## Wie weit die Anzeigen schon hochgelaufen sind, von 0 bis 1.
func _hoch() -> float:
	return clampf((lauf - PRUEFUNG) / (1.0 - PRUEFUNG), 0.0, 1.0)


## Beim Hochlaufen schlägt ein Zeiger oder Balken einmal ganz aus und geht dann auf seinen Wert.
func _ausschlag(wert: float) -> float:
	var hoch := _hoch()
	return smoothstep(0.0, 0.5, hoch) if hoch < 0.5 else lerpf(1.0, wert, smoothstep(0.5, 1.0, hoch))


## Von vielen Teilen geht eins nach dem anderen an. Ist dieses hier schon dran?
func _ist_dran(i: int, viele: int) -> bool:
	return _hoch() * viele >= i + 0.5 or lauf >= 1.0


# Werkzeug zum Malen

## Schreibt eine Zeile. ort ist links unten an der Schrift, breite 0 heißt: bis zum Rand. Passt sie nicht, wird sie kleiner.
func _schreiben(zeile: String, ort: Vector2, gross: float, farbe: Color, breite: float = 0.0, seitlich := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var schrift := get_theme_default_font()
	var platz := breite * size.y if breite > 0.0 else size.x - (ort.x + RAND) * size.y
	var grad := roundi(gross * size.y)
	while grad > 4 and schrift.get_string_size(zeile, HORIZONTAL_ALIGNMENT_LEFT, -1, grad).x > platz:
		grad -= 1
	draw_string(schrift, ort * size.y, zeile, seitlich, platz, grad, farbe)


## Ein Balken mit Namen und Prozentzahl darüber. links und breite in Anteilen der Höhe.
func _balken(name_: String, wert: float, ort: Vector2, breite: float, farbe: Color) -> void:
	var anteil := _ausschlag(wert)
	_schreiben(name_, ort, 0.14, Farben.PAPIER, breite * 0.7)
	_schreiben("%d %%" % roundi(anteil * 100.0), ort, 0.14, Farben.PAPIER, breite, HORIZONTAL_ALIGNMENT_RIGHT)
	var flaeche := Rect2(ort + Vector2(0.0, 0.05), Vector2(breite, 0.12))
	draw_rect(Rect2(flaeche.position * size.y, flaeche.size * size.y), Farben.TINTE)
	draw_rect(Rect2(flaeche.position * size.y, flaeche.size * Vector2(clampf(anteil, 0.0, 1.0), 1.0) * size.y), farbe)


## Die Breite des Bilds in Anteilen der Höhe.
func _breit() -> float:
	return size.x / size.y


# Die Bilder

func _meldung() -> void:
	var w := pult.werte
	var hell := Farben.PAPIER
	if w.warnung:
		draw_rect(Rect2(Vector2.ZERO, size), Farben.SIGNAL)
		hell = Farben.TINTE_TIEF
	# Beim Hochfahren schreibt sich die Meldung Buchstabe für Buchstabe.
	_schreiben(w.titel.left(ceili(w.titel.length() * _hoch() * 2.0)), Vector2(RAND, 0.33), 0.3, hell)
	_schreiben(w.text.left(maxi(ceili(w.text.length() * (_hoch() * 2.0 - 1.0)), 0)), Vector2(RAND, 0.56), 0.15, hell)
	_tastennamen([pult.starten, pult.abheben])


## Wie zwei große Tasten gerade heißen und ob sie leuchten.
func _tastenstand(tasten: Array) -> Array:
	return tasten.map(func(taste: Tastenplatte.Taste) -> Array: return [taste.aufschrift, taste.an or taste.blinkt])


## Unten im Bild steht, wie die zwei großen Tasten daneben heißen, jede mit ihrer Farbe.
func _tastennamen(tasten: Array) -> void:
	draw_rect(Rect2(0, size.y * (1.0 - STREIFEN), size.x, size.y * STREIFEN), Farben.TINTE)
	var halb := _breit() / 2.0
	for i in tasten.size():
		var taste: Tastenplatte.Taste = tasten[i]
		var kraft := 1.0 if taste.an or taste.blinkt else 0.5
		var links := halb * i + RAND
		draw_rect(Rect2(Vector2(links, 1.0 - STREIFEN * 0.72) * size.y, Vector2.ONE * STREIFEN * 0.44 * size.y), Color(taste.farbe, kraft))
		_schreiben(taste.aufschrift, Vector2(links + STREIFEN * 0.6, 1.0 - STREIFEN * 0.32), 0.17, Color(Farben.PAPIER, kraft), halb - RAND * 2.0 - STREIFEN * 0.6)


func _triebwerk() -> void:
	var w := pult.werte
	var halb := _breit() * 0.56
	_balken("Haupttriebwerk", w.haupt, Vector2(RAND, 0.27), halb - RAND, Farben.SIGNAL)
	_balken("Steuerdüsen", w.duesen, Vector2(RAND, 0.7), halb - RAND, Farben.LUFT)
	var tempo := w.tempo if lauf >= 1.0 else _ausschlag(w.tempo / 100.0) * 100.0
	for eintrag: Array in [["Höhe", "%d m" % roundi(w.hoehe) if w.hoehe >= 0.0 else "–", 0.0], ["Tempo", "%d m/s" % roundi(tempo), 0.44]]:
		_schreiben(eintrag[0], Vector2(halb + RAND, eintrag[2] + 0.2), 0.12, Farben.TINTE_RAND.lerp(Farben.PAPIER, 0.4))
		_schreiben(eintrag[1], Vector2(halb + RAND, eintrag[2] + 0.42), 0.23, Farben.PAPIER)


## Der Grundriss mit der Nase nach rechts. Hell ist, wo Licht brennt. Der Punkt ist man selbst.
func _schiff() -> void:
	var masstab := minf(size.x * 0.94 / 19.1, size.y * 0.86 / 6.4)
	draw_set_transform(size / 2.0, 0.0, Vector2.ONE * masstab)
	for nummer in RAEUME:
		if not _ist_dran(RAEUME.keys().find(nummer), RAEUME.size()):
			continue
		var raum := RAEUME[nummer]
		# z zeigt im Schiff nach hinten, im Bild nach links. Die Mitte des Schiffs liegt bei z = -4,85.
		var flaeche := Rect2(-raum.end.y - 4.85, raum.position.x, raum.size.y, raum.size.x).grow(-0.09)
		draw_rect(flaeche, Farben.SIGNAL_SCHRIFT if pult.raum.lichter.ist_an(nummer) else Farben.TINTE)
	var lichter := pult.raum.lichter
	for tuer: Array in [[Vector2(-2.5, 0.0), Vector2(0.16, 1.2), lichter.innen_offen], [Vector2(-4.7, 0.0), Vector2(0.16, 1.2), lichter.aussen_offen],
			[Vector2(7.4, -1.0), Vector2(0.95, 0.16), lichter.bad_offen]]:
		var groesse: Vector2 = tuer[1]
		draw_rect(Rect2(tuer[0] - Vector2(4.85, 0.0) - groesse / 2.0, groesse), Farben.SIGNAL if tuer[2] > 0.0 else Farben.MOOS)
	var ich := _wo_man_steht()
	if ich != Vector3.INF and lauf >= 1.0:
		var stelle := Vector2(-ich.z - 4.85, ich.x)
		draw_circle(stelle, 0.42, Farben.TINTE_TIEF)
		draw_circle(stelle, 0.28, Farben.LUFT)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Wo die Figur im Schiff steht. Ist sie draußen, kommt INF heraus.
func _wo_man_steht() -> Vector3:
	var figur := pult.raum.figur
	return pult.raum.to_local(figur.global_position) if figur and pult.raum.ist_drinnen(figur.global_position) else Vector3.INF


## Sechs Felder wie Warnlampen: Die Farbe sagt, ob alles gut ist. hoch ist der Teil des Bilds, den sie füllen.
func _systeme(hoch: float) -> void:
	var feld := Vector2(_breit() / 3.0, hoch / 2.0)
	for i in pult.werte.systeme.size():
		var eintrag: Array = pult.werte.systeme[i]
		var ecke := Vector2(i % 3, floorf(i / 3.0)) * feld
		if not _ist_dran(i, 6):
			draw_rect(Rect2(ecke * size.y, feld * size.y).grow(-0.018 * size.y), Farben.TINTE.darkened(0.25))
			continue
		draw_rect(Rect2(ecke * size.y, feld * size.y).grow(-0.018 * size.y), eintrag[2])
		var dunkel: Color = eintrag[2]
		var schrift := Farben.TINTE_TIEF if dunkel.get_luminance() > 0.25 else Farben.PAPIER
		_schreiben(eintrag[0], ecke + Vector2(0.05, feld.y * 0.42), minf(0.12, feld.y * 0.32), schrift, feld.x - 0.1)
		_schreiben(eintrag[1], ecke + Vector2(0.05, feld.y * 0.83), minf(0.15, feld.y * 0.4), schrift, feld.x - 0.1)


func _luft() -> void:
	var druck := pult.raum.schleuse.druck
	var breit := _breit() - 2.0 * RAND
	var anzug := pult.werte.anzug
	var zeilen: Array = [["Schiff", 1.0], ["Schleuse", druck]]
	if anzug >= 0.0:
		zeilen.append(["Anzug", anzug])
	for i in zeilen.size():
		var anteil: float = zeilen[i][1]
		_balken(zeilen[i][0], anteil, Vector2(RAND, 0.2 + i * 0.31), breit, Farben.LUFT if anteil > 0.25 else Farben.SIGNAL)


## Der künstliche Horizont: Der Strich bleibt waagerecht, wenn sich das Schiff neigt.
func _lage() -> void:
	var lage := pult.werte.lage
	# Beim Hochfahren schwingt der Horizont ein.
	var schwung := (1.0 - _hoch()) * cos(_hoch() * 9.0)
	draw_set_transform(size / 2.0, -lage.z + schwung * 0.6, Vector2.ONE * size.y)
	var strich := lage.x * 1.4 + schwung * 0.3
	draw_rect(Rect2(-3.0, strich, 6.0, 4.0), Farben.MOOS.lerp(Farben.TINTE_TIEF, 0.35))
	draw_rect(Rect2(-3.0, strich - 4.0, 6.0, 4.0), Farben.LUFT.lerp(Farben.TINTE_TIEF, 0.35))
	draw_rect(Rect2(-3.0, strich - 0.008, 6.0, 0.016), Farben.PAPIER)
	for stufe: int in [-2, -1, 1, 2]:
		draw_rect(Rect2(-0.12, strich + stufe * 0.18 - 0.005, 0.24, 0.01), Color(Farben.PAPIER, 0.7))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var mitte := size / 2.0
	for s: float in [-1.0, 1.0]:
		draw_rect(Rect2(mitte + Vector2(s * 0.34 - 0.14, -0.018) * size.y, Vector2(0.28, 0.036) * size.y), Farben.SIGNAL)
	draw_circle(mitte, 0.03 * size.y, Farben.SIGNAL)
	# Nach links gedreht heißt: nach Westen.
	_schreiben("%d°" % wrapi(roundi(-rad_to_deg(lage.y)), 0, 360), Vector2(RAND, 0.22), 0.16, Farben.PAPIER)


func _karte() -> void:
	var w := pult.werte
	var kante := size.y
	_karte_malen(Vector2(size.x - kante / 2.0, kante / 2.0), kante / 2.0 * 0.92)
	var breite := _breit() - 1.0 - RAND
	if w.zone and not w.zone.kueste().is_empty():
		_schreiben("Bis zur Grenze", Vector2(RAND, 0.4), 0.13, Farben.PAPIER, breite)
		_schreiben("%d m" % roundi(w.rest) if w.rest >= 0.0 else "–", Vector2(RAND, 0.68), 0.25, Farben.PAPIER, breite)
	elif w.planeten:
		_schreiben("Sternenkarte", Vector2(RAND, 0.55), 0.16, Farben.PAPIER, breite)
	else:
		_schreiben("Flugzone", Vector2(RAND, 0.45), 0.16, Farben.PAPIER, breite)
		_schreiben("noch nicht vermessen", Vector2(RAND, 0.65), 0.12, Farben.PAPIER, breite)


func _kartentisch() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Farben.SIGNAL if pult.werte.warnung and pult.werte.rest >= 0.0 else Farben.TINTE)
	_karte_malen(size / 2.0, size.x / 2.0 * 0.94)


## Auf dem Planeten die Insel und die Grenze der Flugzone, Norden ist oben. Im Weltraum die Planeten, vorn ist oben.
func _karte_malen(mitte: Vector2, halb: float) -> void:
	var w := pult.werte
	var pfeil := Vector2.ZERO
	var drehung := 0.0
	draw_circle(mitte, halb, Farben.TINTE_TIEF)
	halb *= smoothstep(0.0, 1.0, _hoch())
	if halb < 1.0:
		return
	if w.zone and not w.zone.kueste().is_empty():
		var grenze := w.zone.grenze()
		var weite := 1.0
		for punkt in grenze:
			weite = maxf(weite, punkt.length())
		var masstab := halb * 0.95 / weite
		draw_set_transform(mitte, 0.0, Vector2.ONE * masstab)
		draw_colored_polygon(grenze, Farben.TINTE_HELL)
		draw_polyline(grenze + PackedVector2Array([grenze[0]]), Farben.SIGNAL, halb * 0.03 / masstab)
		draw_colored_polygon(w.zone.kueste(), Farben.MOOS)
		pfeil = w.ort * masstab
		drehung = -w.lage.y
	else:
		draw_set_transform(mitte, 0.0, Vector2.ONE)
		for ring in 3:
			draw_arc(Vector2.ZERO, halb * (ring + 1) / 3.0, 0.0, TAU, 48, Farben.TINTE_HELL, halb * 0.015)
		for planet: Array in w.planeten:
			# Nah ist genau, Fernes rückt zum Rand zusammen.
			var weg: Vector2 = planet[1]
			var stelle := weg.normalized() * halb * 0.9 * (1.0 - exp(-weg.length() / 2600.0))
			draw_circle(stelle, halb * 0.13, planet[3])
	draw_set_transform(mitte + pfeil, drehung, Vector2.ONE * halb * 0.13)
	draw_colored_polygon(PackedVector2Array([Vector2(0, -1), Vector2(0.72, 0.85), Vector2(0, 0.4), Vector2(-0.72, 0.85)]), Farben.PAPIER)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Legt auf einer Platte die sechs Tasten an, mit denen man wählt, was dieser Bildschirm zeigt.
static func wahltasten(platte: Tastenplatte, schirm: Schiffsschirm, orte: Array[Vector2], groesse: Vector2) -> void:
	var gruppe: Array[Tastenplatte.Taste] = []
	var bild: Bordbild = schirm.blatt
	for i in orte.size():
		var waehlen := func() -> void:
			bild.seite = i as Seite
			for k in gruppe.size():
				gruppe[k].an = k == i
		var neu := platte.taste(orte[i], groesse, TASTENFARBEN[i], NAMEN[i] + " auf dem Bildschirm zeigen", waehlen)
		neu.an = bild.seite == i
		gruppe.append(neu)
