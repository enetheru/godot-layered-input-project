@tool
extends "../fixture.gd"

## A record that already has a parent stays there. Adding it under someone else does not move it.

var _kept:Responder
var _other:Responder
var _child:Responder


func _title() -> String:
	return "Keeps parent"


func _description() -> String:
	return (
			"A record that already has a parent stays under that parent. "
			+ "Adding it again under someone else leaves the first parent in place."
	)


func _setup() -> int:
	_tree()
	# The root is already on the tree, so this line builds the record the case will link.
	_kept = Responder.new()
	# The root is already on the tree, so this line builds the record the case will link.
	_other = Responder.new()
	tree.root.add_responder( _kept )
	tree.root.add_responder( _other )
	# The root is already on the tree, so this line builds the record the case will link.
	_child = Responder.new()
	_kept.add_responder( _child )
	return OK


func _run_test() -> int:
	_other.add_responder( _child )
	session.TEST_TRUE( _child.parent == _kept, "parent stays" )
	# children is the list add_responder writes, so membership here is the link.
	session.TEST_TRUE( _kept.children.has( _child ), "kept children" )
	# children is the list add_responder writes, so membership here is the link.
	session.TEST_FALSE( _other.children.has( _child ), "other children" )
	return session.runcode
