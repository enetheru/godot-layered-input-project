@tool
extends "../responder_tree/fixture.gd"

## The current map and the current active flag do not queue a rebuild.

func _title() -> String:
	return "Same value"


func _description() -> String:
	return "The current map and the current active flag do not queue a rebuild."


func _setup() -> int:
	_tree( _action_map( &"li_focus_attack", KEY_A ) )
	await tree.until_rebuilt()
	return OK


func _run_test() -> int:
	var hits:Array[int] = [0]
	var on_rebuilt := func() -> void:
		hits[0] += 1
	var _bound:Error = tree.rebuild_finished.connect( on_rebuilt ) as Error
	var table:CustomInputMap = tree.effective_map
	var current:CustomInputMap = tree.root.get( &"input_map" )
	tree.root.set( &"input_map", current )
	tree.root.set( &"active", true )
	await tree.until_rebuilt()

	session.TEST_EQ( 0, hits[0], "no rebuild" )
	session.TEST_TRUE( is_same( tree.effective_map, table ), "same table" )
	return session.runcode
