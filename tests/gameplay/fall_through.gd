@tool
extends TR_Strategy

## Dispatch one event that every listener sees.

const Bench = preload( "bench.gd" )


class Fall extends TR_Case:

	const Bench = preload( "bench.gd" )
	const Responder = preload( "uid://cjpmfrvsqx7jo" )
	const ResponderTree = preload( "uid://ddohfrk1tjl3q" )

	var _size:Bench.Size
	var tree:ResponderTree
	var _host:SubViewport
	var _event:InputEventKey
	var _hits:Array[int] = [0]
	var _width:int = 0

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
				+ "Every listener counts the key. The viewport stays open for the rest of the walk."
		)


	func _setup() -> int:
		if session.scene_tree == null:
			session.TEST_TRUE( false, "no SceneTree" )
			return ERR_UNCONFIGURED

		_host = Bench.make_host( session.scene_tree )
		_event = Bench.key_event( KEY_SPACE )
		tree = ResponderTree.new()
		_width = Bench.tree_count( _size )
		var hits:Array[int] = _hits
		for _index:int in _width:
			var record:Responder = Responder.new()
			record._unhandled_input = func( _ev:InputEvent ) -> void:
				hits[0] += 1
			tree.root.add_responder( record )
		await tree.until_rebuilt()
		return OK


	func _run_test() -> int:
		tree.dispatch( &"_unhandled_input", _host, _event )
		return OK


	func _cleanup() -> int:
		session.TEST_EQ( _width, _hits[0], "every listener" )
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
	return "Fall through"


func _description() -> String:
	return (
			"[b]One key, still open at the end of the walk.[/b] "
			+ "Setup builds a flat row of listeners and settles the walks. "
			+ "Each callable counts the event and leaves the viewport open. "
			+ "The run dispatches one key."
			+ "[br][br]"
			+ "[b]Why these sizes.[/b] "
			+ "Small is eight listeners, med is thirty-two, large is one hundred twenty-eight. "
			+ "Process event stops at the front. This pass calls every listener. "
			+ "That is a key during play, with menus closed."
			+ "[br][br]"
			+ "[b]Locked.[/b] The hit count equals the number of listeners."
	)


static func _features() -> int:
	return TR_Case.Flags.NEEDS_TREE


func _children() -> Array[Dictionary]:
	return [
		{ &"name": "Small", &"case": Fall.new( Bench.Size.SMALL ) },
		{ &"name": "Med", &"case": Fall.new( Bench.Size.MED ) },
		{ &"name": "Large", &"case": Fall.new( Bench.Size.LARGE ) },
	]
