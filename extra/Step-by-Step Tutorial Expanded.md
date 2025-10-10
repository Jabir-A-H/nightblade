# Step-by-Step Tutorial: Creating a Shadow Fight 2-Style 2D Fighting Game in Godot 4.4+

Welcome, aspiring game developer! In this hands-on guide, I'll walk you through building a 2D fighting game inspired by *Shadow Fight 2* using Godot 4.4 or later. We'll create a prototype with shadowy silhouettes, fluid animations, combo-based combat, AI opponents, and basic weapon variations to expand on attack combos. Since you're familiar with basic nodes and have done some official tutorials, I'll explain concepts clearly but dive into why we're choosing certain approaches (e.g., for scalability and performance) and alternatives where relevant. We'll use GDScript for scripting—it's built-in and great for rapid prototyping.

For assets, we'll assume you're using placeholders like free sprites from OpenGameArt.org (e.g., search for "2D fighter sprites") or creating simple ones in Aseprite. Focus on spritesheets for characters (idle, walk, attacks), backgrounds, and UI. No need for specifics here—import what you have.

Best practices throughout: Use modular scenes (e.g., reusable Character scene) for easy expansion, signals for loose coupling (so components don't depend on each other tightly), and inheritance for variations (e.g., different weapons or characters). This makes adding more features later straightforward.

Let's get started!

## 1. Project Setup

### New Project Creation
1. Open Godot 4.4+ and click "New Project" in the Project Manager.
2. Name it "ShadowFightPrototype" and select an empty folder. The default renderer (Forward+) is fine for 2D—it's optimized for performance in Godot 4+.
3. Click "Create & Edit" to open the editor.
4. In Project Settings (Project > Project Settings):
   - Under Display > Window, set Size/Viewport Width to 1280 and Height to 720 for a standard fighting game view.
   - Under Physics > 2D, ensure Gravity is set to 980 (default) for realistic jumps, but we'll tweak per character.
   - Enable V-Sync under Rendering > V-Sync for smooth gameplay.
5. Add input actions in Input Map: "move_left" (A key), "move_right" (D), "jump" (W or Space), "punch" (J), "kick" (K), "block" (L), "special" (O). For player 2/AI, we'll handle separately.

Why this setup? A fixed viewport prevents stretching on different screens, and custom physics ticks ensure consistent combat timing across devices. Alternative: Use Mobile renderer if targeting phones, but Forward+ is better for desktop prototypes.

Best practice: Initialize Git in your project folder for version control—Godot integrates well, allowing you to track changes as you add weapons or stages.

### Recommended Node Structure for a Fighting Game
We'll build a main scene ("Main.tscn") as the match container. This modular structure allows swapping stages or characters easily.

Text-based hierarchy diagram:
```
- Main (Node2D)  # Root node for the match; keeps everything 2D
  - Stage (Node2D)  # Holds background and ground; instance as a scene for easy swaps
    - Background (Sprite2D)  # Static or parallax background
    - Ground (StaticBody2D)  # Floor for collisions
      - CollisionShape2D (RectangleShape2D)  # Wide floor shape
  - Player1 (CharacterBody2D)  # Reusable character scene, positioned left
  - Player2 (CharacterBody2D)  # Same scene, flipped right
  - Camera (Camera2D)  # Follows players; set as current
  - UI (CanvasLayer)  # HUD; independent of camera movement
    - HealthBarP1 (ProgressBar)
    - HealthBarP2 (ProgressBar)
    - TimerLabel (Label)
    - RoundLabel (Label)
```

To build:
1. Create "Main.tscn" (File > New Scene > Node2D).
2. Add children as above. Position Player1 at (200, 500), Player2 at (1080, 500). For Ground, set CollisionShape2D to a rectangle (extent 640x25, positioned at (640, 525) for a 1280-wide screen).
3. Make "Character.tscn" a separate scene (detailed in Section 2) and instance it as Player1/2.

Why Node2D root? It's lightweight for 2D games vs. CanvasLayer for everything (which is overkill). Alternative: Use Control for UI if you want responsive scaling, but CanvasLayer is simpler for fixed HUDs.

For further reading: [Godot Docs - 2D Scenes](https://docs.godotengine.org/en/4.4/tutorials/2d/2d_scenes.html)

### Importing Placeholder Assets
1. Create folders: res://assets/sprites/characters/, res://assets/sprites/backgrounds/, res://assets/ui/.
2. Drag in assets (e.g., "fighter_spritesheet.png" for animations, "arena_bg.png", "health_bar_texture.png").
3. Godot imports as Texture2D. For spritesheets, select the file in Import tab, set Filter to Nearest (for pixel art), and use SpriteFrames in AnimatedSprite2D if needed—but we'll use AnimationPlayer for precision.

Assign "arena_bg.png" to Stage/Background's texture.

Best practice: Use @export for asset paths in scripts for easy tweaks. Organize by type for scalability (e.g., add weapon sprites later).

## 2. Character System

### Creating Player Characters (Nodes, Scripts)
Create "Character.tscn" (New Scene > CharacterBody2D). Why CharacterBody2D? It's for script-controlled movement in Godot 4+, handling collisions better than KinematicBody2D (deprecated). Alternative: RigidBody2D for physics-heavy games, but it's overkill for precise fighter control.

Add children:
- Sprite2D (for visuals; assign placeholder texture)
- AnimationPlayer (for keyframed animations)
- AnimationTree (for state blending)
- CollisionShape2D (CapsuleShape2D: height 100, radius 20 for body)
- Hitbox (Area2D)  # Attack detection; add CollisionShape2D (rectangle for fist, disabled initially)
- Hurtbox (Area2D)  # Damage reception; add CollisionShape2D (capsule covering body)

Hierarchy:
```
- Character (CharacterBody2D)
  - Sprite2D
  - AnimationPlayer
  - AnimationTree
  - CollisionShape2D  # Body collision
  - Hitbox (Area2D)
    - CollisionShape2D  # Attack shape
  - Hurtbox (Area2D)
    - CollisionShape2D  # Damage area
```

Attach "Character.gd":
```gdscript
extends CharacterBody2D

@export var max_health: int = 100
@export var speed: float = 200.0
@export var jump_velocity: float = -400.0
var gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity")  # Use project gravity for consistency

var health: int = max_health
var facing_right: bool = true

func _ready():
    health = max_health
    $AnimationTree.active = true

func _physics_process(delta):
    if not is_on_floor():
        velocity.y += gravity * delta
    move_and_slide()
```

Why this? @export allows balancing via inspector (scalable for different characters). Gravity from settings ensures sync with world.

### Animations: Idle, Walk, Jump, Punch, Kick, Block, Special Move
In AnimationPlayer, create animations using keyframes on Sprite2D's frame or texture.
- "idle": Loop 4-8 frames of standing.
- "walk": Cycle 6 frames.
- "jump": 3-4 frames up/down.
- "punch": Quick 4 frames; enable Hitbox mid-animation via method track (call "enable_hitbox()").
- "kick": Similar, different shape.
- "block": Defensive pose, loopable.
- "special": Flashy 6 frames; for weapons, add variations like "punch_sword".

For combos/weapons: We'll add "punch_light", "punch_heavy" later for chain variety. Why AnimationPlayer over AnimatedSprite2D? More control for syncing hitboxes/timings; AnimatedSprite2D is simpler for basic loops but less flexible.

Add method tracks in animations to toggle hitboxes, e.g., in "punch" at 0.2s: call_method on self, "enable_hitbox", args: [true]; at 0.4s: [false].

### Animation Blending & Transitions with AnimationTree
Set AnimationTree's Anim Player to $AnimationPlayer, root to AnimationNodeStateMachine.
Add states: idle (start), walk, jump, punch, etc.
Transitions: idle -> walk if "parameters/conditions/is_moving" true (set in code); bidirectional.
For attacks, one-way from ground states, with "auto_advance" false to prevent looping.

In Character.gd:
```gdscript
@onready var anim_tree: AnimationTree = $AnimationTree
@onready var anim_state = anim_tree.get("parameters/playback")

func update_animations(input_dir: float):
    if input_dir != 0:
        anim_state.travel("walk")
    else:
        anim_state.travel("idle")
    if not is_on_floor():
        anim_state.travel("jump")
    # Attacks handled in input section
```

Why AnimationTree? Blends states smoothly (e.g., walk to jump); alternative: manual AnimationPlayer calls, but Tree is scalable for complex combos/weapons.

For further reading: [Godot Docs - AnimationTree](https://docs.godotengine.org/en/4.4/classes/class_animationtree.html)

### Hitboxes & Hurtboxes using Area2D and CollisionShape2D
Add groups: Hitbox to "hitbox", Hurtbox to "hurtbox".
Connect Hurtbox's area_entered signal.

In Character.gd:
```gdscript
func enable_hitbox(enabled: bool):
    $Hitbox/CollisionShape2D.disabled = not enabled

func _on_hurtbox_area_entered(area):
    if area.get_parent().is_in_group("hitbox"):  # Check owner's group
        take_damage(10)  # Placeholder; expand for weapon types
```

Why Area2D? Detects overlaps without physics response (vs. CollisionShape2D for blocking). Groups prevent self-hits. For weapons: Add @export var weapon_type: String = "fist"; modify damage based on it (e.g., "sword" adds 5).

Best practice: Separate layers for P1/P2 to avoid friendly fire in future multiplayer.

## 3. Controls & Input

### Mapping Controls for Movement and Attacks
We added actions in setup. For combos/weapons, add "switch_weapon" (M key).

In Character.gd _process (not physics for input responsiveness):
```gdscript
func _process(delta):
    var input_dir = Input.get_axis("move_left", "move_right")
    velocity.x = input_dir * speed
    if velocity.x != 0:
        facing_right = velocity.x > 0
        $Sprite2D.flip_h = not facing_right  # Flip for direction
    if Input.is_action_just_pressed("jump") and is_on_floor():
        velocity.y = jump_velocity
    update_animations(input_dir)
    # Attack inputs below
```

Why _process? Input is frame-based; _physics_process for movement ensures fixed timestep. Alternative: InputEvent for custom handling, but actions are simpler.

### Smooth Combo System (e.g., Punch → Punch → Kick)
Use a state for combos, timer for windows. Expand for weapons: Different chains per weapon (fist: punch-punch-kick; sword: slash-thrust).

Add Timer child "ComboTimer" (one-shot).

In Character.gd:
```gdscript
var combo_step: int = 0
var current_weapon: String = "fist"  # Expand: fist, sword

func _process(delta):
    # ... movement
    if Input.is_action_just_pressed("punch"):
        handle_attack("punch")
    if Input.is_action_just_pressed("kick"):
        handle_attack("kick")
    if Input.is_action_just_pressed("switch_weapon"):
        current_weapon = "sword" if current_weapon == "fist" else "fist"

func handle_attack(attack: String):
    var anim = attack + "_" + current_weapon  # e.g., "punch_sword"
    if combo_step == 0:
        combo_step = 1
        anim_state.travel(anim + "_1")  # First in chain
        $ComboTimer.start(0.5)
    elif combo_step == 1 and $ComboTimer.time_left > 0 and attack == "punch":
        combo_step = 2
        anim_state.travel(anim + "_2")
        $ComboTimer.start(0.5)
    elif combo_step == 2 and $ComboTimer.time_left > 0 and attack == "kick":
        combo_step = 0
        anim_state.travel(attack + "_" + current_weapon + "_combo_end")
    else:
        combo_step = 0  # Reset on invalid

func _on_combo_timer_timeout():
    combo_step = 0
```

Why this? Timer creates timing windows for fluid combos; scalable by adding more steps/weapons. Alternative: Finite State Machine node, but code is lighter for beginners.

### Handling Key Press Buffering and Timing for Combos
Use an array buffer for queued inputs.

In Character.gd:
```gdscript
var input_buffer: Array = []

func _process(delta):
    if Input.is_action_just_pressed("punch"):
        input_buffer.append("punch")
    if Input.is_action_just_pressed("kick"):
        input_buffer.append("kick")
    # In handle_attack, consume if can_attack()
    if input_buffer.size() > 0 and combo_step == 0:  # Or during window
        var next = input_buffer.pop_front()
        handle_attack(next)
```

Why buffering? Allows "queuing" during animations (e.g., press next combo mid-punch). Godot's just_pressed handles basic timing; buffer adds forgiveness. For weapons, filter buffer based on current_weapon.

Best practice: Separate InputHandler script for remapping or controllers.

For further reading: [Godot Docs - Input](https://docs.godotengine.org/en/4.4/tutorials/inputs/input_examples.html)

## 4. Combat Mechanics

### Implementing Health Bars & Damage System
In UI, set ProgressBar max_value to 100.

In Character.gd:
```gdscript
signal health_changed(new_health)

func take_damage(amount: int):
    health -= amount
    health = clamp(health, 0, max_health)
    health_changed.emit(health)
    if health <= 0:
        anim_state.travel("defeat")

# In Main.gd
func _ready():
    $Player1.health_changed.connect(_on_p1_health_changed)
    $Player2.health_changed.connect(_on_p2_health_changed)

func _on_p1_health_changed(value):
    $UI/HealthBarP1.value = value
```

Why signals? Loose coupling—UI doesn't need to know about Character. For weapons: Modify amount in take_damage based on weapon_type (e.g., sword *1.5).

### Knockback & Stun Mechanics
Add in take_damage:
```gdscript
var stun_time: float = 0.0

func take_damage(amount: int, knockback_dir: Vector2 = Vector2.ZERO):
    # ... health
    velocity += knockback_dir * 200
    stun_time = 0.3  # Stun duration

func _physics_process(delta):
    if stun_time > 0:
        stun_time -= delta
        return  # Skip input during stun
    # Normal movement
```

In hurtbox_entered: Calculate knockback_dir = sign(position.x - area.global_position.x) * Vector2(100, -50)

Why? Adds tactical depth; stun prevents spamming. Alternative: Timer for stun, but float is simpler.

### Blocking & Counterattacks
Add "is_blocking" bool.

In _process: if Input.is_action_pressed("block"): anim_state.travel("block"); is_blocking = true

In take_damage:
```gdscript
if is_blocking:
    amount *= 0.5  # Reduce
    # Counter: if timing window, area.get_parent().take_damage(5, -knockback_dir)
```

Why? Encourages defense; for counters, check animation time. Scalable with weapons (block stronger vs. certain types).

### Special Moves or Energy-Based Attacks
Add energy var.

In Character.gd:
```gdscript
@export var max_energy: float = 100.0
var energy: float = 0.0

func _process(delta):
    energy += 20 * delta  # Regen
    energy = clamp(energy, 0, max_energy)
    if Input.is_action_just_pressed("special") and energy >= 50:
        energy -= 50
        anim_state.travel("special_" + current_weapon)  # Weapon variant
```

Why? Adds strategy; energy regens over time or on hits. Alternative: Mana bar UI.

Best practice: CombatManager in Main for global rules (e.g., damage mods).

For further reading: [Godot Docs - Signals](https://docs.godotengine.org/en/4.4/tutorials/scripting/gdscript/gdscript_basics.html#signals)

## 5. Game Loop & Round System

### Starting a Match (Intro Animation)
In Main.gd:
```gdscript
enum State {INTRO, FIGHT, END}
var current_state = State.INTRO
var rounds_p1 = 0
var rounds_p2 = 0

func _ready():
    start_intro()

func start_intro():
    # Tween players in
    var tween = create_tween()
    tween.tween_property($Player1, "position:x", 200, 1.0).from(0)
    tween.tween_property($Player2, "position:x", 1080, 1.0).from(1280)
    tween.finished.connect(func(): current_state = State.FIGHT; $RoundTimer.start(60))
```

Why Tween? Smooth animations without AnimationPlayer. Alternative: Coroutines, but Tween is built-in.

### Round Timer
Add Timer "RoundTimer" to Main.

In _process:
```gdscript
if current_state == State.FIGHT:
    $UI/TimerLabel.text = str(int($RoundTimer.time_left))
```

On timeout: end_round()

### Win/Lose Conditions (Best of 3)
In end_round():
```gdscript
func end_round():
    current_state = State.END
    if $Player1.health > $Player2.health:
        rounds_p1 += 1
    else:
        rounds_p2 += 1
    if rounds_p1 >= 2 or rounds_p2 >= 2:
        show_victory()
    else:
        reset_round()

func reset_round():
    $Player1.health = $Player1.max_health
    $Player2.health = $Player2.max_health
    current_state = State.FIGHT
    $RoundTimer.start(60)
```

### Victory/Defeat Screens
Add CanvasLayer "VictoryScreen" (hidden) with Label.

In show_victory():
```gdscript
$VictoryScreen.visible = true
$VictoryScreen/Label.text = "Player " + ("1" if rounds_p1 > rounds_p2 else "2") + " Wins!"
```

Best practice: GameManager singleton for persistent data (e.g., unlocks).

For further reading: [Godot Docs - Tween](https://docs.godotengine.org/en/4.4/classes/class_tween.html)

## 6. AI Opponent

Extend Character for "AICharacter.gd" on Player2.

### Simple AI with Decision-Making (Attack, Block, Jump)
Add Timer "DecisionTimer".

In AICharacter.gd:
```gdscript
extends Character

func _ready():
    super._ready()
    $DecisionTimer.timeout.connect(make_decision)
    $DecisionTimer.start(1.0)

func make_decision():
    var choice = randi() % 5
    match choice:
        0: velocity.x = sign($Player1.position.x - position.x) * speed  # Move toward player
        1: if is_on_floor(): velocity.y = jump_velocity
        2: handle_attack("punch")
        3: handle_attack("kick")
        4: is_blocking = true; $BlockTimer.start(1.0)  # Temp block
```

Why randi? Simple randomness; scalable with weights.

### Difficulty Scaling
@export var difficulty: int = 1 (1-3)

In make_decision:
```gdscript
$DecisionTimer.wait_time = 1.0 / difficulty
# Weight choices: higher diff favors attacks (e.g., randf() < difficulty * 0.3 ? attack : other)
```

Best practice: AI as component—attach to any character for PVP/AI toggle.

For further reading: [Godot Docs - Timers](https://docs.godotengine.org/en/4.4/classes/class_timer.html)

## 7. Polish

### Adding Shadows & Smooth Movement for Shadow Fight–Style Aesthetics
Add Sprite2D "Shadow" (black circle texture) under Character.

In Character.gd _process:
```gdscript
$Shadow.position = Vector2(0, 50)  # At feet
$Shadow.modulate.a = 0.5
```

For smooth: Use lerp on velocity.x for acceleration.

Why? Mimics shadowy style; modulate for transparency. Alternative: Shader for dynamic shadows.

### Background Stages & Camera Movement
Make Stage a scene; add ParallaxBackground for depth.

In Main.gd _process:
```gdscript
$Camera.position.x = lerp($Camera.position.x, ($Player1.position.x + $Player2.position.x) / 2, 0.1)
$Camera.position.y = 400  # Fixed
```

Why lerp? Smooth follow; prevents jitter.

### Sound Effects & Background Music
Add AudioStreamPlayer "BGM" to Main (play in _ready).

Add AudioStreamPlayer2D "SFX" to Character; play on animation tracks (e.g., "punch_sound.ogg").

Why 2D? Positional audio; alternative: Global AudioBus for volume control.

### Smooth UI Transitions
In update health:
```gdscript
var tween = create_tween()
tween.tween_property($UI/HealthBarP1, "value", value, 0.2)
```

Best practice: AudioManager singleton for centralized sounds.

For further reading: [Godot Docs - Audio](https://docs.godotengine.org/en/4.4/tutorials/audio/index.html)

## 8. Expansion Ideas

### Character Selection Screen
Create "Menu.tscn" with Buttons. On click, set global (Autoload) var selected_char = "ninja"; load Main and instance corresponding Character variant (inherits base).

### Unlockable Moves or Weapons
Use singleton Progression: var unlocks = {"sword": false}; On win, unlock. In Character, if unlocks[weapon]: allow switch.

Save with ResourceSaver.

### Multiplayer Support (Local and Online)
Local: Add P2 inputs (arrows). Attach second InputHandler.

Online: Use Godot's MultiplayerAPI; make Main a multiplayer scene, sync position/health via rpc(). Start with ENet.

Best practice: Design inputs as components for easy netcode.

For further reading: [Godot Docs - Multiplayer](https://docs.godotengine.org/en/4.4/tutorials/networking/index.html)

## Summary Checklist
- [ ] Section 1: Project set up, nodes structured, assets imported.
- [ ] Section 2: Character built, animations/blending done, hit/hurtboxes working.
- [ ] Section 3: Controls mapped, combos with buffering and weapons.
- [ ] Section 4: Health/damage, knockback/stun, block/counter, specials.
- [ ] Section 5: Match intro, timer, rounds, victory screens.
- [ ] Section 6: AI decisions, difficulty.
- [ ] Section 7: Shadows/movement, camera, sounds, UI tweaks.
- [ ] Section 8: Ideas noted (optional).

Congrats on your prototype! Test, balance, and expand. If stuck, check Godot forums. Happy developing!