@tool
extends "../responder_tree/fixture.gd"

## The current map and the current active flag do not queue a rebuild.

func _title() -> String:
	return "Same value"


func _description() -> String:
	return (
			"[b]The value already stored.[/b] Setup settles the root on "
			+ "[code]li_focus_attack[/code] / [code]A[/code]. The root is already active. "
			+ "The run assigns that same map object again and sets [code]active[/code] to [code]true[/code] again."
			+ "[br][br]"
			+ "[b]Why this case.[/b] [code]set_input_map[/code] returns before any patch when the map object is the one already stored. "
			+ "[code]set_active[/code] returns before any walk rebuild or name patch when the flag is already set. "
			+ "The run is those two setters and the wait. The compose stays idle."
			+ "[br][br]"
			+ "[b]Locked.[/b] [code]rebuild_finished[/code] stays at zero. "
			+ "[code]effective_map[/code] is the same object the run read before the setters."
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
	var table:CustomInputMap = tree.effective_map
	var current:CustomInputMap = tree.root.input_map
	tree.root.input_map = current
	tree.root.active = true
	await tree.until_rebuilt()

	session.TEST_EQ( 0, hits[0], "no rebuild" )
	session.TEST_TRUE( is_same( tree.effective_map, table ), "same table" )
	return session.runcode
