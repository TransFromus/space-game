class_name Umgebung
extends WorldEnvironment
## Himmel, Nebel und Licht für das ganze Spiel: Planeten, Weltraum, Titelbild und Vorspann benutzen dieselbe Szene.
## Alle Werte kommen aus einer Ressource im Ordner planeten/ (planetenstil.gd).

## So viel heller wird das Bild, wenn sich die Augen in einer Höhle an die Dunkelheit gewöhnt haben.
const AUGEN := 1.3

## Leer heißt: der Planet, auf dem man gerade ist.
@export var stil: Planetenstil
## Feste Schattenweite in Metern für kleine Szenen. 0 heißt: so weit, wie es die Grafikstufe sagt.
@export var schattenweite: float = 0.0

## Wie sehr man in einer Höhle ist, von 0 bis 1. Setzt hoehlen.gd.
var hoehle: float = 0.0:
	set(neu):
		if neu != hoehle:
			hoehle = neu
			environment.tonemap_exposure = _belichtung * lerpf(1.0, AUGEN, hoehle)

var _belichtung: float
var _im_weltraum: bool = false

@onready var sonne: DirectionalLight3D = $Sonne
@onready var fuelllicht: DirectionalLight3D = $Fuelllicht


func _ready() -> void:
	# Die Umgebung ist eine gemeinsame Datei. Nur eine eigene Kopie darf sich im Spiel verändern.
	environment = environment.duplicate()
	_belichtung = environment.tonemap_exposure
	# In den Höhlen scheint keine Sonne. Wie hell es dort ist, steht in den Modellen.
	for licht: DirectionalLight3D in [sonne, fuelllicht]:
		licht.light_cull_mask &= ~Hoehlen.EBENE
	sonne.shadow_caster_mask &= ~Hoehlen.EBENE
	# Das Fülllicht wirft keinen Schatten. Ins Schiff darf es deshalb nicht, es schiene dort durch die Wände.
	Innenraum.aussperren(fuelllicht)
	sonne.light_cull_mask &= ~Innenraum.EBENEN_OHNE_SONNE
	add_to_group("umgebung")
	if schattenweite > 0.0:
		sonne.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	anwenden(stil if stil else Planeten.stil())
	Einstellungen.grafik_geaendert.connect(_grafik_anwenden)
	_grafik_anwenden()


func _grafik_anwenden() -> void:
	# Im Weltraum gibt es nur das Schiff, und dessen dunkle Ecken stehen schon im Modell.
	environment.ssao_enabled = Grafik.werte().ssao and not _im_weltraum
	sonne.directional_shadow_max_distance = schattenweite if schattenweite > 0.0 else Grafik.werte().schattenweite


func anwenden(neu: Planetenstil) -> void:
	_im_weltraum = neu.sterne > 0.0
	var himmel: ShaderMaterial = environment.sky.sky_material
	himmel.set_shader_parameter("horizont", neu.himmel_horizont)
	himmel.set_shader_parameter("mitte", neu.himmel_mitte)
	himmel.set_shader_parameter("oben", neu.himmel_oben)
	himmel.set_shader_parameter("sterne", neu.sterne)
	himmel.set_shader_parameter("mond", neu.mond)
	himmel.set_shader_parameter("sonnenfarbe", neu.scheibenfarbe)
	himmel.set_shader_parameter("sonnengroesse", neu.scheibengroesse)
	himmel.set_shader_parameter("sonnenschein", neu.schein)
	environment.fog_enabled = neu.nebeldichte > 0.0
	environment.fog_light_color = neu.nebelfarbe
	environment.fog_density = neu.nebeldichte
	environment.ambient_light_color = neu.grundfarbe
	environment.ambient_light_energy = neu.grundstaerke
	environment.adjustment_saturation = neu.saettigung
	sonne.light_color = neu.sonnenfarbe
	sonne.light_energy = neu.sonnenstaerke
	sonne.basis = lichtrichtung(neu.sonnenrichtung, neu.sonnenhoehe)
	fuelllicht.light_color = neu.fuellfarbe
	fuelllicht.light_energy = neu.fuellstaerke
	fuelllicht.basis = lichtrichtung(neu.sonnenrichtung + 180.0, 60.0)
	# Das Felsentor einer Höhle steht draußen. Es bekommt mehr Himmelslicht als alles andere, sonst wäre es am Rand
	# des Eingangs dunkler als drinnen, wo das Licht im Modell steht.
	var fels: ShaderMaterial = preload("res://szenen/material/hoehle.tres")
	fels.set_shader_parameter("nebelfarbe", neu.nebelfarbe)
	fels.set_shader_parameter("nebeldichte", neu.nebeldichte)
	fels.set_shader_parameter("himmelslicht", neu.grundfarbe.lerp(neu.himmel_oben, 0.6).srgb_to_linear() * neu.grundstaerke * 1.4)
	# Wolken und schwebende Felsen sind weit weg und bekommen nur einen Teil des Dunstes, sonst sähe man sie nicht.
	var fern: ShaderMaterial = preload("res://szenen/material/fern.tres")
	fern.set_shader_parameter("nebelfarbe", neu.nebelfarbe)
	fern.set_shader_parameter("nebeldichte", neu.nebeldichte)
	# Das Meer spiegelt den Himmel und die Sonne.
	var meer: ShaderMaterial = preload("res://szenen/material/wasser.tres")
	meer.set_shader_parameter("himmel", neu.himmel_horizont.lerp(neu.himmel_mitte, 0.4))
	meer.set_shader_parameter("sonnenfarbe", neu.scheibenfarbe)
	meer.set_shader_parameter("zur_sonne", sonne.basis.z)


## So steht ein Licht, das aus dieser Himmelsrichtung und Höhe kommt (beides in Grad).
static func lichtrichtung(richtung: float, hoehe: float) -> Basis:
	return Basis.from_euler(Vector3(-deg_to_rad(hoehe), deg_to_rad(richtung), 0.0))
