class_name Spielstand
extends Node
## Speichert alle 20 Sekunden und beim Beenden. Beim Start wird der Spielstand wieder geladen.

const VERSION := 3
const PFAD := "user://spielstand.json"

@export var pfad: String = PFAD

@onready var spieler: Spieler = $"../Spieler"
@onready var begleiter: Begleiter = $"../Begleiter"
@onready var reparatur: Reparatur = $"../Reparatur"
@onready var abflug: Abflug = $"../Abflug"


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
	var bauteile: Array[Dictionary] = []
	for bauteil: Bauteil in get_tree().get_nodes_in_group("bauteile"):
		var ort := bauteil.global_position
		bauteile.append({
			"name": bauteil.rezept.name,
			"ort": [ort.x, ort.y, ort.z],
			"drehung": bauteil.global_rotation.y,
			"brennzeit": bauteil.brennzeit if bauteil is Generator else 0.0,
		})
	var ort := spieler.global_position
	var daten := {
		"version": VERSION,
		"planet": Planeten.aktuell,
		"mengen": spieler.inventar.mengen,
		"werkzeuge": spieler.inventar.werkzeuge,
		"stufen": spieler.verbesserungen.stufen,
		"sauerstoff": spieler.sauerstoff.vorrat,
		"ort": [ort.x, ort.y, ort.z],
		"drehung": spieler.rotation.y,
		"bauteile": bauteile,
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


## Gibt false zurück, wenn es keinen brauchbaren Spielstand gibt.
func laden() -> bool:
	if not FileAccess.file_exists(pfad):
		return false
	var daten: Variant = JSON.parse_string(FileAccess.get_file_as_string(pfad))
	if not daten is Dictionary or not int(daten.get("version", 0)) in range(1, VERSION + 1):
		# Zur Seite legen statt überschreiben, vielleicht lässt er sich noch retten.
		DirAccess.rename_absolute(pfad, pfad + ".kaputt")
		return false

	# Fehlt in älteren Spielständen, damals gab es nur den ersten Planeten.
	Planeten.aktuell = int(daten.get("planet", 0))
	for art in daten.mengen:
		spieler.inventar.mengen[art] = int(daten.mengen[art])
	spieler.inventar.werkzeuge.assign(daten.werkzeuge)
	for titel in daten.stufen:
		spieler.verbesserungen.stufen[titel] = int(daten.stufen[titel])
	spieler.verbesserungen.anwenden()
	# Ältere Spielstände (Version 1 und 2) stammen aus einer anderen Landschaft. Der Boden passt nicht mehr,
	# deshalb kommen die Bauteile als Rohstoffe zurück, und es geht am Raumschiff weiter.
	var alt := int(daten.version) < VERSION
	for eintrag in daten.bauteile:
		for rezept in Rezepte.LISTE:
			if rezept.name != eintrag.name:
				continue
			if alt:
				for art in rezept.kosten:
					spieler.inventar.mengen[art] += rezept.kosten[art]
			else:
				var lage := Transform3D(Basis(Vector3.UP, eintrag.drehung), _vektor(eintrag.ort))
				var bauteil: Bauteil = spieler.baumeister.setzen(rezept, lage)
				if bauteil is Generator:
					bauteil.brennzeit = eintrag.brennzeit
	# Diese beiden fehlen in Spielständen aus Etappe 4.
	reparatur.laden(daten.get("schiffsteile", []))
	abflug.geschafft = daten.get("geschafft", false)
	spieler.sauerstoff.vorrat = daten.sauerstoff
	if not alt:
		spieler.versetzen(Transform3D(Basis(Vector3.UP, daten.drehung), _vektor(daten.ort)))
	begleiter.gemeinsame_zeit = daten.begleiter.zeit
	begleiter.erzaehlt = int(daten.begleiter.erzaehlt)
	begleiter.erlebt.assign(daten.begleiter.erlebt)
	spieler.inventar.geaendert.emit()
	return true


func _vektor(zahlen: Array) -> Vector3:
	return Vector3(zahlen[0], zahlen[1], zahlen[2])
