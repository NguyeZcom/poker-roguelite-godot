class_name PRSlashTrail
extends Node2D
## Crescent slash arc drawn in code (no texture asset needed).
## Collaborator can swap this for Effekseer .efkefc / flipbook later;
## keep the spawn(at, color, scale) contract in PRFxSpawner.
var arc_color := Color(1.0, 0.95, 0.75, 0.95)
var arc_radius := 150.0
var arc_width := 26.0
func _draw() -> void:
	var points := PackedVector2Array()
	for i in range(25):
		var t := float(i) / 24.0
		var angle := lerpf(-2.25, -0.35, t)
		points.append(Vector2(cos(angle), sin(angle)) * arc_radius)
	draw_polyline(points, arc_color, arc_width, true)
	draw_polyline(points, Color(1, 1, 1, arc_color.a), arc_width * 0.38, true)
