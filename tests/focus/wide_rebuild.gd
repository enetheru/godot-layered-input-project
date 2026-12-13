@tool
extends "../responder_tree/fixture.gd"

## A full rebuild of thirty-two responders composes the same stock table.

const WIDE_COUNT:int = 32


func _title() -> String:
	return "Wide rebuild"


func _description() -> String:
	return "A full rebuild of thirty-two responders composes the same stock table."


func _setup() -> int:
	_tree()
	var quiet := func( _ev:InputEvent ) -> void:
		pass
	for _index:int in WIDE_COUNT:
		var record:RefCounted = _record()
		record.set( UNHANDLED_SLOT, quiet )
		tree.call( &"add_responder", record )

	await tree.until_rebuilt()
	return OK


func _run_test() -> int:
	var hits:Array[int] = [0]
	var on_rebuilt := func() -> void:
		hits[0] += 1
	var _bound:Error = tree.rebuild_finished.connect( on_rebuilt ) as Error
	var before:int = tree.effective_map.get_action_names().size()
	tree.request_rebuild()
	await tree.until_rebuilt()

	var walk:Array = tree.get( UNHANDLED_WALK )
	session.TEST_EQ( 1, hits[0], "one full rebuild" )
	session.TEST_EQ( WIDE_COUNT, walk.size(), "wide walk stays" )
	session.TEST_EQ( before, tree.effective_map.get_action_names().size(), "stock table stays" )
	return session.runcode
