extends RefCounted

## The one layer name the compare cases add on top of the stock baseline.

const ACTION:StringName = &"li_compare_attack"


static func layer_map() -> CustomInputMap:
	var map:CustomInputMap = CustomInputMap.new()
	var event:InputEventKey = InputEventKey.new()
	event.keycode = KEY_A
	event.pressed = true
	var _row:InputAction = map.add_action( ACTION, 0.2, [event] )
	return map


#          ███████ ██   ██ ██ ███████ ████████ ██ ███    ██  ██████            #
#          ██       ██ ██  ██ ██         ██    ██ ████   ██ ██                 #
#          █████     ███   ██ ███████    ██    ██ ██ ██  ██ ██   ███           #
#          ██       ██ ██  ██      ██    ██    ██ ██  ██ ██ ██    ██           #
#          ███████ ██   ██ ██ ███████    ██    ██ ██   ████  ██████            #
func                        ________EXISTING_________              ()->void:pass

class Existing extends RefCounted:
	const ResponderTree = preload("uid://ddohfrk1tjl3q")

	## One pass over the layers, then the startup map, on the caller.
	static func _compose_all(
			tree:ResponderTree,
			dirty:Dictionary[StringName, bool] ) -> void:
		var claimed:Dictionary[StringName, bool] = {}
		var filling:bool = tree.effective_map.actions.is_empty()
		var layers:Array[CustomInputMap] = []
		tree._collect_maps( tree.root, layers )
		layers.reverse()
		for layer:CustomInputMap in layers:
			# Stock and the startup engine map are the rows a later compose must not copy.
			var share:bool = (
					layer == ResponderTree.DefaultInputMap
					or layer == CustomInputMap.engine_baseline() )
			for action_name:StringName in layer.actions:
				if claimed.has( action_name ):
					continue

				claimed[action_name] = true
				var layer_row:InputAction = layer.actions[action_name]
				if tree.effective_map.resolve_action( action_name,
							layer_row, share, filling ):
					dirty[action_name] = true

		var baseline:CustomInputMap = CustomInputMap.engine_baseline()
		for action_name:StringName in baseline.actions:
			if claimed.has( action_name ):
				continue

			claimed[action_name] = true
			var baseline_row:InputAction = baseline.actions[action_name]
			if tree.effective_map.resolve_action( action_name,
						baseline_row, true, filling ):
				dirty[action_name] = true

		if tree.effective_map.actions.size() == claimed.size():
			return

		var present:Array[StringName] = tree.effective_map.actions.keys()
		for action_name:StringName in present:
			if claimed.has( action_name ):
				continue

			@warning_ignore("return_value_discarded")
			tree.effective_map.actions.erase( action_name )
			dirty[action_name] = true


#             ██     ██  ██████  ██████  ██   ██ ███████ ██████                #
#             ██     ██ ██    ██ ██   ██ ██  ██  ██      ██   ██               #
#             ██  █  ██ ██    ██ ██████  █████   █████   ██████                #
#             ██ ███ ██ ██    ██ ██   ██ ██  ██  ██      ██   ██               #
#              ███ ███   ██████  ██   ██ ██   ██ ███████ ██   ██               #
func                        __________WORKER_________              ()->void:pass

class Worker extends RefCounted:

	const ResponderTree = preload("uid://ddohfrk1tjl3q")

	const TASK_NAME:String = "compose_all"

	signal _compose_finished

	var _task_id:int = -1


	## The same pass, on a pool task named compose_all.
	func _compose_all(
			tree:ResponderTree,
			dirty:Dictionary[StringName, bool] ) -> Error:
		_task_id = WorkerThreadPool.add_task(
				_work.bind( tree, dirty ), false, TASK_NAME )
		if _task_id < 0:
			return ERR_CANT_CREATE

		await _compose_finished
		return join()


	func join() -> Error:
		var task_id:int = _task_id
		if task_id < 0:
			return OK

		_task_id = -1
		return WorkerThreadPool.wait_for_task_completion( task_id )


	func _work(
				tree:ResponderTree,
				dirty:Dictionary[StringName, bool] ) -> void:
		var claimed:Dictionary[StringName, bool] = {}
		var filling:bool = tree.effective_map.actions.is_empty()
		var layers:Array[CustomInputMap] = []
		tree._collect_maps( tree.root, layers )
		layers.reverse()
		for layer:CustomInputMap in layers:
			# Stock and the startup engine map are the rows a later compose must not copy.
			var share:bool = (
					layer == ResponderTree.DefaultInputMap
					or layer == CustomInputMap.engine_baseline() )
			for action_name:StringName in layer.actions:
				if claimed.has( action_name ):
					continue

				claimed[action_name] = true
				var layer_row:InputAction = layer.actions[action_name]
				if tree.effective_map.resolve_action( action_name,
							layer_row, share, filling ):
					dirty[action_name] = true

		var baseline:CustomInputMap = CustomInputMap.engine_baseline()
		for action_name:StringName in baseline.actions:
			if claimed.has( action_name ):
				continue

			claimed[action_name] = true
			var baseline_row:InputAction = baseline.actions[action_name]
			if tree.effective_map.resolve_action( action_name,
						baseline_row, true, filling ):
				dirty[action_name] = true

		if tree.effective_map.actions.size() != claimed.size():
			var present:Array[StringName] = tree.effective_map.actions.keys()
			for action_name:StringName in present:
				if claimed.has( action_name ):
					continue

				@warning_ignore("return_value_discarded")
				tree.effective_map.actions.erase( action_name )
				dirty[action_name] = true

		# The task is not the main thread, so the signal is posted onto it.
		_compose_finished.emit.call_deferred()


#          ██████ ██   ██ ██    ██ ███    ██ ██   ██ ███████ ██████            #
#         ██      ██   ██ ██    ██ ████   ██ ██  ██  ██      ██   ██           #
#         ██      ███████ ██    ██ ██ ██  ██ █████   █████   ██   ██           #
#         ██      ██   ██ ██    ██ ██  ██ ██ ██  ██  ██      ██   ██           #
#          ██████ ██   ██  ██████  ██   ████ ██   ██ ███████ ██████            #
func                        _________CHUNKED_________              ()->void:pass

class Chunked extends RefCounted:

	const ResponderTree = preload("uid://ddohfrk1tjl3q")

	const CHUNK:int = 16
	const SLICE_USEC:int = 2000

	const _PHASE_LAYER:int = 0
	const _PHASE_BASELINE:int = 1
	const _PHASE_RELEASE:int = 2
	const _PHASE_DONE:int = 3

	signal _compose_finished

	var _tree:ResponderTree
	var _dirty:Dictionary[StringName, bool] = {}
	var _scene_tree:SceneTree
	var _baseline:CustomInputMap
	var _layers:Array[CustomInputMap] = []
	var _source:CustomInputMap
	var _names:Array[StringName] = []
	var _claimed:Dictionary[StringName, bool] = {}
	var _layer_at:int = 0
	var _index:int = 0
	var _phase:int = _PHASE_LAYER
	var _frame_origin:int = 0
	var _share:bool = false
	var _filling:bool = false
	var _error:Error = OK


	## The same pass, sixteen names at a time.
	func _compose_all(
			tree:ResponderTree,
			dirty:Dictionary[StringName, bool],
			scene_tree:SceneTree ) -> Error:
		if scene_tree == null:
			return ERR_UNCONFIGURED

		_tree = tree
		_dirty = dirty
		_scene_tree = scene_tree
		_baseline = CustomInputMap.engine_baseline()
		_filling = tree.effective_map.actions.is_empty()
		_claimed = {}
		_layers = []
		tree._collect_maps( tree.root, _layers )
		_layers.reverse()
		_layer_at = 0
		_index = 0
		_names = []
		_phase = _PHASE_LAYER
		_error = OK
		_arm_frame()
		await _compose_finished
		return _error


	func leave() -> void:
		if _scene_tree == null:
			return
		if not _scene_tree.process_frame.is_connected( _arm_frame ):
			return

		_scene_tree.process_frame.disconnect( _arm_frame )


	func _arm_frame() -> void:
		_frame_origin = Time.get_ticks_usec()
		_chunk.call_deferred()


	# The flush walks messages added while it is running, so call_deferred stays in this frame.
	# process_frame has already been emitted by then, so the next one is the next frame.
	func _chunk() -> void:
		var elapsed:int = Time.get_ticks_usec() - _frame_origin
		if elapsed >= SLICE_USEC:
			var bound:Error = _scene_tree.process_frame.connect(
					_arm_frame, CONNECT_ONE_SHOT ) as Error
			if bound != OK:
				_error = bound
				_compose_finished.emit()
			return

		if _phase == _PHASE_RELEASE:
			if _tree.effective_map.actions.size() != _claimed.size():
				var present:Array[StringName] = _tree.effective_map.actions.keys()
				for action_name:StringName in present:
					if _claimed.has( action_name ):
						continue

					@warning_ignore("return_value_discarded")
					_tree.effective_map.actions.erase( action_name )
					_dirty[action_name] = true

			_phase = _PHASE_DONE
		elif _phase < _PHASE_RELEASE:
			if _names.is_empty() and _phase == _PHASE_LAYER:
				if _layer_at >= _layers.size():
					_phase = _PHASE_BASELINE
				else:
					var layer:CustomInputMap = _layers[_layer_at]
					_layer_at += 1
					_source = layer
					_share = (
							layer == ResponderTree.DefaultInputMap
							or layer == CustomInputMap.engine_baseline() )
					_names = layer.actions.keys()
					_index = 0

			if _names.is_empty() and _phase == _PHASE_BASELINE:
				_source = _baseline
				_share = true
				_names = _baseline.actions.keys()
				_index = 0
				if _names.is_empty():
					_phase = _PHASE_RELEASE

			if not _names.is_empty():
				var end:int = mini( _index + CHUNK, _names.size() )
				while _index < end:
					var action_name:StringName = _names[_index]
					_index += 1
					if _claimed.has( action_name ):
						continue

					_claimed[action_name] = true
					var row:InputAction = _source.actions[action_name]
					if _tree.effective_map.resolve_action(
							action_name, row, _share, _filling ):
						_dirty[action_name] = true

				if _index >= _names.size():
					_names = []
					_index = 0
					if _phase == _PHASE_BASELINE:
						_phase = _PHASE_RELEASE

		if _phase == _PHASE_DONE:
			_compose_finished.emit()
			return

		_chunk.call_deferred()
