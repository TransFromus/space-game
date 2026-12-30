class_name Stromnetz
extends Node3D
## Alle Stromkabel. Strom kommt von jedem Generator, der gerade läuft, und fließt durch die Kabel auch über andere Geräte weiter.
## Das ist die erste, einfache Fassung: Ein Kabel hängt frei zwischen zwei Geräten. Masten oder Steckdosen gibt es noch nicht.

const REZEPT := "Stromkabel"
## So lang darf ein Kabel höchstens sein, in Metern.
const LAENGE := 25.0
const DICKE := 0.03
const STUECKE := 18

## Jedes Kabel: a und b sind die Geräte, bild ist das Netz.
var kabel: Array[Dictionary] = []
## So sieht das Kabel aus, solange man das zweite Gerät noch sucht.
var _vorschau := MeshInstance3D.new()
var _stoff := StandardMaterial3D.new()

@onready var gelaende: Gelaende = $"../Boden"


func _ready() -> void:
	add_to_group("stromnetz")
	_stoff.albedo_color = Farben.SIGNAL.darkened(0.25)
	_stoff.roughness = 1.0
	_stoff.metallic_specular = 0.0
	add_child(_vorschau)


## Kann man hier ein Kabel einstecken?
static func hat_anschluss(ding: Object) -> bool:
	return ding is Bauteil and ding.rezept.has("strom") and not ding.is_queued_for_deletion()


static func stecker(geraet: Bauteil) -> Vector3:
	return geraet.global_transform * (geraet.rezept.anschluss as Vector3)


## Steht am anderen Ende irgendeiner Kabelkette ein laufender Generator?
func versorgt(geraet: Bauteil) -> bool:
	var offen: Array[Bauteil] = [geraet]
	var gesehen := {geraet: true}
	while not offen.is_empty():
		var hier: Bauteil = offen.pop_back()
		if hier is Generator and hier.laeuft():
			return true
		for eintrag in kabel:
			var nachbar: Bauteil = eintrag.b if eintrag.a == hier else eintrag.a if eintrag.b == hier else null
			if nachbar and not gesehen.has(nachbar):
				gesehen[nachbar] = true
				offen.append(nachbar)
	return false


## Die Nummer des Kabels zwischen diesen beiden, oder -1.
func zwischen(a: Bauteil, b: Bauteil) -> int:
	return kabel.find_custom(func(eintrag: Dictionary) -> bool:
		return (eintrag.a == a and eintrag.b == b) or (eintrag.a == b and eintrag.b == a))


func zu_weit(a: Bauteil, b: Bauteil) -> bool:
	return stecker(a).distance_to(stecker(b)) > LAENGE


func verbinden(a: Bauteil, b: Bauteil) -> void:
	if a == b or zwischen(a, b) >= 0:
		return
	var bild := MeshInstance3D.new()
	bild.mesh = _netz(stecker(a), stecker(b))
	bild.material_override = _stoff
	add_child(bild)
	kabel.append({"a": a, "b": b, "bild": bild})


func trennen(nummer: int) -> void:
	kabel[nummer].bild.queue_free()
	kabel.remove_at(nummer)


## Nimmt alle Kabel von einem Gerät ab und gibt zurück, wie viele es waren.
func abnehmen(geraet: Bauteil) -> int:
	var vorher := kabel.size()
	for nummer in range(kabel.size() - 1, -1, -1):
		if kabel[nummer].a == geraet or kabel[nummer].b == geraet:
			trennen(nummer)
	return vorher - kabel.size()


## Zeigt das Kabel vom ersten Gerät bis zu dem Punkt, auf den man schaut.
func vorschau_zeigen(von: Bauteil, bis: Vector3, farbe: Material) -> void:
	_vorschau.mesh = _netz(stecker(von), bis)
	_vorschau.material_override = farbe
	_vorschau.visible = true


func vorschau_aus() -> void:
	_vorschau.visible = false


## Welche Geräte verbunden sind, als Nummern in dieser Liste.
func daten(bauteile: Array) -> Array:
	return kabel.map(func(eintrag: Dictionary) -> Array: return [bauteile.find(eintrag.a), bauteile.find(eintrag.b)])


func laden(paare: Array, bauteile: Array) -> void:
	for paar: Variant in paare:
		if not paar is Array or paar.size() != 2:
			continue
		var a: Variant = bauteile[int(paar[0])] if int(paar[0]) in range(bauteile.size()) else null
		var b: Variant = bauteile[int(paar[1])] if int(paar[1]) in range(bauteile.size()) else null
		if hat_anschluss(a) and hat_anschluss(b):
			verbinden(a, b)


## In alten Spielständen gab es Strom ohne Kabel. Damit nichts stehen bleibt, hängt jedes Gerät am nächsten Generator.
func selbst_verbinden() -> void:
	var generatoren := get_tree().get_nodes_in_group("generatoren")
	for bauteil: Bauteil in get_tree().get_nodes_in_group("bauteile"):
		if bauteil.rezept.get("strom", "") != "verbraucher":
			continue
		var naechster: Generator
		for generator: Generator in generatoren:
			if not zu_weit(bauteil, generator) and (naechster == null
					or stecker(generator).distance_to(stecker(bauteil)) < stecker(naechster).distance_to(stecker(bauteil))):
				naechster = generator
		if naechster:
			verbinden(naechster, bauteil)


## Ein Kabel, das in der Mitte durchhängt und nicht im Boden verschwindet, mit einem Stecker an jedem Ende.
func _netz(von: Vector3, bis: Vector3) -> Mesh:
	var weg := bis - von
	if weg.length() < 0.05:
		return null
	var tief := clampf(weg.length() * 0.16, 0.1, 2.2)
	var punkte: Array[Vector3] = []
	for i in STUECKE + 1:
		var t := float(i) / STUECKE
		var punkt := von + weg * t + Vector3.DOWN * tief * 4.0 * t * (1.0 - t)
		if i > 0 and i < STUECKE:
			punkt.y = maxf(punkt.y, minf(gelaende.hoehe(punkt.x, punkt.z) + DICKE, von.y + weg.y * t))
		punkte.append(punkt)
	var bau := SurfaceTool.new()
	bau.begin(Mesh.PRIMITIVE_TRIANGLES)
	bau.set_smooth_group(-1)
	for i in STUECKE:
		var dick := DICKE * 2.4 if i == 0 or i == STUECKE - 1 else DICKE
		var ende := punkte[i + 1]
		if i == 0 or i == STUECKE - 1:
			# Der Stecker ist nur ein kurzes Stück.
			var am_geraet := punkte[0] if i == 0 else punkte[STUECKE]
			var innen := punkte[1] if i == 0 else punkte[STUECKE - 1]
			_rohr(bau, am_geraet, am_geraet.move_toward(innen, 0.16), dick)
		_rohr(bau, punkte[i], ende, DICKE)
	bau.generate_normals()
	return bau.commit()


func _rohr(bau: SurfaceTool, a: Vector3, b: Vector3, dick: float) -> void:
	var laengs := (b - a).normalized()
	var quer := laengs.cross(Vector3.UP if absf(laengs.y) < 0.95 else Vector3.RIGHT).normalized() * dick
	var hoch := quer.cross(laengs).normalized() * dick
	const SEITEN := 5
	for i in SEITEN:
		var eins := quer * cos(TAU * i / SEITEN) + hoch * sin(TAU * i / SEITEN)
		var zwei := quer * cos(TAU * (i + 1) / SEITEN) + hoch * sin(TAU * (i + 1) / SEITEN)
		for ecke: Vector3 in [a + eins, b + zwei, b + eins, a + eins, a + zwei, b + zwei]:
			bau.add_vertex(ecke)
