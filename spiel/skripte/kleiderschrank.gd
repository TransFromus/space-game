extends StaticBody3D
## Der Kleiderschrank im Raumschiff. Man kann ihn auf- und zumachen. Später sucht man sich hier Kleidung aus,
## bis dahin hängt nur der Raumanzug darin.

const OEFFNUNG := 1.9

var offen: bool = false


func hinweis_text(_figur: Node3D) -> String:
	return "{benutzen}: Kleiderschrank %s" % ("zumachen" if offen else "aufmachen")


func benutzen(_figur: Node3D) -> void:
	offen = not offen
	Klang.spielen("tuer", 1.1 if offen else 0.9)
	var ablauf := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	ablauf.tween_property($TuerLinks, "rotation:y", OEFFNUNG if offen else 0.0, 0.6)
	ablauf.tween_property($TuerRechts, "rotation:y", -OEFFNUNG if offen else 0.0, 0.6)
