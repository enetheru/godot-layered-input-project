@tool
extends "../fixture.gd"

## A placeholder jump in front reserves the name and clears the engine events.

var _root_map:CustomInputMap


func _title() -> String:
	return "Null front"


func _description() -> String:
	return (
			"A placeholder [code]li_jump[/code] in front reserves the name on the table and on the engine, with no events. "
			+ "The root's attack stays, and the root map still holds its own jump key."
	)


func _setup() -> int:
	_root_map = _action_map( &"li_jump", KEY_J )
	var _attack:InputAction = _root_map.add_action( &"li_attack", 0.2, [_key( KEY_A )] )
	var child_map:CustomInputMap = _placeholder_map( &"li_jump" )
	_tree( _root_map )
	# The root is already on the tree, so this line builds the record the case will link.
	# The root is already on the tree, so this line builds the record the case will link.
	var child:Responder = Responder.new()
	child.input_map = child_map
	tree.root.add_responder( child )
	await tree.until_rebuilt()
	return OK


func _run_test() -> int:
	var table:CustomInputMap = tree.effective_map
	session.TEST_TRUE( table.actions.has( &"li_jump" ), "table reserves jump" )
	session.TEST_TRUE( table.actions.get( &"li_jump" ) == null, "table jump placeholder" )
	session.TEST_EQ( KEY_A, _keycode_of( table, &"li_attack" ), "root attack" )
	session.TEST_TRUE( InputMap.has_action( &"li_jump" ), "engine reserves jump" )
	session.TEST_EQ( 0, InputMap.action_get_events( &"li_jump" ).size(), "engine jump clear" )
	session.TEST_EQ( KEY_J, _keycode_of( _root_map, &"li_jump" ), "root map stays" )
	return session.runcode
