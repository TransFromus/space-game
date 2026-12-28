class_name Umgebung
extends WorldEnvironment
## Himmel, Nebel und Licht für jeden Planeten. Alle Werte kommen aus der Ressource des Planeten (planetenstil.gd).

## So viel heller wird das Bild, wenn sich die Augen in einer Höhle an die Dunkelheit gewöhnt haben.
const AUGEN := 1.3

## Wie sehr man in einer Höhle ist, von 0 bis 1. Setzt hoehlen.gd.
var hoehle: float = 0.0:
	set(neu):
		if neu != hoehle:
			hoehle = neu
			environment.tonemap_exposure = _belichtung * lerpf(1.0, AUGEN, hoehle)

var _belichtung: float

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
	anwenden(Planeten.stil())
	Einstellungen.grafik_geaendert.connect(_grafik_anwenden)
	_grafik_anwenden()


func _grafik_anwenden() -> void:
	environment.ssao_enabled = Grafik.werte().ssao
	sonne.directional_shadow_max_distance = Grafik.werte().schattenweite


func anwenden(stil: Planetenstil) -> void:
	var himmel: ShaderMaterial = environment.sky.sky_material
	himmel.set_shader_parameter("oben", stil.himmel_oben)
	himmel.set_shader_parameter("horizont", stil.himmel_horizont)
	himmel.set_shader_parameter("wolken", stil.wolken)
	environment.fog_light_color = stil.nebelfarbe
	environment.fog_density = stil.nebeldichte
	environment.ambient_light_color = stil.grundfarbe
	environment.ambient_light_energy = stil.grundstaerke
	environment.adjustment_saturation = stil.saettigung
	sonne.light_color = stil.sonnenfarbe
	sonne.light_energy = stil.sonnenstaerke
	fuelllicht.light_color = stil.fuellfarbe
	fuelllicht.light_energy = stil.fuellstaerke
	# Das Felsentor einer Höhle steht draußen. Es bekommt mehr Himmelslicht als alles andere, sonst wäre es am Rand
	# des Eingangs dunkler als drinnen, wo das Licht im Modell steht.
	var fels: ShaderMaterial = preload("res://szenen/material/hoehle.tres")
	fels.set_shader_parameter("nebelfarbe", stil.nebelfarbe)
	fels.set_shader_parameter("nebeldichte", stil.nebeldichte)
	fels.set_shader_parameter("himmelslicht", stil.grundfarbe.srgb_to_linear() * stil.grundstaerke * 3.0)
