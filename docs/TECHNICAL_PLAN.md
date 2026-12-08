# Technical Plan

## Engine
Godot 4.x with GDScript. The project is configured for a 640x360 logical viewport with integer-friendly pixel-art presentation and a 1280x720 default window. Rendering starts with Compatibility for broad PC support; renderer choice can be revisited after visual and performance tests.

## Proposed structure
- `art/` - original characters, creatures, environments, UI, VFX, palettes, and source files.
- `audio/` - music, ambience, and sound effects.
- `data/` - creature definitions, moves, items, quests, regions, and localization data.
- `docs/` - design, art direction, technical decisions, and production notes.
- `game/scenes/` - reusable scenes and gameplay scenes.
- `game/scripts/` - systems and gameplay logic.
- `game/ui/` - menus, HUD, dialogue, and inventory.
- `tests/` - automated checks and test scenes.
- `addons/` - reviewed Godot plugins only.

## Architecture principles
- Prefer small, focused scenes and scripts over one giant controller.
- Keep content definitions separate from runtime state.
- Use stable IDs for creatures, moves, items, quests, and locations.
- Keep battle logic independent from battle presentation.
- Use signals for communication between loosely coupled systems.
- Make save data versioned so future updates can migrate old saves.
- Avoid hard-coded content lists in UI and battle code.
- Keep source art and export-ready assets organized and traceable.

## Planned systems
1. Input and player controller.
2. Camera and world interaction.
3. Region/scene transitions and world state.
4. Creature database and creature instances.
5. Encounter and collection flow.
6. Party, storage, stats, experience, and progression.
7. Turn-based battle state machine.
8. Dialogue, quests, and NPC interaction.
9. Inventory and equipment/items.
10. Save/load and settings.
11. Audio, accessibility, localization, and controller navigation.

## Production milestones
### M0 - Foundation
Repository, project settings, naming conventions, design documents, and asset standards.

### M1 - Movement and presentation prototype
Player movement, camera, collision, one test environment, animation pipeline, and controller support.

### M2 - Creature prototype
Creature data model, encounter flow, collection, party, and first original creature set.

### M3 - Battle vertical slice
Battle state machine, turn order, moves, status effects, UI, animation hooks, and victory/defeat flow.

### M4 - First region
A compact connected region with a settlement, wilderness, NPCs, quests, secrets, and save/load.

### M5 - Expansion
More regions, creatures, story, systems, polish, optimization, and PC release pipeline.

## Art production gate
Before creating large quantities of assets, define:
- Character and creature pixel dimensions.
- World tile dimensions and grid rules.
- Palette and lighting rules.
- Animation frame conventions.
- Layering and occlusion rules.
- Naming, export, and source-file conventions.

No copied Pokémon sprites, names, designs, maps, music, or other protected assets. All shipped content must be original or properly licensed.
