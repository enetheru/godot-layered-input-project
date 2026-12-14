@tool
extends "../fixture.gd"

## The child in front owns jump. The root keeps attack.

var _root_map:CustomInputMap
var _child_map:CustomInputMap


func _title() -> String:
	return "Front jump"


func _description() -> String:
	return (
			"The child in front owns [code]li_jump[/code]. "
			+ "The root keeps [code]li_attack[/code], and the root map still holds its own jump key."
	)


func _setup() -> int:
	_root_map = _action_map( &"li_jump", KEY_J )
	var _attack:InputAction = _root_map.add_action( &"li_attack", 0.2, [_key( KEY_A )] )
	_child_map = _action_map( &"li_jump", KEY_K )
	_tree( _root_map )
	# The root is already on the tree, so this line builds the record the case will link.
	# The root is already on the tree, so this line builds the record the case will link.
	var child:Responder = Responder.new()
	child.input_map = _child_map
	tree.root.add_responder( child )
	await tree.until_rebuilt()
	return OK


func _run_test() -> int:
	var table:CustomInputMap = tree.effective_map
	session.TEST_EQ( KEY_K, _keycode_of( table, &"li_jump" ), "front jump" )
	session.TEST_EQ( KEY_A, _keycode_of( table, &"li_attack" ), "root attack" )
	session.TEST_EQ( KEY_J, _keycode_of( _root_map, &"li_jump" ), "root map stays" )
	session.TEST_EQ( KEY_K, _keycode_of( _child_map, &"li_jump" ), "child map stays" )
	return session.runcode
