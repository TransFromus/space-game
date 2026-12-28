class_name Laserstrahl
extends Node3D
## Das Bild zum Laser: ein Strahl mit hellem Kern und ein Zeichen an der Stelle, auf die er wirkt.
## Beim Chronostrahl ist es ein Zifferblatt, das rückwärts läuft. Beim Baumstrahl steigen Blätter auf.

const KERN := 0.011
const SCHEIN := 0.04
## So schnell drehen sich die beiden Zeiger rückwärts, in Radiant pro Sekunde.
const ZEIGER: Array[float] = [5.0, 0.8]

var _kern := MeshInstance3D.new()
var _schein := MeshInstance3D.new()
var _uhr := Node3D.new()
var _blaetter := CPUParticles3D.new()


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	for teil: MeshInstance3D in [_kern, _schein]:
		var form := CylinderMesh.new()
		form.top_radius = KERN if teil == _kern else SCHEIN
		form.bottom_radius = form.top_radius
		form.height = 1.0
		form.radial_segments = 8
		form.material = _leuchten(0.95 if teil == _kern else 0.22)
		teil.mesh = form
		teil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(teil)
	_uhr_bauen()
	_blaetter_bauen()
	aus()


func _leuchten(deckkraft: float) -> StandardMaterial3D:
	var farbe := StandardMaterial3D.new()
	farbe.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	farbe.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	farbe.albedo_color = Color(1, 1, 1, deckkraft)
	return farbe


## Zwölf Striche im Kreis und zwei Zeiger, einen Meter im Radius.
func _uhr_bauen() -> void:
	_uhr.top_level = true
	add_child(_uhr)
	var farbe := _leuchten(0.9)
	farbe.albedo_color = Color(Laser.LISTE["Chronostrahl"].farbe, 0.9)
	# Erst nach dem dunklen Abdruck zeichnen, sonst liegt der darüber.
	farbe.render_priority = 1
	for i in 14:
		var form := BoxMesh.new()
		var zeiger := i >= 12
		form.size = Vector3(0.06, 0.02, [0.78, 0.5][i - 12] if zeiger else (0.24 if i % 3 == 0 else 0.13))
		form.material = farbe
		var strich := MeshInstance3D.new()
		strich.mesh = form
		strich.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Der Drehpunkt liegt in der Mitte des Zifferblatts.
		strich.position.z = -form.size.z / 2.0 if zeiger else -1.0
		var arm := Node3D.new()
		arm.rotation.y = 0.0 if zeiger else i * TAU / 12.0
		arm.add_child(strich)
		_uhr.add_child(arm)


func _blaetter_bauen() -> void:
	var blatt := QuadMesh.new()
	blatt.size = Vector2(0.13, 0.07)
	blatt.material = _leuchten(1.0)
	(blatt.material as StandardMaterial3D).albedo_color = Laser.LISTE["Baumstrahl"].farbe
	(blatt.material as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	_blaetter.mesh = blatt
	_blaetter.top_level = true
	_blaetter.amount = 44
	_blaetter.lifetime = 1.6
	_blaetter.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_blaetter.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
	_blaetter.emission_ring_axis = Vector3.UP
	_blaetter.emission_ring_radius = 0.9
	_blaetter.emission_ring_inner_radius = 0.5
	_blaetter.emission_ring_height = 0.1
	_blaetter.direction = Vector3.UP
	_blaetter.spread = 8.0
	_blaetter.gravity = Vector3(0, 0.6, 0)
	_blaetter.initial_velocity_min = 0.5
	_blaetter.initial_velocity_max = 1.3
	_blaetter.angle_max = 360.0
	_blaetter.angular_velocity_min = -160.0
	_blaetter.angular_velocity_max = 160.0
	_blaetter.particle_flag_rotate_y = true
	add_child(_blaetter)


func aus() -> void:
	visible = false
	_uhr.visible = false
	_blaetter.emitting = false


## Zieht den Strahl von der Mündung bis zu diesem Punkt.
func ziehen(start: Vector3, punkt: Vector3, farbe: Color) -> void:
	var weg := punkt - start
	if weg.length() < 0.05:
		return
	visible = true
	var y := weg.normalized()
	var x := y.cross(Vector3.UP if absf(y.y) < 0.9 else Vector3.RIGHT).normalized()
	global_transform = Transform3D(Basis(x, y * weg.length(), x.cross(y)), (start + punkt) / 2.0)
	# Der Schein atmet leicht, der Kern bleibt ruhig.
	var puls := sin(Time.get_ticks_msec() * 0.02)
	_schein.scale = Vector3(1.0 + 0.2 * puls, 1.0, 1.0 + 0.2 * puls)
	(_kern.mesh.surface_get_material(0) as StandardMaterial3D).albedo_color = Color(farbe.lerp(Color.WHITE, 0.6), 0.95)
	(_schein.mesh.surface_get_material(0) as StandardMaterial3D).albedo_color = Color(farbe, 0.22 + 0.06 * puls)


## Zeigt das Zeichen am Boden, knapp über dem Abdruck. Ohne Ziel verschwindet es.
func zeichen(ziel: Rohstoff, gelaende: Gelaende, delta: float) -> void:
	_uhr.visible = ziel != null and not ziel.faellt_um()
	_blaetter.emitting = ziel != null and ziel.faellt_um()
	if ziel == null:
		return
	# Steine stecken etwas im Boden. Deshalb zählt die Höhe des Geländes, nicht die des Steins.
	var normale := gelaende.normale(ziel.global_position.x, ziel.global_position.z)
	var ort := gelaende.auf_boden(ziel.global_position) + normale * 0.2
	if _blaetter.emitting:
		_blaetter.global_position = ort
		return
	var x := normale.cross(Vector3.FORWARD).normalized()
	_uhr.global_transform = Transform3D(Basis(x, normale, x.cross(normale)).scaled(Vector3.ONE * maxf(ziel.groesse, 0.8) * 1.1), ort)
	for i in ZEIGER.size():
		(_uhr.get_child(12 + i) as Node3D).rotate_y(ZEIGER[i] * delta)
