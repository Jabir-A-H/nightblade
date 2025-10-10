# Step-by-Step Tutorial: Creating a Shadow Fight 2-Style 2D Fighting Game in Godot 4.4+

Welcome, aspiring game developer! In this hands-on guide, I'll walk you through building a 2D fighting game inspired by *Shadow Fight 2* using Godot 4.4 or later. We'll create a prototype with shadowy silhouettes, fluid animations, combo-based combat, and AI opponents. This tutorial is designed for beginner-intermediate Godot users—I'll explain concepts clearly, but dive deep into implementation for a functional prototype.

We'll use GDScript for scripting, as it's Godot's built-in language and great for rapid prototyping. For scalability, I'll emphasize best practices like modular scenes (reusable components), signals for loose coupling, and inheritance for character variations. This way, you can easily add more characters, stages, or features later.

You'll need placeholder assets: simple character spritesheets (e.g., idle, walk, attack poses), backgrounds, and UI elements. You can find free ones on sites like OpenGameArt.org or itch.io—search for "2D fighter sprites" or create stick-figure placeholders in a tool like Aseprite.

Let's jump in!

## 1. Project Setup

### New Project Creation
1. Open Godot 4.4+ and click "New Project" in the Project Manager.
2. Name it "ShadowFightPrototype" and choose an empty folder. Set the renderer to "Forward+" for better 2D performance (default in Godot 4+).
3. Click "Create & Edit" to open the editor.
4. In the Project Settings (Project > Project Settings), go to Input Map and start adding actions (we'll detail this in Section 3). Also, under Display > Window, set the viewport to 1280x720 for a standard fighting game resolution.
5. Enable V-Sync and set the physics ticks per second to 60 for smooth combat (Physics > Common).

Best practice: Use version control from the start. Install Git and initialize a repo in your project folder—Godot integrates well with it for tracking changes as you expand.

### Recommended Node Structure for a Fighting Game
We'll structure the game around a main scene that holds the stage, characters, and UI. This keeps things organized and scalable: you can instance characters as scenes, swap stages easily, and layer UI on top.

Here's a hierarchy diagram (using text for clarity; in Godot, you'll build this in the Scene panel):

```
- Main (Node2D)  # Root for the entire match
  - Stage (Node2D)  # Container for environment; easy to swap backgrounds
    - Background (Sprite2D)  # Parallax background for depth
    - Ground (StaticBody2D)  # Floor collision
      - CollisionShape2D (RectangleShape2D)  # Wide rectangle for ground
  - Player1 (CharacterBody2D)  # Instance of a reusable Character scene (left side)
    - [Child nodes: Sprite2D, AnimationPlayer, etc.—detailed in Section 2]
  - Player2 (CharacterBody2D)  # Instance of the same Character scene (right side, flipped)
    - [Same as Player1]
  - Camera (Camera2D)  # Follows the midpoint between players
  - UI (CanvasLayer)  # For HUD elements; unaffected by camera
    - HealthBarPlayer1 (ProgressBar)  # Horizontal bar at top-left
    - HealthBarPlayer2 (ProgressBar)  # Top-right, mirrored
    - RoundTimer (Label)  # Center-top
    - RoundCounter (Label)  # Tracks wins (e.g., "Round 1")
```

To build this:
1. Create a new scene: File > New Scene > Node2D (name it "Main.tscn").
2. Add child nodes as above. For now, leave Player1/Player2 as empty CharacterBody2D—we'll create a reusable "Character.tscn" in Section 2.
3. Position Player1 at (200, 500) and Player2 at (1080, 500) assuming a 1280px wide screen. Set the Camera as a child of Main, enable "Current" in its properties.
4. For the Ground: Add a StaticBody2D under Stage, attach a CollisionShape2D with a RectangleShape2D (width: 1280, height: 50, positioned at y=550).

### Importing Placeholder Assets
1. Create folders in the FileSystem panel: "assets/sprites/characters/", "assets/sprites/backgrounds/", "assets/ui/".
2. Drag in your assets (e.g., "fighter_idle.png", "fighter_punch.png" as separate frames or a spritesheet; a "arena_bg.png" background; "health_bar.png" for UI).
3. Godot auto-imports them as Texture2D. For spritesheets, select the file, go to Import tab, set "Animation > Loop" if needed, and slice into frames via the SpriteFrames editor (more in Section 2).
4. Assign the background to Stage/Background's Texture property.

Best practice: Use scene inheritance for characters (extend a base Character scene for different fighters). Keep assets organized in subfolders for easy expansion to multiple stages or characters.

## 2. Character System

### Creating Player Characters (Nodes, Scripts)
We'll make a reusable "Character.tscn" scene for both players and AI.

1. New Scene > CharacterBody2D (save as "Character.tscn").
2. Add children:
   - Sprite2D (for visuals; assign a placeholder texture).
   - AnimationPlayer (for animations).
   - AnimationTree (for blending states).
   - CollisionShape2D (CapsuleShape2D for body collision; height 100, radius 20).
   - Hitbox (Area2D)  # For attacks; child CollisionShape2D (disabled by default).
   - Hurtbox (Area2D)  # For receiving damage; child CollisionShape2D (always on).

Hierarchy diagram:
```
- Character (CharacterBody2D)
  - Sprite2D
  - AnimationPlayer
  - AnimationTree
  - CollisionShape2D  # Body
  - Hitbox (Area2D)
    - CollisionShape2D  # E.g., rectangle for fist
  - Hurtbox (Area2D)
    - CollisionShape2D  # Covers body
```

3. Attach a script to Character: New Script > GDScript (name "Character.gd").
   - Define variables for health, speed, etc.

Code snippet (basic setup):
```gdscript
extends CharacterBody2D

@export var max_health: int = 100
@export var speed: float = 200.0
@export var jump_velocity: float = -400.0
@export var gravity: float = 980.0  # Match Project Settings physics

var health: int = max_health
var facing_right: bool = true  # For flipping sprite

func _ready():
    $AnimationTree.active = true
    health = max_health

func _physics_process(delta):
    if not is_on_floor():
        velocity.y += gravity * delta
    move_and_slide()
```

Best practice: Use @export for tweakable properties—great for balancing different characters later via inheritance (e.g., extend Character for a "Ninja" with higher speed).

### Animations: Idle, Walk, Jump, Punch, Kick, Block, Special Move
1. In AnimationPlayer, create animations:
   - "idle": Loop frames of standing still.
   - "walk": Walking cycle.
   - "jump": Up and down motion.
   - "punch": Quick arm extension.
   - "kick": Leg swing.
   - "block": Defensive pose.
   - "special": Flashy energy attack (e.g., multiple hits).

   For spritesheets: Use AnimatedSprite2D instead of Sprite2D if easier, but we'll stick with AnimationPlayer for precise control.

2. Keyframe properties like Sprite2D:texture or :frame for frame-by-frame. Add tracks for enabling/disabling hitboxes (e.g., in "punch", enable Hitbox at frame 0.2s, disable at 0.5s).

### Animation Blending & Transitions with AnimationTree
1. In AnimationTree, set "Anim Player" to your AnimationPlayer.
2. Use a StateMachine mode: Add states for each animation (idle as start).
3. Add transitions: e.g., from idle to walk if velocity.x != 0; back if ==0. Use conditions like "parameters/conditions/is_moving".
4. For blending, add BlendSpace1D for ground/air states.

Code snippet (in Character.gd, update animations):
```gdscript
@onready var anim_tree: AnimationTree = $AnimationTree
@onready var anim_state = anim_tree.get("parameters/playback")

func update_animations():
    if velocity.x != 0:
        anim_state.travel("walk")
    else:
        anim_state.travel("idle")
    if not is_on_floor():
        anim_state.travel("jump")
    # Add conditions for attacks in Section 3
```

### Hitboxes & Hurtboxes using Area2D and CollisionShape2D
1. Set Hitbox monitoring to false by default; enable during attacks via animation tracks or code.
2. Connect Hurtbox's "area_entered" signal to a function that applies damage if the area is a hitbox.

Code snippet (in Character.gd):
```gdscript
func _on_hurtbox_area_entered(area):
    if area.is_in_group("hitbox"):  # Add hitboxes to "hitbox" group
        health -= 10  # Placeholder damage
        # Apply knockback: velocity.x = 100 * sign(position.x - area.global_position.x)
```

Best practice: Group nodes (e.g., add all hitboxes to a "hitbox" group) for easy detection. Use separate layers for player1/player2 collisions to avoid self-hits in multiplayer expansions.

## 3. Controls & Input

### Mapping Controls for Movement and Attacks
1. Project Settings > Input Map:
   - Add actions: "move_left" (A key), "move_right" (D), "jump" (Space), "punch" (J), "kick" (K), "block" (L), "special" (O).
   - For player2/AI, we'll use different mappings or script logic.

2. In Character.gd, handle input.

Code snippet:
```gdscript
func _process(delta):
    var input_dir = Input.get_axis("move_left", "move_right")
    velocity.x = input_dir * speed
    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = jump_velocity
    # Flip sprite
    if velocity.x != 0:
        facing_right = velocity.x > 0
        $Sprite2D.flip_h = not facing_right

    update_animations()  # From Section 2
```

### Smooth Combo System (e.g., Punch → Punch → Kick)
Use a state machine with timers for combo windows.

1. Add variables: `var combo_step: int = 0`, `var combo_timer: Timer` (add as child node, one-shot).

Code snippet (in _process):
```gdscript
if Input.is_action_just_pressed("punch"):
    if combo_step == 0 or (combo_step == 1 and $ComboTimer.time_left > 0):
        combo_step += 1
        anim_state.travel("punch")
        $ComboTimer.start(0.5)  # Window for next input
    elif combo_step == 2 and Input.is_action_just_pressed("kick") and $ComboTimer.time_left > 0:
        combo_step = 0
        anim_state.travel("kick")

func _on_combo_timer_timeout():
    combo_step = 0
```

### Handling Key Press Buffering and Timing for Combos
Use Godot's Input buffering (built-in for just_pressed). For advanced, queue inputs.

Code snippet (simple buffer array):
```gdscript
var input_buffer: Array = []

func _process(delta):
    if Input.is_action_just_pressed("punch"):
        input_buffer.append("punch")
    # Consume buffer in state machine
    if input_buffer.size() > 0 and can_attack():  # Check if not stunned
        var next = input_buffer.pop_front()
        # Trigger animation based on next
```

Best practice: Encapsulate input in a separate script (e.g., InputHandler.gd) attached to characters. This allows easy remapping or controller support for multiplayer.

## 4. Combat Mechanics

### Implementing Health Bars & Damage System
1. In UI, add ProgressBar nodes for health. Set max_value to 100, value to health.
2. Signal from Character when health changes to update UI.

Code snippet (in Character.gd):
```gdscript
signal health_changed(new_health)

func take_damage(amount):
    health -= amount
    health = clamp(health, 0, max_health)
    health_changed.emit(health)
    if health <= 0:
        # Trigger defeat animation

# In Main.gd, connect: $Player1.health_changed.connect(update_health_bar1)
func update_health_bar1(value):
    $UI/HealthBarPlayer1.value = value
```

### Knockback & Stun Mechanics
1. In take_damage, add velocity for knockback and a stun timer.

Code snippet:
```gdscript
var stun_time: float = 0.0

func take_damage(amount, knockback_dir: Vector2):
    # ...
    velocity += knockback_dir * 200
    stun_time = 0.3  # Seconds stunned

func _physics_process(delta):
    if stun_time > 0:
        stun_time -= delta
        return  # Skip input
```

### Blocking & Counterattacks
1. If blocking (animation state), reduce damage by 50%. For counter: if attack hits during block transition, stun attacker.

Code snippet (in take_damage):
```gdscript
if anim_state.get_current_node() == "block":
    amount *= 0.5
    # Counter: area.owner.take_damage(5, -knockback_dir)  # If hitbox detected
```

### Special Moves or Energy-Based Attacks
1. Add energy var, regenerate over time. Special consumes energy.

Code snippet:
```gdscript
var energy: float = 0.0
@export var max_energy: float = 100.0

func _process(delta):
    energy += 10 * delta  # Regen
    energy = clamp(energy, 0, max_energy)

if Input.is_action_just_pressed("special") and energy >= 50:
    energy -= 50
    anim_state.travel("special")
    # Spawn projectile or multi-hit
```

Best practice: Use a CombatManager script in Main to handle global rules (e.g., damage multipliers). This scales for power-ups or modes.

## 5. Game Loop & Round System

### Starting a Match (Intro Animation)
1. In Main.gd, use a state enum: IDLE, INTRO, FIGHT, END.
2. Play intro: Animate players walking in.

Code snippet (Main.gd):
```gdscript
enum State {IDLE, INTRO, FIGHT, END}
var current_state = State.IDLE
var rounds_won_p1: int = 0
var rounds_won_p2: int = 0

func _ready():
    start_match()

func start_match():
    current_state = State.INTRO
    # Tween players into position
    var tween = create_tween()
    tween.tween_property($Player1, "position:x", 200, 1.0).from(-200)
    tween.tween_property($Player2, "position:x", 1080, 1.0).from(1480)
    tween.tween_callback(func(): current_state = State.FIGHT)
```

### Round Timer
1. Add Timer node to Main, set to 60s, connect timeout to end_round.

Code snippet:
```gdscript
@onready var round_timer: Timer = $RoundTimer

func start_fight():
    round_timer.start(60)
    $UI/RoundTimer.text = "60"

func _process(delta):
    if current_state == State.FIGHT:
        $UI/RoundTimer.text = str(int(round_timer.time_left))

func _on_round_timer_timeout():
    end_round()  # Determine winner by health
```

### Win/Lose Conditions (Best of 3)
1. When health <=0 or time out, increment wins. If 2 wins, end match.

Code snippet:
```gdscript
func end_round():
    if $Player1.health > $Player2.health:
        rounds_won_p1 += 1
    else:
        rounds_won_p2 += 1
    if rounds_won_p1 >= 2 or rounds_won_p2 >= 2:
        current_state = State.END
        show_victory_screen()
    else:
        reset_round()
```

### Victory/Defeat Screens
1. Add a CanvasLayer "VictoryScreen" with Labels/Buttons. Hide by default.

Code snippet:
```gdscript
func show_victory_screen():
    $VictoryScreen.visible = true
    $VictoryScreen/Label.text = "Player " + ("1" if rounds_won_p1 > rounds_won_p2 else "2") + " Wins!"
    # Button to restart or menu
```

Best practice: Use a GameManager singleton for persistent data (e.g., total wins across matches) to scale to campaigns.

## 6. AI Opponent

### Simple AI with Decision-Making (Attack, Block, Jump)
1. For Player2, extend Character with AI script. Use a decision timer.

Code snippet (AICharacter.gd extends Character.gd):
```gdscript
var decision_timer: Timer = Timer.new()

func _ready():
    super._ready()
    add_child(decision_timer)
    decision_timer.timeout.connect(make_decision)
    decision_timer.start(1.0)  # Decide every second

func make_decision():
    var choice = randi() % 5  # 0: move, 1: jump, 2: punch, 3: kick, 4: block
    match choice:
        0: velocity.x = (randf() - 0.5) * speed * 2  # Random direction
        1: if is_on_floor(): velocity.y = jump_velocity
        2: # Simulate input: trigger punch
        3: # Kick
        4: anim_state.travel("block")
```

### Difficulty Scaling
1. Add @export var difficulty: int = 1 (1-3).
2. Scale: Higher difficulty = shorter decision time (0.5s), more aggressive choices (weight randi towards attacks), predict player (if player low health, attack more).

Code snippet:
```gdscript
func make_decision():
    decision_timer.wait_time = 1.0 / difficulty
    var aggression = difficulty * 0.3  # Probability boost for attacks
    # Use weighted random
```

Best practice: Make AI a separate node/component attachable to any character. This allows easy switching between AI and player control for local multiplayer.

## 7. Polish

### Adding Shadows & Smooth Movement for Shadow Fight–Style Aesthetics
1. For shadows: Add a child Sprite2D under Character, tinted black, positioned at feet, scaled down. Use Shader for dynamic shadows if advanced.
2. Smooth movement: Use move_and_slide() with up_vector for floors. Add Tween for attacks.

Code snippet (shadow):
```gdscript
@onready var shadow: Sprite2D = $Shadow  # Black circle texture
func _process(delta):
    shadow.position = Vector2(0, 50)  # Below feet
    shadow.modulate.a = 0.5  # Semi-transparent
```

### Background Stages & Camera Movement
1. For stages: Make Stage a separate scene, instance in Main. Add ParallaxBackground for depth.
2. Camera: Script to follow midpoint.

Code snippet (in Main.gd):
```gdscript
func _process(delta):
    $Camera.position.x = ($Player1.position.x + $Player2.position.x) / 2
    $Camera.position.y = 400  # Fixed y
```

### Sound Effects & Background Music
1. Add AudioStreamPlayer for BGM (play in _ready).
2. For SFX: Add AudioStreamPlayer2D to Character, play on animations (e.g., "punch_sound.ogg").

Code snippet:
```gdscript
@onready var punch_sound: AudioStreamPlayer2D = $PunchSound

# In punch animation track: call play_sound()
func play_sound():
    punch_sound.play()
```

### Smooth UI Transitions
1. Use Tween for health bar changes.

Code snippet:
```gdscript
func update_health_bar1(value):
    var tween = create_tween()
    tween.tween_property($UI/HealthBarPlayer1, "value", value, 0.2)
```

Best practice: Centralize audio in an AudioManager singleton for volume control and easy addition of more sounds.

## 8. Expansion Ideas

### Character Selection Screen
Create a "Menu.tscn" with Button nodes for characters. On click, set a global var (e.g., via singleton) and change_scene_to_file("Main.tscn"). Load different Character scenes based on selection.

### Unlockable Moves or Weapons
Use a Progression singleton to track unlocks. In Character, hide special moves behind flags (e.g., if unlocked["fire_punch"]: allow input). Save progress with ResourceSaver.

### Multiplayer Support (Local and Online)
- Local: Duplicate input mappings (e.g., player2: arrow keys). Attach different InputHandlers.
- Online: Use Godot's High-Level Multiplayer API. Make Main a Multiplayer scene, sync positions/health via rpc. Start with ENet for simplicity; expand to WebSocket for cross-platform.

Best practice: Design with modularity—characters as scenes, inputs as components—so adding netcode involves minimal rewrites.

## Summary Checklist
Track your progress with this checklist. Tick off as you complete each section for a full prototype!

- [ ] Section 1: Project created, node structure set up, assets imported.
- [ ] Section 2: Character scene built, animations created and blended, hit/hurtboxes implemented.
- [ ] Section 3: Inputs mapped, basic movement/attacks working, combo system with buffering.
- [ ] Section 4: Health/damage system, knockback/stun, block/counter, special moves.
- [ ] Section 5: Match intro, timer, round wins, victory screens.
- [ ] Section 6: AI decision-making, difficulty levels.
- [ ] Section 7: Shadows added, camera/background polish, sounds/UI transitions.
- [ ] Section 8: Brainstormed expansions (optional implementation).

Congratulations on building your prototype! Test frequently, iterate on balance, and share on Godot forums for feedback. If you hit snags, refer to Godot docs or experiment in a sandbox scene. Happy developing!