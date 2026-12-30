class_name Hoehle
extends StaticBody3D
## Eine einzelne Höhle: das Felsentor am Hang, der Raum dahinter und vielleicht ein See.
## Der Nullpunkt liegt in der Mitte der Schwelle, nach -Z geht es in den Berg. Modelle und Maße: werkzeuge/hoehlen.py.

## Weiter weg zeichnet das Spiel nur noch das Tor und dahinter eine schwarze Fläche.
const SICHTWEITE := 80.0
## Aus dieser Nähe erkennt man, dass dort eine Höhle ist.
const ERKANNT := 40.0
## Die acht Richtungen, die in hoehlenplan.gd unter weg stehen (x und z).
const SEITEN: Array[Vector2] = [
	Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(1, -1), Vector2(0, -1), Vector2(-1, -1), Vector2(-1, 0), Vector2(-1, 1),
]

## Ihr Eintrag in Hoehlen.lage.
var eintrag: Dictionary
var form: String
var plan: Dictionary
## Was an jeder Erzstelle wächst, "Eisen" oder "Kohle".
var erze: Array


func _init(eintrag_: Dictionary) -> void:
	eintrag = eintrag_
	form = eintrag.form
	erze = eintrag.erze
	plan = Hoehlenplan.LISTE[form]
	transform = Hoehlen.platz(eintrag)
	add_to_group("hoehlen")


func _ready() -> void:
	var tor := _teil("hoehle_%s_tor" % form)
	var raum := _teil("hoehle_" + form)
	raum.layers = Hoehlen.EBENE
	# Gemessen wird bis zur Mitte des Raums, die liegt weiter hinten als das Tor.
	raum.visibility_range_end = SICHTWEITE + 30.0
	var dunkel := dunkelheit()
	dunkel.visibility_range_begin = SICHTWEITE
	add_child(dunkel)
	tor.name = "Tor"
	raum.name = "Raum"


## Eine schwarze Fläche hinter dem Tor. Von Weitem und auf der Karte steht sie dort statt des ganzen Raums.
static func dunkelheit() -> MeshInstance3D:
	var dunkel := MeshInstance3D.new()
	var flaeche := QuadMesh.new()
	flaeche.size = Vector2(5.0, 4.6)
	dunkel.mesh = flaeche
	dunkel.position = Vector3(0, 1.9, -3.95)
	dunkel.material_override = StandardMaterial3D.new()
	dunkel.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dunkel.material_override.albedo_color = Color(0.05, 0.042, 0.052)
	dunkel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return dunkel


## Zeigt ein Modell und macht seinen Fels fest. Wasser und Lichtstrahl sind weitere Flächen und bleiben durchlässig.
func _teil(modell: String) -> MeshInstance3D:
	var bild := MeshInstance3D.new()
	bild.mesh = Modelle.netz(modell)
	add_child(bild)
	var kollision := CollisionShape3D.new()
	kollision.shape = _fels(bild.mesh)
	add_child(kollision)
	return bild


## Das lose Geröll am Boden ist mit einer 10 in UV2 gekennzeichnet (werkzeuge/hoehlen.py). Darüber läuft man hinweg.
static func _fels(netz: Mesh) -> ConcavePolygonShape3D:
	var felder := netz.surface_get_arrays(0)
	var punkte: PackedVector3Array = felder[Mesh.ARRAY_VERTEX]
	var zeichen: PackedVector2Array = felder[Mesh.ARRAY_TEX_UV2]
	var flaechen := PackedVector3Array()
	for ecke: int in felder[Mesh.ARRAY_INDEX]:
		if zeichen[ecke].y < 9.5:
			flaechen.append(punkte[ecke])
	var fels := ConcavePolygonShape3D.new()
	fels.set_faces(flaechen)
	return fels


## Liegt dieser Ort in der Höhle? Der Platz vor der Schwelle zählt nicht dazu.
func enthaelt(ort: Vector3) -> bool:
	var hier := to_local(ort)
	if hier.z > -0.5 or hier.y < -4.0 or hier.y > 9.0:
		return false
	return _zeichen(hier) != -1 and hier.y < _decke(hier)


## Schaut der Spieler von vorn auf den Eingang, ohne dass etwas davor steht? Im Fahrzeug zählt die Kamera dahinter.
func zu_sehen(spieler: Spieler) -> bool:
	var kamera := spieler.fahrzeug.kamera if spieler.fahrzeug else spieler.kamera
	var augen := kamera.global_position
	var tor := to_global(Vector3(0, 1.6, 0))
	if augen.distance_to(tor) > ERKANNT or to_local(augen).z < 1.0 or -kamera.global_basis.z.dot(augen.direction_to(tor)) < 0.8:
		return false
	var blick := PhysicsRayQueryParameters3D.create(augen, tor)
	blick.exclude = [spieler.get_rid()]
	if spieler.fahrzeug:
		blick.exclude += [spieler.fahrzeug.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(blick).is_empty()


## Wie tief man drinnen ist: 0 an der Schwelle, 1 ab sechs Metern dahinter.
func tiefe(ort: Vector3) -> float:
	return smoothstep(1.0, 6.0, -to_local(ort).z)


## Wie viel Tageslicht hier noch ankommt, von 0 bis 1.
func tageslicht(ort: Vector3) -> float:
	var hier := to_local(ort)
	var unten := Vector2(hier.x, hier.z).floor()
	var anteil := Vector2(hier.x, hier.z) - unten
	var summe := 0.0
	for ecke: Vector2 in [Vector2.ZERO, Vector2.RIGHT, Vector2.DOWN, Vector2.ONE]:
		var stufe := maxi(_zeichen(Vector3(unten.x + ecke.x, 0, unten.y + ecke.y)), 0) / 35.0
		summe += stufe * stufe * (1.0 - absf(anteil.x - ecke.x)) * (1.0 - absf(anteil.y - ecke.y))
	return summe


## Die Lichtstufe des Quadratmeters an dieser Stelle (0 bis 35), oder -1 außerhalb des Plans.
func _zeichen(hier: Vector3) -> int:
	var spalte := roundi(hier.x) - int(plan.ecke.x)
	var zeile := roundi(hier.z) - int(plan.ecke.y)
	if zeile < 0 or zeile >= plan.licht.size() or spalte < 0 or spalte >= plan.licht[0].length():
		return -1
	return "0123456789abcdefghijklmnopqrstuvwxyz".find(plan.licht[zeile][spalte])


## So hoch reicht der Raum hier höchstens.
func _decke(hier: Vector3) -> float:
	if hier.z > -5.0:
		return 3.8 if absf(hier.x) < 2.6 else -1.0
	var hoch := -1.0
	for punkt: Vector3 in plan.decke:
		if absf(punkt.x - hier.x) <= 1.0 and absf(punkt.y - hier.z) <= 1.0:
			hoch = maxf(hoch, punkt.z)
	return hoch


## Wie hoch das Wasser an diesem Ort steht. Ohne See liegt es unendlich tief.
func wasserspiegel(ort: Vector3) -> float:
	if not plan.has("see"):
		return -INF
	var hier := to_local(ort)
	var weg: Vector2 = (Vector2(hier.x, hier.z) - plan.see.mitte) / plan.see.weite
	return global_position.y + plan.see.spiegel if weg.length() < 1.15 else -INF


## Eine Erzstelle in Weltkoordinaten.
func stelle(nummer: int) -> Vector3:
	return global_transform * (plan.stellen[nummer] as Vector3)


## Der Weg von hier bis vor den Eingang, als Punkte am Boden im Abstand von etwa einem halben Meter.
func weg_hinaus(ort: Vector3) -> PackedVector3Array:
	var hier := to_local(ort)
	var weg := PackedVector3Array([hier])
	# Gerechnet wird in halben Metern. Dicht an der Wand steht nichts im Plan, dann zählt das nächste Feld daneben.
	var feld := _naechstes_feld(Vector2(hier.x, hier.z) * 2.0)
	for schritt in 160:
		weg.append(Vector3(feld.x / 2.0, bodenhoehe(global_transform * Vector3(feld.x / 2.0, weg[-1].y, feld.y / 2.0)) - position.y, feld.y / 2.0))
		var seite := _weiter(feld)
		if seite < 0:
			break
		feld += SEITEN[seite]
	weg.append(Vector3(0, 0, 5))
	# Die Ecken des Rasters etwas glätten.
	var glatt := weg.duplicate()
	for i in range(1, weg.size() - 1):
		glatt[i] = (weg[i - 1] + weg[i] + weg[i + 1]) / 3.0
	return global_transform * glatt


## Das nächste Feld, von dem aus der Plan einen Weg kennt, höchstens zwei Meter entfernt.
func _naechstes_feld(genau: Vector2) -> Vector2:
	var bestes := genau.round()
	var weite := INF
	for x in range(-4, 5):
		for z in range(-4, 5):
			var feld := genau.round() + Vector2(x, z)
			if feld.distance_to(genau) < weite and _weiter(feld) >= 0:
				bestes = feld
				weite = feld.distance_to(genau)
	return bestes


func _weiter(feld: Vector2) -> int:
	var spalte := int(feld.x) - int(plan.ecke.x) * 2
	var zeile := int(feld.y) - int(plan.ecke.y) * 2
	if zeile < 0 or zeile >= plan.weg.size() or spalte < 0 or spalte >= plan.weg[0].length():
		return -1
	return "01234567".find(plan.weg[zeile][spalte])


## Wie hoch der Boden unter diesem Ort ist, in Weltkoordinaten. Findet sich keiner, bleibt es bei der Höhe des Orts.
func bodenhoehe(ort: Vector3) -> float:
	var frage := PhysicsRayQueryParameters3D.create(ort + Vector3.UP * 1.2, ort + Vector3.DOWN * 1.5)
	frage.hit_back_faces = false
	var treffer := get_world_3d().direct_space_state.intersect_ray(frage)
	return treffer.position.y if treffer and treffer.collider == self else ort.y
