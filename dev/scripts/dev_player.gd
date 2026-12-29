## dev_player.gd — parent dev-project bootstrap controller.
## Wires the ADDON's GlkShim/GlulxeVM surface to this scene's nodes so M0 can
## smoke-check the chain: addon present, engine provisioned, story file loadable.
## Deeper wiring (real event flow) lands at roadmap M2 (see submodule docs/roadmap).

extends Control

@onready var _text: RichTextLabel = $Root/TextBox
@onready var _status: Label = $Root/Status
@onready var _input: LineEdit = $Root/Input

func _ready() -> void:
	_print("inform7-godot dev — parent project smoke boot")
	# --- addon presence
	if not ResourceLoader.exists("res://addons/glulxe_gd/vm/GlulxeVM.gd"):
		_status.text = "ADDON MISSING — mount the inform7-godot submodule at addons/glulxe_gd"
		return
	var glulxe_vm: GlulxeVM = preload("res://addons/glulxe_gd/vm/GlulxeVM.gd").new()
	var glk_shim: GlkShim = preload("res://addons/glulxe_gd/glk/GlkShim.gd").new()
	glk_shim.ev_line_input.connect(_on_line_input)
	_print("addon classes loaded (GlulxeVM, GlkShim)")
	# --- story file (built offline by scripts/build_story.sh)
	var story_path := "res://builds/disenchantment-bay.ulx"
	if ResourceLoader.exists(story_path):
		var bytes: PackedByteArray = FileAccess.get_file_as_bytes(story_path)
		_print("story file present: %s (%d bytes)" % [story_path, bytes.size()])
	else:
		_print("no story build yet — run: scripts/build_story.sh \"dev/test/games/disenchantment-bay/Disenchantment Bay.i7\" disenchantment-bay")
	_print("M0 status: skeleton active; VM opcodes land in M1 (roadmap)")

func _print(line: String) -> void:
	_text.append_text(line + "\n")

func _on_line_input(_win_id: int, _text_in: String) -> void:
	_print("> %s (M2 wires this into the VM)" % _text_in)
