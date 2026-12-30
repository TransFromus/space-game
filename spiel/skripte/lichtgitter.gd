class_name Lichtgitter
extends Resource
## Wie viel Lampenlicht im Schiff in der Luft ankommt, alle halben Meter einmal ausgerechnet (werkzeuge/schiff.py).
## Wände und Möbel haben ihr Licht im Modell. Was sich durch das Schiff bewegt, holt es sich hier: Hände, Werkzeug, Begleiter.
##
## An jeder Stelle stehen dreimal 17 Zahlen: was von oben, von den Seiten und von unten kommt, für jeden der 16 Stromkreise
## (raumlicht.gd) und für den Himmel. Jede ist ein Byte, im Dunkeln fein abgestuft.

const ZAHLEN := 17
## Das hellste Licht, das hier stehen kann, und wie viel von draußen kommt, wie in shader/innenlicht.gdshaderinc.
const HELLSTES := 4.0
const VON_DRAUSSEN := 2.5

@export var anfang: Vector3
@export var schritt: float
@export var zahl: Vector3i
@export var werte: PackedByteArray
## 0 heißt: Diese Stelle steckt in einer Wand oder einem Möbel.
@export var frei: PackedByteArray
## Zwei Stellen im offenen Kleiderschrank: beim Anzug und oben beim Helm.
@export var schrank: PackedByteArray

## Schon ausgerechnete Stellen. Sie gelten, bis sich eine Lampe ändert.
var _fertig: Dictionary[int, PackedVector3Array] = {}


## Eine Lampe hat sich geändert.
func vergessen() -> void:
	_fertig.clear()


## Das Licht an einem Ort im Schiff. Gibt vier Werte zurück: von oben, von den Seiten, von unten, und in x vom letzten der Himmel.
func licht(ort: Vector3, lichter: Raumlicht) -> PackedVector3Array:
	var stelle := (ort - anfang) / schritt
	var ecke := Vector3i(stelle.floor())
	var rest := stelle - Vector3(ecke)
	var raum := Raumlicht.raum_bei(ort)
	# Zwischen den acht Stellen ringsum wird gemischt. Stellen in Wänden und im Nachbarraum zählen nicht mit.
	var summe := PackedVector3Array([Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO])
	var gesamt := 0.0
	for weite: int in [1, 3]:
		for x in range(1 - weite, weite + 1):
			for y in range(1 - weite, weite + 1):
				for z in range(1 - weite, weite + 1):
					var punkt := ecke + Vector3i(x, y, z)
					if punkt != punkt.clamp(Vector3i.ZERO, zahl - Vector3i.ONE):
						continue
					var nummer := (punkt.x * zahl.y + punkt.y) * zahl.z + punkt.z
					if frei[nummer] == 0 or Raumlicht.raum_bei(anfang + Vector3(punkt) * schritt) != raum:
						continue
					var weg := (Vector3(x, y, z) - rest).abs()
					var anteil := maxf(1.0 - weg.x, 0.01) * maxf(1.0 - weg.y, 0.01) * maxf(1.0 - weg.z, 0.01) if weite == 1 else exp(-3.0 * weg.length())
					var hier := _stelle(nummer, raum, lichter)
					for i in 4:
						summe[i] += hier[i] * anteil
					gesamt += anteil
		if gesamt > 0.0:
			break
	for i in 4:
		summe[i] /= maxf(gesamt, 0.0001)
	return summe


## Das Licht im offenen Kleiderschrank, 0 ist der Anzug, 1 der Helm.
func im_schrank(nummer: int, lichter: Raumlicht) -> PackedVector3Array:
	return _mischen(schrank, nummer, lichter, Raumlicht.Bereich.INNEN)


func _stelle(nummer: int, raum: int, lichter: Raumlicht) -> PackedVector3Array:
	if not _fertig.has(nummer):
		_fertig[nummer] = _mischen(werte, nummer, lichter, Raumlicht.bereich(raum))
	return _fertig[nummer]


## Zählt das Licht aller Kreise zusammen, jedes so hell, wie der Kreis gerade brennt.
func _mischen(quelle: PackedByteArray, nummer: int, lichter: Raumlicht, bereich: Raumlicht.Bereich) -> PackedVector3Array:
	var kreise := lichter.kreise[bereich]
	var ergebnis := PackedVector3Array([Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO])
	var himmel := 0.0
	for i in 3:
		var hier := (nummer * 3 + i) * ZAHLEN
		for k in Raumlicht.Kreis.LUKE:
			var byte := quelle[hier + k]
			if byte > 0 and kreise[k] != Vector3.ZERO:
				ergebnis[i] += kreise[k] * (byte * byte / 65025.0 * HELLSTES)
		var luke := quelle[hier + Raumlicht.Kreis.LUKE]
		var fenster := quelle[hier + ZAHLEN - 1]
		# Von den Seiten kommt viermal so viel wie von oben oder unten.
		himmel += (fenster * fenster / 65025.0 * lichter.fensterlicht[bereich] + luke * luke / 65025.0 * HELLSTES * kreise[Raumlicht.Kreis.LUKE].x) * (4.0 if i == 1 else 1.0) / 6.0
	ergebnis[3] = Vector3(minf(himmel * VON_DRAUSSEN, 1.0), 0.0, 0.0)
	return ergebnis
