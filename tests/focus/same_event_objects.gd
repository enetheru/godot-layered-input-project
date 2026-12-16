@tool
extends TR_Case

## [code]_same_event_objects[/code] once per stock row that holds events.

## Receiver for the instance call. The compare reads only its arguments.
var _map:CustomInputMap

## Stock rows that hold at least one event.
var _rows:Array[InputAction] = []

## Same object references as each row, built before the run.
var _held:Array[_HeldEvents] = []


## Typed list so the run can pass [member events] without converting a Variant.
class _HeldEvents:
	var events:Array[InputEvent] = []


func _title() -> String:
	return "Same events"


func _description() -> String:
	return (
			"[b][code]_same_event_objects[/code].[/b] "
			+ "Setup keeps each stock row that has events, and a second list of those same event objects. "
			+ "The run calls [code]_same_event_objects[/code] once per row."
			+ "[br][br]"
			+ "[b]Why this function.[/b] Project and the engine write both ask this before they allocate or replace a row. "
			+ "A match leaves the stored row in place. "
			+ "The stock table pays one compare per name that has events."
			+ "[br][br]"
			+ "[b]Locked.[/b] Every prepared row matches."
	)


func _setup() -> int:
	_map = CustomInputMap.new()
	var baseline:CustomInputMap = CustomInputMap.engine_baseline()
	for action_name:StringName in baseline.actions:
		var row:InputAction = baseline.actions[action_name]
		if row == null or row.events.is_empty():
			continue
		var held:_HeldEvents = _HeldEvents.new()
		held.events.assign( row.events )
		_rows.append( row )
		_held.append( held )

	if _rows.is_empty():
		session.TEST_TRUE( false, "stock events" )
		return ERR_UNCONFIGURED
	return OK


func _run_test() -> int:
	for index:int in _rows.size():
		@warning_ignore( "return_value_discarded" )
		_map._same_event_objects( _rows[index].events, _held[index].events )
	return OK


func _cleanup() -> int:
	var matched:int = 0
	for index:int in _rows.size():
		if _map._same_event_objects( _rows[index].events, _held[index].events ):
			matched += 1
	session.TEST_EQ( _rows.size(), matched, "same objects" )
	_rows.clear()
	_held.clear()
	_map = null
	return session.runcode
