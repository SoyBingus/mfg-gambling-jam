extends CanvasLayer

var rect: ColorRect
var fading = false

func _ready() -> void:
	layer = 100  # draws above everything
	rect = ColorRect.new()
	rect.color = Color.BLACK
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.modulate.a = 0.0
	add_child(rect)

func changeScene(path: String) -> void:
	if fading:
		return  # stops repeat calls 
	fading = true
	rect.mouse_filter = Control.MOUSE_FILTER_STOP  # blocks clicks mid-fade

	var tween = create_tween()
	tween.tween_property(rect, "modulate:a", 1.0, 0.3)
	await tween.finished

	get_tree().change_scene_to_file(path)
	await get_tree().process_frame  # let the new scene load

	var tween2 = create_tween()
	tween2.tween_property(rect, "modulate:a", 0.0, 0.3)
	await tween2.finished

	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fading = false
