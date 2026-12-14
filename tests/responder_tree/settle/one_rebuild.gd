@tool
extends "../fixture.gd"

## An add and a map swap before idle finish in one rebuild.

func _title() -> String:
	return "One rebuild"


func _description() -> String:
	return (
			"An add and a root map swap that both happen before idle finish in one rebuild. "
			+ "The table shows the new menu and the swapped attack."
	)


func _setup() -> int:
	_tree( _action_map( &"li_attack", KEY_A ) )
	return OK


func _run_test() -> int:
	var hits:Array[int] = [0]
	var on_rebuilt:Callable = func() -> void:
		hits[0] += 1
	var _bound:Error = tree.rebuild_finished.connect( on_rebuilt ) as Error
	# The root is already on the tree, so this line builds the record the case will link.
	var child:Responder = Responder.new()
	child.input_map = _action_map( &"li_menu", KEY_M )
	tree.root.add_responder( child )
	tree.root.input_map = _action_map( &"li_attack", KEY_B )
	await tree.until_rebuilt()

	var table:CustomInputMap = tree.effective_map
	session.TEST_EQ( 1, hits[0], "one rebuild" )
	session.TEST_EQ( KEY_B, _keycode_of( table, &"li_attack" ), "swapped attack" )
	session.TEST_EQ( KEY_M, _keycode_of( table, &"li_menu" ), "added menu" )
	return session.runcode
