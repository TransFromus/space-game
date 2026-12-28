class_name Schiffsteil
extends StaticBody3D
## Ein verlorenes Schiffsteil in der Welt. Ein Lichtstrahl zeigt von Weitem, wo es liegt.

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


func hinweis_text(spieler: Spieler) -> String:
	var titel := Schiffsteile.titel(nummer)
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


## Legt das Teil an eine andere Stelle.
func hinlegen(ort: Vector3) -> void:
	position = ort
	Schiffsteile.lage[nummer].liegt = Vector2(ort.x, ort.z)


## Nur ein verlorenes Teil ist hier zu sehen.
func _auffrischen() -> void:
	visible = liegt_hier()
	$Kollision.set_deferred("disabled", not liegt_hier())
