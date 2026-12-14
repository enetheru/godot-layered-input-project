@tool
extends "../fixture.gd"

## A map assigned before add stays off the table until the add.

func _title() -> String:
	return "Map before add"


func _description() -> String:
	return (
			"A map set on a record before [code]add_responder[/code] stays off the table. "
			+ "The settle after the add includes that name, and the root action stays."
	)


func _setup() -> int:
	_tree( _action_map( &"li_attack", KEY_A ) )
	await tree.until_rebuilt()
	return OK


func _run_test() -> int:
	# The root is already on the tree, so this line builds the record the case will link.
	# The root is already on the tree, so this line builds the record the case will link.
	var child:Responder = Responder.new()
	child.input_map = _action_map( &"li_menu", KEY_M )
	session.TEST_FALSE( tree.effective_map.actions.has( &"li_menu" ), "waits for add" )
	tree.root.add_responder( child )
	await tree.until_rebuilt()

	var table:CustomInputMap = tree.effective_map
	session.TEST_TRUE( table.actions.has( &"li_menu" ), "menu arrives" )
	session.TEST_EQ( KEY_M, _keycode_of( table, &"li_menu" ), "menu key" )
	session.TEST_EQ( KEY_A, _keycode_of( table, &"li_attack" ), "attack stays" )
	return session.runcode
