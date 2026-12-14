@tool
extends "../fixture.gd"

## Setting an already active child active again keeps the same table object.

var _child:Responder
var _table:CustomInputMap


func _title() -> String:
	return "Active same table"


func _description() -> String:
	return (
			"Setting an already active child active again does not build a new table. "
			+ "[code]effective_map[/code] stays the same object."
	)


func _setup() -> int:
	_tree( _action_map( &"li_attack", KEY_A ) )
	# The root is already on the tree, so this line builds the record the case will link.
	_child = Responder.new()
	_child.input_map = _action_map( &"li_menu", KEY_M )
	tree.root.add_responder( _child )
	await tree.until_rebuilt()
	_table = tree.effective_map
	return OK


func _run_test() -> int:
	_child.active = true
	await tree.until_rebuilt()
	session.TEST_TRUE( is_same( tree.effective_map, _table ), "same table" )
	return session.runcode
