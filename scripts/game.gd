extends Node2D

@onready var player = $Player
@onready var enemy = $Enemy
@onready var player_health_bar = $UI/PlayerHealthBar
@onready var enemy_health_bar = $UI/EnemyHealthBar
@onready var player_energy_bar = $UI/PlayerEnergyBar
@onready var round_timer_label = $UI/RoundTimerLabel # Assuming you add this in the UI scene
@onready var round_timer = $RoundTimer # Assuming you add this in the main scene
@onready var camera = $Camera2D

var round_time = 99 # seconds
var current_round = 1
var player_wins = 0
var enemy_wins = 0
const MAX_ROUNDS = 3

func _ready():
    player.health_bar = player_health_bar
    player.energy_bar = player_energy_bar
    enemy.health_bar = enemy_health_bar

    player_health_bar.max_value = player.max_health
    player_health_bar.value = player.current_health
    enemy_health_bar.max_value = enemy.max_health
    enemy_health_bar.value = enemy.current_health
    player_energy_bar.max_value = player.max_energy
    player_energy_bar.value = player.current_energy

    start_round()

func _process(delta):
    if is_instance_valid(round_timer_label):
        round_timer_label.text = str(int(round_timer.time_left))

func start_round():
    print("Starting Round ", current_round)
    # Reset player and enemy positions and health
    player.global_position = Vector2(200, 400) # Example position
    enemy.global_position = Vector2(800, 400) # Example position
    player.current_health = player.max_health
    enemy.current_health = enemy.max_health
    player.current_energy = 0

    round_timer.wait_time = round_time
    round_timer.start()

    # UI transition for "Round X" or "Fight!"
    # This would typically involve an AnimationPlayer or Tween node in the UI scene
    # For now, just print:
    print("Round ", current_round, "! Fight!")

func _on_round_timer_timeout():
    end_round()

func end_round():
    round_timer.stop()
    var winner = ""
    if player.current_health > enemy.current_health:
        winner = "Player"
        player_wins += 1
    elif enemy.current_health > player.current_health:
        winner = "Enemy"
        enemy_wins += 1
    else:
        winner = "Draw"

    print("Round ", current_round, " ended. Winner: ", winner)

    if player_wins >= ceil(MAX_ROUNDS / 2.0) or enemy_wins >= ceil(MAX_ROUNDS / 2.0):
        end_game()
    else:
        current_round += 1
        await get_tree().create_timer(2.0).timeout # Wait before next round
        start_round()

func end_game():
    print("Game Over!")
    if player_wins > enemy_wins:
        print("Player Wins the Match!")
        # Change scene to VictoryScreen or show victory UI
    elif enemy_wins > player_wins:
        print("Enemy Wins the Match!")
        # Change scene to DefeatScreen or show defeat UI
    else:
        print("Match Draw!")

# Placeholder for Camera2D setup (add Camera2D node to main_scene.tscn)
# [node name="Camera2D" type="Camera2D" parent="."]
# Camera2D.current = true
# Camera2D.smoothing_enabled = true
# Camera2D.smoothing_speed = 5.0

# Placeholder for Silhouettes & Shadows (manual setup in Godot editor)
# Use a black shader/material on character sprites or add LightOccluder2D nodes.
# For a true silhouette, a custom ShaderMaterial might be needed.


