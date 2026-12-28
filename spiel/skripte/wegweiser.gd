class_name Wegweiser
extends MultiMeshInstance3D
## Eine Spur aus leuchtenden Punkten am Boden, die zum Raumschiff führt.

signal gestartet

const PUNKTE := 26
const ABSTAND := 2.2
## So viele Sekunden bleibt die Spur zu sehen.
const DAUER := 25.0
## Näher als so viele Meter am Raumschiff braucht man sie nicht mehr.
const ANGEKOMMEN := 7.0

var _rest: float = 0.0
var _zeit: float = 0.0

@onready var spieler: Spieler = $"../Spieler"


func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Farben.LUFT.lightened(0.3)
	var kugel := SphereMesh.new()
	kugel.radius = 0.16
	kugel.height = 0.32
	kugel.radial_segments = 8
	kugel.rings = 4
	kugel.material = material
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = kugel
	multimesh.instance_count = PUNKTE
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	top_level = true
	# Die Punkte bewegen sich, die Hülle für die Sichtprüfung wäre sonst veraltet.
	custom_aabb = AABB(Vector3(-400, -50, -400), Vector3(800, 200, 800))
	ausblenden()


func zeigen() -> void:
	var war_an := visible
	_rest = DAUER
	visible = true
	set_process(true)
	_process(0.0)
	# Wer schon am Schiff steht, braucht keinen Weg. Dann ist er gleich wieder aus.
	if visible and not war_an:
		gestartet.emit()


func ausblenden() -> void:
	_rest = 0.0
	visible = false
	set_process(false)


func _process(delta: float) -> void:
	_rest -= delta
	_zeit += delta
	var start := spieler.global_position
	var weg := spieler.startpunkt.origin - start
	weg.y = 0.0
	if _rest <= 0.0 or weg.length() < ANGEKOMMEN:
		ausblenden()
		return
	var richtung := weg.normalized()
	for i in PUNKTE:
		# Die Punkte wandern langsam in Richtung Raumschiff.
		var meter := 2.0 + (i + fmod(_zeit * 1.2, 1.0)) * ABSTAND
		var ort := start + richtung * minf(meter, weg.length())
		ort.y = maxf(spieler.gelaende.hoehe(ort.x, ort.z), Gelaende.WASSER) + 0.55
		var groesse := clampf(0.7 + float(i) / PUNKTE * 1.3, 0.7, 2.0) * minf(_rest, 1.0)
		multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * maxf(groesse, 0.01)), ort))
