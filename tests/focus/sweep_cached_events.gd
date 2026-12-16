@tool
extends TR_Case

## One [code]sweep_cached_events[/code] over a stock-sized cache plus freed rows.

## How many cached rows are freed before the run, so the sweep has entries to drop.
const _DEAD_COUNT:int = 16

## Map that fills the cache during setup.
var _map:CustomInputMap

## Rows kept alive, so their cache entries have to survive the sweep.
var _live:Array[InputAction] = []

## Instance ids of rows released before the run.
var _dead_ids:Array[int] = []


func _title() -> String:
	return "Sweep cache"


func _description() -> String:
	return (
			"[b][code]sweep_cached_events[/code].[/b] "
			+ "Setup caches one copy per stock name and keeps those rows alive, then caches sixteen more rows and releases them. "
			+ "The run calls [code]sweep_cached_events[/code] once."
			+ "[br][br]"
			+ "[b]Why this function.[/b] Every rebuild walks the static event cache before it composes. "
			+ "The walk drops a copy whose source row has been freed. "
			+ "A copy whose row is still alive stays."
			+ "[br][br]"
			+ "[b]Locked.[/b] Every live row is still cached. Every released row is gone."
	)


func _setup() -> int:
	var count:int = CustomInputMap.engine_baseline().actions.size()
	if count <= 1:
		session.TEST_TRUE( false, "stock table" )
		return ERR_UNCONFIGURED

	_map = CustomInputMap.new()
	_live = _make_rows( count )
	for row:InputAction in _live:
		var _copied:Array[InputEvent] = _map._cached_events( row )

	# The last assignment is cleared below. Earlier rows lose their only reference when the local is reused.
	var gone:InputAction = null
	for _index:int in _DEAD_COUNT:
		gone = _make_rows( 1 )[0]
		var _copied:Array[InputEvent] = _map._cached_events( gone )
		_dead_ids.append( gone.get_instance_id() )
	gone = null
	return OK


func _run_test() -> int:
	CustomInputMap.sweep_cached_events()
	return OK


func _cleanup() -> int:
	var live_kept:int = 0
	for row:InputAction in _live:
		if CustomInputMap._dup_events.has( row.get_instance_id() ):
			live_kept += 1
	var dead_left:int = 0
	for id:int in _dead_ids:
		if CustomInputMap._dup_events.has( id ):
			dead_left += 1
	session.TEST_EQ( _live.size(), live_kept, "live rows stay" )
	session.TEST_EQ( 0, dead_left, "dead rows drop" )
	for row:InputAction in _live:
		@warning_ignore( "return_value_discarded" )
		CustomInputMap._dup_events.erase( row.get_instance_id() )
	_live.clear()
	_dead_ids.clear()
	_map = null
	return session.runcode


func _make_rows( count:int ) -> Array[InputAction]:
	var rows:Array[InputAction] = []
	for _index:int in count:
		var event:InputEventKey = InputEventKey.new()
		event.keycode = KEY_A
		event.pressed = true
		var evs:Array[InputEvent] = []
		evs.append( event )
		# false: a composed row does not notify the resource system during construction.
		rows.append( InputAction.new( InputAction.DEFAULT_DEADZONE, evs, false ) )
	return rows
