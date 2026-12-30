class_name Lampenfeld
extends Tastenplatte
## Kleine runde Lampen im Cockpit: neben Schaltern, Regler und Hebel auf dem Pult und auf dem Steuerhorn. Drücken kann man sie
## nicht, sie zeigen nur, was gerade eingestellt ist. Strom, Schein und Aufwachen haben sie von den Tasten.


func _init(strom_: Cockpitstrom) -> void:
	super()
	strom = strom_
	modell = "leuchte"
	# Der Blick geht durch sie hindurch auf den Schalter.
	collision_layer = 0


## ort ist die Mitte ihrer Unterseite.
func lampe(ort: Vector3, breite: float, farbe: Color) -> Taste:
	var neu := taste(Vector2(ort.x, ort.z), Vector2.ONE * breite, farbe, "", Callable())
	neu.hoehe = ort.y
	return neu
