@tool
extends TR_Case

## One call to _compose_all. The engine map is left alone.

const Plan = preload( "plan.gd" )
const ResponderTree = preload( "../../../addons/enetheru.layered-input/systems/responder_tree.gd" )

var _baseline:CustomInputMap
var _tree:ResponderTree


func _title() -> String:
	return "Existing"


func _description() -> String:
	return (
			"The run calls [code]_compose_all[/code] once on a fresh table. "
			+ "The queued rebuild is cancelled, so nothing writes the engine."
	)

static func _features() -> int:
	return Flags.NEEDS_WINDOW


func _setup() -> int:
	_baseline = CustomInputMap.engine_baseline()
	return OK


func _run_test() -> int:
	_tree = ResponderTree.new( Plan.layer_map() )
	_tree._want_rebuild = false
	_tree.effective_map = CustomInputMap.new()
	var dirty:Dictionary[StringName, bool] = {}
	_tree._compose_all( dirty )

	_expect( _tree.effective_map )
	return session.runcode


func _expect( table:CustomInputMap ) -> void:
	var stock:Array[StringName] = _baseline.actions.keys()
	session.TEST_TRUE( stock.size() > 1, "stock table" )
	if stock.size() <= 1:
		return
	session.TEST_TRUE( table.actions.has( stock[0] ), "stock name stays" )
	session.TEST_EQ( KEY_A, _keycode_of( table, Plan.ACTION ), "layer key" )
	session.TEST_EQ( stock.size() + 1, table.actions.size(), "stock plus the layer" )


func _keycode_of( table:CustomInputMap, action:StringName ) -> Key:
	var row:InputAction = table.actions.get( action )
	var events:Array[InputEvent] = row.events if row != null else []
	if events.is_empty():
		return KEY_NONE
	var first:InputEvent = events[0]
	if first is InputEventKey:
		var key:InputEventKey = first
		return key.keycode
	return KEY_NONE
