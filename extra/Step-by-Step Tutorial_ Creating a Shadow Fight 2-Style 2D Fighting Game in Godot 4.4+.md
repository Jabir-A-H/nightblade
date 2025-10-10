# Step-by-Step Tutorial: Creating a Shadow Fight 2-Style 2D Fighting Game in Godot 4.4+

Welcome, aspiring game developer! This comprehensive guide will walk you through building a 2D fighting game inspired by *Shadow Fight 2* using Godot Engine 4.4 or later. We will create a functional prototype featuring shadowy character aesthetics, fluid animations, a robust combo-based combat system, and a basic AI opponent with room for advanced expansion. This tutorial is designed for beginner Godot users, providing clear explanations of core concepts and step-by-step implementation. For those looking to delve deeper, each section will also include dedicated "For Advanced Users" subsections exploring more complex techniques and best practices.

We will primarily use GDScript, Godot's intuitive and powerful scripting language, known for its rapid prototyping capabilities. Throughout this tutorial, we will emphasize best practices for scalability, including modular scene design (creating reusable components), leveraging Godot's signal system for loose coupling between game elements, and utilizing scene inheritance for efficient character variations. This approach ensures that your project remains organized and easily expandable, allowing you to add new characters, stages, or features with minimal refactoring.

While this tutorial focuses on the game's core mechanics, you will need placeholder assets such as simple character spritesheets (e.g., for idle, walk, and attack poses), background images for your stages, and basic UI elements. You can find many free assets on platforms like OpenGameArt.org or itch.io by searching for "2D fighter sprites" or create your own simple placeholders using tools like Aseprite.

Let's begin our journey into creating a dynamic 2D fighting game!

## 1. Project Setup

### New Project Creation

Creating a new project in Godot is the first step towards bringing your game idea to life. It involves setting up the project directory, configuring basic display settings, and preparing the input map for player controls.

1.  **Open Godot Engine 4.4+**: Launch the Godot Engine. You will be greeted by the Project Manager.
2.  **Create a New Project**: Click on the "New Project" button. In the dialog that appears:
    *   **Project Name**: Enter `ShadowFightPrototype`. This will be the name of your game project.
    *   **Project Path**: Choose an empty folder on your computer where Godot will store all your project files. It's good practice to create a dedicated folder for each project.
    *   **Renderer**: Select "Forward+". This is the default and recommended renderer for most 2D and 3D projects in Godot 4+, offering a good balance of performance and features.
3.  **Create & Edit**: Click "Create & Edit" to finalize the project creation and open the Godot editor.

Once in the editor, we'll configure some essential project settings:

4.  **Project Settings**: Navigate to `Project > Project Settings` from the top menu bar.
    *   **Input Map**: Go to the `Input Map` tab. This is where you'll define custom actions (like "move_left", "punch", "jump") and assign keyboard keys, mouse buttons, or gamepad inputs to them. We will detail this in Section 3. For now, you can start by adding actions like `move_left`, `move_right`, `jump`, `punch`, `kick`, `block`, and `special`.
    *   **Display > Window**: In the `Window` section, set the `Viewport Width` to `1280` and `Viewport Height` to `720`. This establishes a standard 16:9 aspect ratio, common for fighting games, ensuring consistent visual presentation across different screens.
    *   **Physics > Common**: To ensure smooth and consistent combat, set the `Physics Ticks Per Second` to `60`. This means the physics engine will update 60 times per second, which is crucial for precise collision detection and character movement in a fast-paced fighting game.
    *   **V-Sync**: Enable `V-Sync` (Vertical Synchronization) in the `Display > Window` settings. V-Sync synchronizes the game's frame rate with your monitor's refresh rate, preventing screen tearing and providing a smoother visual experience.

**Why these settings?**
*   **Viewport Resolution**: While Godot can scale to any resolution, defining a base resolution like 1280x720 helps in designing your UI and game elements consistently. You can later enable `Stretch Mode` (under `Display > Window`) to `canvas_items` and `Stretch Aspect` to `expand` or `keep` to handle different screen sizes gracefully.
*   **Physics Ticks Per Second**: A higher physics tick rate (like 60 FPS) is vital for fighting games. It ensures that character movements, attack hitboxes, and collision detections are processed frequently and accurately, reducing the chance of missed inputs or unfair hits due to low update rates. A lower rate might lead to choppy movement or unreliable combat interactions.

### For Advanced Users: Version Control Integration

For any serious game development project, especially one that you plan to expand, integrating version control from the very beginning is a non-negotiable best practice. Version control systems (VCS) like Git allow you to track every change made to your project files, revert to previous versions, collaborate with others, and manage different development branches. Godot projects are highly compatible with Git.

1.  **Install Git**: If you don't have Git installed, download it from [git-scm.com](https://git-scm.com/).
2.  **Initialize a Git Repository**: Open your terminal or command prompt, navigate to your `ShadowFightPrototype` project folder, and run:
    ```bash
    git init
    ```
3.  **Create a `.gitignore` file**: In your project root, create a file named `.gitignore` and add Godot-specific entries to prevent unnecessary files (like temporary build files or user settings) from being tracked. A common `.gitignore` for Godot looks like this:
    ```
    .godot/
    *.import
    *.translation
    export_presets.cfg
    ```
    **Why `.gitignore`?** Godot generates several files (e.g., `.godot/` folder for cache, `.import` files for imported assets) that are specific to your local setup or can be regenerated. Tracking these in Git would lead to unnecessary conflicts and bloat your repository. Ignoring them keeps your repository clean and focused on essential project files.
4.  **Initial Commit**: Add all your project files and make your first commit:
    ```bash
    git add .
    git commit -m 


    ```
    Initial project setup
    ```

This practice will save you countless headaches down the line, especially as your project grows in complexity.

### Recommended Node Structure for a Fighting Game

Organizing your game scenes and nodes effectively is crucial for maintainability and scalability. In Godot, a node is the basic building block of a scene, and scenes themselves are collections of nodes. For a fighting game, a well-structured hierarchy allows for easy management of game elements like characters, stages, and user interfaces.

We will structure our game around a `Main` scene, which will act as the central hub, containing instances of our stage, characters, and UI elements. This modular approach means you can easily swap out stages, manage character instances, and overlay UI elements without affecting the core game logic.

Here’s a conceptual hierarchy diagram for our `Main` scene:

```
- Main (Node2D)  # The root node for the entire match, managing game flow.
  - Stage (Node2D)  # A container for all environment-related elements, making it easy to swap backgrounds.
    - Background (Sprite2D)  # For static or parallax backgrounds, adding visual depth.
    - Ground (StaticBody2D)  # Represents the floor for character collisions.
      - CollisionShape2D (RectangleShape2D)  # Defines the physical shape of the ground.
  - Player1 (CharacterBody2D)  # An instance of our reusable character scene for Player 1.
    - [Child nodes: Sprite2D, AnimationPlayer, AnimationTree, CollisionShape2D, Area2D for hit/hurtboxes—detailed in Section 2]
  - Player2 (CharacterBody2D)  # An instance of the same character scene for Player 2 (or AI opponent).
    - [Same as Player1, potentially flipped horizontally]
  - Camera (Camera2D)  # Follows the action, typically tracking the midpoint between players.
  - UI (CanvasLayer)  # A layer for all User Interface elements, ensuring they are unaffected by camera movement or game world scaling.
    - HealthBarPlayer1 (ProgressBar)  # Visual representation of Player 1's health.
    - HealthBarPlayer2 (ProgressBar)  # Visual representation of Player 2's health.
    - RoundTimer (Label)  # Displays the remaining time in a round.
    - RoundCounter (Label)  # Tracks the number of rounds won by each player.
    - MatchStateLabel (Label) # Displays messages like 


"Round 1", "Fight!", "K.O."
```

**To build this structure in Godot:**

1.  **Create the Main Scene**: In the Godot editor, go to `File > New Scene`. Select `2D Scene` (which creates a `Node2D` as the root) and rename the root node to `Main`. Save this scene as `Main.tscn` in your project root (e.g., `res://Main.tscn`).
2.  **Add Child Nodes**: Right-click on the `Main` node in the Scene panel and select `Add Child Node`. Add the following nodes, renaming them as specified in the diagram:
    *   `Node2D` (rename to `Stage`)
    *   `CharacterBody2D` (rename to `Player1`)
    *   `CharacterBody2D` (rename to `Player2`)
    *   `Camera2D` (rename to `Camera`)
    *   `CanvasLayer` (rename to `UI`)
3.  **Configure Stage and Ground**: Under the `Stage` node:
    *   Add a `Sprite2D` node (rename to `Background`). This will hold your background image.
    *   Add a `StaticBody2D` node (rename to `Ground`). This node is used for static objects that don't move but interact with physics (like the floor).
        *   Under `Ground`, add a `CollisionShape2D` node. In the Inspector, assign a `RectangleShape2D` to its `Shape` property. Adjust the `Extents` (half-width and half-height) of the `RectangleShape2D` to create a wide, flat ground. For a 1280px wide screen, a `width` of `1280` and `height` of `50` (so `extents` of `640, 25`) positioned at `y=550` (assuming the bottom of your screen is around `y=720`) would be a good starting point. This `CollisionShape2D` defines the physical boundary of your ground.

    **Why `StaticBody2D` for Ground?** `StaticBody2D` nodes are ideal for objects that are not meant to move or be affected by physics forces (like gravity or impulses) but still need to participate in collision detection. Using it for the ground ensures that your characters (which will be `CharacterBody2D`s) can stand and move on it without falling through, and it's computationally efficient because Godot doesn't need to calculate its movement.

4.  **Position Players**: For now, `Player1` and `Player2` are just empty `CharacterBody2D` nodes. We will replace these with instances of a reusable `Character.tscn` scene later. For initial placement, you can set their `position` property in the Inspector. For example, `Player1` at `(200, 500)` and `Player2` at `(1080, 500)` (these are arbitrary starting points, adjust based on your character sprite size and ground position).

5.  **Configure Camera**: Select the `Camera` node. In the Inspector, enable the `Current` property. This tells Godot to use this `Camera2D` for rendering. We will later add a script to this camera to make it follow the players dynamically.

6.  **Configure UI**: Under the `UI` (`CanvasLayer`) node, add the following:
    *   Two `ProgressBar` nodes (rename to `HealthBarPlayer1` and `HealthBarPlayer2`). These will visually represent the health of each player.
    *   A `Label` node (rename to `RoundTimer`). This will display the countdown timer for each round.
    *   Another `Label` node (rename to `RoundCounter`). This will show the current round number or score.
    *   A `Label` node (rename to `MatchStateLabel`). This will display messages like "Round 1", "Fight!", or "K.O.".

    **Why `CanvasLayer` for UI?** `CanvasLayer` nodes render their children on a separate layer, independent of the main viewport and camera. This is crucial for UI elements like health bars, timers, and score displays, as you want them to remain fixed on the screen regardless of camera movement or game world scaling. If UI elements were direct children of `Main` (a `Node2D`), they would move and scale with the camera, which is generally not desired for a HUD.

### Importing Placeholder Assets

Before we dive into character mechanics, let's prepare our project to receive the visual assets. Godot's FileSystem dock is where you manage all your project files, including images, sounds, and scenes.

1.  **Create Asset Folders**: In the `FileSystem` dock (usually on the bottom left of the editor), right-click on `res://` and select `New Folder`. Create the following folder structure to keep your assets organized:
    *   `assets/`
        *   `sprites/`
            *   `characters/`
            *   `backgrounds/`
        *   `ui/`
        *   `audio/`

    **Why this folder structure?** A well-organized asset folder makes it easier to locate specific files, especially as your project grows. It also helps in distinguishing between different types of assets and can simplify asset management if you work with a team.

2.  **Drag and Drop Assets**: Drag your placeholder image files (e.g., `fighter_idle.png`, `fighter_punch.png`, `arena_bg.png`, `health_bar.png`) directly from your computer's file explorer into the corresponding folders in Godot's `FileSystem` dock. Godot will automatically import them.

3.  **Configure Imported Assets**: Godot automatically imports common image formats as `Texture2D` resources. For spritesheets (images containing multiple animation frames), you might need to configure their import settings:
    *   Select a spritesheet image in the `FileSystem` dock.
    *   Go to the `Import` tab (usually next to the `Scene` tab in the Inspector). Here, you can adjust settings like `Filter` (for pixel art vs. smooth textures), `Repeat` (if the texture should tile), and `Animation > Loop` (if it's a single-row animation spritesheet).
    *   For slicing spritesheets into individual frames, you'll typically use an `AnimatedSprite2D` node or manually define regions in a `Sprite2D` or `AnimationPlayer`. We will cover this in more detail when setting up character animations.

4.  **Assign Background Texture**: Select the `Background` (`Sprite2D`) node under `Stage`. In the Inspector, drag your `arena_bg.png` (or similar background image) from the `FileSystem` dock into the `Texture` property of the `Sprite2D`. Adjust its `position` and `scale` as needed to fit your viewport.

### For Advanced Users: Asset Pipeline and Optimization

While drag-and-drop is convenient for placeholders, a more robust asset pipeline is essential for larger projects or when working with professional art assets.

*   **Source Control for Assets**: For large binary assets (like high-resolution textures or complex 3D models), consider using Git LFS (Large File Storage) if you're using Git. This keeps your main Git repository small while managing large files efficiently.
*   **Image Compression**: Godot offers various image compression options during import (e.g., `VRAM Compressed`, `Lossless`, `Lossy`). For final game builds, choosing appropriate compression can significantly reduce game size and memory usage. `VRAM Compressed` formats are often best for performance as they can be directly used by the GPU.
*   **Atlas Textures (Sprite Sheets)**: For 2D games, combining multiple small sprites into a single, larger texture atlas (spritesheet) is a common optimization. This reduces draw calls, improving rendering performance. Godot's `TexturePacker` (available as a plugin or external tool) can automate this. While `AnimatedSprite2D` handles basic spritesheets, for complex animations or many small UI elements, a texture atlas is more efficient.
*   **Resource Preloading**: For frequently used assets (like character sprites or common UI elements), consider preloading them using `preload()` or `load()` functions in GDScript. This ensures they are loaded into memory before they are needed, preventing hitches during gameplay. However, be mindful of memory usage; don't preload everything.

```gdscript
# Example of preloading a scene or resource
const PLAYER_SCENE = preload("res://scenes/player_character.tscn")
const PUNCH_SFX = preload("res://assets/audio/punch.wav")

func _ready():
    var player_instance = PLAYER_SCENE.instantiate()
    add_child(player_instance)
    $AudioPlayer.stream = PUNCH_SFX
    $AudioPlayer.play()
```

--- 

## 2. Character System

Now that our project is set up, let's dive into the heart of any fighting game: the characters. In Godot, characters are typically implemented using `CharacterBody2D` nodes, which provide robust collision detection and movement capabilities. We will create a reusable `Character.tscn` scene that can be instanced for both the player and the AI opponent, promoting modularity and ease of modification.

### Creating Player Characters (Nodes, Scripts)

Our `Character.tscn` will serve as the blueprint for all fighters. It will contain the necessary nodes for visuals, animation, collision, and hit detection.

1.  **Create a New Character Scene**: Go to `File > New Scene`. Select `2D Scene` and change the root node type to `CharacterBody2D` (you can do this by right-clicking the `Node2D` root, selecting `Change Type`, and searching for `CharacterBody2D`). Rename the root node to `Character`. Save this scene as `Character.tscn` in `res://scenes/characters/`.

    **Why `CharacterBody2D`?** `CharacterBody2D` is specifically designed for player-controlled characters or AI-controlled entities that need to move and interact with the physics world without being directly affected by physics forces like gravity or impulses (unless you explicitly apply them). Unlike `RigidBody2D` (which is physics-driven) or `StaticBody2D` (which is immobile), `CharacterBody2D` gives you precise, script-based control over movement while still handling collision detection efficiently. Its `move_and_slide()` method is perfect for smooth character movement and collision response.

2.  **Add Child Nodes to `Character`**: Right-click on the `Character` node and add the following child nodes:
    *   `Sprite2D` (rename to `Visuals`): This node will display your character's sprite. Initially, you can assign a placeholder texture to its `Texture` property.
    *   `AnimationPlayer` (rename to `AnimationPlayer`): This node will manage all your character's animations (idle, walk, punch, kick, etc.).
    *   `AnimationTree` (rename to `AnimationTree`): This node is crucial for blending and transitioning between different animations smoothly, creating a more natural feel.
    *   `CollisionShape2D` (rename to `BodyCollision`): This node defines the main physical shape of your character for collision with the environment and other characters. In the Inspector, assign a `CapsuleShape2D` to its `Shape` property. A capsule shape is often ideal for characters as it provides a good approximation of a standing figure and rolls smoothly over obstacles. Adjust its `Radius` and `Height` to fit your character's visual size (e.g., `Radius: 20`, `Height: 100`).
    *   `Area2D` (rename to `Hitbox`): This node will be used to detect when your character's attacks connect with an opponent. It's an `Area2D` because it detects overlaps rather than blocking movement. Initially, this will be disabled.
        *   Under `Hitbox`, add a `CollisionShape2D`. This will define the actual shape of your attack (e.g., a `RectangleShape2D` for a punch). This `CollisionShape2D` should be disabled by default and only enabled when an attack animation plays.
    *   `Area2D` (rename to `Hurtbox`): This node will detect when your character is hit by an opponent's attack. It also uses `Area2D` for overlap detection.
        *   Under `Hurtbox`, add a `CollisionShape2D`. This `CollisionShape2D` should cover the main body of your character, similar to `BodyCollision`, but its purpose is solely for receiving damage. This will typically be enabled at all times.

Here’s the hierarchy diagram for our `Character.tscn`:

```
- Character (CharacterBody2D)
  - Visuals (Sprite2D)
  - AnimationPlayer
  - AnimationTree
  - BodyCollision (CollisionShape2D)  # Main character body collision
  - Hitbox (Area2D)
    - CollisionShape2D  # Attack detection area (disabled by default)
  - Hurtbox (Area2D)
    - CollisionShape2D  # Damage reception area (always enabled)
```

3.  **Attach a Script to `Character`**: Select the `Character` node and click the `Attach Script` button (scroll icon). Create a new GDScript file named `Character.gd` in `res://scripts/`.

    **Why a separate script for `Character`?** By attaching a script directly to the `CharacterBody2D` root of our `Character.tscn` scene, we encapsulate all character-specific logic (movement, health, animations, combat) within a single, reusable unit. This makes it easy to instance multiple characters in your game, and any changes to the `Character.gd` script will apply to all instances, promoting consistency and reducing code duplication.

4.  **Basic Character Script Setup (`Character.gd`)**:

    Open `Character.gd` and add the following basic variables and functions. These will define the character's core attributes and initial behavior.

    ```gdscript
    extends CharacterBody2D

    # Exported variables allow you to easily tweak these values in the Inspector
    # for each character instance without modifying the script directly.
    @export var max_health: int = 100
    @export var speed: float = 200.0
    @export var jump_velocity: float = -400.0 # Negative for upward movement in 2D
    @export var gravity: float = 980.0  # Matches Godot's default Project Settings physics

    var health: int = max_health
    var facing_right: bool = true  # Tracks character's facing direction for sprite flipping
    var is_attacking: bool = false # Flag to prevent movement during attacks
    var is_stunned: bool = false   # Flag for stun mechanics

    # Node references (using @onready for safety and performance)
    @onready var visuals: Sprite2D = $Visuals
    @onready var animation_player: AnimationPlayer = $AnimationPlayer
    @onready var animation_tree: AnimationTree = $AnimationTree
    @onready var hitbox_area: Area2D = $Hitbox
    @onready var hurtbox_area: Area2D = $Hurtbox

    func _ready():
        # Activate the AnimationTree when the character is ready
        animation_tree.active = true
        # Initialize health to max health
        health = max_health
        # Ensure hitbox is disabled by default
        hitbox_area.get_node("CollisionShape2D").disabled = true

    func _physics_process(delta: float):
        # Apply gravity if the character is not on the floor
        if not is_on_floor():
            velocity.y += gravity * delta

        # Move the character based on its current velocity and handle collisions
        # Vector2.UP defines which direction is 


up for `move_and_slide()` to correctly identify the floor.
        move_and_slide(velocity, Vector2.UP)

    # For Advanced Users: Input handling will be moved here later
    # For now, basic movement will be handled in _process or specific input functions.
    ```

**Why `@export` and `@onready`?**
*   **`@export`**: This keyword exposes a variable to the Godot editor's Inspector panel. This is incredibly useful for game design and balancing. Instead of hardcoding values like `max_health` or `speed` directly into the script, you can adjust them for different character instances (e.g., a fast, low-health character vs. a slow, high-health character) without ever touching the code. This promotes rapid iteration and easier balancing.
*   **`@onready`**: This keyword ensures that a variable is assigned its value only after the node and all its children have entered the scene tree. This prevents common errors where you try to access a child node (e.g., `$AnimationPlayer`) before it's fully initialized, which can lead to `null` reference errors. It's a safer and more performant way to get references to child nodes compared to getting them in `_ready()` or `_init()`.

### For Advanced Users: Scene Inheritance for Character Variations

One of Godot's most powerful features for managing complex projects is scene inheritance. Instead of creating entirely new scenes for each character (e.g., `Ninja.tscn`, `Samurai.tscn`), you can create a base `Character.tscn` and then inherit from it to create specialized character scenes. This means all common properties, scripts, and nodes from the base scene are automatically included in the inherited scene, and you only need to add or override what's unique to the new character.

**How to use Scene Inheritance:**
1.  Save your `Character.tscn` as the base scene.
2.  To create a new character, right-click on `Character.tscn` in the `FileSystem` dock and select `New Inherited Scene`. Save this new scene as, for example, `Ninja.tscn`.
3.  Now, `Ninja.tscn` will have all the nodes and script from `Character.tscn`. You can:
    *   Change the `Visuals` (Sprite2D) texture to the Ninja's specific sprite.
    *   Override `@export` variables in the Inspector (e.g., set `speed` to `250.0` for the Ninja).
    *   Add new nodes specific to the Ninja (e.g., a unique weapon node).
    *   Extend the `Character.gd` script by attaching a new script to `Ninja.tscn` (e.g., `Ninja.gd`) that `extends 


Character.gd` to add Ninja-specific abilities or modify existing ones.

This approach is incredibly powerful for managing a roster of characters, as changes to the base `Character.tscn` (e.g., adding a new common combat mechanic) will automatically propagate to all inherited character scenes, saving immense development time.

### Animations: Idle, Walk, Jump, Punch, Kick, Block, Special Move

Animations are crucial for bringing your characters to life and providing visual feedback to the player. In Godot, `AnimationPlayer` is used to define individual animations, and `AnimationTree` is used to blend and transition between these animations smoothly.

1.  **Create Animations in `AnimationPlayer`**: Select the `AnimationPlayer` node under your `Character` scene. In the `Animation` dock (usually at the bottom of the editor), click the `Animation` button and select `New`. Create the following animations:
    *   `idle`: A looping animation of your character standing still.
    *   `walk`: A looping animation of your character walking.
    *   `jump_start`: The initial frames of a jump.
    *   `jump_loop`: A looping animation for the character in mid-air.
    *   `jump_end`: The landing frames after a jump.
    *   `punch`: A quick, non-looping animation for a basic punch attack.
    *   `kick`: A quick, non-looping animation for a basic kick attack.
    *   `block`: A non-looping animation for blocking an attack.
    *   `special_move`: A more elaborate, non-looping animation for a special attack.

    **How to create keyframes:**
    *   Select your `Visuals` (`Sprite2D`) node. In the `AnimationPlayer` dock, make sure your newly created animation (e.g., `idle`) is selected.
    *   Click the `Add Track` button (the plus icon) and select `Property Track`. Choose `Visuals:texture` if you are using individual image files for each frame, or `Visuals:frame` if you are using a spritesheet and changing frames. You can also add tracks for `Visuals:position`, `Visuals:rotation`, or `Visuals:scale` to animate movement or effects.
    *   Move the timeline cursor to the desired time, change the property value (e.g., select the next texture or frame), and click the key icon next to the property in the Inspector to create a keyframe. Repeat this for all frames of your animation.
    *   For looping animations (like `idle`, `walk`), ensure the `Loop` button is enabled in the `AnimationPlayer` toolbar.

    **Why `AnimationPlayer`?** `AnimationPlayer` is Godot's general-purpose animation node. It can animate any property of any node in your scene tree, not just sprites. This flexibility allows you to animate character movement, UI elements, camera effects, and even call functions at specific points in an animation (using `Call Method Track`).

2.  **Animation Blending & Transitions with `AnimationTree`**: The `AnimationTree` node allows for complex animation state management, blending, and transitions, making character movement feel much more natural than simply playing one animation after another.

    *   Select the `AnimationTree` node under your `Character` scene. In the Inspector, set its `Anim Player` property to point to your `AnimationPlayer` node.
    *   Set the `Tree Root` property to `AnimationNodeStateMachine`. This is a powerful tool for defining states (like `idle`, `walk`, `jump`) and transitions between them.
    *   Double-click the `AnimationTree` node to open its editor in the bottom panel. You'll see a graph editor.
    *   Right-click in the graph and select `Add Animation`. Add all the animations you created in `AnimationPlayer` (e.g., `idle`, `walk`, `jump_start`, `punch`, `kick`, `block`, `special_move`).
    *   **Set Initial State**: Right-click on the `idle` animation node and select `Set as starting point`.
    *   **Create Transitions**: Drag a connection from one animation node to another to create a transition. For example, from `idle` to `walk`, and from `walk` back to `idle`.
        *   Select a transition arrow. In the Inspector, you can set `Transition Mode` (e.g., `Sync` for synchronized playback, `At End` to transition when the current animation finishes) and `Advance Condition`. `Advance Condition` is a boolean parameter that, when true, triggers the transition. For `idle` to `walk`, you might create a new parameter (click the `+` button in the `Parameters` section of the `AnimationTree` editor, choose `Boolean`) named `is_moving`. Set the `Advance Condition` for `idle` -> `walk` to `is_moving` and for `walk` -> `idle` to `!is_moving`.
    *   **Add `BlendSpace1D` for directional movement**: For animations like `walk` that might vary based on speed or direction, you can use `AnimationNodeBlendSpace1D`. For example, you could have `walk_slow` and `walk_fast` animations and blend between them based on the character's speed. For a 2D fighting game, a `BlendSpace1D` might be useful for blending between a forward walk and a backward walk, or a light punch and a heavy punch.
        *   Right-click in the `AnimationTree` editor, select `Add BlendSpace1D`. Double-click it to enter its editor. Set its `Min Value` and `Max Value` (e.g., -1.0 to 1.0 for horizontal movement). Drag your `walk` animation onto the blend space. You can add multiple walk animations (e.g., `walk_forward`, `walk_backward`) and position them on the blend axis. Then, connect this `BlendSpace1D` node to your State Machine.

    **Why `AnimationTree`?** While `AnimationPlayer` is good for individual animations, `AnimationTree` excels at managing complex animation logic. It allows for: 
    *   **Smooth Blending**: Transitions between animations (e.g., from `idle` to `walk`) can be blended over a specified duration, preventing jarring cuts.
    *   **State Machines**: Define different states for your character (e.g., `Idle`, `Walking`, `Jumping`, `Attacking`) and control how the character transitions between these states based on game logic.
    *   **Blend Spaces**: Blend multiple animations based on a parameter (e.g., blend between a walk and run animation based on character speed).
    *   **Animation Layers**: Play multiple animations simultaneously (e.g., a walking animation on the lower body and a punching animation on the upper body).

3.  **Update Character Script for Animation Control (`Character.gd`)**:

    Now, let's connect our `AnimationTree` to our character's movement and actions in `Character.gd`.

    ```gdscript
    # Add these to your @onready variables in Character.gd
    @onready var anim_state = animation_tree.get("parameters/playback") # For StateMachine control

    # Add this function to handle animation updates
    func update_animations():
        if is_on_floor():
            if velocity.x != 0:
                anim_state.travel("walk")
                # For BlendSpace1D for directional walk, if you implemented it:
                # animation_tree.set("parameters/walk_blend/blend_position", sign(velocity.x))
            else:
                anim_state.travel("idle")
        else:
            # For jumping, you might have jump_start, jump_loop, jump_end
            # This is a simplified example. You'd check velocity.y to determine jump_start/loop/end
            anim_state.travel("jump_loop") # Or jump_start/jump_end based on context

    # Call update_animations in _physics_process after move_and_slide()
    func _physics_process(delta: float):
        # ... (existing gravity and move_and_slide code)

        update_animations()
    ```

    **Explanation:**
    *   `anim_state = animation_tree.get("parameters/playback")`: This line gets a reference to the `AnimationNodeStateMachinePlayback` object, which allows you to control the state machine programmatically. The path `"parameters/playback"` is standard for `AnimationNodeStateMachine`.
    *   `anim_state.travel("animation_name")`: This method tells the state machine to transition to the specified animation state. The `AnimationTree` will then handle the blending based on the transitions you set up in the editor.
    *   We call `update_animations()` in `_physics_process` because animation state often depends on physics-related properties like `velocity` and `is_on_floor()`.

### For Advanced Users: Advanced Animation Techniques

*   **Animation Layers and Additive Blending**: For more complex characters, you might want to play multiple animations simultaneously. For example, a character might be walking (base layer) while also performing a hand gesture (upper body layer). `AnimationTree` supports multiple animation layers and additive blending, where one animation's changes are added on top of another. This is particularly useful for fighting games where you might have a base movement animation combined with an attack animation.
*   **Root Motion**: For highly realistic character movement, especially in 3D but also applicable in 2D, Godot supports root motion. Instead of moving the `CharacterBody2D` directly via `velocity`, the character's movement is driven by the animation itself. The `AnimationPlayer` can bake the root motion into the animation, and `CharacterBody2D` can then apply this motion. This ensures that the character's visual movement perfectly matches its physical movement, preventing foot sliding.
*   **Animation Callbacks/Signals**: You can add `Call Method Tracks` or `Audio Tracks` directly within your `AnimationPlayer` animations. This allows you to trigger specific functions (e.g., `enable_hitbox()`, `play_punch_sfx()`) or play sound effects at precise moments during an animation. This is extremely powerful for synchronizing gameplay events with visual and audio cues.

### Hitboxes & Hurtboxes using `Area2D` and `CollisionShape2D`

In fighting games, precise hit detection is paramount. We use `Area2D` nodes for hitboxes (the attacking part) and hurtboxes (the vulnerable part) because they detect overlaps without causing physical collisions. This allows attacks to pass through characters while still registering a hit.

1.  **Configure `Hitbox` and `Hurtbox` Nodes**: You've already added `Hitbox` and `Hurtbox` (`Area2D` nodes) with `CollisionShape2D` children to your `Character.tscn`.
    *   **`Hitbox`**: Select the `CollisionShape2D` under `Hitbox`. In the Inspector, ensure its `Disabled` property is checked. We will enable this `CollisionShape2D` only when an attack animation is playing. Adjust its `Shape` (e.g., `RectangleShape2D` or `CapsuleShape2D`) and `Extents`/`Radius` to represent the area of your character's attack (e.g., a fist or foot).
    *   **`Hurtbox`**: Select the `CollisionShape2D` under `Hurtbox`. Ensure its `Disabled` property is **unchecked**. This `CollisionShape2D` should cover the main body of your character. Adjust its `Shape` and `Extents`/`Radius` to match your character's body shape. This will be active at all times to detect incoming attacks.

2.  **Collision Layers and Masks**: To ensure that hitboxes only interact with hurtboxes (and not with other hitboxes or the environment), we use Godot's collision layers and masks. This is a fundamental concept for efficient and accurate collision detection.
    *   Go to `Project > Project Settings > Layer Names > 2D Physics`. Rename `Layer 1` to `Players` and `Layer 2` to `Hitboxes`.
    *   Select your `Character` (`CharacterBody2D`) node. In the Inspector, under `Collision > Collision`, set its `Collision Layer` to `Players` (check `Layer 1`) and its `Collision Mask` to `Players` (check `Layer 1`). This means characters will collide physically with other characters.
    *   Select your `Hitbox` (`Area2D`) node. In the Inspector, under `Collision > Collision`, set its `Collision Layer` to `Hitboxes` (check `Layer 2`) and its `Collision Mask` to `Players` (check `Layer 1`). This means hitboxes will only detect `Players` (i.e., their `Hurtbox`es, which are children of `CharacterBody2D`s).
    *   Select your `Hurtbox` (`Area2D`) node. In the Inspector, under `Collision > Collision`, set its `Collision Layer` to `Players` (check `Layer 1`) and its `Collision Mask` to `Hitboxes` (check `Layer 2`). This means hurtboxes will only detect `Hitboxes`.

    **Why Collision Layers and Masks?** This system allows you to precisely control which physics objects interact with each other. Instead of checking every possible collision, you define groups (layers) and specify which groups can detect or collide with others (masks). This is crucial for performance and preventing unintended interactions (e.g., a punch hitting your own character).

3.  **Connect Signals for Hit Detection**: `Area2D` nodes emit signals when other areas or bodies enter or exit them. We will use the `area_entered` signal for our `Hurtbox` to detect when it's hit by a `Hitbox`.

    *   Select the `Hurtbox` (`Area2D`) node. In the `Node` dock (next to the Inspector), go to the `Signals` tab.
    *   Find the `area_entered(area: Area2D)` signal, double-click it. Connect it to your `Character.gd` script. Godot will automatically create a function like `_on_hurtbox_area_entered(area: Area2D)`.

4.  **Implement Damage Logic in `Character.gd`**:

    ```gdscript
    # Add this function to Character.gd
    func _on_hurtbox_area_entered(area: Area2D):
        # Check if the entering area is an opponent's hitbox
        # We can identify hitboxes by checking their collision layer or by adding them to a group.
        # Let's add all hitboxes to a group named "hitbox" for easy identification.
        if area.is_in_group("hitbox"):
            # Ensure the hitbox belongs to an opponent, not self
            # This check is important for multiplayer or when characters can hit themselves (rare).
            if area.owner != self:
                var damage_amount = 10 # Placeholder damage value
                take_damage(damage_amount, area.global_position) # Pass hitbox position for knockback direction

    # Add this new function to handle taking damage
    func take_damage(amount: int, hit_position: Vector2):
        health -= amount
        health = clamp(health, 0, max_health) # Ensure health doesn't go below 0 or above max_health
        print("Character took ", amount, " damage. Health: ", health) # For debugging

        # Emit a signal to update the UI (e.g., health bar)
        # We'll define this signal later in the UI section.
        # emit_signal("health_changed", health)

        # Apply knockback (detailed in Combat Mechanics section)
        # Calculate knockback direction based on hit_position
        var knockback_direction = (global_position - hit_position).normalized()
        # Apply a temporary force or set velocity for knockback
        velocity += knockback_direction * 300 # Adjust knockback force as needed

        if health <= 0:
            die() # Trigger character death/defeat logic

    func die():
        print("Character died!")
        # Play death animation, disable collision, etc.
        # emit_signal("character_died", self)
        queue_free() # For now, just remove the character from the scene
    ```

    **Explanation:**
    *   `area.is_in_group("hitbox")`: Before this works, you need to add your `Hitbox` (`Area2D`) node to a group named `hitbox`. Select the `Hitbox` node, go to the `Node` dock, select the `Groups` tab, type `hitbox` in the `Add to Group` field, and click `Add`.
    *   `area.owner != self`: This crucial check prevents a character's own hitbox from damaging itself. `area.owner` refers to the root node of the scene that the `Area2D` belongs to (in this case, our `Character` node).
    *   `take_damage(amount, hit_position)`: This function is called when the character is hit. It reduces health, clamps it, and prints a debug message. We also pass the `hit_position` to calculate knockback direction.
    *   `clamp(health, 0, max_health)`: This function ensures that the `health` variable always stays within the valid range of 0 to `max_health`.
    *   `die()`: A placeholder function for handling character defeat. For now, it just prints a message and removes the character from the scene.

### For Advanced Users: Advanced Hitbox/Hurtbox Management

*   **Multiple Hitboxes/Hurtboxes**: Characters can have multiple hitboxes (e.g., a separate hitbox for a sword, a projectile, or different parts of a combo) and multiple hurtboxes (e.g., head, torso, legs, each with different damage multipliers). You can achieve this by adding more `Area2D` nodes with `CollisionShape2D` children to your character scene and managing their activation/deactivation via `AnimationPlayer` tracks or code.
*   **Hitbox Data**: Instead of a fixed `damage_amount`, you can store damage, knockback force, stun duration, and other properties directly within the `Hitbox` node itself (e.g., using `@export` variables on a custom `Hitbox.gd` script attached to the `Hitbox` `Area2D`). When the `Hurtbox` detects a hit, it can then query the `Hitbox` for these values, making your attacks more modular and data-driven.
*   **Frame-Perfect Hit Detection**: For competitive fighting games, hit detection needs to be extremely precise. This often involves careful synchronization of animation frames with hitbox activation/deactivation and ensuring that physics updates (where collisions are checked) are consistent. Using `_physics_process` for movement and collision checks, and ensuring your `Physics Ticks Per Second` is high (e.g., 60 or 120), is key.
*   **Collision Filtering**: For complex scenarios, you might want to filter collisions even further. Godot allows you to define custom `PhysicsMaterial` resources to control friction and bounce, and you can use `set_collision_mask_value()` and `set_collision_layer_value()` in code to dynamically change collision interactions.

--- 

## 3. Controls & Input

Effective and responsive controls are paramount in a fighting game. Godot's `InputMap` system provides a flexible way to define input actions, allowing players to customize their keybindings. We'll cover basic movement and attack inputs, and then delve into implementing a smooth combo system.

### Mapping Controls for Movement and Attacks

1.  **Define Input Actions in Project Settings**: Go to `Project > Project Settings > Input Map`.
    *   For each action, type the `Action` name (e.g., `move_left`, `move_right`, `jump`, `punch`, `kick`, `block`, `special`) and click `Add`.
    *   Once an action is created, click the `+` icon next to it to add a physical input event. Select `Physical Key` for keyboard keys, `Mouse Button` for mouse clicks, or `Joy Button` for gamepad buttons. For example:
        *   `move_left`: `A` key
        *   `move_right`: `D` key
        *   `jump`: `Space` key
        *   `punch`: `J` key
        *   `kick`: `K` key
        *   `block`: `L` key
        *   `special`: `O` key

    **Why `InputMap`?** Using `InputMap` is a best practice because it decouples your game logic from specific hardware inputs. Instead of checking `Input.is_key_pressed(KEY_A)`, you check `Input.is_action_pressed("move_left")`. This makes it easy for players to remap controls in an options menu without changing your code, and it simplifies supporting different input devices (keyboard, gamepad, etc.).

2.  **Handle Input in `Character.gd`**: Now, let's modify our `Character.gd` script to read these input actions and translate them into character movement and actions.

    ```gdscript
    # Modify _physics_process in Character.gd
    func _physics_process(delta: float):
        # Apply gravity if the character is not on the floor
        if not is_on_floor():
            velocity.y += gravity * delta

        # Handle horizontal movement input
        var input_direction = Input.get_axis("move_left", "move_right")
        # If not attacking or stunned, allow movement
        if not is_attacking and not is_stunned:
            velocity.x = input_direction * speed
        else:
            velocity.x = 0 # Stop horizontal movement if attacking or stunned

        # Handle jump input
        if Input.is_action_just_pressed("jump") and is_on_floor() and not is_attacking and not is_stunned:
            velocity.y = jump_velocity

        # Handle attack inputs
        if Input.is_action_just_pressed("punch") and not is_attacking and not is_stunned:
            perform_attack("punch")
        elif Input.is_action_just_pressed("kick") and not is_attacking and not is_stunned:
            perform_attack("kick")
        # Add block and special move later

        # Flip sprite based on movement direction
        if velocity.x > 0:
            visuals.flip_h = false # Facing right
            facing_right = true
        elif velocity.x < 0:
            visuals.flip_h = true  # Facing left
            facing_right = false

        # Move the character and handle collisions
        move_and_slide(velocity, Vector2.UP)

        update_animations()

    # Add this new function to handle different attacks
    func perform_attack(attack_name: String):
        is_attacking = true
        animation_player.play(attack_name) # Play the corresponding animation
        # Connect animation finished signal to reset is_attacking
        animation_player.animation_finished.connect(on_attack_animation_finished, CONNECT_ONE_SHOT)

        # Enable hitbox during attack animation (more precise control via AnimationPlayer tracks is better)
        # For simplicity, we'll enable it here and disable when animation finishes.
        hitbox_area.get_node("CollisionShape2D").disabled = false

    func on_attack_animation_finished(anim_name: String):
        is_attacking = false
        hitbox_area.get_node("CollisionShape2D").disabled = true # Disable hitbox
        # Disconnect the signal to prevent multiple connections
        animation_player.animation_finished.disconnect(on_attack_animation_finished)
    ```

    **Explanation:**
    *   `Input.get_axis("move_left", "move_right")`: This function returns `-1` if `move_left` is pressed, `1` if `move_right` is pressed, `0` if neither or both are pressed. This is a convenient way to get a directional input value.
    *   `Input.is_action_just_pressed("action_name")`: This checks if the action was just pressed in the current frame. It's ideal for one-shot actions like jumping or initiating an attack.
    *   `visuals.flip_h`: This property of `Sprite2D` allows you to flip the sprite horizontally, useful for making the character face the correct direction.
    *   `perform_attack(attack_name)`: This new function centralizes attack logic. It sets `is_attacking` to `true` (to prevent movement during attack), plays the animation, and connects a one-shot signal to `on_attack_animation_finished`.
    *   `CONNECT_ONE_SHOT`: This flag ensures that the `on_attack_animation_finished` function is called only once when the animation finishes, and then the signal connection is automatically disconnected. This prevents issues with multiple connections.

### For Advanced Users: Input Buffering and Combo System

Implementing a robust combo system often requires more than just checking `is_action_just_pressed`. Fighting games typically use an **input buffer** to allow players to input commands slightly before they are needed, making combos feel more forgiving and responsive. A **state machine** can then interpret these buffered inputs to trigger specific combo sequences.

**Input Buffer Implementation:**

An input buffer is essentially a queue that stores recent player inputs for a short duration. This allows the game to recognize combos even if the inputs aren't perfectly timed.

1.  **Add Buffer Variables to `Character.gd`**:

    ```gdscript
    # Inside Character.gd class variables
    var input_buffer: Array[String] = []
    const BUFFER_SIZE = 10 # Store up to 10 recent inputs
    const BUFFER_DURATION = 0.3 # Inputs expire after 0.3 seconds
    var buffer_timer: float = 0.0

    # Define your combo sequences
    const COMBOS = {
        "punch_punch_kick": ["punch", "punch", "kick"],
        "kick_punch": ["kick", "punch"],
        # Add more combos here
    }
    ```

2.  **Populate and Manage Buffer in `_process`**: `_process` is suitable for input handling as it runs every frame, regardless of physics updates.

    ```gdscript
    func _process(delta: float):
        # Add new inputs to buffer
        if Input.is_action_just_pressed("punch"):
            add_input_to_buffer("punch")
        if Input.is_action_just_pressed("kick"):
            add_input_to_buffer("kick")
        if Input.is_action_just_pressed("jump"):
            add_input_to_buffer("jump")
        # Add other actions as needed

        # Clear old inputs from buffer (simple time-based expiry)
        buffer_timer += delta
        if buffer_timer >= BUFFER_DURATION:
            if not input_buffer.is_empty():
                input_buffer.pop_front() # Remove oldest input
            buffer_timer = 0.0

        # Check for combos (call this before handling single inputs to prioritize combos)
        check_for_combos()

    func add_input_to_buffer(action: String):
        input_buffer.append(action)
        if input_buffer.size() > BUFFER_SIZE:
            input_buffer.pop_front() # Keep buffer size limited
        buffer_timer = 0.0 # Reset timer on new input

    func check_for_combos():
        if is_attacking or is_stunned: return # Cannot combo while attacking or stunned

        for combo_name in COMBOS:
            var combo_sequence = COMBOS[combo_name]
            if input_buffer.size() >= combo_sequence.size():
                # Check if the end of the buffer matches the combo sequence
                var buffer_slice = input_buffer.slice(input_buffer.size() - combo_sequence.size(), input_buffer.size())
                if buffer_slice == combo_sequence:
                    print("Combo executed: ", combo_name)
                    perform_combo(combo_name)
                    input_buffer.clear() # Clear buffer after successful combo
                    return # Only execute one combo at a time

    func perform_combo(combo_name: String):
        match combo_name:
            "punch_punch_kick":
                # Play a specific combo animation or sequence of animations
                animation_player.play("combo_punch_punch_kick")
                # Enable/disable specific hitboxes for the combo
                # ...
            "kick_punch":
                animation_player.play("combo_kick_punch")
                # ...
            # Add more combo logic here
        is_attacking = true # Set attacking flag for the duration of the combo
        animation_player.animation_finished.connect(on_attack_animation_finished, CONNECT_ONE_SHOT)
        hitbox_area.get_node("CollisionShape2D").disabled = false # Enable hitbox for combo
    ```

    **Explanation:**
    *   `input_buffer`: An array that stores the string names of recently pressed input actions.
    *   `BUFFER_SIZE` and `BUFFER_DURATION`: Control how many inputs are stored and for how long they remain valid. A short duration (e.g., 0.3 seconds) makes combos more precise, while a longer duration makes them more forgiving.
    *   `_process(delta)`: This function is called every frame and is ideal for handling input and updating the buffer. `_physics_process` is for physics-related logic.
    *   `add_input_to_buffer()`: Adds a new input action to the buffer and manages its size.
    *   `check_for_combos()`: Iterates through defined `COMBOS` and checks if any sequence matches the end of the `input_buffer`. `slice()` is used to get a sub-array of the buffer.
    *   `perform_combo()`: Triggers the specific animation and logic for the detected combo. It also clears the buffer to prevent accidental re-triggering.

**Weapon Types and Attacks:**

To incorporate different weapon types, you can extend your `Character` scene or create a separate `Weapon` scene that can be attached to the character. Each weapon would have its own set of animations, hitboxes, and damage properties.

1.  **Weapon Scene (`Weapon.tscn`)**: Create a new scene with a `Node2D` root (rename to `Weapon`). Add a `Sprite2D` for the weapon's visual, and an `Area2D` for its hitbox.

    ```
    - Weapon (Node2D)
      - Sprite2D (WeaponVisual)
      - WeaponHitbox (Area2D)
        - CollisionShape2D
    ```

2.  **Weapon Script (`Weapon.gd`)**: Attach a script to the `Weapon` node.

    ```gdscript
    extends Node2D

    @export var damage: int = 20
    @export var knockback_force: float = 400.0
    @export var stun_duration: float = 0.5

    @onready var weapon_hitbox: Area2D = $WeaponHitbox

    func _ready():
        weapon_hitbox.get_node("CollisionShape2D").disabled = true # Disabled by default
        weapon_hitbox.add_to_group("hitbox") # Add to the hitbox group

    func enable_hitbox():
        weapon_hitbox.get_node("CollisionShape2D").disabled = false

    func disable_hitbox():
        weapon_hitbox.get_node("CollisionShape2D").disabled = true

    # You might connect weapon_hitbox.area_entered to a function here
    # or let the character's hurtbox handle the detection.
    ```

3.  **Integrate Weapon into Character**: In your `Character.tscn`, instance the `Weapon.tscn` as a child of your `Visuals` (`Sprite2D`) node, or attach it to a specific `Bone2D` if you're using skeletal animation. Position it correctly.

4.  **Trigger Weapon Attacks**: In your `Character.gd` `perform_attack` or `perform_combo` functions, you would now call the `enable_hitbox()` and `disable_hitbox()` methods on your equipped weapon at the appropriate times during the animation.

    ```gdscript
    # In Character.gd, add a reference to the equipped weapon
    @onready var equipped_weapon: Weapon = $Visuals/Weapon # Adjust path as needed

    func perform_attack(attack_name: String):
        is_attacking = true
        animation_player.play(attack_name)
        animation_player.animation_finished.connect(on_attack_animation_finished, CONNECT_ONE_SHOT)

        # Instead of enabling character's main hitbox, enable weapon's hitbox
        if equipped_weapon:
            equipped_weapon.enable_hitbox()

    func on_attack_animation_finished(anim_name: String):
        is_attacking = false
        if equipped_weapon:
            equipped_weapon.disable_hitbox()
        animation_player.animation_finished.disconnect(on_attack_animation_finished)
    ```

    **Why this approach for weapons?**
    *   **Modularity**: Each weapon is its own self-contained scene, making it easy to create new weapons, modify existing ones, and swap them out at runtime.
    *   **Data-Driven**: Weapon properties (damage, knockback) are defined directly on the `Weapon` scene/script, centralizing weapon data.
    *   **Animation Synchronization**: You can use `Call Method Tracks` in your `AnimationPlayer` to precisely enable and disable the weapon's hitbox during the attack animation, ensuring accurate hit detection.

--- 

## 4. Combat Mechanics

With characters and input systems in place, let's build the core combat mechanics: health, damage, knockback, stun, blocking, and special moves. These elements define the feel and strategy of your fighting game.

### Implementing Health Bars & Damage System

Visualizing health is fundamental. We'll use Godot's `ProgressBar` node for health bars and implement a `take_damage` function in our `Character.gd`.

1.  **Set up Health Bars in UI**: In your `Main.tscn`, under the `UI` (`CanvasLayer`) node, you should have `HealthBarPlayer1` and `HealthBarPlayer2` (`ProgressBar` nodes).
    *   Select each `ProgressBar`. In the Inspector, set `Min Value` to `0` and `Max Value` to `100` (matching our `max_health` default). You can also customize their appearance under `Theme Overrides > Styles`.
    *   Position them appropriately on the screen (e.g., `HealthBarPlayer1` at top-left, `HealthBarPlayer2` at top-right, potentially flipped horizontally).

2.  **Connect Health Changes to UI**: We need a way for the `Character` to tell the `Main` scene (or a dedicated UI manager) when its health changes.

    *   **Define a Signal in `Character.gd`**: At the top of your `Character.gd` script, define a new signal:
        ```gdscript
        signal health_changed(new_health: int, character_id: String)
        ```
        **Why a signal?** Signals are Godot's way of enabling loose coupling between nodes. Instead of `Character` directly knowing about and updating `HealthBarPlayer1`, it emits a signal saying "my health changed." Any node interested in this event (like `Main` or a `UIManager`) can connect to this signal and react accordingly. This makes your code more modular and easier to maintain.

    *   **Emit the Signal in `take_damage`**: Modify your `take_damage` function in `Character.gd` to emit this signal:
        ```gdscript
        func take_damage(amount: int, hit_position: Vector2):
            health -= amount
            health = clamp(health, 0, max_health)
            print("Character took ", amount, " damage. Health: ", health) # For debugging

            # Emit signal to update UI. We'll pass a unique ID for the character.
            # You might add a @export var character_name: String = "Player1" to Character.gd
            health_changed.emit(health, name) # 'name' property of the node (e.g., "Player1", "Player2")

            # ... (rest of take_damage function for knockback, etc.)

            if health <= 0:
                die()
        ```

    *   **Connect Signal in `Main.gd`**: In your `Main.tscn`, you will need to instance your `Character.tscn` for `Player1` and `Player2`. Then, in `Main.gd`, connect their `health_changed` signals.

        First, instance your characters in `Main.tscn`:
        *   Delete the empty `CharacterBody2D` nodes named `Player1` and `Player2` you created earlier.
        *   Drag `Character.tscn` from your `FileSystem` dock into the `Main` scene tree twice, once for `Player1` and once for `Player2`. Rename the instances to `Player1` and `Player2` respectively.
        *   Adjust their positions. For `Player2`, you might want to set `Visuals.flip_h = true` in the Inspector to make them face left.

        Now, in `Main.gd` (attach a new script to your `Main` node if you haven't already):

        ```gdscript
        extends Node2D

        @onready var player1: Character = $Player1 # Type hint for better code completion
        @onready var player2: Character = $Player2

        @onready var health_bar_player1: ProgressBar = $UI/HealthBarPlayer1
        @onready var health_bar_player2: ProgressBar = $UI/HealthBarPlayer2
        @onready var round_timer_label: Label = $UI/RoundTimer
        @onready var round_counter_label: Label = $UI/RoundCounter
        @onready var match_state_label: Label = $UI/MatchStateLabel

        func _ready():
            # Connect health_changed signals from both players
            player1.health_changed.connect(on_player_health_changed)
            player2.health_changed.connect(on_player_health_changed)

            # Initialize health bars
            health_bar_player1.value = player1.health
            health_bar_player2.value = player2.health

        func on_player_health_changed(new_health: int, character_id: String):
            if character_id == player1.name:
                health_bar_player1.value = new_health
            elif character_id == player2.name:
                health_bar_player2.value = new_health
        ```

### Knockback & Stun Mechanics

Knockback and stun are essential for giving hits a tangible impact and creating openings for combos. Knockback is a temporary force that pushes a character back, while stun temporarily prevents a character from acting.

1.  **Implement Knockback in `take_damage` (`Character.gd`)**:

    You've already started this in the `take_damage` function. Let's refine it:

    ```gdscript
    # In Character.gd
    var stun_timer: float = 0.0 # Timer for stun duration

    func take_damage(amount: int, hit_position: Vector2):
        health -= amount
        health = clamp(health, 0, max_health)
        health_changed.emit(health, name)

        # Calculate knockback direction: away from the hit source
        var knockback_direction = (global_position - hit_position).normalized()
        # Apply knockback force. This will be added to the current velocity.
        velocity += knockback_direction * 300 # Adjust force as needed

        # Apply stun
        is_stunned = true
        stun_timer = 0.3 # Stun for 0.3 seconds

        if health <= 0:
            die()
    ```

2.  **Handle Stun in `_physics_process` (`Character.gd`)**:

    Modify `_physics_process` to prevent input and movement while stunned.

    ```gdscript
    # In Character.gd, modify _physics_process
    func _physics_process(delta: float):
        # Handle stun timer
        if is_stunned:
            stun_timer -= delta
            if stun_timer <= 0:
                is_stunned = false
            else:
                # If stunned, prevent horizontal movement input from affecting velocity.x
                # Gravity still applies.
                velocity.x = 0 # Stop any ongoing horizontal movement
                # Skip further input processing for movement and attacks
                move_and_slide(velocity, Vector2.UP)
                update_animations()
                return # Exit early if stunned

        # ... (rest of existing _physics_process code for movement, jump, attacks)
        # The 'if not is_attacking and not is_stunned:' checks already handle preventing input.
        # The 'velocity.x = 0' above ensures character stops moving horizontally when stunned.

        # Move the character and handle collisions (already present)
        move_and_slide(velocity, Vector2.UP)

        update_animations()
    ```

    **Explanation:**
    *   When `is_stunned` is `true`, the `stun_timer` counts down. While stunned, the character's `velocity.x` is set to `0` to stop horizontal movement, and the function `return`s early, skipping the normal input processing for movement and attacks. Gravity (`velocity.y`) still applies, allowing the character to fall if knocked into the air.

### Blocking & Counterattacks

Blocking adds a defensive layer to combat, allowing players to mitigate damage. Counterattacks reward skillful blocking.

1.  **Implement Blocking in `take_damage` (`Character.gd`)**:

    First, you'll need a `block` animation and an input action for `block` (already defined in InputMap).

    ```gdscript
    # Add to Character.gd class variables
    var is_blocking: bool = false

    # Modify perform_attack to handle block input
    func _physics_process(delta: float):
        # ... (existing code)

        # Handle block input
        if Input.is_action_pressed("block") and not is_attacking and not is_stunned:
            is_blocking = true
            anim_state.travel("block") # Play block animation
        else:
            is_blocking = false # Ensure block state is reset when button is released

        # ... (rest of _physics_process)

    # Modify take_damage function
    func take_damage(amount: int, hit_position: Vector2):
        var final_damage = amount
        if is_blocking:
            final_damage = int(amount * 0.2) # Reduce damage by 80% when blocking
            print("Blocked! Damage reduced to ", final_damage)

        health -= final_damage
        health = clamp(health, 0, max_health)
        health_changed.emit(health, name)

        # ... (rest of take_damage for knockback, stun)
    ```

    **Explanation:**
    *   `is_action_pressed("block")`: We use `is_action_pressed` (instead of `just_pressed`) because blocking is typically a continuous action, active as long as the button is held.
    *   `is_blocking` flag: This boolean variable tracks whether the character is currently in a blocking state.
    *   Damage Reduction: Inside `take_damage`, if `is_blocking` is `true`, the `amount` of damage is reduced (e.g., to 20% of original). You can adjust this percentage.

2.  **Counterattacks (Conceptual)**:

    Counterattacks are more game-specific. A common approach is to detect a 


successful block (e.g., an attack hits while the `block` animation is playing) and then allow a brief window for a special counter move. This often involves a specific input sequence or a dedicated counter button.

    *   **Detection**: You could add a signal to your `Hurtbox` that emits `on_blocked_hit(hit_position)` when `is_blocking` is true and `take_damage` is called. The `Character` script could then listen for this signal.
    *   **Counter Window**: After a successful block, set a short timer (e.g., 0.2 seconds). If a specific counter input (e.g., `punch` or a unique `counter` action) is pressed within this window, trigger the counterattack animation and logic.
    *   **Counter Logic**: A counterattack might deal increased damage, have special properties (like breaking an opponent's guard), or apply a longer stun.

    ```gdscript
    # Conceptual example for counterattack logic in Character.gd
    var counter_window_timer: Timer = Timer.new() # Add as child node or create in code

    func _ready():
        # ... existing code
        add_child(counter_window_timer)
        counter_window_timer.one_shot = true
        counter_window_timer.timeout.connect(func(): is_counter_window_active = false)

    var is_counter_window_active: bool = false

    func take_damage(amount: int, hit_position: Vector2):
        var final_damage = amount
        if is_blocking:
            final_damage = int(amount * 0.2)
            is_counter_window_active = true
            counter_window_timer.start(0.2) # 0.2 seconds to counter
            # Emit a signal for visual/audio feedback of a successful block
            # emit_signal("blocked_attack")

        # ... rest of take_damage

    func _physics_process(delta: float):
        # ... existing code for movement, attacks, block

        # Check for counterattack input during counter window
        if is_counter_window_active and Input.is_action_just_pressed("punch"):
            print("Counterattack!")
            perform_attack("counter_punch") # Play a special counter animation
            is_counter_window_active = false
            counter_window_timer.stop()
            # Add counter-specific effects (e.g., higher damage, stun)

        # ... rest of _physics_process
    ```

### Special Moves or Energy-Based Attacks

Special moves add depth and strategic elements to fighting games, often consuming a resource like 


an "energy" or "special" meter.

1.  **Energy Meter Implementation**: We'll add an energy variable to `Character.gd` and a `ProgressBar` to the UI.

    *   **Add Energy Variables to `Character.gd`**:
        ```gdscript
        # In Character.gd class variables
        @export var max_energy: float = 100.0
        var current_energy: float = 0.0
        @export var energy_regen_rate: float = 5.0 # Energy regenerated per second
        @export var special_move_cost: float = 50.0 # Cost of the special move

        signal energy_changed(new_energy: float, character_id: String)
        ```

    *   **Regenerate Energy**: Add energy regeneration to `_physics_process`.
        ```gdscript
        # In Character.gd, modify _physics_process
        func _physics_process(delta: float):
            # ... (existing code for stun, movement, etc.)

            # Regenerate energy over time
            current_energy += energy_regen_rate * delta
            current_energy = clamp(current_energy, 0, max_energy)
            energy_changed.emit(current_energy, name) # Emit signal to update UI

            # ... (rest of _physics_process)
        ```

    *   **Set up Energy Bar in UI**: In your `Main.tscn`, under the `UI` (`CanvasLayer`) node, add two `ProgressBar` nodes (rename to `EnergyBarPlayer1` and `EnergyBarPlayer2`).
        *   Set `Min Value` to `0` and `Max Value` to `100` (matching `max_energy`). Customize their appearance and position them appropriately (e.g., below health bars).

    *   **Connect Energy Signal in `Main.gd`**: Similar to health, connect the `energy_changed` signal.
        ```gdscript
        # In Main.gd, add @onready vars for energy bars
        @onready var energy_bar_player1: ProgressBar = $UI/EnergyBarPlayer1
        @onready var energy_bar_player2: ProgressBar = $UI/EnergyBarPlayer2

        func _ready():
            # ... (existing health connections)
            player1.energy_changed.connect(on_player_energy_changed)
            player2.energy_changed.connect(on_player_energy_changed)

            # Initialize energy bars
            energy_bar_player1.value = player1.current_energy
            energy_bar_player2.value = player2.current_energy

        func on_player_energy_changed(new_energy: float, character_id: String):
            if character_id == player1.name:
                energy_bar_player1.value = new_energy
            elif character_id == player2.name:
                energy_bar_player2.value = new_energy
        ```

2.  **Trigger Special Move**: Modify `_physics_process` in `Character.gd` to check for the special move input and energy cost.

    ```gdscript
    # In Character.gd, modify _physics_process
    func _physics_process(delta: float):
        # ... (existing code for stun, movement, attacks, block, energy regen)

        # Handle special move input
        if Input.is_action_just_pressed("special") and not is_attacking and not is_stunned:
            if current_energy >= special_move_cost:
                perform_attack("special_move") # Play special move animation
                current_energy -= special_move_cost # Consume energy
                energy_changed.emit(current_energy, name) # Update UI
            else:
                print("Not enough energy for special move!") # Provide feedback

        # ... (rest of _physics_process)
    ```

    **Explanation:**
    *   The `special` action is checked when the button is `just_pressed`.
    *   It verifies if the character has enough `current_energy` to perform the move.
    *   If conditions are met, `perform_attack("special_move")` is called, and the `special_move_cost` is deducted from `current_energy`.
    *   The `energy_changed` signal is emitted to update the UI.

### For Advanced Users: Complex Special Move Mechanics

*   **Combo-Based Specials**: Instead of a single button, special moves can be triggered by specific, more complex input sequences (e.g., `down, forward, punch`). This would integrate with the input buffering system discussed earlier.
*   **Charge-Up Specials**: Some special moves might require holding a button to charge up, increasing their power or effect. This would involve tracking how long the button is held and adjusting the animation and effects accordingly.
*   **Projectile Attacks**: If your special move involves firing a projectile, you would instantiate a separate `Projectile` scene at the character's position during the animation. This `Projectile` scene would have its own `CharacterBody2D` or `Area2D`, `Sprite2D`, and script to handle its movement, collision with opponents, and damage application.
*   **Multi-Hit Attacks**: Some special moves hit multiple times. This can be implemented by enabling and disabling the hitbox multiple times during the animation, or by having the hitbox remain active for a longer duration and checking for new targets within its area.
*   **Super Moves/Ultimate Attacks**: For very powerful moves, you might introduce a separate 


"super" meter that fills up more slowly (e.g., by landing hits or taking damage). These moves would have more elaborate animations, higher damage, and potentially unique effects like invincibility frames.

--- 

## 5. Game Loop & Round System

Now that we have functional characters and combat, let's build the game loop that structures the match into rounds. This involves managing the start and end of rounds, a round timer, and win/lose conditions.

### Starting a Match (Intro Animation)

A match typically begins with an intro sequence where characters enter the stage and a "Fight!" message is displayed. We'll manage this using a simple state machine in our `Main.gd` script.

1.  **Define Game States in `Main.gd`**:

    ```gdscript
    # In Main.gd, at the top of the script
    enum State { IDLE, INTRO, FIGHT, ROUND_END, MATCH_END }
    var current_state = State.IDLE

    var rounds_won_p1: int = 0
    var rounds_won_p2: int = 0
    const MAX_ROUNDS = 3
    ```

2.  **Implement Intro Sequence**: We can use Godot's `Tween` system to animate the characters into position.

    ```gdscript
    # In Main.gd, modify _ready() and add start_match()
    func _ready():
        # ... (existing signal connections)
        start_match()

    func start_match():
        current_state = State.INTRO
        match_state_label.text = "Round 1"
        match_state_label.visible = true

        # Use a Tween to animate players into position
        var tween = create_tween()
        tween.tween_property(player1, "position:x", 200, 1.0).from(-200) # Animate from off-screen
        tween.tween_property(player2, "position:x", 1080, 1.0).from(1480)

        # After the intro animation, start the fight
        tween.tween_callback(start_fight)
    ```

### Round Timer

A round timer adds urgency and a clear end condition to each round. We'll use a `Timer` node for this.

1.  **Add Timer Node**: In your `Main.tscn`, add a `Timer` node as a child of `Main`. Rename it to `RoundTimer`. In the Inspector, set its `Wait Time` to `60` (for a 60-second round) and enable `One Shot`.

2.  **Connect Timer Signal**: Select the `RoundTimer` node, go to the `Node` dock, and connect its `timeout` signal to a new function in `Main.gd` named `_on_round_timer_timeout`.

3.  **Manage Timer in `Main.gd`**:

    ```gdscript
    # In Main.gd, add @onready var for the timer
    @onready var round_timer: Timer = $RoundTimer

    func start_fight():
        current_state = State.FIGHT
        match_state_label.text = "Fight!"
        # Use a timer to hide the "Fight!" message after a second
        get_tree().create_timer(1.0).timeout.connect(func(): match_state_label.visible = false)

        round_timer.start()

    func _process(delta: float):
        if current_state == State.FIGHT:
            round_timer_label.text = str(int(round_timer.time_left))

    func _on_round_timer_timeout():
        if current_state == State.FIGHT:
            end_round()
    ```

### Win/Lose Conditions (Best of 3)

A round ends when a player's health reaches 0 or the timer runs out. We'll track round wins to determine the match winner.

1.  **Connect Character Death Signal**: In `Character.gd`, add a `character_died` signal:

    ```gdscript
    # In Character.gd, at the top
    signal character_died(character_id: String)

    # In die() function
    func die():
        print("Character died!")
        character_died.emit(name)
        # Play death animation, disable collision, etc.
        # For now, just hide the character
        hide()
    ```

2.  **Connect Signal in `Main.gd`**:

    ```gdscript
    # In Main.gd, _ready() function
    func _ready():
        # ... (existing connections)
        player1.character_died.connect(on_character_died)
        player2.character_died.connect(on_character_died)

    func on_character_died(character_id: String):
        if current_state == State.FIGHT:
            end_round()
    ```

3.  **Implement `end_round()` Logic in `Main.gd`**:

    ```gdscript
    func end_round():
        current_state = State.ROUND_END
        round_timer.stop()

        if player1.health > player2.health:
            rounds_won_p1 += 1
            match_state_label.text = "Player 1 Wins Round!"
        elif player2.health > player1.health:
            rounds_won_p2 += 1
            match_state_label.text = "Player 2 Wins Round!"
        else:
            match_state_label.text = "Draw!"

        match_state_label.visible = true
        round_counter_label.text = str(rounds_won_p1) + " - " + str(rounds_won_p2)

        # Check for match end
        if rounds_won_p1 >= 2 or rounds_won_p2 >= 2:
            end_match()
        else:
            # Start next round after a delay
            get_tree().create_timer(3.0).timeout.connect(reset_round)

    func reset_round():
        # Reset player health, energy, position
        player1.reset_stats()
        player2.reset_stats()
        player1.position = Vector2(200, 500)
        player2.position = Vector2(1080, 500)
        player1.show()
        player2.show()

        # Start next round
        start_fight()

    # Add reset_stats() to Character.gd
    func reset_stats():
        health = max_health
        current_energy = 0
        is_stunned = false
        is_attacking = false
        is_blocking = false
        velocity = Vector2.ZERO
        health_changed.emit(health, name)
        energy_changed.emit(current_energy, name)
    ```

### Victory/Defeat Screens

When the match ends, we'll display a final victory or defeat screen.

1.  **Create Victory Screen UI**: In `Main.tscn`, under `UI`, add a `Panel` node (rename to `VictoryScreen`). Inside it, add a `Label` for the victory message and a `Button` to restart the match. Set `VictoryScreen.visible = false` by default.

2.  **Implement `end_match()` in `Main.gd`**:

    ```gdscript
    @onready var victory_screen: Panel = $UI/VictoryScreen
    @onready var victory_label: Label = $UI/VictoryScreen/Label
    @onready var restart_button: Button = $UI/VictoryScreen/Button

    func _ready():
        # ... (existing connections)
        restart_button.pressed.connect(on_restart_button_pressed)

    func end_match():
        current_state = State.MATCH_END
        victory_screen.visible = true

        if rounds_won_p1 > rounds_won_p2:
            victory_label.text = "Player 1 Wins!"
        else:
            victory_label.text = "Player 2 Wins!"

    func on_restart_button_pressed():
        get_tree().reload_current_scene() # Easiest way to restart the match
    ```

### For Advanced Users: State Management and Scene Transitions

*   **GameManager Singleton**: For more complex games with multiple scenes (e.g., main menu, character select, multiple stages), a `GameManager` singleton (autoload script) is a better way to manage global game state, such as player scores, unlocked characters, and scene transitions. This keeps your `Main.gd` focused on managing a single match.
*   **Scene Transitions**: Instead of abruptly reloading the scene, you can create a smooth fade-to-black transition. This can be done by adding a `ColorRect` to your `UI` (`CanvasLayer`), setting its color to black, and using a `Tween` to animate its `modulate.a` (alpha) value from 0 to 1 before reloading the scene.
*   **Round Intro/Outro Animations**: You can create more elaborate intro and outro animations for each round using `AnimationPlayer` on your `Main` scene, animating UI elements, camera movements, and character poses.

--- 

## 6. AI Opponent

Creating a believable AI opponent is key to a compelling single-player experience. We'll start with a simple AI using a Finite State Machine (FSM) and then discuss how to expand it.

### Simple AI with Decision-Making (Attack, Block, Jump)

We'll create an `AICharacter.gd` script that extends our `Character.gd` and overrides the input handling with AI logic.

1.  **Create `AICharacter.gd`**:

    ```gdscript
    extends Character

    enum AIState { IDLE, MOVING, ATTACKING, BLOCKING, JUMPING }
    var current_ai_state = AIState.IDLE

    var decision_timer: Timer = Timer.new()
    var player: Character # Reference to the human player

    func _ready():
        super._ready() # Call the parent Character's _ready() function
        add_child(decision_timer)
        decision_timer.timeout.connect(make_decision)
        decision_timer.start(1.0) # Make a new decision every second

    func set_player_reference(player_node: Character):
        player = player_node

    func _physics_process(delta: float):
        # AI logic overrides player input handling
        # We still call the base _physics_process for gravity, move_and_slide, etc.
        # but we set velocity based on AI decisions, not Input.

        # Handle stun timer (from Character.gd)
        if is_stunned:
            stun_timer -= delta
            if stun_timer <= 0:
                is_stunned = false
            else:
                velocity.x = 0
                move_and_slide(velocity, Vector2.UP)
                update_animations()
                return

        # AI state logic
        match current_ai_state:
            AIState.IDLE:
                velocity.x = 0
            AIState.MOVING:
                # Move towards or away from the player
                var direction_to_player = (player.global_position - global_position).normalized()
                velocity.x = direction_to_player.x * speed
            AIState.ATTACKING:
                velocity.x = 0
                # Attack logic is triggered in make_decision
            AIState.BLOCKING:
                velocity.x = 0
                is_blocking = true
            AIState.JUMPING:
                if is_on_floor():
                    velocity.y = jump_velocity

        # Flip sprite to face the player
        if player.global_position.x > global_position.x:
            visuals.flip_h = false
        else:
            visuals.flip_h = true

        move_and_slide(velocity, Vector2.UP)
        update_animations()

    func make_decision():
        if not player or is_attacking or is_stunned: return

        var distance_to_player = global_position.distance_to(player.global_position)

        # Simple decision logic based on distance
        if distance_to_player > 200:
            current_ai_state = AIState.MOVING # Move closer if far away
        elif distance_to_player < 100:
            # If close, choose between attacking and blocking
            var choice = randi() % 3 # 0: punch, 1: kick, 2: block
            match choice:
                0:
                    current_ai_state = AIState.ATTACKING
                    perform_attack("punch")
                1:
                    current_ai_state = AIState.ATTACKING
                    perform_attack("kick")
                2:
                    current_ai_state = AIState.BLOCKING
                    # Use a timer to hold the block for a short duration
                    get_tree().create_timer(0.5).timeout.connect(func(): is_blocking = false)
        else:
            current_ai_state = AIState.IDLE # If at mid-range, wait

        # Randomly jump occasionally
        if randf() < 0.1:
            current_ai_state = AIState.JUMPING
    ```

2.  **Apply AI Script in `Main.tscn`**:
    *   Select your `Player2` instance.
    *   In the Inspector, under `Script`, assign `AICharacter.gd`.
    *   In `Main.gd`, set the player reference for the AI:
        ```gdscript
        # In Main.gd, _ready() function
        func _ready():
            # ... (existing code)
            if player2 is AICharacter:
                player2.set_player_reference(player1)
        ```

### Difficulty Scaling

You can easily scale the AI's difficulty by adjusting its decision-making parameters.

*   **Reaction Time**: Decrease `decision_timer.wait_time` for a faster, more reactive AI.
*   **Aggressiveness**: Change the probabilities in `make_decision`. A more aggressive AI would have a higher chance of choosing to attack.
*   **Predictive Behavior**: A more advanced AI could react to the player's state (e.g., if the player is in the middle of an attack animation, the AI should block or move away).

```gdscript
# Example of difficulty scaling in AICharacter.gd
@export var difficulty: int = 1 # 1: Easy, 2: Medium, 3: Hard

func _ready():
    # ...
    decision_timer.wait_time = 1.5 - (difficulty * 0.4) # Faster decisions on higher difficulty

func make_decision():
    # ...
    var aggression_chance = 0.3 + (difficulty * 0.2) # Higher chance to attack
    if randf() < aggression_chance:
        # Attack logic
    else:
        # Block or move logic
```

### For Advanced Users: Advanced AI Techniques

*   **Behavior Trees**: For more complex AI, Behavior Trees are a powerful alternative to FSMs. They allow you to create modular, hierarchical AI logic that is easier to debug and expand. Godot doesn't have a built-in Behavior Tree editor, but there are several excellent plugins available in the Godot Asset Library.
*   **State-Based Reaction**: The AI should react to the player's state. For example:
    *   If `player.is_attacking`, the AI should have a high probability of blocking.
    *   If `player.is_blocking`, the AI should try to use a guard-breaking move or wait.
    *   If `player.health` is low, the AI should become more aggressive.
*   **Pattern Recognition**: A truly advanced AI could learn the player's habits. If the player frequently uses a specific combo, the AI could learn to recognize and counter it.
*   **Pathfinding**: For more complex stages with obstacles, you might need to use Godot's `NavigationServer2D` to help the AI navigate the environment.

--- 

## 7. Polish

Polish is what elevates a functional prototype into a satisfying game experience. This includes visual effects, smooth camera movement, audio, and UI transitions.

### Adding Shadows & Smooth Movement for Shadow Fight–Style Aesthetics

*   **Silhouettes**: To achieve the iconic *Shadow Fight* look, you can use a simple shader to render your characters as black silhouettes.
    *   Create a new `ShaderMaterial` for your `Visuals` (`Sprite2D`) node.
    *   Create a new `Shader` and add the following code:
        ```glsl
        shader_type canvas_item;

        void fragment() {
            vec4 texture_color = texture(TEXTURE, UV);
            if (texture_color.a > 0.5) {
                COLOR = vec4(0.0, 0.0, 0.0, 1.0); // Black silhouette
            } else {
                COLOR = vec4(0.0, 0.0, 0.0, 0.0); // Transparent background
            }
        }
        ```
*   **Smooth Camera**: Use `Camera2D`'s built-in smoothing to create a less jarring camera follow.
    *   Select your `Camera` node in `Main.tscn`.
    *   In the Inspector, enable `Smoothing > Enabled` and set `Smoothing > Speed` to a value like `5.0`.
    *   To make the camera follow the midpoint between players, add this to `Main.gd`:
        ```gdscript
        @onready var camera: Camera2D = $Camera

        func _process(delta: float):
            # ... (existing code)
            # Camera follows midpoint between players
            camera.position = (player1.position + player2.position) / 2
        ```

### Background Stages & Camera Movement

*   **Parallax Backgrounds**: To add depth, use a `ParallaxBackground` node for your `Stage`. This allows different background layers to move at different speeds, creating a sense of perspective.
*   **Camera Limits**: To prevent the camera from showing areas outside the stage, you can set its `Limit` properties in the Inspector.

### Sound Effects & Background Music

*   **Audio Nodes**: Use `AudioStreamPlayer` for background music (non-positional) and `AudioStreamPlayer2D` for sound effects (positional, e.g., punches, footsteps).
*   **Triggering Sounds**: You can trigger sounds from your scripts (`$AudioStreamPlayer.play()`) or, for better synchronization, use `Audio Tracks` in your `AnimationPlayer` to play sounds at specific animation frames.

### UI Transitions

*   **Tweens and AnimationPlayer**: Use `Tween`s or `AnimationPlayer` on your `UI` (`CanvasLayer`) to create smooth fade-in/fade-out effects for UI elements like the `VictoryScreen` or `MatchStateLabel`.

--- 

## 8. Expansion Ideas

With a solid prototype, you can now expand your game in many directions.

### Character Selection Screen

Create a new scene for character selection. When a player chooses a character, store their choice in a `GameManager` singleton and then load the `Main` scene, instancing the selected character scenes.

### Unlockable Moves or Weapons

Implement a progression system where players can unlock new combos or weapons by winning matches. Store unlocked items in a `ConfigFile` or JSON file that persists between game sessions.

### Local Multiplayer

Setting up local multiplayer is relatively straightforward.

1.  **Input Mapping**: In `Project Settings > Input Map`, create separate actions for Player 2 (e.g., `p2_move_left`, `p2_punch`) and assign different keys or a second gamepad.
2.  **Character Script**: Modify `Character.gd` to check for either Player 1 or Player 2 inputs based on an `@export` variable.

    ```gdscript
    # In Character.gd
    @export var player_id: int = 1

    func _physics_process(delta: float):
        # ...
        var input_direction = Input.get_axis("p" + str(player_id) + "_move_left", "p" + str(player_id) + "_move_right")
        # ...
    ```

### Online Multiplayer (Introductory)

Godot provides a powerful high-level networking API that simplifies online multiplayer. Here's a very basic overview:

1.  **MultiplayerAPI**: Godot's `MultiplayerAPI` is the core of its networking system. You can create a server, connect clients, and send data between them.
2.  **RPCs (Remote Procedure Calls)**: You can mark functions with `@rpc` to make them callable over the network. This is how you synchronize actions like attacks, movement, and health changes.
3.  **MultiplayerSpawner and Synchronizer**: These nodes help automate the process of spawning and synchronizing characters and other objects across the network.

**Conceptual Example:**

```gdscript
# In Character.gd
@rpc("any_peer", "call_local")
func perform_attack_rpc(attack_name: String):
    perform_attack(attack_name)

# When a player attacks, they call the RPC on all peers
if Input.is_action_just_pressed("punch"):
    perform_attack_rpc.rpc("punch")
```

Online multiplayer is a complex topic, but Godot's documentation provides excellent tutorials on high-level multiplayer to get you started.

--- 

## Summary Checklist

*   [ ] **Project Setup**: New project created, viewport and physics settings configured.
*   [ ] **Node Structure**: `Main` scene structured with `Stage`, `Players`, `Camera`, and `UI` (`CanvasLayer`).
*   [ ] **Character Scene**: Reusable `Character.tscn` created with `CharacterBody2D`, `Sprite2D`, `AnimationPlayer`, `AnimationTree`, `CollisionShape2D`, `Hitbox`, and `Hurtbox`.
*   [ ] **Animations**: Idle, walk, jump, attack, and block animations created in `AnimationPlayer` and blended with `AnimationTree`.
*   [ ] **Controls & Input**: `InputMap` actions defined, character script handles movement and attack inputs.
*   [ ] **Combo System**: Input buffer and combo detection logic implemented.
*   [ ] **Combat Mechanics**: Health, damage, knockback, stun, and blocking systems are functional.
*   [ ] **Special Moves**: Energy meter and special move logic implemented.
*   [ ] **Game Loop**: Round system with timer, win/lose conditions, and best-of-3 logic.
*   [ ] **AI Opponent**: Simple FSM-based AI created with basic decision-making.
*   [ ] **Polish**: Silhouette shader, smooth camera, and basic UI transitions added.
*   [ ] **Expansion**: Considered paths for character selection, unlockables, and multiplayer.

By following this guide, you have built a solid foundation for a 2D fighting game in Godot. From here, you can continue to refine the mechanics, add more content, and polish the experience to create your own unique and exciting game. Happy coding!

