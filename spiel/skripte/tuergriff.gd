class_name Tuergriff
extends StaticBody3D
## Was man ansieht, um eine Tür im Schiff zu benutzen. Das ist ihr Blatt, solange sie zu ist, und immer ihr Rahmen,
## denn ein offenes Blatt steckt in der Wand. Was dann passiert, weiß die Tür selbst (schleuse.gd, schiebetuer.gd).

var hinweis: Callable
var aktion: Callable


## Macht aus Kästen im Raum der Tür einen Rahmen, den nur der Blick trifft. Laufen kann man hindurch.
static func rahmen(kaesten: Array[AABB], hinweis_: Callable, aktion_: Callable) -> Tuergriff:
	var neu := Tuergriff.new()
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
