I want you to act as a Godot game development instructor. Create a super detailed step-by-step tutorial on making a 2D fighting game in the style of Shadow Fight 2 using Godot 4.4 and onwards.

The tutorial should cover:

1. Project Setup

   - New project creation
   - Recommended node structure for a fighting game
   - Importing placeholder assets (character sprites, backgrounds, UI elements).

2. Character System

   - Creating player characters (nodes, scripts).
   - Animations: idle, walk, jump, punch, kick, block, special move.
   - Animation blending & transitions with `AnimationTree`.
   - Hitboxes & hurtboxes using `Area2D` and `CollisionShape2D`.

3. Controls & Input

   - Mapping controls for movement and attacks.
   - Smooth combo system (e.g., punch → punch → kick).
   - Handling key press buffering and timing for combos.

4. Combat Mechanics

   - Implementing health bars & damage system.
   - Knockback & stun mechanics.
   - Blocking & counterattacks.
   - Special moves or energy-based attacks.

5. Game Loop & Round System

   - Starting a match (intro animation).
   - Round timer.
   - Win/lose conditions (best of 3).
   - Victory/defeat screens.

6. AI Opponent

   - Simple AI with decision-making (attack, block, jump).
   - Difficulty scaling.

7. Polish

   - Adding shadows & smooth movement for Shadow Fight–style aesthetics.
   - Background stages & camera movement.
   - Sound effects & background music.
   - Smooth UI transitions.

8. Expansion Ideas

   - Character selection screen.
   - Unlockable moves or weapons.
   - Multiplayer support (local and online).

- Provide code snippets (GDScript) for each step, with explanations.
- Use clear hierarchy diagrams of nodes.
- Suggest best practices for scalability (so I can expand the project later).
- End with a summary checklist so I can track progress.

Make it read like a hands-on guide for a beginner-intermediate Godot user, but detailed enough for a full prototype of a Shadow Fight 2–style game.