class_name Sitzplatz
extends Sitz
## Ein Sitz, ein Hocker, ein Platz auf der Bank oder ein Bett. Mit E setzt oder legt man sich hin und schnallt sich an,
## mit E löst man den Gurt wieder und steht auf. Das geht auf dem Planeten und in der Lobby.

enum Art { SITZ, BANK, HOCKER, BETT }

## Für jede Art: der Anfang vom Namen ihrer Gurtmodelle, wo die Augen sind und die Kästen, die man ansieht, um Platz zu nehmen.
## Beim Sitz sind es Polster, Lehne und Kopfstütze. Daneben schaut man hindurch, zum Beispiel auf die Tasten dahinter.
## Gemessen wird von der Mitte des Platzes am Boden, nach vorn geht es Richtung -z. Beim Bett ist es die Mitte der Matratze,
## und der Kopf liegt bei +x. Die Möbel baut werkzeuge/schiff.py.
const ARTEN: Dictionary[Art, Array] = {
	Art.SITZ: ["gurt_sitz", Vector3(0.0, 1.5, -0.15), [AABB(Vector3(-0.34, 0.36, -0.34), Vector3(0.68, 0.66, 0.6)), AABB(Vector3(-0.28, 0.45, 0.17), Vector3(0.56, 0.87, 0.3)),
			AABB(Vector3(-0.17, 1.32, 0.33), Vector3(0.34, 0.24, 0.18))]],
	Art.BANK: ["gurt_bank", Vector3(0.0, 1.43, -0.08), [AABB(Vector3(-0.28, 0.05, -0.29), Vector3(0.56, 0.93, 0.6))]],
	Art.HOCKER: ["gurt_hocker", Vector3(0.0, 1.45, -0.05), [AABB(Vector3(-0.21, 0.02, -0.21), Vector3(0.42, 0.52, 0.42))]],
	Art.BETT: ["gurt_bett", Vector3(0.74, 0.47, 0.0), [AABB(Vector3(-0.98, -0.02, -0.5), Vector3(1.96, 0.3, 1.0))]],
}
## Alle Plätze: Art, Ort im Schiff, Drehung in Grad und wo man nach dem Aufstehen steht. Betten haben dazu ihre Lampe.
const PLAETZE: Array[Array] = [
	[Art.SITZ, Vector3(-1.28, 0.0, -12.45), -76.0, Vector3(-0.67, 0.05, -12.3)],
	[Art.SITZ, Vector3(1.28, 0.0, -12.45), 76.0, Vector3(0.67, 0.05, -12.3)],
	[Art.BANK, Vector3(2.82, 0.0, -3.86), 90.0, Vector3(2.15, 0.05, -3.15)],
	[Art.BANK, Vector3(2.82, 0.0, -4.42), 90.0, Vector3(2.15, 0.05, -3.15)],
	[Art.BANK, Vector3(2.82, 0.0, -4.98), 90.0, Vector3(2.15, 0.05, -5.85)],
	[Art.BANK, Vector3(2.82, 0.0, -5.54), 90.0, Vector3(2.15, 0.05, -5.85)],
	[Art.HOCKER, Vector3(1.39, 0.0, -4.08), -90.0, Vector3(0.75, 0.05, -4.08)],
	[Art.HOCKER, Vector3(1.39, 0.0, -4.92), -90.0, Vector3(0.75, 0.05, -4.92)],
	[Art.BETT, Vector3(-2.7145, 0.3, -9.39), 90.0, Vector3(-1.7, 0.05, -9.2), Raumlicht.Kreis.KISSEN_LINKS_UNTEN],
	[Art.BETT, Vector3(-2.7145, 1.36, -9.39), 90.0, Vector3(-1.7, 0.05, -9.2), Raumlicht.Kreis.KISSEN_LINKS_OBEN],
	[Art.BETT, Vector3(2.7145, 0.3, -9.39), 90.0, Vector3(1.7, 0.05, -9.2), Raumlicht.Kreis.KISSEN_RECHTS_UNTEN],
	[Art.BETT, Vector3(2.7145, 1.36, -9.39), 90.0, Vector3(1.7, 0.05, -9.2), Raumlicht.Kreis.KISSEN_RECHTS_OBEN],
]
## So weit dreht man den Kopf, zur Seite, nach oben und nach unten.
const SEITLICH := deg_to_rad(110.0)
const NACH_OBEN := deg_to_rad(80.0)
const NACH_UNTEN := deg_to_rad(-65.0)
## Im Bett schaut man vom Kissen zu den Füßen und etwas nach oben, sonst geradeaus und etwas nach unten.
const LIEGEBLICK := deg_to_rad(8.0)
const SITZBLICK := deg_to_rad(-10.0)

var raum: Innenraum
var art: Art
var lampe: int = -1
var gurt: Gurt

var _lage: Transform3D
var _aufstehplatz: Vector3


func _init(raum_: Innenraum, eintrag: Array) -> void:
	raum = raum_
	art = eintrag[0]
	_lage = Transform3D(Basis(Vector3.UP, deg_to_rad(eintrag[2])), eintrag[1])
	_aufstehplatz = eintrag[3]
	set_process(false)
	var name_: String = ARTEN[art][0]
	var geschlossen := name_ + "_zu"
	if art == Art.BETT:
		lampe = eintrag[4]
		geschlossen += "_%d" % (lampe - Raumlicht.Kreis.KISSEN_LINKS_UNTEN + 1)
	gurt = Gurt.new(name_ + "_offen", geschlossen)
	gurt.transform = _lage


## Stellt alle Plätze auf, die es im Schiff gibt.
static func alle_aufstellen(raum_: Innenraum) -> void:
	for eintrag in PLAETZE:
		raum_.add_child(Sitzplatz.new(raum_, eintrag))


func _ready() -> void:
	var kaesten: Array[AABB]
	kaesten.assign(ARTEN[art][2])
	var griff := Griff.aus_kaesten(kaesten, _einsteigehinweis, hinsetzen)
	griff.transform = _lage
	raum.add_child(griff)
	raum.add_child(gurt)
	raum.lichter.fest_beleuchten(gurt, _lage * (Vector3(ARTEN[art][1]) * Vector3(0.0, 0.7, 1.0)))


func _einsteigehinweis() -> String:
	return "{benutzen}: hinlegen und anschnallen" if art == Art.BETT else "{benutzen}: hinsetzen und anschnallen"


func _process(delta: float) -> void:
	_seit_hinsetzen += delta
	if _seit_hinsetzen > HINSETZDAUER:
		set_process(false)


func _schiff() -> Node3D:
	return raum


func _augen_im_schiff() -> Transform3D:
	var gerade := deg_to_rad(90.0) if art == Art.BETT else 0.0
	return _hingleiten(_lage * Transform3D(Basis.from_euler(Vector3(_blick.y, _blick.x + gerade, 0.0)), ARTEN[art][1]))


func umsehen(maus: Vector2) -> void:
	_blick.x = clampf(_blick.x - maus.x, -SEITLICH, SEITLICH)
	_blick.y = clampf(_blick.y - maus.y, NACH_UNTEN, NACH_OBEN)


func hinsetzen() -> void:
	_hinsetzen_beginnen(raum.figur.kopf, Vector2(0.0, LIEGEBLICK if art == Art.BETT else SITZBLICK))
	set_process(true)
	raum.figur.hinsetzen(self)
	Klang.spielen("holz_nachlegen", 1.1 if art == Art.BETT else 0.8)
	gurt.anlegen()


func aufstehen() -> void:
	gurt.loesen()
	raum.figur.aufstehen(standplatz())


func standplatz() -> Transform3D:
	return Transform3D(raum.global_basis, raum.to_global(_aufstehplatz))


func platz() -> Vector3:
	return raum.to_global(Vector3(_lage.origin.x, 0.0, _lage.origin.z))


func zuruecksetzen() -> void:
	aufstehen()


## Die Taste zum Benutzen löst den Gurt.
func benutzen() -> void:
	aufstehen()


## Im Bett schaltet die linke Maustaste die Lampe über dem Kissen.
func druecken() -> bool:
	if lampe < 0:
		return false
	Klang.spielen("klick", 0.9)
	raum.lichter.umschalten(lampe as Raumlicht.Kreis)
	return true


func tasten_text() -> String:
	var text := "Maus: umsehen"
	if lampe >= 0:
		text += "\n{abbauen}: Lampe " + ("ausschalten" if raum.lichter.ist_an(lampe as Raumlicht.Kreis) else "einschalten")
	return text + "\n{benutzen}: abschnallen und aufstehen"
