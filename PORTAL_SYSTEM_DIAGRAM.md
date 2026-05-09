# Portal System Architecture

## Scene Flow

```
┌─────────────────────────────────────────────────────────────┐
│                        level1.tscn                          │
│                                                             │
│  ┌──────────┐      ┌──────────┐      ┌──────────┐        │
│  │ Portal C │      │ Portal D │      │ Portal E │        │
│  │ (Purple) │      │  (Red)   │      │  (Cyan)  │        │
│  │ @3395,-348│     │ @3926,-946│     │ @4385,-643│       │
│  └────┬─────┘      └────┬─────┘      └────┬─────┘        │
│       │                 │                  │               │
│       │ Player enters   │                  │               │
│       ▼                 ▼                  ▼               │
│  Sets portal_id    Sets portal_id    Sets portal_id       │
│  "portal_c"        "portal_d"        "portal_e"           │
│       │                 │                  │               │
│       └─────────────────┴──────────────────┘               │
│                         │                                  │
│                         ▼                                  │
│              change_scene_to_file()                        │
│         "res://scene/LevelOne/planet_1.tscn"              │
└─────────────────────────────────────────────────────────────┘
                          │
                          ▼
┌─────────────────────────────────────────────────────────────┐
│                      planet_1.tscn                          │
│                                                             │
│  ┌──────────────────────────────────────────────────┐      │
│  │         planet_spawn_manager.gd                  │      │
│  │  1. Reads PortalManager.active_portal_id        │      │
│  │  2. Matches portal_id to spawn point            │      │
│  │  3. Positions player at spawn point             │      │
│  └──────────────────────────────────────────────────┘      │
│                         │                                  │
│         ┌───────────────┼───────────────┐                 │
│         ▼               ▼               ▼                 │
│  ┌────────────┐  ┌────────────┐  ┌────────────┐         │
│  │SpawnPoint C│  │SpawnPoint D│  │SpawnPoint E│         │
│  │  (79, 307) │  │ (1066, 0)  │  │ (607,-299) │         │
│  │            │  │            │  │            │         │
│  │ Platform C │  │ Platform D │  │ Platform E │         │
│  │  (Purple)  │  │   (Red)    │  │   (Cyan)   │         │
│  └────────────┘  └────────────┘  └────────────┘         │
│                                                             │
│  ┌──────────────────────────────────────────────────┐      │
│  │              Return Portal                       │      │
│  │  Teleports back to level1.tscn                  │      │
│  │  @ (-763, 493)                                   │      │
│  └──────────────────────────────────────────────────┘      │
└─────────────────────────────────────────────────────────────┘
```

## Portal ID Mapping

| Portal | Color  | Location in level1 | Portal ID  | Spawn Point | Location in planet_1 |
|--------|--------|-------------------|------------|-------------|---------------------|
| C      | Purple | (3395, -348)      | "portal_c" | SpawnPointC | (79, 307)          |
| D      | Red    | (3926, -946)      | "portal_d" | SpawnPointD | (1066, 0)          |
| E      | Cyan   | (4385, -643)      | "portal_e" | SpawnPointE | (607, -299)        |

## PortalManager (Autoload Singleton)

```
┌─────────────────────────────────────────┐
│         PortalManager                   │
│  (Global Singleton - Always Available)  │
├─────────────────────────────────────────┤
│  Properties:                            │
│  • active_portal_id: String            │
│  • is_teleporting: bool                │
│  • teleport_cooldown: float            │
│                                         │
│  Methods:                               │
│  • clear_active_portal()               │
│  • get_spawn_point_name()              │
│  • request_teleport()                  │
└─────────────────────────────────────────┘
```

## Collision Setup

### Portal Area2D
- **collision_layer**: 0 (doesn't collide with anything)
- **collision_mask**: 1 (detects objects on layer 1)
- **monitoring**: true (can detect bodies)
- **monitorable**: false (can't be detected by others)

### Player CharacterBody2D
- **collision_layer**: 1 (exists on layer 1)
- **collision_mask**: 3 (detects layers 1 and 2)
- **groups**: ["player"]

## Signal Flow

```
Player enters Portal Area2D
         │
         ▼
body_entered signal fires
         │
         ▼
_on_body_entered(body)
         │
         ▼
Check: body.is_in_group("player") && can_teleport
         │
         ▼
_attempt_teleport()
         │
         ├─ Set can_teleport = false
         ├─ Set PortalManager.active_portal_id
         ├─ Play sound/animation
         ├─ await 0.3 seconds
         └─ change_scene_to_file()
                  │
                  ▼
         planet_1.tscn loads
                  │
                  ▼
         planet_spawn_manager._ready()
                  │
                  ├─ Find player node
                  ├─ Read active_portal_id
                  ├─ Match to spawn point
                  ├─ Position player
                  └─ Clear active_portal_id
```

## Troubleshooting

### Portal doesn't trigger
- Check player has "player" group
- Check portal collision_mask = 1
- Check player collision_layer includes 1
- Look for "Body entered" message in console

### Wrong spawn location
- Check PortalManager.active_portal_id value
- Verify spawn point positions match platforms
- Check planet_spawn_manager logs

### Player falls through platform
- Verify spawn point Y position is above platform
- Check platform collision is enabled
- Ensure player physics is active
