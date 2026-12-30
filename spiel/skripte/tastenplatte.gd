class_name Tastenplatte
extends StaticBody3D
## Eine Platte mit flachen Tasten: auf dem Pult, an der Decke, an den Bildschirmen der Brücke und neben jeder Tür.
## Alle Tasten einer Platte sind Kopien eines einzigen Netzes, das spart Rechenzeit. Welche gemeint ist, wird aus dem Blick
## ausgerechnet. Die Tasten liegen in der Ebene y = 0 und zeigen nach oben (+y), alle Maße sind in Metern.

## So hoch steht eine Taste über der Platte, und so weit geht sie beim Drücken hinein.
const HOCH := 0.012
const HUB := 0.008
## So knapp darf man neben eine Taste schauen.
const RAND := 0.008
## So hell leuchtet eine Taste, die an ist, und so dunkel wird eine, die aus ist.
const GLUT := 0.85
const DUNKEL := 0.45
## Im Cockpit sitzt unter jeder Kappe eine kleine Lampe. Man sieht sie deutlicher leuchten, und aus ist sie dunkler.
const GLUT_IM_COCKPIT := 1.1
const KERN := 0.9
const DUNKEL_IM_COCKPIT := 0.68
## So weit reicht ihr Schein auf der Platte, und so weit liegt er über ihr.
const SCHEIN := 0.032
const SCHEINHOEHE := 0.0012
const SCHEINSTAERKE := 0.55


class Taste:
	## Die Mitte auf der Platte (x und z) und die Größe
	var ort: Vector2
	var groesse: Vector2
	var farbe: Color
	## So heißt sie auf dem Bildschirm daneben. Die meisten haben keinen Namen.
	var aufschrift: String = ""
	## Was passiert, wenn man sie drückt. Das steht in der Bildmitte. Leer heißt: Sie ist gesperrt, dann steht der Grund in sperre.
	var aufgabe: String
	var sperre: String
	var aktion: Callable
	var an: bool = false
	## Blinkt langsam: Sie ist als Nächstes dran.
	var blinkt: bool = false
	## Wie tief sie gerade gedrückt ist, von 0 bis 1.
	var druck: float = 0.0
	## Sie geht auch, wenn das Cockpit aus ist. Das gilt nur für den Startknopf.
	var immer: bool = false
	## Wie hoch sie über der Platte sitzt, in Metern, und wie weit sie vom Startknopf weg ist.
	var hoehe: float = 0.0
	var weg: float = 0.0


var tasten: Array[Taste] = []
## Im Cockpit hängen alle Tasten am selben Strom. Neben den Türen im Schiff ist hier nichts eingetragen, dort leuchten sie immer.
var strom: Cockpitstrom
## So heißt das Modell, aus dem alle Tasten dieser Platte sind.
var modell: String = "taste"

var _netz := MultiMeshInstance3D.new()
var _schein: MultiMeshInstance3D
var _form := CollisionShape3D.new()
var _zeit: float = 0.0
var _alle_neu: bool = false
var _bordlicht: float = 1.0


func _init() -> void:
	# Nur der Blick trifft die Platte, beim Laufen stößt man nicht an ihr an.
	collision_layer = Innenraum.NUR_BLICK
	collision_mask = 0
	_form.shape = BoxShape3D.new()
	add_child(_form)
	_netz.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_netz.layers = Innenraum.EBENE
	add_child(_netz)


func taste(ort: Vector2, groesse: Vector2, farbe: Color, aufgabe: String, aktion: Callable) -> Taste:
	var neu := Taste.new()
	neu.ort = ort
	neu.groesse = groesse
	neu.farbe = farbe
	neu.aufgabe = aufgabe
	neu.aktion = aktion
	tasten.append(neu)
	return neu


## Baut das Netz und die Kollision, wenn alle Tasten angelegt sind.
func aufbauen() -> void:
	_netz.multimesh = _viele(Modelle.netz(modell))
	if strom:
		var viereck := PlaneMesh.new()
		viereck.size = Vector2.ONE
		_schein = MultiMeshInstance3D.new()
		_schein.multimesh = _viele(viereck)
		_schein.material_override = preload("res://szenen/material/tastenschein.tres")
		_schein.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_schein.layers = Innenraum.EBENE
		add_child(_schein)
		strom.geaendert.connect(auffrischen)
		strom.lichter.verteilt.connect(_stromausfall)
	var flaeche := Rect2(tasten[0].ort, Vector2.ZERO)
	for hier in tasten:
		flaeche = flaeche.merge(Rect2(hier.ort - hier.groesse / 2.0, hier.groesse))
	(_form.shape as BoxShape3D).size = Vector3(flaeche.size.x + 2.0 * RAND, HOCH * 2.0, flaeche.size.y + 2.0 * RAND)
	_form.position = Vector3(flaeche.get_center().x, 0.0, flaeche.get_center().y)
	for i in tasten.size():
		_zeichnen(i)
	auffrischen()


func _viele(netz: Mesh) -> MultiMesh:
	var viele := MultiMesh.new()
	viele.transform_format = MultiMesh.TRANSFORM_3D
	viele.use_colors = true
	viele.use_custom_data = true
	viele.mesh = netz
	viele.instance_count = tasten.size()
	return viele


## Zeigt gleich, welche Tasten leuchten. Aufrufen, wenn sich bei einer etwas geändert hat.
func auffrischen() -> void:
	_alle_neu = true
	set_physics_process(true)


## Wird es im Schiff dunkel oder wieder hell, ändern sich auch die Lampen im Cockpit.
func _stromausfall() -> void:
	if strom.lichter.bordlicht != _bordlicht:
		_bordlicht = strom.lichter.bordlicht
		auffrischen()


## Wie hell eine Taste gerade leuchtet, von 0 bis 1.
func _leuchtet(hier: Taste) -> float:
	var hell := 1.0 if hier.an else 0.0
	if hier.blinkt:
		hell = 0.5 + 0.5 * sin(_zeit * 4.0)
	if strom == null:
		return hell
	# Jeder Druck lässt sie kurz aufleuchten, auch wenn sie nichts schaltet.
	hell = maxf(hell, hier.druck * hier.druck)
	return hell if hier.immer and not strom.wach else strom.licht(hier.weg, hell)


func _zeichnen(i: int) -> void:
	var hier := tasten[i]
	var hell := _leuchtet(hier)
	var ort := Vector3(hier.ort.x, hier.hoehe - HUB * hier.druck, hier.ort.y)
	var viele := _netz.multimesh
	viele.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(hier.groesse.x, HOCH, hier.groesse.y)), ort))
	viele.set_instance_color(i, hier.farbe.lerp(Farben.TINTE, (1.0 - hell) * (DUNKEL_IM_COCKPIT if strom else DUNKEL)))
	viele.set_instance_custom_data(i, Color(hell * GLUT_IM_COCKPIT, KERN, 0, 0) if strom else Color(hell * GLUT, 0, 0, 0))
	if _schein == null:
		return
	var halb := hier.groesse / 2.0
	ort.y = hier.hoehe + SCHEINHOEHE
	_schein.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(hier.groesse.x + 2.0 * SCHEIN, 1.0, hier.groesse.y + 2.0 * SCHEIN)), ort))
	_schein.multimesh.set_instance_color(i, hier.farbe)
	_schein.multimesh.set_instance_custom_data(i, Color(hell * SCHEINSTAERKE, halb.x, halb.y, SCHEIN))


## Bewegt nur, was sich gerade bewegt. Ruht alles, macht die Platte Pause. Gemalt wird im Takt der Physik, weil auch das Schiff
## sich in diesem Takt bewegt.
func _physics_process(delta: float) -> void:
	_zeit += delta
	if strom and _alle_neu:
		for hier in tasten:
			hier.weg = strom.weg(ort_von(hier))
	var alle := _alle_neu or (strom and strom.unruhig())
	var ruhig := not alle
	_alle_neu = false
	for i in tasten.size():
		var hier := tasten[i]
		if hier.druck > 0.0 or hier.blinkt:
			ruhig = false
			hier.druck = move_toward(hier.druck, 0.0, delta * 6.0)
		elif not alle:
			continue
		_zeichnen(i)
	if ruhig:
		set_physics_process(false)


## Die Taste, auf die jemand mit diesem Auge schaut, oder null. Vorn ist -z, wie bei jeder Kamera.
func im_blick(auge: Transform3D, reichweite: float = 3.0) -> Taste:
	var lage := global_transform.affine_inverse() * auge
	var richtung := -lage.basis.z
	if richtung.y > -0.01 or lage.origin.y < 0.0:
		return null
	var weit := (HOCH - lage.origin.y) / richtung.y
	if weit < 0.0 or weit > reichweite:
		return null
	var punkt := lage.origin + richtung * weit
	var beste: Taste = null
	var daneben := RAND
	for hier in tasten:
		var weg := (Vector2(punkt.x, punkt.z) - hier.ort).abs() - hier.groesse / 2.0
		var abstand := maxf(weg.x, weg.y)
		if abstand < daneben:
			daneben = abstand
			beste = hier
	return beste


func getroffen(auge: Transform3D) -> bool:
	return im_blick(auge) != null


## Wo diese Taste in der Welt liegt.
func ort_von(hier: Taste) -> Vector3:
	return global_transform * Vector3(hier.ort.x, hier.hoehe + HOCH, hier.ort.y)


## Hat sie gerade Strom?
func hat_strom(hier: Taste) -> bool:
	return strom == null or strom.wach or hier.immer


## Eine gesperrte Taste lässt sich drücken, aber es passiert nichts.
func druecken(hier: Taste) -> void:
	var geht := hat_strom(hier) and not hier.aufgabe.is_empty()
	hier.druck = 1.0
	Klang.spielen("klick", 1.0 if geht else 0.7)
	if geht:
		hier.aktion.call()
	auffrischen()


func hinweis_text(figur: Node3D) -> String:
	var hier := im_blick(figur.auge())
	if hier == null:
		return ""
	if not hat_strom(hier):
		return strom.grund
	return hier.sperre if hier.aufgabe.is_empty() else "{benutzen}: " + hier.aufgabe


func benutzen(figur: Node3D) -> void:
	var hier := im_blick(figur.auge())
	if hier:
		druecken(hier)
