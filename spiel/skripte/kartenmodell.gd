class_name Kartenmodell
extends Node3D
## Die Insel als kleines Modell für die Karte: Land, Wasser und ein runder Sockel. Alles darauf hat dieselben Maße wie die Welt,
## nur die Höhen sind etwas übertrieben, sonst sähe die Insel fast flach aus.

const UEBERHOEHT := 1.6
## So weit reicht das Wasser um die Insel, in Metern.
const RADIUS := 330.0
## Dieselbe Farbe wie der Fels in boden.gdshaderinc.
const FELS := Color(0.62, 0.56, 0.56)


func _init() -> void:
	scale.y = UEBERHOEHT
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


## Land, Wasser und Sockel bleiben gleich und werden nur einmal gebaut.
func bauen(gelaende: Gelaende) -> void:
	# Der Boden der Welt ist ein Viereck und reicht bis zum Meeresgrund. Auf der Karte endet er am Wasser (karte.gdshader),
	# sonst schaut er unten aus dem runden Sockel heraus.
	var boden: ShaderMaterial = gelaende.get_node("Netz").material_override.duplicate()
	boden.shader = preload("res://shader/karte.gdshader")
	for stueck: MeshInstance3D in gelaende.get_node("Netz").get_children():
		_stellen(stueck.mesh, boden)
	# An den Höhlen hat der Boden Löcher, durch die man von oben das Wasser sieht.
	for eintrag in Hoehlen.lage:
		_stellen(_flaechen(gelaende.deckel(eintrag)), _stoff(FELS))
	var meer := ShaderMaterial.new()
	meer.shader = preload("res://shader/kartenwasser.gdshader")
	for wert: String in ["hoehen", "kartenbreite"]:
		meer.set_shader_parameter(wert, gelaende.get_node("Wasser").material_override.get_shader_parameter(wert))
	_stellen(_scheibe(RADIUS, RADIUS, 0.4), meer, -0.2)
	# Der Sockel ist rundum und unten geschlossen und steht etwas über, wie der Rand eines Tabletts.
	_stellen(_scheibe(RADIUS + 7.0, RADIUS + 1.0, 13.0), _stoff(Farben.TINTE_HELL), -6.7)


func _stellen(netz: Mesh, stoff: Material, hoehe: float = 0.0) -> MeshInstance3D:
	var bild := MeshInstance3D.new()
	bild.mesh = netz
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
