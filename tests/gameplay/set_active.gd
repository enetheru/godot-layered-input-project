@tool
extends TR_Strategy

## Turn off a listening layer that also contributes a map.

const Bench = preload( "bench.gd" )


class Hide extends TR_Case:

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
				"The run sets the layer inactive. Its map holds %d actions, and it listens for unhandled input. " % count
				+ "The run then waits for the patch."
		)


	func _setup() -> int:
		tree = ResponderTree.new()
		_record = Responder.new()
		_record.input_map = Bench.make_map( Bench.ACTIVE_PREFIX, Bench.map_count( _size ) )
		_record._unhandled_input = func( _ev:InputEvent ) -> void:
			pass
		tree.root.add_responder( _record )
		await tree.until_rebuilt()
		return OK


	func _run_test() -> int:
		_record.active = false
		await tree.until_rebuilt()
		return OK


	func _cleanup() -> int:
		if tree != null and _record != null:
			session.TEST_TRUE( tree.unhandled_input_walk.find( _record ) < 0, "left the walk" )
			session.TEST_TRUE(
					not tree.effective_map.actions.has( Bench.first_name( Bench.ACTIVE_PREFIX ) ),
					"map left the table" )
		await _settle()
		Bench.release( tree )
		tree = null
		Bench.erase_owned( Bench.ACTIVE_PREFIX )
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
	return "Set active"


func _description() -> String:
	return (
			"[b]Close a layer that is live.[/b] "
			+ "Setup links one responder that listens and contributes a map, then waits for the open. "
			+ "The run sets [code]active[/code] false and waits for the patch."
			+ "[br][br]"
			+ "[b]Why these sizes.[/b] "
			+ "Small is four actions, med is sixteen, large is sixty-four. "
			+ "Turning the layer off drops it from the walk and patches every name that map owned. "
			+ "Pause, inventory, and a modal dialog all pay this on the frame they close."
			+ "[br][br]"
			+ "[b]Locked.[/b] The responder is out of the unhandled walk. Its first name has left the effective table."
	)


func _children() -> Array[Dictionary]:
	return [
		{ &"name": "Small", &"case": Hide.new( Bench.Size.SMALL ) },
		{ &"name": "Med", &"case": Hide.new( Bench.Size.MED ) },
		{ &"name": "Large", &"case": Hide.new( Bench.Size.LARGE ) },
	]
