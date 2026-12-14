@tool
extends "../fixture.gd"

## The tree keeps the root it created. That root has no parent.

var _root:Responder


func _title() -> String:
	return "Root stays"


func _description() -> String:
	return (
			"The tree keeps the root it created. "
			+ "That root has no parent."
	)


func _setup() -> int:
	_tree()
	_root = tree.root
	return OK


func _run_test() -> int:
	session.TEST_TRUE( tree.root == _root, "root stays" )
	session.TEST_TRUE( _root.parent == null, "root parent" )
	return session.runcode
