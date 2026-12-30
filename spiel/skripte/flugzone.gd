class_name Flugzone
extends RefCounted
## So weit darf das Raumschiff fliegen: höchstens WEITE Meter über den Rand der Insel hinaus, an jeder Seite.
## Die Weite ist fest, man kann sie nirgends einstellen. Es zählt die Mitte des Schiffs.

const WEITE := 50.0
## So viele Meter vor der Grenze kommt die Warnung. Erst wenn es weiter weg ist als ENTWARNUNG, ist sie vorbei.
const WARNUNG := 25.0
const ENTWARNUNG := 32.0
## So viele Meter vor der Grenze bleibt das Schiff stehen.
const HALT := 0.5
## Damit bremst es ab: zuerst gleichmäßig mit BREMSE (Meter pro Sekunde, pro Sekunde), zuletzt immer sanfter.
const BREMSE := 6.0
const AUSLAUF := 0.8
## So weit liegen die Punkte am Rand der Insel höchstens auseinander, in Metern.
const PUNKTABSTAND := 3.0

## Der Rand der Insel als Kette von Punkten, einmal rundherum, und so weit draußen die Grenze.
var _kueste := PackedVector2Array()
var _grenze := PackedVector2Array()


## Sucht den Rand der Insel: In jeder Richtung ist es die äußerste Stelle, die aus dem Wasser schaut.
func vermessen(gelaende: Gelaende) -> void:
	if not _kueste.is_empty():
		return
	var ecken := PackedVector2Array()
	for grad in 360:
		var richtung := Vector2.from_angle(deg_to_rad(grad))
		var weit := Gelaende.BREITE / 2.0 - 2.0
		while weit > 10.0 and gelaende.punkthoehe(richtung * weit) <= Gelaende.WASSER:
			weit -= Gelaende.SCHRITT
		# Das Raster ist grob, deshalb noch einmal genauer von außen nach innen.
		weit += Gelaende.SCHRITT * 1.5
		while weit > 10.0 and gelaende.hoehe(richtung.x * weit, richtung.y * weit) <= Gelaende.WASSER:
			weit -= 0.2
		ecken.append(richtung * weit)
	# An Landzungen liegen zwei Ecken weit auseinander. Dort kommen Punkte dazwischen.
	for i in ecken.size():
		var naechste := ecken[(i + 1) % ecken.size()]
		var teile := ceili(ecken[i].distance_to(naechste) / PUNKTABSTAND)
		for k in teile:
			_kueste.append(ecken[i].lerp(naechste, float(k) / teile))
	_grenze = Geometry2D.offset_polygon(_kueste, WEITE, Geometry2D.JOIN_ROUND)[0]


## Der Rand der Insel für die Karte im Cockpit. Leer, solange noch nicht vermessen ist.
func kueste() -> PackedVector2Array:
	return _kueste


## Die Grenze der Flugzone für dieselbe Karte.
func grenze() -> PackedVector2Array:
	return _grenze


## Der Punkt am Rand der Insel, der am nächsten ist.
func rand_bei(ort: Vector2) -> Vector2:
	var naechster := _kueste[0]
	var kuerzeste := INF
	for punkt in _kueste:
		var weite := ort.distance_squared_to(punkt)
		if weite < kuerzeste:
			kuerzeste = weite
			naechster = punkt
	return naechster


func ueber_der_insel(ort: Vector2) -> bool:
	return Geometry2D.is_point_in_polygon(ort, _kueste)


## Meter von hier bis zur Grenze.
func rest(ort: Vector2) -> float:
	var weite := ort.distance_to(rand_bei(ort))
	return WEITE + weite if ueber_der_insel(ort) else WEITE - weite


## Das höchste Tempo nach außen, wenn es noch so viele Meter bis zur Grenze sind.
func hoechsttempo(meter: float) -> float:
	var weg := maxf(meter - HALT, 0.0)
	var auslaufweg := BREMSE / (AUSLAUF * AUSLAUF)
	return weg * AUSLAUF if weg < auslaufweg else sqrt(2.0 * BREMSE * (weg - auslaufweg / 2.0))


## Bremst nur, was nach außen geht. Am Rand entlang und zurück zur Insel fliegt das Schiff so schnell wie sonst.
func bremsen(ort: Vector2, tempo: Vector2) -> Vector2:
	if ueber_der_insel(ort):
		return tempo
	var weg := ort - rand_bei(ort)
	var nach_aussen := weg.normalized()
	var zu_viel := tempo.dot(nach_aussen) - hoechsttempo(WEITE - weg.length())
	return tempo - nach_aussen * zu_viel if zu_viel > 0.0 else tempo


## Falls das Schiff doch einmal darüber hinaus käme, zum Beispiel zwischen zwei Landzungen, bleibt es an der Grenze.
func festhalten(ort: Vector2) -> Vector2:
	if ueber_der_insel(ort):
		return ort
	var punkt := rand_bei(ort)
	return punkt + (ort - punkt).limit_length(WEITE)
