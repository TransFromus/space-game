class_name Cockpit
extends Sitz
## Das Cockpit auf dem Planeten: Man setzt sich in den Pilotensitz, sieht sich um und bedient das Pult.
## In der Lobby gibt es das nicht, dort fliegt lobby.gd das Schiff.
##
## Am Anfang ist das Cockpit aus. Der Startknopf lässt es aufwachen (cockpitstrom.gd) und startet die Triebwerke, wenn alle
## Schiffsteile eingebaut sind. Verlässt man das Schiff, geht es wieder aus.
##
## Die vier großen Tasten kommen immer in derselben Reihenfolge dran: Triebwerke, Abheben, Grenze (selbst fliegen, bis zur Grenze
## der Flugzone, wer will) und Orbit. Eine Taste wird erst frei, wenn der Schritt davor erledigt ist.
## Wie das Schiff sich bewegt, steht in schiffsflug.gd.
##
## Beim Starten fällt immer ein Triebwerk aus, bis man draußen am Reparaturpunkt (reparaturpunkt.gd) das fehlende Teil
## eingebaut hat. Danach läuft der Start ohne Ausfall durch.

## Das Triebwerk ist ausgefallen oder wieder heil.
signal zustand_geaendert

enum Schritt { AUS, STARTET, STOTTERT, FAELLT_AUS, BEREIT, HEBT_AB, SCHWEBT, RUNDFLUG, LANDET, ORBIT }

## So weit kann man den Kopf drehen: zur Seite bis zu den Bildschirmen dort, nach oben bis über die Tafel an der Decke.
## Schaut man ganz nach oben, liegen ihre drei Reihen mitten im Bild.
const SEITLICH := deg_to_rad(118.0)
const NACH_OBEN := deg_to_rad(66.0)
const NACH_UNTEN := deg_to_rad(-62.0)
## Beim Hinsetzen schaut man leicht nach unten, dann hat man Fenster und Pult im Blick.
const ANFANGSBLICK := deg_to_rad(-13.0)
## Schaut man höher als TAFELBLICK, macht der Sitz Platz für die Tafel an der Decke. Erst unter GERADEAUS fährt er wieder vor.
## So bleibt er ruhig stehen, solange man dort oben Tasten drückt.
const TAFELBLICK := deg_to_rad(46.0)
const GERADEAUS := deg_to_rad(32.0)
## Beim Rundflug schaut man mehr aus dem Fenster.
const RUNDFLUGBLICK := deg_to_rad(-9.0)
## Im Sitz ist das Blickfeld etwas enger als beim Laufen. So kann man das Pult besser lesen.
const BLICKFELD := 70.0
## So lange laufen die Triebwerke hoch, in Sekunden.
const STARTDAUER := 5.0
## Vor dem Ausfall läuft das Haupttriebwerk unrund: so viele Sekunden, und so viele Meter hebt das Schiff dabei ab.
const STOTTERDAUER := 2.4
const STOTTERHOEHE := 1.3
## Beim Ausfall wird es an Bord dreimal kurz dunkel: von wann bis wann, in Sekunden.
const AUSSETZER: Array[Vector2] = [Vector2(0.0, 0.14), Vector2(0.34, 0.42), Vector2(0.68, 0.9)]
## Danach kommt alle so viele Sekunden der Warnton, bis das Schiff wieder steht.
const WARNPAUSE := 1.1
## So lange vibriert das Schiff vor dem Abheben mindestens, in Sekunden. Zählt der Bordcomputer länger, wartet es auf ihn.
const ZUENDUNG := 2.5
## So lange sitzt man nach dem letzten Knopf mindestens noch im Cockpit, bevor man das Schiff von außen sieht.
const ORBITPAUSE := 2.6
## Was die vier großen Tasten sagen, solange niemand im Sitz ist.
const ERST_SETZEN := "Setz dich erst in den Pilotensitz"
## So viele Sekunden, nachdem man das Schiff verlassen hat, geht das Cockpit aus.
const DRAUSSEN := 2.0
## Was der Bildschirm beim Hochfahren der Reihe nach prüft.
const PRUEFUNGEN: Array[String] = ["Energie ist da", "Sauerstoff ist gut", "Steuerdüsen laufen", "Haupttriebwerk läuft hoch"]

## So weit kippt das Steuerhorn zur Seite und nach vorn.
const HORNWEG := Vector2(0.6, 0.2)

var schritt: Schritt = Schritt.AUS
## Das fehlende Teil ist eingebaut, der nächste Start läuft durch. Diese drei Werte stehen im Spielstand.
var ship_repaired: bool = false
## Der Start nach der Reparatur ist durchgelaufen. Ab jetzt fällt nie wieder ein Triebwerk aus.
var final_repair_done: bool = false
## Ein Triebwerk ist ausgefallen und noch nicht repariert.
var ausgefallen: bool = false

## Sekunden seit dem Beginn dieses Schritts.
var _seit: float = 0.0
## So lange zählt der Bordcomputer vor dem Abheben herunter.
var _countdown: float = 0.0
## Wie stark das Bild gerade wackelt, von 0 bis 1.
var _wackeln: float = 0.0
## Leistung der Triebwerke, von 0 bis 1.
var _haupt: float = 0.0
var _duesen: float = 0.0
var _motor: AudioStreamPlayer
## Spielt die langen Geräusche der Triebwerke. Anders als bei Klang.spielen() halten sie an, wenn man das Menü öffnet.
var _geraeusch := AudioStreamPlayer.new()
## Wie hell Lampen und Bildschirme an Bord gerade sind.
var _bordlicht: float = 1.0
## Wo das Steuerhorn gerade steht, zur Seite und vor und zurück, von -1 bis 1.
var _horn := Vector2.ZERO
## Ist das Schiff nah an der Grenze der Flugzone?
var _gewarnt: bool = false
## So lange ist man schon draußen.
var _draussen: float = 0.0
## Schieben die Tasten zum Laufen gerade den Sitz?
var _darf_schieben: bool = false

@onready var spieler: Spieler = $"../Spieler"
@onready var raumschiff: Raumschiff = $"../Raumschiff"
@onready var reparatur: Reparatur = $"../Reparatur"
@onready var spielstand: Spielstand = $"../Spielstand"
@onready var abflug: Abflug = $"../Abflug"
@onready var flug: Schiffsflug = $Flug
@onready var pult: Bedienpult = raumschiff.raum.pult
@onready var strom: Cockpitstrom = pult.strom
@onready var pilotensitz: Pilotensitz = raumschiff.raum.pilotensitz
@onready var _blickfeld_zu_fuss: float = spieler.kamera.fov


func _ready() -> void:
	pult.werte.zone = flug.zone
	pult.starten.aktion = _startknopf_druecken
	pult.abheben.aktion = func() -> void: _wechseln(Schritt.LANDET if schritt == Schritt.SCHWEBT else Schritt.HEBT_AB)
	pult.grenze.aktion = _wechseln.bind(Schritt.RUNDFLUG)
	pult.orbit.aktion = _wechseln.bind(Schritt.ORBIT)
	_motor = Klang.dauerton("triebwerk")
	_motor.volume_linear = 0.0
	add_child(_motor)
	_geraeusch.bus = "Effekte"
	add_child(_geraeusch)
	reparatur.geaendert.connect(_pult_stellen)
	zustand_geaendert.connect(_pult_stellen)
	strom.geaendert.connect(_pult_stellen)
	strom.ausschalten(true)
	pult.werte_gefragt.connect(_bildschirm_zeigen)
	pult.scheinwerfer.gestellt.connect(func(stufe: int) -> void: raumschiff.scheinwerfer_stellen(stufe == 1))


## Sitzt gerade jemand im Pilotensitz?
func besetzt() -> bool:
	return spieler.sitz == self


## Ist das Schiff gerade in der Luft?
func fliegt() -> bool:
	return schritt in [Schritt.HEBT_AB, Schritt.SCHWEBT, Schritt.RUNDFLUG, Schritt.LANDET, Schritt.ORBIT]


# Ausfall und Reparatur

func faellt_aus() -> bool:
	return not ship_repaired and not final_repair_done


## Das fehlende Teil ist eingebaut.
func reparieren() -> void:
	ausgefallen = false
	ship_repaired = true
	zustand_geaendert.emit()
	spielstand.speichern()


func daten() -> Dictionary:
	return {"ship_repaired": ship_repaired, "final_repair_done": final_repair_done, "triebwerk_ausgefallen": ausgefallen}


## In älteren Spielständen fehlen diese Werte. Dann ist noch nichts ausgefallen und noch nichts repariert.
func daten_laden(gespeichert: Dictionary) -> void:
	ship_repaired = gespeichert.get("ship_repaired", false)
	final_repair_done = gespeichert.get("final_repair_done", false)
	ausgefallen = gespeichert.get("triebwerk_ausgefallen", false) and faellt_aus()
	zustand_geaendert.emit()


# Hinsetzen, umsehen, aufstehen

func hinsetzen() -> void:
	if spieler.sitzt() or spieler.traegt_teil:
		return
	_hinsetzen_beginnen(spieler.kopf, Vector2(0.0, ANFANGSBLICK))
	spieler.hinsetzen(self)
	Klang.spielen("holz_nachlegen", 0.8)
	raumschiff.raum.pilotengurt.anlegen()
	_pult_stellen()


## Wer aufsteht, schaltet die Triebwerke aus. In der Luft geht das nicht.
func aufstehen() -> void:
	if not besetzt():
		return
	if not darf_aufstehen():
		spieler.anzeige.melden("Aufstehen geht erst, wenn das Schiff wieder am Boden steht")
		return
	if schritt != Schritt.AUS:
		_wechseln(Schritt.AUS)
		_geraeusch_spielen("triebwerk_aus")
	spieler.kamera.fov = _blickfeld_zu_fuss
	raumschiff.raum.pilotengurt.loesen()
	spieler.aufstehen(standplatz())
	_pult_stellen()


func darf_aufstehen() -> bool:
	return schritt == Schritt.AUS or schritt == Schritt.BEREIT


## Bringt alles sofort in den Zustand vor dem Start: Das Schiff steht auf seinem Platz, die Triebwerke sind aus.
func zuruecksetzen() -> void:
	flug.abstellen()
	raumschiff.reset_physics_interpolation()
	_wechseln(Schritt.AUS)
	_motor.volume_linear = 0.0
	_geraeusch.stop()
	_haupt = 0.0
	_duesen = 0.0
	aufstehen()


## Hinter dem Sitz im geparkten Schiff. Hier steht man nach dem Aufstehen und nach dem Laden eines Spielstands.
func standplatz() -> Transform3D:
	var geparkt := flug.parkplatz * Transform3D(Basis(Vector3.BACK, Raumschiff.NEIGUNG), Vector3.ZERO)
	return Transform3D(flug.parkplatz.basis, geparkt * pilotensitz.dahinter())


func platz() -> Vector3:
	return raumschiff.neigung.global_transform * (pilotensitz.augen() * Vector3(1.0, 0.0, 1.0))


## Beim Rundflug dreht die Maus links und rechts das Schiff, sonst nur den Kopf.
func umsehen(maus: Vector2) -> void:
	if schritt == Schritt.RUNDFLUG:
		flug.drehen(-maus.x)
	else:
		_blick.x = clampf(_blick.x - maus.x, -SEITLICH, SEITLICH)
	_blick.y = clampf(_blick.y - maus.y, NACH_UNTEN, NACH_OBEN)


func angesehenes_teil() -> Node:
	var hier := auge()
	for teil in raumschiff.raum.bedienteile():
		if teil.getroffen(hier):
			return teil
	return null


func _schiff() -> Node3D:
	return raumschiff.neigung


func _augen_im_schiff() -> Transform3D:
	var im_schiff := _hingleiten(Transform3D(Basis.from_euler(Vector3(_blick.y, _blick.x, 0.0)), pilotensitz.augen()))
	if _wackeln > 0.0:
		var t := Time.get_ticks_msec() / 1000.0
		im_schiff.origin += Vector3(sin(t * 47.0), sin(t * 59.0 + 1.0), sin(t * 41.0 + 2.0)) * 0.006 * _wackeln
	return im_schiff


## Schaut man zur Tafel an der Decke hoch, rutscht der Sitz von selbst zurück. Sonst schiebt man ihn mit den Tasten zum Laufen.
## Beim Rundflug fliegen diese Tasten das Schiff. Wer beim Hinsetzen oder danach noch eine davon hält, muss sie erst loslassen.
func _sitz_bewegen(delta: float) -> void:
	pilotensitz.blick_zur_tafel = besetzt() and _blick.y > (GERADEAUS if pilotensitz.blick_zur_tafel else TAFELBLICK)
	var weg := Input.get_axis("vorwaerts", "zurueck")
	_darf_schieben = besetzt() and schritt != Schritt.RUNDFLUG and (_darf_schieben or weg == 0.0)
	if _darf_schieben and weg != 0.0:
		pilotensitz.schieben(weg * Pilotensitz.TEMPO * delta)


func _unhandled_input(event: InputEvent) -> void:
	if besetzt() and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		pilotensitz.rad(event)


func _process(delta: float) -> void:
	_sitz_bewegen(delta)
	if besetzt() and _seit_hinsetzen < HINSETZDAUER:
		_seit_hinsetzen += delta
		spieler.kamera.fov = lerpf(_blickfeld_zu_fuss, BLICKFELD, smoothstep(0.0, 1.0, _seit_hinsetzen / HINSETZDAUER))
	# Beim Rundflug schaut man nach vorn, denn die Maus lenkt. Am Anfang hebt sich der Blick vom Pult zum Fenster.
	if schritt == Schritt.RUNDFLUG:
		_blick.x = lerpf(_blick.x, 0.0, 1.0 - exp(-6.0 * delta))
		if _seit < 0.8:
			_blick.y = lerpf(_blick.y, RUNDFLUGBLICK, 1.0 - exp(-6.0 * delta))


# Das Pult

## Die Taste zum Benutzen: Sieht man eine Taste am Pult an, drückt sie die. Sonst beendet sie den Rundflug, oder man steht auf.
func benutzen() -> void:
	if schritt == Schritt.RUNDFLUG:
		Klang.spielen("klick")
		_wechseln(Schritt.SCHWEBT)
	elif not druecken():
		aufstehen()


## Drückt, was man gerade ansieht. Gibt false zurück, wenn dort nichts ist.
func druecken() -> bool:
	var teil := angesehenes_teil()
	if teil and schritt != Schritt.RUNDFLUG:
		teil.benutzen(spieler)
	return teil != null


# Der Ablauf

## Jeder Start weckt das Cockpit auf. Fehlen noch Schiffsteile, bleiben nur die Triebwerke aus.
func _startknopf_druecken() -> void:
	strom.starten()
	if reparatur.fertig():
		_wechseln(Schritt.STARTET)


## Verlässt man das Schiff, geht das Cockpit aus.
func _nach_draussen_achten(delta: float) -> void:
	var drinnen := besetzt() or schritt != Schritt.AUS or raumschiff.raum.ist_drinnen(spieler.global_position)
	_draussen = 0.0 if drinnen else _draussen + delta
	if _draussen > DRAUSSEN and strom.wach:
		strom.ausschalten()


func _wechseln(neu: Schritt) -> void:
	schritt = neu
	_seit = 0.0
	match neu:
		Schritt.AUS:
			raumschiff.fliegt(false)
		Schritt.STARTET:
			flug.zone.vermessen(flug.gelaende)
			raumschiff.fliegt(true)
			_geraeusch_spielen("triebwerk_start")
			Klang.computer_meldet("cockpit_start")
		Schritt.STOTTERT:
			Klang.spielen("stoerung")
		Schritt.FAELLT_AUS:
			ausgefallen = true
			flug.sackt_weg = true
			_haupt = 0.0
			_wackeln = 2.5
			_geraeusch_spielen("ausfall")
			Klang.computer_meldet("cockpit_ausfall")
			zustand_geaendert.emit()
		Schritt.BEREIT:
			if not final_repair_done:
				final_repair_done = true
				zustand_geaendert.emit()
				spielstand.speichern()
		Schritt.HEBT_AB:
			_countdown = maxf(Klang.computer_meldet("cockpit_abheben"), ZUENDUNG)
		Schritt.ORBIT:
			Klang.computer_meldet("cockpit_orbit")
	_pult_stellen()


func _physics_process(delta: float) -> void:
	_seit += delta
	match schritt:
		Schritt.STARTET:
			if _seit > STARTDAUER:
				_wechseln(Schritt.STOTTERT if faellt_aus() else Schritt.BEREIT)
		Schritt.STOTTERT:
			flug.anheben(delta, STOTTERHOEHE)
			if _seit > STOTTERDAUER:
				_wechseln(Schritt.FAELLT_AUS)
		Schritt.FAELLT_AUS:
			if _seit > WARNPAUSE and fmod(_seit, WARNPAUSE) < delta:
				Klang.spielen("warnton")
			if flug.landen(delta):
				_wackeln = 1.5
				Klang.spielen("absturz", 0.9)
				_geraeusch_spielen("triebwerk_aus")
				_wechseln(Schritt.AUS)
				spielstand.speichern()
		Schritt.HEBT_AB:
			if _seit > _countdown:
				# Genau in diesem Schritt ist der Countdown vorbei.
				if _seit - delta <= _countdown:
					spieler.begleiter.sagen(Sprueche.zufaellig(Sprueche.geist().ABHEBEN))
				if flug.steigen(delta):
					_wechseln(Schritt.SCHWEBT)
		Schritt.SCHWEBT:
			flug.schweben(delta)
		Schritt.RUNDFLUG:
			flug.fliegen(delta, Input.get_vector("links", "rechts", "vorwaerts", "zurueck"), Input.is_action_pressed("rennen"), pult.schub.stufe)
		Schritt.LANDET:
			if flug.landen(delta):
				_wackeln = 1.0
				Klang.spielen("absturz", 1.5)
				_wechseln(Schritt.BEREIT)
		Schritt.ORBIT:
			if abflug.laeuft:
				flug.in_den_orbit(delta)
			elif flug.ausrichten(delta) and _seit > ORBITPAUSE:
				abflug.starten()
	_auf_grenze_achten()
	_nach_draussen_achten(delta)
	_licht_regeln()
	_steuerhorn_bewegen(delta)
	_triebwerke_regeln(delta)


## Kurz vor der Grenze der Flugzone warnt der Bordcomputer. Das Schiff bremst dort von selbst (flugzone.gd).
func _auf_grenze_achten() -> void:
	var rest := flug.bis_zur_grenze if schritt == Schritt.RUNDFLUG else INF
	if rest < Flugzone.WARNUNG and not _gewarnt:
		_gewarnt = true
		Klang.spielen("warnton")
		Klang.computer_meldet("cockpit_grenze")
	elif rest > Flugzone.ENTWARNUNG:
		_gewarnt = false


func _geraeusch_spielen(ton: String) -> void:
	_geraeusch.stream = Klang.tondatei(ton)
	_geraeusch.play()


func _licht_regeln() -> void:
	var weg := schritt == Schritt.FAELLT_AUS and AUSSETZER.any(func(zeit: Vector2) -> bool: return _seit >= zeit.x and _seit < zeit.y)
	var ziel := 0.15 if weg else 1.0
	if ziel != _bordlicht:
		_bordlicht = ziel
		raumschiff.raum.lichter.bordlicht = ziel


## Beim Rundflug macht das Steuerhorn jede Bewegung mit: vor und zurück mit den Tasten, zur Seite mit Tasten und Maus.
func _steuerhorn_bewegen(delta: float) -> void:
	var ziel := Vector2.ZERO
	if schritt == Schritt.RUNDFLUG:
		ziel = Input.get_vector("links", "rechts", "vorwaerts", "zurueck")
		ziel.x = clampf(ziel.x + flug.lenkung() * 1.6, -1.0, 1.0)
	elif schritt in [Schritt.HEBT_AB, Schritt.LANDET, Schritt.ORBIT]:
		# Auch der Autopilot hat es in der Hand.
		ziel = Vector2(sin(_seit * 0.9) * 0.18, 0.25)
	_horn = _horn.lerp(ziel, 1.0 - exp(-7.0 * delta))
	raumschiff.raum.steuerhorn.rotation = Vector3(_horn.y * HORNWEG.y, 0.0, -_horn.x * HORNWEG.x)


## Sechs Felder auf den Bildschirmen: was am Schiff in Ordnung ist und was gerade eingeschaltet ist.
func _systeme_zeigen() -> void:
	var gut := Farben.MOOS
	var aus := Farben.TINTE
	var eingebaut := reparatur.anzahl("eingebaut")
	var alle := reparatur.zustand.size()
	var licht := raumschiff.raum.lichter.ist_an(Raumlicht.Kreis.BRUECKE)
	pult.werte.systeme = [
		["Schiffsteile", "%d von %d" % [eingebaut, alle], gut if eingebaut == alle else Farben.SIGNAL],
		["Triebwerk", "defekt" if ausgefallen else "läuft" if schritt != Schritt.AUS else "aus", Farben.SIGNAL if ausgefallen else gut if schritt != Schritt.AUS else aus],
		["Luft", "gut", gut],
		["Licht", "an" if licht else "aus", gut if licht else aus],
		["Scheinwerfer", pult.scheinwerfer.stufen[pult.scheinwerfer.stufe], gut if pult.scheinwerfer.stufe else aus],
		["Tempo", pult.schub.stufen[pult.schub.stufe], Farben.LUFT],
	]


## Leistung, Ton und Vibration der Triebwerke. Die Steuerdüsen laufen zuerst hoch, dann das Haupttriebwerk.
func _triebwerke_regeln(delta: float) -> void:
	var an := schritt != Schritt.AUS
	var hochlauf := clampf(_seit / STARTDAUER, 0.0, 1.0) if schritt == Schritt.STARTET else 1.0
	var last := 0.25 if schritt in [Schritt.STARTET, Schritt.BEREIT] else 0.6
	if schritt == Schritt.HEBT_AB:
		last = 0.9
	elif schritt == Schritt.STOTTERT:
		last = 0.75 + 0.35 * sin(_seit * 11.0) * sin(_seit * 4.3)
	elif schritt == Schritt.FAELLT_AUS:
		last = 0.0
	elif schritt == Schritt.RUNDFLUG:
		last = 0.5 + 0.4 * flug.tempo.length() / Schiffsflug.TEMPO_SCHNELL
	elif schritt == Schritt.ORBIT:
		last = 1.0
	_duesen = move_toward(_duesen, smoothstep(0.3, 0.6, hochlauf) if an else 0.0, delta)
	_haupt = move_toward(_haupt, last * smoothstep(0.55, 1.0, hochlauf) if an else 0.0, delta * (4.0 if schritt == Schritt.STOTTERT else 0.6))
	raumschiff.schub_zeigen(_haupt)
	var laut := 0.12 * _duesen + 0.4 * _haupt
	if abflug.laeuft:
		# Wird am Ende das Bild schwarz, verstummt auch das Triebwerk.
		laut *= 1.0 - abflug.dunkel.color.a
	_motor.volume_linear = move_toward(_motor.volume_linear, laut, delta * 0.5)
	_motor.pitch_scale = 0.6 + 0.25 * _duesen + 0.25 * _haupt
	if _motor.playing != (_motor.volume_linear > 0.0):
		_motor.playing = _motor.volume_linear > 0.0
	# Am Boden zittert das Schiff, je mehr Leistung es hat. In der Luft liegt es ruhig.
	var zittern := _haupt * (1.4 if schritt == Schritt.STOTTERT else 0.5) * (1.0 - smoothstep(1.0, 8.0, flug.hoehe)) if an else 0.0
	_wackeln = move_toward(_wackeln, zittern, delta * 1.2)


# Was man sieht und liest

func sitz_hinweis() -> String:
	return "{benutzen}: in den Pilotensitz setzen und anschnallen"


func hinweis() -> String:
	var teil := angesehenes_teil()
	return teil.hinweis_text(spieler) if teil and schritt != Schritt.RUNDFLUG else ""


## Steht rechts unten. Die Taste zum Benutzen steht nur einmal da: Sieht man einen Knopf an, drückt sie ihn, sonst steht man auf.
func tasten_text() -> String:
	if schritt == Schritt.RUNDFLUG:
		return "Maus: Schiff drehen\n{vorwaerts}, {zurueck}: vor und zurück\n{links}, {rechts}: zur Seite\n{rennen}: schneller\n{benutzen}: Rundflug beenden"
	if angesehenes_teil():
		return "Maus: umsehen\n{abbauen} oder {benutzen}: Taste drücken"
	return "Maus: umsehen\n{abbauen}: Taste drücken\n{vorwaerts}, {zurueck} oder Mausrad: Sitz schieben" + ("\n{benutzen}: abschnallen und aufstehen" if darf_aufstehen() else "")


func ziel_text() -> String:
	match schritt:
		Schritt.AUS:
			if ausgefallen:
				return "Steh auf und bau draußen am Triebwerk das fehlende Teil ein"
			if not reparatur.fertig():
				return "Baue erst alle Schiffsteile ein"
			return "Starte die Triebwerke" if strom.wach else "Drück den blinkenden Startknopf links neben dem Steuerhorn"
		Schritt.STARTET: return "Warte, bis die Triebwerke laufen"
		Schritt.STOTTERT, Schritt.FAELLT_AUS: return "Halt dich fest"
		Schritt.BEREIT: return "Heb ab"
		Schritt.RUNDFLUG: return "Dreh um, hier endet die Flugzone" if _gewarnt else "Sieh dir die Insel von oben an"
		Schritt.HEBT_AB, Schritt.LANDET: return "Lehn dich zurück, der Autopilot fliegt"
		Schritt.ORBIT: return "Auf nach Hause"
	return "Dreh eine Runde über der Insel oder flieg in den Orbit"


## Stellt die vier großen Tasten so ein, wie es zum aktuellen Schritt passt.
func _pult_stellen() -> void:
	var fehlen := reparatur.zustand.size() - reparatur.anzahl("eingebaut")
	var aus := Bedienpult.Licht.AUS
	var frei := Bedienpult.Licht.FREI
	var an := Bedienpult.Licht.AN
	if schritt != Schritt.AUS:
		pult.stellen(pult.starten, an, "", "Die Triebwerke laufen")
	elif fehlen > 0 and not strom.wach:
		pult.stellen(pult.starten, frei, "Cockpit einschalten")
	elif fehlen > 0:
		pult.stellen(pult.starten, aus, "", "Gesperrt: Es fehlen noch %d Schiffsteile" % fehlen if fehlen > 1 else "Gesperrt: Es fehlt noch ein Schiffsteil")
	else:
		pult.stellen(pult.starten, frei, "Triebwerke starten")
	pult.abheben.aufschrift = "Landen" if schritt in [Schritt.SCHWEBT, Schritt.LANDET] else "Abheben"
	match schritt:
		Schritt.AUS: pult.stellen(pult.abheben, aus, "", "Gesperrt: Erst die Triebwerke starten")
		Schritt.STARTET: pult.stellen(pult.abheben, aus, "", "Gesperrt: Die Triebwerke laufen noch hoch")
		Schritt.STOTTERT, Schritt.FAELLT_AUS: pult.stellen(pult.abheben, aus, "", "Gesperrt: Mit dem Haupttriebwerk stimmt etwas nicht")
		Schritt.BEREIT: pult.stellen(pult.abheben, frei, "Abheben")
		Schritt.HEBT_AB: pult.stellen(pult.abheben, an, "", "Das Schiff hebt gerade ab")
		Schritt.SCHWEBT: pult.stellen(pult.abheben, an, "Zurückfliegen und landen")
		Schritt.LANDET: pult.stellen(pult.abheben, an, "", "Das Schiff landet gerade")
		_: pult.stellen(pult.abheben, an, "", "Das Schiff ist in der Luft")
	var grund := "Gesperrt: Das Schiff landet gerade" if schritt == Schritt.LANDET else "Gesperrt: Erst abheben"
	match schritt:
		Schritt.SCHWEBT:
			pult.stellen(pult.grenze, frei, "Selbst fliegen, bis zur Grenze der Flugzone")
			pult.stellen(pult.orbit, frei, "In den Orbit fliegen")
		Schritt.RUNDFLUG:
			pult.stellen(pult.grenze, an, "")
			pult.stellen(pult.orbit, aus, "")
		Schritt.ORBIT:
			pult.stellen(pult.grenze, aus, "")
			pult.stellen(pult.orbit, an, "")
		_:
			pult.stellen(pult.grenze, aus, "", grund)
			pult.stellen(pult.orbit, aus, "", grund)
	if not besetzt():
		for taste: Tastenplatte.Taste in [pult.starten, pult.abheben, pult.grenze, pult.orbit]:
			taste.aufgabe = ""
			taste.sperre = ERST_SETZEN
	pult.lenkt = Bedienpult.Lenkt.PILOT if schritt == Schritt.RUNDFLUG \
			else Bedienpult.Lenkt.AUTOMATIK if schritt in [Schritt.HEBT_AB, Schritt.LANDET, Schritt.ORBIT] else Bedienpult.Lenkt.NIEMAND
	_bildschirm_zeigen()


func _bildschirm_zeigen() -> void:
	var werte := pult.werte
	var in_der_luft := fliegt() and flug.hoehe > 1.0
	werte.haupt = _haupt
	werte.duesen = _duesen
	werte.hoehe = flug.hoehe if schritt != Schritt.AUS else -1.0
	werte.tempo = flug.tempo.length()
	werte.rest = flug.bis_zur_grenze if in_der_luft else -1.0
	werte.ort = Vector2(flug.mitte.x, flug.mitte.z)
	werte.lage = raumschiff.neigung.global_basis.get_euler()
	werte.anzug = spieler.sauerstoff.vorrat / spieler.sauerstoff.maximum
	werte.warnung = false
	_systeme_zeigen()
	if _gewarnt:
		# Die Warnung blinkt zweimal in der Sekunde.
		_melden("Grenze", "Ende der Flugzone. Bitte umkehren", fmod(_seit, 0.5) < 0.3)
		return
	# Beim Ausfall blinkt sie schneller, und danach bleibt sie orange, bis das Triebwerk repariert ist.
	var alarm := fmod(_seit, 0.45) < 0.3
	match schritt:
		Schritt.AUS when ausgefallen: _melden("Ausfall", "Haupttriebwerk defekt. Bitte reparieren", true)
		Schritt.AUS: _melden("Bereitschaft", "Triebwerke aus" if reparatur.fertig() else "Es fehlen Schiffsteile")
		Schritt.STOTTERT: _melden("Achtung", "Haupttriebwerk läuft unrund", alarm)
		Schritt.FAELLT_AUS: _melden("Ausfall", "Haupttriebwerk aus. Notlandung", alarm)
		Schritt.STARTET: _melden("Startet", PRUEFUNGEN[mini(floori(_seit / STARTDAUER * PRUEFUNGEN.size()), PRUEFUNGEN.size() - 1)])
		Schritt.BEREIT: _melden("Bereit", "Alle Systeme laufen. Abheben ist frei")
		Schritt.HEBT_AB: _melden("Hebt ab", "Steigt auf %d Meter" % Schiffsflug.SCHWEBEHOEHE)
		Schritt.SCHWEBT: _melden("Schwebt", "Zur Grenze, landen oder in den Orbit")
		Schritt.RUNDFLUG: _melden("Rundflug", "%d Meter pro Sekunde" % roundi(flug.tempo.length()))
		Schritt.LANDET: _melden("Landet", "Der Autopilot fliegt zum Landeplatz")
		Schritt.ORBIT: _melden("Orbit", "Kurs gesetzt. Bitte festhalten")


func _melden(titel: String, text: String, warnung: bool = false) -> void:
	pult.werte.titel = titel
	pult.werte.text = text
	pult.werte.warnung = warnung
