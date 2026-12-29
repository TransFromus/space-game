extends ProgressBar
## Eine Leiste mit Strichen bei jedem Viertel. So sieht man auf einen Blick, wie viel noch da ist.


func _ready() -> void:
	resized.connect(queue_redraw)


func _draw() -> void:
	for viertel in range(1, 4):
		var x := roundf(size.x * viertel / 4.0)
		draw_rect(Rect2(x - 1.0, 2.0, 2.0, size.y - 4.0), Farben.TINTE_TIEF)
