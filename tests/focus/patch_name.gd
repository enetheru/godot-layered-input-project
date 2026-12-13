@tool
extends "../responder_tree/fixture.gd"

## A responder added after the cold settle patches one name.

func _title() -> String:
	return "Patch name"


func _description() -> String:
	return "A responder added after the cold settle patches one name."


func _setup() -> int:
	_tree( _action_map( &"li_focus_attack", KEY_A ) )
	await tree.until_rebuilt()
	return OK


func _run_test() -> int:
	var hits:Array[int] = [0]
	var on_rebuilt := func() -> void:
		hits[0] += 1
	var _bound:Error = tree.rebuild_finished.connect( on_rebuilt ) as Error
	var child:RefCounted = _record()
	child.set( &"input_map", _action_map( &"li_focus_menu", KEY_M ) )
	tree.call( &"add_responder", child )
	await tree.until_rebuilt()

	var table:CustomInputMap = tree.effective_map
	session.TEST_EQ( 1, hits[0], "one patch" )
	session.TEST_EQ( KEY_M, _keycode_of( table, &"li_focus_menu" ), "menu key" )
	session.TEST_EQ( KEY_A, _keycode_of( table, &"li_focus_attack" ), "attack stays" )
	return session.runcode
