extends TR_Strategy

## Three walks over one nested tree. Each result is checked against front-first order.

const Bench = preload("uid://bwc7mfv3ddgx7")

enum Implementation {
	RECURSIVE,
	NON_RECURSIVE
}


class CollectMaps extends TR_Case:

	const Bench = preload("uid://bwc7mfv3ddgx7")

	const ResponderTree = preload("uid://ddohfrk1tjl3q")
	const Responder = preload("uid://cjpmfrvsqx7jo")

	const _PREFIX:String = "li_collect_"

	var _size:int
	var _depth:int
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


	func _init( imp:Implementation, size:int, depth:int ) -> void:
		_imp = imp
		_size = size
		_depth = depth


	static func _features() -> int:
		return Flags.NEEDS_TREE


	func _title() -> String:
		match _imp:
			Implementation.RECURSIVE: return "Recursive"
			Implementation.NON_RECURSIVE: return "NonRecursive"
		return "ERROR"


	func _description() -> String:
		match _imp:
			Implementation.RECURSIVE:
				return "Parent, then children left to right. The run reverses that list."
			Implementation.NON_RECURSIVE:
				return "The same parent-first walk on a stack. The run reverses that list."
		return "ERROR"


	# Parent, then children left to right.
	# A leaf is appended here. The call is only for a record that has children.
	func _collect_maps( record:Responder, out:Array[CustomInputMap] ) -> void:
		if is_instance_valid( record.input_map ) and record.active:
			out.append( record.input_map )

		for child:Responder in record.children:
			# avoid a recursive call if the child has no children.
			if child.children.is_empty():
				if is_instance_valid( child.input_map ) and child.active:
					out.append( child.input_map )
			else:
				_collect_maps( child, out )


	# Same order as _collect_maps. The cursor walks off the end.
	# An empty child list does not touch the cursor.
	func _collect_maps2( initial:Responder, out:Array[CustomInputMap] ) -> void:
		var pending:Array[Responder] = [initial]
		var n:int = 1
		while n > 0:
			n -= 1
			var record:Responder = pending[n]
			if is_instance_valid( record.input_map ) and record.active:
				out.append( record.input_map )

			var kids:Array[Responder] = record.children
			if kids.is_empty():
				continue

			# The slot at n is spent. Resize drops it so the children land on the cursor.
			# reverse() on children would reorder the stored list.
			if pending.resize( n ) != OK:
				return
			var rev:Array[Responder] = kids.duplicate()
			rev.reverse()
			pending.append_array( rev )
			n = pending.size()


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

		# Each wide slot is a chain of _depth records.
		for _filler:int in _width:
			var parent:Responder = _tree.root
			for _level:int in _depth:
				var record:Responder = Responder.new()
				record.input_map = Bench.make_map( "%s%d" % [_PREFIX, born], 1 )
				born += 1
				parent.add_responder( record )
				parent = record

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
				_collect_maps( _tree.root, maps )
				maps.reverse()
			Implementation.NON_RECURSIVE:
				_collect_maps2( _tree.root, maps )
				maps.reverse()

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
		session.TEST_EQ( _width * _depth + 5, maps.size(), "every contributor" )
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
		{ &"name": "Recursive", &"case": CollectMaps.new(Implementation.RECURSIVE, Bench.Size.LARGE, Bench.TREE_MED) },
		{ &"name": "NonRecursive", &"case": CollectMaps.new(Implementation.NON_RECURSIVE, Bench.Size.LARGE, Bench.TREE_MED) },
	]
