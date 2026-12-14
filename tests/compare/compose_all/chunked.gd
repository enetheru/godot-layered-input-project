@tool
extends TR_Case

## The baseline loop in _compose_all, sixteen names at a time. A chunk that finds the slice spent waits for the next frame.

const Plan = preload( "plan.gd" )

const CHUNK:int = 16
const SLICE_USEC:int = 2000

const _PHASE_LAYER:int = 0
const _PHASE_BASELINE:int = 1
const _PHASE_RELEASE:int = 2
const _PHASE_DONE:int = 3

var _baseline:CustomInputMap
var _layer:CustomInputMap
var _layer_names:Array[StringName] = []
var _baseline_names:Array[StringName] = []
var _table:CustomInputMap
var _claimed:Dictionary[StringName, bool] = {}
var _dirty:Dictionary[StringName, bool] = {}
var _phase:int = _PHASE_LAYER
var _index:int = 0
var _frame_origin:int = 0

signal _compose_finished


func _title() -> String:
	return "Chunked"


func _description() -> String:
	return (
			"The baseline loop in [code]_compose_all[/code] is taken sixteen names at a time, each group a deferred chunk. "
			+ "A chunk that finds the two-millisecond slice already spent waits for the next frame, "
			+ "because a deferred call made during the flush would run before the frame continues. "
			+ "Nothing writes the engine."
	)


static func _features() -> int:
	return Flags.NEEDS_TREE | Flags.NEEDS_WINDOW


func _setup() -> int:
	_baseline = CustomInputMap.engine_baseline()
	return OK


func _run_test() -> int:
	if session.scene_tree == null:
		session.TEST_TRUE( false, "no SceneTree" )
		return ERR_UNCONFIGURED

	_layer = Plan.layer_map()
	_layer_names = _layer.actions.keys()
	_baseline_names = _baseline.actions.keys()
	_table = CustomInputMap.new()
	_claimed = {}
	_dirty = {}
	_phase = _PHASE_LAYER
	_index = 0
	_arm_frame()
	await _compose_finished

	_expect( _table )
	return session.runcode


# The flush walks messages added while it is running, so call_deferred stays in this frame.
# process_frame has already been emitted by then, so the next one is the next frame.
func _chunk() -> void:
	var elapsed:int = Time.get_ticks_usec() - _frame_origin
	if elapsed >= SLICE_USEC:
		var _bound:Error = session.scene_tree.process_frame.connect( _arm_frame, CONNECT_ONE_SHOT ) as Error
		return
	if _phase == _PHASE_LAYER:
		_project_chunk( _layer_names, _layer, false )
	elif _phase == _PHASE_BASELINE:
		_project_chunk( _baseline_names, _baseline, true )
	elif _phase == _PHASE_RELEASE:
		_release_unclaimed()
		_phase = _PHASE_DONE
	if _phase == _PHASE_DONE:
		_compose_finished.emit()
		return
	_chunk.call_deferred()


func _arm_frame() -> void:
	_frame_origin = Time.get_ticks_usec()
	_chunk.call_deferred()


func _project_chunk( names:Array[StringName], source:CustomInputMap, share:bool ) -> void:
	var end:int = mini( _index + CHUNK, names.size() )
	while _index < end:
		var action_name:StringName = names[ _index ]
		_index += 1
		if _claimed.has( action_name ):
			continue
		_claimed[ action_name ] = true
		if _table.project_action( action_name, source.actions[action_name], share, true ):
			_dirty[ action_name ] = true
	if _index < names.size():
		return
	_index = 0
	_phase += 1


func _release_unclaimed() -> void:
	if _table.actions.size() == _claimed.size():
		return
	var present:Array[StringName] = _table.actions.keys()
	for action_name:StringName in present:
		if _claimed.has( action_name ):
			continue
		@warning_ignore("return_value_discarded")
		_table.actions.erase( action_name )
		_dirty[ action_name ] = true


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
