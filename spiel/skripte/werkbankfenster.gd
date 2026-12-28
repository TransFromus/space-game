class_name Werkbankfenster
extends Fenster
## Die Werkbank im Raumschiff. Hier baut man das Lasergerät, schaltet Laser frei und stellt sie her.

var _geraet: Karte
var _karten: Dictionary[String, Karte] = {}


func _ready() -> void:
	super()
	titel.text = "Werkbank"
	var reihe := galerie(3)
	_geraet = karte_anlegen(reihe, "Das Gerät allein hat keine Wirkung. Es braucht einen Laser.", spieler.laser.geraet_herstellen)
	for name_ in Laser.LISTE:
		_karten[name_] = karte_anlegen(reihe, Laser.LISTE[name_].text, _laser_kaufen.bind(name_))


## Erst freischalten, dann herstellen.
func _laser_kaufen(name_: String) -> void:
	if spieler.laser.freigeschaltet.has(name_):
		if spieler.laser.herstellen(name_):
			spieler.erlebnis.emit("laser")
	else:
		spieler.laser.freischalten(name_)


func standardinfo() -> String:
	return Tasten.einsetzen("Den Laser wechselst du, wenn du {laserrad} gedrückt hältst.")


func auffrischen() -> void:
	super()
	var laser := spieler.laser
	_geraet.bild.zeigen("geraet", Aussehen.laser, Vector3(-1, 0.4, -0.5))
	_geraet.zeigen(Laser.GERAET, {} if laser.hat_geraet() else Laser.GERAET_KOSTEN,
			"vorhanden" if laser.hat_geraet() else "herstellen", true, spieler.inventar)
	for name_ in _karten:
		var karte := _karten[name_]
		karte.bild.zeigen(name_, Aussehen.laser.bind(name_), Vector3(-1, 0.4, -0.5))
		if laser.hergestellt.has(name_):
			karte.zeigen(name_, {}, "vorhanden", true, spieler.inventar)
		elif laser.freigeschaltet.has(name_):
			karte.zeigen(name_, Laser.LISTE[name_].kosten, "herstellen" if laser.hat_geraet() else "braucht Lasergerät",
					laser.hat_geraet(), spieler.inventar)
		else:
			karte.zeigen(name_, Laser.LISTE[name_].freischalten, "freischalten", true, spieler.inventar)
