class_name Raumschiff
extends Node3D
## Das abgestürzte Raumschiff. Es sieht innen und außen aus wie das aus der Lobby, und man kann hineingehen.
## In seiner Nähe legt man gefundene Teile ab, von außen baut man sie ein. Vom Pilotensitz aus fliegt man am Ende weg.

## So schief liegt das Schiff nach dem Absturz (Drehung um die Längsachse).
const NEIGUNG := 0.05
## Die Mitte des Schiffs, vom Lager aus gesehen. Kameras und Drehungen richten sich danach.
const MITTE := Vector3(0, 1.4, -6.15)
## Wo es auf dem Planeten steht (x und z), und wie viel Platz es dort braucht. Die Rampe zeigt nach Süden (+z).
const ORT := Vector2(0, -4.1)
const GRUNDFLAECHE := Rect2(-7.0, -22.1, 14.0, 25.5)
## Früher war das Schiff kürzer. Bäume, Steine und Felsen halten weiter Abstand zum alten Umriss, sonst stünden sie in älteren
## Spielständen woanders. Der längere Bug hat dort trotzdem Platz.
const ALTE_GRUNDFLAECHE := Rect2(-7.0, -20.0, 14.0, 23.4)

## Die Ablegezone für Schiffsteile: So viele Meter reicht sie von der Längsachse des Schiffs nach außen. Sie läuft rund um das
## ganze Schiff, und bis zur Außenhaut bleiben überall mindestens elf Meter.
const ABLEGEWEITE := 16.0
const ACHSE_HINTEN := Vector2(0, 0.5)
const ACHSE_VORN := Vector2(0, -18.5)

## Diese Zahl steht im Spielstand. Fehlt sie dort, stammt er aus der Zeit, als das Schiff noch kürzer war.
const BAUFORM := 2

## Im Titelbild ist das Schiff schon heil und fliegt.
@export var immer_heil: bool = false

@onready var reparatur: Reparatur = get_node_or_null("../Reparatur")
@onready var cockpit: Cockpit = get_node_or_null("../Cockpit")
@onready var neigung: Node3D = $Neigung
@onready var einbau: Node3D = $Neigung/Einbau
@onready var raum: Innenraum = $Neigung/Innenraum


## Liegt diese Stelle unter dem Schiff oder näher als so viele Meter daran?
static func im_weg(ort: Vector2, abstand: float) -> bool:
	return GRUNDFLAECHE.grow(abstand).has_point(ort)


## Bleibt ein Schiffsteil an dieser Stelle (x und z) beim Raumschiff? zugabe macht die Zone um so viele Meter breiter.
static func in_ablegezone(ort: Vector2, zugabe: float = 0.0) -> bool:
	return ort.distance_to(Geometry2D.get_closest_point_to_segment(ort, ACHSE_HINTEN, ACHSE_VORN)) < ABLEGEWEITE + zugabe


func _ready() -> void:
	for teil in Schiffsteile.LISTE:
		var bild := MeshInstance3D.new()
		bild.mesh = Modelle.netz(teil.modell)
		einbau.add_child(bild)
	# Die Außenhaut hält die Sonne von beiden Seiten ab. So bleibt auch an dünnen Stellen kein Spalt für das Licht.
	for bild: MeshInstance3D in $Neigung/Rumpf/Huelle.find_children("*", "MeshInstance3D", true, false) + einbau.get_children():
		bild.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED
	for licht: Light3D in $Neigung/Scheinwerfer.get_children():
		Innenraum.aussperren(licht)
	if immer_heil:
		luft_geben(false)
		$Rauch.visible = false
		fliegt(true)
		return
	raum.steuer = self
	raum.figur = get_node_or_null("../Spieler")
	raum.begehbar_machen()
	raum.schleuse.druck_geaendert.connect(func() -> void: $Neigung/Schleusenluft.dichte = raum.schleuse.druck)
	# Hände, Werkzeug und Begleiter bekommen drinnen das Licht der Lampen im Schiff.
	for pfad: String in ["../Spieler/Kopf/Kamera", "../Begleiter/Koerper"]:
		if has_node(pfad):
			raum.lichter.mitlaufen_lassen(get_node(pfad))
	Innenraum.fest_machen($Neigung/Rumpf, "schiff_kollision")
	fliegt(false)
	if reparatur:
		reparatur.geaendert.connect(_auffrischen)
		cockpit.zustand_geaendert.connect(_auffrischen)
		_auffrischen()


## Beim Fliegen ist die Schleuse verriegelt und die Rampe eingefahren.
func fliegt(ja: bool) -> void:
	raum.schleuse.verriegelt = ja
	if ja:
		raum.schleuse.zu()
	$Neigung/Rumpf/Rampe.visible = not ja
	neigung.rotation.z = 0.0 if ja and immer_heil else NEIGUNG


## Der Strahl hinter dem Haupttriebwerk, je nach Leistung von 0 bis 1.
func schub_zeigen(leistung: float) -> void:
	var strahl: Node3D = $Neigung/Strahl
	strahl.visible = leistung > 0.05
	strahl.scale = Vector3(1.0, 1.0, maxf(leistung, 0.05) * randf_range(0.94, 1.0))


## Zwei Scheinwerfer am Bug, sie leuchten schräg nach unten. Man schaltet sie am Bedienpult.
func scheinwerfer_stellen(an: bool) -> void:
	$Neigung/Scheinwerfer.visible = an


## In allen Räumen kann man atmen, in der Schleuse je nach Druck, draußen am Schiff nicht. Im Titelbild braucht das niemand.
func luft_geben(ja: bool) -> void:
	$Neigung/Luftzone.aktiv = ja
	$Neigung/Schleusenluft.aktiv = ja


## Ein Platz in der Schleuse, mit dem Blick zur äußeren Tür.
func schleusenplatz() -> Transform3D:
	return Transform3D(Basis(Vector3.UP, global_rotation.y + PI), neigung.global_transform * Innenraum.IN_DER_SCHLEUSE)


## Wer in einem älteren Spielstand im Schiff oder vor dem Bug stand, steckte jetzt vielleicht in einer Wand. Drinnen kommt er
## auf den Weg in der Mitte, draußen neben das Schiff.
func freier_platz(lage: Transform3D) -> Transform3D:
	var ort := neigung.global_transform.affine_inverse() * lage.origin
	if Innenraum.PLATZ.has_point(ort):
		ort = Vector3(0.0, 0.05, clampf(ort.z, Innenraum.HINTER_DEM_SITZ.z, 2.0))
		return Transform3D(lage.basis, neigung.global_transform * ort)
	if im_weg(Vector2(lage.origin.x, lage.origin.z), 0.0) and absf(lage.origin.x) < 4.0 and not ALTE_GRUNDFLAECHE.has_point(Vector2(lage.origin.x, lage.origin.z)):
		return Transform3D(lage.basis, Vector3(8.0, lage.origin.y, lage.origin.z))
	return lage


## Ist dieser Punkt in einem der Räume?
func ist_drinnen(punkt: Vector3) -> bool:
	return raum.ist_drinnen(punkt)


func hinweis_text(spieler: Spieler) -> String:
	if ist_drinnen(spieler.global_position):
		return ""
	var nummer := reparatur.naechstes()
	if nummer >= 0:
		var kosten := Schiffsteile.kosten(nummer)
		if spieler.inventar.reicht_fuer(kosten):
			return "{benutzen}: %s einbauen (%s)" % [Schiffsteile.titel(nummer), Rezepte.kosten_text(kosten)]
		return "%s einbauen kostet %s" % [Schiffsteile.titel(nummer), Rezepte.kosten_text(kosten)]
	if cockpit.ausgefallen:
		return "Das Haupttriebwerk ist defekt. Bau am Reparaturpunkt das fehlende Teil ein"
	if reparatur.fertig():
		return "Alles repariert. Setz dich im Cockpit auf den Pilotensitz"
	return "Es fehlen noch %d Schiffsteile" % (reparatur.anzahl("verloren") + reparatur.anzahl("geladen"))


func benutzen(spieler: Spieler) -> void:
	if reparatur.anzahl("geborgen") > 0 and not ist_drinnen(spieler.global_position):
		reparatur.einbauen()


## Was man im Pilotensitz tun kann, steht in cockpit.gd.
func sitz_hinweis() -> String:
	return cockpit.sitz_hinweis() if cockpit else "Pilotensitz"


func hinsetzen() -> void:
	if cockpit:
		cockpit.hinsetzen()


## Die Bilder unter Einbau haben dieselbe Reihenfolge wie die Liste in schiffsteile.gd.
func _auffrischen() -> void:
	# Beim Start ist die Reparatur noch nicht bereit. Sie meldet sich gleich noch einmal.
	if reparatur.zustand.is_empty():
		return
	# Der Rauch kommt aus dem Loch, in dem das Triebwerk fehlt, und nach einem Ausfall aus dem Triebwerk selbst.
	$Rauch.emitting = reparatur.zustand[-1] != "eingebaut" or cockpit.ausgefallen
	for i in reparatur.zustand.size():
		einbau.get_child(i).visible = reparatur.zustand[i] == "eingebaut"
