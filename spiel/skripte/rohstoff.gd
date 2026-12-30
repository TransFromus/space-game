class_name Rohstoff
extends StaticBody3D
## Etwas zum Sammeln, zum Beispiel ein Baum oder ein Stein. Wächst nach einer Weile von selbst nach.
##
## Beim Abbauen läuft eine Bewegung ab: Der Baum fällt um, der Stein zerspringt. Wie weit sie ist, steht in
## zerfall (0 = ganz, 1 = weg). Beim Stein läuft sie zum Nachwachsen rückwärts. Ein Baum wächst stattdessen neu:
## Aus dem Stumpf kommt eine Knospe, daraus ein Sprössling und dann in Stufen der ganze Baum. Wie weit er ist, steht in wuchs.

## Name im Inventar. Muss in rohstoffe.gd stehen.
@export var art: String = "Holz"
## Verunreinigt sieht er fleckig aus und gibt unreines Material.
@export var unrein: bool = false
## Mit diesem Werkzeug geht es schneller.
@export var werkzeug: String = "Axt"
## Sekunden, bis der Rohstoff von selbst zurückkommt. Mit dem Laser dauert es nur so lange wie LASERDAUER.
@export var nachwachsen: float = 300.0

const LASERDAUER := 2.5
## So lange dauern Umfallen und Zerspringen, und rückwärts das Nachwachsen von selbst.
const FALLDAUER := 1.3
const RUECKDAUER := 5.0
## So lange wächst ein Baum, mit dem Baumstrahl und von selbst.
const BAUMDAUER := 4.0
const BAUMDAUER_ALLEIN := 9.0
const SPLITTER := 9

## Welche Baumstümpfe zu welcher Baumart gehören (stumpf_1 bis stumpf_5).
const STUEMPFE: Dictionary[String, Array] = {
	"baum_eiche": [2, 5, 3], "baum_buche": [1, 2], "baum_linde": [2, 3, 5], "baum_ahorn": [1, 5],
	"baum_birke": [1, 4], "baum_fichte": [4, 5], "baum_tanne": [4, 5, 1], "baum_kiefer": [4, 3],
}
## Die Stufen beim Wachsen: Modell (leer heißt: der Baum selbst) und Größe am Anfang und am Ende der Stufe.
const WUCHS: Array[Dictionary] = [
	{"modell": "knospe", "von": 0.1, "bis": 1.5}, {"modell": "sproessling", "von": 0.4, "bis": 1.35},
	{"modell": "", "von": 0.15, "bis": 0.32}, {"modell": "", "von": 0.32, "bis": 0.62}, {"modell": "", "von": 0.62, "bis": 1.0},
]
const NADELN: Array[String] = ["baum_fichte", "baum_tanne", "baum_kiefer"]

## Name des Modells und seine Größe. Beides sucht insel.gd aus.
var modell: String
var groesse: float = 1.0
## Wie schnell er nachwächst. 2.0 heißt doppelt so schnell.
var wachstum: float = 1.0
## Die Höhle, in der er wächst, oder null.
var hoehle: Hoehle
## Eine Drohne ist schon unterwegs hierher.
var vergeben: bool = false
## Wie viel noch da ist, von 1 (ganz) bis 0 (abgebaut).
var uebrig: float = 1.0
var zerfall: float = 0.0
## Wie weit ein gefällter Baum schon nachgewachsen ist, von 0 (nur der Stumpf) bis 1.
var wuchs: float = 0.0
## Der Stumpf bleibt für immer, auch wenn der Baum nachgewachsen ist.
var stumpf: MeshInstance3D
var _abdruck: MeshInstance3D
var _splitter: MultiMeshInstance3D
## Zeigt Knospe und Sprössling.
var _spross: MeshInstance3D
var _wartezeit: float = 0.0
## Bruchteile von Material, die beim letzten Schlag übrig blieben.
var _rest: float = 0.0
var _bewegung: Tween
static var _abdruckfarbe: StandardMaterial3D

@onready var netz: MeshInstance3D = $Netz
@onready var kollision: CollisionShape3D = $Kollision


func _ready() -> void:
	add_to_group("rohstoffe")
	netz.mesh = Modelle.netz(modell)
	netz.scale = Vector3.ONE * groesse
	if not faellt_um():
		kollision.shape = Modelle.form(netz.mesh)
		kollision.scale = Vector3.ONE * groesse
	_einfaerben(netz)
	set_physics_process(false)


func faellt_um() -> bool:
	return Rohstoffe.LISTE[art].faellt_um


## Erz sitzt in einem Loch im Fels. Ist es abgebaut, bleibt das Loch leer, bis es nachgewachsen ist.
func im_fels() -> bool:
	return art == "Eisen" or art == "Kohle"


## Verunreinigte Rohstoffe bekommen braune Flecken (shader/natur.gdshader). In einer Höhle wird es außerdem dunkel.
func _einfaerben(bild: GeometryInstance3D) -> void:
	bild.set_instance_shader_parameter("unrein", 1.0 if unrein else 0.0)
	if hoehle:
		bild.layers = Hoehlen.EBENE
		bild.set_instance_shader_parameter("dunkel", 1.0)
		bild.set_instance_shader_parameter("tageslicht", hoehle.tageslicht(global_position))


## So heißt das Material im Inventar.
func material_name() -> String:
	return art + Rohstoffe.UNREIN if unrein else art


func hinweis_text(spieler: Spieler) -> String:
	if spieler.traegt_teil:
		return ""
	var schlaege := ceili(uebrig * Werkzeuge.schlaege(spieler.hotbar.aktuelles(), self, spieler) - 0.01)
	return "{abbauen}: %s abbauen (%s)" % [material_name(), "1 Schlag" if schlaege == 1 else "%d Schläge" % schlaege]


## Das Fahrzeug fährt einen Baum einfach um. Dabei geht das Holz verloren.
func umfahren() -> void:
	uebrig = 0.0
	_abgebaut()


## Ein Schlag. anteil ist, wie viel vom ganzen Rohstoff er abbaut, ertrag das Material für den ganzen Rohstoff.
## Gibt zurück, wie viel Material dabei herauskommt.
func abbauen(anteil: float, ertrag: float) -> int:
	if uebrig <= 0.0:
		return 0
	anteil = minf(anteil, uebrig)
	uebrig -= anteil
	if uebrig < 0.01:
		uebrig = 0.0
	_rest += anteil * ertrag
	var menge := roundi(_rest) if uebrig == 0.0 else floori(_rest + 0.001)
	_rest -= menge
	if uebrig == 0.0:
		_rest = 0.0
		_abgebaut()
	else:
		_wackeln()
	return menge


func _abgebaut() -> void:
	kollision.set_deferred("disabled", true)
	_wartezeit = nachwachsen
	wuchs = 0.0
	if faellt_um():
		_stumpf_setzen()
	elif not im_fels():
		_abdruck_setzen()
	_ablaufen(1.0, FALLDAUER)
	set_physics_process(true)


## Ein kurzes Zittern nach jedem Schlag. Steine werden dabei auch kleiner.
func _wackeln() -> void:
	_stellen(0.0)
	_neue_bewegung()
	_bewegung.tween_property(netz, "rotation:z", 0.035, 0.05)
	_bewegung.tween_property(netz, "rotation:z", -0.025, 0.08)
	_bewegung.tween_property(netz, "rotation:z", 0.0, 0.1)


func _neue_bewegung() -> void:
	if _bewegung:
		_bewegung.kill()
	_bewegung = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)


func _ablaufen(ziel: float, dauer: float) -> void:
	_neue_bewegung()
	_bewegung.tween_method(_stellen, zerfall, ziel, dauer * absf(ziel - zerfall))
	if ziel == 0.0:
		_bewegung.tween_callback(_wieder_da)


## Stellt Modell und Splitter so hin, wie sie bei diesem Zerfall aussehen.
func _stellen(neu: float) -> void:
	zerfall = neu
	netz.visible = zerfall < 1.0
	if faellt_um():
		var kippen := clampf(zerfall / 0.75, 0.0, 1.0)
		netz.rotation.z = PI / 2.0 * kippen * kippen
		netz.scale = Vector3.ONE * maxf(groesse * clampf((1.0 - zerfall) / 0.2, 0.0, 1.0), 0.01)
		return
	var ganz := uebrig if zerfall == 0.0 else 1.0 - zerfall
	netz.scale = Vector3.ONE * maxf(groesse * (0.55 + 0.45 * ganz) * (1.0 - zerfall), 0.01)
	_splitter_stellen()


## Beim Zerspringen fliegen Splitter auseinander. Rückwärts sammeln sie sich wieder ein.
func _splitter_stellen() -> void:
	var sichtbar := zerfall > 0.0 and zerfall < 1.0
	if _splitter == null:
		if not sichtbar:
			return
		_splitter = MultiMeshInstance3D.new()
		_splitter.multimesh = MultiMesh.new()
		_splitter.multimesh.transform_format = MultiMesh.TRANSFORM_3D
		_splitter.multimesh.mesh = netz.mesh
		_splitter.multimesh.instance_count = SPLITTER
		_einfaerben(_splitter)
		add_child(_splitter)
	_splitter.visible = sichtbar
	for i in SPLITTER:
		var richtung := Vector3.FORWARD.rotated(Vector3.UP, i * TAU / SPLITTER + 0.4 * (i % 3))
		var weite := (0.6 + 0.35 * (i % 4)) * zerfall * 1.6
		var hoch := (0.5 + 0.4 * (i % 3)) * sin(zerfall * PI) + 0.25 * (1.0 - zerfall)
		if im_fels():
			# Aus dem Loch können sie nur nach vorn heraus, danach fallen sie auf den Boden.
			richtung.z = absf(richtung.z) + 0.2
			hoch = 0.5 * sin(zerfall * PI) - 0.8 * zerfall * zerfall
		var klein := groesse * 0.2 * minf((1.0 - zerfall) * 4.0, 1.0)
		var drehung := Basis.from_euler(Vector3(i, i * 2.0, 0) + Vector3.ONE * zerfall * 5.0).scaled(Vector3.ONE * maxf(klein, 0.001))
		_splitter.multimesh.set_instance_transform(i, Transform3D(drehung, richtung * weite + Vector3.UP * hoch))


func _physics_process(delta: float) -> void:
	if _wartezeit <= 0.0:
		return
	_wartezeit -= delta * wachstum
	if _wartezeit > 0.0:
		return
	if platz_belegt():
		# Dort steht jetzt ein Bauteil oder der Spieler. In fünf Sekunden noch einmal schauen.
		_wartezeit = 5.0
		return
	if faellt_um():
		_neue_bewegung()
		_bewegung.tween_method(_wachsen, wuchs, 1.0, BAUMDAUER_ALLEIN * (1.0 - wuchs))
		_bewegung.tween_callback(_wieder_da)
		return
	_ablaufen(0.0, RUECKDAUER)


## So sieht der Baum aus, wenn er so weit gewachsen ist. Jede Stufe schiebt sich schnell nach oben und ruht dann kurz.
func _wachsen(neu: float) -> void:
	wuchs = neu
	var stufe := mini(int(wuchs * WUCHS.size()), WUCHS.size() - 1)
	var schub := clampf((wuchs * WUCHS.size() - stufe) / 0.65, 0.0, 1.0)
	var plan := WUCHS[stufe]
	var gross := lerpf(plan.von, plan.bis, ease(schub, 0.4)) * (1.0 + 0.07 * sin(schub * PI))
	var jung: bool = not plan.modell.is_empty()
	# Es wächst oben aus dem Stumpf. Je dicker der Stamm wird, desto tiefer rutscht er hinein.
	var oben := Modelle.hoehe_mitte(stumpf.mesh) * stumpf.scale.y - 0.02
	if _spross == null:
		_spross = MeshInstance3D.new()
		_einfaerben(_spross)
		add_child(_spross)
	_spross.visible = jung and wuchs > 0.0
	netz.visible = not jung
	netz.rotation.z = 0.0
	if jung:
		var name_: String = plan.modell
		if name_ == "sproessling":
			name_ += "_nadel" if NADELN.has(baumart()) else "_laub"
		_spross.mesh = Modelle.netz(name_)
		_spross.scale = Vector3.ONE * gross
		_spross.position.y = oben
	else:
		netz.scale = Vector3.ONE * groesse * gross
		netz.position.y = oben * (1.0 - smoothstep(0.15, 0.8, gross))


## Der Chronostrahl dreht bei Steinen die Zeit zurück, unter dem Baumstrahl wächst ein Baum. Läuft in jedem Bild, solange
## der Laser auf die Stelle zeigt.
func zurueckdrehen(delta: float) -> void:
	if ist_ganz():
		return
	if uebrig > 0.0:
		# Nur angeschlagen, noch nicht abgebaut.
		uebrig = minf(uebrig + delta / LASERDAUER, 1.0)
		_stellen(0.0)
		return
	# Ein Baum muss erst ganz umgefallen sein.
	if faellt_um() and zerfall < 1.0:
		return
	if _bewegung:
		_bewegung.kill()
	# Hört man mittendrin auf, bleibt es kurz so stehen und läuft dann von selbst weiter.
	_wartezeit = maxf(_wartezeit, 10.0)
	if faellt_um():
		_wachsen(minf(wuchs + delta / BAUMDAUER, 1.0))
		if wuchs == 1.0:
			_wieder_da()
		return
	_stellen(maxf(zerfall - delta / LASERDAUER, 0.0))
	if zerfall == 0.0:
		_wieder_da()


func ist_ganz() -> bool:
	return uebrig >= 1.0


## Der Baumstrahl darf ein anderes Modell derselben Baumart wachsen lassen.
func modell_wechseln() -> void:
	if zerfall == 1.0 and wuchs == 0.0 and randf() < 0.5:
		modell_setzen(baumart() if modell.ends_with("_2") else modell + "_2")


func modell_setzen(neu: String) -> void:
	modell = neu
	netz.mesh = Modelle.netz(modell)


func baumart() -> String:
	return modell.trim_suffix("_2")


func _wieder_da() -> void:
	# Steht inzwischen jemand im Weg, wartet der Rohstoff ohne Kollision, bis Platz ist.
	if platz_belegt():
		_wartezeit = 1.0
		return
	uebrig = 1.0
	_wartezeit = 0.0
	wuchs = 0.0
	netz.position.y = 0.0
	if _spross:
		_spross.queue_free()
		_spross = null
	_stellen(0.0)
	kollision.set_deferred("disabled", false)
	if _abdruck:
		_abdruck.queue_free()
		_abdruck = null
	set_physics_process(false)


func platz_belegt() -> bool:
	var frage := PhysicsShapeQueryParameters3D.new()
	frage.shape = kollision.shape
	frage.transform = kollision.global_transform
	frage.exclude = [get_rid()]
	for treffer in get_world_3d().direct_space_state.intersect_shape(frage):
		if not treffer.collider.is_in_group("gelaende") and not treffer.collider is Rohstoff and not treffer.collider is Hoehle \
				and not treffer.collider.is_in_group("erzfelsen"):
			return true
	return false


## Der Stumpf entsteht beim ersten Fällen. Danach ändert er sich nie wieder.
func _stumpf_setzen() -> void:
	if stumpf:
		return
	var sorten: Array = STUEMPFE[baumart()]
	# Die Sorte hängt nur vom Ort ab. So sieht der Stumpf auch nach dem Laden gleich aus.
	var wahl: int = absi(hash(Vector2i((Vector2(position.x, position.z) * 10.0).round()))) % sorten.size()
	stumpf = MeshInstance3D.new()
	stumpf.mesh = Modelle.netz("stumpf_%d" % sorten[wahl])
	# Der Stumpf ist etwas dicker als der Stamm und verschwindet nicht darin, wenn der Baum wieder da ist.
	stumpf.scale = Vector3.ONE * groesse * 1.15 * Modelle.dicke_unten(netz.mesh) / Modelle.dicke_unten(stumpf.mesh)
	stumpf.scale.y = groesse * 1.15
	stumpf.rotation.y = wahl * 1.7
	add_child(stumpf)
	stumpf.add_to_group("stuempfe")


## Wo ein Stein lag, bleibt eine grob kreisförmige Mulde aus dunkler Erde, bis er wieder da ist.
func _abdruck_setzen() -> void:
	if _abdruck:
		return
	var gelaende: Gelaende = $"../Boden"
	var farbe := Color(0.25, 0.17, 0.1)
	var masse := netz.mesh.get_aabb().size
	var radius := (masse.x + masse.z) / 4.0 * groesse
	var werkzeug_ := SurfaceTool.new()
	werkzeug_.begin(Mesh.PRIMITIVE_TRIANGLES)
	var ecken := 18
	var ringe: Array[Vector2] = [
		Vector2(0.0, 0.85), Vector2(0.35, 0.85), Vector2(0.7, 0.8), Vector2(0.92, 0.95), Vector2(1.12, 0.0),
	]
	var punkt := func(ring: int, ecke: int) -> void:
		var unrund := 1.0 + 0.07 * sin(ecke % ecken * 2.1 + position.x) + 0.05 * sin(ecke % ecken * 4.3)
		var flach := Vector2.from_angle(ecke * TAU / ecken) * radius * ringe[ring].x * unrund
		var welt := global_position + Vector3(flach.x, 0, flach.y)
		var boden := gelaende.hoehe(welt.x, welt.z)
		werkzeug_.set_color(Color(farbe * (1.0 if ring < 3 else 0.6), ringe[ring].y))
		werkzeug_.set_normal(Vector3.UP)
		werkzeug_.add_vertex(Vector3(flach.x, boden + 0.09 - global_position.y, flach.y))
	for ring in ringe.size() - 1:
		for i in ecken:
			for ecke: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(1, 1), Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 1)]:
				punkt.call(ring + ecke.x, i + ecke.y)
	if _abdruckfarbe == null:
		_abdruckfarbe = StandardMaterial3D.new()
		_abdruckfarbe.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_abdruckfarbe.vertex_color_use_as_albedo = true
		_abdruckfarbe.vertex_color_is_srgb = true
		_abdruckfarbe.cull_mode = BaseMaterial3D.CULL_DISABLED
		_abdruckfarbe.roughness = 1.0
	_abdruck = MeshInstance3D.new()
	_abdruck.mesh = werkzeug_.commit()
	_abdruck.material_override = _abdruckfarbe
	_abdruck.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_abdruck)
	_abdruck.global_rotation = Vector3.ZERO


## Nur was abgebaut ist oder einen Stumpf hat, steht im Spielstand.
func daten() -> Dictionary:
	if stumpf == null and uebrig > 0.0:
		return {}
	return {"ort": [position.x, position.z], "wartezeit": maxf(_wartezeit, 1.0) if uebrig <= 0.0 else 0.0, "modell": modell}


func daten_laden(neu: Dictionary) -> void:
	if faellt_um() and STUEMPFE.has(String(neu.modell).trim_suffix("_2")):
		modell_setzen(neu.modell)
		_stumpf_setzen()
	if neu.wartezeit > 0.0:
		uebrig = 0.0
		_abgebaut()
		_bewegung.kill()
		_stellen(1.0)
		_wartezeit = neu.wartezeit
