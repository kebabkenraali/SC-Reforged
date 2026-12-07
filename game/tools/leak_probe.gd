## Minimal probe: does creating and freeing a ShaderMaterial + ImageTexture
## leak at exit in headless mode? Used to classify the cutscene_vm_test leak.
## Usage: godot --headless --path game --script res://tools/leak_probe.gd
extends SceneTree


func _initialize() -> void:
	var holder := Node.new()
	root.add_child(holder)
	var tex := ImageTexture.create_from_image(Image.create(4, 4, false, Image.FORMAT_RGBA8))
	var mat := ShaderMaterial.new()
	mat.shader = Shader.new()
	mat.shader.code = "shader_type canvas_item;\nvoid fragment() { COLOR = vec4(1.0); }\n"
	mat.set_shader_parameter("unused", 1.0)
	var rect := TextureRect.new()
	rect.texture = tex
	rect.material = mat
	holder.add_child(rect)
	holder.free()
	print("LEAK_PROBE freed")
	quit(0)
