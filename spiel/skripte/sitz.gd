class_name Sitz
extends Node
## Ein Platz im Schiff, auf dem die Figur sitzt oder liegt. Solange sie dort ist, läuft sie nicht, und der Platz bestimmt,
## wo die Kamera ist und wohin sie schaut. Der Pilotensitz auf dem Planeten ist cockpit.gd, alle anderen sind sitzplatz.gd.

## So viele Sekunden braucht die Kamera vom Stehen in den Sitz.
const HINSETZDAUER := 0.7

## Wohin der Kopf zeigt: nach links und nach oben.
var _blick := Vector2.ZERO
## Die Kamera beim Hinsetzen, vom Schiff aus gesehen, und wie viele Sekunden das her ist.
var _davor := Transform3D.IDENTITY
var _seit_hinsetzen: float = 0.0


## Das Schiff, zu dem der Platz gehört. Es darf sich bewegen, der Platz bewegt sich mit.
func _schiff() -> Node3D:
	return null


## Wo die Augen gerade sind und wohin sie schauen, vom Schiff aus gesehen.
func _augen_im_schiff() -> Transform3D:
	return Transform3D.IDENTITY


## Wo die Kamera gerade ist. Sie sitzt am Schiff fest und macht jede Bewegung mit.
func augen() -> Transform3D:
	return _schiff().get_global_transform_interpolated() * _augen_im_schiff()


## Von wo aus man auf die Tasten schaut. Im Flug hinkt die Kamera etwas hinterher, deshalb zählt hier, wo das Schiff wirklich ist.
func auge() -> Transform3D:
	return _schiff().global_transform * _augen_im_schiff()


## Merkt sich, wo der Kopf beim Hinsetzen ist.
func _hinsetzen_beginnen(kopf: Node3D, blick: Vector2) -> void:
	_davor = _schiff().get_global_transform_interpolated().affine_inverse() * kopf.global_transform
	_seit_hinsetzen = 0.0
	_blick = blick


## In der ersten Zeit gleitet die Kamera vom Stehen zu ihrem Ziel im Sitz.
func _hingleiten(ziel: Transform3D) -> Transform3D:
	if _seit_hinsetzen >= HINSETZDAUER:
		return ziel
	return _davor.interpolate_with(ziel, smoothstep(0.0, 1.0, _seit_hinsetzen / HINSETZDAUER))


# Was jeder Platz selbst weiß

## Neben dem Platz. Hier steht man nach dem Aufstehen, und nach dem Laden eines Spielstands, den man im Sitzen gespeichert hat.
func standplatz() -> Transform3D:
	return Transform3D.IDENTITY


## Die Stelle am Boden unter dem Platz. Dort ist die Figur, solange sie sitzt.
func platz() -> Vector3:
	return Vector3.ZERO


## Die Maus bewegt sich um so viel, in Radiant.
func umsehen(_maus: Vector2) -> void:
	pass


## Die Taste zum Benutzen.
func benutzen() -> void:
	pass


## Die Taste zum Abbauen. Gibt false zurück, wenn es hier nichts zu drücken gibt.
func druecken() -> bool:
	return false


## Bringt alles sofort in den Zustand vor dem Hinsetzen, zum Beispiel wenn man stirbt.
func zuruecksetzen() -> void:
	pass


## Der Schalter oder die Platte mit der Taste, die man gerade ansieht, oder null.
func angesehenes_teil() -> Node:
	return null


## Text in der Bildmitte.
func hinweis() -> String:
	return ""


## Das Ziel oben im Bild. Leer heißt: Es bleibt, wie es ist.
func ziel_text() -> String:
	return ""


## Welche Tasten man hier hat. Das steht rechts unten.
func tasten_text() -> String:
	return ""
