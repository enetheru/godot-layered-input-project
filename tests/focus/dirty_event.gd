@tool
extends "../responder_tree/fixture.gd"

## A new event on one name is written through to the engine.

func _title() -> String:
	return "Dirty event"


func _description() -> String:
	return "A new event on one name is written through to the engine."


func _setup() -> int:
	_tree( _action_map( &"li_focus_attack", KEY_A ) )
	await tree.until_rebuilt()
	return OK


func _run_test() -> int:
	var hits:Array[int] = [0]
	var on_rebuilt := func() -> void:
		hits[0] += 1
	var _bound:Error = tree.rebuild_finished.connect( on_rebuilt ) as Error
	tree.root.set( &"input_map", _action_map( &"li_focus_attack", KEY_B ) )
	await tree.until_rebuilt()

	var table:CustomInputMap = tree.effective_map
	session.TEST_EQ( 1, hits[0], "one write" )
	session.TEST_EQ( KEY_B, _keycode_of( table, &"li_focus_attack" ), "table key" )
	session.TEST_EQ( KEY_B, _engine_keycode( &"li_focus_attack" ), "engine key" )
	return session.runcode
