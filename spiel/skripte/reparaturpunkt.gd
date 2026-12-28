class_name Reparaturpunkt
extends StaticBody3D
## Platzhalter: eine offene Klappe am Haupttriebwerk. Nach einem Ausfall fehlt dort ein Teil, und man baut es wieder ein.
## Wann das Triebwerk ausfällt, steht in cockpit.gd. Das Teil kostet nichts und muss nicht gesucht werden.

## Fehlt im Titelbild und im Intro, dort bleibt die Klappe unsichtbar.
@onready var cockpit: Cockpit = get_node_or_null("../../../Cockpit")


func _ready() -> void:
	if cockpit:
		cockpit.zustand_geaendert.connect(_auffrischen)
	_auffrischen()


func hinweis_text(_spieler: Spieler) -> String:
	return "{benutzen}: fehlendes Teil einbauen" if cockpit.ausgefallen else "Das Triebwerk ist repariert"


func benutzen(spieler: Spieler) -> void:
	if not cockpit.ausgefallen:
		return
	cockpit.reparieren()
	Klang.spielen("bauen")
	Klang.spielen("geschafft")
	spieler.erlebnis.emit("teil_eingebaut")


## Nach der Reparatur steckt das Teil in der Klappe. Sie geht erst zu, wenn die Triebwerke wieder laufen.
func _auffrischen() -> void:
	var fehlt := cockpit != null and cockpit.ausgefallen
	var offen := fehlt or (cockpit != null and cockpit.ship_repaired and not cockpit.final_repair_done)
	visible = offen
	$Form.set_deferred("disabled", not offen)
	$Teil.visible = not fehlt
	$Lichtstrahl.visible = fehlt
