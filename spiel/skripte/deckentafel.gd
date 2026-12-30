class_name Deckentafel
extends Tastenplatte
## Die Schalttafel an der Decke über dem Pilotensitz, drei Reihen mit je zehn Tasten. Eine Taste leuchtet, solange das an ist,
## was sie schaltet. Man erreicht sie im Stehen und vom Sitz aus.
##
## Vorn: das Licht in jedem Raum und ganz rechts alle Lampen auf einmal. Mitte: die kleinen Lampen, die Scheinwerfer,
## die Bildschirme, die Lüftung und ein Lampentest. Hinten: zehn Kontrolllampen, die nur an- und ausgehen.
## Ist das Cockpit aus (cockpitstrom.gd), ist auch die Tafel dunkel und tut nichts.

## Dieselben Abstände stehen in werkzeuge/schiff.py (tafel_oben).
const SPALTE := 0.111
const REIHEN: Array[float] = [-0.25, -0.05, 0.15]
const TASTE := Vector2(0.084, 0.078)
const RAEUME: Array[Raumlicht.Kreis] = [
	Raumlicht.Kreis.SCHLEUSE, Raumlicht.Kreis.LAGER, Raumlicht.Kreis.WOHNEN, Raumlicht.Kreis.GANG, Raumlicht.Kreis.BAD,
	Raumlicht.Kreis.KABINE_LINKS, Raumlicht.Kreis.UMKLEIDE, Raumlicht.Kreis.KABINE_RECHTS, Raumlicht.Kreis.BRUECKE,
]
const KLEINE: Array[Raumlicht.Kreis] = [
	Raumlicht.Kreis.WERKBANK, Raumlicht.Kreis.KISSEN_LINKS_UNTEN, Raumlicht.Kreis.KISSEN_LINKS_OBEN,
	Raumlicht.Kreis.KISSEN_RECHTS_UNTEN, Raumlicht.Kreis.KISSEN_RECHTS_OBEN,
]
const KONTROLLFARBEN: Array[Color] = [Farben.SIGNAL, Farben.LUFT, Farben.MOOS, Farben.PAPIER, Farben.SIGNAL_SCHRIFT]
## So viele Sekunden dauert der Lampentest.
const TESTDAUER := 1.6

var _lampen: Dictionary[Raumlicht.Kreis, Tastenplatte.Taste] = {}
var _alle: Taste
var _scheinwerfer: Taste
var _schirme: Taste
var _lueftung: Taste
var _kontrolle: Array[Taste] = []
## Solange der Test läuft, leuchten alle Tasten.
var _testet: bool = false

@onready var raum: Innenraum = get_parent()
@onready var lichter: Raumlicht = $"../Raumlicht"
@onready var pult: Bedienpult = $"../Bedienpult"


func _ready() -> void:
	strom = $"../Cockpitstrom"
	for i in RAEUME.size():
		_lampentaste(RAEUME[i], 0, i, Farben.SIGNAL_SCHRIFT)
	_alle = _neue(0, 9, Farben.SIGNAL, " ", _alle_schalten)
	for i in KLEINE.size():
		_lampentaste(KLEINE[i], 1, i, Farben.PAPIER)
	_scheinwerfer = _neue(1, 5, Farben.LUFT, " ", func() -> void: pult.scheinwerfer.benutzen(null))
	_schirme = _neue(1, 6, Farben.LUFT, " ", func() -> void: pult.helligkeit.benutzen(null))
	_lueftung = _neue(1, 7, Farben.MOOS, " ", func() -> void: raum.lueftung = not raum.lueftung)
	_neue(1, 8, Farben.SIGNAL, "Alle Tasten testen", _lampen_testen)
	_neue(1, 9, Farben.SIGNAL, "Warnton testen", func() -> void: Klang.spielen("warnton"))
	for i in 10:
		var lampe := _neue(2, i, KONTROLLFARBEN[i % KONTROLLFARBEN.size()], " ", Callable())
		lampe.an = i % 3 == 0
		lampe.aktion = func() -> void: lampe.an = not lampe.an
		_kontrolle.append(lampe)
	aufbauen()
	lichter.fest_beleuchten(self, position + Vector3(0.0, -0.25, 0.0))
	lichter.geschaltet.connect(auffrischen)
	for schalter: Cockpitschalter in [pult.scheinwerfer, pult.helligkeit]:
		schalter.gestellt.connect(func(_stufe: int) -> void: auffrischen())


func _neue(reihe: int, spalte: int, farbe: Color, aufgabe: String, aktion: Callable) -> Taste:
	# Die Platte hängt mit den Tasten nach unten. Links bleibt dabei links, nur vorn und hinten sind vertauscht.
	return taste(Vector2((spalte - 4.5) * SPALTE, -REIHEN[reihe]), TASTE, farbe, aufgabe, aktion)


func _lampentaste(kreis: Raumlicht.Kreis, reihe: int, spalte: int, farbe: Color) -> void:
	_lampen[kreis] = _neue(reihe, spalte, farbe, " ", lichter.umschalten.bind(kreis))


## Brennt noch irgendwo eine Lampe, gehen alle aus, sonst alle an.
func _alle_schalten() -> void:
	var an := not _irgendwo_licht()
	for kreis in Raumlicht.SCHALTBAR:
		lichter.schalten(kreis as Raumlicht.Kreis, an)


func _irgendwo_licht() -> bool:
	return _lampen.keys().any(func(kreis: Raumlicht.Kreis) -> bool: return lichter.ist_an(kreis))


## Beim Test leuchten alle Tasten, danach zeigen sie wieder, was an ist.
func _lampen_testen() -> void:
	if _testet:
		return
	_testet = true
	var vorher := tasten.map(func(hier: Taste) -> bool: return hier.an)
	for hier in tasten:
		hier.an = true
	await get_tree().create_timer(TESTDAUER, false).timeout
	_testet = false
	for i in tasten.size():
		tasten[i].an = vorher[i]
	auffrischen()


## Jede Taste leuchtet, solange das an ist, was sie schaltet. In der Bildmitte steht, was sie als Nächstes tut.
func auffrischen() -> void:
	if not _testet:
		_zustaende_lesen()
	super()


func _zustaende_lesen() -> void:
	for kreis in _lampen:
		var seite := ""
		if kreis >= Raumlicht.Kreis.KISSEN_LINKS_UNTEN:
			seite = " links" if kreis <= Raumlicht.Kreis.KISSEN_LINKS_OBEN else " rechts"
		_zustand(_lampen[kreis], "Licht %s%s" % [Raumlicht.NAMEN[kreis], seite], lichter.ist_an(kreis))
	_zustand(_alle, "Alle Lampen im Schiff", _irgendwo_licht())
	_zustand(_scheinwerfer, "Scheinwerfer", pult.scheinwerfer.stufe == 1)
	_zustand(_lueftung, "Lüftung", raum.lueftung)
	for i in _kontrolle.size():
		_zustand(_kontrolle[i], "Kontrolllampe %d" % (i + 1), _kontrolle[i].an)
	_schirme.an = pult.helligkeit.stufe > 0
	_schirme.aufgabe = "Bildschirme heller oder dunkler (%s)" % pult.helligkeit.stufen[pult.helligkeit.stufe]


func _zustand(hier: Taste, name_: String, an: bool) -> void:
	hier.an = an
	hier.aufgabe = "%s %s" % [name_, "ausschalten" if an else "einschalten"]
