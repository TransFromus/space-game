class_name Pilotensitz
extends StaticBody3D
## Der Pilotensitz. In der Lobby fliegt man von hier aus, auf dem Planeten startet man das reparierte Schiff.
##
## Er fährt auf zwei Schienen vor und zurück, an jedem Ende hält ihn ein Anschlag. Wohin man ihn geschoben hat, merken sich die
## Einstellungen. So steht er beim nächsten Besuch noch am selben Platz, in der Lobby und auf jedem Planeten.
## Schaut man hoch zur Tafel an der Decke (cockpit.gd), rutscht er von selbst ein Stück zurück und danach wieder nach vorn.
##
## Ansehen kann man den ganzen Sitz bis zur Kopfstütze. Anstoßen kann man nur am Körper des Sitzes, er ist schmaler. So kommt
## man auf beiden Seiten vorbei bis ans Pult.

## Alle Stellen sind vom Schiff aus gemessen, nach vorn geht es Richtung -z. Die ersten drei stehen auch in werkzeuge/schiff.py.
const VORN := -12.8
const NORMAL := -12.6
const HINTEN := -12.15
## Mindestens so weit hinten steht er, wenn man zur Tafel hochschaut. Dann hat man alle drei Reihen gut im Blick.
const UNTER_DER_TAFEL := -12.3
## Wo die Augen sind, wenn man darin sitzt, und wo man nach dem Aufstehen steht. Beides ist vom Sitz aus gemessen.
const AUGEN := Vector3(0.0, 1.5, -0.15)
const DAHINTER := Vector3(0.0, 0.05, 1.1)
## So schnell fährt er höchstens, in Metern pro Sekunde. Je größer WEICH ist, desto härter fährt er an und bremst.
const TEMPO := 0.65
const WEICH := 8.0
## So viele Meter schiebt ihn ein Schritt am Mausrad.
const RADSCHRITT := 0.05
## So laut rollt er bei vollem Tempo.
const LAUT := 0.35
## So viele Sekunden nach dem letzten Schieben rastet er ein, und sein Platz wird gespeichert.
const RUHE := 0.6

## Schaut gerade jemand vom Sitz aus zur Tafel an der Decke?
var blick_zur_tafel: bool = false
## Hierhin hat man ihn geschoben, bis dorthin fährt er.
var stelle: float = NORMAL

## Wo er gerade ist. Das Ziel wandert gleichmäßig, und der Sitz läuft ihm weich hinterher.
var _hier: float = NORMAL
var _ziel: float = NORMAL
var _geschoben: bool = false
var _seit_schieben: float = 0.0
var _rollen: AudioStreamPlayer

@onready var raum: Innenraum = owner


func _ready() -> void:
	# Er fährt in jedem Bild ein Stück, nicht nur 60-mal in der Sekunde, und zwar vor der Kamera, die an ihm hängt.
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	process_priority = -1
	stelle = clampf(NORMAL + Einstellungen.pilotensitz, VORN, HINTEN)
	_ziel = stelle
	_hier = stelle
	position.z = _hier
	var schatten := MeshInstance3D.new()
	schatten.mesh = Modelle.netz("sitzschatten")
	schatten.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	schatten.layers = Innenraum.EBENE
	add_child(schatten)


## Schließt man das Spiel direkt nach dem Schieben, ist der Platz trotzdem gespeichert.
func _exit_tree() -> void:
	if _geschoben:
		_merken()


func hinweis_text(_figur: Node3D) -> String:
	return raum.steuer.sitz_hinweis() if raum.steuer else "Pilotensitz"


func benutzen(_figur: Node3D) -> void:
	if raum.steuer:
		raum.steuer.hinsetzen()


## Wo die Augen gerade sind, wenn jemand darin sitzt.
func augen() -> Vector3:
	return position + AUGEN


## Hier steht man nach dem Aufstehen.
func dahinter() -> Vector3:
	return position + DAHINTER


# Schieben

## Schiebt ihn um so viele Meter nach hinten, mit einer negativen Zahl nach vorn. An den Anschlägen ist Schluss.
func schieben(weg: float) -> void:
	# Ist er schon von selbst zurückgerutscht, geht es von dort aus weiter nach hinten.
	var neu := clampf((_wohin() if weg > 0.0 else stelle) + weg, VORN, HINTEN)
	if neu == stelle:
		return
	stelle = neu
	_geschoben = true
	_seit_schieben = 0.0


## Das Mausrad: hoch schiebt ihn nach vorn, runter nach hinten.
func rad(event: InputEvent) -> void:
	var taste := event as InputEventMouseButton
	if taste and taste.pressed and taste.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		schieben(RADSCHRITT if taste.button_index == MOUSE_BUTTON_WHEEL_DOWN else -RADSCHRITT)


func _wohin() -> float:
	return maxf(stelle, UNTER_DER_TAFEL) if blick_zur_tafel else stelle


func _process(delta: float) -> void:
	_ziel = move_toward(_ziel, _wohin(), TEMPO * delta)
	var neu := lerpf(_hier, _ziel, 1.0 - exp(-WEICH * delta))
	if absf(neu - _wohin()) < 0.0005:
		neu = _wohin()
	_rollen_lassen(absf(neu - _hier) / maxf(delta, 0.001))
	if neu != _hier:
		_hier = neu
		position.z = _hier
	if _geschoben:
		_seit_schieben += delta
		if _seit_schieben > RUHE:
			_merken()
			Klang.spielen("sitz_rastet")


## Je schneller er fährt, desto lauter und höher rollt er.
func _rollen_lassen(tempo: float) -> void:
	if tempo < 0.01:
		if _rollen and _rollen.playing:
			_rollen.stop()
		return
	if _rollen == null:
		_rollen = Klang.dauerton("sitz_rollt")
		add_child(_rollen)
	_rollen.volume_linear = LAUT * minf(tempo / TEMPO, 1.0)
	_rollen.pitch_scale = 0.75 + 0.35 * minf(tempo / TEMPO, 1.0)
	if not _rollen.playing:
		_rollen.play()


func _merken() -> void:
	_geschoben = false
	Einstellungen.pilotensitz = stelle - NORMAL
	Einstellungen.speichern()
