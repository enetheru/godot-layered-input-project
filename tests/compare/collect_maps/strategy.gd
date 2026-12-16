@tool
extends TR_Strategy

## Three walks over one nested tree. Each result is checked against front-first order.

enum Implementation {
	RECURSIVE,
	NON_RECURSIVE,
	NON_RECURSIVE_REVERSE
}


class CollectMaps extends TR_Case:

	const Bench = preload("uid://bwc7mfv3ddgx7")

	const ResponderTree = preload("uid://ddohfrk1tjl3q")
	const Responder = preload("uid://cjpmfrvsqx7jo")

	const _PREFIX:String = "li_collect_"

	var _size:Bench.Size
	var _tree:ResponderTree
	var _width:int = 0
	var _imp:Implementation

	## Earlier branch. Its child sits in front of it, and behind a later sibling.
	var _ui:Responder
	var _title_row:Responder

	## Inactive parent. Its map stays out. Its child still contributes.
	var _silent:Responder
	var _nested:Responder

	## Last child of the root. This map is the front of the list.
	var _menu:Responder


	func _init( imp:Implementation ) -> void:
		_imp = imp
		_size = Bench.Size.LARGE


	static func _features() -> int:
		return Flags.NEEDS_TREE


	func _title() -> String:
		match _imp:
			Implementation.RECURSIVE: return "Recursive"
			Implementation.NON_RECURSIVE: return "NonRecursive"
			Implementation.NON_RECURSIVE_REVERSE: return "NonRecursiveReverse"
		return "ERROR"


	func _description() -> String:
		match _imp:
			Implementation.RECURSIVE:
				return "Parent, then children left to right. The run reverses that list."
			Implementation.NON_RECURSIVE:
				return "The same parent-first walk on a stack. The run reverses that list."
			Implementation.NON_RECURSIVE_REVERSE:
				return "Children from last to first, then the record. The list is already front-first."
		return "ERROR"


	# Same order as the tree's _collect_maps.
	# The stack pops the end, so children go on last to first.
	func _collect_maps2( initial:Responder, out:Array[CustomInputMap] ) -> void:
		var pending:Array[Responder] = [initial]
		while not pending.is_empty():
			var record:Responder = pending.pop_back()
			if record.contributes_map():
				out.append( record.input_map )

			# duplicate: reverse() on children would reorder the stored list.
			var kids:Array[Responder] = record.children.duplicate()
			kids.reverse()
			pending.append_array( kids )


	# Front-first order of _collect_maps.
	# Children from last to first, then the record.
	func _collect_maps3( initial:Responder, out:Array[CustomInputMap] ) -> void:
		var pending:Array[Responder] = [initial]
		var next_child:Array[int] = [initial.children.size() - 1]
		while not pending.is_empty():
			var at:int = pending.size() - 1
			var child_i:int = next_child[at]
			if child_i >= 0:
				next_child[at] = child_i - 1
				var child:Responder = pending[at].children[child_i]
				pending.append( child )
				next_child.append( child.children.size() - 1 )
			else:
				var record:Responder = pending.pop_back()
				next_child.pop_back()
				if record.contributes_map():
					out.append( record.input_map )


	func _setup() -> int:
		_tree = ResponderTree.new()
		_width = Bench.tree_count( _size )
		var born:int = 0

		_ui = Responder.new()
		_ui.input_map = Bench.make_map( "%s%d" % [_PREFIX, born], 1 )
		born += 1
		_title_row = Responder.new()
		_title_row.input_map = Bench.make_map( "%s%d" % [_PREFIX, born], 1 )
		born += 1
		_ui.add_responder( _title_row )
		_tree.root.add_responder( _ui )

		_silent = Responder.new()
		_silent.input_map = Bench.make_map( "%s%d" % [_PREFIX, born], 1 )
		born += 1
		_silent.active = false
		_nested = Responder.new()
		_nested.input_map = Bench.make_map( "%s%d" % [_PREFIX, born], 1 )
		born += 1
		_silent.add_responder( _nested )
		_tree.root.add_responder( _silent )

		for _filler:int in _width:
			var record:Responder = Responder.new()
			record.input_map = Bench.make_map( "%s%d" % [_PREFIX, born], 1 )
			born += 1
			_tree.root.add_responder( record )

		_menu = Responder.new()
		_menu.input_map = Bench.make_map( "%s%d" % [_PREFIX, born], 1 )
		_tree.root.add_responder( _menu )

		# The deferred compose would write these names. The walk only reads the tree.
		_tree._rebuild_scheduled = false
		_tree._full = false
		_tree._patch_names.clear()
		return OK


	func _run_test() -> int:
		var maps:Array[CustomInputMap] = []
		match _imp:
			Implementation.RECURSIVE:
				_tree._collect_maps( _tree.root, maps )
				maps.reverse()
			Implementation.NON_RECURSIVE:
				_collect_maps2( _tree.root, maps )
				maps.reverse()
			Implementation.NON_RECURSIVE_REVERSE:
				_collect_maps3( _tree.root, maps )

		if maps.is_empty():
			session.TEST_TRUE( false, "walk collected a map" )
			return session.runcode

		var nested_at:int = maps.find( _nested.input_map )
		var title_at:int = maps.find( _title_row.input_map )
		var ui_at:int = maps.find( _ui.input_map )
		session.TEST_EQ( _menu.input_map, maps[0], "menu is front" )
		session.TEST_EQ( _tree.root.input_map, maps[maps.size() - 1], "root is back" )
		session.TEST_EQ( -1, maps.find( _silent.input_map ), "silent parent stays out" )
		session.TEST_TRUE(
				nested_at >= 0 and title_at >= 0 and nested_at < title_at,
				"later branch is in front of the earlier one" )
		session.TEST_TRUE(
				title_at >= 0 and ui_at >= 0 and title_at < ui_at,
				"child is in front of its parent" )
		session.TEST_EQ( _width + 5, maps.size(), "every contributor" )
		return OK


	func _cleanup() -> int:
		if _tree != null and ( _tree._rebuild_scheduled or _tree._rebuilding ):
			await _tree.until_rebuilt()

		Bench.erase_owned( _PREFIX )
		Bench.release( _tree )
		_tree = null
		return OK


#     ███████ ████████ ██████   █████  ████████ ███████  ██████ ██    ██       #
#     ██         ██    ██   ██ ██   ██    ██    ██      ██       ██  ██        #
#     ███████    ██    ██████  ███████    ██    █████   ██   ███  ████         #
#          ██    ██    ██   ██ ██   ██    ██    ██      ██    ██   ██          #
#     ███████    ██    ██   ██ ██   ██    ██    ███████  ██████    ██          #
func                        ________STRATEGY_________              ()->void:pass


func _title() -> String:
	return "Collect maps"


func _description() -> String:
	return (
			"Each child walks one nested tree. The last child is the front of the list. "
			+ "An inactive parent stays out, and its child stays in."
	)


static func _features() -> int:
	return TR_Case.Flags.NEEDS_TREE


func _children() -> Array[Dictionary]:
	return [
		{ &"name": "Recursive", &"case": CollectMaps.new(Implementation.RECURSIVE) },
		{ &"name": "NonRecursive", &"case": CollectMaps.new(Implementation.NON_RECURSIVE) },
		{ &"name": "NonRecursiveReverse", &"case": CollectMaps.new(Implementation.NON_RECURSIVE_REVERSE) },
	]
