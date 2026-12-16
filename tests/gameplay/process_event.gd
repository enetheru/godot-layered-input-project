@tool
extends TR_Strategy

## Dispatch one event into a listening tree. The front listener handles it.

const Bench = preload( "bench.gd" )


class Process extends TR_Case:

	const Bench = preload( "bench.gd" )
	const Responder = preload( "uid://cjpmfrvsqx7jo" )
	const ResponderTree = preload( "uid://ddohfrk1tjl3q" )

	var _size:Bench.Size
	var tree:ResponderTree
	var _host:SubViewport
	var _event:InputEventKey
	var _hits:Array[int] = [0]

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
		var count:int = Bench.tree_count( _size )
		return (
				"The run dispatches one key into a tree of %d listeners. " % count
				+ "The front listener marks the viewport handled, and the pass stops."
		)


	func _setup() -> int:
		if session.scene_tree == null:
			session.TEST_TRUE( false, "no SceneTree" )
			return ERR_UNCONFIGURED

		_host = Bench.make_host( session.scene_tree )
		_event = Bench.key_event( KEY_SPACE )
		tree = ResponderTree.new()
		var width:int = Bench.tree_count( _size )
		var host:SubViewport = _host
		var hits:Array[int] = _hits
		for index:int in width:
			var record:Responder = Responder.new()
			if index == width - 1:
				record._unhandled_input = func( _ev:InputEvent ) -> void:
					hits[0] += 1
					host.set_input_as_handled()
			else:
				record._unhandled_input = func( _ev:InputEvent ) -> void:
					hits[0] += 1
			tree.root.add_responder( record )
		await tree.until_rebuilt()
		return OK


	func _run_test() -> int:
		tree.dispatch(&"_unhandled_input", _host, _event )
		return OK


	func _cleanup() -> int:
		session.TEST_EQ( 1, _hits[0], "front handled" )
		if is_instance_valid( _host ):
			_host.free()
		_host = null
		await _settle()
		Bench.release( tree )
		tree = null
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
	return "Process event"


func _description() -> String:
	return (
			"[b]One key, handled at the front.[/b] "
			+ "Setup builds a flat row of listeners under the root and settles the walks. "
			+ "The last child is the front of the walk. Its callable marks the viewport handled. "
			+ "The run dispatches one key."
			+ "[br][br]"
			+ "[b]Why these sizes.[/b] "
			+ "Small is eight listeners, med is thirty-two, large is one hundred twenty-eight. "
			+ "The pass copies the whole walk, then calls from the front and stops when the viewport is handled. "
			+ "A menu eating the key still pays for the copy of every listener behind it."
			+ "[br][br]"
			+ "[b]Locked.[/b] The front listener ran once."
	)


static func _features() -> int:
	return TR_Case.Flags.NEEDS_TREE


func _children() -> Array[Dictionary]:
	return [
		{ &"name": "Small", &"case": Process.new( Bench.Size.SMALL ) },
		{ &"name": "Med", &"case": Process.new( Bench.Size.MED ) },
		{ &"name": "Large", &"case": Process.new( Bench.Size.LARGE ) },
	]
