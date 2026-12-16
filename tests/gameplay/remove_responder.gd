@tool
extends TR_Strategy

## Remove one map-sized responder from a settled tree.

const Bench = preload( "bench.gd" )


class Remove extends TR_Case:

	const Bench = preload( "bench.gd" )
	const Responder = preload( "uid://cjpmfrvsqx7jo" )
	const ResponderTree = preload( "uid://ddohfrk1tjl3q" )

	var _size:Bench.Size
	var tree:ResponderTree
	var _record:Responder

	static func _features() -> int:
		return Flags.NEEDS_TREE | Flags.NEEDS_WINDOW


	func _init( size:Bench.Size ) -> void:
		_size = size


	func _title() -> String:
		match _size:
			Bench.Size.SMALL: return "Small"
			Bench.Size.MED: return "Med"
			Bench.Size.LARGE: return "Large"
		return "ERROR"


	func _description() -> String:
		var count:int = Bench.map_count( _size )
		return (
				"The run detaches one responder whose map holds %d actions, then waits for that patch. " % count
				+ "The responder contributes that map only, so the walks stay as the link left them."
		)


	func _setup() -> int:
		tree = ResponderTree.new()
		_record = Responder.new()
		_record.input_map = Bench.make_map( Bench.REMOVE_PREFIX, Bench.map_count( _size ) )
		tree.root.add_responder( _record )
		await tree.until_rebuilt()
		return OK


	func _run_test() -> int:
		tree.root.remove_responder( _record )
		await tree.until_rebuilt()
		return OK


	func _cleanup() -> int:
		if _record != null:
			session.TEST_TRUE( _record.parent == null, "detached" )
		if tree != null and tree.effective_map != null:
			session.TEST_TRUE(
					not tree.effective_map.actions.has( Bench.first_name( Bench.REMOVE_PREFIX ) ),
					"name left the table" )
		await _settle()
		Bench.release( tree )
		tree = null
		Bench.erase_owned( Bench.REMOVE_PREFIX )
		return session.runcode


	func _settle() -> void:
		if tree != null and ( tree._rebuild_scheduled or tree._rebuilding ):
			await tree.until_rebuilt()


#     ███████ ████████ ██████   █████  ████████ ███████  ██████ ██    ██       #
#     ██         ██    ██   ██ ██   ██    ██    ██      ██       ██  ██        #
#     ███████    ██    ██████  ███████    ██    █████   ██   ███  ████         #
#          ██    ██    ██   ██ ██   ██    ██    ██      ██    ██   ██          #
#     ███████    ██    ██   ██ ██   ██    ██    ███████  ██████    ██          #
func                        ________STRATEGY_________              ()->void:pass

func _title() -> String:
	return "Remove responder"


func _description() -> String:
	return (
			"[b]Remove one layer from a live tree.[/b] "
			+ "Setup links the responder and waits for that first patch. "
			+ "The run detaches it and waits until the names it owned have left the table."
			+ "[br][br]"
			+ "[b]Why these sizes.[/b] "
			+ "Small is four actions, med is sixteen, large is sixty-four. "
			+ "The patch is the names that layer contributed. "
			+ "The responder contributes that map only, so this curve is the map leaving, beside the add curve."
			+ "[br][br]"
			+ "[b]Locked.[/b] The responder stands free of a parent. The effective table has returned to the stock names."
	)


func _children() -> Array[Dictionary]:
	return [
		{ &"name": "Small", &"case": Remove.new( Bench.Size.SMALL ) },
		{ &"name": "Med", &"case": Remove.new( Bench.Size.MED ) },
		{ &"name": "Large", &"case": Remove.new( Bench.Size.LARGE ) },
	]
