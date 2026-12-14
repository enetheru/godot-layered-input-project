@tool
extends "../fixture.gd"

## A record with only _input filled is on the input walk and off the unhandled walk.

var _only:Responder


func _title() -> String:
	return "Input only"


func _description() -> String:
	return (
			"A record with only [code]_input[/code] filled is on the input walk. "
			+ "It stays off the unhandled walk."
	)


func _setup() -> int:
	_tree()
	# The root is already on the tree, so this line builds the record the case will link.
	_only = Responder.new()
	# A filled callback joins that walk, and the body stays empty because the case only reads membership.
	_only._input = func( _ev:InputEvent ) -> void:
		pass
	tree.root.add_responder( _only )
	return OK


func _run_test() -> int:
	var front:Array[Responder] = [_only]
	var none:Array[Responder] = []
	_expect_array( tree.input_walk, front, "input front" )
	_expect_array( tree.unhandled_input_walk, none, "unhandled skips input-only" )
	return session.runcode
