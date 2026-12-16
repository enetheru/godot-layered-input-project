@tool
extends TR_Case

## The three plan passes fill the same table as production _compose_all.

const Plan = preload( "plan.gd" )
const ResponderTree = preload("uid://ddohfrk1tjl3q")


func _title() -> String:
	return "Same table"


func _description() -> String:
	return (
			"Each plan [code]_compose_all[/code] fills a fresh table. "
			+ "The names, deadzones, and the layer key match one production compose."
	)


static func _features() -> int:
	return Flags.NEEDS_TREE | Flags.NEEDS_WINDOW


func _run_test() -> int:
	if session.scene_tree == null:
		session.TEST_TRUE( false, "no SceneTree" )
		return ERR_UNCONFIGURED

	var want:ResponderTree = _fresh()
	var dirty:Dictionary[StringName, bool] = {}
	want._compose_all( dirty )

	var existing:ResponderTree = _fresh()
	dirty = {}
	Plan.Existing._compose_all( existing, dirty )
	_match( want, existing, "existing" )

	var worker_tree:ResponderTree = _fresh()
	dirty = {}
	var worker:Plan.Worker = Plan.Worker.new()
	var joined:Error = await worker._compose_all( worker_tree, dirty )
	session.TEST_EQ( OK, joined, "worker task" )
	_match( want, worker_tree, "worker" )

	var chunked_tree:ResponderTree = _fresh()
	dirty = {}
	var chunked:Plan.Chunked = Plan.Chunked.new()
	var sliced:Error = await chunked._compose_all(
			chunked_tree, dirty, session.scene_tree )
	session.TEST_EQ( OK, sliced, "chunked" )
	_match( want, chunked_tree, "chunked" )
	return session.runcode


func _cleanup() -> int:
	Profiler.set_enabled( false )
	return OK


func _fresh() -> ResponderTree:
	var _baseline:CustomInputMap = CustomInputMap.engine_baseline()
	var tree:ResponderTree = ResponderTree.new( Plan.layer_map() )
	tree._rebuild_scheduled = false
	tree.effective_map = CustomInputMap.new()
	return tree


func _match( want:ResponderTree, got:ResponderTree, label:String ) -> void:
	var want_map:CustomInputMap = want.effective_map
	var got_map:CustomInputMap = got.effective_map
	session.TEST_EQ( want_map.actions.size(), got_map.actions.size(), label + " count" )
	for action_name:StringName in want_map.actions:
		session.TEST_TRUE(
				got_map.actions.has( action_name ),
				label + " has " + String( action_name ) )
		if not got_map.actions.has( action_name ):
			continue

		var want_row:InputAction = want_map.actions[action_name]
		var got_row:InputAction = got_map.actions[action_name]
		if want_row == null or got_row == null:
			session.TEST_TRUE( want_row == null and got_row == null, label + " null row" )
			continue

		session.TEST_EQ( want_row.deadzone, got_row.deadzone, label + " deadzone" )
		session.TEST_EQ( want_row.events.size(), got_row.events.size(), label + " events" )

	session.TEST_EQ( _keycode( want_map ), _keycode( got_map ), label + " layer key" )


func _keycode( table:CustomInputMap ) -> Key:
	var row:InputAction = table.actions.get( Plan.ACTION )
	if row == null or row.events.is_empty():
		return KEY_NONE

	var first:InputEvent = row.events[0]
	if first is InputEventKey:
		var key:InputEventKey = first
		return key.keycode

	return KEY_NONE
