extends RefCounted

static func draw(canvas: Control, target: Rect2, bounds: Rect2) -> void:
	if not target.has_area():
		return
	var pulse := .5 + .5 * sin(float(Time.get_ticks_msec()) * .007)
	var edge := Color(1.0, .79, .43, .60 + pulse * .32)
	canvas.draw_rect(target.grow(3 + pulse * 2), edge, false, 2)
	var center := target.get_center()
	var side := Vector2.RIGHT if center.x < bounds.get_center().x else Vector2.LEFT
	var extent := target.size.x * .5
	if target.size.x > bounds.size.x * .42:
		side = Vector2.DOWN if center.y < bounds.get_center().y else Vector2.UP
		extent = target.size.y * .5
	var tip := center + side * (extent + 7 + pulse * 6)
	var tail := tip + side * 21
	var perpendicular := side.orthogonal() * 8
	canvas.draw_colored_polygon(PackedVector2Array([tip, tail + perpendicular, tail - perpendicular]), edge)

