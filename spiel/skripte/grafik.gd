class_name Grafik
## Die drei Grafikstufen aus dem Einstellungsmenü. "Mittel" ist für eine Grafikkarte wie die RTX 2060 gedacht.
##
## Was für das ganze Bild gilt, stellt anwenden() ein. Um Sonne und Gras kümmern sich umgebung.gd und bewuchs.gd
## selbst, sobald das Signal Einstellungen.grafik_geaendert kommt.

enum { NIEDRIG, MITTEL, HOCH }

const STUFEN: Array[Dictionary] = [
	{
		"name": "Niedrig",
		# Kanten glätten: MSAA rechnet genau, FXAA verwischt nur, kostet dafür fast nichts.
		"msaa": Viewport.MSAA_DISABLED, "fxaa": true,
		# Schatten: Auflösung in Bildpunkten, Weichheit und Sichtweite in Metern.
		"schatten": 2048, "weichheit": RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW, "schattenweite": 60.0,
		# Dunkle Ecken unter Büschen und Geräten.
		"ssao": false, "ssao_guete": RenderingServer.ENV_SSAO_QUALITY_LOW, "ssao_halb": true,
		# Sichtweite von Gras in Metern, für alle anderen Pflanzen ein Faktor.
		"gras": 30.0, "pflanzen": 0.6,
		# Um so viele Bildpunkte darf ein Modell in der Ferne ungenau werden.
		"ungenau": 2.5,
	},
	{
		"name": "Mittel", "msaa": Viewport.MSAA_2X, "fxaa": false,
		"schatten": 4096, "weichheit": RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM, "schattenweite": 110.0,
		"ssao": true, "ssao_guete": RenderingServer.ENV_SSAO_QUALITY_MEDIUM, "ssao_halb": true,
		"gras": 55.0, "pflanzen": 1.0, "ungenau": 1.0,
	},
	{
		"name": "Hoch", "msaa": Viewport.MSAA_4X, "fxaa": false,
		"schatten": 8192, "weichheit": RenderingServer.SHADOW_QUALITY_SOFT_HIGH, "schattenweite": 150.0,
		"ssao": true, "ssao_guete": RenderingServer.ENV_SSAO_QUALITY_HIGH, "ssao_halb": false,
		"gras": 75.0, "pflanzen": 1.3, "ungenau": 0.7,
	},
]


## Die Werte der gewählten Stufe.
static func werte() -> Dictionary:
	return STUFEN[Einstellungen.grafik]


static func anwenden(bild: Viewport) -> void:
	var stufe := werte()
	bild.msaa_3d = stufe.msaa
	# Auf alten Rechnern weicht Godot auf einen einfacheren Renderer aus. Der kennt FXAA nicht.
	if RenderingServer.get_current_rendering_method() != "gl_compatibility":
		bild.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if stufe.fxaa else Viewport.SCREEN_SPACE_AA_DISABLED
	bild.mesh_lod_threshold = stufe.ungenau
	RenderingServer.directional_shadow_atlas_set_size(stufe.schatten, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(stufe.weichheit)
	RenderingServer.environment_set_ssao_quality(stufe.ssao_guete, stufe.ssao_halb, 0.5, 2, 50.0, 300.0)
