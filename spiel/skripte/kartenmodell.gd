class_name Kartenmodell
extends Node3D
## Die Insel als kleines Modell für die Karte: Land, Wasser, ein runder Sockel, die Bäume und die Absturzstelle.
## Alles hat dieselben Maße wie die Welt, nur die Höhen sind etwas übertrieben, sonst sähe die Insel fast flach aus.
##
## Hier steht nur, was ein eigenes Modell hat. Keine Platzhalter aufstellen: Bis Nachtrag 10 war alles Gebaute ein weißer Würfel.

const UEBERHOEHT := 1.6
## So weit reicht das Wasser um die Insel, in Metern.
const RADIUS := 330.0
## Dieselbe Farbe wie der Fels in boden.gdshaderinc.
const FELS := Color(0.62, 0.56, 0.56)
## Das Raumschiff ist auf der Karte größer als in echt, sonst wäre es von Weitem nur ein Punkt: ganz nah so viel, ganz weit so viel.
const SCHIFF_NAH := 1.1
const SCHIFF_WEIT := 2.7
## Der feste Punkt dabei: am Boden unter der Mitte des Schiffs.
const KIEL := Vector3(0, -0.6, Raumschiff.MITTE.z)

## Das Raumschiff mit seinen Teilen, und was an der Absturzstelle herumliegt. Beides sitzt an seinem Platz auf der Insel und
## wird nur im Ganzen größer.
var _schiff := Node3D.new()
var _absturzstelle := Node3D.new()
## Die Bilder der Schiffsteile in der Reihenfolge von schiffsteile.gd.
var _teile: Array[MeshInstance3D] = []
## Teile, die beim Schiff bereitliegen.
var _abgelegt := Node3D.new()
var _baeume := MultiMeshInstance3D.new()
var _baumstoff := ShaderMaterial.new()
var _geist := ShaderMaterial.new()
var _raumschiff: Raumschiff
## An jeder Höhle entweder glatter Fels oder, sobald man sie entdeckt hat, ihr Tor. In der Reihenfolge von Hoehlen.lage.
var _deckel: Array[MeshInstance3D] = []
var _tore: Array[MeshInstance3D] = []


func _init() -> void:
	scale.y = UEBERHOEHT
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


## Land, Wasser und Sockel bleiben gleich und werden nur einmal gebaut, das Raumschiff und was am Startplatz liegt genauso.
func bauen(gelaende: Gelaende, raumschiff: Raumschiff, startplatz: Startplatz) -> void:
	# Der Boden der Welt ist ein Viereck und reicht bis zum Meeresgrund. Auf der Karte endet er am Wasser (karte.gdshader),
	# sonst schaut er unten aus dem runden Sockel heraus.
	var boden: ShaderMaterial = gelaende.get_node("Netz").material_override.duplicate()
	boden.shader = preload("res://shader/karte.gdshader")
	for stueck: MeshInstance3D in gelaende.get_node("Netz").get_children():
		_stellen(stueck.mesh, boden)
	# An den Höhlen hat der Boden Löcher. Ohne Deckel oder Tor sieht man dort das Wasser darunter.
	for eintrag in Hoehlen.lage:
		_deckel.append(_stellen(_flaechen(gelaende.deckel(eintrag)), _stoff(FELS)))
		_tore.append(_bild(Modelle.netz("hoehle_%s_tor" % eintrag.form)))
		_tore[-1].transform = Hoehlen.platz(eintrag)
		_tore[-1].add_child(Hoehle.dunkelheit())
		add_child(_tore[-1])
	var meer := ShaderMaterial.new()
	meer.shader = preload("res://shader/kartenwasser.gdshader")
	for wert: String in ["hoehen", "kartenbreite"]:
		meer.set_shader_parameter(wert, gelaende.get_node("Wasser").material_override.get_shader_parameter(wert))
	_stellen(_scheibe(RADIUS, RADIUS, 0.4), meer, -0.2)
	# Der Sockel ist rundum und unten geschlossen und steht etwas über, wie der Rand eines Tabletts.
	_stellen(_scheibe(RADIUS + 7.0, RADIUS + 1.0, 13.0), _stoff(Farben.TINTE_HELL), -6.7)
	_baeume_vorbereiten()
	_raumschiff = raumschiff
	_schiff_bauen()
	_absturzstelle_bauen(startplatz)


## Was sich seit dem letzten Öffnen geändert haben kann: gefällte Bäume, entdeckte Höhlen, die Schiffsteile, und beim Rundflug
## der Ort des Schiffs.
func auffrischen(rohstoffe: Array[Node], reparatur: Reparatur, schiffsteile: Array[Node]) -> void:
	var orte := PackedVector3Array()
	for rohstoff: Rohstoff in rohstoffe:
		if rohstoff.art == "Holz" and rohstoff.uebrig > 0.0:
			orte.append(rohstoff.global_position + Vector3.UP * 2.0)
	_baeume.multimesh.instance_count = orte.size()
	for i in orte.size():
		_baeume.multimesh.set_instance_transform(i, Transform3D(Basis.IDENTITY, orte[i]))
	_schiff.position = _raumschiff.global_transform * KIEL
	_schiff.rotation.y = _raumschiff.global_rotation.y
	for i in _tore.size():
		_tore[i].visible = Hoehlen.lage[i].entdeckt > 0
		_deckel[i].visible = not _tore[i].visible
	# Eingebaute Teile sehen aus wie in echt, fehlende sind nur blass zu ahnen.
	for i in _teile.size():
		_teile[i].material_override = null if reparatur.zustand[i] == "eingebaut" else _geist
	for kind in _abgelegt.get_children():
		kind.free()
	for teil: Schiffsteil in schiffsteile:
		if teil.liegt_bereit():
			_dazulegen(Schiffsteile.einzeln(teil.nummer), teil.global_transform, _abgelegt)


## Je weiter die Kamera weg ist, desto größer steht das Schiff auf der Insel. So erkennt man es immer.
func entfernung_melden(abstand: float) -> void:
	var gross := lerpf(SCHIFF_NAH, SCHIFF_WEIT, smoothstep(60.0, 560.0, abstand))
	_schiff.scale = Vector3(gross, gross / UEBERHOEHT, gross)
	_absturzstelle.scale = _schiff.scale
	_baumstoff.set_shader_parameter("halbe_laenge", 9.0 * gross)
	_baumstoff.set_shader_parameter("umkreis", 11.0 * gross)


## Ein Punkt über dem Schiff in Metern auf der Insel. Dort sitzt sein Zeichen.
func ueber_dem_schiff() -> Vector3:
	return _schiff.position + Vector3.UP * 7.0 * _schiff.scale.y


func _baeume_vorbereiten() -> void:
	var krone := CylinderMesh.new()
	krone.top_radius = 0.0
	krone.bottom_radius = 2.6
	krone.height = 5.5
	krone.radial_segments = 5
	krone.rings = 1
	_baeume.multimesh = MultiMesh.new()
	_baeume.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_baeume.multimesh.mesh = krone
	_baumstoff.shader = preload("res://shader/kartenbaum.gdshader")
	_baeume.material_override = _baumstoff
	add_child(_baeume)


func _schiff_bauen() -> void:
	add_child(_schiff)
	_geist.shader = preload("res://shader/kartengeist.gdshader")
	for modell: String in ["schiff_rumpf", "schiff_rampe"]:
		_schiff.add_child(_bild(Modelle.netz(modell)))
	for teil in Schiffsteile.LISTE:
		_teile.append(_bild(Modelle.netz(teil.modell)))
		_schiff.add_child(_teile[-1])
	for bild: MeshInstance3D in _schiff.get_children():
		bild.transform = Transform3D(Basis(Vector3.BACK, Raumschiff.NEIGUNG), -KIEL)


func _absturzstelle_bauen(startplatz: Startplatz) -> void:
	add_child(_absturzstelle)
	_absturzstelle.position = _raumschiff.global_transform * KIEL
	_baumstoff.set_shader_parameter("schiff", Vector2(_absturzstelle.position.x, _absturzstelle.position.z))
	for ding: Node3D in startplatz.get_children():
		_dazulegen(_bild((ding.get_child(0) as MeshInstance3D).mesh), ding.global_transform, _absturzstelle)
	_absturzstelle.add_child(_abgelegt)


## Legt etwas an die Absturzstelle. lage ist sein Platz in der Welt.
func _dazulegen(ding: Node3D, lage: Transform3D, wohin: Node3D) -> void:
	lage.origin -= _absturzstelle.position
	ding.transform = lage * ding.transform
	wohin.add_child(ding)


static func _bild(netz: Mesh) -> MeshInstance3D:
	var bild := MeshInstance3D.new()
	bild.mesh = netz
	return bild


func _stellen(netz: Mesh, stoff: Material, hoehe: float = 0.0) -> MeshInstance3D:
	var bild := _bild(netz)
	bild.material_override = stoff
	bild.position.y = hoehe
	add_child(bild)
	return bild


static func _scheibe(oben: float, unten: float, dicke: float) -> CylinderMesh:
	var scheibe := CylinderMesh.new()
	scheibe.top_radius = oben
	scheibe.bottom_radius = unten
	scheibe.height = dicke
	scheibe.radial_segments = 128
	scheibe.rings = 1
	return scheibe


static func _stoff(farbe: Color) -> StandardMaterial3D:
	var stoff := StandardMaterial3D.new()
	stoff.albedo_color = farbe
	stoff.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	return stoff


## Ein Netz aus einzelnen Dreiecken, jedes mit seiner eigenen Richtung.
static func _flaechen(punkte: PackedVector3Array) -> ArrayMesh:
	var bauer := SurfaceTool.new()
	bauer.begin(Mesh.PRIMITIVE_TRIANGLES)
	for punkt in punkte:
		bauer.add_vertex(punkt)
	bauer.generate_normals()
	return bauer.commit()
