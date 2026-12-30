class_name Tuertaster
extends Tastenplatte
## Die leuchtende Taste neben einer Tür. Grün heißt: Sie geht sofort auf oder zu. Orange heißt: Erst wird der Druck ausgeglichen.

var hinweis: Callable

var _taste: Taste


func _init(hinweis_: Callable, aktion_: Callable) -> void:
	super()
	hinweis = hinweis_
	var platte := MeshInstance3D.new()
	platte.mesh = Modelle.netz("tuertaster")
	platte.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	platte.layers = Innenraum.EBENE
	# Die Taste zeigt nach oben, die Platte nach vorn. Deshalb liegt die Platte hier auf dem Rücken.
	platte.basis = Basis(Vector3.RIGHT, PI / 2.0)
	platte.position.y = -0.017
	add_child(platte)
	_taste = taste(Vector2.ZERO, Vector2(0.056, 0.056), Farben.MOOS, " ", aktion_)
	_taste.an = true
	aufbauen()


## Setzt den Taster an eine Wand. blick ist die Richtung, in die er schaut, in Grad um die Hochachse (0 ist nach vorn).
func an_die_wand(ort: Vector3, blick: float) -> void:
	basis = Basis(Vector3.UP, deg_to_rad(blick)) * Basis(Vector3.RIGHT, -PI / 2.0)
	position = ort + basis.y * 0.017


func zeigen(farbe: Color, blinkt: bool) -> void:
	if farbe == _taste.farbe and blinkt == _taste.blinkt:
		return
	_taste.farbe = farbe
	_taste.blinkt = blinkt
	auffrischen()


func hinweis_text(_figur: Node3D) -> String:
	return hinweis.call()


## Die ganze Platte zählt, man muss die Taste nicht genau treffen.
func benutzen(_figur: Node3D) -> void:
	_taste.druck = 1.0
	auffrischen()
	_taste.aktion.call()
