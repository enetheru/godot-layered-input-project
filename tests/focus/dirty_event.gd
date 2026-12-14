@tool
extends "../responder_tree/fixture.gd"

## A new event on one name is written through to the engine.

func _title() -> String:
	return "Dirty event"


func _description() -> String:
	return (
			"[b]One name, new event.[/b] Setup settles a root map whose only layer row is "
			+ "[code]li_focus_attack[/code] on [code]A[/code]. "
			+ "The run replaces that map with the same name on [code]B[/code]. "
			+ "[code]set_input_map[/code] sees a different map object, collects the name both maps own, and queues a patch of that name."
			+ "[br][br]"
			+ "[b]Why this case.[/b] The name is already on the table. "
			+ "The patch still has to publish the new event, because the event object changed. "
			+ "The run reads the engine key as well as the table key, so the write through to [code]InputMap[/code] is part of the pass."
			+ "[br][br]"
			+ "[b]Locked.[/b] [code]rebuild_finished[/code] fires once. "
			+ "The table key and the engine key are both [code]B[/code]."
	)


func _setup() -> int:
	_tree( _action_map( &"li_focus_attack", KEY_A ) )
	await tree.until_rebuilt()
	return OK


func _run_test() -> int:
	var hits:Array[int] = [0]
	var on_rebuilt:Callable = func() -> void:
		hits[0] += 1
	var _bound:Error = tree.rebuild_finished.connect( on_rebuilt ) as Error
	tree.root.input_map = _action_map( &"li_focus_attack", KEY_B )
	await tree.until_rebuilt()

	var table:CustomInputMap = tree.effective_map
	session.TEST_EQ( 1, hits[0], "one write" )
	session.TEST_EQ( KEY_B, _keycode_of( table, &"li_focus_attack" ), "table key" )
	session.TEST_EQ( KEY_B, _engine_keycode( &"li_focus_attack" ), "engine key" )
	return session.runcode
