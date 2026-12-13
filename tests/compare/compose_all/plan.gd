extends RefCounted

## The one layer name the compare cases add on top of the stock baseline.

const ACTION:StringName = &"li_compare_attack"


static func layer_map() -> CustomInputMap:
	var map:CustomInputMap = CustomInputMap.new()
	var event:InputEventKey = InputEventKey.new()
	event.keycode = KEY_A
	event.pressed = true
	var _row:InputAction = map.add_action( ACTION, 0.2, [event] )
	return map
