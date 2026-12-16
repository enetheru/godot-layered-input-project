@tool
extends TR_Strategy

## Rebind one action at the root, the middle, or the leaf of a live chain.

const Bench = preload( "bench.gd" )


class Modify extends TR_Case:

	const Bench = preload( "bench.gd" )
	const Responder = preload( "uid://cjpmfrvsqx7jo" )
	const ResponderTree = preload( "uid://ddohfrk1tjl3q" )

	var _place:Bench.Place
	var tree:ResponderTree
	var _mid:Responder
	var _leaf:Responder
	var _key_b:InputEventKey

	static func _features() -> int:
		return Flags.NEEDS_TREE | Flags.NEEDS_WINDOW


	func _init( place:Bench.Place ) -> void:
		_place = place


	func _title() -> String:
		match _place:
			Bench.Place.ROOT: return "Root"
			Bench.Place.MID: return "Mid"
			Bench.Place.LEAF: return "Leaf"
		return "ERROR"


	func _description() -> String:
		return (
				"The run patches [code]li_game_mod_bind[/code] after setup rebound that action from [code]A[/code] to [code]B[/code]. "
				+ "The binding lives on the %s map. The other two levels carry filler actions around it." % _title().to_lower()
		)


	func _setup() -> int:
		var root_map:CustomInputMap = _level_map( "root" )
		var mid_map:CustomInputMap = _level_map( "mid" )
		var leaf_map:CustomInputMap = _level_map( "leaf" )
		tree = ResponderTree.new( root_map )
		_mid = Responder.new()
		_leaf = Responder.new()
		_mid.input_map = mid_map
		_leaf.input_map = leaf_map
		tree.root.add_responder( _mid )
		_mid.add_responder( _leaf )
		await tree.until_rebuilt()
		_rebind( _target().input_map )
		return OK


	func _run_test() -> int:
		var names:Dictionary[StringName, bool] = {}
		names[Bench.BIND] = true
		tree.request_patch( names )
		await tree.until_rebuilt()
		return OK


	func _cleanup() -> int:
		if tree != null and tree.effective_map != null:
			session.TEST_EQ(
					KEY_B,
					Bench.keycode_of( tree.effective_map, Bench.BIND ),
					"rebind" )
		await _settle()
		Bench.release( tree )
		tree = null
		Bench.erase_owned( Bench.MOD_PREFIX )
		return session.runcode


	func _target() -> Responder:
		match _place:
			Bench.Place.ROOT: return tree.root
			Bench.Place.MID: return _mid
			_: return _leaf


	func _level_map( level:String ) -> CustomInputMap:
		var map:CustomInputMap = Bench.make_map(
				"%s%s_" % [Bench.MOD_PREFIX, level], Bench.FILL )
		if _place_name() == level:
			var _row:InputAction = map.add_action(
					Bench.BIND, InputAction.DEFAULT_DEADZONE, Bench._events( KEY_A ) )
		return map


	func _place_name() -> String:
		match _place:
			Bench.Place.ROOT: return "root"
			Bench.Place.MID: return "mid"
			_: return "leaf"


	func _rebind( map:CustomInputMap ) -> void:
		var row:InputAction = map.actions[Bench.BIND]
		var old:InputEvent = row.events[0]
		map.erase_action_event( Bench.BIND, old )
		_key_b = Bench.key_event( KEY_B )
		map.add_action_event( Bench.BIND, _key_b )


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
	return "Modify action"


func _description() -> String:
	return (
			"[b]Rebind one action on a live chain.[/b] "
			+ "Setup builds root, middle, and leaf. Each level contributes eight filler actions. "
			+ "The binding [code]li_game_mod_bind[/code] lives on one of those three maps, on [code]A[/code]. "
			+ "After the first settle, setup moves that binding to [code]B[/code] on the map itself. "
			+ "The run patches that one name and waits."
			+ "[br][br]"
			+ "[b]Why root, mid, and leaf.[/b] "
			+ "The patch asks which map is in front for that name. Children are visited first. "
			+ "A leaf answers on itself. A middle map looks through the leaf. The root looks through both."
			+ "[br][br]"
			+ "[b]Locked.[/b] The effective binding is [code]B[/code]."
	)


func _children() -> Array[Dictionary]:
	return [
		{ &"name": "Root", &"case": Modify.new( Bench.Place.ROOT ) },
		{ &"name": "Mid", &"case": Modify.new( Bench.Place.MID ) },
		{ &"name": "Leaf", &"case": Modify.new( Bench.Place.LEAF ) },
	]
