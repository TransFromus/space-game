class_name Schiffsteil
extends StaticBody3D
## Ein Schiffsteil in der Welt. Solange es verloren ist, zeigt ein Lichtstrahl von Weitem, wo es liegt.
## Bringt man es zum Raumschiff, liegt es dort, bis es eingebaut wird.

## Platz in der Liste in schiffsteile.gd.
var nummer: int

@onready var reparatur: Reparatur = $"../Reparatur"


func _ready() -> void:
	add_to_group("schiffsteile")
	var bild := Schiffsteile.einzeln(nummer)
	# Halb im Boden, als wäre es dort eingeschlagen.
	bild.position.y -= 0.12
	if Schiffsteile.lage[nummer].schaden == "Totalschaden":
		bild.material_overlay = _russ()
	add_child(bild)
	reparatur.geaendert.connect(_auffrischen)
	_auffrischen()


## Ein Totalschaden sieht verbrannt aus.
func _russ() -> StandardMaterial3D:
	var russ := StandardMaterial3D.new()
	russ.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	russ.albedo_color = Color(0.06, 0.05, 0.05, 0.62)
	return russ


func liegt_hier() -> bool:
	return reparatur.zustand[nummer] == "verloren"


## Liegt es geborgen beim Raumschiff und wartet auf den Einbau? In alten Spielständen kann der Platz noch weit weg sein.
func liegt_bereit() -> bool:
	return reparatur.zustand[nummer] == "geborgen" and Raumschiff.in_ablegezone(Vector2(position.x, position.z), 5.0)


func hinweis_text(spieler: Spieler) -> String:
	var titel := Schiffsteile.titel(nummer)
	if liegt_bereit():
		return "%s liegt bereit. Eingebaut wird am Raumschiff" % titel
	if Schiffsteile.LISTE[nummer].groesse != "klein":
		return "%s: zu schwer zum Tragen. Du brauchst ein Fahrzeug mit Kran." % titel
	if spieler.inventar.bestes("Spitzhacke").is_empty():
		return "%s steckt fest. Du brauchst eine Spitzhacke." % titel
	if reparatur.getragen() >= 0:
		return "Du trägst schon ein Teil"
	return "{benutzen} halten: %s aufheben" % titel


## Kleine Teile trägt man in den Händen. Für alles andere braucht man das Fahrzeug mit Kran.
func laesst_sich_heben(spieler: Spieler) -> bool:
	return liegt_hier() and Schiffsteile.LISTE[nummer].groesse == "klein" and reparatur.getragen() < 0 \
			and not spieler.inventar.bestes("Spitzhacke").is_empty()


func aufheben(spieler: Spieler) -> void:
	reparatur.aufheben(nummer)
	# Dafür braucht man beide Hände, der Begleiter muss Platz machen.
	if spieler.begleiter and spieler.begleiter.ist_da():
		spieler.begleiter.wegschicken()


## Legt das Teil an eine andere Stelle. richtung ist die Drehung in Radiant.
func hinlegen(ort: Vector3, richtung: float) -> void:
	position = ort
	rotation.y = richtung
	reset_physics_interpolation()
	Schiffsteile.lage[nummer].merge({"liegt": Vector2(ort.x, ort.z), "richtung": richtung}, true)


## Zu sehen ist es, solange es verloren ist oder beim Raumschiff bereitliegt.
func _auffrischen() -> void:
	visible = liegt_hier() or liegt_bereit()
	$Lichtstrahl.visible = liegt_hier()
	$Kollision.set_deferred("disabled", not visible)
