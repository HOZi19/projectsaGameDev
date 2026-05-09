# Portal System - Quick Reference Card

## 🎯 Portal Locations (level1.tscn)

| Portal | Color  | Position      | Emoji |
|--------|--------|---------------|-------|
| C      | Purple | (3395, -348)  | 🔵    |
| D      | Red    | (3926, -946)  | 🔴    |
| E      | Cyan   | (4385, -643)  | 🔵    |

## 🎯 Spawn Locations (planet_1.tscn)

| Spawn Point | Platform | Position    | From Portal |
|-------------|----------|-------------|-------------|
| SpawnPointC | Left     | (79, 307)   | Portal C    |
| SpawnPointD | Right    | (1066, 0)   | Portal D    |
| SpawnPointE | Top      | (607, -299) | Portal E    |

## 🔧 Portal Configuration

```gdscript
# Collision Setup
collision_layer = 0  # Don't collide
collision_mask = 1   # Detect player
monitoring = true    # Can detect
monitorable = false  # Can't be detected

# Teleport Settings
teleport_cooldown = 1.5  # seconds
PORTAL_ID = "portal_c"   # or portal_d, portal_e
```

## 📊 Data Flow

```
Player → Portal → PortalManager → planet_1 → SpawnManager → Spawn Point
```

## 🐛 Quick Debug

### Check Portal Detection
```gdscript
# Should see in console:
"🔵 Portal C - Body entered: Player Groups: ['player']"
"✓ Portal C - Player detected! Starting teleport..."
```

### Check Spawn
```gdscript
# Should see in console:
"✓ Active portal ID: portal_c"
"✓ Spawning player at Spawn Point C (Purple Portal)"
"→ Positioning player at: (79, 307)"
```

## ⚡ Common Fixes

### Portal Not Working
```gdscript
# Check player group
if not player.is_in_group("player"):
    player.add_to_group("player")
```

### Wrong Spawn
```gdscript
# Verify in planet_spawn_manager.gd
match portal_id:
    "portal_c": spawn_point = spawn_point_c
    "portal_d": spawn_point = spawn_point_d
    "portal_e": spawn_point = spawn_point_e
```

### Falling Through
```gdscript
# Check spawn Y is above platform Y
SpawnPointC.y = 307  # Platform at 323
SpawnPointD.y = 0    # Platform at 16
SpawnPointE.y = -299 # Platform at -283
```

## 📁 Modified Files

- ✅ `portal_c.gd`
- ✅ `portal_d.gd`
- ✅ `portal_e.gd`
- ✅ `planet_1.tscn`
- ✅ `planet_spawn_manager.gd`

## 🎮 Test Sequence

1. **Run** level1.tscn
2. **Go to** Portal C/D/E
3. **Walk in** portal
4. **Verify** correct spawn
5. **Check** console output

## 📞 Autoload Check

```
Project → Project Settings → Autoload
✓ PortalManager: res://scene/LevelOne/portal_manager.gd
```

## 🎨 Color Codes

```gdscript
PORTAL_C = Color(0.6, 0.2, 0.8, 1.0)  # Purple
PORTAL_D = Color(1.0, 0.2, 0.1, 1.0)  # Red
PORTAL_E = Color(0.1, 0.8, 0.9, 1.0)  # Cyan
```

## ✅ Success Indicators

- ✓ No errors in console
- ✓ Player spawns at correct platform
- ✓ No falling through floor
- ✓ Smooth transition
- ✓ Clear debug messages

## 📚 Full Documentation

- `README_PORTAL_FIX.md` - Overview
- `PORTAL_FIX_SUMMARY.md` - Technical details
- `PORTAL_SYSTEM_DIAGRAM.md` - Architecture
- `TESTING_GUIDE.md` - Testing procedures

---
**Quick Tip**: Watch console for emoji indicators (🔵🔴) to track which portal is triggering!
