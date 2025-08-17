extends CharacterBody2D

@export var speed = 300
@export var jump_force = 400
@export var max_health = 100
var current_health = max_health:
    set(value):
        current_health = value
        if is_instance_valid(health_bar):
            health_bar.value = current_health

@export var max_energy = 100
var current_energy = 0:
    set(value):
        current_energy = value
        if is_instance_valid(energy_bar):
            energy_bar.value = current_energy

var velocity = Vector2.ZERO
var is_stunned = false
var stun_timer = 0.0
var is_blocking = false

@onready var anim_tree = $AnimationTree
@onready var anim_state = anim_tree.get("parameters/playback")
@onready var sfx_player = $SFXPlayer

var input_buffer = []
const BUFFER_SIZE = 10

var health_bar: TextureProgressBar
var energy_bar: TextureProgressBar

func _ready():
    current_health = max_health # Initialize health
    current_energy = 0 # Initialize energy

func _physics_process(delta):
    if is_stunned:
        stun_timer -= delta
        if stun_timer <= 0:
            is_stunned = false
        else:
            move_and_slide()
            return

    # Input handling
    var input_dir = Vector2.ZERO
    if Input.is_action_pressed("move_right"):
        input_dir.x += 1
    if Input.is_action_pressed("move_left"):
        input_dir.x -= 1

    velocity.x = input_dir.x * speed

    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = -jump_force

    # Gravity
    if not is_on_floor():
        velocity.y += 800 * delta

    move_and_slide()
    update_animation()

func _process(delta):
    # Input buffer
    if Input.is_action_just_pressed("punch"):
        input_buffer.append("punch")
        punch()
    if Input.is_action_just_pressed("kick"):
        input_buffer.append("kick")
        kick()
    if Input.is_action_just_pressed("block"):
        input_buffer.append("block")
        is_blocking = true
    elif Input.is_action_just_released("block"):
        is_blocking = false

    if input_buffer.size() > BUFFER_SIZE:
        input_buffer.pop_front()

    # Example combo check
    if input_buffer.size() >= 3 and input_buffer.slice(-3) == ["punch", "punch", "kick"]:
        if current_energy >= 50: # Cost for special move
            perform_special_move()
            current_energy -= 50
        else:
            print("Not enough energy for special move!")
        input_buffer.clear()

func update_animation():
    if is_blocking:
        anim_state.travel("block")
    elif velocity.x == 0 and is_on_floor():
        anim_state.travel("idle")
    elif velocity.x != 0 and is_on_floor():
        anim_state.travel("walk")
        # For a BlendSpace2D named "walk", feed in the blend position:
        var blend_pos = Vector2(velocity.x < 0 ? -1 : 1, 0)
        anim_tree.set("parameters/walk/blend_position", blend_pos)
    elif not is_on_floor():
        anim_state.travel("jump") # Assuming a \'jump\' animation state

func punch():
    anim_state.travel("punch")
    sfx_player.stream = load("res://assets/audio/sfx/punch.wav") # Placeholder
    sfx_player.play()
    # Enable hitbox for a short duration
    $Hitbox.get_node("HitboxCollision").disabled = false
    await get_tree().create_timer(0.2).timeout # Adjust duration as needed
    $Hitbox.get_node("HitboxCollision").disabled = true
    gain_energy(5) # Gain energy on hit

func kick():
    anim_state.travel("kick")
    sfx_player.stream = load("res://assets/audio/sfx/kick.wav") # Placeholder
    sfx_player.play()
    # Enable hitbox for a short duration
    $Hitbox.get_node("HitboxCollision").disabled = false
    await get_tree().create_timer(0.3).timeout # Adjust duration as needed
    $Hitbox.get_node("HitboxCollision").disabled = true
    gain_energy(10) # Gain energy on hit

func perform_special_move():
    print("Performing special move!")
    anim_state.travel("special_move") # Assuming a \'special_move\' animation state
    sfx_player.stream = load("res://assets/audio/sfx/special_move.wav") # Placeholder
    sfx_player.play()
    # Add special move logic here

func take_damage(amount, knockback_vec):
    if is_blocking:
        amount *= 0.2 # Reduce damage when blocking

    current_health = max(current_health - amount, 0)
    print("Player health: ", current_health)
    sfx_player.stream = load("res://assets/audio/sfx/hit.wav") # Placeholder
    sfx_player.play()
    velocity = knockback_vec
    is_stunned = true
    stun_timer = 0.3
    if current_health == 0:
        die()

func gain_energy(amount):
    current_energy = min(current_energy + amount, max_energy)
    print("Player energy: ", current_energy)

func die():
    print("Player defeated!")
    sfx_player.stream = load("res://assets/audio/sfx/player_die.wav") # Placeholder
    sfx_player.play()
    # Handle player death (e.g., game over screen)

# Placeholder for input map actions, these need to be set in Project Settings -> Input Map
# "move_left" - Left Arrow, A
# "move_right" - Right Arrow, D
# "jump" - Space
# "punch" - J
# "kick" - K
# "block" - L


