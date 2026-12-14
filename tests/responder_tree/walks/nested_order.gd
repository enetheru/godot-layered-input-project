@tool
extends "../fixture.gd"

## Play is in front of title, title is in front of UI, and UI is in front of the root.

var _root:Responder
var _ui:Responder
var _title_row:Responder
var _play:Responder


func _title() -> String:
	return "Nested order"


func _description() -> String:
	return (
			"Play is in front of title, title is in front of UI, and UI is in front of the root. "
			+ "Input, shortcut, key, and unhandled all use that order."
	)


func _setup() -> int:
	_tree()
	_root = tree.root
	# The root is already on the tree, so this line builds the record the case will link.
	_ui = Responder.new()
	# The root is already on the tree, so this line builds the record the case will link.
	_title_row = Responder.new()
	# The root is already on the tree, so this line builds the record the case will link.
	_play = Responder.new()
	var linked:Array[Responder] = [_root, _ui, _title_row, _play]
	for record:Responder in linked:
		_fill_all( record )
	tree.root.add_responder( _ui )
	_ui.add_responder( _title_row )
	tree.root.add_responder( _play )
	return OK


func _run_test() -> int:
	var want:Array[Responder] = [_play, _title_row, _ui, _root]
	_expect_array( tree.input_walk, want, "nested input" )
	_expect_array( tree.shortcut_input_walk, want, "nested shortcut" )
	_expect_array( tree.unhandled_key_input_walk, want, "nested key" )
	_expect_array( tree.unhandled_input_walk, want, "nested unhandled" )
	return session.runcode
