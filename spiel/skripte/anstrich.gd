class_name Anstrich
## Farben und Muster für Wände, Türrahmen und Fensterwände. Gestrichen wird mit dem Farbroller (maler.gd).
## Ein Anstrich ist ein Dictionary wie {"farbe": "Blau", "muster": "Ziegel"}. Leer heißt: wie frisch gebaut.

## Die Farben sind dieselben wie am Kleiderschrank, damit alles zusammenpasst.
const OHNE := "Ohne Farbe"
## Die Reihenfolge ist die Nummer im Shader (lack.gdshader). Neue Muster kommen ans Ende.
const MUSTER: Array[String] = ["Einfarbig", "Streifen", "Bretter", "Ziegel", "Karo", "Punkte"]


static func farben() -> Dictionary[String, Color]:
	return Kleidung.STOFFFARBEN


## Zeigt den Anstrich an einem Bauteil. Nur Flächen mit dem Material wandfarbe.tres ändern sich.
static func zeigen(ding: Node3D, anstrich: Dictionary) -> void:
	var farbe: Color = farben().get(anstrich.get("farbe", OHNE), Color.WHITE)
	# Als Vector4, denn eine Color rechnet der normale Renderer um und der einfache nicht.
	var wert := Vector4(farbe.r, farbe.g, farbe.b, 1.0 if farben().has(anstrich.get("farbe", OHNE)) else 0.0)
	var muster := maxi(MUSTER.find(anstrich.get("muster", MUSTER[0])), 0)
	for bild: MeshInstance3D in ding.find_children("*", "MeshInstance3D", true, false):
		bild.set_instance_shader_parameter("anstrich", wert)
		bild.set_instance_shader_parameter("muster", muster)
