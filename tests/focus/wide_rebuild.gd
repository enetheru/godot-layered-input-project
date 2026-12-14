@tool
extends "../responder_tree/fixture.gd"

## A full rebuild of thirty-two responders composes the same stock table.

const WIDE_COUNT:int = 32


func _title() -> String:
	return "Wide rebuild"


func _description() -> String:
	return (
			"[b]Full compose of a wide tree.[/b] Setup links thirty-two responders under the default root map. "
			+ "Each has an unhandled callable and no map, so each one joins the walk and contributes no rows. "
			+ "That settle finishes before the run. The run calls [code]request_rebuild[/code] and waits."
			+ "[br][br]"
			+ "[b]Why this case.[/b] The second compose visits every child while it collects maps, then writes the stock table again. "
			+ "The walk arrays stay as the adds built them, because a full map rebuild leaves the walks alone. "
			+ "The width here is the tree. [code]Wide pass[/code] is the same width on a dispatch, and [code]Full again[/code] is this compose with a single layer row."
			+ "[br][br]"
			+ "[b]Locked.[/b] [code]rebuild_finished[/code] fires once. "
			+ "The unhandled walk still holds thirty-two records. "
			+ "The effective table has the same action count it had before the rebuild."
	)


func _setup() -> int:
	_tree()
	var quiet:Callable = func( _ev:InputEvent ) -> void:
		pass
	for _index:int in WIDE_COUNT:
		# The root is already on the tree, so this line builds the record the case will link.
		var record:Responder = Responder.new()
		record._unhandled_input = quiet
		tree.root.add_responder( record )

	await tree.until_rebuilt()
	return OK


func _run_test() -> int:
	var hits:Array[int] = [0]
	var on_rebuilt:Callable = func() -> void:
		hits[0] += 1
	var _bound:Error = tree.rebuild_finished.connect( on_rebuilt ) as Error
	var before:int = tree.effective_map.actions.size()
	tree.request_rebuild()
	await tree.until_rebuilt()

	var walk:Array[Responder] = tree.unhandled_input_walk
	session.TEST_EQ( 1, hits[0], "one full rebuild" )
	session.TEST_EQ( WIDE_COUNT, walk.size(), "wide walk stays" )
	session.TEST_EQ( before, tree.effective_map.actions.size(), "stock table stays" )
	return session.runcode
