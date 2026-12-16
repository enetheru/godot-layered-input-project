@tool
extends TR_Case

## One [code]_write_dirty[/code] publishes a stock-sized set of fresh names.

const ResponderTree = preload( "uid://ddohfrk1tjl3q" )
const _PREFIX:String = "li_focus_dirty_"

## Tree held so the run can call the method. Its rebuild queue stays clear.
var tree:ResponderTree

## Names the publish writes, and cleanup erases.
var _names:Array[StringName] = []

## Every prepared name, marked dirty before the run.
var _dirty:Dictionary[StringName, bool] = {}


func _title() -> String:
	return "Write dirty"


func _description() -> String:
	return (
			"[b][code]_write_dirty[/code].[/b] "
			+ "Setup installs a stock-sized table of fresh names on the tree and marks every name dirty. "
			+ "The rebuild queue stays clear. The run calls [code]_write_dirty[/code] once."
			+ "[br][br]"
			+ "[b]Why this function.[/b] Compose records which names changed, and this call is the publish. "
			+ "A name still on the table is written to the engine. "
			+ "A name that left the table is erased from the engine."
			+ "[br][br]"
			+ "[b]Locked.[/b] Every prepared name is on the engine, and the first name has one event."
	)


func _setup() -> int:
	var count:int = CustomInputMap.engine_baseline().actions.size()
	if count <= 1:
		session.TEST_TRUE( false, "stock table" )
		return ERR_UNCONFIGURED

	var built:Dictionary[StringName, InputAction] = _make_rows( count )
	var table:CustomInputMap = CustomInputMap.new()
	table.actions = built
	tree = ResponderTree.new()
	tree.effective_map = table
	for action_name:StringName in built:
		_names.append( action_name )
		_dirty[action_name] = true
	# The constructor queues a rebuild. The run is the publish, so that queue stays empty.
	tree._rebuild_scheduled = false
	tree._full = false
	tree._patch_names.clear()
	_drop_engine_names()
	return OK


func _run_test() -> int:
	tree._write_dirty( _dirty )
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
	_dirty.clear()
	if tree != null and tree.root != null:
		tree.root._tree = null
	tree = null
	return session.runcode


## These names belong to the case. Erase uses the engine directly so cleanup does not call [code]_write_dirty[/code].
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
