extends Node
func _ready() -> void:
	var level: Node2D = load("res://scenes/level/Level.tscn").instantiate()
	add_child(level)
	await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://../title.png")
	level.get_node("HUD").on_primary()
	for i in range(12):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://../opening.png")
	level.player.position = Vector2(5150,440)
	level.player.velocity = Vector2.ZERO
	for i in range(130):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://../middle.png")
	level.player.position = Vector2(14500,570)
	level.player.velocity = Vector2.ZERO
	for i in range(130):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://../home.png")
	level.finish()
	await get_tree().create_timer(2.0).timeout
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://../result.png")
	get_tree().quit()
