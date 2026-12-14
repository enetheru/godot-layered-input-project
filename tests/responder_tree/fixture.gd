@tool
@abstract
extends TR_Case

##[codeblock lang=text]
##│ ___ _     _
##│| __(_)_ _| |_ _  _ _ _ ___
##│| _|| \ \ /  _| || | '_/ -_)
##│|_| |_/_\_\\__|\_,_|_| \___|
##╰──────────────────────────────
##[/codeblock]Records, walks, and the viewport host shared by the responder-tree cases.

const Responder = preload("uid://cjpmfrvsqx7jo")
const ResponderTree = preload("uid://ddohfrk1tjl3q")


# ██████  ██████   ██████  ██████  ███████ ██████  ████████ ██ ███████ ███████ #
# ██   ██ ██   ██ ██    ██ ██   ██ ██      ██   ██    ██    ██ ██      ██      #
# ██████  ██████  ██    ██ ██████  █████   ██████     ██    ██ █████   ███████ #
# ██      ██   ██ ██    ██ ██      ██      ██   ██    ██    ██ ██           ██ #
# ██      ██   ██  ██████  ██      ███████ ██   ██    ██    ██ ███████ ███████ #
func                        ________PROPERTIES_______              ()->void:pass

var _snapshot:CustomInputMap
var _open:Array[ResponderTree] = []
var tree:ResponderTree
var host:SubViewport


#      ██████  ██    ██ ███████ ██████  ██████  ██ ██████  ███████ ███████     #
#     ██    ██ ██    ██ ██      ██   ██ ██   ██ ██ ██   ██ ██      ██          #
#     ██    ██ ██    ██ █████   ██████  ██████  ██ ██   ██ █████   ███████     #
#     ██    ██  ██  ██  ██      ██   ██ ██   ██ ██ ██   ██ ██           ██     #
#      ██████    ████   ███████ ██   ██ ██   ██ ██ ██████  ███████ ███████     #
func                        ________OVERRIDES________              ()->void:pass

func _cleanup() -> int:
	if is_instance_valid( host ):
		host.free()
	host = null
	for open_tree:ResponderTree in _open:
		if is_instance_valid( open_tree ):
			await open_tree.until_rebuilt()
	_restore( _snapshot )
	_open.clear()
	tree = null
	return OK


#       ██ ███    ██ ████████ ███████ ██████  ███    ██  █████  ██             #
#       ██ ████   ██    ██    ██      ██   ██ ████   ██ ██   ██ ██             #
#       ██ ██ ██  ██    ██    █████   ██████  ██ ██  ██ ███████ ██             #
#       ██ ██  ██ ██    ██    ██      ██   ██ ██  ██ ██ ██   ██ ██             #
#       ██ ██   ████    ██    ███████ ██   ██ ██   ████ ██   ██ ███████        #
func                        ________INTERNAL_________              ()->void:pass

func _tree( map:CustomInputMap = null ) -> void:
	if not is_instance_valid( _snapshot ):
		_snapshot = CustomInputMap.engine_baseline()
	tree = ResponderTree.new( map )
	_open.append( tree )


func _key( code:Key ) -> InputEventKey:
	var event:InputEventKey = InputEventKey.new()
	event.keycode = code
	event.pressed = true
	return event


func _action_map( action:StringName, code:Key ) -> CustomInputMap:
	var map:CustomInputMap = CustomInputMap.new()
	var _row:InputAction = map.add_action( action, 0.2, [_key( code )] )
	return map


func _placeholder_map( action:StringName ) -> CustomInputMap:
	var map:CustomInputMap = CustomInputMap.new()
	var _row:InputAction = map.add_action( action )
	return map


func _keycode_of( map:CustomInputMap, action:StringName ) -> Key:
	if not is_instance_valid( map ):
		return KEY_NONE
	var row:InputAction = map.actions.get( action )
	var events:Array[InputEvent] = row.events if row != null else []
	if events.is_empty():
		return KEY_NONE
	var first:InputEvent = events[0]
	if first is InputEventKey:
		var key:InputEventKey = first
		return key.keycode
	return KEY_NONE


func _engine_keycode( action:StringName ) -> Key:
	var events:Array[InputEvent] = []
	events.assign( InputMap.action_get_events( action ) )
	if events.is_empty():
		return KEY_NONE
	var first:InputEvent = events[0]
	if first is InputEventKey:
		var key:InputEventKey = first
		return key.keycode
	return KEY_NONE


func _restore( snapshot:CustomInputMap ) -> void:
	if is_instance_valid( InputManager ):
		if InputManager.tree != null:
			if InputManager.tree.root != null:
				InputManager.tree.root.input_map = _InputManager.get_default_input_map()
	if not is_instance_valid( snapshot ):
		return
	for action_name:StringName in InputMap.get_actions():
		if not snapshot.actions.has( action_name ):
			InputMap.erase_action( action_name )
	snapshot.apply_to_engine()


func _fill_all( record:Responder ) -> void:
	# A filled callback joins that walk, and the body stays empty because the case only reads membership.
	var quiet:Callable = func( _ev:InputEvent ) -> void:
		pass
	record._input = quiet
	record._shortcut_input = quiet
	record._unhandled_key_input = quiet
	record._unhandled_input = quiet


func _expect_array( got:Array[Responder], want:Array[Responder], desc:String ) -> void:
	session.TEST_EQ( want.size(), got.size(), desc )
	if got.size() != want.size():
		return
	for i:int in want.size():
		session.TEST_TRUE( got[i] == want[i], "%s %d" % [desc, i] )


func _make_event() -> InputEvent:
	var event:InputEventKey = InputEventKey.new()
	event.keycode = KEY_SPACE
	event.pressed = true
	return event


func _make_host() -> void:
	var made:SubViewport = SubViewport.new()
	made.name = "LinkTreeHost"
	made.disable_3d = true
	made.size = Vector2i( 2, 2 )
	made.handle_input_locally = true
	made.render_target_update_mode = SubViewport.UPDATE_DISABLED
	made.process_mode = Node.PROCESS_MODE_ALWAYS
	session.scene_tree.root.add_child( made )
	host = made
