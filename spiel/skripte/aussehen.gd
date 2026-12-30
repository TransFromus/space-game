class_name Aussehen
## Baut Modelle für die Vorschaubilder. Sie sehen aus wie im Spiel, tun aber nichts.

static func modell(datei: String) -> MeshInstance3D:
	var bild := MeshInstance3D.new()
	bild.mesh = Modelle.netz(datei)
	return bild


static func werkzeug(titel: String, stufen: Dictionary = {}) -> Node3D:
	var bild := modell(Werkzeuge.LISTE[titel].modell)
	bild.material_overlay = Anbauten.glanz(titel, stufen)
	return bild


## Ein Bauteil oder Gerät mit allem, was schon angebaut ist.
static func bauteil(rezept: Dictionary, stufen: Dictionary = {}) -> Node3D:
	if rezept.art == "werkzeug":
		return werkzeug(rezept.name, stufen)
	if rezept.art == "kabel":
		return modell("kabeltrommel")
	var ding: Node3D = load(rezept.szene).instantiate()
	# Ohne Skript ist es kein echtes Bauteil. Kuppel, Töne, Kameras und der Sockel im Boden stören im Bild nur.
	ding.set_script(null)
	for kind in ding.find_children("*", "", true, false):
		if is_instance_valid(kind) and (kind is Luftzone or kind is AudioStreamPlayer3D or kind is Camera3D
				or kind.name in ["Schleppseil", "Sockel"]):
			kind.free()
	if rezept.name == "Drohnenstation":
		var drohne := Aussehen.drohne(stufen)
		drohne.position = Drohne.LANDEPLATZ
		ding.add_child(drohne)
	Anbauten.auffrischen(ding, rezept.name, stufen)
	return ding


static func drohne(stufen: Dictionary = {}) -> Node3D:
	var ding := Node3D.new()
	ding.add_child(modell("drohne"))
	Anbauten.auffrischen(ding, "Drohne", stufen)
	return ding


## Die Spielfigur mit allem, was sie schon anhat.
## Ohne Helm sieht man das Gesicht, aber auch keine Lampen am Helm.
static func figur(stufen: Dictionary = {}, mit_helm := true) -> Node3D:
	var ding := Node3D.new()
	var koerper := Kleidung.KOERPER[Kleidung.wahl.koerper]
	ding.add_child(modell(koerper.modell))
	ding.add_child(modell(Kleidung.helmmodell() if mit_helm else koerper.kopf))
	if not mit_helm:
		stufen = stufen.duplicate()
		stufen.erase(Helmlampen.AUSBAU)
	Anbauten.auffrischen(ding, "Figur", stufen)
	return ding


## Der Begleiter mit seinen Augen, ohne dass er etwas tut.
static func begleiter() -> Node3D:
	var szene: Node = load("res://szenen/begleiter.tscn").instantiate()
	var koerper: Node3D = szene.get_node("Koerper")
	koerper.owner = null
	szene.remove_child(koerper)
	szene.free()
	return koerper


## So sieht es aus, wenn man diese Verbesserung hat. Alles andere wird weggelassen, damit man den Unterschied sieht.
static func verbesserung(titel: String, stufe: int) -> Node3D:
	var stufen := {titel: stufe}
	if titel == Helmlampen.AUSBAU:
		# An der ganzen Figur wären die Lampen zu klein.
		var helm := Node3D.new()
		helm.add_child(modell("helm"))
		Anbauten.auffrischen(helm, "Figur", stufen)
		return helm
	match Anbauten.LISTE[titel].an:
		"Figur": return figur(stufen)
		"Drohne": return drohne(stufen)
		"Werkzeug": return werkzeug("Eisenaxt" if titel == "Gehärtetes Eisen" else "Steinaxt", stufen)
	return bauteil(Rezepte.finden(Anbauten.LISTE[titel].an), stufen)


## Das Lasergerät, auf Wunsch mit einem Laser darin und seinem Strahl.
static func laser(name_: String = "") -> Node3D:
	var geraet := Lasergeraet.new()
	geraet.zeigen(name_)
	if Laser.LISTE.has(name_):
		geraet.strahl.vorzeigen(Vorschaubilder.LASERBLICK)
	return geraet
