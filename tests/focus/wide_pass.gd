@tool
extends "../responder_tree/fixture.gd"

## One unhandled pass walks thirty-two responders and leaves the table alone.

const WIDE_COUNT:int = 32

var _front_hits:Array[int] = [0]
var _other_hits:Array[int] = [0]
var _front:Responder


func _title() -> String:
	return "Wide pass"


func _description() -> String:
	return (
			"[b]A wide unhandled pass.[/b] Setup builds a viewport host and thirty-two responders. "
			+ "Each has an unhandled callable and no map of its own. "
			+ "The last one added is the front of the walk, and its callable marks the viewport handled. "
			+ "The others only count calls. The cold compose and the walk rebuilds finish in setup."
			+ "[br][br]"
			+ "[b]Why this case.[/b] The run calls [code]dispatch_unhandled_input[/code]. "
			+ "The pass copies the walk, calls from the front, and stops when the viewport is handled. "
			+ "That work is the dispatch. The map compose stays in setup, which is why a capture of the run is one pass. "
			+ "The case needs a scene tree because the host is a [code]SubViewport[/code]."
			+ "[br][br]"
			+ "[b]Locked.[/b] The walk holds thirty-two records and the front is the last one added. "
			+ "The front runs once, the other thirty-one stay quiet, and [code]rebuild_finished[/code] stays at zero."
	)


static func _features() -> int:
	return TR_Case.Flags.NEEDS_TREE


func _setup() -> int:
	if session.scene_tree == null:
		session.TEST_TRUE( false, "no SceneTree" )
		return ERR_UNCONFIGURED

	_make_host()
	_tree()
	var quiet:Callable = func( _ev:InputEvent ) -> void:
		_other_hits[0] += 1
	var mark:Callable = func( _ev:InputEvent ) -> void:
		_front_hits[0] += 1
		host.set_input_as_handled()
	for index:int in WIDE_COUNT:
		# The root is already on the tree, so this line builds the record the case will link.
		var record:Responder = Responder.new()
		if index == WIDE_COUNT - 1:
			record._unhandled_input = mark
			_front = record
		else:
			record._unhandled_input = quiet
		tree.root.add_responder( record )

	await tree.until_rebuilt()
	return OK


func _run_test() -> int:
	var hits:Array[int] = [0]
	var on_rebuilt:Callable = func() -> void:
		hits[0] += 1
	var _bound:Error = tree.rebuild_finished.connect( on_rebuilt ) as Error
	var walk:Array[Responder] = tree.unhandled_input_walk
	tree.dispatch_unhandled_input( host, _make_event() )

	session.TEST_EQ( WIDE_COUNT, walk.size(), "wide walk" )
	if walk.size() != WIDE_COUNT:
		return session.runcode

	session.TEST_TRUE( walk[0] == _front, "front is last added" )
	session.TEST_EQ( 1, _front_hits[0], "front handled" )
	session.TEST_EQ( 0, _other_hits[0], "back stays quiet" )
	session.TEST_EQ( 0, hits[0], "pass leaves the table" )
	return session.runcode
