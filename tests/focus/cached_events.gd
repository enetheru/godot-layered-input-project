@tool
extends TR_Case

## Cold [code]_cached_events[/code] once per stock-sized row.

## Map that owns the cache calls. The cache itself is static.
var _map:CustomInputMap

## Rows whose event lists the run copies for the first time.
var _rows:Array[InputAction] = []


func _title() -> String:
	return "Cached events"


func _description() -> String:
	return (
			"[b]Cold [code]_cached_events[/code].[/b] "
			+ "Setup builds one fresh row per stock name, each with one key, and leaves the event cache empty of those rows. "
			+ "The run calls [code]_cached_events[/code] once per row."
			+ "[br][br]"
			+ "[b]Why this function.[/b] A gameplay resolve stores duplicates, and the first call for a row builds them. "
			+ "The copy stays while that row still holds the same event objects. "
			+ "A later resolve of the same row returns the stored copy."
			+ "[br][br]"
			+ "[b]Locked.[/b] Every row receives a copy the same length as its events. "
			+ "The cache holds the first row."
	)


func _setup() -> int:
	var count:int = CustomInputMap.engine_baseline().actions.size()
	if count <= 1:
		session.TEST_TRUE( false, "stock table" )
		return ERR_UNCONFIGURED

	_map = CustomInputMap.new()
	_rows = _make_rows( count )
	return OK


func _run_test() -> int:
	for row:InputAction in _rows:
		@warning_ignore( "return_value_discarded" )
		_map._cached_events( row )
	return OK


func _cleanup() -> int:
	var copied_rows:int = 0
	for row:InputAction in _rows:
		var id:int = row.get_instance_id()
		if not CustomInputMap._dup_events.has( id ):
			continue
		var entry:Dictionary = CustomInputMap._dup_events[id]
		var copied:Array[InputEvent] = []
		# The cache stores the copy as a Variant. The check only needs its length.
		@warning_ignore( "unsafe_call_argument" )
		copied.assign( entry[&"events"] )
		if copied.size() == row.events.size():
			copied_rows += 1
	session.TEST_EQ( _rows.size(), copied_rows, "cold copies" )
	for row:InputAction in _rows:
		@warning_ignore( "return_value_discarded" )
		CustomInputMap._dup_events.erase( row.get_instance_id() )
	_rows.clear()
	_map = null
	return session.runcode


## One key each, so the copy cost is the call and the duplicate, at the width of the stock table.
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
