@tool
extends TR_Case

## One listener added under a tree of 128 listeners.

const Bench = preload( "bench.gd" )
const Responder = preload( "uid://cjpmfrvsqx7jo" )
const ResponderTree = preload( "uid://ddohfrk1tjl3q" )

## Settled host. The run adds one listener under its root.
var tree:ResponderTree

## Listener the run links.
var _record:Responder

static func _features() -> int:
		return Flags.NEEDS_TREE | Flags.NEEDS_WINDOW


func _title() -> String:
	return "Add under large"


func _description() -> String:
	return (
			"[b]One listener under a large tree.[/b] "
			+ "Setup places 128 listeners under the root and settles. "
			+ "The run adds one more listener and waits."
			+ "[br][br]"
			+ "[b]Why this case.[/b] "
			+ "The new listener fills the unhandled slot, so that walk is collected again from the root. "
			+ "The host width is what the collect walks."
			+ "[br][br]"
			+ "[b]Locked.[/b] The unhandled walk holds 129 records, and the new listener is the front."
	)


func _setup() -> int:
	tree = ResponderTree.new()
	var quiet:Callable = func( _ev:InputEvent ) -> void:
		pass
	for _index:int in Bench.TREE_LARGE:
		var record:Responder = Responder.new()
		# The callback is set before the record is linked, so the setter leaves the walks for the run.
		record._unhandled_input = quiet
		record.parent = tree.root
		tree.root.children.append( record )
		record._tree = tree
	_record = Responder.new()
	_record._unhandled_input = quiet
	await tree.until_rebuilt()
	return OK


func _run_test() -> int:
	tree.root.add_responder( _record )
	await tree.until_rebuilt()
	return OK


func _cleanup() -> int:
	if tree != null and _record != null:
		session.TEST_EQ( Bench.TREE_LARGE + 1, tree.unhandled_input_walk.size(), "wide walk" )
		session.TEST_TRUE( tree.unhandled_input_walk[0] == _record, "front" )
	if tree != null and ( tree._rebuild_scheduled or tree._rebuilding ):
		await tree.until_rebuilt()
	Bench.release( tree )
	tree = null
	return session.runcode
