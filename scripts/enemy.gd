extends CharacterBody2D

enum State { IDLE, ATTACK, BLOCK, MOVE }

@export var speed = 150
@export var max_health = 100
var current_health = max_health:
    set(value):
        current_health = value
        if is_instance_valid(health_bar):
            health_bar.value = current_health

var velocity = Vector2.ZERO
var state = State.IDLE
var player_node: CharacterBody2D

@onready var anim_tree = $AnimationTree
@onready var anim_state = anim_tree.get("parameters/playback")
@onready var sfx_player = $SFXPlayer

var health_bar: TextureProgressBar

func _ready():
    # Find the player node (assuming it\"s named \"Player\" in the main scene)
    player_node = get_parent().get_node("Player")
    current_health = max_health # Initialize health

func _physics_process(delta):
    match state:
        State.IDLE:
            idle_state(delta)
        State.ATTACK:
            attack_state(delta)
        State.BLOCK:
            block_state(delta)
        State.MOVE:
            move_state(delta)

    move_and_slide()
    update_animation()

func idle_state(delta):
    velocity.x = 0
    # Randomly transition to other states
    if randf() < 0.005: # Small chance to attack
        state = State.ATTACK
    elif randf() < 0.01: # Small chance to block
        state = State.BLOCK
    elif randf() < 0.02: # Small chance to move
        state = State.MOVE

func attack_state(delta):
    # Simple attack: move towards player and \"punch\"
    if global_position.distance_to(player_node.global_position) > 50:
        velocity.x = sign(player_node.global_position.x - global_position.x) * speed
    else:
        velocity.x = 0
        punch()
        state = State.IDLE # Return to idle after attack

func block_state(delta):
    velocity.x = 0
    # Hold block for a short duration
    anim_state.travel("block") # Assuming a \"block\" animation state
    await get_tree().create_timer(0.5).timeout
    state = State.IDLE

func move_state(delta):
    # Move towards or away from player
    if global_position.distance_to(player_node.global_position) > 100:
        velocity.x = sign(player_node.global_position.x - global_position.x) * speed
    elif global_position.distance_to(player_node.global_position) < 50:
        velocity.x = -sign(player_node.global_position.x - global_position.x) * speed
    else:
        velocity.x = 0
        state = State.IDLE

func update_animation():
    if velocity.x == 0 and is_on_floor():
        anim_state.travel("idle")
    elif velocity.x != 0 and is_on_floor():
        anim_state.travel("walk")
        var blend_pos = Vector2(velocity.x < 0 ? -1 : 1, 0)
        anim_tree.set("parameters/walk/blend_position", blend_pos)

func punch():
    anim_state.travel("punch")
    sfx_player.stream = load("res://assets/audio/sfx/punch.wav") # Placeholder
    sfx_player.play()
    # Enable hitbox for a short duration
    $Hitbox.get_node("HitboxCollision").disabled = false
    await get_tree().create_timer(0.2).timeout # Adjust duration as needed
    $Hitbox.get_node("HitboxCollision").disabled = true

func take_damage(amount):
    current_health = max(current_health - amount, 0)
    print("Enemy health: ", current_health)
    sfx_player.stream = load("res://assets/audio/sfx/hit.wav") # Placeholder
    sfx_player.play()
    if current_health == 0:
        die()

func die():
    print("Enemy defeated!")
    sfx_player.stream = load("res://assets/audio/sfx/enemy_die.wav") # Placeholder
    sfx_player.play()
    queue_free() # Remove enemy from scene

# Placeholder for AnimationTree configuration, similar to Player.tscn
# TODO: Configure AnimationTree in Godot editor for Enemy.tscn
# 1. Set anim_tree.anim_player to the AnimatedSprite2D node.
# 2. Create a new AnimationNodeStateMachine for the Tree Root.
# 3. Add \"idle\", \"walk\", \"punch\", \"block\" animation nodes.
# 4. Connect transitions between states.
# 5. Set up the \"parameters/playback\" property for the AnimationTree in the script.


