extends Control

@onready var standardbutton = %Button2
@onready var chara = get("res://scene/characterciricl.tscn")
var SAVE_PATH = "user://score.save"


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_button_2_pressed() -> void:
	get_tree().change_scene_to_file("chaos.tscn")


func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("game.tscn")


func _on_button_3_pressed() -> void:
	pass # Replace with function body.


func _on_button_4_pressed() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		file.store_var({"defhighscore" = 0, "chaoshighscore" = 0, "powerhighscore" = 0})
