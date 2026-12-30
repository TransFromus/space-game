class_name Kartenmodell
extends Node3D
## Die Insel als kleines Modell für die Karte: Land, Wasser und ein runder Sockel. Alles darauf hat dieselben Maße wie die Welt,
## nur die Höhen sind etwas übertrieben, sonst sähe die Insel fast flach aus.

const UEBERHOEHT := 1.6
## So weit reicht das Wasser um die Insel, in Metern.
const RADIUS := 330.0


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
	var meer := StandardMaterial3D.new()
	meer.albedo_color = Color(0.36, 0.66, 0.68)
	meer.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	_stellen(_scheibe(RADIUS, RADIUS, 0.4), meer, -0.2)
	# Der Sockel ist rundum und unten geschlossen und steht etwas über, wie der Rand eines Tabletts.
	var holz := StandardMaterial3D.new()
	holz.albedo_color = Farben.TINTE_HELL
	holz.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	_stellen(_scheibe(RADIUS + 7.0, RADIUS + 1.0, 13.0), holz, -6.7)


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
