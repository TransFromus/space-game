class_name Raumlicht
extends Node3D
## Das Licht im Schiff. Jeder Raum hat einen Schalter an der Wand (lichtschalter.gd). Die Werkbank und jedes Kopfkissen
## haben dazu eine eigene kleine Lampe.
##
## Das Licht jeder Lampe ist vorher ausgerechnet, für jeden Stromkreis getrennt (werkzeuge/schiff.py). Hier steht nur,
## welcher Kreis gerade brennt. Wo keine Lampe hinscheint, ist deshalb auch kein Licht. Dazu kommt die Sonne:
## Sie scheint mit echten Schatten durch Fenster und offene Türen (umgebung.gd).

signal geschaltet
## Das Licht hat sich geändert, auch während eine Lampe gerade heller oder dunkler wird.
signal verteilt

## Die Stromkreise in derselben Reihenfolge wie in werkzeuge/schiff.py, zuerst die neun Räume.
## Die letzten beiden schaltet niemand: das Licht der Bildschirme und der Himmel, der durch die offene Luke hereinkommt.
enum Kreis {
	SCHLEUSE, LAGER, WOHNEN, GANG, BAD, KABINE_LINKS, UMKLEIDE, KABINE_RECHTS, BRUECKE, WERKBANK,
	KISSEN_LINKS_UNTEN, KISSEN_LINKS_OBEN, KISSEN_RECHTS_UNTEN, KISSEN_RECHTS_OBEN, SCHIRME, LUKE,
}
## Was hinter einer Tür liegt, hat ein eigenes Material: Ist sie zu, zählt dort kein Licht von der anderen Seite.
## Auf der Brücke kann man die Bildschirme dunkler stellen.
enum Bereich { INNEN, SCHLEUSE, BAD, BRUECKE }

const NAMEN: Array[String] = [
	"in der Schleuse", "im Lager", "im Gemeinschaftsraum", "im Gang", "im Bad", "in der linken Kabine", "in der Umkleide",
	"in der rechten Kabine", "auf der Brücke", "über der Werkbank",
	"am unteren Bett", "am oberen Bett", "am unteren Bett", "am oberen Bett",
]
## So viele Kreise kann man schalten.
const SCHALTBAR := Kreis.SCHIRME
## Jeder Raum hat einen Schalter neben der Tür: Ort an der Wand und wohin er schaut (in Grad um die Hochachse, 0 ist nach vorn).
const SCHALTER: Dictionary[Kreis, Array] = {
	Kreis.SCHLEUSE: [Vector3(1.05, 1.25, 2.597), 180.0],
	Kreis.LAGER: [Vector3(1.05, 1.25, 2.403), 0.0],
	Kreis.WOHNEN: [Vector3(1.25, 1.25, -6.453), 180.0],
	Kreis.GANG: [Vector3(-0.923, 1.25, -6.82), -90.0],
	Kreis.BAD: [Vector3(-1.077, 1.25, -8.03), 90.0],
	Kreis.KABINE_LINKS: [Vector3(-1.077, 1.25, -8.72), 90.0],
	Kreis.UMKLEIDE: [Vector3(1.2, 1.25, -8.173), 180.0],
	Kreis.KABINE_RECHTS: [Vector3(1.077, 1.25, -8.72), -90.0],
	Kreis.BRUECKE: [Vector3(1.25, 1.25, -10.747), 0.0],
}
## Die kleinen Lampen schaltet man an der Lampe selbst: Mitte und Größe des Kastens, den man dafür ansieht. Am unteren Bett
## reicht er weiter hinunter, denn im Stehen verdeckt das obere Bett die Lampe halb.
const LAMPEN: Dictionary[Kreis, Array] = {
	Kreis.WERKBANK: [Vector3(2.98, 1.75, -1.42), Vector3(0.36, 0.14, 1.1)],
	Kreis.KISSEN_LINKS_UNTEN: [Vector3(-2.72, 0.85, -10.32), Vector3(0.44, 0.34, 0.16)],
	Kreis.KISSEN_LINKS_OBEN: [Vector3(-2.72, 2.0, -10.32), Vector3(0.44, 0.16, 0.16)],
	Kreis.KISSEN_RECHTS_UNTEN: [Vector3(2.72, 0.85, -10.32), Vector3(0.44, 0.34, 0.16)],
	Kreis.KISSEN_RECHTS_OBEN: [Vector3(2.72, 2.0, -10.32), Vector3(0.44, 0.16, 0.16)],
}
## Warmes Licht der Lampen und blaues Licht der Bildschirme.
const LAMPENFARBE := Vector3(1.0, 0.89, 0.73)
const SCHIRMFARBE := Vector3(0.35, 0.86, 0.85)
## So viele Sekunden braucht eine Lampe zum An- und Ausgehen.
const DAUER := 0.25
const STOFFE: Array[String] = ["innen", "innen_schleuse", "innen_bad", "innen_bruecke"]
## Nur hier kommt die Sonne herein: das Fenster am Tisch, die zwei in den Kabinen, die zwei auf der Brücke, die Frontscheibe und
## zuletzt die äußere Tür der Schleuse. Zuerst die innere und die äußere Seite der Wand, dann Mitte und halbe Breite der Öffnung.
const FENSTER: Array[Vector4] = [
	Vector4(3.2, 3.5, -4.5, 1.35), Vector4(3.2, 3.5, -9.425, 0.425), Vector4(-3.2, -3.5, -9.425, 0.425),
	Vector4(2.5, 2.8, -12.75, 1.15), Vector4(-2.5, -2.8, -12.75, 1.15), Vector4(-14.4, -14.56, 0, 2.1), Vector4(4.655, 4.71, 0, 0.6),
]
## Mitte und halbe Höhe, und 1, wenn die Wand quer zum Schiff steht
const FENSTERHOEHE: Array[Vector3] = [
	Vector3(1.45, 0.45, 0), Vector3(0.98, 0.22, 0), Vector3(0.98, 0.22, 0),
	Vector3(1.45, 0.45, 0), Vector3(1.45, 0.45, 0), Vector3(1.675, 0.725, 1), Vector3(1.05, 1.05, 1),
]
## So viele Meter neben einem Sonnenfleck gilt etwas noch als besonnt. Den genauen Rand macht der Schatten.
const UM_DIE_SONNE := 0.6

## Fällt im Schiff der Strom aus, werden alle Lampen und Bildschirme auf einmal dunkler (cockpit.gd).
var bordlicht: float = 1.0:
	set(neu):
		bordlicht = neu
		_veraltet = true
## Der Regler am Bedienpult.
var schirme_der_bruecke: float = 1.0:
	set(neu):
		schirme_der_bruecke = neu
		_veraltet = true
## Wie viele Bildschirme der Brücke gerade an sind, von 0 bis 1 (cockpitstrom.gd).
var cockpit: float = 1.0:
	set(neu):
		cockpit = neu
		_veraltet = true
## Wie weit die Türen offen sind, von 0 bis 1. Das stellen schleuse.gd und schiebetuer.gd ein.
var innen_offen: float = 0.0:
	set(neu):
		_veraltet = _veraltet or neu != innen_offen
		innen_offen = neu
var aussen_offen: float = 0.0:
	set(neu):
		_veraltet = _veraltet or neu != aussen_offen
		aussen_offen = neu
var bad_offen: float = 0.0:
	set(neu):
		_veraltet = _veraltet or neu != bad_offen
		bad_offen = neu
## Beim Druckausgleich blinkt das Licht in der Schleuse orange (schleuse.gd). Weiß heißt: normales Licht.
var schleusenfarbe := Color.WHITE:
	set(neu):
		_veraltet = _veraltet or neu != schleusenfarbe
		schleusenfarbe = neu
## Bei Alarm werden alle Lampen rot, von 0 bis 1 (intro.gd).
var alarm: float = 0.0:
	set(neu):
		_veraltet = _veraltet or neu != alarm
		alarm = neu

## Farbe und Stärke jedes Kreises, für jeden Bereich, und wie viel dort vom Himmel hinter den Fenstern ankommt.
var kreise: Array[PackedVector3Array] = []
var fensterlicht: PackedFloat32Array = []

var _an: Array[bool] = []
var _hell: PackedFloat32Array = []
var _stoffe: Array[ShaderMaterial] = []
var _veraltet: bool = true
## Was fest an einem Platz steht und sein Licht aus dem Gitter holt: Knoten und die Stelle im Schiff, an der es gemessen wird.
var _feste: Dictionary[Node, Vector3] = {}
## Was sich bewegt: Knoten und das Licht, das er gerade hat. Leer heißt: Er ist draußen.
var _bewegte: Dictionary[Node3D, PackedVector3Array] = {}
## Wo das Schiff gerade ist, und von dort aus die Richtung zur Sonne.
var _lage := Transform3D.IDENTITY
var _zur_sonne := Vector3.ZERO

@onready var gitter: Lichtgitter = load("res://modelle/innenlicht.tres")
@onready var raum: Innenraum = get_parent()


func _ready() -> void:
	for nummer in SCHALTBAR:
		_an.append(true)
		_hell.append(1.0)
	# Jedes Schiff braucht eigene Materialien, sonst schaltet man im Titelbild das Licht im Spiel mit aus.
	for bereich_: int in Bereich.values():
		_stoffe.append(load("res://szenen/material/%s.tres" % STOFFE[bereich_]).duplicate())
		_stoffe[-1].set_shader_parameter("fensterhoehe", FENSTERHOEHE)
		kreise.append(PackedVector3Array())
		fensterlicht.append(1.0)
	stoffe_geben(raum)
	for nummer in SCHALTER:
		var schalter := Lichtschalter.new()
		schalter.nummer = nummer
		schalter.lichter = self
		schalter.position = SCHALTER[nummer][0]
		schalter.rotation.y = deg_to_rad(SCHALTER[nummer][1])
		add_child(schalter)
		fest_beleuchten(schalter, schalter.position - schalter.basis.z * 0.15)
	for nummer in LAMPEN:
		var lampe := Lichtschalter.new()
		lampe.nummer = nummer
		lampe.lichter = self
		lampe.position = LAMPEN[nummer][0]
		lampe.kasten = LAMPEN[nummer][1]
		add_child(lampe)
	_verteilen()


## In welchem Raum ein Ort liegt. Dieselben Grenzen stehen in werkzeuge/schiff.py.
static func raum_bei(ort: Vector3) -> Kreis:
	if ort.z > 2.5:
		return Kreis.SCHLEUSE
	if ort.z > -2.4:
		return Kreis.LAGER
	if ort.z > -6.6:
		return Kreis.WOHNEN
	if ort.z > -10.6:
		if absf(ort.x) < 1.0:
			return Kreis.GANG
		if ort.x < 0.0:
			return Kreis.BAD if ort.z > -8.25 else Kreis.KABINE_LINKS
		return Kreis.UMKLEIDE if ort.z > -8.25 else Kreis.KABINE_RECHTS
	return Kreis.BRUECKE


static func bereich(raum_: Kreis) -> Bereich:
	match raum_:
		Kreis.SCHLEUSE: return Bereich.SCHLEUSE
		Kreis.BAD: return Bereich.BAD
		Kreis.BRUECKE: return Bereich.BRUECKE
	return Bereich.INNEN


## Gibt allen Modellen unter diesem Knoten die Materialien dieses Schiffs.
func stoffe_geben(knoten: Node) -> void:
	for bild: MeshInstance3D in knoten.find_children("*", "MeshInstance3D", true, false):
		if bild.mesh == null:
			continue
		for flaeche in bild.mesh.get_surface_count():
			var stoff := bild.mesh.surface_get_material(flaeche)
			var nummer := STOFFE.find(stoff.resource_path.get_file().get_basename()) if stoff else -1
			if nummer >= 0:
				bild.set_surface_override_material(flaeche, _stoffe[nummer])


# Schalten

func ist_an(nummer: Kreis) -> bool:
	return _an[nummer]


func schalten(nummer: Kreis, an: bool) -> void:
	if _an[nummer] == an:
		return
	_an[nummer] = an
	geschaltet.emit()


func umschalten(nummer: Kreis) -> void:
	schalten(nummer, not _an[nummer])


# Dinge, deren Licht nicht im Modell steht

## Alles unter diesem Knoten bekommt das Licht, das an dieser Stelle im Schiff ankommt, solange er dort steht.
func fest_beleuchten(knoten: Node, stelle: Vector3) -> void:
	_feste[knoten] = stelle
	_veraltet = true


## Alles unter diesem Knoten bekommt sein Licht aus dem Gitter, solange er im Schiff ist.
func mitlaufen_lassen(knoten: Node3D) -> void:
	_bewegte[knoten] = PackedVector3Array()


## Alle Bilder unter diesem Knoten, ihn selbst eingeschlossen.
static func bilder(knoten: Node) -> Array[GeometryInstance3D]:
	var alle: Array[GeometryInstance3D] = []
	alle.assign(knoten.find_children("*", "GeometryInstance3D", true, false))
	if knoten is GeometryInstance3D:
		alle.append(knoten)
	return alle


## licht kommt aus dem Lichtgitter: von oben, von den Seiten, von unten und der Himmel. Ohne licht gilt wieder das Wetter draußen.
static func licht_geben(knoten: Node, licht := PackedVector3Array()) -> void:
	for bild in bilder(knoten):
		bild.set_instance_shader_parameter("raum_oben", licht[0] if licht else Vector3.ZERO)
		bild.set_instance_shader_parameter("raum_seite", licht[1] if licht else Vector3.ZERO)
		bild.set_instance_shader_parameter("raum_unten", licht[2] if licht else Vector3.ZERO)
		bild.set_instance_shader_parameter("dunkel", 1.0 - licht[3].x if licht else 0.0)
		bild.set_instance_shader_parameter("tageslicht", -1.0 if licht else 1.0)


## Kommt die Sonne an diese Stelle im Schiff? rand sind die Meter, um die der Weg zu ihr ein Fenster verfehlen darf.
## Dieselbe Rechnung steht in innen.gdshader, dort für jede Stelle einer Wand.
func sonne_trifft(ort: Vector3, rand: float = UM_DIE_SONNE) -> bool:
	for i in FENSTER.size():
		var quer := FENSTERHOEHE[i].z > 0.5
		var schritt := _zur_sonne.z if quer else _zur_sonne.x
		if schritt * FENSTER[i].x <= 0.0 or (i == FENSTER.size() - 1 and aussen_offen == 0.0):
			continue
		var trifft := true
		for wand: float in [FENSTER[i].x, FENSTER[i].y]:
			var dort := ort + _zur_sonne * maxf((wand - (ort.z if quer else ort.x)) / schritt, 0.0)
			trifft = trifft and absf((dort.x if quer else dort.z) - FENSTER[i].z) < FENSTER[i].w + rand \
					and absf(dort.y - FENSTERHOEHE[i].x) < FENSTERHOEHE[i].y + rand
		if trifft:
			return true
	return false


## Sagt den Materialien, wo das Schiff und die Sonne gerade stehen.
func _sonne_verfolgen() -> void:
	var lage := raum.get_global_transform_interpolated()
	if lage != _lage:
		_lage = lage
		for stoff in _stoffe:
			stoff.set_shader_parameter("ins_schiff", lage.affine_inverse())
	var umgebung := get_tree().get_first_node_in_group("umgebung") as Umgebung
	var zur_sonne := (lage.basis.inverse() * umgebung.sonne.global_basis.z).normalized() if umgebung else Vector3.ZERO
	if not zur_sonne.is_equal_approx(_zur_sonne):
		_zur_sonne = zur_sonne
		_veraltet = true


func _process(delta: float) -> void:
	_sonne_verfolgen()
	for nummer in SCHALTBAR:
		var ziel := 1.0 if _an[nummer] else 0.0
		if _hell[nummer] != ziel:
			_hell[nummer] = move_toward(_hell[nummer], ziel, delta / DAUER)
			_veraltet = true
	if _veraltet:
		_verteilen()
	for knoten in _bewegte:
		_nachfuehren(knoten, delta)


## Passt das Licht an, wenn sich ein Knoten im Schiff bewegt. Es ändert sich weich, auch wenn er durch eine Tür geht.
func _nachfuehren(knoten: Node3D, delta: float) -> void:
	var ort := raum.to_local(knoten.global_position)
	var bisher := _bewegte[knoten]
	if not Innenraum.PLATZ.has_point(ort):
		if bisher:
			_bewegte[knoten] = PackedVector3Array()
			licht_geben(knoten)
			Innenraum.ebene_wechseln(knoten, false)
		return
	var ziel := gitter.licht(ort, self)
	if bisher:
		var folgen := 1.0 - exp(-12.0 * delta)
		for i in 4:
			ziel[i] = bisher[i].lerp(ziel[i], folgen)
	_bewegte[knoten] = ziel
	licht_geben(knoten, ziel)
	Innenraum.ebene_wechseln(knoten, true, sonne_trifft(ort))


## Rechnet aus, wie hell jeder Kreis in jedem Bereich ist, und sagt es den Materialien.
func _verteilen() -> void:
	_veraltet = false
	var grund := PackedVector3Array()
	var rot := Vector3(1.0, 0.12, 0.05)
	for nummer in SCHALTBAR:
		var farbe := LAMPENFARBE.lerp(rot, alarm)
		if nummer == Kreis.SCHLEUSE:
			farbe *= Vector3(schleusenfarbe.r, schleusenfarbe.g, schleusenfarbe.b)
		grund.append(farbe * _hell[nummer] * bordlicht)
	grund.append(SCHIRMFARBE * bordlicht)
	grund.append(Vector3.ONE * aussen_offen)
	for bereich_: int in Bereich.values():
		var hier := grund.duplicate()
		if bereich_ == Bereich.SCHLEUSE:
			for nummer in Kreis.LUKE:
				if nummer != Kreis.SCHLEUSE:
					hier[nummer] *= innen_offen
		else:
			hier[Kreis.SCHLEUSE] *= innen_offen
		if bereich_ == Bereich.BAD:
			for nummer in Kreis.LUKE:
				if nummer != Kreis.BAD:
					hier[nummer] *= bad_offen
		else:
			hier[Kreis.BAD] *= bad_offen
		if bereich_ == Bereich.BRUECKE:
			hier[Kreis.SCHIRME] *= schirme_der_bruecke * cockpit
		kreise[bereich_] = hier
		fensterlicht[bereich_] = {Bereich.SCHLEUSE: innen_offen, Bereich.BAD: bad_offen}.get(bereich_, 1.0)
		_stoffe[bereich_].set_shader_parameter("fensterlicht", fensterlicht[bereich_])
		_stoffe[bereich_].set_shader_parameter("kreis", hier)
		var offen := FENSTER.duplicate()
		offen[-1].w = offen[-1].w * aussen_offen if aussen_offen > 0.0 else -1.0
		_stoffe[bereich_].set_shader_parameter("fenster", offen)
	gitter.vergessen()
	for knoten: Node in _feste:
		if is_instance_valid(knoten):
			licht_geben(knoten, gitter.licht(_feste[knoten], self))
			fest_legen(knoten, sonne_trifft(_feste[knoten]))
	verteilt.emit()


## Dinge mit Lack, die einen festen Platz haben: Fenster und Wände prüft ihr Material nicht selbst. Wo keine Sonne hinkommt,
## liegen sie deshalb auf einer Ebene, die sie auslässt.
static func fest_legen(knoten: Node, in_der_sonne: bool) -> void:
	for bild in bilder(knoten):
		bild.layers = Innenraum.EBENE_DRINNEN[1][0 if in_der_sonne else 1]


# Spielstand

func daten() -> Array:
	return _an.duplicate()


## In älteren Spielständen fehlen die kleinen Lampen. Dann brennen sie.
func laden(gespeichert: Array) -> void:
	for nummer in SCHALTBAR:
		_an[nummer] = bool(gespeichert[nummer]) if nummer < gespeichert.size() else true
		_hell[nummer] = 1.0 if _an[nummer] else 0.0
	_verteilen()
	geschaltet.emit()
