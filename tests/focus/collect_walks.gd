@tool
extends TR_Case

## One [code]_collect_walks[/code] over a wide flat tree with all four callbacks filled.

const Responder = preload( "uid://cjpmfrvsqx7jo" )
const ResponderTree = preload( "uid://ddohfrk1tjl3q" )

## Width of the flat tree. One collect walks every child for every filled slot.
const _WIDE:int = 64

## Slots the run collects. Built here so the run does not allocate the list.
const _SLOTS:Dictionary[StringName, bool] = {
	&"_input":false,
	&"_shortcut_input":false,
	&"_unhandled_key_input":false,
	&"_unhandled_input":false,
}

## Tree whose walks are still empty at the start of the run.
var tree:ResponderTree


func _title() -> String:
	return "Collect walks"


func _description() -> String:
	return (
			"[b][code]_collect_walks[/code].[/b] "
			+ "Setup links sixty-four responders under the root and fills all four callbacks on each. "
			+ "The walks stay empty, and the rebuild queue stays clear. "
			+ "The run calls [code]_collect_walks[/code] once, for all four slots."
			+ "[br][br]"
			+ "[b]Why this function.[/b] An insertion rebuilds a walk by collecting the whole tree into the existing array. "
			+ "The last child is visited first, then the record. "
			+ "An inactive record, or an empty slot, stays out of that walk."
			+ "[br][br]"
			+ "[b]Locked.[/b] Each of the four walks holds the sixty-four children. The root stays off them."
	)


func _setup() -> int:
	tree = ResponderTree.new()
	var quiet:Callable = func( _ev:InputEvent ) -> void:
		pass
	for _index:int in _WIDE:
		var record:Responder = Responder.new()
		# Callbacks are set before the record is linked, so the setter does not rebuild a walk.
		record._input = quiet
		record._shortcut_input = quiet
		record._unhandled_key_input = quiet
		record._unhandled_input = quiet
		record.parent = tree.root
		tree.root.children.append( record )
		record._tree = tree
	# The constructor queues a map rebuild. The run is the collect, so that queue stays empty.
	tree._rebuild_scheduled = false
	tree._full = false
	tree._patch_names.clear()
	return OK


func _run_test() -> int:
	tree._collect_walks( tree.root, _SLOTS )
	return OK


func _cleanup() -> int:
	if tree == null:
		return OK

	session.TEST_EQ( _WIDE, tree.input_walk.size(), "input walk" )
	session.TEST_EQ( _WIDE, tree.shortcut_input_walk.size(), "shortcut walk" )
	session.TEST_EQ( _WIDE, tree.unhandled_key_input_walk.size(), "key walk" )
	session.TEST_EQ( _WIDE, tree.unhandled_input_walk.size(), "unhandled walk" )
	var root:Responder = tree.root
	if root != null:
		for child:Responder in root.children:
			child.parent = null
			child._tree = null
		root.children.clear()
		root._tree = null
	tree = null
	return session.runcode
