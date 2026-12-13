@tool
extends "../responder_tree/fixture.gd"

## One unhandled pass walks thirty-two responders and leaves the table alone.

const WIDE_COUNT:int = 32

var _front_hits:Array[int] = [0]
var _other_hits:Array[int] = [0]
var _front:RefCounted


func _title() -> String:
	return "Wide pass"


func _description() -> String:
	return "One unhandled pass walks thirty-two responders and leaves the table alone."


static func _features() -> int:
	return TR_Case.Flags.NEEDS_TREE


func _setup() -> int:
	if session.scene_tree == null:
		session.TEST_TRUE( false, "no SceneTree" )
		return ERR_UNCONFIGURED

	_make_host()
	_tree()
	var quiet := func( _ev:InputEvent ) -> void:
		_other_hits[0] += 1
	var mark := func( _ev:InputEvent ) -> void:
		_front_hits[0] += 1
		host.set_input_as_handled()
	for index:int in WIDE_COUNT:
		var record:RefCounted = _record()
		if index == WIDE_COUNT - 1:
			record.set( UNHANDLED_SLOT, mark )
			_front = record
		else:
			record.set( UNHANDLED_SLOT, quiet )
		tree.call( &"add_responder", record )

	await tree.until_rebuilt()
	return OK


func _run_test() -> int:
	var hits:Array[int] = [0]
	var on_rebuilt := func() -> void:
		hits[0] += 1
	var _bound:Error = tree.rebuild_finished.connect( on_rebuilt ) as Error
	var walk:Array = tree.get( UNHANDLED_WALK )
	tree.call( &"dispatch_unhandled_input", host, _make_event() )

	session.TEST_EQ( WIDE_COUNT, walk.size(), "wide walk" )
	if walk.size() != WIDE_COUNT:
		return session.runcode

	session.TEST_TRUE( walk[0] == _front, "front is last added" )
	session.TEST_EQ( 1, _front_hits[0], "front handled" )
	session.TEST_EQ( 0, _other_hits[0], "back stays quiet" )
	session.TEST_EQ( 0, hits[0], "pass leaves the table" )
	return session.runcode
