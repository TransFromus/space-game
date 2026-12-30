class_name Innenraum
extends Node3D
## Die Räume des Raumschiffs mit allem, was darin steht. Die Lobby und das Schiff auf dem Planeten benutzen beide diese Szene.
##
## Sie startet auch allein: in Godot innenraum.tscn öffnen und F6 drücken. Dann stellt sie selbst eine Figur hinein.

const EINGANG := Vector3(0, 0.05, 0.6)
## Wo der Pilotensitz steht, wo die Augen sind, wenn man darin sitzt, und wo man nach dem Aufstehen steht.
const PILOTENSITZ := Vector3(0, 0, -12.6)
const AUGEN_IM_SITZ := Vector3(0, 1.5, -12.75)
const HINTER_DEM_SITZ := Vector3(0, 0.05, -11.5)
## Mitten in der Schleuse. Hier wacht man auf, wenn man draußen keine Luft mehr hatte.
const IN_DER_SCHLEUSE := Vector3(0, 0.05, 3.55)
## Der Platz in allen Räumen zusammen.
const PLATZ := AABB(Vector3(-3.2, -0.4, -14.6), Vector3(6.4, 3.4, 19.3))
## Auf dieser Ebene liegen alle Modelle der Räume. Das Fülllicht des Himmels lässt sie aus (umgebung.gd): Es wirft keinen
## Schatten und schiene sonst durch jede Wand. Die Lampen sind in den Modellen eingerechnet (raumlicht.gd).
const EBENE := 1 << 11
## Was hereinkommt, wechselt aus demselben Grund die Ebene. Vorn steht die von draußen, dahinter die zwei im Schiff: eine für Dinge,
## zu denen die Sonne durch ein Fenster kommt, und eine für alle anderen. Die lässt auch die Sonne aus.
const EBENE_DRINNEN: Dictionary[int, Array] = {1: [1 << 13, 1 << 15], 1 << 10: [1 << 14, 1 << 16]}
const EBENEN_OHNE_SONNE := 1 << 15 | 1 << 16
## Lampen draußen lassen alle diese Ebenen aus, sonst schienen sie durch die Wände herein (aussperren).
const ALLE_EBENEN := EBENE | 1 << 13 | 1 << 14 | EBENEN_OHNE_SONNE
## Auf dieser Ebene der Physik trifft nur der Blick etwas (Greifstrahl). Beim Laufen stößt man dort nicht an.
const NUR_BLICK := 1 << 1
## So laut ist das Rauschen der Lüftung.
const RAUSCHEN := 0.45
## Ist die Figur näher als so viele Meter, werfen auch Wände und Möbel Schatten. Dann scheint die Sonne nur dorthin,
## wohin sie durch ein Fenster wirklich kommt. Aus der Ferne genügt der Schatten der Außenhaut.
const SCHATTENNAEHE := 35.0

## Bestimmt, was der Pilotensitz tut: die Lobby oder das Raumschiff.
## Dieser Knoten braucht die Funktionen sitz_hinweis() und hinsetzen().
var steuer: Node
## Diese Figur läuft im Schiff herum. Keine Tür klemmt sie ein.
var figur: Node3D:
	set(neu):
		figur = neu
		$Tuer.figur = neu
		schleuse.figur = neu
## Man kann sie an der Brücke ausschalten (deckentafel.gd). Dann ist es still, atmen kann man trotzdem.
var lueftung: bool = true
## Der Gurt am Pilotensitz. Anlegen und lösen ihn cockpit.gd und lobby.gd.
var pilotengurt := Gurt.new("gurt_sitz_offen", "gurt_sitz_zu")
var _rauschen: AudioStreamPlayer
var _bilder: Array[MeshInstance3D] = []
var _schatten: MeshInstance3D
var _wirft_schatten: bool = false

@onready var schleuse: Schleuse = $Schleuse
@onready var lichter: Raumlicht = $Raumlicht
## Bewegt sich beim Fliegen mit (cockpit.gd).
@onready var steuerhorn: Node3D = $Steuerhorn
@onready var pult: Bedienpult = $Bedienpult


## Noch bevor raumlicht.gd einzelne Dinge auf ihre eigene Ebene legt.
func _enter_tree() -> void:
	auf_ebene_legen(self)


func _ready() -> void:
	_schatten = einfacher_schatten("schatten_innen", [$Raum/Huelle, $Raum/Einrichtung, $Werkbank/Bild])
	# Bildschirme, Tasten und Schalter werfen nie einen Schatten.
	_bilder.assign(find_children("*", "MeshInstance3D", true, false).filter(func(bild: MeshInstance3D) -> bool:
			return bild.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF))
	add_child(_schatten)
	_schatten_stellen(false)
	pilotengurt.position = PILOTENSITZ
	add_child(pilotengurt)
	lichter.fest_beleuchten(pilotengurt, PILOTENSITZ + Vector3(0.0, 1.05, -0.15))
	Sitzplatz.alle_aufstellen(self)
	if get_tree().current_scene == self:
		_allein_starten()


## Gibt Wänden und Möbeln eine Kollision. Im Titelbild geht niemand hinein, dort fehlt sie.
func begehbar_machen() -> void:
	fest_machen($Raum, "innen_kollision")
	_rauschen = Klang.dauerton("schiffsraum")
	_rauschen.volume_linear = 0.0
	add_child(_rauschen)
	_rauschen.play()


func _process(delta: float) -> void:
	if figur == null:
		return
	var nah := to_local(figur.global_position).distance_to(PLATZ.get_center()) < SCHATTENNAEHE
	if nah != _wirft_schatten:
		_schatten_stellen(nah)
	# Drinnen hört man die Lüftung, draußen nicht.
	if _rauschen:
		var ziel := RAUSCHEN if lueftung and ist_drinnen(figur.global_position) else 0.0
		_rauschen.volume_linear = move_toward(_rauschen.volume_linear, ziel, delta * 0.6)


## Von beiden Seiten, so bleibt auch an dünnen Wänden kein Spalt, durch den die Sonne käme.
func _schatten_stellen(ja: bool) -> void:
	_wirft_schatten = ja
	_schatten.visible = ja
	for bild in _bilder:
		bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if ja else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Alles auf der Brücke, was man mit einem Blick und einem Tastendruck bedient, auch vom Pilotensitz aus.
func bedienteile() -> Array[Node]:
	return pult.teile() + [$Deckentafel, $StationLinks.platte, $StationRechts.platte]


## Ist dieser Punkt in einem der Räume?
func ist_drinnen(punkt: Vector3) -> bool:
	return PLATZ.has_point(to_local(punkt))


## Wie gut man an dieser Stelle hört, was draußen ist: 1 heißt draußen oder an der offenen Luke, 0 hinter geschlossenen Türen.
func offen_nach_draussen(punkt: Vector3) -> float:
	if not ist_drinnen(punkt):
		return 1.0
	return schleuse.aussen * (1.0 if to_local(punkt).z > Schleuse.INNEN else schleuse.innen)


## Gibt einem Körper eine Kollision mit der Form eines Modells aus res://modelle/.
static func fest_machen(koerper: CollisionObject3D, modell: String) -> void:
	var form := CollisionShape3D.new()
	form.shape = Modelle.netz(modell).create_trimesh_shape()
	koerper.add_child(form)


## Gibt eine Form zurück, die man nicht sieht und die statt dieser Modelle Schatten wirft. Sie hat dieselben Flächen, aber nicht
## die vielen kleinen Dreiecke, in denen bei den Modellen das Licht steht (werkzeuge/schiff.py). Das spart der Grafikkarte viel Arbeit.
static func einfacher_schatten(form: String, statt: Array[Node]) -> MeshInstance3D:
	for knoten in statt:
		for bild in Raumlicht.bilder(knoten):
			bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var schatten := MeshInstance3D.new()
	schatten.mesh = Modelle.netz(form)
	schatten.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	# Von beiden Seiten, so bleibt auch an dünnen Stellen kein Spalt, durch den die Sonne käme.
	var stoff := StandardMaterial3D.new()
	stoff.cull_mode = BaseMaterial3D.CULL_DISABLED
	schatten.material_override = stoff
	return schatten


static func auf_ebene_legen(knoten: Node) -> void:
	for bild: VisualInstance3D in knoten.find_children("*", "GeometryInstance3D", true, false):
		bild.layers = EBENE


## Legt etwas Bewegliches auf eine Ebene für drinnen oder wieder auf die für draußen, zum Beispiel die Hände.
static func ebene_wechseln(knoten: Node, drinnen: bool, in_der_sonne := false) -> void:
	for bild: GeometryInstance3D in knoten.find_children("*", "GeometryInstance3D", true, false):
		for draussen in EBENE_DRINNEN:
			var hier := EBENE_DRINNEN[draussen]
			if bild.layers == draussen or bild.layers in hier:
				bild.layers = draussen if not drinnen else hier[0] if in_der_sonne else hier[1]


## Diese Lampe steht draußen und scheint nicht ins Schiff.
static func aussperren(licht: Light3D) -> void:
	licht.light_cull_mask &= ~ALLE_EBENEN


## Ein Stück Weltraum, eine Figur und eine verriegelte Schleuse, mehr braucht es nicht.
func _allein_starten() -> void:
	begehbar_machen()
	var himmel: Umgebung = load("res://szenen/umgebung.tscn").instantiate()
	himmel.stil = load("res://planeten/weltraum.tres")
	add_child(himmel)
	schleuse.verriegelt = true
	var neue: Lobbyfigur = load("res://szenen/lobbyfigur.tscn").instantiate()
	neue.position = EINGANG
	add_child(neue)
	figur = neue
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
