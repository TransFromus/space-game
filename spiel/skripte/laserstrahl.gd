class_name Laserstrahl
extends Node3D
## Das Bild zum Laser: ein Strahl mit weichem Kern, der Glanz an beiden Enden und ein Zeichen an der Stelle, auf die er wirkt.
## Beim Chronostrahl ist es ein Zifferblatt, das rückwärts läuft. Beim Baumstrahl steigen Blätter auf.
##
## Der Strahl ist ein Kind des Lasergeräts und beginnt genau an dessen Mündung. Er bewegt sich also in jedem Bild mit der Hand.
## Früher wurde er im Takt der Physik gezeichnet, 60-mal pro Sekunde. Hand und Kamera drehen sich aber in jedem Bild, deshalb
## hing er beim schnellen Drehen hinterher.

const FUNKEN := 14
## Auf so viele Meter verteilen sich die Funken, etwas mehr als die Reichweite.
const FUNKENWEITE := 13.0
## So schnell drehen sich die beiden Zeiger rückwärts, in Radiant pro Sekunde.
const ZEIGER: Array[float] = [5.0, 0.8]

var _band := MeshInstance3D.new()
var _funken := MeshInstance3D.new()
var _muendung := MeshInstance3D.new()
var _treffer := MeshInstance3D.new()
var _licht := OmniLight3D.new()
var _uhr := Node3D.new()
var _blaetter := CPUParticles3D.new()


func _init() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	# Wo die Ecken wirklich sind, rechnen die Shader aus den UV-Werten.
	var viereck := QuadMesh.new()
	viereck.size = Vector2.ONE * 0.01
	for paar in [[_band, viereck, "laserstrahl"], [_funken, _funkennetz(), "laserfunken"], [_muendung, viereck, "laserglanz"], [_treffer, viereck, "laserglanz"]]:
		var bild: MeshInstance3D = paar[0]
		bild.mesh = paar[1]
		var stoff := ShaderMaterial.new()
		stoff.shader = load("res://shader/%s.gdshader" % paar[2])
		stoff.render_priority = 2
		bild.material_override = stoff
		bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# Die Punkte setzt erst der Shader. Godot soll das Bild nicht weglassen, nur weil die Mündung nicht zu sehen ist.
		bild.custom_aabb = AABB(Vector3.ONE * -Laser.REICHWEITE * 1.2, Vector3.ONE * Laser.REICHWEITE * 2.4)
		add_child(bild)
	_muendung.scale = Vector3.ONE * 0.075
	(_funken.material_override as ShaderMaterial).set_shader_parameter("reihe", FUNKENWEITE)
	# Der Punkt, auf den der Strahl trifft, wirft etwas Licht auf den Boden daneben.
	_licht.omni_range = 2.6
	_licht.light_energy = 0.7
	_licht.light_specular = 0.0
	Innenraum.aussperren(_licht)
	add_child(_licht)
	_uhr_bauen()
	_blaetter_bauen()
	aus()


## Viele kleine Vierecke. Jedes kennt seine Nummer und einen Zufallswert, den Rest macht der Shader.
func _funkennetz() -> ArrayMesh:
	var form := SurfaceTool.new()
	form.begin(Mesh.PRIMITIVE_TRIANGLES)
	var zufall := RandomNumberGenerator.new()
	zufall.seed = 5
	for i in FUNKEN:
		form.set_uv2(Vector2(float(i) / FUNKEN, zufall.randf()))
		for ecke: Vector2 in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			form.set_uv(ecke)
			form.add_vertex(Vector3(ecke.x, ecke.y, 0) * 0.01)
	return form.commit()


## Ein Material, das ohne Lampe leuchtet.
func _leuchten(laser: String) -> StandardMaterial3D:
	var stoff := StandardMaterial3D.new()
	stoff.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	stoff.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	stoff.albedo_color = Color(Laser.farbe_von(laser), 0.9)
	return stoff


## Zwölf Striche im Kreis und zwei Zeiger, einen Meter im Radius.
func _uhr_bauen() -> void:
	_uhr.top_level = true
	add_child(_uhr)
	var farbe := _leuchten("Chronostrahl")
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
	# Ein spitzes Blatt, in der Mitte gefaltet: Die eine Hälfte ist heller.
	var blatt := SurfaceTool.new()
	blatt.begin(Mesh.PRIMITIVE_TRIANGLES)
	for seite: float in [-1.0, 1.0]:
		blatt.set_color(Color.WHITE if seite > 0.0 else Color(0.6, 0.78, 0.6))
		for ecke: Vector2 in [Vector2(-0.075, 0), Vector2(0.01, 0.035), Vector2(0.075, 0)]:
			blatt.add_vertex(Vector3(ecke.x, ecke.y * seite, absf(ecke.y) * 0.5))
	var farbe := _leuchten("Baumstrahl")
	farbe.cull_mode = BaseMaterial3D.CULL_DISABLED
	farbe.vertex_color_use_as_albedo = true
	blatt.set_material(farbe)
	_blaetter.mesh = blatt.commit()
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


## Farbe und Muster für diesen Laser. Ein leerer Name heißt: ohne Laser.
func einstellen(laser: String) -> void:
	var farbe := Laser.farbe_von(laser)
	_licht.light_color = farbe
	for bild: MeshInstance3D in [_band, _funken, _muendung, _treffer]:
		var stoff := bild.material_override as ShaderMaterial
		stoff.set_shader_parameter("laserfarbe", Lasergeraet.als_licht(farbe))
		stoff.set_shader_parameter("art", Laser.LISTE.keys().find(laser) + 1)
	_funken.visible = Laser.LISTE.has(laser)


func aus() -> void:
	visible = false
	_uhr.visible = false
	_blaetter.emitting = false


## Wo der Strahl beginnt, in der Welt.
func anfang() -> Vector3:
	return global_position


## Zieht den Strahl von der Mündung bis zu diesem Punkt in der Welt. auge ist die Kamera, zu ihr zeigt das Band.
func ziehen(punkt: Vector3, auge: Vector3) -> void:
	stellen(to_local(punkt), to_local(auge))


## Dasselbe, aber von der Mündung aus gerechnet.
func stellen(ende: Vector3, auge: Vector3) -> void:
	visible = true
	# Steht man direkt vor einer Wand, liegt der Punkt schon hinter der Mündung. Dann leuchtet nur sie.
	var frei := ende.z < -0.05
	for bild: Node3D in [_band, _treffer, _licht]:
		bild.visible = frei
	_funken.visible = frei and (_funken.material_override as ShaderMaterial).get_shader_parameter("art") > 0
	if not frei:
		return
	var quer := auge.cross(ende).normalized()
	for bild: MeshInstance3D in [_band, _funken]:
		var stoff := bild.material_override as ShaderMaterial
		stoff.set_shader_parameter("ende", ende)
		stoff.set_shader_parameter("quer", quer)
	# Der Glanz steht ein Stück vor der Stelle, sonst steckt er zur Hälfte im Boden.
	var weit := auge.distance_to(ende)
	_treffer.position = ende.move_toward(auge, minf(0.2, weit * 0.3))
	_treffer.scale = Vector3.ONE * (0.09 + 0.028 * weit)
	_licht.position = ende.move_toward(auge, minf(0.45, weit * 0.5))


## Ein ruhiges Stück Strahl für die Vorschaubilder, ohne den Glanz am Ende. blick ist die Richtung zur Kamera.
func vorzeigen(blick: Vector3) -> void:
	stellen(Vector3(0, 0, -1.2), blick * 100.0)
	_treffer.hide()
	_licht.hide()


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
