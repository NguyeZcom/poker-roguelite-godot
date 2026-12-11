class_name PRUiPop
extends RefCounted
## Shared button juice: hover lift, press squash. Sound hooks live in main.
static func attach(button: Button) -> void:
	button.mouse_entered.connect(func() -> void: PRCardJuice.pop(button, 1.045, 0.14))
	button.button_down.connect(func() -> void: PRCardJuice.pop(button, 0.94, 0.10))
