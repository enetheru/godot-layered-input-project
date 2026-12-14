@tool
extends "../fixture.gd"

## Turning a filled record off removes it from every walk. Turning it on puts it in front again.

var _root:Responder
var _child:Responder
var _map:CustomInputMap


func _title() -> String:
	return "Active returns"


func _description() -> String:
	return (
			"Turning a filled record off removes it from every walk, and its map stops contributing. "
			+ "The map object stays set. "
			+ "Turning the record on puts it in front of the root again, and the map contributes."
	)


func _setup() -> int:
	_tree()
	_root = tree.root
	# The root is already on the tree, so this line builds the record the case will link.
	_child = Responder.new()
	_map = CustomInputMap.new()
	_child.input_map = _map
	_fill_all( _root )
	_fill_all( _child )
	tree.root.add_responder( _child )
	return OK


func _run_test() -> int:
	_child.active = false
	session.TEST_FALSE( _child.contributes_map(), "inactive map" )
	session.TEST_TRUE( _child.input_map == _map, "map stays set" )
	var root_only:Array[Responder] = [_root]
	_expect_array( tree.input_walk, root_only, "inactive input_walk" )
	_expect_array( tree.shortcut_input_walk, root_only, "inactive shortcut_input_walk" )
	_expect_array( tree.unhandled_key_input_walk, root_only, "inactive unhandled_key_input_walk" )
	_expect_array( tree.unhandled_input_walk, root_only, "inactive unhandled_input_walk" )

	_child.active = true
	session.TEST_TRUE( _child.contributes_map(), "active map" )
	var child_front:Array[Responder] = [_child, _root]
	_expect_array( tree.input_walk, child_front, "active again input_walk" )
	_expect_array( tree.shortcut_input_walk, child_front, "active again shortcut_input_walk" )
	_expect_array( tree.unhandled_key_input_walk, child_front, "active again unhandled_key_input_walk" )
	_expect_array( tree.unhandled_input_walk, child_front, "active again unhandled_input_walk" )
	return session.runcode
