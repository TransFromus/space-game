class_name Rohstoff
extends StaticBody3D
## Etwas zum Sammeln, zum Beispiel ein Baum oder ein Stein.

## Name im Inventar, also "Holz" oder "Stein".
@export var art: String = "Holz"
## Wie oft man hier sammeln kann, bevor nichts mehr übrig ist.
@export var vorrat: int = 3


## Nimmt ein Stück weg. Gibt false zurück, wenn schon alles abgebaut ist.
func abbauen() -> bool:
	if vorrat <= 0:
		return false
	vorrat -= 1
	if vorrat == 0:
		queue_free()
	else:
		# Nur das Aussehen schrumpft, damit man sieht, dass etwas fehlt.
		$Netz.scale *= 0.85
	return true
