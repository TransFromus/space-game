extends CanvasLayer
## Zeigt Inventar, Sauerstoff und den Hinweis zum Sammeln auf dem Bildschirm.

@onready var spieler: CharacterBody3D = get_parent()
@onready var inventar_text: Label = $Rand/Liste/Inventar
@onready var balken: ProgressBar = $Rand/Liste/Balken
@onready var hinweis: Label = $Hinweis


func _ready() -> void:
	var inventar: Inventar = spieler.get_node("Inventar")
	inventar.geaendert.connect(_inventar_zeigen.bind(inventar))
	_inventar_zeigen(inventar)


func _process(_delta: float) -> void:
	var sauerstoff: Sauerstoff = spieler.sauerstoff
	balken.max_value = sauerstoff.maximum
	balken.value = sauerstoff.vorrat
	# Unter einem Viertel wird der Balken rot.
	var knapp := sauerstoff.vorrat < sauerstoff.maximum * 0.25
	balken.modulate = Color(1.0, 0.35, 0.3) if knapp else Color(0.45, 0.8, 1.0)

	var rohstoff: Rohstoff = spieler.angesehener_rohstoff()
	hinweis.text = "E: %s sammeln" % rohstoff.art if rohstoff else ""


func _inventar_zeigen(inventar: Inventar) -> void:
	var zeilen: PackedStringArray = []
	for art in inventar.mengen:
		zeilen.append("%s: %d" % [art, inventar.mengen[art]])
	inventar_text.text = "\n".join(zeilen)
