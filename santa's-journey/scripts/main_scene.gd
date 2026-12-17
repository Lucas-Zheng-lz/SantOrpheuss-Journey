extends Node

const icicles_scene = preload("res://scenes/icicles.tscn")

const SPACING = 450.0
const SPAWN_AHEAD = 1500.0
const GAP_Y_MIN = 205.0
const GAP_Y_MAX = 435.0

var next_icicle_x = 900.0
var icicle_list = []

var score = 0
var game_over = false
var can_restart = false
var has_zoomed_out = false

@onready var player = $Player
@onready var camera = $Player/Camera2D
@onready var borders = $Borders
@onready var score_label = $UI/ScoreLabel
@onready var message_label = $UI/MessageLabel
@onready var light = $Player/PointLight2D

func _ready() -> void:
	player.died.connect(_on_player_died)
	camera.offset = Vector2.ZERO

func _process(delta: float) -> void:
	borders.position.x = player.position.x

	if player.started and not game_over:
		message_label.hide()
		if not has_zoomed_out:
			has_zoomed_out = true
			zoom_out_camera()

	while next_icicle_x < player.position.x + SPAWN_AHEAD:
		spawn_icicles(next_icicle_x)
		next_icicle_x += SPACING

	if icicle_list.size() > 0 and icicle_list[0].position.x < player.position.x - 1000.0:
		icicle_list.pop_front().queue_free()

	if can_restart and Input.is_action_just_pressed("Jump"):
		get_tree().reload_current_scene()

func zoom_out_camera() -> void:
	var tween = create_tween().set_parallel(true)
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(camera, "zoom", Vector2(1.0, 1.0), 0.7)
	tween.tween_property(camera, "offset:x", 300.0, 0.7)
	tween.tween_property(light, "energy", 0.3, 0.7)

func spawn_icicles(x: float) -> void:
	var icicles = icicles_scene.instantiate()
	icicles.position = Vector2(x, randf_range(GAP_Y_MIN, GAP_Y_MAX))
	icicles.scored.connect(_on_scored)
	add_child(icicles)
	icicle_list.append(icicles)

func _on_scored() -> void:
	score += 1
	score_label.text = str(score)

func _on_player_died() -> void:
	game_over = true
	message_label.text = "Oh No, you died :(\nPress Space to Try Again"
	message_label.show()
	await get_tree().create_timer(0.5).timeout
	can_restart = true
