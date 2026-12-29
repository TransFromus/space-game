extends Node
## Wie die Spielfigur und der Begleiter aussehen. Am Kleiderschrank im Raumschiff sucht man es sich aus.
## Die Auswahl gilt für alle Spielstände und bleibt gespeichert, auch wenn man ein neues Spiel beginnt.
##
## Jeder Farbslot hat ein eigenes Material in szenen/material/ mit demselben Namen. Alle Modelle benutzen es:
## Anzug, Hände, Begleiter und der Anzug im Schrank. Ändert sich das Material, ändern sich alle zugleich.
## Neuer Slot: hier eintragen, Material anlegen, in werkzeuge/formen.py eine Slotfarbe dazu und die Modelle neu bauen.

signal geaendert

const PFAD := "user://kleidung.cfg"

const STOFFFARBEN: Dictionary[String, Color] = {
	"Weiß": Color("f7f3ec"), "Hellgrau": Color("ddd8d2"), "Grau": Color("8791a0"), "Nachtblau": Color("3d4c5e"),
	"Gelb": Color("f0cf74"), "Orange": Color("e98548"), "Rot": Color("d4605a"), "Rosa": Color("f0b3ae"),
	"Lila": Color("a58bc4"), "Blau": Color("6c93c4"), "Türkis": Color("56b5ad"), "Moosgrün": Color("93b47c"),
}
const GLASFARBEN: Dictionary[String, Color] = {
	"Petrol": Color("347c80"), "Blau": Color("4a78b5"), "Lila": Color("8a6fb0"), "Rosa": Color("d98fa0"),
	"Kupfer": Color("c96f4a"), "Gold": Color("d9a441"), "Grün": Color("6f9d63"), "Silber": Color("b4bcc6"),
}
const AUGENFARBEN: Dictionary[String, Color] = {
	"Braun": Color("7a4f35"), "Bernstein": Color("c08a3e"), "Grün": Color("5f9a62"), "Türkis": Color("3fa7a0"),
	"Blau": Color("4f86c6"), "Grau": Color("8791a0"), "Violett": Color("8a6fb0"),
}
## Alles, was eine Farbe hat, in der Reihenfolge des Fensters. vorgabe gilt, solange man nichts gewählt hat.
const SLOTS: Dictionary[String, Dictionary] = {
	"augen": {"titel": "Augenfarbe", "gruppe": "Figur", "farben": AUGENFARBEN, "vorgabe": "Braun"},
	"anzug": {"titel": "Anzug", "gruppe": "Figur", "farben": STOFFFARBEN, "vorgabe": "Weiß"},
	"hose": {"titel": "Hose", "gruppe": "Figur", "farben": STOFFFARBEN, "vorgabe": "Weiß"},
	"schuhe": {"titel": "Schuhe", "gruppe": "Figur", "farben": STOFFFARBEN, "vorgabe": "Hellgrau"},
	"handschuhe": {"titel": "Handschuhe", "gruppe": "Figur", "farben": STOFFFARBEN, "vorgabe": "Hellgrau"},
	"streifen": {"titel": "Streifen", "gruppe": "Figur", "farben": STOFFFARBEN, "vorgabe": "Orange"},
	"visier": {"titel": "Visier", "gruppe": "Figur", "farben": GLASFARBEN, "vorgabe": "Petrol"},
	"geist": {"titel": "Körper", "gruppe": "Begleiter", "farben": STOFFFARBEN, "vorgabe": "Weiß"},
	"geist_ring": {"titel": "Ring", "gruppe": "Begleiter", "farben": STOFFFARBEN, "vorgabe": "Orange"},
	"geist_licht": {"titel": "Augen", "gruppe": "Begleiter", "farben": STOFFFARBEN, "vorgabe": "Türkis"},
}
const KOERPER: Dictionary[String, Dictionary] = {
	"mann": {"titel": "Mann", "modell": "astronaut", "kopf": "kopf_mann"},
	"frau": {"titel": "Frau", "modell": "astronautin", "kopf": "kopf_frau"},
}
## Muster für den Anzug. Bisher gibt es nur das erste. Ein neues braucht hier einen Eintrag mit einem Bild, das der Shader
## über den Farbslot legt, und im Fenster eine Auswahl. slots nennt, wozu es passt. Kaufen kann man nichts.
const MUSTER: Dictionary[String, Dictionary] = {
	"einfarbig": {"titel": "Einfarbig", "bild": "", "slots": ["anzug", "hose"]},
}
const HELME: Dictionary[String, Dictionary] = {
	"kugel": {"titel": "Kugel", "modell": "helm"},
	"panorama": {"titel": "Panorama", "modell": "helm_panorama"},
	"kamm": {"titel": "Kamm", "modell": "helm_kamm"},
}
## Zusammenstellungen, die man mit einem Klick anzieht. Was fehlt, bekommt die Vorgabe.
const FERTIGE: Dictionary[String, Dictionary] = {
	"Standard": {},
	"Rettung": {"anzug": "Orange", "hose": "Orange", "schuhe": "Nachtblau", "handschuhe": "Nachtblau", "streifen": "Weiß", "visier": "Silber", "geist": "Orange", "geist_ring": "Weiß"},
	"Nachtflug": {"anzug": "Nachtblau", "hose": "Nachtblau", "schuhe": "Grau", "handschuhe": "Grau", "streifen": "Türkis", "visier": "Gold", "geist": "Nachtblau", "geist_ring": "Türkis", "geist_licht": "Gelb"},
	"Wald": {"anzug": "Moosgrün", "hose": "Grau", "schuhe": "Nachtblau", "handschuhe": "Nachtblau", "streifen": "Gelb", "visier": "Kupfer", "geist": "Moosgrün", "geist_ring": "Gelb", "geist_licht": "Weiß"},
	"Bonbon": {"anzug": "Rosa", "hose": "Weiß", "schuhe": "Lila", "handschuhe": "Weiß", "streifen": "Lila", "visier": "Lila", "geist": "Rosa", "geist_ring": "Lila", "geist_licht": "Gelb"},
}

## Andere Einstellungen als Farben: alle Möglichkeiten und die Vorgabe. person ist die Persönlichkeit des Begleiters.
const EXTRAS: Dictionary[String, Dictionary] = {
	"koerper": {"liste": KOERPER, "vorgabe": "mann"},
	"helm": {"liste": HELME, "vorgabe": "kugel"},
	"person": {"liste": {"geist_a": {}, "geist_b": {}}, "vorgabe": "geist_a"},
	"muster_anzug": {"liste": MUSTER, "vorgabe": "einfarbig"},
	"muster_hose": {"liste": MUSTER, "vorgabe": "einfarbig"},
}

## Slot zu Name der Farbe, dazu alles aus EXTRAS.
var wahl: Dictionary[String, String] = {}
## Die Materialien müssen hier bleiben. Sonst lädt Godot sie später neu, und die Farben wären wieder die alten.
var _stoffe: Dictionary[String, ShaderMaterial] = {}
var _augen: StandardMaterial3D = load("res://szenen/material/geist_auge.tres")


func _ready() -> void:
	for slot in SLOTS:
		_stoffe[slot] = load("res://szenen/material/%s.tres" % slot)
	var datei := ConfigFile.new()
	var gespeichert := {}
	if datei.load(PFAD) == OK:
		for name_ in datei.get_section_keys("kleidung") if datei.has_section("kleidung") else PackedStringArray():
			gespeichert[name_] = datei.get_value("kleidung", name_)
	# In älteren Dateien hatten Anzug und Hose eine gemeinsame Farbe, genauso Handschuhe und Schuhe.
	gespeichert.get_or_add("hose", gespeichert.get("anzug"))
	gespeichert.get_or_add("schuhe", gespeichert.get("handschuhe"))
	anziehen(gespeichert)


## Zieht eine ganze Zusammenstellung an. Was fehlt oder was es nicht mehr gibt, bekommt die Vorgabe.
## Alles aus EXTRAS und die Augenfarbe bleiben, wie sie sind, wenn sie nicht dabei sind.
func anziehen(neu: Dictionary) -> void:
	for slot in SLOTS:
		# Mit str() darf in der Datei auch Unsinn stehen.
		var farbe := str(neu.get(slot, wahl.get(slot) if slot == "augen" else null))
		wahl[slot] = farbe if SLOTS[slot].farben.has(farbe) else SLOTS[slot].vorgabe
	for extra in EXTRAS:
		var neues := str(neu.get(extra, wahl.get(extra)))
		wahl[extra] = neues if EXTRAS[extra].liste.has(neues) else EXTRAS[extra].vorgabe
	_anwenden()


func faerben(slot: String, farbe: String) -> void:
	wahl[slot] = farbe
	_anwenden()


## Stellt etwas aus EXTRAS um, zum Beispiel einstellen("helm", "kamm").
func einstellen(extra: String, wert: String) -> void:
	wahl[extra] = wert
	_anwenden()


func wuerfeln() -> void:
	# Körper, Augen und die Persönlichkeit des Begleiters würfelt man nicht aus Versehen weg.
	var neu := {"helm": HELME.keys().pick_random()}
	for slot in SLOTS:
		if slot == "augen":
			continue
		neu[slot] = SLOTS[slot].farben.keys().pick_random()
	anziehen(neu)


func farbe_von(slot: String) -> Color:
	return SLOTS[slot].farben[wahl[slot]]


func helmmodell() -> String:
	return HELME[wahl.helm].modell


## Ändert sich dieser Text, sieht die Figur anders aus (für Vorschau.zeigen).
func merkmal() -> String:
	return str(wahl)


func _anwenden() -> void:
	for slot in _stoffe:
		# Als Vector3, denn eine Color rechnet der normale Renderer um und der einfache nicht.
		var farbe := farbe_von(slot)
		_stoffe[slot].set_shader_parameter("slotfarbe", Vector3(farbe.r, farbe.g, farbe.b))
	# Augen leuchten: gleicher Farbton, aber immer hell.
	var licht := farbe_von("geist_licht")
	_augen.albedo_color = Color.from_hsv(licht.h, licht.s * 0.78, 0.93)
	geaendert.emit()


func speichern() -> void:
	var datei := ConfigFile.new()
	for name_ in wahl:
		datei.set_value("kleidung", name_, wahl[name_])
	datei.save(PFAD)
