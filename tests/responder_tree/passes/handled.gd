@tool
extends "../fixture.gd"

## The front callable marks the viewport handled, and the root stays quiet.

func _title() -> String:
	return "Handled"


func _description() -> String:
	return (
			"The front callable runs first and marks the viewport handled. "
			+ "The pass stops there, so the root callable stays quiet."
	)


static func _features() -> int:
	return TR_Case.Flags.NEEDS_TREE


func _setup() -> int:
	if session.scene_tree == null:
		session.TEST_TRUE( false, "no SceneTree" )
		return ERR_UNCONFIGURED

	_make_host()
	_tree()
	return OK


func _run_test() -> int:
	var viewport:SubViewport = host
	var root:Responder = tree.root
	# The root is already on the tree, so this line builds the record the case will link.
	var front:Responder = Responder.new()
	var front_hits:Array[int] = [0]
	var back_hits:Array[int] = [0]
	front._unhandled_input = func( _ev:InputEvent ) -> void:
		front_hits[0] += 1
		viewport.set_input_as_handled()
	root._unhandled_input = func( _ev:InputEvent ) -> void:
		back_hits[0] += 1
	tree.root.add_responder( front )
	tree.dispatch(&"_unhandled_input", viewport, _make_event() )

	session.TEST_EQ( 1, front_hits[0], "handled front" )
	session.TEST_EQ( 0, back_hits[0], "handled back" )
	return session.runcode
