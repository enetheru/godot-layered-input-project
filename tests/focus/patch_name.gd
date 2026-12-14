@tool
extends "../responder_tree/fixture.gd"

## A responder added after the cold settle patches one name.

func _title() -> String:
	return "Patch name"


func _description() -> String:
	return (
			"[b]New name after the settle.[/b] Setup settles the root on "
			+ "[code]li_focus_attack[/code] / [code]A[/code]. "
			+ "The run adds one child whose map is [code]li_focus_menu[/code] / [code]M[/code]. "
			+ "Linking that child notes the names it contributes and queues a patch of those names."
			+ "[br][br]"
			+ "[b]Why this case.[/b] The table already holds the baseline and the attack row. "
			+ "The patch owns [code]li_focus_menu[/code], so the compose rewrites that name. "
			+ "The attack row and the baseline rows stay, because this compose is the narrow write a link performs after the cold fill."
			+ "[br][br]"
			+ "[b]Locked.[/b] [code]rebuild_finished[/code] fires once. "
			+ "The menu key is [code]M[/code]. The attack key stays [code]A[/code]."
	)


func _setup() -> int:
	_tree( _action_map( &"li_focus_attack", KEY_A ) )
	await tree.until_rebuilt()
	return OK


func _run_test() -> int:
	var hits:Array[int] = [0]
	var on_rebuilt:Callable = func() -> void:
		hits[0] += 1
	var _bound:Error = tree.rebuild_finished.connect( on_rebuilt ) as Error
	# The root is already on the tree, so this line builds the record the case will link.
	var child:Responder = Responder.new()
	child.input_map = _action_map( &"li_focus_menu", KEY_M )
	tree.root.add_responder( child )
	await tree.until_rebuilt()

	var table:CustomInputMap = tree.effective_map
	session.TEST_EQ( 1, hits[0], "one patch" )
	session.TEST_EQ( KEY_M, _keycode_of( table, &"li_focus_menu" ), "menu key" )
	session.TEST_EQ( KEY_A, _keycode_of( table, &"li_focus_attack" ), "attack stays" )
	return session.runcode
