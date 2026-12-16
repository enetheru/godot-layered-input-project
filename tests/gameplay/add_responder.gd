@tool
extends TR_Strategy

## Add one map-sized responder onto a settled root.

const Bench = preload( "bench.gd" )


class Add extends TR_Case:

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
				"The run adds one responder whose map holds %d actions, then waits for that patch. " % count
				+ "The responder contributes that map only, so the walks stay as the root left them."
		)


	func _setup() -> int:
		tree = ResponderTree.new()
		_record = Responder.new()
		_record.input_map = Bench.make_map( Bench.ADD_PREFIX, Bench.map_count( _size ) )
		await tree.until_rebuilt()
		return OK


	func _run_test() -> int:
		tree.root.add_responder( _record )
		await tree.until_rebuilt()
		return OK


	func _cleanup() -> int:
		if tree != null and _record != null:
			session.TEST_TRUE( _record.parent == tree.root, "linked" )
			session.TEST_TRUE(
					tree.effective_map.actions.has( Bench.first_name( Bench.ADD_PREFIX ) ),
					"map name" )
		await _settle()
		Bench.release( tree )
		tree = null
		Bench.erase_owned( Bench.ADD_PREFIX )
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
	return "Add responder"


func _description() -> String:
	return (
			"[b]Add one layer to a live tree.[/b] "
			+ "Setup settles the root on the stock map and holds the new responder off to the side. "
			+ "The run links that responder and waits until the queued patch has written."
			+ "[br][br]"
			+ "[b]Why these sizes.[/b] "
			+ "Small is a prompt, four actions. Med is a mode, sixteen. Large is a dense screen, sixty-four. "
			+ "The patch owns every name on the new map, so the write grows with the map. "
			+ "The responder contributes that map only, so this curve is the patch."
			+ "[br][br]"
			+ "[b]Locked.[/b] The responder is a child of the root, and its first name is on the effective table."
	)


func _children() -> Array[Dictionary]:
	return [
		{ &"name": "Small", &"case": Add.new( Bench.Size.SMALL ) },
		{ &"name": "Med", &"case": Add.new( Bench.Size.MED ) },
		{ &"name": "Large", &"case": Add.new( Bench.Size.LARGE ) },
	]
