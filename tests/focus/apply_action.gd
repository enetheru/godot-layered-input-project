@tool
extends TR_Case

## [code]apply_action[/code] once per fresh name, at the width of the stock table.

const _PREFIX:String = "li_focus_apply_"

## Table of names the engine does not have yet.
var _map:CustomInputMap

## Names the run writes, and cleanup erases.
var _names:Array[StringName] = []


func _title() -> String:
	return "Apply action"


func _description() -> String:
	return (
			"[b]Cold [code]apply_action[/code].[/b] "
			+ "Setup builds one fresh name per stock row, each with one key, and erases any leftover engine entry for those names. "
			+ "The run calls [code]apply_action[/code] once per name."
			+ "[br][br]"
			+ "[b]Why this function.[/b] A dirty publish and a map restore both end here. "
			+ "A name the engine already matches returns before the write. "
			+ "A missing name is added with its deadzone and its events."
			+ "[br][br]"
			+ "[b]Locked.[/b] Every prepared name is on the engine, and the first name has one event."
	)


func _setup() -> int:
	var count:int = CustomInputMap.engine_baseline().actions.size()
	if count <= 1:
		session.TEST_TRUE( false, "stock table" )
		return ERR_UNCONFIGURED

	var built:Dictionary[StringName, InputAction] = _make_rows( count )
	_map = CustomInputMap.new()
	_map.actions = built
	for action_name:StringName in built:
		_names.append( action_name )
	_drop_engine_names()
	return OK


func _run_test() -> int:
	for action_name:StringName in _names:
		_map.apply_action( action_name )
	return OK


func _cleanup() -> int:
	var present:int = 0
	for action_name:StringName in _names:
		if InputMap.has_action( action_name ):
			present += 1
	session.TEST_EQ( _names.size(), present, "engine rows" )
	if not _names.is_empty():
		session.TEST_EQ( 1, InputMap.action_get_events( _names[0] ).size(), "engine event" )
	_drop_engine_names()
	_names.clear()
	_map = null
	return session.runcode


## These names belong to the case. Erase uses the engine directly so cleanup does not call [code]apply_action[/code].
func _drop_engine_names() -> void:
	for action_name:StringName in _names:
		if InputMap.has_action( action_name ):
			InputMap.erase_action( action_name )


func _make_rows( count:int ) -> Dictionary[StringName, InputAction]:
	var rows:Dictionary[StringName, InputAction] = {}
	for index:int in count:
		var event:InputEventKey = InputEventKey.new()
		event.keycode = KEY_A
		event.pressed = true
		var evs:Array[InputEvent] = []
		evs.append( event )
		var action_name:StringName = StringName( "%s%d" % [_PREFIX, index] )
		# false: a composed row does not notify the resource system during construction.
		rows[action_name] = InputAction.new( InputAction.DEFAULT_DEADZONE, evs, false )
	return rows
