@tool
extends "../fixture.gd"

## Turning a filled record off removes it from every walk. Turning it on puts it in front again.

var _root:Object
var _child:RefCounted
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
	_root = tree.get( &"root" )
	_child = _record()
	_map = CustomInputMap.new()
	_child.set( &"input_map", _map )
	_fill_all( _root )
	_fill_all( _child )
	tree.call( &"add_responder", _child )
	return OK


func _run_test() -> int:
	_child.set( &"active", false )
	session.TEST_FALSE( _child.call( &"contributes_map" ), "inactive map" )
	session.TEST_TRUE( _child.get( &"input_map" ) == _map, "map stays set" )
	for prop:StringName in [INPUT_WALK, SHORTCUT_WALK, KEY_WALK, UNHANDLED_WALK]:
		_expect( tree, prop, [_root], "inactive " + String( prop ) )

	_child.set( &"active", true )
	session.TEST_TRUE( _child.call( &"contributes_map" ), "active map" )
	for prop:StringName in [INPUT_WALK, SHORTCUT_WALK, KEY_WALK, UNHANDLED_WALK]:
		_expect( tree, prop, [_child, _root], "active again " + String( prop ) )
	return session.runcode
