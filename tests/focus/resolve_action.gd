@tool
extends TR_Case

## [code]resolve_action[/code] once per stock row, onto an empty table.

## Engine baseline. Each row is the source of one resolve call.
var _source:CustomInputMap

## Empty table the run fills.
var _dest:CustomInputMap

## Stock names, in call order. The run does not look them up.
var _names:Array[StringName] = []

## Source row for each name. A null entry is a placeholder.
var _rows:Array[InputAction] = []


func _title() -> String:
	return "Resolve action"


func _description() -> String:
	return (
			"[b]Cold [code]resolve_action[/code].[/b] "
			+ "Setup reads the engine baseline and leaves the destination empty. "
			+ "The run calls [code]resolve_action[/code] once per stock name, with a fresh table and gameplay copies."
			+ "[br][br]"
			+ "[b]Why this function.[/b] Every compose pays this call for every name. "
			+ "A cold call caches duplicates of the source events and stores a new row. "
			+ "A later compose with the same objects returns before that allocation."
			+ "[br][br]"
			+ "[b]Locked.[/b] Every stock name changes the destination. "
			+ "The destination has one row per stock name."
	)


func _setup() -> int:
	_source = CustomInputMap.engine_baseline()
	if _source.actions.size() <= 1:
		session.TEST_TRUE( false, "stock table" )
		return ERR_UNCONFIGURED

	_dest = CustomInputMap.new()
	for action_name:StringName in _source.actions:
		_names.append( action_name )
		_rows.append( _source.actions[action_name] )
	return OK


func _run_test() -> int:
	for index:int in _names.size():
		# false, true: gameplay copies, and the empty table makes every name a cold write.
		@warning_ignore( "return_value_discarded" )
		_dest.resolve_action( _names[index], _rows[index], false, true )
	return OK


func _cleanup() -> int:
	if _dest != null:
		session.TEST_EQ( _names.size(), _dest.actions.size(), "resolved table" )
		var stored:int = 0
		for index:int in _names.size():
			var action_name:StringName = _names[index]
			if not _dest.actions.has( action_name ):
				continue
			var source_row:InputAction = _rows[index]
			var stored_row:InputAction = _dest.actions[action_name]
			if source_row == null:
				if stored_row == null:
					stored += 1
			elif stored_row != null and stored_row != source_row:
				stored += 1
		session.TEST_EQ( _names.size(), stored, "cold rows" )
	for row:InputAction in _rows:
		if row == null:
			continue
		@warning_ignore( "return_value_discarded" )
		CustomInputMap._dup_events.erase( row.get_instance_id() )
	_names.clear()
	_rows.clear()
	_source = null
	_dest = null
	return session.runcode
