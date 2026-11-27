extends Label

signal showing

func _ready():
# warning-ignore:return_value_discarded
	connect("showing", self, "_showing")
	emit_signal("showing")

func _notification(what):
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		update_ui()

func update_ui():
	var pickup_notes = Data.saved_notes.size()
	var pickup_insights = Data.saved_insights.size()
	var notes_total = Data.NOTES_TOTAL_GOOD if Data.is_good_ending else Data.NOTES_TOTAL
	
	text = tr('notes') + ': ' + str(pickup_notes) + '/' + str(notes_total) + '\n'\
		+ tr('insights') + ': ' + str(pickup_insights) + '/' + str(Data.INSIGHTS_TOTAL)

func _showing():
	update_ui()
	if !$anim.is_playing():
		$anim.play('start')

# warning-ignore:unused_argument
func _on_anim_animation_finished(anim_name):
	pass
