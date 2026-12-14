@tool
extends "../fixture.gd"

## pop_responder returns the last child and takes it off the walk. A second pop returns null.

var _root:Responder
var _child:Responder


func _title() -> String:
	return "Pop last"


func _description() -> String:
	return (
			"[code]pop_responder[/code] returns the last child and takes it off the walk. "
			+ "A second pop returns null."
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
	var popped:Responder = _root.pop_responder()
	session.TEST_TRUE( popped == _child, "pop returns last child" )
	var left:Array[Responder] = [_root]
	_expect_array( tree.unhandled_input_walk, left, "walk is the root" )
	session.TEST_TRUE( _root.pop_responder() == null, "second pop" )
	return session.runcode
