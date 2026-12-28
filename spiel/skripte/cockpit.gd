class_name Cockpit
extends Node
## Das Cockpit auf dem Planeten: Man setzt sich in den Pilotensitz, sieht sich um und bedient das Pult.
## In der Lobby gibt es das nicht, dort fliegt lobby.gd das Schiff.

## So weit kann man den Kopf drehen. Weiter sähe man nur die Rückenlehne und die Wand.
const SEITLICH := deg_to_rad(100.0)
const NACH_OBEN := deg_to_rad(35.0)
const NACH_UNTEN := deg_to_rad(-50.0)
## Beim Hinsetzen schaut man leicht nach unten, dann hat man Fenster und Pult im Blick.
const ANFANGSBLICK := deg_to_rad(-13.0)
## Im Sitz ist das Blickfeld etwas enger als beim Laufen. So kann man das Pult besser lesen.
const BLICKFELD := 70.0
## So viele Sekunden braucht die Kamera vom Stehen in den Sitz.
const HINSETZDAUER := 0.7

## Wohin der Kopf zeigt: nach links und nach oben.
var _blick := Vector2.ZERO
## Die Kamera beim Hinsetzen, vom Schiff aus gesehen, und wie viele Sekunden das her ist.
var _davor := Transform3D.IDENTITY
var _seit_hinsetzen: float = 0.0

@onready var spieler: Spieler = $"../Spieler"
@onready var raumschiff: Raumschiff = $"../Raumschiff"
@onready var reparatur: Reparatur = $"../Reparatur"
@onready var pult: Bedienpult = raumschiff.get_node("Neigung/Bedienpult")
@onready var _blickfeld_zu_fuss: float = spieler.kamera.fov


func _ready() -> void:
	pult.steuer = self
	reparatur.geaendert.connect(_pult_stellen)
	_pult_stellen()


## Sitzt gerade jemand im Pilotensitz?
func besetzt() -> bool:
	return spieler.sitz == self


func hinsetzen() -> void:
	if spieler.sitzt() or spieler.traegt_teil:
		return
	_davor = _schiffslage().affine_inverse() * spieler.kopf.global_transform
	_seit_hinsetzen = 0.0
	_blick = Vector2(0.0, ANFANGSBLICK)
	spieler.hinsetzen(self)
	Klang.spielen("holz_nachlegen", 0.8)
	_pult_stellen()


func aufstehen() -> void:
	if not besetzt() or not darf_aufstehen():
		return
	spieler.kamera.fov = _blickfeld_zu_fuss
	spieler.aufstehen(standplatz())
	Klang.spielen("holz_nachlegen", 0.8)
	_pult_stellen()


func darf_aufstehen() -> bool:
	return true


## Hinter dem Sitz, mit Blick zum Pult. Hier steht man nach dem Aufstehen und nach dem Laden eines Spielstands.
func standplatz() -> Transform3D:
	return Transform3D(Basis(Vector3.UP, raumschiff.global_rotation.y), raumschiff.neigung.global_transform * Innenraum.HINTER_DEM_SITZ)


## Die Stelle am Boden unter dem Sitz.
func platz() -> Vector3:
	return raumschiff.neigung.global_transform * Vector3(Innenraum.AUGEN_IM_SITZ.x, 0.0, Innenraum.AUGEN_IM_SITZ.z)


func umsehen(maus: Vector2) -> void:
	_blick.x = clampf(_blick.x - maus.x, -SEITLICH, SEITLICH)
	_blick.y = clampf(_blick.y - maus.y, NACH_UNTEN, NACH_OBEN)


## Wo die Kamera gerade ist. Sie sitzt am Schiff fest und macht jede Bewegung mit.
func augen() -> Transform3D:
	var im_schiff := Transform3D(Basis.from_euler(Vector3(_blick.y, _blick.x, 0.0)), Innenraum.AUGEN_IM_SITZ)
	if _seit_hinsetzen < HINSETZDAUER:
		im_schiff = _davor.interpolate_with(im_schiff, smoothstep(0.0, 1.0, _seit_hinsetzen / HINSETZDAUER))
	return _schiffslage() * im_schiff


func _schiffslage() -> Transform3D:
	return raumschiff.neigung.get_global_transform_interpolated()


func _process(delta: float) -> void:
	if besetzt() and _seit_hinsetzen < HINSETZDAUER:
		_seit_hinsetzen += delta
		spieler.kamera.fov = lerpf(_blickfeld_zu_fuss, BLICKFELD, smoothstep(0.0, 1.0, _seit_hinsetzen / HINSETZDAUER))


## Die Taste zum Benutzen: Sieht man einen Knopf an, drückt sie ihn, sonst steht man auf.
func benutzen() -> void:
	if not druecken():
		aufstehen()


## Drückt den angesehenen Knopf. Gibt false zurück, wenn man keinen ansieht.
func druecken() -> bool:
	var knopf := spieler.angesehenes() as Cockpitknopf
	if knopf:
		pult.druecken(knopf)
	return knopf != null


## Das Pult meldet, dass ein freier Knopf gedrückt wurde.
func gedrueckt(knopf: Cockpitknopf) -> void:
	if knopf == pult.starten:
		aufstehen()
		$"../Abflug".starten()


func sitz_hinweis() -> String:
	return "{benutzen}: in den Pilotensitz setzen"


## Text für die Anzeige, solange man sitzt.
func hinweis() -> String:
	var knopf := spieler.angesehenes() as Cockpitknopf
	return knopf.hinweis_text(spieler) if knopf else ""


## Steht rechts unten.
func tasten_text() -> String:
	return "Maus: umsehen\n{abbauen} oder {benutzen}: Knopf drücken\n{benutzen}: aufstehen"


func ziel_text() -> String:
	return "Drück auf dem Pult den Knopf, der orange leuchtet" if reparatur.fertig() else "Baue erst alle Schiffsteile ein"


## Stellt Knöpfe und Bildschirm so ein, wie es zum aktuellen Schritt passt.
func _pult_stellen() -> void:
	var fehlen := reparatur.zustand.size() - reparatur.anzahl("eingebaut")
	if fehlen > 0:
		pult.starten.stellen("Triebwerke\nstarten", Cockpitknopf.Licht.AUS, "", "Gesperrt: Es fehlen noch %d Schiffsteile" % fehlen)
	else:
		pult.starten.stellen("Triebwerke\nstarten", Cockpitknopf.Licht.FREI, "Triebwerke starten")
	pult.abheben.stellen("Abheben", Cockpitknopf.Licht.AUS, "", "Gesperrt: Erst die Triebwerke starten")
	pult.rundflug.stellen("Rundflug", Cockpitknopf.Licht.AUS, "", "Gesperrt: Erst abheben")
	pult.orbit.stellen("In den\nOrbit", Cockpitknopf.Licht.AUS, "", "Gesperrt: Erst abheben")
	pult.anzeige.zeigen("Bereitschaft", "Triebwerke aus" if fehlen == 0 else "Es fehlen %d Teile" % fehlen,
			Cockpitanzeige.Art.RUHE, 0.0, 0.0, -1.0, -1.0)
