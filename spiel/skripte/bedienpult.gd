class_name Bedienpult
extends Node3D
## Das Pult vor dem Pilotensitz. Alles ist flach eingelassen: vier Bildschirme, in der Mitte der runde Kartentisch und links und
## rechts vom Steuerhorn die Tasten.
##
## Mit den vier großen Tasten fliegt man das Schiff. Was sie tun und wann sie frei sind, sagt cockpit.gd oder lobby.gd.
## Mit den kleinen wählt man, was der äußere Bildschirm auf derselben Seite zeigt. Die Schalter sind Beiwerk.
## Ob das alles Strom hat, weiß cockpitstrom.gd. Die Taste ganz links ist der Startknopf, er blinkt auch ohne Strom.
## Zur Brücke gehören noch die Tafel an der Decke (deckentafel.gd) und zwei Arbeitsplätze an den Seiten (seitenstation.gd).

## Gleich wird nachgesehen, was auf den Bildschirmen neu ist. Wer das Schiff steuert, trägt jetzt alles in werte ein.
signal werte_gefragt

## Dunkel heißt gesperrt, langsames Blinken heißt "drück mich als Nächstes", ruhiges Leuchten heißt "läuft".
enum Licht { AUS, FREI, AN }
## Wer das Schiff gerade lenkt. Das zeigen drei Lampen auf dem Steuerhorn.
enum Lenkt { NIEMAND, PILOT, AUTOMATIK }

## So hell sind die Bildschirme bei jeder Stufe des Reglers.
const HELLIGKEIT: Array[float] = [0.45, 0.72, 1.0]
## Alle Maße auf der schrägen Platte stehen auch in werkzeuge/schiff.py. Oben auf der Platte ist y = 0,03.
const SCHIRME: Array[float] = [-1.7, -0.86, 0.86, 1.7]
const SCHIRMORT := Vector3(0, 0.0475, -0.08)
const SCHIRMGROESSE := Vector2(0.69, 0.37)
const KARTENTISCH := Vector3(0, 0.0435, -0.12)
const KARTENBREITE := 0.336
## Vom Sitz aus schaut man flach auf die Bildschirme. So viel höher ist die Schrift deshalb.
const GESTRECKT := 1.25
## Die großen Tasten liegen zum Piloten hin, die kleinen in zwei Reihen dahinter.
const TASTENHOEHE := 0.036
const GROSS := Vector2(0.088, 0.062)
const KLEIN := Vector2(0.05, 0.04)
const SPALTEN: Array[float] = [-0.065, 0.0, 0.065]
const REIHEN: Array[float] = [0.122, 0.176]
const PLATTENMITTE := 0.385
const VORN := 0.258
## So oft in der Sekunde wird nachgesehen, ob ein Bildschirm neu gemalt werden muss, und so oft, wenn sie gerade hochfahren.
const TAKT := 0.1
const TAKT_BEIM_START := 0.033
## Ist ein Bildschirm aus, sieht man dunkles Glas. So hell ist es, wenn auf der Brücke keine Lampe brennt.
const GLAS_IM_DUNKELN := 0.3
## Die kleinen Lampen auf der Platte: vorn an jedem Kippschalter eine, vorn am Regler drei, links und rechts vom Hebel je drei.
const SCHALTERLAMPE := Vector3(0, 0.042, 0.047)
const REGLERLAMPE := Vector3(0.026, 0.042, 0.062)
const HEBELLAMPE := Vector3(0.037, 0.05, 0.06)
## Auf dem Steuerhorn: eine auf der Mitte und eine auf jedem Griff.
const HORNLAMPEN: Array[Vector3] = [Vector3(0, 0.037, 0), Vector3(-0.1675, 0.115, 0.001), Vector3(0.1675, 0.115, 0.001)]

var werte := Bordwerte.new()
var starten: Tastenplatte.Taste
var abheben: Tastenplatte.Taste
var grenze: Tastenplatte.Taste
var orbit: Tastenplatte.Taste
## Alle Bildschirme der Brücke, auch die an den Seiten.
var schirme: Array[Schiffsschirm] = []
var lenkt: Lenkt = Lenkt.NIEMAND:
	set(neu):
		if neu == lenkt:
			return
		lenkt = neu
		for lampe in _hornlampen.tasten:
			lampe.an = neu != Lenkt.NIEMAND
			lampe.farbe = Farben.LUFT if neu == Lenkt.AUTOMATIK else Farben.SIGNAL
		_hornlampen.auffrischen()

var _platten: Array[Tastenplatte] = []
var _hornlampen: Lampenfeld
var _seit_bild: float = 0.0

@onready var raum: Innenraum = get_parent()
@onready var lichter: Raumlicht = $"../Raumlicht"
@onready var strom: Cockpitstrom = $"../Cockpitstrom"
@onready var kabinenlicht: Cockpitschalter = $Ablage/Kabinenlicht
@onready var scheinwerfer: Cockpitschalter = $Ablage/Scheinwerfer
@onready var helligkeit: Cockpitschalter = $Ablage/Helligkeit
@onready var schub: Cockpitschalter = $Ablage/Schub


func _ready() -> void:
	for bild: GeometryInstance3D in find_children("*", "GeometryInstance3D", true, false):
		bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bilder: Array[Schiffsschirm] = []
	var seiten: Array[Bordbild.Seite] = [Bordbild.Seite.TRIEBWERK, Bordbild.Seite.MELDUNG, Bordbild.Seite.TASTEN, Bordbild.Seite.SCHIFF]
	for i in SCHIRME.size():
		var schirm := bildschirm(SCHIRMGROESSE, seiten[i], GESTRECKT)
		_auflegen(schirm, SCHIRMORT + Vector3(SCHIRME[i], 0.0, 0.0))
		bilder.append(schirm)
	_auflegen(bildschirm(Vector2.ONE * KARTENBREITE, Bordbild.Seite.KARTENTISCH, 1.0, true), KARTENTISCH)
	var links := _platte_bauen(-PLATTENMITTE, bilder[0])
	var rechts := _platte_bauen(PLATTENMITTE, bilder[3])
	starten = _grosse_taste(links, -PLATTENMITTE - 0.0515, "Triebwerke", Farben.SIGNAL)
	starten.immer = true
	abheben = _grosse_taste(links, -PLATTENMITTE + 0.0515, "Abheben", Farben.LUFT)
	grenze = _grosse_taste(rechts, PLATTENMITTE - 0.0515, "Grenze", Farben.PAPIER)
	orbit = _grosse_taste(rechts, PLATTENMITTE + 0.0515, "Orbit", Farben.MOOS)
	for platte in _platten:
		platte.aufbauen()
		$Ablage.add_child(platte)
		lichter.fest_beleuchten(platte, position + $Ablage.position + Vector3(0.0, 0.2, 0.1))
	strom.startknopf = raum.to_local(links.ort_von(starten))
	_lampen_bauen()
	# Der Schalter am Pult und der Lichtschalter an der Wand schalten dieselbe Lampe.
	kabinenlicht.gestellt.connect(func(stufe: int) -> void: lichter.schalten(Raumlicht.Kreis.BRUECKE, stufe == 1))
	lichter.geschaltet.connect(func() -> void: kabinenlicht.stellen(1 if lichter.ist_an(Raumlicht.Kreis.BRUECKE) else 0))
	helligkeit.gestellt.connect(func(stufe: int) -> void: lichter.schirme_der_bruecke = HELLIGKEIT[stufe])
	lichter.verteilt.connect(_schirme_stellen)
	strom.geaendert.connect(_schirme_stellen)


## Die kleinen Lampen an Schaltern, Regler, Hebel und Steuerhorn.
func _lampen_bauen() -> void:
	var feld := Lampenfeld.new(strom)
	for schalter: Cockpitschalter in [kabinenlicht, scheinwerfer]:
		var mitte := Vector3(schalter.position.x, 0.0, schalter.position.z)
		var farbe := Farben.SIGNAL_SCHRIFT if schalter == kabinenlicht else Farben.LUFT
		schalter.lampen = [[], [feld.lampe(mitte + SCHALTERLAMPE, 0.022, farbe)]]
	for stufe in 3:
		var regler := Vector3(helligkeit.position.x, 0.0, helligkeit.position.z)
		helligkeit.lampen.append([feld.lampe(regler + REGLERLAMPE * Vector3(stufe - 1, 1, 1), 0.017, Farben.PAPIER)])
		var hebel := Vector3(schub.position.x, 0.0, schub.position.z)
		var farbe: Color = [Farben.LUFT, Farben.PAPIER, Farben.SIGNAL][stufe]
		var paar: Array = []
		for seite: float in [-1.0, 1.0]:
			paar.append(feld.lampe(hebel + HEBELLAMPE * Vector3(seite, 1, 1 - stufe), 0.025, farbe))
		schub.lampen.append(paar)
	feld.aufbauen()
	$Ablage.add_child(feld)
	lichter.fest_beleuchten(feld, position + $Ablage.position + Vector3(0.0, 0.2, 0.1))
	for schalter: Cockpitschalter in [kabinenlicht, scheinwerfer, helligkeit, schub]:
		schalter.lampenfeld = feld
		schalter.lampen_stellen()
	_hornlampen = Lampenfeld.new(strom)
	for ort in HORNLAMPEN:
		_hornlampen.lampe(ort, 0.03 if ort.x == 0.0 else 0.026, Farben.SIGNAL)
	_hornlampen.aufbauen()
	$"../Steuerhorn".add_child(_hornlampen)
	lichter.fest_beleuchten(_hornlampen, $"../Steuerhorn".position + Vector3(0.0, 0.2, 0.0))


func _platte_bauen(mitte: float, schirm: Schiffsschirm) -> Tastenplatte:
	var platte := Tastenplatte.new()
	platte.strom = strom
	platte.position.y = TASTENHOEHE
	var orte: Array[Vector2] = []
	for reihe in REIHEN:
		for spalte in SPALTEN:
			orte.append(Vector2(mitte + spalte, reihe))
	Bordbild.wahltasten(platte, schirm, orte, KLEIN)
	_platten.append(platte)
	return platte


func _grosse_taste(platte: Tastenplatte, x: float, aufschrift: String, farbe: Color) -> Tastenplatte.Taste:
	var neu := platte.taste(Vector2(x, VORN), GROSS, farbe, "", Callable())
	neu.aufschrift = aufschrift
	return neu


## Baut einen Bildschirm für die Brücke. Er geht mit allen anderen heller, dunkler und aus.
func bildschirm(groesse: Vector2, seite: Bordbild.Seite, gestreckt: float = 1.0, rund: bool = false) -> Schiffsschirm:
	var neu := Schiffsschirm.new(groesse, Bordbild.new(self, seite), gestreckt, rund)
	schirme.append(neu)
	return neu


## Legt einen Bildschirm flach auf das Pult.
func _auflegen(schirm: Schiffsschirm, ort: Vector3) -> void:
	schirm.transform = Transform3D(Basis(Vector3.RIGHT, -PI / 2.0), ort)
	$Ablage.add_child(schirm)


## Stellt eine der großen Tasten ein. Ohne aufgabe ist sie gesperrt, und grund sagt, warum.
func stellen(taste: Tastenplatte.Taste, licht: Licht, aufgabe: String, grund: String = "") -> void:
	taste.an = licht == Licht.AN
	taste.blinkt = licht == Licht.FREI
	taste.aufgabe = aufgabe
	taste.sperre = grund
	for platte in _platten:
		platte.auffrischen()


## Fällt der Strom aus, werden auch die Bildschirme dunkel. Ist einer aus, sieht man nur sein Glas, und das ist so hell wie der Raum.
func _schirme_stellen() -> void:
	var lampe := lichter.kreise[Raumlicht.Bereich.BRUECKE][Raumlicht.Kreis.BRUECKE].x
	for schirm in schirme:
		var an := (schirm.blatt as Bordbild).lauf > 0.0
		schirm.helligkeit = lichter.schirme_der_bruecke * lichter.bordlicht if an else lerpf(GLAS_IM_DUNKELN, 1.0, lampe)


func _process(delta: float) -> void:
	_seit_bild += delta
	if _seit_bild < (TAKT_BEIM_START if strom.unruhig() else TAKT):
		return
	_seit_bild = 0.0
	# Ist niemand im Schiff, liest auch niemand die Bildschirme. Durch die Fenster sieht man nur, ob sie an oder aus sind.
	var liest_jemand := raum.figur != null and raum.ist_drinnen(raum.figur.global_position)
	if liest_jemand:
		werte_gefragt.emit()
	for schirm in schirme:
		var bild: Bordbild = schirm.blatt
		var lauf := strom.schirm(strom.weg(schirm.global_position))
		var geschaltet := (bild.lauf > 0.0) != (lauf > 0.0)
		if not liest_jemand and not geschaltet:
			continue
		bild.lauf = lauf
		if bild.veraltet():
			schirm.neu()
		if geschaltet:
			_schirme_stellen()


## Alles, was man auf dem Pult bedienen kann.
func teile() -> Array[Node]:
	var alle: Array[Node] = [kabinenlicht, scheinwerfer, helligkeit, schub]
	alle.append_array(_platten)
	return alle
