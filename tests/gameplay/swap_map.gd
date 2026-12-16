@tool
extends TR_Strategy

## Replace the root map with another map of the same width.

const Bench = preload( "bench.gd" )


class Swap extends TR_Case:

	const Bench = preload( "bench.gd" )
	const ResponderTree = preload( "uid://ddohfrk1tjl3q" )

	var _size:Bench.Size
	var tree:ResponderTree
	var _next:CustomInputMap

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
				"The run replaces the root map with another map of %d actions, then waits for that patch. " % count
				+ "The names match. The new map binds them to [code]B[/code]."
		)


	func _setup() -> int:
		var count:int = Bench.map_count( _size )
		var first:CustomInputMap = Bench.make_map( Bench.SWAP_PREFIX, count, KEY_A )
		_next = Bench.make_map( Bench.SWAP_PREFIX, count, KEY_B )
		tree = ResponderTree.new( first )
		await tree.until_rebuilt()
		return OK


	func _run_test() -> int:
		tree.root.input_map = _next
		await tree.until_rebuilt()
		return OK


	func _cleanup() -> int:
		if tree != null and tree.effective_map != null:
			session.TEST_EQ(
					KEY_B,
					Bench.keycode_of( tree.effective_map, Bench.first_name( Bench.SWAP_PREFIX ) ),
					"swapped key" )
		await _settle()
		Bench.release( tree )
		tree = null
		Bench.erase_owned( Bench.SWAP_PREFIX )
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
	return "Swap map"


func _description() -> String:
	return (
			"[b]Replace the control scheme on the root.[/b] "
			+ "Setup settles the root on a map bound to [code]A[/code]. "
			+ "The run assigns a second map with the same names bound to [code]B[/code], and waits for the patch."
			+ "[br][br]"
			+ "[b]Why these sizes.[/b] "
			+ "Small is four actions, med is sixteen, large is sixty-four. "
			+ "The setter patches every name either map owns. "
			+ "On foot against a vehicle, or a menu scheme against play, is this replacement."
			+ "[br][br]"
			+ "[b]Locked.[/b] The first name on the effective table is [code]B[/code]."
	)


func _children() -> Array[Dictionary]:
	return [
		{ &"name": "Small", &"case": Swap.new( Bench.Size.SMALL ) },
		{ &"name": "Med", &"case": Swap.new( Bench.Size.MED ) },
		{ &"name": "Large", &"case": Swap.new( Bench.Size.LARGE ) },
	]
