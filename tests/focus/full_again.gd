@tool
extends "../responder_tree/fixture.gd"

## request_rebuild composes the stock table a second time.

func _title() -> String:
	return "Full again"


func _description() -> String:
	return (
			"[b]Second full compose.[/b] Setup settles [code]li_focus_attack[/code] on [code]A[/code] "
			+ "over the engine baseline. "
			+ "The run calls [code]request_rebuild[/code], which marks the queued compose full, and waits for it."
			+ "[br][br]"
			+ "[b]Why this case.[/b] The table is already filled. "
			+ "This compose walks every contributing map and the baseline again. "
			+ "A row whose deadzone and event objects already match is left in place. "
			+ "The cold fill and a one-name patch are other cases. This one is the second pass over a settled table."
			+ "[br][br]"
			+ "[b]Locked.[/b] [code]rebuild_finished[/code] fires once. "
			+ "The layer key is still [code]A[/code], and a baseline name is still on the table."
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
	var stock_name:StringName = _snapshot.actions.keys()[0]
	tree.request_rebuild()
	await tree.until_rebuilt()

	var table:CustomInputMap = tree.effective_map
	session.TEST_EQ( 1, hits[0], "one full rebuild" )
	session.TEST_EQ( KEY_A, _keycode_of( table, &"li_focus_attack" ), "layer key stays" )
	session.TEST_TRUE( table.actions.has( stock_name ), "stock name stays" )
	return session.runcode
