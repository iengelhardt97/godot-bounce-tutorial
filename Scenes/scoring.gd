extends Label
var score = 0

func _on_mob_squashed(value : int) -> void:
	if value == null:
		value = 1
	score += value
	text = "SCORE: %s" % score
