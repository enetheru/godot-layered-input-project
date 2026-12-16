@tool
extends TR_Strategy

## One call to each _compose_all. The engine map is left alone.

enum Implementation {
	EXISTING,
	CHUNKED,
	WORKER
}


class Compose extends TR_Case:

	const Plan = preload( "plan.gd" )
	const ResponderTree = preload("uid://ddohfrk1tjl3q")

	var _imp:Implementation

	var _worker:Plan.Worker
	var _chunker:Plan.Chunked

	var _baseline:CustomInputMap
	var _tree:ResponderTree


	func _init( imp:Implementation ) -> void:
		_imp = imp
		match _imp:
			Implementation.CHUNKED: pass
			Implementation.WORKER: pass


	static func _features() -> int:
		return Flags.NEEDS_TREE | Flags.NEEDS_WINDOW


	func _title() -> String:
		match _imp:
			Implementation.EXISTING: return "Existing"
			Implementation.CHUNKED: return "Chunked"
			Implementation.WORKER: return "Worker"
		return "ERROR"


	func _description() -> String:
		match _imp:
			Implementation.EXISTING: return (
				"The run calls [code]_compose_all[/code] once on a fresh table. "
				+ "The queued rebuild is cancelled, so nothing writes the engine." )
			Implementation.CHUNKED: return (
				"The run takes [code]_compose_all[/code] sixteen names at a time. "
				+ "A chunk that finds the two-millisecond slice already spent waits for the next frame, "
				+ "because a deferred call made during the flush would run before the frame continues. "
				+ "The queued rebuild is cancelled, so nothing writes the engine." )
			Implementation.WORKER: return (
				"The run calls [code]_compose_all[/code] once on a [code]WorkerThreadPool[/code] task. "
				+ "The task defers [code]_compose_finished[/code] onto the main thread. "
				+ "The queued rebuild is cancelled, so nothing writes the engine." )
		return "ERROR"


	func _setup() -> int:
		_baseline = CustomInputMap.engine_baseline()
		_tree = ResponderTree.new( Plan.layer_map() )
		_tree._rebuild_scheduled = false
		_tree.effective_map = CustomInputMap.new()
		match _imp:
			Implementation.CHUNKED:
				_chunker = Plan.Chunked.new()
			Implementation.WORKER:
				_worker = Plan.Worker.new()

		return OK


	func _run_test() -> int:
		var dirty:Dictionary[StringName, bool] = {}
		match _imp:
			Implementation.EXISTING:
				Plan.Existing._compose_all( _tree, dirty )
			Implementation.CHUNKED:
				return await _chunker._compose_all( _tree, dirty, session.scene_tree )
			Implementation.WORKER:
				return await _worker._compose_all( _tree, dirty )
		return OK


	func _cleanup() -> int:
		match _imp:
			Implementation.CHUNKED when is_instance_valid(_chunker):
				_chunker.leave()
			Implementation.WORKER when is_instance_valid(_worker):
				var done:Error = _worker.join()
				if done != OK:
					session.TEST_EQ( OK, done, "task finished" )
		Profiler.set_enabled( false )
		return OK


#     ███████ ████████ ██████   █████  ████████ ███████  ██████ ██    ██       #
#     ██         ██    ██   ██ ██   ██    ██    ██      ██       ██  ██        #
#     ███████    ██    ██████  ███████    ██    █████   ██   ███  ████         #
#          ██    ██    ██   ██ ██   ██    ██    ██      ██    ██   ██          #
#     ███████    ██    ██   ██ ██   ██    ██    ███████  ██████    ██          #
func                        ________STRATEGY_________              ()->void:pass


func _title() -> String:
	return "Compose all"


func _description() -> String:
	return (
			"Each child calls one [code]_compose_all[/code] on a fresh table. "
			+ "The queued rebuild is cancelled, so nothing writes the engine."
	)


static func _features() -> int:
	return TR_Case.Flags.NEEDS_TREE | TR_Case.Flags.NEEDS_WINDOW


func _children() -> Array[Dictionary]:
	return [
		{ &"name": "Existing", &"case": Compose.new(Implementation.EXISTING) },
		{ &"name": "Worker", &"case": Compose.new(Implementation.WORKER) },
		{ &"name": "Chunked", &"case": Compose.new(Implementation.CHUNKED) },
	]
