@tool
extends TR_Case

## A 64-action map added as the first sibling under 128 other maps.

const Bench = preload( "bench.gd" )
const Responder = preload( "uid://cjpmfrvsqx7jo" )
const ResponderTree = preload( "uid://ddohfrk1tjl3q" )

## Settled host. The run inserts the large map at the front of its root.
var tree:ResponderTree

## Map the run links, then places at sibling index 0.
var _record:Responder

## Result of moving the new map to index 0. [constant OK] means the insert landed.
var _placed:Error = OK

static func _features() -> int:
	return Flags.NEEDS_TREE | Flags.NEEDS_WINDOW


func _title() -> String:
	return "Add large first"


func _description() -> String:
	return (
			"[b]A large map as the first sibling.[/b] "
			+ "Setup places 128 one-action maps under the root and settles. "
			+ "The run adds a 64-action map, moves it to the front of that list, and waits for the patch."
			+ "[br][br]"
			+ "[b]Why this case.[/b] "
			+ "The name search visits the last child first. "
			+ "With the new map at the front of the list, each of its names walks the other 128 branches before that map is found."
			+ "[br][br]"
			+ "[b]Locked.[/b] The new map is the first child. Its first name is on the effective table."
	)


func _setup() -> int:
	tree = ResponderTree.new()
	for index:int in Bench.TREE_LARGE:
		var record:Responder = Responder.new()
		record.input_map = Bench.make_map( "%s%d_" % [Bench.HOST_PREFIX, index], 1 )
		record.parent = tree.root
		tree.root.children.append( record )
		record._tree = tree
	_record = Responder.new()
	_record.input_map = Bench.make_map( Bench.FIRST_PREFIX, Bench.MAP_LARGE )
	await tree.until_rebuilt()
	return OK


func _run_test() -> int:
	tree.root.add_responder( _record )
	# add_responder appends. The search visits the last child first, so the new map has to sit at index 0 before the patch runs.
	var kids:Array[Responder] = tree.root.children
	kids.remove_at( kids.size() - 1 )
	_placed = kids.insert( 0, _record ) as Error
	await tree.until_rebuilt()
	return OK


func _cleanup() -> int:
	if tree != null and _record != null:
		session.TEST_EQ( OK, _placed, "placed" )
		session.TEST_TRUE( tree.root.children[0] == _record, "first sibling" )
		session.TEST_TRUE(
				tree.effective_map.actions.has( Bench.first_name( Bench.FIRST_PREFIX ) ),
				"large name" )
	if tree != null and ( tree._rebuild_scheduled or tree._rebuilding ):
		await tree.until_rebuilt()
	Bench.release( tree )
	tree = null
	Bench.erase_owned( Bench.HOST_PREFIX )
	Bench.erase_owned( Bench.FIRST_PREFIX )
	return session.runcode
