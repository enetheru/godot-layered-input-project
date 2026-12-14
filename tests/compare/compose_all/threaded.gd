@tool
extends TR_Case

## The names _compose_all would project, on another thread.

const Plan = preload( "plan.gd" )

var _baseline:CustomInputMap
var _layer:CustomInputMap
var _table:CustomInputMap
var _thread:Thread
var _joined:bool = false
var _name_error:Error = OK

signal _compose_finished


func _title() -> String:
	return "Threaded"


func _description() -> String:
	return (
			"The run projects the names of one [code]_compose_all[/code] on a [code]Thread[/code] named [code]compose_all[/code]. "
			+ "The thread defers [code]_compose_finished[/code] onto the main thread. "
			+ "Nothing writes the engine."
	)


static func _features() -> int:
	return Flags.NEEDS_WINDOW


func _setup() -> int:
	_baseline = CustomInputMap.engine_baseline()
	return OK


func _run_test() -> int:
	_layer = Plan.layer_map()
	_table = CustomInputMap.new()
	_thread = Thread.new()
	var started:Error = _thread.start( _compose_all )
	session.TEST_EQ( OK, started, "thread started" )
	if started != OK:
		return session.runcode

	await _compose_finished
	_join_thread()
	session.TEST_EQ( OK, _name_error, "thread named" )

	_expect( _table )
	return session.runcode


func _cleanup() -> int:
	_join_thread()
	return OK


func _compose_all() -> void:
	var named:Error = OS.set_thread_name( "compose_all" )
	if named != OK:
		_name_error = named
	var dirty:Dictionary[StringName, bool] = {}
	var claimed:Dictionary[StringName, bool] = {}
	for action_name:StringName in _layer.actions:
		if claimed.has( action_name ):
			continue
		claimed[action_name] = true
		if _table.project_action( action_name, _layer.actions[action_name], false, true ):
			dirty[action_name] = true
	for action_name:StringName in _baseline.actions:
		if claimed.has( action_name ):
			continue
		claimed[action_name] = true
		if _table.project_action( action_name, _baseline.actions[action_name], true, true ):
			dirty[action_name] = true
	if _table.actions.size() == claimed.size():
		_compose_finished.emit.call_deferred()
		return
	var present:Array[StringName] = _table.actions.keys()
	for action_name:StringName in present:
		if claimed.has( action_name ):
			continue
		@warning_ignore("return_value_discarded")
		_table.actions.erase( action_name )
		dirty[action_name] = true
	_compose_finished.emit.call_deferred()


func _join_thread() -> void:
	if _thread == null or _joined:
		return
	if _thread.is_started():
		_thread.wait_to_finish()
	_joined = true


func _expect( table:CustomInputMap ) -> void:
	var stock:Array[StringName] = _baseline.actions.keys()
	session.TEST_TRUE( stock.size() > 1, "stock table" )
	if stock.size() <= 1:
		return
	session.TEST_TRUE( table.actions.has( stock[0] ), "stock name stays" )
	session.TEST_EQ( KEY_A, _keycode_of( table, Plan.ACTION ), "layer key" )
	session.TEST_EQ( stock.size() + 1, table.actions.size(), "stock plus the layer" )


func _keycode_of( table:CustomInputMap, action:StringName ) -> Key:
	var row:InputAction = table.actions.get( action )
	var events:Array[InputEvent] = row.events if row != null else []
	if events.is_empty():
		return KEY_NONE
	var first:InputEvent = events[0]
	if first is InputEventKey:
		var key:InputEventKey = first
		return key.keycode
	return KEY_NONE
