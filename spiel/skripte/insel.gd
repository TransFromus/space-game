class_name Insel
extends Node3D
## Baut die Landschaft auf und verteilt Bäume, Steine, Felsen und Schiffsteile darin.

## Auf jedem Feld dieser Größe (in Metern) steht höchstens ein Baum.
const BAUMABSTAND := 5.5
## Jede Baumart hat zwei Modelle. Das zweite heißt genauso, mit _2 am Ende.
const LAUBBAEUME: Array[String] = ["baum_eiche", "baum_buche", "baum_linde", "baum_ahorn", "baum_birke"]
const NADELBAEUME: Array[String] = ["baum_fichte", "baum_tanne", "baum_kiefer"]
const STEINE: Array[String] = ["stein_a", "stein_b", "stein_c", "stein_d"]
const ERZE: Dictionary[String, Array] = {"Eisen": ["eisenerz_a", "eisenerz_b"], "Kohle": ["kohle_a", "kohle_b"]}
## Die Felsen, in denen das Erz draußen sitzt, mit der Mitte des Lochs (ERZPLATZ in werkzeuge/natur.py).
const ERZFELSEN: Dictionary[String, Vector3] = {"erzfels_a": Vector3(0, 0.88, 0.86), "erzfels_b": Vector3(0.05, 0.98, 0.8)}
const FELSEN: Array[String] = ["fels_a", "fels_b", "fels_c"]
const SCHIFFSTEIL := preload("res://szenen/schiffsteil.tscn")

@export var anzahl_steine: int = 290
## Eisen und Kohle gibt es an der Oberfläche nur selten. Das meiste liegt in den Höhlen (hoehlen.gd).
@export var anzahl_eisen: int = 8
@export var anzahl_kohle: int = 6
@export var anzahl_felsen: int = 80

var _zufall := RandomNumberGenerator.new()
## Schon geladene Szenen der Rohstoffe.
var _szenen: Dictionary[String, PackedScene] = {}
## Hier liegen Schiffsteile. Drumherum bleibt Platz frei.
var _freihalten: Array[Vector2] = []

@onready var gelaende: Gelaende = $Boden


## Läuft vor allen anderen Skripten der Szene, denn die brauchen den fertigen Boden.
func _enter_tree() -> void:
	# Wo Schiffsteile und Höhlen liegen, muss vor den Bäumen feststehen.
	var spielstand := ($Spielstand as Spielstand).lesen()
	$Boden.hoehen_berechnen()
	if spielstand.is_empty():
		Schiffsteile.auslosen()
		Hoehlen.auslosen($Boden)
	else:
		Schiffsteile.lage_laden(spielstand.fundorte)
		Hoehlen.lage_laden(spielstand.hoehlen)
	$Boden.bauen()


func _ready() -> void:
	_zufall.seed = gelaende.startzahl
	for nummer in Schiffsteile.LISTE.size():
		_schiffsteil_ablegen(nummer)
	_baeume_verteilen()
	_steine_verteilen()
	_erze_verteilen("Eisen", anzahl_eisen)
	_erze_verteilen("Kohle", anzahl_kohle)
	_hoehlen_fuellen()
	_felsen_verteilen()
	$Bewuchs.pflanzen(gelaende, $Spieler)


## Sucht rund um den geplanten Fundort die nächste ebene und trockene Stelle.
func _schiffsteil_ablegen(nummer: int) -> void:
	var wunsch: Vector2 = Schiffsteile.lage[nummer].ort
	var ort := wunsch
	for versuch in 400:
		if _ist_platz(ort, 0.3, 4.0):
			break
		# In einer Spirale nach außen suchen.
		ort = wunsch + Vector2.from_angle(versuch * 2.4) * sqrt(versuch) * 1.2
	_freihalten.append(ort)
	var teil: Schiffsteil = SCHIFFSTEIL.instantiate()
	teil.nummer = nummer
	# Ein unterwegs abgelegtes Teil liegt woanders. Der freie Platz bleibt trotzdem am ersten Fundort.
	ort = Schiffsteile.lage[nummer].get("liegt", ort)
	teil.position = Vector3(ort.x, gelaende.hoehe(ort.x, ort.y), ort.y)
	teil.rotation.y = Schiffsteile.lage[nummer].get("richtung", 0.0)
	add_child(teil)


func _baeume_verteilen() -> void:
	var felder := int(Gelaende.BREITE / 2.0 / BAUMABSTAND)
	for x in range(-felder, felder):
		for z in range(-felder, felder):
			var ort := (Vector2(x, z) + Vector2(_zufall.randf(), _zufall.randf()) * 0.75) * BAUMABSTAND
			# Auf der Wiese stehen nur einzelne Bäume, im Wald ist fast jedes Feld besetzt.
			var chance := lerpf(0.045, 0.8, gelaende.walddichte(ort.x, ort.y))
			if _zufall.randf() > chance or not _ist_platz(ort, 0.6, 2.0):
				continue
			var hoehe := gelaende.platzhoehe(ort.x, ort.y)
			# Oben in den Bergen wachsen Nadelbäume, unten meist Laubbäume.
			var nadel := _zufall.randf() < smoothstep(4.0, 11.0, hoehe) * 0.9 + 0.12
			var sorten := NADELBAEUME if nadel else LAUBBAEUME
			_rohstoff_setzen("Holz", sorten, ort, _zufall.randf_range(0.8, 1.25), 0.08)


func _steine_verteilen() -> void:
	var gesetzt := 0
	while gesetzt < anzahl_steine:
		# Die Wurzel sorgt dafür, dass die Steine gleichmäßig verteilt sind und nicht in der Mitte klumpen.
		var ort := Vector2.from_angle(_zufall.randf() * TAU) * lerpf(12.0, 240.0, sqrt(_zufall.randf()))
		if _ist_platz(ort, 0.7, 2.5):
			_rohstoff_setzen("Stein", STEINE, ort, _zufall.randf_range(0.5, 0.75), 0.2)
			gesetzt += 1


## Erz liegt nicht am Raumschiff, sondern weiter draußen und vor allem in den Bergen.
func _erze_verteilen(art: String, anzahl: int) -> void:
	var gesetzt := 0
	while gesetzt < anzahl:
		var ort := Vector2.from_angle(_zufall.randf() * TAU) * lerpf(45.0, 240.0, sqrt(_zufall.randf()))
		if gelaende.platzhoehe(ort.x, ort.y) < 8.0 and _zufall.randf() > 0.12:
			continue
		if _ist_platz(ort, 0.8, 3.0):
			_erzfels_setzen(art, ort)
			gesetzt += 1


## Ein großer Fels, in dem Erz sitzt. Das Loch zeigt den Hang hinunter oder zur Seite, je nachdem, wo man davor stehen kann.
func _erzfels_setzen(art: String, ort: Vector2) -> void:
	var modell: String = ERZFELSEN.keys()[_zufall.randi() % ERZFELSEN.size()]
	var gross := _zufall.randf_range(0.95, 1.25)
	var hinunter := gelaende.normale(ort.x, ort.y)
	var drehung := _standseite(ort, atan2(hinunter.x, hinunter.z) + _zufall.randf_range(-0.3, 0.3), gross)
	var platz := Transform3D(Basis(Vector3.UP, drehung).scaled(Vector3.ONE * gross), gelaende.auf_boden(Vector3(ort.x, 0, ort.y)) + Vector3.DOWN * 0.12)
	var fels := _fester_fels(Modelle.netz(modell), Modelle.netz(modell).create_trimesh_shape(), platz)
	fels.add_to_group("erzfelsen")
	_freihalten.append(ort)
	_erz_setzen(art, platz * ERZFELSEN[modell], drehung, gross, null)


## Die Richtung, in der man vor dem Fels gut steht: möglichst den Hang hinunter, aber nicht an einer Kante.
func _standseite(ort: Vector2, wunsch: float, gross: float) -> float:
	var mitte := gelaende.hoehe(ort.x, ort.y)
	for versatz: float in [0.0, 0.8, -0.8, 1.4, -1.4, 2.2, -2.2, PI]:
		var vorn := ort + Vector2(sin(wunsch + versatz), cos(wunsch + versatz)) * 2.2 * gross
		var stufe := gelaende.hoehe(vorn.x, vorn.y) - mitte
		if stufe > -0.9 and stufe < 0.4:
			return wunsch + versatz
	return wunsch


## Setzt Erz in ein Loch: ort ist die Mitte der Öffnung, drehung sagt, wohin sie zeigt.
func _erz_setzen(art: String, ort: Vector3, drehung: float, groesse: float, hoehle: Hoehle) -> void:
	var erz := _neuer_rohstoff(art, ERZE[art], groesse, hoehle)
	erz.position = ort
	erz.rotation.y = drehung
	add_child(erz)


## In jedem Loch einer Höhlenwand sitzt, was dafür ausgelost wurde.
func _hoehlen_fuellen() -> void:
	for hoehle: Hoehle in $Hoehlen.get_children():
		for nummer in hoehle.erze.size():
			_erz_setzen(hoehle.erze[nummer], hoehle.stelle(nummer), hoehle.rotation.y + hoehle.plan.richtungen[nummer], _zufall.randf_range(0.95, 1.08), hoehle)


## Setzt einen Baum oder Stein ins Gelände.
func _rohstoff_setzen(art: String, sorten: Array, ort: Vector2, groesse: float, tief: float) -> void:
	var rohstoff := _neuer_rohstoff(art, sorten, groesse, null)
	# Direkt am Raumschiff ist alles sauber, damit der Anfang leicht ist.
	rohstoff.unrein = rohstoff.unrein and ort.length() > 22.0
	# Etwas im Boden versenkt, damit am Hang nichts schwebt.
	rohstoff.position = gelaende.auf_boden(Vector3(ort.x, 0, ort.y)) + Vector3.DOWN * tief
	rohstoff.rotation.y = _zufall.randf() * TAU
	add_child(rohstoff)


## Ein Rohstoff mit ausgelostem Modell. Der Ort fehlt noch.
func _neuer_rohstoff(art: String, sorten: Array, groesse: float, hoehle: Hoehle) -> Rohstoff:
	if not _szenen.has(art):
		_szenen[art] = load(Rohstoffe.LISTE[art].szene)
	var rohstoff: Rohstoff = _szenen[art].instantiate()
	rohstoff.modell = sorten[_zufall.randi() % sorten.size()]
	rohstoff.hoehle = hoehle
	if art == "Holz" and _zufall.randf() < 0.5:
		rohstoff.modell += "_2"
	rohstoff.groesse = groesse
	rohstoff.unrein = _zufall.randf() < Rohstoffe.ANTEIL_UNREIN
	return rohstoff


## Ein Fels, den man nicht abbauen kann.
func _fester_fels(netz: Mesh, form: Shape3D, platz: Transform3D) -> StaticBody3D:
	var fels := StaticBody3D.new()
	fels.transform = platz.orthonormalized()
	var bild := MeshInstance3D.new()
	bild.mesh = netz
	bild.scale = platz.basis.get_scale()
	var kollision := CollisionShape3D.new()
	kollision.shape = form
	kollision.scale = bild.scale
	fels.add_child(bild)
	fels.add_child(kollision)
	add_child(fels)
	return fels


## Große Felsen in den Bergen. Man kann sie nicht abbauen, nur drumherum gehen.
func _felsen_verteilen() -> void:
	var schon := _freihalten.size()
	for versuch in anzahl_felsen * 30:
		var ort := Vector2.from_angle(_zufall.randf() * TAU) * lerpf(30.0, 245.0, sqrt(_zufall.randf()))
		if gelaende.platzhoehe(ort.x, ort.y) < 10.0 and _zufall.randf() > 0.06 or not _ist_platz(ort, 1.2, 6.0) or Hoehlen.darunter(ort):
			continue
		var netz := Modelle.netz(FELSEN[_zufall.randi() % FELSEN.size()])
		var platz := Vector3(ort.x, gelaende.rasterhoehe(ort.x, ort.y) - 0.8 - gelaende.steigung(ort.x, ort.y) * 1.5, ort.y)
		var drehung := Basis(Vector3.UP, _zufall.randf() * TAU)
		_fester_fels(netz, Modelle.form(netz), Transform3D(drehung.scaled(Vector3.ONE * _zufall.randf_range(0.5, 1.1)), platz))
		_freihalten.append(ort)
		if _freihalten.size() >= anzahl_felsen + schon:
			return


func _ist_platz(ort: Vector2, steil: float, abstand: float) -> bool:
	# Rund um das Raumschiff und vor seiner Rampe bleibt es frei, genauso vor den Höhlen.
	if Raumschiff.ALTE_GRUNDFLAECHE.grow(4.0).has_point(ort) or ort.length() < 12.0 or Hoehlen.im_weg(ort, abstand * 0.5):
		return false
	if gelaende.platzhoehe(ort.x, ort.y) < 1.2 or gelaende.platzsteigung(ort.x, ort.y) > steil:
		return false
	for frei in _freihalten:
		if ort.distance_to(frei) < abstand:
			return false
	return true
