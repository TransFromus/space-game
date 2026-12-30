class_name Spielstand
extends Node
## Speichert alle 20 Sekunden und beim Beenden. Beim Start wird der Spielstand wieder geladen.

## Steht in jeder Datei. Lassen sich alte Stände nach einer Änderung nicht mehr laden, kommt hier eins dazu.
## Stände mit einer anderen Zahl lädt das Spiel nicht. Es legt sie als nicht kompatibel zur Seite.
## Kommt nur ein Wert dazu, der auch fehlen darf (wie bei cockpit.gd), bleibt die Zahl gleich.
const VERSION := 8
const PFAD := "user://spielstand.json"

@export var pfad: String = PFAD

## Ist der Spielstand schon geladen?
var _bereit: bool = false
## Stammt der Spielstand aus der Zeit, bevor die Berge am Meer ihre Rückseite bekamen?
var _alter_boden: bool = false

@onready var spieler: Spieler = $"../Spieler"
@onready var begleiter: Begleiter = $"../Begleiter"
@onready var reparatur: Reparatur = $"../Reparatur"
@onready var cockpit: Cockpit = $"../Cockpit"
@onready var abflug: Abflug = $"../Abflug"
@onready var stromnetz: Stromnetz = $"../Stromnetz"
@onready var wegpunkte: Wegpunkte = $"../Wegpunkte"


## Wie weit man ist, für Titelbild und Lobby.
enum Stand { NEU, ANGEFANGEN, GESCHAFFT }
## Was in der Datei steckt. Laden lässt sich nur, was PASST.
enum Zustand { KEINER, PASST, ALT, ZU_NEU, KAPUTT }


## Schaut nur kurz in die Datei, ohne etwas zu laden oder zu ändern.
static func stand() -> Stand:
	var daten := _datei_lesen(PFAD)
	if pruefen(PFAD, daten) != Zustand.PASST:
		return Stand.NEU
	return Stand.GESCHAFFT if daten.get("geschafft", false) else Stand.ANGEFANGEN


## Schaut nach, ob sich die Datei laden lässt, ohne etwas zu ändern.
static func pruefen(datei: String, daten := _datei_lesen(datei)) -> Zustand:
	if not FileAccess.file_exists(datei):
		return Zustand.KEINER
	var version: Variant = daten.get("version")
	if not version is float or version < 1.0:
		return Zustand.KAPUTT
	if int(version) != VERSION:
		return Zustand.ZU_NEU if version > VERSION else Zustand.ALT
	return Zustand.PASST if _vollstaendig(daten) else Zustand.KAPUTT


static func _datei_lesen(datei: String) -> Dictionary:
	var leser := JSON.new()
	if not FileAccess.file_exists(datei) or leser.parse(FileAccess.get_file_as_string(datei)) != OK:
		return {}
	return leser.data if leser.data is Dictionary else {}


## Ist alles da, was laden() braucht? Sonst bliebe es mittendrin stehen, und das Spiel wäre halb geladen.
static func _vollstaendig(daten: Dictionary) -> bool:
	var noetig := {
		"stufen": TYPE_DICTIONARY, "werkzeuge": TYPE_ARRAY, "bauteile": TYPE_ARRAY, "begleiter": TYPE_DICTIONARY,
		"ort": TYPE_ARRAY, "drehung": TYPE_FLOAT, "sauerstoff": TYPE_FLOAT, "leben": TYPE_FLOAT,
		"rucksack": TYPE_ARRAY, "lager": TYPE_ARRAY, "hotbar": TYPE_DICTIONARY, "laser": TYPE_DICTIONARY,
		"fahrzeuge": TYPE_ARRAY, "natur": TYPE_ARRAY, "fundorte": TYPE_ARRAY, "schiffsteile": TYPE_ARRAY,
		"hoehlen": TYPE_ARRAY,
	}
	for name_: String in noetig:
		if typeof(daten.get(name_)) != noetig[name_]:
			return false
	for eintrag: Variant in daten.bauteile + daten.fahrzeuge:
		if not eintrag is Dictionary or not eintrag.get("ort") is Array or eintrag.ort.size() != 3 or not eintrag.has("drehung"):
			return false
	return daten.ort.size() == 3 and daten.begleiter.has_all(["zeit", "erzaehlt", "erlebt"]) \
			and daten.fundorte.size() == Schiffsteile.LISTE.size() and daten.schiffsteile.size() == Schiffsteile.LISTE.size() \
			and int(daten.get("planet", 0)) in range(Planeten.LISTE.size()) and Hoehlen.daten_passen(daten.hoehlen)


## Legt einen Stand, der sich nicht laden lässt, zur Seite und sagt es dem Spieler. Gelöscht wird nichts.
## Gibt null zurück, wenn mit der Datei alles in Ordnung ist.
static func unbrauchbares_melden(wo: Node, datei: String) -> Spielstandhinweis:
	var daten := _datei_lesen(datei)
	var zustand := pruefen(datei, daten)
	var endung := ".kaputt"
	var text := "Dein Spielstand ist beschädigt und lässt sich nicht laden."
	match zustand:
		Zustand.KEINER, Zustand.PASST:
			return null
		Zustand.ALT, Zustand.ZU_NEU:
			endung = ".version-%d.nicht-kompatibel" % daten.version
			text = "Dein Spielstand ist nicht kompatibel. Er stammt aus einer %s Version des Spiels (Spielstand-Version %d, dieses Spiel braucht %d)." \
					% ["älteren" if zustand == Zustand.ALT else "neueren", daten.version, VERSION]
	var ziel := _freier_name(datei + endung)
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
	var geladen := laden()
	_bereit = true
	if geladen:
		begleiter.reagieren("zurueck")
	elif Ankunft.abspielen:
		$"../Ankunft".starten()
	else:
		begleiter.reagieren("start")


func speichern() -> void:
	# Solange der Hinweis offen ist, ist noch nichts geladen. Dann darf der alte Stand nicht überschrieben werden.
	if not _bereit:
		return
	# Direkt nach dem Tod ist der Spieler noch nicht wieder am Raumschiff.
	if spieler.tot:
		return
	var bauteile: Array[Dictionary] = []
	var gebaut := get_tree().get_nodes_in_group("bauteile")
	for bauteil: Bauteil in gebaut:
		var ort := bauteil.global_position
		bauteile.append({
			"name": bauteil.rezept.name,
			"ort": [ort.x, ort.y, ort.z],
			"drehung": bauteil.global_rotation.y,
			"daten": bauteil.daten(),
			"anstrich": bauteil.anstrich,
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
	# Wer im Pilotensitz sitzt, vielleicht sogar in der Luft, steht nach dem Laden wieder im geparkten Schiff.
	var ort := spieler.sitz.standplatz().origin if spieler.sitz else spieler.global_position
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
		"kabel": stromnetz.daten(gebaut),
		"maler": spieler.maler.wahl,
		"fahrzeuge": fahrzeuge,
		"natur": natur,
		"fundorte": Schiffsteile.lage_als_daten(),
		"schiffsteile": reparatur.zustand,
		"hoehlen": Hoehlen.lage_als_daten(),
		"geschafft": abflug.geschafft,
		"begleiter": {
			"zeit": begleiter.gemeinsame_zeit,
			"erzaehlt": begleiter.erzaehlt,
			"erlebt": begleiter.erlebt,
		},
	}
	daten.merge(cockpit.daten())
	daten["wegpunkte"] = wegpunkte.daten()
	daten["bordlicht"] = cockpit.raumschiff.raum.lichter.daten()
	daten["bauform"] = Raumschiff.BAUFORM
	daten["landform"] = Gelaende.LANDFORM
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
	return daten if pruefen(pfad, daten) == Zustand.PASST else {}


## Stellt alles so her, wie es gespeichert wurde. Gibt false zurück, wenn es nichts zu laden gibt.
func laden() -> bool:
	var daten := lesen()
	if daten.is_empty():
		return false
	var inventar := spieler.inventar
	_alter_boden = not daten.has("landform")
	Planeten.aktuell = int(daten.planet)
	for titel in daten.stufen:
		spieler.verbesserungen.stufen[titel] = int(daten.stufen[titel])
	spieler.verbesserungen.anwenden()
	inventar.werkzeuge.assign(daten.werkzeuge)
	inventar.rucksack.laden(daten.rucksack)
	inventar.lager.laden(daten.lager)
	spieler.hotbar.laden(daten.hotbar.plaetze, int(daten.hotbar.gewaehlt))
	spieler.laser.laden(daten.laser)
	reparatur.laden(daten.schiffsteile)
	# Auch was es nicht mehr gibt, belegt einen Platz in der Liste, denn die Kabel zählen danach.
	var gebaut := []
	for eintrag in daten.bauteile:
		var rezept := Rezepte.finden(eintrag.name)
		if rezept.is_empty():
			gebaut.append(null)
			continue
		var bauteil: Bauteil = spieler.baumeister.setzen(rezept, _lage(eintrag), eintrag.get("anstrich", {}))
		gebaut.append(bauteil)
		bauteil.daten_laden(eintrag.daten)
	if daten.get("kabel") is Array:
		stromnetz.laden(daten.kabel, gebaut)
	else:
		stromnetz.selbst_verbinden()
	spieler.maler.wahl.merge(daten.get("maler", {}), true)
	var schiff := cockpit.raumschiff
	var altes_schiff: bool = not daten.has("bauform")
	for eintrag in daten.fahrzeuge:
		spieler.baumeister.setzen(Rezepte.finden("Fahrzeug"), schiff.freier_platz(_lage(eintrag)) if altes_schiff else _lage(eintrag))
	_natur_laden(daten.natur)
	_hoehlen_wiedererkennen(daten.hoehlen)
	cockpit.daten_laden(daten)
	schiff.raum.lichter.laden(daten.get("bordlicht", []))
	var punkte: Dictionary = daten.get("wegpunkte", {})
	for punkt: Dictionary in punkte.get("liste", []):
		punkt.ort[1] = _am_boden(Vector3(punkt.ort[0], punkt.ort[1], punkt.ort[2])).y
	wegpunkte.laden(punkte)
	abflug.geschafft = daten.get("geschafft", false)
	spieler.sauerstoff.vorrat = daten.sauerstoff
	spieler.gesundheit.leben = daten.leben
	spieler.versetzen(schiff.freier_platz(_lage(daten)) if altes_schiff else _lage(daten))
	schiff.raum.schleuse.herrichten()
	begleiter.gemeinsame_zeit = daten.begleiter.zeit
	begleiter.erzaehlt = int(daten.begleiter.erzaehlt)
	begleiter.erlebt.assign(daten.begleiter.erlebt)
	inventar.geaendert.emit()
	return true


## Wo etwas stand und wohin es gedreht war.
func _lage(eintrag: Dictionary) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, eintrag.drehung), _am_boden(Vector3(eintrag.ort[0], eintrag.ort[1], eintrag.ort[2])))


## Hinter den Bergen am Meer liegt der Boden seit Nachtrag 10 höher. Was dort in einem älteren Spielstand steht, kommt mit nach oben.
func _am_boden(ort: Vector3) -> Vector3:
	var gehoben := spieler.gelaende.gehoben(ort.x, ort.z)
	if _alter_boden and gehoben > 0.05 and spieler.hoehlen.bei(ort) == null:
		ort.y = maxf(ort.y + gehoben, spieler.gelaende.hoehe(ort.x, ort.z))
	return ort


## Gefällte Bäume, abgebaute Steine und Baumstümpfe. Jeder Eintrag gehört zu dem Rohstoff an seinem Ort.
func _natur_laden(natur: Array) -> void:
	var nach_ort := {}
	for rohstoff: Rohstoff in get_tree().get_nodes_in_group("rohstoffe"):
		nach_ort[_ortsschluessel(rohstoff.position.x, rohstoff.position.z)] = rohstoff
	for eintrag: Dictionary in natur:
		var schluessel := _ortsschluessel(eintrag.ort[0], eintrag.ort[1])
		if nach_ort.has(schluessel):
			nach_ort[schluessel].daten_laden(eintrag)


## Bis Nachtrag 10 stand nicht im Spielstand, welche Höhlen man kennt. Wo schon Erz abgebaut ist, war man drin.
func _hoehlen_wiedererkennen(gespeichert: Array) -> void:
	if gespeichert.all(func(eintrag: Dictionary) -> bool: return eintrag.has("entdeckt")):
		return
	for rohstoff: Rohstoff in get_tree().get_nodes_in_group("rohstoffe"):
		if rohstoff.hoehle and rohstoff.uebrig <= 0.0 and rohstoff.hoehle.eintrag.entdeckt == 0:
			Hoehlen.entdecken(rohstoff.hoehle.eintrag)


func _ortsschluessel(x: float, z: float) -> Vector2i:
	return Vector2i(roundi(x * 100.0), roundi(z * 100.0))
