extends CharacterBody2D


const SPEED =50.0
const JUMP_VELOCITY = -25.0

var touchcounter = 0
@onready var touchlabel = %Label
@onready var textlabel = %Label2
@onready var topscorelabel = %Label3
@onready var backbutton = %Button
@onready var _animated_sprite = %AnimatedSprite2D

var SAVE_PATH = "user://score.save"

@export var savedata = {"defhighscore" = 0, "chaoshighscore" = 0, "powerhighscore" = 0}

var savetype = 0
func _ready() -> void:
	textlabel.text = "Current Score"
	touchlabel.text = str(0)
	setversion()
	print(get_tree().current_scene.name)
	backbutton.hide()
	if FileAccess.file_exists(SAVE_PATH):
		var file = FileAccess.open(SAVE_PATH, FileAccess.READ)
		savedata = file.get_var()
		topscorelabel.text = ("Top Score: " + str(savedata[savetype]))
		print(savedata[savetype])
	else: 
		save()

func save():
	var file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	file.store_var(savedata)
	print("saved file. Topscore is now " + str(file.get_var()))
	topscorelabel.text = ("Top Score: " + str(savedata[savetype]))
	file.close	
	
func _physics_process(delta: float) -> void:
	# Add the gravity.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Handle jump.
	#if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		#velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction := Input.get_axis("ui_left", "ui_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
		#TODO fix rare cases where the ball bounces on the ground when touching a wall
		# add button and hide when touching.
	if is_on_wall():
		if not is_on_floor():
			var collision: KinematicCollision2D = move_and_collide(velocity * delta)
			if collision:
				var reflect = collision.get_remainder().bounce(collision.get_normal())
				velocity = velocity.bounce(collision.get_normal())
				move_and_collide(reflect)
		else:
			velocity.x = 0
			velocity.y = 0
			
	move_and_slide()
	
	
	if is_on_floor():
		resetlabel()
		velocity.x = 0
		velocity.y = 0
		backbutton.show()
		_animated_sprite.stop()
		
func _input(event):
	var size = get_viewport().get_visible_rect().size
	# Mouse in viewport coordinates.
	if event is InputEventMouseButton:
		if event.pressed == true:
			print("Mouse Click at: ", event.position.x - size.x/2," ", event.position.y - size.y/2)
			print(position.x," ", position.y)
			if(((event.position.x - size.x/2 < position.x + 30) && (event.position.x - size.x/2 > position.x - 30))&& ((event.position.y - size.y/2 < position.y + 30) && (event.position.y - size.y/2 > position.y - 30)) ):
				#top left
				#the closer to the middle the less bounce there will be. 
				_animated_sprite.play()
				match savetype:
					"defhighscore":
						medmovement(event, size)
					"chaoshighscore":
						chmovement(event,size)
				
func updatelabel():
	touchcounter = touchcounter + 1
	touchlabel.text = str(touchcounter)

	
func updateTopScore():
	if touchcounter > savedata[savetype]: 
		savedata[savetype] = touchcounter
		save()
	topscorelabel.text = ("Top Score: " + str(savedata[savetype]))

func resetlabel(): 
	updateTopScore()
	touchcounter = 0
	touchlabel.text = str(touchcounter)
	
	
func setversion():
	var version = get_tree().current_scene.name
	match version:
		"Standard":
			savetype = "defhighscore"
		"Chaos":
			savetype = "chaoshighscore"	
		
func medmovement(event: InputEventMouseButton, size: Vector2 ):
	_animated_sprite.play()
	#top left
	#the closer to the middle the less bounce there will be. 
	if(((event.position.x - size.x/2 < position.x) && (event.position.x - size.x/2 > position.x - 30))&& ((event.position.y - size.y/2 < position.y) && (event.position.y - size.y/2 > position.y - 30))):
					print("location 1")
					velocity.x = abs(sqrt(pow(((event.position.x - size.x/2)-position.x),2) + pow(((event.position.x - size.x/2)-position.x),2)) * SPEED)
					velocity.y = -(sqrt(pow(((event.position.y - size.y/2)-position.y),2) + pow(((event.position.y - size.y/2)-position.y),2)) * JUMP_VELOCITY)
				#top right
	if(((event.position.x - size.x/2 < position.x + 15) && (event.position.x - size.x/2 > position.x))&& ((event.position.y - size.y/2 < position.y) && (event.position.y - size.y/2 > position.y - 30)) ):
					print("location 2")
					velocity.x = -(sqrt(pow(((event.position.x - size.x/2)-position.x),2) + pow(((event.position.x - size.x/2)-position.x),2)) * SPEED)
					velocity.y = -(sqrt(pow(((event.position.y - size.y/2)-position.y),2) + pow(((event.position.y - size.y/2)-position.y),2)) * JUMP_VELOCITY)
				#botton right
	if(((event.position.x - size.x/2 < position.x + 15) && (event.position.x - size.x/2 > position.x))&& ((event.position.y - size.y/2 < position.y + 30) && (event.position.y - size.y/2 > position.y)) ):
					print("location 3")
					velocity.x = -(sqrt(pow(((event.position.x - size.x/2)-position.x),2) + pow(((event.position.x - size.x/2)-position.x),2)) * SPEED)
					velocity.y = sqrt(pow(((event.position.y - size.y/2)-position.y),2) + pow(((event.position.y - size.y/2)-position.y),2)) * JUMP_VELOCITY
				#botton left
	if(((event.position.x - size.x/2 < position.x) && (event.position.x - size.x/2 > position.x - 30))&& ((event.position.y - size.y/2 < position.y + 30) && (event.position.y - size.y/2 > position.y)) ):
					print("location 4")
					velocity.x = abs(sqrt(pow(((event.position.x - size.x/2)-position.x),2) + pow(((event.position.x - size.x/2)-position.x),2)) * SPEED)
					velocity.y = (sqrt(pow(((event.position.y - size.y/2)-position.y),2) + pow(((event.position.y - size.y/2)-position.y),2)) * JUMP_VELOCITY)
	print(velocity.x , velocity.y)
	updatelabel()
	
func chmovement(event: InputEventMouseButton, size: Vector2 ):
	_animated_sprite.play()
	velocity.x = ((randi() % 150 ) * (SPEED ))
	velocity.y = ((randi() % 150)* JUMP_VELOCITY)
	updatelabel()



func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("control.tscn")
