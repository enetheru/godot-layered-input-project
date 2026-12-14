@tool
extends "../fixture.gd"

## set_active(true) on an already active record keeps the same walk array and the same records.

var _child:Responder
var _walk:Array[Responder]
var _before:Array[Responder] = []


func _title() -> String:
	return "Same walk"


func _description() -> String:
	return (
			"[code]set_active(true)[/code] on a record that is already active keeps the same walk array. "
			+ "The records in that array stay in place."
	)


func _setup() -> int:
	_tree()
	var root:Responder = tree.root
	# The root is already on the tree, so this line builds the record the case will link.
	_child = Responder.new()
	# A filled callback joins that walk, and the body stays empty because the case only reads membership.
	root._unhandled_input = func( _ev:InputEvent ) -> void:
		pass
	# A filled callback joins that walk, and the body stays empty because the case only reads membership.
	_child._unhandled_input = func( _ev:InputEvent ) -> void:
		pass
	tree.root.add_responder( _child )
	_walk = tree.unhandled_input_walk
	_before.assign( _walk )
	return OK


func _run_test() -> int:
	_child.active = true
	var got:Array[Responder] = tree.unhandled_input_walk
	session.TEST_TRUE( is_same( got, _walk ), "same walk array" )
	_expect_array( got, _before, "same walk records" )
	return session.runcode
