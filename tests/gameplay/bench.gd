extends RefCounted

## Sizes and the live tree shared by the gameplay strategies.
##
## A map size is how many actions the responder contributes.
## A tree size is how many listening children stand under the root.

const Responder = preload( "uid://cjpmfrvsqx7jo" )
const ResponderTree = preload( "uid://ddohfrk1tjl3q" )

enum Size { SMALL, MED, LARGE }
enum Depth { SMALL, MED, LARGE }
enum Place { ROOT, MID, LEAF }

## Actions on a small, medium, or large map.
const MAP_SMALL:int = 4
const MAP_MED:int = 16
const MAP_LARGE:int = 64

## Listening children in a small, medium, or large tree.
const TREE_SMALL:int = 8
const TREE_MED:int = 32
const TREE_LARGE:int = 128

## Filler actions on each level of the modify tree, beside the one binding under test.
const FILL:int = 8

## The one binding [code]modify_action[/code] rebinds.
const BIND:StringName = &"li_game_mod_bind"

const ADD_PREFIX:String = "li_game_add_"
const REMOVE_PREFIX:String = "li_game_remove_"
const ACTIVE_PREFIX:String = "li_game_active_"
const SWAP_PREFIX:String = "li_game_swap_"
const MOD_PREFIX:String = "li_game_mod_"
const HOST_PREFIX:String = "li_game_host_"
const FIRST_PREFIX:String = "li_game_first_"


static func map_count( size:Size ) -> int:
	match size:
		Size.SMALL: return MAP_SMALL
		Size.MED: return MAP_MED
		_: return MAP_LARGE


static func tree_count( size:Size ) -> int:
	match size:
		Size.SMALL: return TREE_SMALL
		Size.MED: return TREE_MED
		_: return TREE_LARGE


static func first_name( prefix:String ) -> StringName:
	return StringName( "%s0" % prefix )


static func make_map( prefix:String, count:int, key:Key = KEY_A ) -> CustomInputMap:
	var map:CustomInputMap = CustomInputMap.new()
	for index:int in count:
		var _row:InputAction = map.add_action(
				StringName( "%s%d" % [prefix, index] ),
				InputAction.DEFAULT_DEADZONE,
				_events( key ) )
	return map


static func key_event( key:Key ) -> InputEventKey:
	var event:InputEventKey = InputEventKey.new()
	event.keycode = key
	event.pressed = true
	return event


static func keycode_of( map:CustomInputMap, action:StringName ) -> Key:
	if map == null or not map.actions.has( action ):
		return KEY_NONE
	var row:InputAction = map.actions[action]
	if row == null or row.events.is_empty():
		return KEY_NONE
	var first:InputEvent = row.events[0]
	if first is InputEventKey:
		var key:InputEventKey = first
		return key.keycode
	return KEY_NONE


static func make_host( scene_tree:SceneTree ) -> SubViewport:
	var made:SubViewport = SubViewport.new()
	made.name = "GameplayHost"
	made.disable_3d = true
	made.size = Vector2i( 2, 2 )
	made.handle_input_locally = true
	made.render_target_update_mode = SubViewport.UPDATE_DISABLED
	made.process_mode = Node.PROCESS_MODE_ALWAYS
	scene_tree.root.add_child( made )
	return made


## Drop parent and tree pointers. A linked branch keeps itself alive in a cycle.
static func release( tree:ResponderTree ) -> void:
	if tree == null or tree.root == null:
		return
	var pending:Array[Responder] = [tree.root]
	var index:int = 0
	while index < pending.size():
		var record:Responder = pending[index]
		index += 1
		for child:Responder in record.children:
			pending.append( child )
	for record:Responder in pending:
		record.parent = null
		record._tree = null
		record.children.clear()


## Erase engine names this folder added. The copy is taken first so erase can run inside the scan.
static func erase_owned( prefix:String ) -> void:
	var owned:Array[StringName] = []
	for action_name:StringName in InputMap.get_actions():
		if String( action_name ).begins_with( prefix ):
			owned.append( action_name )
	for action_name:StringName in owned:
		InputMap.erase_action( action_name )


static func _events( key:Key ) -> Array[InputEvent]:
	var evs:Array[InputEvent] = []
	evs.append( key_event( key ) )
	return evs
