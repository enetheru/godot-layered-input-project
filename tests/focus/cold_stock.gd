@tool
extends "../responder_tree/fixture.gd"

## The first settle keeps every stock name and adds the one layer name.

func _title() -> String:
	return "Cold stock"


func _description() -> String:
	return "The first settle keeps every stock name and adds the one layer name."


func _run_test() -> int:
	_tree( _action_map( &"li_focus_attack", KEY_A ) )
	await tree.until_rebuilt()

	var table:CustomInputMap = tree.effective_map
	var stock:Array[StringName] = _snapshot.get_action_names()
	session.TEST_TRUE( stock.size() > 1, "stock table" )
	if stock.size() <= 1:
		return session.runcode

	session.TEST_TRUE( table.has_action( stock[0] ), "stock name stays" )
	session.TEST_EQ( KEY_A, _keycode_of( table, &"li_focus_attack" ), "layer key" )
	session.TEST_EQ( stock.size() + 1, table.get_action_names().size(), "stock plus the layer" )
	return session.runcode
