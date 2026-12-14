@tool
extends "../fixture.gd"

## An inactive parent contributes nothing. Its active child still adds its action.

func _title() -> String:
	return "Inactive parent"


func _description() -> String:
	return (
			"An inactive parent contributes nothing, so its menu stays off the table. "
			+ "Its active child still adds play, and the root's attack stays."
	)


func _setup() -> int:
	_tree( _action_map( &"li_attack", KEY_A ) )
	# The root is already on the tree, so this line builds the record the case will link.
	var parent:Responder = Responder.new()
	parent.input_map = _action_map( &"li_menu", KEY_M )
	parent.active = false
	# The root is already on the tree, so this line builds the record the case will link.
	var child:Responder = Responder.new()
	child.input_map = _action_map( &"li_play", KEY_P )
	parent.add_responder( child )
	tree.root.add_responder( parent )
	await tree.until_rebuilt()
	return OK


func _run_test() -> int:
	var table:CustomInputMap = tree.effective_map
	session.TEST_TRUE( table.actions.has( &"li_play" ), "child play" )
	session.TEST_EQ( KEY_P, _keycode_of( table, &"li_play" ), "play key" )
	session.TEST_FALSE( table.actions.has( &"li_menu" ), "parent menu stays out" )
	session.TEST_EQ( KEY_A, _keycode_of( table, &"li_attack" ), "root attack" )
	return session.runcode
