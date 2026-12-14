@tool
extends "../responder_tree/fixture.gd"

## The first settle keeps every stock name and adds the one layer name.

func _title() -> String:
	return "Cold stock"


func _description() -> String:
	return (
			"[b]Cold fill.[/b] The run builds the tree with one layer map, "
			+ "[code]li_focus_attack[/code] on [code]A[/code], and waits for the first rebuild. "
			+ "The table starts empty, so that rebuild is a full compose. "
			+ "The layer map replaces the default map on the root. "
			+ "Each baseline name the layer left empty is filled in beside it, and those baseline rows keep the engine's event objects."
			+ "[br][br]"
			+ "[b]Why this case.[/b] The other focus cases wait for this settle in setup, then make one further edit. "
			+ "This case is the settle itself. "
			+ "A capture of the run is that first compose: the baseline rows and the one new layer row, written together."
			+ "[br][br]"
			+ "[b]Locked.[/b] The engine baseline holds more than one name. "
			+ "The first of those names is still on the effective table, the layer key is [code]A[/code], "
			+ "and the table is one row longer than the baseline."
	)


func _run_test() -> int:
	_tree( _action_map( &"li_focus_attack", KEY_A ) )
	await tree.until_rebuilt()

	var table:CustomInputMap = tree.effective_map
	var stock:Array[StringName] = _snapshot.actions.keys()
	session.TEST_TRUE( stock.size() > 1, "stock table" )
	if stock.size() <= 1:
		return session.runcode

	session.TEST_TRUE( table.actions.has( stock[0] ), "stock name stays" )
	session.TEST_EQ( KEY_A, _keycode_of( table, &"li_focus_attack" ), "layer key" )
	session.TEST_EQ( stock.size() + 1, table.actions.size(), "stock plus the layer" )
	return session.runcode
