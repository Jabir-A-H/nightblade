# Nightblade: A 2D Fighting Game Project

**This project is a 2D fighting game inspired by *Shadow Fight 2*, currently under active development for a comprehensive multi-platform release.** It is designed as a comprehensive framework, covering core mechanics, scalability best practices, and essential features for a professional game.

## Features

This game framework includes the following core mechanics and systems:

*   **Project Setup & Structure**
    *   **Organized scene hierarchy** with a **generic 2D node as the root** for the main game, and a separate **UI layer** for interface elements (like health bars and score labels) to keep them independent of camera movement.
    *   **Modular design** for characters, stages, and UI components, promoting reusability and easy expansion.
    *   Efficient asset import with recommended folder structures (`assets/sprites/characters/`, `assets/sprites/backgrounds/`, `assets/ui/`, `assets/audio/`, `assets/particles/`).
    *   **Project Settings configured for consistent timing** (60 Physics Ticks Per Second), display resolution (1280x720 Viewport Width/Height), and V-Sync (adaptive or enabled) to reduce input lag and ensure smooth gameplay.
    *   Includes a `.gitignore` file for version control to exclude unnecessary files like cache and import folders, maintaining a clean repository.
    *   **Static collision bodies for the Ground** ensures stable character interaction without physical movement.

*   **Character System**
    *   **Characters use script-controlled physics bodies as their root node**, ideal for entities that are unaffected by physics (gravity, friction) unless explicitly coded.
    *   Includes **animated sprites or static sprites** for visuals, **collision shapes** for body collision (e.g., capsule shapes), and **area detectors** for hitboxes (attack areas) and hurtboxes (vulnerable areas).
    *   **Manages complex behaviors and attack chains using a Finite State Machine (FSM)**. This is implemented via a State Machine with child states (e.g., `Idle.gd`, `Attack.gd`) attached to the Character.
    *   **Smooth animation blending and transitions** are achieved using an **animation player** for individual animations and an **animation state machine** (with state machine nodes and blend spaces for movement blending) to manage states and blends.
    *   Supports **weapon variants** (e.g., `fist_punch`, `sword_slash`) and a `grab` animation.
    *   Utilizes **collision layers and masks** to ensure precise hit detection between hitboxes and hurtboxes, preventing unintended interactions.

*   **Controls & Input**
    *   **Input actions are defined** for movement ("move_left", "move_right", "jump"), attacks ("punch", "kick"), defense ("block"), special moves ("special"), and a new "grab" action.
    *   **Input is handled in a frame-based process for responsiveness**, while movement uses a fixed-timestep physics process for consistent timing.
    *   **Smooth combo system** implemented with an **input buffer (array)** that stores recent inputs with timestamps, allowing for forgiving timing and complex sequences (e.g., `punch`-`punch`-`kick`).
    *   Supports **analog input** using a vector-based input system.

*   **Combat Mechanics**
    *   **Health system** with **progress bar UI updates** and a `take_damage()` function that emits a signal.
    *   **Knockback and stun mechanics** are applied by setting character velocity and temporarily skipping player input, using a movement and collision response method for consistent behavior.
    *   **Blocking reduces or nullifies incoming damage**, can drain energy, and a system for **counterattacks** can be implemented upon successful blocks.
    *   **Special moves triggered by input and an "energy" meter** (another progress bar) that fills over time or on hits. These can be weapon-specific or involve spawning projectiles.
    *   **Grab mechanics** implemented using a dedicated area detector (Grabbox) for detection.

*   **Game Loop & Round System**
    *   Match starts with an **intro animation** and "Fight!" text using a **tweening system** for smooth transitions.
    *   **Round timer** managed by a timer node with configurable duration, displayed in a text label.
    *   **Win/lose conditions** based on player health reaching zero or timer expiration, with **best-of-3 round tracking**.
    *   **Victory/defeat screens** are displayed at the end of a match, utilizing UI layers and hidden panels.
    *   Designed to integrate with a main menu and character selection screen.

*   **AI Opponent**
    *   **Simple AI uses a Finite State Machine (FSM)** with states like `Idle`, `Approach`, `Attack`, `Defend`, `Block`, and `Move` to decide actions.
    *   **Difficulty scaling** is achieved by adjusting AI reaction timers (faster AI), probabilities of actions (more aggressive), or predictive behavior (reacting to player state).

*   **Polish & Aesthetics**
    *   **Shadow Fight-style silhouettes** can be achieved using a black shader/material on the character's sprite or a 2D light occluder.
    *   **Smooth camera movement** using a **2D camera** that follows the players' midpoint with smoothing enabled, preventing jitter.
    *   **Parallax backgrounds** (using a parallax background system) add depth to stages.
    *   **Sound effects and background music** are integrated using **audio players** (non-positional for music) and **positional audio players** (in-world sounds like punches/kicks, triggered via animation tracks).
    *   **Smooth UI transitions** using **tweening systems or animation players** for panels, labels, and progress bars (e.g., health bar updates).
    *   **Particle effects** (e.g., GPU-accelerated particles) are used for visual feedback like hit sparks.

*   **Expansion Ideas**
    *   Framework for a **character selection screen** where chosen characters are instanced from a global variable (e.g., an Autoload singleton).
    *   Concepts for **unlockable moves or weapons**, stored in persistent data (e.g., configuration files or JSON).
    *   Considerations for **local multiplayer support** by duplicating input mappings and using different input handlers.
    *   Foundational concepts for **online multiplayer support** using a **high-level networking API** (remote procedure calls (RPCs), multiplayer object spawners, state synchronizers).
    *   **Optimization techniques** like occlusion culling and profiling with a built-in debugger.
    *   **Exporting** the game for various platforms with presets and compression options.
    *   **Testing methodologies** including unit tests and thorough playtesting for combo balancing.
    *   **Debugging common issues** like combo not triggering or animation glitches.

## Key Project Structure

*   `Main.tscn`: The main scene that orchestrates the entire match, containing instances of characters, stage, and UI.
*   `Character.tscn`: A reusable scene blueprint for all player and AI characters, including their visuals, animations, collisions, and combat logic. This scene can be inherited from to create specific character variants (e.g., `Ninja.tscn`).
*   `assets/`: Contains subfolders for sprites (characters, backgrounds), UI textures, audio files, and particle textures.
*   `scripts/`: Holds game scripts for character logic, AI, game management, and potentially weapon-specific behaviors.

## Controls (Default)

*   **Move Left**: A key
*   **Move Right**: D key
*   **Jump**: W or Space key
*   **Punch**: J key
*   **Kick**: K key
*   **Block**: L key
*   **Special Move**: O key
*   **Grab**: H key

---

*The End*