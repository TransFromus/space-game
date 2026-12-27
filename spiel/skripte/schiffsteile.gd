class_name Schiffsteile
## Die sechs verlorenen Teile des Raumschiffs, sortiert nach Reparaturkosten.
## ort ist der ungefähre Fundort (x und z in Metern), das Raumschiff liegt bei 0, 0.

const LISTE: Array[Dictionary] = [
	{"name": "Antenne", "modell": "schiff_antenne", "ort": Vector2(18, -16), "kosten": {"Holz": 40, "Stein": 40}},
	{"name": "Cockpitscheibe", "modell": "schiff_cockpitscheibe", "ort": Vector2(-26, 30), "kosten": {"Holz": 80, "Stein": 80}},
	{"name": "Heckflosse", "modell": "schiff_heckflosse", "ort": Vector2(80, -22), "kosten": {"Holz": 150, "Stein": 150}},
	{"name": "Tragfläche", "modell": "schiff_tragflaeche", "ort": Vector2(-104, 34), "kosten": {"Holz": 250, "Stein": 250}},
	{"name": "Treibstofftank", "modell": "schiff_treibstofftank", "ort": Vector2(20, -125), "kosten": {"Holz": 400, "Stein": 400}},
	{"name": "Triebwerk", "modell": "schiff_triebwerk", "ort": Vector2(-40, 150), "kosten": {"Holz": 600, "Stein": 600}},
]


## Ein einzelnes Teil. Der Nullpunkt liegt unten in der Mitte und nicht wie im Modell am Schiff.
static func einzeln(nummer: int) -> MeshInstance3D:
	var bild := MeshInstance3D.new()
	bild.mesh = Modelle.netz(LISTE[nummer].modell)
	var platz := bild.mesh.get_aabb()
	var mitte := platz.get_center()
	bild.position = -Vector3(mitte.x, platz.position.y, mitte.z)
	return bild
