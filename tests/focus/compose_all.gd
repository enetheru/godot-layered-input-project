@tool
extends TR_Case

## One call to [code]_compose_all[/code] fills an empty table from the stock root and one layer.

const Responder = preload( "uid://cjpmfrvsqx7jo" )
const ResponderTree = preload( "uid://ddohfrk1tjl3q" )

## Tree whose queued rebuild was cleared so the run can compose it.
var tree:ResponderTree

## Layer row. Cleanup drops its event-cache entry.
var _layer_row:InputAction

## Filled by the run. Empty until [code]_compose_all[/code] returns.
var _dirty:Dictionary[StringName, bool] = {}


func _title() -> String:
	return "Compose all"


func _description() -> String:
	return (
			"[b]Cold [code]_compose_all[/code].[/b] "
			+ "Setup links the stock root map and one layer row, leaves the effective table empty, and clears the rebuild queue. "
			+ "The run calls [code]_compose_all[/code] once."
			+ "[br][br]"
			+ "[b]Why this function.[/b] A full rebuild spends its time in this walk. "
			+ "The call collects every contributing map, resolves each name onto the empty table, and fills names the layers left empty from the engine baseline."
			+ "[br][br]"
			+ "[b]Locked.[/b] The table is longer than the one layer row. "
			+ "The dirty set is longer than one name, and [code]li_focus_layer[/code] is on the table."
	)


func _setup() -> int:
	tree = ResponderTree.new()
	var event:InputEventKey = InputEventKey.new()
	event.keycode = KEY_K
	event.pressed = true
	var evs:Array[InputEvent] = []
	evs.append( event )
	var layer:CustomInputMap = CustomInputMap.new()
	_layer_row = layer.add_action( &"li_focus_layer", InputAction.DEFAULT_DEADZONE, evs )
	# add_responder would queue a patch. The run is the compose, so the child is linked by hand.
	var child:Responder = Responder.new()
	child.input_map = layer
	child.parent = tree.root
	tree.root.children.append( child )
	child._tree = tree
	tree.effective_map = CustomInputMap.new()
	_clear_queue()
	return OK


func _run_test() -> int:
	tree._compose_all( _dirty )
	return OK


func _cleanup() -> int:
	if tree != null and tree.effective_map != null:
		var table:CustomInputMap = tree.effective_map
		session.TEST_TRUE( table.actions.size() > 1, "composed table" )
		session.TEST_TRUE( _dirty.size() > 1, "cold rows" )
		session.TEST_TRUE( table.actions.has( &"li_focus_layer" ), "layer name" )
	if _layer_row != null:
		@warning_ignore( "return_value_discarded" )
		CustomInputMap._dup_events.erase( _layer_row.get_instance_id() )
	_layer_row = null
	_release_tree()
	return session.runcode


## The constructor queues a rebuild. An idle flush of that queue would compose before the run.
func _clear_queue() -> void:
	tree._rebuild_scheduled = false
	tree._full = false
	tree._patch_names.clear()


## Parent and tree pointers form a cycle. Dropping the tree variable leaves the cycle alive.
func _release_tree() -> void:
	if tree == null:
		return

	var root:Responder = tree.root
	if root != null:
		for child:Responder in root.children:
			child.parent = null
			child._tree = null
		root.children.clear()
		root._tree = null
	tree = null
