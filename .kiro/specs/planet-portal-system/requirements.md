# Requirements Document

## Introduction

The Planet Portal System enables scene transitions between the main level progression (main.tscn) and three distinct planet zones in a Godot game. The system provides bidirectional portal connections that allow players to explore side areas and return to the main progression path. The main level consists of 6 sequential zones, with portals connecting to Planet C (free explore), Planet D (enemy nest), and Planet E (optional secret).

### System Overview

The portal system is built on Godot's Area2D node with custom GDScript logic. Each portal can operate in two modes:
1. **Teleportation Mode**: Moves the player to a different location within the same scene using a Marker2D reference
2. **Scene Transition Mode**: Changes to a different scene file using Godot's scene management system

The system integrates with an optional loading screen for smooth transitions and uses the player group system for reliable detection.

### Technical Context

- **Engine**: Godot 4.x
- **Primary Script**: `res://scene/LevelOne/portal.gd`
- **Main Level Scene**: `res://scene/main.tscn` or `res://scene/LevelOne/level1.tscn`
- **Planet Scenes**: Located in `res://scene/LevelOne/` directory
- **Player Detection**: Uses Godot's group system with "player" group identifier

## Glossary

- **Portal_System**: The collection of portal scripts and scene connections that manage transitions between main level and planet zones
- **Main_Level**: The primary progression path in main.tscn or level1.tscn containing 6 sequential zones
- **Planet_C**: A side zone scene focused on free exploration gameplay (also referred to as Planet_1 in current implementation)
- **Planet_D**: A side zone scene featuring an enemy nest with combat encounters
- **Planet_E**: An optional secret side zone scene with hidden content
- **Portal_Script**: A GDScript file (`portal.gd`) extending Area2D that handles player detection and scene transitions
- **Player**: The player character node that triggers portal transitions when entering portal collision areas; must be in the "player" group
- **Scene_Transition**: The process of changing from one scene file to another using `get_tree().change_scene_to_file()`
- **Return_Portal**: A portal that transitions the player back to the Main_Level from a planet zone
- **Entry_Portal**: A portal that transitions the player from the Main_Level to a planet zone
- **Teleport_Destination**: A Marker2D node that defines the spawn position after a portal transition
- **Loading_Screen**: An optional singleton node that provides visual feedback during scene transitions
- **Area2D**: Godot's 2D area detection node used as the base class for portal functionality
- **CollisionShape2D**: The collision shape attached to the portal Area2D, typically a CircleShape2D with radius 9-15 pixels
- **body_entered**: Godot signal emitted when a physics body enters the Area2D collision area
- **call_deferred**: Godot method for deferring function calls to avoid physics conflicts during position updates
- **target_destination**: Exported string property containing the file path to the destination scene
- **teleport_destination**: Exported Marker2D property containing the reference to the spawn point marker

## System Architecture

### Portal Script Structure

The portal system is implemented through a single reusable script (`portal.gd`) that can be attached to any Area2D node. The script provides two operational modes:

**Mode 1: Local Teleportation**
- When `teleport_destination` is set to a Marker2D node
- Player position is updated to the marker's global position
- No scene change occurs
- Used for within-scene movement

**Mode 2: Scene Transition**
- When `target_destination` contains a valid scene path
- Scene changes to the specified file
- Optional loading screen integration
- Used for cross-scene movement

### Scene Hierarchy

```
Main Level (level1.tscn)
├── Player
├── Platforms (TileMapLayer)
├── Enemies
└── Planet Instances
    ├── Planet1 (planet_1.tscn instance)
    │   ├── Area2D (Entry Portal from main level)
    │   ├── Area2D2 (Return Portal to main level)
    │   └── Marker2D (Spawn point)
    ├── Planet2 (planet_2.tscn instance) [To be implemented]
    └── Planet3 (planet_3.tscn instance) [To be implemented]
```

### Data Flow

1. **Player enters portal collision area**
   - Area2D detects collision via `body_entered` signal
   - Portal script validates body is in "player" group

2. **Portal mode determination**
   - If `teleport_destination` is set → Local teleportation
   - Else if `target_destination` is not empty → Scene transition

3. **Teleportation execution**
   - Position update deferred to avoid physics conflicts
   - Player global_position set to marker's global_position

4. **Scene transition execution**
   - Check for loading_screen singleton
   - If available, call `loading_screen.load_scene(target_destination)`
   - Otherwise, use `get_tree().change_scene_to_file(target_destination)`

### Current Implementation Status

✅ **Completed:**
- Core portal script with dual-mode functionality
- Planet_1 scene with return portal
- Main level integration with Planet_1 instance
- Teleportation within main level to Planet_1 area
- Return portal from Planet_1 area back to main level spawn

⚠️ **Partially Implemented:**
- Only Planet_1 (Planet_C) is currently implemented
- Scene transition mode exists but may need testing

❌ **Not Yet Implemented:**
- Planet_D scene and portals
- Planet_E scene and portals
- Full scene-to-scene transitions (currently using local teleportation)
- Loading screen integration testing

## Requirements

### Requirement 1: Planet C Portal Script

**User Story:** As a player, I want to travel to Planet C from the main level, so that I can explore the free exploration zone.

#### Acceptance Criteria

1. THE Portal_Script SHALL extend Area2D
2. WHEN the Player enters the Entry_Portal collision area, THE Portal_Script SHALL initiate a Scene_Transition to Planet_C
3. THE Portal_Script SHALL define an exported target_destination property for the Planet_C scene path
4. THE Portal_Script SHALL define an exported teleport_destination property for spawn positioning
5. WHEN teleport_destination is set, THE Portal_Script SHALL position the Player at the Teleport_Destination global position
6. WHEN target_destination is set and teleport_destination is null, THE Portal_Script SHALL change the scene to the target_destination path
7. THE Portal_Script SHALL connect to the body_entered signal in the _ready function
8. WHEN a body enters the portal, THE Portal_Script SHALL verify the body is in the "player" group before initiating transition

### Requirement 2: Planet D Portal Script

**User Story:** As a player, I want to travel to Planet D from the main level, so that I can engage with the enemy nest zone.

#### Acceptance Criteria

1. THE Portal_Script SHALL extend Area2D
2. WHEN the Player enters the Entry_Portal collision area, THE Portal_Script SHALL initiate a Scene_Transition to Planet_D
3. THE Portal_Script SHALL define an exported target_destination property for the Planet_D scene path
4. THE Portal_Script SHALL define an exported teleport_destination property for spawn positioning
5. WHEN teleport_destination is set, THE Portal_Script SHALL position the Player at the Teleport_Destination global position
6. WHEN target_destination is set and teleport_destination is null, THE Portal_Script SHALL change the scene to the target_destination path
7. THE Portal_Script SHALL connect to the body_entered signal in the _ready function
8. WHEN a body enters the portal, THE Portal_Script SHALL verify the body is in the "player" group before initiating transition

### Requirement 3: Planet E Portal Script

**User Story:** As a player, I want to travel to Planet E from the main level, so that I can discover the optional secret zone.

#### Acceptance Criteria

1. THE Portal_Script SHALL extend Area2D
2. WHEN the Player enters the Entry_Portal collision area, THE Portal_Script SHALL initiate a Scene_Transition to Planet_E
3. THE Portal_Script SHALL define an exported target_destination property for the Planet_E scene path
4. THE Portal_Script SHALL define an exported teleport_destination property for spawn positioning
5. WHEN teleport_destination is set, THE Portal_Script SHALL position the Player at the Teleport_Destination global position
6. WHEN target_destination is set and teleport_destination is null, THE Portal_Script SHALL change the scene to the target_destination path
7. THE Portal_Script SHALL connect to the body_entered signal in the _ready function
8. WHEN a body enters the portal, THE Portal_Script SHALL verify the body is in the "player" group before initiating transition

### Requirement 4: Return Portal Functionality

**User Story:** As a player, I want to return to the main level from any planet zone, so that I can continue the main progression path.

#### Acceptance Criteria

1. WHEN the Player enters a Return_Portal on Planet_C, THE Portal_Script SHALL initiate a Scene_Transition back to Main_Level
2. WHEN the Player enters a Return_Portal on Planet_D, THE Portal_Script SHALL initiate a Scene_Transition back to Main_Level
3. WHEN the Player enters a Return_Portal on Planet_E, THE Portal_Script SHALL initiate a Scene_Transition back to Main_Level
4. THE Return_Portal SHALL position the Player at the appropriate Teleport_Destination in Main_Level
5. THE Portal_Script SHALL use the same implementation for both Entry_Portal and Return_Portal transitions

### Requirement 5: Portal Scene Integration

**User Story:** As a developer, I want portal nodes properly configured in scene files, so that transitions work correctly in the game.

#### Acceptance Criteria

1. THE Main_Level scene SHALL contain three Entry_Portal Area2D nodes with Portal_Script attached
2. THE Planet_C scene SHALL contain one Return_Portal Area2D node with Portal_Script attached
3. THE Planet_D scene SHALL contain one Return_Portal Area2D node with Portal_Script attached
4. THE Planet_E scene SHALL contain one Return_Portal Area2D node with Portal_Script attached
5. WHEN an Entry_Portal is configured, THE target_destination property SHALL reference the correct planet scene path
6. WHEN a Return_Portal is configured, THE target_destination property SHALL reference the Main_Level scene path
7. THE Portal_Script SHALL use call_deferred for position updates to avoid physics conflicts

### Requirement 6: Loading Screen Integration

**User Story:** As a player, I want smooth transitions with loading feedback, so that scene changes feel polished.

#### Acceptance Criteria

1. WHEN a Scene_Transition is initiated, THE Portal_Script SHALL check for a loading_screen node in the scene tree root
2. IF loading_screen exists and has a load_scene method, THE Portal_Script SHALL call loading_screen.load_scene with the target_destination
3. IF loading_screen does not exist or lacks load_scene method, THE Portal_Script SHALL use get_tree().change_scene_to_file as fallback
4. THE Portal_Script SHALL only initiate Scene_Transition when target_destination is not an empty string

### Requirement 7: Portal Collision Detection

**User Story:** As a player, I want portals to activate reliably when I touch them, so that transitions happen when expected.

#### Acceptance Criteria

1. THE Portal_Script SHALL use a CircleShape2D or similar collision shape for portal detection
2. THE collision shape SHALL have a radius between 9 and 15 pixels for consistent detection
3. WHEN the Player body overlaps the portal collision area, THE body_entered signal SHALL fire
4. THE Portal_Script SHALL log debug information including body name and groups when body_entered fires
5. THE Portal_Script SHALL only process bodies that are in the "player" group

### Requirement 8: Planet Scene File Structure

**User Story:** As a developer, I want planet scene files to follow a consistent structure, so that they integrate properly with the portal system.

#### Acceptance Criteria

1. THE Planet_C scene file SHALL be located at res://scene/LevelOne/planet_c.tscn or planet_1.tscn
2. THE Planet_D scene file SHALL be located at res://scene/LevelOne/planet_d.tscn or planet_2.tscn
3. THE Planet_E scene file SHALL be located at res://scene/LevelOne/planet_e.tscn or planet_3.tscn
4. THE planet scene files SHALL contain a Marker2D node defining the Player spawn position
5. THE planet scene files SHALL contain a Return_Portal Area2D node with Portal_Script attached
6. THE Return_Portal SHALL have its teleport_destination property set to null for scene transitions, or set to a Marker2D for local teleportation
7. THE Return_Portal SHALL have its target_destination property set to "res://scene/main.tscn" or appropriate main level path
8. THE planet scene files SHALL include visual elements (TileMapLayer, Sprite2D) for the portal appearance
9. THE planet scene files SHALL use a CircleShape2D collision shape with radius approximately 9.85 pixels

#### Implementation Notes

- Current implementation uses local teleportation within the main level scene rather than separate scene files
- Planet_1 is instantiated as a child of the main level scene
- The Area2D2 portal in Planet_1 uses teleport_destination to return players to a spawn marker
- Future implementations may separate planets into standalone scene files for better organization

### Requirement 9: Player Group Configuration

**User Story:** As a developer, I want the player character properly configured with group membership, so that portals can reliably detect the player.

#### Acceptance Criteria

1. THE Player scene SHALL have the player character node added to the "player" group
2. THE "player" group SHALL be configured in the Godot editor's Groups panel
3. WHEN the Portal_Script checks `body.is_in_group("player")`, THE check SHALL return true for the player character
4. THE Portal_Script SHALL ignore all bodies not in the "player" group
5. THE Portal_Script SHALL log debug information showing the body name and groups when body_entered fires

#### Implementation Notes

- The player group system prevents portals from triggering on enemies or other physics bodies
- Debug logging helps troubleshoot detection issues during development
- Group membership is persistent across scene transitions

### Requirement 10: Visual Portal Representation

**User Story:** As a player, I want portals to be visually distinct, so that I can easily identify them in the game world.

#### Acceptance Criteria

1. THE Portal SHALL include a Sprite2D child node displaying a portal texture
2. THE portal texture SHALL be located at res://assets/environment/portal.png
3. THE Sprite2D SHALL be scaled appropriately (approximately 1.56x horizontal, 1.25x vertical)
4. THE Sprite2D SHALL be positioned at the center of the collision shape
5. THE portal visual SHALL be clearly visible against the game background
6. THE portal visual SHALL provide clear indication of interactivity

#### Implementation Notes

- Current implementation uses a portal.png sprite as a child of the CollisionShape2D
- The sprite is scaled to match the collision area size
- Visual feedback helps players understand where they can interact

### Requirement 11: Dual-Mode Portal Operation

**User Story:** As a developer, I want portals to support both local teleportation and scene transitions, so that I can use the same system for different gameplay needs.

#### Acceptance Criteria

1. WHEN teleport_destination is set and target_destination is empty, THE Portal SHALL perform local teleportation only
2. WHEN teleport_destination is set and target_destination is not empty, THE Portal SHALL perform local teleportation (priority mode)
3. WHEN teleport_destination is null and target_destination is not empty, THE Portal SHALL perform scene transition
4. WHEN both teleport_destination and target_destination are unset, THE Portal SHALL do nothing
5. THE Portal_Script SHALL check teleport_destination first before checking target_destination
6. THE local teleportation SHALL use call_deferred to set the player's global_position

#### Implementation Notes

- The current implementation prioritizes teleport_destination over target_destination
- This allows flexible portal configuration for different use cases
- Local teleportation is useful for large levels with multiple zones
- Scene transitions are better for completely separate areas with different assets

### Requirement 12: Debug and Error Handling

**User Story:** As a developer, I want comprehensive debug logging and error handling, so that I can troubleshoot portal issues quickly.

#### Acceptance Criteria

1. THE Portal_Script SHALL log when a body enters the portal area
2. THE log message SHALL include the body's name property
3. THE log message SHALL include the body's group membership
4. THE Portal_Script SHALL validate that target_destination is not an empty string before attempting scene transition
5. THE Portal_Script SHALL gracefully handle missing loading_screen singleton
6. THE Portal_Script SHALL fall back to direct scene change if loading_screen is unavailable
7. THE Portal_Script SHALL use get_node_or_null for safe node lookups

#### Implementation Notes

- Debug logging format: `"body entered: [body_name] groups: [group_array]"`
- The script checks for loading_screen existence before attempting to call its methods
- Fallback behavior ensures portals work even without loading screen implementation


## Non-Functional Requirements

### Performance Requirements

1. **Portal Detection Response Time**
   - Portal collision detection SHALL respond within 1 frame (16ms at 60 FPS)
   - Scene transitions SHALL complete within 2 seconds on target hardware
   - Local teleportation SHALL be instantaneous (same frame)

2. **Memory Usage**
   - Each portal instance SHALL use less than 1KB of memory
   - Scene transitions SHALL not cause memory leaks
   - Unloaded scenes SHALL be properly freed from memory

3. **Scalability**
   - The system SHALL support up to 20 portals per scene without performance degradation
   - Multiple portals SHALL be able to trigger simultaneously without conflicts

### Reliability Requirements

1. **Portal Activation Consistency**
   - Portals SHALL activate 100% of the time when the player enters the collision area
   - Portal activation SHALL not be affected by player velocity or approach angle
   - Portals SHALL not trigger multiple times for a single entry

2. **Scene Transition Safety**
   - Scene transitions SHALL not corrupt game state
   - Failed scene loads SHALL not crash the game
   - Player position SHALL always be valid after transition

### Usability Requirements

1. **Visual Clarity**
   - Portals SHALL be visually distinguishable from other game elements
   - Portal interaction areas SHALL match visual representation
   - Players SHALL be able to identify portal destinations (future enhancement)

2. **Predictability**
   - Portal behavior SHALL be consistent across all instances
   - Players SHALL be able to predict portal outcomes based on visual cues
   - Return portals SHALL always return to the expected location

## Constraints

### Technical Constraints

1. **Engine Version**
   - System MUST be compatible with Godot 4.x
   - System MUST use GDScript (not C# or other languages)
   - System MUST work with Godot's built-in physics engine

2. **Scene Structure**
   - Portals MUST be Area2D nodes (not other collision types)
   - Player MUST be a physics body (CharacterBody2D, RigidBody2D, etc.)
   - Marker2D nodes MUST be used for spawn points

3. **File Organization**
   - Portal script MUST be located at res://scene/LevelOne/portal.gd
   - Planet scenes MUST be in res://scene/LevelOne/ directory
   - Scene paths MUST use res:// protocol

### Design Constraints

1. **Single Script Approach**
   - All portal functionality MUST be in a single reusable script
   - No portal-specific subclasses SHALL be created
   - Configuration MUST be done through exported properties

2. **Group-Based Detection**
   - Player detection MUST use Godot's group system
   - The "player" group name MUST be used consistently
   - No alternative detection methods SHALL be implemented

### Business Constraints

1. **Development Time**
   - Core portal system is already implemented
   - Additional planet scenes need to be created
   - Testing and polish required before release

2. **Scope Limitations**
   - System supports exactly 3 planet zones (C, D, E)
   - No dynamic portal creation at runtime
   - No portal-to-portal chaining

## Assumptions

### Player Behavior Assumptions

1. Players will explore and discover portals naturally during gameplay
2. Players understand that portals are interactive elements
3. Players expect to be able to return from side areas
4. Players will not attempt to exploit portal mechanics

### Technical Assumptions

1. The player character is properly configured with collision layers
2. The player character is added to the "player" group
3. Scene files are properly saved and not corrupted
4. The Godot project structure remains consistent

### Game Design Assumptions

1. The main level provides adequate space for portal placement
2. Planet zones are designed to be self-contained experiences
3. Return portals are placed in accessible locations
4. Portal placement does not create softlock situations

## Dependencies

### Internal Dependencies

1. **Player Scene** (`res://scene/player.tscn`)
   - Must exist and be properly configured
   - Must be in the "player" group
   - Must have collision detection enabled

2. **Main Level Scene** (`res://scene/LevelOne/level1.tscn` or `res://scene/main.tscn`)
   - Must exist as the primary gameplay scene
   - Must have spawn points defined
   - Must have space for portal placement

3. **Portal Assets** (`res://assets/environment/portal.png`)
   - Portal texture must exist
   - Texture must be appropriate size and format
   - Texture must be visually distinct

### External Dependencies

1. **Godot Engine**
   - Version 4.x required
   - Standard library functions used (get_tree, change_scene_to_file)
   - Physics engine required for collision detection

2. **Optional: Loading Screen System**
   - If implemented, must be a singleton named "loading_screen"
   - Must have a load_scene(path: String) method
   - System gracefully degrades if not present

### Scene Dependencies

```
portal.gd
├── Depends on: Area2D (Godot built-in)
├── Depends on: Marker2D (Godot built-in)
└── Optional: loading_screen singleton

planet_1.tscn
├── Depends on: portal.gd
├── Depends on: portal.png texture
└── Depends on: tileset.png texture

level1.tscn
├── Depends on: player.tscn
├── Depends on: planet_1.tscn
└── Depends on: portal.gd
```

## Future Enhancements

### Potential Features (Out of Current Scope)

1. **Portal Visual Effects**
   - Animated portal sprites
   - Particle effects on entry/exit
   - Sound effects for transitions
   - Screen transition effects

2. **Advanced Portal Mechanics**
   - One-way portals
   - Locked portals requiring keys/conditions
   - Portal cooldowns
   - Portal activation animations

3. **Player State Preservation**
   - Save player health across transitions
   - Preserve inventory state
   - Track visited planets
   - Remember player orientation

4. **Portal Discovery System**
   - Portals start inactive/hidden
   - Unlock portals through gameplay
   - Visual indicators for undiscovered portals
   - Map integration showing portal locations

5. **Multi-Destination Portals**
   - Single portal with multiple destinations
   - Player choice of destination
   - Conditional routing based on game state

6. **Portal Network**
   - Direct planet-to-planet connections
   - Hub world with portal access
   - Fast travel system
   - Portal map/menu

## Testing Requirements

### Unit Testing

1. **Portal Script Tests**
   - Test teleport_destination mode
   - Test target_destination mode
   - Test player group detection
   - Test null/empty property handling
   - Test loading_screen integration

### Integration Testing

1. **Scene Transition Tests**
   - Test main level to Planet_C transition
   - Test Planet_C to main level return
   - Test player position after transition
   - Test multiple portal interactions

2. **Player Interaction Tests**
   - Test player entering portal from different angles
   - Test player velocity during portal entry
   - Test non-player bodies (should be ignored)
   - Test rapid portal re-entry

### System Testing

1. **Full Gameplay Tests**
   - Complete level traversal with portal usage
   - Test all three planet zones (when implemented)
   - Test return from each planet
   - Test edge cases and boundary conditions

### Acceptance Testing

1. **User Experience Tests**
   - Portal visibility and discoverability
   - Transition smoothness
   - Return portal accessibility
   - Overall player satisfaction

## Revision History

| Version | Date | Author | Changes |
|---------|------|--------|---------|
| 1.0 | Initial | System | Initial requirements document created |
| 1.1 | Current | Enhanced | Added system architecture, implementation notes, non-functional requirements, constraints, assumptions, dependencies, future enhancements, and testing requirements |

## Approval

This requirements document requires approval from:
- [ ] Game Designer - Gameplay and user experience validation
- [ ] Lead Developer - Technical feasibility and architecture review
- [ ] QA Lead - Testing requirements and acceptance criteria review
- [ ] Project Manager - Scope and timeline alignment

---

**Document Status**: Draft - Enhanced with comprehensive details
**Last Updated**: May 9, 2026
**Next Review**: Upon completion of Planet_D and Planet_E implementation
