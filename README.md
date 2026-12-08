# Creature World RPG

An original open-world creature RPG for PC, built with Godot 4 and GDScript.

## Current playable slice

The repository contains a first playable prototype set in the **Valle de Lumen**:

- Top-down exploration with keyboard movement and a camera that follows the player.
- A crisp pixel-style environment with a village cabin, forest, tall grass, pond, elder, signpost, and ancient shrine.
- Original pixel sprites for the player and four creatures.
- Lumipup, an original companion creature.
- Three original wild creatures: Mosskip, Cindlet, and Bubbloon.
- Turn-based battles with three moves, enemy turns, HP, experience, levels, and a creature-befriending action.
- A small exploration objective at the ancient shrine.
- A creature journal that records befriended species.
- Local save/load for position, health, level, experience, quest progress, and collection.
- Spanish in-game text and keyboard controls.

## Run it

1. Install Godot 4.x.
2. Clone or download this repository.
3. Open the repository folder in Godot using Import and select project.godot.
4. Press F6 or F5 to run the main scene.

## Controls

| Key | Action |
| --- | --- |
| WASD / Arrow keys | Move |
| E | Interact with characters and places |
| C | Open / close creature journal |
| F5 | Save |
| F9 | Load |
| ESC | Close dialogue or journal |
| 1 / 2 / 3 | Use a battle move |
| 4 | Try to befriend a weakened wild creature |
| ENTER / SPACE | Continue after battle |

Save files are stored locally by Godot at user://valle_lumen_save.cfg.

## Project structure

- art/characters/ - original player sprites.
- art/creatures/ - original creature sprites.
- game/scenes/ - Godot scenes.
- game/scripts/ - gameplay implementation.
- docs/ - design and technical plans.

## Development direction

This is the first vertical slice, not the finished large-scale game. The next steps are to split the prototype into reusable gameplay systems, build proper animated sprite sheets and layered tilemaps, add party/storage management, deepen combat, and expand connected regions and quest content. The art and creature designs are original; no Pokémon assets or other third-party game content are included.

See docs/GAME_VISION.md, docs/TECHNICAL_PLAN.md, and docs/ART_DIRECTION.md for the production plan.
