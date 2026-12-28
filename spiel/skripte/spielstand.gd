class_name Spielstand
extends Node
## Speichert alle 20 Sekunden und beim Beenden. Beim Start wird der Spielstand wieder geladen.

## Steht in jeder Datei. Ändert sich, was gespeichert wird, kommt hier eins dazu, und laden() muss die ältere
## Version noch verstehen.
const VERSION := 6
const PFAD := "user://spielstand.json"

## Was Drohnen bis Version 5 gekostet haben. Alte Stände bekommen das zurück.
const ALTE_DROHNEN: Dictionary[String, Dictionary] = {
	"Sammeldrohne": {"kosten": {"Holz": 25, "Stein": 25}, "teurer": 1.6},
	"Drohnenmotor": {"kosten": {"Holz": 15, "Stein": 30}, "teurer": 1.6},
	"Drohnengreifer": {"kosten": {"Holz": 30, "Stein": 15}, "teurer": 1.7},
}

@export var pfad: String = PFAD

## Ist der Spielstand schon geladen?
var _bereit: bool = false

@onready var spieler: Spieler = $"../Spieler"
@onready var begleiter: Begleiter = $"../Begleiter"
@onready var reparatur: Reparatur = $"../Reparatur"
@onready var abflug: Abflug = $"../Abflug"


## Wie weit man ist, für Titelbild und Lobby.
enum Stand { NEU, ANGEFANGEN, GESCHAFFT }
## Was in der Datei steckt. ALT kann laden() anpassen, ZU_NEU und KAPUTT nicht.
enum Zustand { KEINER, PASST, ALT, ZU_NEU, KAPUTT }


## Schaut nur kurz in die Datei, ohne etwas zu laden oder zu ändern.
static func stand() -> Stand:
	var daten := _datei_lesen(PFAD)
	if not pruefen(PFAD, daten) in [Zustand.PASST, Zustand.ALT]:
		return Stand.NEU
	return Stand.GESCHAFFT if daten.get("geschafft", false) else Stand.ANGEFANGEN


## Schaut nach, ob sich die Datei laden lässt, ohne etwas zu ändern.
static func pruefen(datei: String, daten := _datei_lesen(datei)) -> Zustand:
	if not FileAccess.file_exists(datei):
		return Zustand.KEINER
	var version: Variant = daten.get("version")
	if not version is float or version < 1.0:
		return Zustand.KAPUTT
	if version > VERSION:
		return Zustand.ZU_NEU
	if not _vollstaendig(daten):
		return Zustand.KAPUTT
	return Zustand.PASST if int(version) == VERSION else Zustand.ALT


static func _datei_lesen(datei: String) -> Dictionary:
	var leser := JSON.new()
	if not FileAccess.file_exists(datei) or leser.parse(FileAccess.get_file_as_string(datei)) != OK:
		return {}
	return leser.data if leser.data is Dictionary else {}


## Ist alles da, was laden() braucht? Sonst bliebe es mittendrin stehen, und das Spiel wäre halb geladen.
static func _vollstaendig(daten: Dictionary) -> bool:
	var noetig := {
		"stufen": TYPE_DICTIONARY, "werkzeuge": TYPE_ARRAY, "bauteile": TYPE_ARRAY, "begleiter": TYPE_DICTIONARY,
		"ort": TYPE_ARRAY, "drehung": TYPE_FLOAT, "sauerstoff": TYPE_FLOAT,
	}
	if daten.version < 4:
		noetig["mengen"] = TYPE_DICTIONARY
	else:
		noetig["rucksack"] = TYPE_ARRAY
		noetig["lager"] = TYPE_ARRAY
	for name_: String in noetig:
		if typeof(daten.get(name_)) != noetig[name_]:
			return false
	for eintrag: Variant in daten.bauteile + daten.get("fahrzeuge", []):
		if not eintrag is Dictionary or not eintrag.get("ort") is Array or eintrag.ort.size() != 3 or not eintrag.has("drehung"):
			return false
	return daten.ort.size() == 3 and daten.begleiter.has_all(["zeit", "erzaehlt", "erlebt"]) \
			and int(daten.get("planet", 0)) in range(Planeten.LISTE.size())


## Legt einen Stand, der sich nicht laden lässt, zur Seite und sagt es dem Spieler. Gelöscht wird nichts.
## Gibt null zurück, wenn mit der Datei alles in Ordnung ist.
static func unbrauchbares_melden(wo: Node, datei: String) -> Spielstandhinweis:
	var zustand := pruefen(datei)
	if not zustand in [Zustand.ZU_NEU, Zustand.KAPUTT]:
		return null
	var ziel := _freier_name(datei + (".neuere-version" if zustand == Zustand.ZU_NEU else ".kaputt"))
	var text := "Dein Spielstand ist beschädigt und lässt sich nicht laden."
	if zustand == Zustand.ZU_NEU:
		text = "Dein Spielstand stammt aus einer neueren Version des Spiels. Diese Version kann ihn nicht laden."
	if DirAccess.rename_absolute(datei, ziel) == OK:
		text += " Er wurde nicht gelöscht, sondern zur Seite gelegt. Du fängst jetzt von vorn an.\n\nDie Datei liegt hier:\n" \
				+ ProjectSettings.globalize_path(ziel)
	return Spielstandhinweis.zeigen(wo, "Spielstand nicht geladen", text)


## Hängt eine Zahl an, damit eine früher beiseitegelegte Datei nicht überschrieben wird.
static func _freier_name(wunsch: String) -> String:
	var name_ := wunsch
	var nummer := 2
	while FileAccess.file_exists(name_):
		name_ = "%s-%d" % [wunsch, nummer]
		nummer += 1
	return name_


func _ready() -> void:
	$Uhr.timeout.connect(speichern)
	# Erst laden, wenn alle anderen Teile der Szene bereit sind.
	_starten.call_deferred()


func _notification(was: int) -> void:
	if was == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		speichern()


func _starten() -> void:
	# Meistens hat das schon das Titelbild erledigt.
	var hinweis := unbrauchbares_melden(get_parent(), pfad)
	if hinweis:
		await hinweis.geschlossen
	if pruefen(pfad) == Zustand.ALT:
		await _alten_stand_melden()
	var geladen := laden()
	_bereit = true
	if geladen:
		begleiter.reagieren("zurueck")
	elif Ankunft.abspielen:
		$"../Ankunft".starten()
	else:
		begleiter.reagieren("start")


## Bevor ein alter Stand angepasst wird, kommt eine Kopie davon zur Seite.
func _alten_stand_melden() -> void:
	var version := int(_datei_lesen(pfad).version)
	var kopie := _freier_name("%s.version-%d" % [pfad, version])
	var text := "Dieser Spielstand stammt aus einer älteren Version des Spiels (Spielstand-Version %d, aktuell ist %d). " % [version, VERSION] \
			+ "Er wird jetzt an die neue Version angepasst. Manches kann danach an einem anderen Platz sein."
	if version < 6:
		text += "\n\nDrohnen gehören jetzt zu Drohnenstationen. Was deine Drohnen und ihre Verbesserungen gekostet haben, " \
				+ "liegt als Material im neuen Lagergerät neben dem Raumschiff."
	if DirAccess.copy_absolute(pfad, kopie) == OK:
		text += "\n\nEine Kopie des alten Stands liegt hier:\n" + ProjectSettings.globalize_path(kopie)
	await Spielstandhinweis.zeigen(get_parent(), "Alter Spielstand", text).geschlossen


func speichern() -> void:
	# Solange der Hinweis offen ist, ist noch nichts geladen. Dann darf der alte Stand nicht überschrieben werden.
	if not _bereit:
		return
	# Direkt nach dem Tod ist der Spieler noch nicht wieder am Raumschiff.
	if spieler.tot:
		return
	var bauteile: Array[Dictionary] = []
	for bauteil: Bauteil in get_tree().get_nodes_in_group("bauteile"):
		var ort := bauteil.global_position
		bauteile.append({
			"name": bauteil.rezept.name,
			"ort": [ort.x, ort.y, ort.z],
			"drehung": bauteil.global_rotation.y,
			"daten": bauteil.daten(),
		})
	var fahrzeuge: Array[Dictionary] = []
	for fahrzeug: Fahrzeug in get_tree().get_nodes_in_group("fahrzeuge"):
		var platz := fahrzeug.global_position
		fahrzeuge.append({"ort": [platz.x, platz.y, platz.z], "drehung": fahrzeug.global_rotation.y})
	var natur: Array[Dictionary] = []
	for rohstoff: Rohstoff in get_tree().get_nodes_in_group("rohstoffe"):
		var eintrag := rohstoff.daten()
		if not eintrag.is_empty():
			natur.append(eintrag)
	var ort := spieler.global_position
	var daten := {
		"version": VERSION,
		"planet": Planeten.aktuell,
		"rucksack": spieler.inventar.rucksack.inhalt,
		"lager": spieler.inventar.lager.inhalt,
		"werkzeuge": spieler.inventar.werkzeuge,
		"hotbar": {"plaetze": spieler.hotbar.plaetze, "gewaehlt": spieler.hotbar.gewaehlt},
		"laser": spieler.laser.daten(),
		"stufen": spieler.verbesserungen.stufen,
		"sauerstoff": spieler.sauerstoff.vorrat,
		"leben": spieler.gesundheit.leben,
		"ort": [ort.x, ort.y, ort.z],
		"drehung": spieler.rotation.y,
		"bauteile": bauteile,
		"fahrzeuge": fahrzeuge,
		"natur": natur,
		"fundorte": Schiffsteile.lage_als_daten(),
		"schiffsteile": reparatur.zustand,
		"geschafft": abflug.geschafft,
		"begleiter": {
			"zeit": begleiter.gemeinsame_zeit,
			"erzaehlt": begleiter.erzaehlt,
			"erlebt": begleiter.erlebt,
		},
	}
	# Erst in eine zweite Datei schreiben und dann tauschen. So geht der alte Stand nicht verloren,
	# falls mitten im Speichern der Strom ausfällt.
	var datei := FileAccess.open(pfad + ".neu", FileAccess.WRITE)
	if datei == null:
		push_error("Spielstand konnte nicht gespeichert werden.")
		return
	datei.store_string(JSON.stringify(daten, "\t"))
	datei.close()
	DirAccess.rename_absolute(pfad + ".neu", pfad)


## Der Inhalt der Datei. Leer, wenn es keinen brauchbaren Spielstand gibt.
func lesen() -> Dictionary:
	var daten := _datei_lesen(pfad)
	return daten if pruefen(pfad, daten) in [Zustand.PASST, Zustand.ALT] else {}


## Stellt alles so her, wie es gespeichert wurde. Gibt false zurück, wenn es nichts zu laden gibt.
func laden() -> bool:
	var daten := lesen()
	if daten.is_empty():
		return false
	var version := int(daten.version)
	var inventar := spieler.inventar
	# Fehlt in älteren Spielständen, damals gab es nur den ersten Planeten.
	Planeten.aktuell = int(daten.get("planet", 0))
	for titel in daten.stufen:
		# Drohnen haben seit Version 6 eigene Stationen.
		if ALTE_DROHNEN.has(titel):
			for i in int(daten.stufen[titel]):
				_ins_lager(Verbesserungen.kosten_fuer(ALTE_DROHNEN[titel], i))
		else:
			spieler.verbesserungen.stufen[titel] = int(daten.stufen[titel])
	if version < 6 and spieler.verbesserungen.stufe("Lagerraum") > 0:
		# Früher war die erste Stufe das Lager selbst.
		spieler.verbesserungen.stufen["Lagerraum"] -= 1
	spieler.verbesserungen.anwenden()
	if version < 4:
		_ins_lager(daten.mengen)
		for werkzeug: String in daten.werkzeuge:
			inventar.werkzeuge.append("Stein" + werkzeug.to_lower())
	else:
		inventar.werkzeuge.assign(daten.werkzeuge)
		inventar.rucksack.laden(daten.rucksack)
		if version == VERSION:
			inventar.lager.laden(daten.lager)
		else:
			for fach: Dictionary in daten.lager:
				if not fach.is_empty():
					_ins_lager({fach.art: int(fach.anzahl)})
	var hotbar: Dictionary = daten.get("hotbar", {"plaetze": [], "gewaehlt": 0})
	spieler.hotbar.laden(hotbar.plaetze, int(hotbar.gewaehlt))
	spieler.laser.laden(daten.get("laser", {}))
	reparatur.laden(daten.get("schiffsteile", []))

	# Version 1 und 2 stammen aus einer anderen Landschaft. Der Boden passt nicht mehr, deshalb kommen
	# die Bauteile als Rohstoffe zurück, und es geht am Raumschiff weiter.
	var andere_landschaft := version < 3
	for eintrag in daten.bauteile:
		var rezept := Rezepte.finden(eintrag.name)
		if rezept.is_empty():
			continue
		# Seit Version 6 ist das Raumschiff größer. Was dort steht, wo es jetzt liegt, kommt auch zurück.
		if andere_landschaft or version < 6 and _am_schiff(_vektor(eintrag.ort)):
			_ins_lager(rezept.kosten)
			continue
		var lage := Transform3D(Basis(Vector3.UP, eintrag.drehung), _vektor(eintrag.ort))
		var bauteil: Bauteil = spieler.baumeister.setzen(rezept, lage)
		bauteil.daten_laden(eintrag.get("daten", eintrag))
	for eintrag in daten.get("fahrzeuge", []):
		var platz := _vektor(eintrag.ort)
		if version < 6 and _am_schiff(platz):
			platz = spieler.gelaende.auf_boden(Vector3(11, 0, 8))
		spieler.baumeister.setzen(Rezepte.finden("Fahrzeug"), Transform3D(Basis(Vector3.UP, eintrag.drehung), platz))
	if version < 6 and not inventar.lager.ist_leer():
		_lager_hinstellen()
	_natur_laden(daten.get("natur", []))

	abflug.geschafft = daten.get("geschafft", false)
	spieler.sauerstoff.vorrat = daten.sauerstoff
	spieler.gesundheit.leben = daten.get("leben", spieler.gesundheit.maximum)
	# Wer in einem alten Stand direkt am Raumschiff stand, wäre jetzt mittendrin.
	var im_schiff := version < 6 and _am_schiff(_vektor(daten.ort))
	if not andere_landschaft and not im_schiff:
		spieler.versetzen(Transform3D(Basis(Vector3.UP, daten.drehung), _vektor(daten.ort)))
	begleiter.gemeinsame_zeit = daten.begleiter.zeit
	begleiter.erzaehlt = int(daten.begleiter.erzaehlt)
	begleiter.erlebt.assign(daten.begleiter.erlebt)
	inventar.geaendert.emit()
	return true


func _am_schiff(ort: Vector3) -> bool:
	return Raumschiff.im_weg(Vector2(ort.x, ort.z), 1.5)


## Legt etwas aus einem alten Stand ins Lager. Es bekommt so viele Fächer, wie es dafür braucht.
func _ins_lager(material: Dictionary) -> void:
	var lager := spieler.inventar.lager
	for art: String in material:
		var rest := lager.hineinlegen(art, int(material[art]))
		while rest > 0:
			lager.groesse_setzen(lager.inhalt.size() + Inventar.LAGERFAECHER)
			rest = lager.hineinlegen(art, rest)


## Das Lager war früher im Raumschiff. Jetzt bekommt man das Gerät dafür geschenkt.
func _lager_hinstellen() -> void:
	var platz := Vector3(5, 0, 7)
	for versuch in 40:
		# In einer Spirale nach einer freien Stelle suchen.
		var ort := Vector3(5, 0, 7) + Vector3.RIGHT.rotated(Vector3.UP, versuch * 2.4) * sqrt(versuch) * 1.5
		var frei := not _am_schiff(ort) and (get_tree().get_nodes_in_group("bauteile") + get_tree().get_nodes_in_group("fahrzeuge")).all(
				func(ding: Node3D) -> bool: return Vector2(ding.position.x - ort.x, ding.position.z - ort.z).length() > 3.5)
		if frei:
			platz = ort
			break
	spieler.baumeister.setzen(Rezepte.finden("Lager"), Transform3D(Basis.IDENTITY, spieler.gelaende.auf_boden(platz)))


## Gefällte Bäume, abgebaute Steine und Baumstümpfe. Jeder Eintrag gehört zu dem Rohstoff an seinem Ort.
func _natur_laden(natur: Array) -> void:
	var nach_ort := {}
	for rohstoff: Rohstoff in get_tree().get_nodes_in_group("rohstoffe"):
		nach_ort[_ortsschluessel(rohstoff.position.x, rohstoff.position.z)] = rohstoff
	for eintrag: Dictionary in natur:
		var schluessel := _ortsschluessel(eintrag.ort[0], eintrag.ort[1])
		if nach_ort.has(schluessel):
			nach_ort[schluessel].daten_laden(eintrag)


func _ortsschluessel(x: float, z: float) -> Vector2i:
	return Vector2i(roundi(x * 100.0), roundi(z * 100.0))


func _vektor(zahlen: Array) -> Vector3:
	return Vector3(zahlen[0], zahlen[1], zahlen[2])
