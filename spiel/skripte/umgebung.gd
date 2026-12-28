extends WorldEnvironment
## Himmel, Nebel und Licht für jeden Planeten. Alle Werte kommen aus der Ressource des Planeten (planetenstil.gd).

@onready var sonne: DirectionalLight3D = $Sonne
@onready var fuelllicht: DirectionalLight3D = $Fuelllicht


func _ready() -> void:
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
