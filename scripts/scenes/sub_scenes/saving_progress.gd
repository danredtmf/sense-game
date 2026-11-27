extends Control

# warning-ignore:unused_signal
signal showing

func _ready():
# warning-ignore:return_value_discarded
	connect("showing", self, "_showing")
	update_ui()

func _notification(what):
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		update_ui()

func update_ui():
	$text.text = tr('saving') + '...'

func _showing():
	if !$anim.is_playing():
		$anim.play("show")
