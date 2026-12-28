class_name Wegweiser
extends MultiMeshInstance3D
## Eine Spur aus leuchtenden Punkten am Boden, die zum Raumschiff führt. In einer Höhle führt sie erst zum Ausgang.

signal gestartet

const PUNKTE := 26
const ABSTAND := 2.2
## So viele Sekunden bleibt die Spur zu sehen.
const DAUER := 25.0
## Näher als so viele Meter am Raumschiff braucht man sie nicht mehr.
const ANGEKOMMEN := 7.0

var _rest: float = 0.0
var _zeit: float = 0.0
## Der Weg aus der Höhle heraus und am Felsentor vorbei. Ab der Stelle _draussen_ab liegt er auf der Wiese.
var _hinaus := PackedVector3Array()
var _draussen_ab: int = 0
## Hier stand der Spieler, als der Weg berechnet wurde.
var _gerechnet_ab := Vector3.INF

@onready var spieler: Spieler = $"../Spieler"
@onready var hoehlen: Hoehlen = get_node_or_null("../Hoehlen")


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
	var schiff := Vector2(spieler.startpunkt.origin.x, spieler.startpunkt.origin.z)
	if _rest <= 0.0 or schiff.distance_to(Vector2(spieler.global_position.x, spieler.global_position.z)) < ANGEKOMMEN:
		ausblenden()
		return
	_ausgang_suchen()
	# Von einer Stelle zur nächsten: erst der Weg aus der Höhle, dann geradeaus zum Raumschiff.
	var stellen := _hinaus.duplicate()
	stellen.append(spieler.startpunkt.origin)
	stellen[0] = spieler.global_position
	var stelle := 0
	var bis_hier := 0.0
	for i in PUNKTE:
		# Die Punkte wandern langsam in Richtung Raumschiff.
		var meter := 2.0 + (i + fmod(_zeit * 1.2, 1.0)) * ABSTAND
		var stueck := _flach(stellen[stelle], stellen[stelle + 1])
		while meter > bis_hier + stueck and stelle < stellen.size() - 2:
			bis_hier += stueck
			stelle += 1
			stueck = _flach(stellen[stelle], stellen[stelle + 1])
		var ort := stellen[stelle].lerp(stellen[stelle + 1], clampf((meter - bis_hier) / maxf(stueck, 0.01), 0.0, 1.0))
		if stelle >= _draussen_ab:
			ort.y = maxf(spieler.gelaende.hoehe(ort.x, ort.z), Gelaende.WASSER)
		ort.y += 0.55
		var groesse := clampf(0.7 + float(i) / PUNKTE * 1.3, 0.7, 2.0) * minf(_rest, 1.0)
		multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * maxf(groesse, 0.01)), ort))


func _flach(von: Vector3, bis: Vector3) -> float:
	return Vector2(von.x - bis.x, von.z - bis.z).length()


## Steht der Spieler in einer Höhle, sucht das den Weg hinaus. Liegt das Raumschiff hinter dem Berg, geht es neben dem
## Felsentor vorbei statt darüber. Gerechnet wird nur, wenn der Spieler ein Stück gegangen ist.
func _ausgang_suchen() -> void:
	var ort := spieler.global_position
	if ort.distance_to(_gerechnet_ab) < 0.7:
		return
	_gerechnet_ab = ort
	_hinaus = PackedVector3Array([ort])
	_draussen_ab = 0
	if hoehlen == null:
		return
	var hoehle := hoehlen.bei(ort + Vector3.UP)
	if hoehle:
		_hinaus = hoehle.weg_hinaus(ort)
		_draussen_ab = _hinaus.size() - 1
	for eingang: Hoehle in hoehlen.get_children():
		if eingang.versperrt(_hinaus[-1], spieler.startpunkt.origin):
			_hinaus.append(eingang.daneben(spieler.startpunkt.origin))
