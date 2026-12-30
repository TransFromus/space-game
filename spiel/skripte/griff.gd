class_name Griff
extends StaticBody3D
## Was man ansieht, um eine Tür, einen Sitz oder ein Bett im Schiff zu benutzen. Was dann passiert, wissen die selbst
## (schleuse.gd, schiebetuer.gd, sitzplatz.gd). Bei einer Tür ist es das Blatt, solange sie zu ist, und immer der Rahmen,
## denn ein offenes Blatt steckt in der Wand.

var hinweis: Callable
var aktion: Callable


## Macht aus Kästen einen Griff, den nur der Blick trifft. Laufen kann man hindurch.
static func aus_kaesten(kaesten: Array[AABB], hinweis_: Callable, aktion_: Callable) -> Griff:
	var neu := Griff.new()
	neu.collision_layer = Innenraum.NUR_BLICK
	neu.collision_mask = 0
	neu.hinweis = hinweis_
	neu.aktion = aktion_
	for kasten in kaesten:
		var form := CollisionShape3D.new()
		form.shape = BoxShape3D.new()
		(form.shape as BoxShape3D).size = kasten.size
		form.position = kasten.get_center()
		neu.add_child(form)
	return neu


func hinweis_text(_figur: Node3D) -> String:
	return hinweis.call()


func benutzen(_figur: Node3D) -> void:
	aktion.call()
