@tool
extends "../fixture.gd"

## The unhandled walk visits the child first and the root second.

var _root:Responder
var _child:Responder


func _title() -> String:
	return "Child then root"


func _description() -> String:
	return (
			"The unhandled walk visits the child first and the root second. "
			+ "The last child added is the front of the pass."
	)


func _setup() -> int:
	_tree()
	_root = tree.root
	# The root is already on the tree, so this line builds the record the case will link.
	_child = Responder.new()
	# A filled callback joins that walk, and the body stays empty because the case only reads membership.
	_root._unhandled_input = func( _ev:InputEvent ) -> void:
		pass
	# A filled callback joins that walk, and the body stays empty because the case only reads membership.
	_child._unhandled_input = func( _ev:InputEvent ) -> void:
		pass
	tree.root.add_responder( _child )
	return OK


func _run_test() -> int:
	var order:Array[Responder] = [_child, _root]
	_expect_array( tree.unhandled_input_walk, order, "child then root" )
	return session.runcode
