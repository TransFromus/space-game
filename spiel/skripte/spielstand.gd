class_name Spielstand
extends Node
## Speichert alle 20 Sekunden und beim Beenden. Beim Start wird der Spielstand wieder geladen.

const VERSION := 5
const PFAD := "user://spielstand.json"

@export var pfad: String = PFAD

@onready var spieler: Spieler = $"../Spieler"
@onready var begleiter: Begleiter = $"../Begleiter"
@onready var reparatur: Reparatur = $"../Reparatur"
@onready var abflug: Abflug = $"../Abflug"


## Wie weit man ist, für Titelbild und Lobby.
enum Stand { NEU, ANGEFANGEN, GESCHAFFT }


## Schaut nur kurz in die Datei, ohne etwas zu laden oder zu ändern.
static func stand() -> Stand:
	if not FileAccess.file_exists(PFAD):
		return Stand.NEU
	var leser := JSON.new()
	if leser.parse(FileAccess.get_file_as_string(PFAD)) != OK or not leser.data is Dictionary:
		return Stand.NEU
	return Stand.GESCHAFFT if leser.data.get("geschafft", false) else Stand.ANGEFANGEN


func _ready() -> void:
	$Uhr.timeout.connect(speichern)
	# Erst laden, wenn alle anderen Teile der Szene bereit sind.
	_starten.call_deferred()


func _notification(was: int) -> void:
	if was == NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		speichern()


func _starten() -> void:
	if laden():
		begleiter.reagieren("zurueck")
	elif Ankunft.abspielen:
		$"../Ankunft".starten()
	else:
		begleiter.reagieren("start")


func speichern() -> void:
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
	var ort := spieler.global_position
	var daten := {
		"version": VERSION,
		"planet": Planeten.aktuell,
		"rucksack": spieler.inventar.rucksack.inhalt,
		"lager": spieler.inventar.lager.inhalt,
		"werkzeuge": spieler.inventar.werkzeuge,
		"stufen": spieler.verbesserungen.stufen,
		"sauerstoff": spieler.sauerstoff.vorrat,
		"leben": spieler.gesundheit.leben,
		"ort": [ort.x, ort.y, ort.z],
		"drehung": spieler.rotation.y,
		"bauteile": bauteile,
		"fahrzeuge": fahrzeuge,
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


## Liest die Datei. Leer, wenn es keinen brauchbaren Spielstand gibt.
func lesen() -> Dictionary:
	if not FileAccess.file_exists(pfad):
		return {}
	var daten: Variant = JSON.parse_string(FileAccess.get_file_as_string(pfad))
	if not daten is Dictionary or not int(daten.get("version", 0)) in range(1, VERSION + 1):
		# Zur Seite legen statt überschreiben, vielleicht lässt er sich noch retten.
		DirAccess.rename_absolute(pfad, pfad + ".kaputt")
		return {}
	return daten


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
		spieler.verbesserungen.stufen[titel] = int(daten.stufen[titel])
	if version < 4:
		_altes_inventar_laden(daten)
	else:
		spieler.verbesserungen.anwenden()
		inventar.werkzeuge.assign(daten.werkzeuge)
		inventar.rucksack.laden(daten.rucksack)
		inventar.lager.laden(daten.lager)
	reparatur.laden(daten.get("schiffsteile", []))

	# Version 1 und 2 stammen aus einer anderen Landschaft. Der Boden passt nicht mehr, deshalb kommen
	# die Bauteile als Rohstoffe zurück, und es geht am Raumschiff weiter.
	var andere_landschaft := version < 3
	for eintrag in daten.bauteile:
		var rezept := Rezepte.finden(eintrag.name)
		if rezept.is_empty():
			continue
		if andere_landschaft:
			for art: String in rezept.kosten:
				inventar.anliefern(art, rezept.kosten[art])
			continue
		var lage := Transform3D(Basis(Vector3.UP, eintrag.drehung), _vektor(eintrag.ort))
		var bauteil: Bauteil = spieler.baumeister.setzen(rezept, lage)
		bauteil.daten_laden(eintrag.get("daten", eintrag))
	for eintrag in daten.get("fahrzeuge", []):
		spieler.baumeister.setzen(Rezepte.finden("Fahrzeug"), Transform3D(Basis(Vector3.UP, eintrag.drehung), _vektor(eintrag.ort)))

	abflug.geschafft = daten.get("geschafft", false)
	spieler.sauerstoff.vorrat = daten.sauerstoff
	spieler.gesundheit.leben = daten.get("leben", spieler.gesundheit.maximum)
	# Seit Version 5 ist das Raumschiff größer. Wer direkt daneben stand, wäre jetzt mittendrin.
	var im_schiff := version < 5 and _vektor(daten.ort).distance_to($"../Raumschiff".global_position) < 7.0
	if not andere_landschaft and not im_schiff:
		spieler.versetzen(Transform3D(Basis(Vector3.UP, daten.drehung), _vektor(daten.ort)))
	begleiter.gemeinsame_zeit = daten.begleiter.zeit
	begleiter.erzaehlt = int(daten.begleiter.erzaehlt)
	begleiter.erlebt.assign(daten.begleiter.erlebt)
	inventar.geaendert.emit()
	return true


## Vor Version 4 war das Inventar nur eine Zahl je Rohstoff. Was nicht in den Rucksack passt, kommt ins Lager,
## und das gibt es dafür geschenkt.
func _altes_inventar_laden(daten: Dictionary) -> void:
	var stapel := 0
	for art in daten.mengen:
		stapel += ceili(daten.mengen[art] / float(Faecher.STAPEL))
	var lager: Dictionary = Verbesserungen.LISTE[0]
	spieler.verbesserungen.stufen[lager.name] = clampi(ceili(stapel / 9.0), 1, lager.hoechstens)
	spieler.verbesserungen.anwenden()
	for art: String in daten.mengen:
		spieler.inventar.anliefern(art, int(daten.mengen[art]))
	for werkzeug: String in daten.werkzeuge:
		spieler.inventar.werkzeuge.append("Stein" + werkzeug.to_lower())


func _vektor(zahlen: Array) -> Vector3:
	return Vector3(zahlen[0], zahlen[1], zahlen[2])
