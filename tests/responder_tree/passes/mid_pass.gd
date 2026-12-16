@tool
extends "../fixture.gd"

## A pass finishes on the callables it copied. An edit made during the pass shows up on the next event.

func _title() -> String:
	return "Mid pass"


func _description() -> String:
	return (
			"A pass calls the callables it copied when it started. "
			+ "A responder added during that pass, and a callable replaced during that pass, "
			+ "are visible on the next event."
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
	var added_hits:Array[int] = [0]
	var original_hits:Array[int] = [0]
	var replacement_hits:Array[int] = [0]
	var original:Callable = func( _ev:InputEvent ) -> void:
		original_hits[0] += 1
	var replacement:Callable = func( _ev:InputEvent ) -> void:
		replacement_hits[0] += 1
	root._unhandled_input = original
	front._unhandled_input = func( _ev:InputEvent ) -> void:
		# The root is already on the tree, so this line builds the record the case will link.
		var added:Responder = Responder.new()
		added._unhandled_input = func( _event:InputEvent ) -> void:
			added_hits[0] += 1
		tree.root.add_responder( added )
		root._unhandled_input = replacement
	tree.root.add_responder( front )

	tree.dispatch(&"_unhandled_input", viewport, _make_event() )
	session.TEST_EQ( 0, added_hits[0], "mid-pass added" )
	session.TEST_EQ( 1, original_hits[0], "mid-pass original" )
	session.TEST_EQ( 0, replacement_hits[0], "mid-pass replacement" )

	tree.dispatch(&"_unhandled_input", viewport, _make_event() )
	session.TEST_EQ( 1, added_hits[0], "second pass added" )
	session.TEST_EQ( 1, original_hits[0], "second pass original" )
	session.TEST_EQ( 1, replacement_hits[0], "second pass replacement" )
	return session.runcode
