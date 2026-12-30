class_name Hoehlen
extends Node3D
## Alle Höhlen des Planeten: wo sie liegen, was darin wächst und wie es drinnen dunkel wird.
##
## Ein neues Spiel lost die Plätze aus (auslosen), danach stehen sie im Spielstand. Die Regel:
##   1. Die erste Höhle ist klein und liegt im felsigen Hügel vor dem Raumschiff, der Eingang zeigt zum Schiff.
##   2. Dazu kommen eine Höhle mit See, eine große, eine mittlere und eine, deren Form der Zufall bestimmt.
##   3. Ihre Plätze zieht der Zufall aus allen Hängen, die steil und dick genug sind und die man zu Fuß erreicht.
##      Zwischen zwei Höhlen liegen mindestens ABSTAND Meter.
##   4. An jeder Erzstelle wächst Eisen oder Kohle, von beidem gleich viel. Welche Stelle was bekommt, ist Zufall.
##
## Wer den Eingang einer Höhle aus der Nähe sieht, hat sie entdeckt. Ab dann steht sie auf der Karte (kartenfenster.gd).

## Alles in einer Höhle liegt auf Bildebene 13. Sonne und Fülllicht lassen diese Ebene weg (umgebung.gd).
const EBENE := 1 << 12
## Die vier Richtungen, in die eine Höhle in den Berg führen kann (x und z).
const RICHTUNGEN: Array[Vector2i] = [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(1, 0)]
## So weit liegen zwei Eingänge mindestens auseinander, in Metern.
const ABSTAND := 45.0
## Um so viele Meter darf das Gelände über einer Höhle höher werden, damit ihre Decke nicht herausschaut.
const AUFFUELLEN := 1.5
## So groß ist der Umkreis um den Hügel mit der ersten Höhle.
const HUEGEL := 30.0

## Für jede Höhle: form (siehe hoehlenplan.gd), ort (x und z), richtung (Platz in RICHTUNGEN), hoehe (der Schwelle)
## erze (was an jeder Erzstelle wächst) und entdeckt (0, solange man sie nicht kennt, sonst als wievielte man sie gefunden hat).
## Gilt für das laufende Spiel und wird gespeichert.
static var lage: Array[Dictionary] = []

## Die Höhle, in der die Kamera gerade ist, oder null.
var aktuelle: Hoehle
## Wie sehr man drinnen ist, von 0 (draußen) bis 1. Ändert sich langsam, wie sich Augen an die Dunkelheit gewöhnen.
var drinnen: float = 0.0
## Tiefe und Tageslicht, die Hände und Werkzeug zuletzt bekommen haben.
var _licht := Vector2(0, 1)

@onready var spieler: Spieler = $"../Spieler"
@onready var umgebung: Umgebung = $"../Umgebung"


## Sucht die Plätze für ein neues Spiel. Der Boden braucht dafür schon seine Höhen, aber noch kein Netz.
static func auslosen(boden: Gelaende) -> void:
	lage.clear()
	var plaetze := _plaetze(boden)
	plaetze.shuffle()
	var huegel := Vector2(Gelaende.BERGE[-1].x, Gelaende.BERGE[-1].y)
	for form: String in ["klein", "see", "gross", "mittel", ["klein", "mittel", "gross"].pick_random()]:
		var erste := lage.is_empty()
		# Passt die Form nirgends mehr hin, wird es eine kleinere.
		for versuch: String in [form, "mittel", "klein"]:
			var platz := _platz_finden(boden, plaetze, versuch, huegel, erste)
			if platz.is_empty():
				continue
			platz.form = versuch
			platz.erze = _erze_auslosen(Hoehlenplan.LISTE[versuch].stellen.size())
			platz.entdeckt = 0
			lage.append(platz)
			break


static func _erze_auslosen(anzahl: int) -> Array:
	var erze := []
	for i in anzahl:
		erze.append("Eisen" if i % 2 == 0 else "Kohle")
	erze.shuffle()
	return erze


## Alle Stellen am Hang, an denen ein Eingang möglich ist. Ob der Raum dahinter passt, prüft _passt().
static func _plaetze(boden: Gelaende) -> Array[Dictionary]:
	var plaetze: Array[Dictionary] = []
	var zu_fuss := boden.erreichbar()
	for x in range(-244, 245, 4):
		for z in range(-244, 245, 4):
			var ort := Vector2(x, z)
			var eben := boden.punkthoehe(ort)
			if eben < 2.5 or eben > 30.0 or ort.length() < 60.0:
				continue
			for nummer in RICHTUNGEN.size():
				var tief := Vector2(RICHTUNGEN[nummer])
				var quer := Vector2(-tief.y, tief.x)
				var hinten := boden.punkthoehe(ort + tief * 10.0) - eben
				var vorn := boden.punkthoehe(ort - tief * 8.0) - eben
				if hinten < 3.0 or hinten > 12.0 or vorn < -5.5 or vorn > 0.5:
					continue
				if absf(boden.punkthoehe(ort + quer * 6.0) - boden.punkthoehe(ort - quer * 6.0)) > 5.0:
					continue
				if not zu_fuss.has(Vector2i(ort - tief * 12.0) / 4) or boden.abstand_zum_fluss(ort - tief * 4.0) < 10.0:
					continue
				if Schiffsteile.lage.any(func(teil: Dictionary) -> bool: return ort.distance_to(teil.ort) < 18.0):
					continue
				plaetze.append({"ort": Vector2i(ort), "richtung": nummer, "hoehe": eben})
	return plaetze


static func _platz_finden(boden: Gelaende, plaetze: Array[Dictionary], form: String, huegel: Vector2, erste: bool) -> Dictionary:
	for platz in plaetze:
		var ort := Vector2(platz.ort)
		var am_huegel := ort.distance_to(huegel) < HUEGEL
		if am_huegel != erste or (erste and Vector2(RICHTUNGEN[platz.richtung]).dot(ort.normalized()) < 0.8):
			continue
		if lage.any(func(andere: Dictionary) -> bool: return ort.distance_to(Vector2(andere.ort)) < ABSTAND):
			continue
		if _passt(boden, platz, form):
			return platz.duplicate()
	return {}


## Ist der Berg über dem ganzen Raum hoch genug?
static func _passt(boden: Gelaende, platz: Dictionary, form: String) -> bool:
	var tief := Vector2(RICHTUNGEN[platz.richtung])
	var quer := Vector2(-tief.y, tief.x)
	for punkt: Vector3 in Hoehlenplan.LISTE[form].decke:
		var natur := boden.punkthoehe(Vector2(platz.ort) + quer * punkt.x - tief * punkt.y)
		if Gelaende.geformt(natur, platz.hoehe, absf(punkt.x), -punkt.y) < platz.hoehe + punkt.z - AUFFUELLEN:
			return false
	return true


## Aus dem Spielstand.
static func lage_laden(daten: Array) -> void:
	lage.clear()
	for eintrag: Dictionary in daten:
		lage.append({
			"form": eintrag.form, "ort": Vector2i(int(eintrag.ort[0]), int(eintrag.ort[1])), "richtung": int(eintrag.richtung),
			"hoehe": eintrag.hoehe, "erze": eintrag.erze, "entdeckt": int(eintrag.get("entdeckt", 0)),
		})


static func lage_als_daten() -> Array:
	return lage.map(func(eintrag: Dictionary) -> Dictionary:
		var daten := eintrag.duplicate()
		daten.ort = [eintrag.ort.x, eintrag.ort.y]
		return daten)


## Stimmt, was im Spielstand über die Höhlen steht?
static func daten_passen(daten: Array) -> bool:
	return daten.all(func(eintrag: Variant) -> bool:
		return eintrag is Dictionary and Hoehlenplan.LISTE.has(eintrag.get("form")) and eintrag.get("ort") is Array \
				and eintrag.ort.size() == 2 and int(eintrag.get("richtung", -1)) in range(RICHTUNGEN.size()) \
				and eintrag.get("hoehe") is float and eintrag.get("erze") is Array \
				and eintrag.erze.size() == Hoehlenplan.LISTE[eintrag.form].stellen.size())


## Steht hier ein Eingang mit seinem Vorplatz? abstand sind Meter drumherum, die auch frei bleiben sollen.
static func im_weg(ort: Vector2, abstand: float) -> bool:
	for eintrag in lage:
		var weg := ort - Vector2(eintrag.ort)
		var tief := Vector2(RICHTUNGEN[eintrag.richtung])
		if absf(weg.cross(tief)) < 5.0 + abstand and absf(weg.dot(tief) + 1.0) < 7.0 + abstand:
			return true
	return false


## Liegt dieser Ort zwischen den Felsen eines Eingangs? Dort passt kein Fahrzeug hindurch.
static func im_tor(ort: Vector2) -> bool:
	for eintrag in lage:
		var weg := ort - Vector2(eintrag.ort)
		var tief := Vector2(RICHTUNGEN[eintrag.richtung])
		if absf(weg.cross(tief)) < 4.0 and absf(weg.dot(tief) - 2.0) < 3.0:
			return true
	return false


## Liegt hier unter dem Boden ein Raum? Schwere Felsen würden dort durch die Decke ragen.
static func darunter(ort: Vector2) -> bool:
	for eintrag in lage:
		var weg := ort - Vector2(eintrag.ort)
		var tief := Vector2(RICHTUNGEN[eintrag.richtung])
		var hier := Vector2(weg.dot(Vector2(-tief.y, tief.x)), -weg.dot(tief))
		for punkt: Vector3 in Hoehlenplan.LISTE[eintrag.form].decke:
			if hier.distance_squared_to(Vector2(punkt.x, punkt.y)) < 5.0:
				return true
	return false


## So heißt eine entdeckte Höhle auf der Karte.
static func name_von(eintrag: Dictionary) -> String:
	return "Höhle %d" % eintrag.entdeckt


## Wo die Höhle steht und wohin sie zeigt: Der Nullpunkt ist die Mitte der Schwelle, nach -Z geht es in den Berg.
static func platz(eintrag: Dictionary) -> Transform3D:
	var tief := Vector3(RICHTUNGEN[eintrag.richtung].x, 0, RICHTUNGEN[eintrag.richtung].y)
	return Transform3D(Basis(tief.cross(Vector3.UP), Vector3.UP, -tief), Vector3(eintrag.ort.x, eintrag.hoehe, eintrag.ort.y))


## Der Platz vor dem Eingang, dort steht ihr Wegpunkt.
static func vorplatz(eintrag: Dictionary) -> Vector3:
	return platz(eintrag) * Vector3(0, 0, 2.5)


## Diese Höhle bekommt die nächste Nummer und steht ab jetzt auf der Karte.
static func entdecken(eintrag: Dictionary) -> void:
	eintrag.entdeckt = 1 + lage.reduce(func(bisher: int, andere: Dictionary) -> int: return maxi(bisher, andere.entdeckt), 0)


func _enter_tree() -> void:
	for eintrag in lage:
		add_child(Hoehle.new(eintrag))


## Viermal in der Sekunde genügt, so schnell ist niemand an einem Eingang vorbei.
func _physics_process(_delta: float) -> void:
	if Engine.get_physics_frames() % 15 != 0 or spieler.tot:
		return
	for hoehle: Hoehle in get_children():
		if hoehle.eintrag.entdeckt == 0 and (hoehle == aktuelle or hoehle.zu_sehen(spieler)):
			entdecken(hoehle.eintrag)
			Klang.spielen("scan")
			spieler.anzeige.melden("Höhle entdeckt. Sie steht jetzt auf der Karte ({karte})")
			return


## Die Höhle an diesem Ort, oder null, wenn er draußen liegt.
func bei(ort: Vector3) -> Hoehle:
	for hoehle: Hoehle in get_children():
		if hoehle.enthaelt(ort):
			return hoehle
	return null


## Wie hoch das Wasser an diesem Ort steht: draußen das Meer, in einer Höhle der See. Ohne See liegt es unendlich tief.
func wasserspiegel(ort: Vector3) -> float:
	var hoehle := bei(ort)
	return hoehle.wasserspiegel(ort) if hoehle else Gelaende.WASSER


func _process(delta: float) -> void:
	var ort := spieler.kamera.global_position
	aktuelle = bei(ort)
	drinnen = move_toward(drinnen, aktuelle.tiefe(ort) if aktuelle else 0.0, delta / 1.5)
	umgebung.hoehle = drinnen
	# Werkzeug, Hände und Begleiter werden genauso dunkel wie die Wände daneben.
	var licht := Vector2(aktuelle.tiefe(ort), aktuelle.tageslicht(ort)) if aktuelle else Vector2(0, 1)
	if licht.is_equal_approx(_licht) and _licht.x == 0.0:
		return
	_licht = licht
	beleuchten(spieler.kamera, licht.x, licht.y)
	if spieler.begleiter:
		beleuchten(spieler.begleiter.koerper, licht.x, licht.y)


## Stellt ein, wie dunkel es um alle Bilder unter diesem Knoten ist. tiefe geht von 0 (draußen) bis 1 (tief drinnen),
## licht ist das Tageslicht, das dort noch ankommt (0 bis 1). Siehe shader/lack.gdshader und natur.gdshader.
static func beleuchten(knoten: Node, tiefe: float, licht: float) -> void:
	for bild: GeometryInstance3D in knoten.find_children("*", "GeometryInstance3D", true, false):
		bild.set_instance_shader_parameter("dunkel", tiefe)
		bild.set_instance_shader_parameter("tageslicht", licht)
