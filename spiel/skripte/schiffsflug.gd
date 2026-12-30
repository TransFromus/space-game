class_name Schiffsflug
extends Node
## Bewegt das Raumschiff: abheben, schweben, über die Insel fliegen, landen. Wann was dran ist, entscheidet cockpit.gd.
##
## Eine echte Flugphysik gibt es nicht. Das Schiff hat ein waagerechtes Tempo, und seine Höhe folgt dem Boden darunter.
## So kann es nirgends anstoßen und nicht abstürzen. Gerechnet wird mit der Mitte des Schiffs, um sie dreht es sich.

## So hoch schwebt es über dem Boden, in Metern.
const SCHWEBEHOEHE := 20.0
## Meter pro Sekunde beim Rundflug, normal und mit der Taste zum Rennen. Zur Seite und zurück geht es langsamer.
const TEMPO := 14.0
const TEMPO_SCHNELL := 20.0
## Was der Schubhebel im Cockpit einstellt. Die Taste zum Rennen fliegt immer am schnellsten.
const TEMPOSTUFEN: Array[float] = [7.0, TEMPO, TEMPO_SCHNELL]
const ZUR_SEITE := 0.7
const ZURUECK := 0.5
## Wie schnell es schneller und langsamer wird (Meter pro Sekunde, pro Sekunde).
const BESCHLEUNIGUNG := 7.0
## Stärker bremst auch die Grenze der Flugzone nicht. So gibt es nie einen Ruck.
const HAERTESTE_BREMSE := 12.0
## Höchstens so schnell steigt, sinkt und dreht es sich (Meter und Radiant pro Sekunde).
const STEIGEN := 6.0
const SINKEN := 4.0
const DREHTEMPO := 0.9
## So viele Sekunden schaut es voraus, ob ein Berg kommt.
const VORAUSSCHAU := 3.0
## Beim Rundflug zeigt die Nase etwas nach unten, in Radiant. So sieht man durch das Fenster mehr von der Insel.
## Vor dem Flug in den Orbit hebt sie sich ein wenig, danach steil nach oben.
const NASE_RUNTER := -0.09
const NASE_HOCH := 0.14
const NASE_STEIL := 0.6
## Schub in den Orbit nach vorn und nach oben (Meter pro Sekunde, pro Sekunde).
const ORBITSCHUB := Vector2(3.4, 3.0)
## Fällt das Haupttriebwerk aus, sackt das Schiff hinten rechts ab: Nase nach oben und Neigung zur Seite, in Radiant.
const WEGSACKEN := Vector2(0.05, -0.07)
## Von der Mitte des Schiffs bis zu den Kufen, in Metern.
const KUFEN := Raumschiff.MITTE.y + 0.6

## Wo die Mitte des Schiffs ist und wohin es zeigt (Drehung nach links).
var mitte: Vector3
var gier: float = 0.0
## Waagerechtes Tempo (x und z) und Tempo nach oben, in Metern pro Sekunde.
var tempo := Vector2.ZERO
var steigtempo: float = 0.0
## So hoch sind die Kufen gerade über dem Boden, in Metern.
var hoehe: float = 0.0
## Weiter als bis zur Grenze dieser Zone geht es nicht, und so viele Meter sind es noch dorthin.
var zone := Flugzone.new()
var bis_zur_grenze: float = INF
## Ist das Haupttriebwerk gerade ausgefallen?
var sackt_weg: bool = false

var _ziel_gier: float = 0.0
## Kleine Neigung nach vorn und zur Seite, wenn es beschleunigt oder sich dreht.
var _schraeg := Vector2.ZERO
## Wie weit es schon weggesackt ist, von 0 bis 1.
var _gesackt: float = 0.0
var _zeit: float = 0.0
## Wohin die Nase im nächsten Schritt zeigen soll. Über 0 heißt nach oben.
var _nase: float = 0.0

@onready var raumschiff: Raumschiff = $"../../Raumschiff"
@onready var gelaende: Gelaende = $"../../Boden"
## Hier ist es abgestürzt, und hier landet es auch wieder.
@onready var parkplatz: Transform3D = raumschiff.global_transform


func _ready() -> void:
	mitte = parkplatz * Raumschiff.MITTE


## Hebt senkrecht ab. Gibt true zurück, sobald es oben schwebt.
func steigen(delta: float) -> bool:
	_bewegen(delta, Vector2.ZERO, mitte.y - KUFEN + _fehlt(Vector2.ZERO))
	return absf(_fehlt(Vector2.ZERO)) < 0.3


## Hebt sich nur ein kleines Stück vom Landeplatz ab.
func anheben(delta: float, meter: float) -> void:
	_bewegen(delta, Vector2.ZERO, (parkplatz * Raumschiff.MITTE).y - KUFEN + meter)


func schweben(delta: float) -> void:
	_bewegen(delta, Vector2.ZERO, mitte.y - KUFEN + _fehlt(tempo))


## Wie weit die Maus der Nase gerade voraus ist, nach rechts größer als 0. Danach dreht sich das Steuerhorn.
func lenkung() -> float:
	return gier - _ziel_gier


## Rundflug. eingabe ist wie beim Laufen: x nach rechts, y nach hinten. stufe ist der Schubhebel: 0, 1 oder 2.
func fliegen(delta: float, eingabe: Vector2, schnell: bool, stufe: int = 1) -> void:
	var vorn := Vector2(-sin(gier), -cos(gier))
	var rechts := Vector2(cos(gier), -sin(gier))
	var wunsch := rechts * eingabe.x * ZUR_SEITE - vorn * eingabe.y * (1.0 if eingabe.y < 0.0 else ZURUECK)
	wunsch *= TEMPO_SCHNELL if schnell else TEMPOSTUFEN[stufe]
	_nase = NASE_RUNTER
	# Kommt ein steiler Berg, steigt es erst und fliegt so lange langsamer.
	var fehlt := _fehlt(tempo)
	_bewegen(delta, wunsch * clampf(1.0 - (fehlt - 6.0) / 12.0, 0.1, 1.0), mitte.y - KUFEN + fehlt)


## Die Maus dreht das Schiff. Das Ziel darf der Nase nur ein Stück voraus sein, sonst dreht es sich ewig weiter.
func drehen(winkel: float) -> void:
	_ziel_gier = clampf(_ziel_gier + winkel, gier - 1.0, gier + 1.0)


## Fliegt zurück und setzt auf. Gibt true zurück, sobald es wieder steht.
func landen(delta: float) -> bool:
	var platz := parkplatz * Raumschiff.MITTE
	var weg := Vector2(platz.x - mitte.x, platz.z - mitte.z)
	# Unterwegs zeigt die Nase nach vorn, am Landeplatz dreht es sich wieder so, wie es dort stand.
	var richtung := atan2(-weg.x, -weg.y) if weg.length() > 25.0 else parkplatz.basis.get_euler().y
	_ziel_gier = gier + wrapf(richtung - gier, -PI, PI)
	if hoehe > 5.0 and (weg.length() > 0.1 or absf(_ziel_gier - gier) > 0.01):
		# Rechtzeitig bremsen, damit es genau darüber stehen bleibt.
		var schnell := minf(TEMPO, minf(sqrt(BESCHLEUNIGUNG * weg.length()), weg.length() * 1.5))
		_bewegen(delta, weg.normalized() * schnell, mitte.y - KUFEN + _fehlt(tempo))
		return false
	# Genau darüber: sinken, zuletzt ganz langsam.
	tempo = Vector2.ZERO
	mitte.x = lerpf(mitte.x, platz.x, 0.05)
	mitte.z = lerpf(mitte.z, platz.z, 0.05)
	steigtempo = move_toward(steigtempo, -clampf(hoehe * 0.6, 0.5, SINKEN), 3.0 * delta)
	mitte.y = maxf(mitte.y + steigtempo * delta, platz.y)
	_stellen(delta)
	if mitte.y > platz.y:
		return false
	abstellen()
	return true


## Macht sich bereit für den Orbit: Die Nase zeigt über die Insel und hebt sich. Gibt true zurück, sobald sie das tut.
func ausrichten(delta: float) -> bool:
	if Vector2(mitte.x, mitte.z).length() > 60.0:
		_ziel_gier = gier + wrapf(atan2(mitte.x, mitte.z) - gier, -PI, PI)
	_nase = NASE_HOCH
	schweben(delta)
	return absf(_ziel_gier - gier) < 0.03


## Steigt immer schneller in den Himmel. Die Flugzone gilt hier nicht mehr.
func in_den_orbit(delta: float) -> void:
	_nase = NASE_STEIL
	tempo += Vector2(-sin(gier), -cos(gier)) * ORBITSCHUB.x * delta
	steigtempo += ORBITSCHUB.y * delta
	mitte += Vector3(tempo.x, steigtempo, tempo.y) * delta
	_stellen(delta)


## Stellt das Schiff sofort auf seinen Platz, schief wie nach dem Absturz.
func abstellen() -> void:
	raumschiff.global_transform = parkplatz
	raumschiff.neigung.rotation.z = Raumschiff.NEIGUNG
	mitte = parkplatz * Raumschiff.MITTE
	gier = parkplatz.basis.get_euler().y
	_ziel_gier = gier
	tempo = Vector2.ZERO
	steigtempo = 0.0
	hoehe = 0.0
	bis_zur_grenze = INF
	sackt_weg = false
	_gesackt = 0.0
	_schraeg = Vector2.ZERO


## Steht es auf seinem Platz?
func steht() -> bool:
	return raumschiff.global_transform.is_equal_approx(parkplatz)


## Wie viele Meter es noch steigen muss, damit es hoch genug über allem ist, was gleich kommt. Negativ heißt: sinken.
func _fehlt(voraus: Vector2) -> float:
	return _hoechster_boden(voraus) + SCHWEBEHOEHE - (mitte.y - KUFEN)


## Der höchste Boden unter dem Schiff und dort, wo es in den nächsten Sekunden ist. Wasser zählt auch als Boden.
func _hoechster_boden(voraus: Vector2) -> float:
	var hoechster := Gelaende.WASSER
	var schritte := 1 if voraus.length() < 0.5 else 7
	for i in schritte:
		var ort := Vector2(mitte.x, mitte.z) + voraus * VORAUSSCHAU * i / 6.0
		for ecke: Vector2 in [Vector2(-5, -8), Vector2(5, -8), Vector2.ZERO, Vector2(-5, 8), Vector2(5, 8)]:
			var stelle := ort + ecke.rotated(-gier)
			hoechster = maxf(hoechster, gelaende.hoehe(stelle.x, stelle.y))
	return hoechster


## Ein Schritt: waagerecht zum gewünschten Tempo, senkrecht zur gewünschten Höhe der Kufen.
func _bewegen(delta: float, wunsch: Vector2, ziel_hoehe: float) -> void:
	var ort := Vector2(mitte.x, mitte.z)
	var gewollt := tempo.move_toward(zone.bremsen(ort, wunsch), BESCHLEUNIGUNG * delta)
	tempo = tempo.move_toward(zone.bremsen(ort, gewollt), HAERTESTE_BREMSE * delta)
	ort = zone.festhalten(ort + tempo * delta)
	mitte.x = ort.x
	mitte.z = ort.y
	var fehlt := ziel_hoehe - (mitte.y - KUFEN)
	steigtempo = move_toward(steigtempo, clampf(fehlt * 0.6, -SINKEN, STEIGEN), 3.0 * delta)
	mitte.y += steigtempo * delta
	_stellen(delta)


## Dreht das Schiff in Richtung Ziel und stellt es an seinen neuen Ort.
func _stellen(delta: float) -> void:
	_zeit += delta
	var drehung := clampf((_ziel_gier - gier) * 3.0, -DREHTEMPO, DREHTEMPO)
	gier += drehung * delta
	hoehe = maxf(mitte.y - KUFEN - maxf(gelaende.hoehe(mitte.x, mitte.z), Gelaende.WASSER), 0.0)
	bis_zur_grenze = zone.rest(Vector2(mitte.x, mitte.z))
	# In der Luft richtet es sich auf, am Boden liegt es schief.
	raumschiff.neigung.rotation.z = Raumschiff.NEIGUNG * (1.0 - smoothstep(0.0, 2.0, hoehe))
	# Beim Fliegen neigt es sich ein wenig nach vorn und in die Kurve, und beim Schweben schaukelt es sanft.
	var vorwaerts := -tempo.x * sin(gier) - tempo.y * cos(gier)
	var seitwaerts := tempo.x * cos(gier) - tempo.y * sin(gier)
	var ziel := Vector2(_nase - vorwaerts * 0.0022, drehung * 0.05 - seitwaerts * 0.003)
	_nase = 0.0
	_schraeg = _schraeg.lerp(ziel, 1.0 - exp(-2.0 * delta))
	_gesackt = move_toward(_gesackt, 1.0 if sackt_weg else 0.0, 3.0 * delta)
	# Wenn es wieder aufsetzt, steht es auf allen Kufen.
	var schief := _schraeg + WEGSACKEN * _gesackt * smoothstep(0.0, 0.8, hoehe)
	var schaukeln := smoothstep(1.0, 10.0, hoehe)
	var lage := Basis.from_euler(Vector3(
			schief.x + sin(_zeit * 0.7) * 0.004 * schaukeln, gier, schief.y + sin(_zeit * 0.9) * 0.006 * schaukeln))
	var hoch := Vector3.UP * sin(_zeit * 1.1) * 0.12 * schaukeln
	raumschiff.global_transform = Transform3D(lage, mitte + hoch - lage * Raumschiff.MITTE)
