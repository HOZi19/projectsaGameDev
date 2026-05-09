# Portal System Testing Guide

## Quick Test Steps

### 1. Test Portal C (Purple)
1. Run the game (level1.tscn)
2. Navigate to Portal C at position (3395, -348)
3. Walk into the purple portal
4. **Expected Result**: 
   - Scene changes to planet_1
   - Player spawns at left platform (79, 307)
   - Console shows: "✓ Spawning player at Spawn Point C (Purple Portal)"

### 2. Test Portal D (Red)
1. Run the game (level1.tscn)
2. Navigate to Portal D at position (3926, -946)
3. Walk into the red portal
4. **Expected Result**: 
   - Scene changes to planet_1
   - Player spawns at right platform (1066, 0)
   - Console shows: "✓ Spawning player at Spawn Point D (Red Portal)"

### 3. Test Portal E (Cyan)
1. Run the game (level1.tscn)
2. Navigate to Portal E at position (4385, -643)
3. Walk into the cyan portal
4. **Expected Result**: 
   - Scene changes to planet_1
   - Player spawns at top platform (607, -299)
   - Console shows: "✓ Spawning player at Spawn Point E (Cyan Portal)"

## Console Output Reference

### Successful Portal C Teleport
```
✓ Portal C initialized at: (3395, -348)
🔵 Portal C - Body entered: Player Groups: ["player"]
✓ Portal C - Player detected! Starting teleport...
Portal C - Teleporting to planet_1...
Portal C - Set active portal ID: portal_c
✓ Portal C - Scene change initiated
=== Planet Spawn Manager Starting ===
✓ Found player by group: Player
✓ Active portal ID: portal_c
✓ Spawning player at Spawn Point C (Purple Portal)
→ Positioning player at: (79, 307)
✓ Player positioned successfully
=== Spawn Complete ===
```

### Successful Portal D Teleport
```
✓ Portal D initialized at: (3926, -946)
🔴 Portal D - Body entered: Player Groups: ["player"]
✓ Portal D - Player detected! Starting teleport...
Portal D - Teleporting to planet_1...
Portal D - Set active portal ID: portal_d
✓ Portal D - Scene change initiated
=== Planet Spawn Manager Starting ===
✓ Found player by group: Player
✓ Active portal ID: portal_d
✓ Spawning player at Spawn Point D (Red Portal)
→ Positioning player at: (1066, 0)
✓ Player positioned successfully
=== Spawn Complete ===
```

### Successful Portal E Teleport
```
✓ Portal E initialized at: (4385, -643)
🔵 Portal E - Body entered: Player Groups: ["player"]
✓ Portal E - Player detected! Starting teleport...
Portal E - Teleporting to planet_1...
Portal E - Set active portal ID: portal_e
✓ Portal E - Scene change initiated
=== Planet Spawn Manager Starting ===
✓ Found player by group: Player
✓ Active portal ID: portal_e
✓ Spawning player at Spawn Point E (Cyan Portal)
→ Positioning player at: (607, -299)
✓ Player positioned successfully
=== Spawn Complete ===
```

## Common Issues and Solutions

### Issue: Portal doesn't trigger
**Symptoms**: Walking into portal does nothing

**Check**:
1. Console shows "Body entered" message?
   - NO → Player collision layer issue
   - YES → Continue to step 2

2. Console shows "Player detected"?
   - NO → Player not in "player" group
   - YES → Portal is working

**Solution**:
- Open player.tscn
- Select Player node
- In Inspector, check "Groups" tab
- Ensure "player" group is added

### Issue: Wrong spawn location
**Symptoms**: Player spawns at wrong platform or falls

**Check Console**:
- Look for "Active portal ID: portal_X"
- Look for "Spawning player at Spawn Point X"

**Solution**:
- If portal_id is wrong: Check portal script PORTAL_ID constant
- If spawn point is wrong: Check planet_spawn_manager.gd match statement
- If position is wrong: Check spawn point positions in planet_1.tscn

### Issue: Player falls through platform
**Symptoms**: Player spawns but immediately falls

**Check**:
1. Spawn point Y position is above platform
2. Platform has StaticBody2D with CollisionShape2D
3. Player collision is enabled

**Solution**:
- Open planet_1.tscn
- Check spawn point positions:
  - SpawnPointC: Y should be ~307 (platform at 323)
  - SpawnPointD: Y should be ~0 (platform at 16)
  - SpawnPointE: Y should be ~-299 (platform at -283)

### Issue: PortalManager not found
**Symptoms**: Console shows "⚠ PortalManager not found!"

**Check**:
- Open Project → Project Settings → Autoload
- Verify "PortalManager" is listed
- Path should be: `res://scene/LevelOne/portal_manager.gd`
- Enabled checkbox should be checked

**Solution**:
- Add PortalManager to autoload if missing
- Restart Godot editor

### Issue: Double teleportation
**Symptoms**: Player teleports twice rapidly

**This should be fixed** by the new code, but if it happens:
- Check cooldown is set to 1.5 seconds
- Check `can_teleport` flag is working
- Verify no duplicate portal instances in scene

## Visual Verification

### In level1.tscn
- Portal C should be purple/violet colored
- Portal D should be red/orange colored
- Portal E should be cyan/blue colored

### In planet_1.tscn
- Platform C (left) should be purple-ish
- Platform D (right) should be red-ish
- Platform E (top) should be cyan-ish

## Performance Check

- Teleportation should feel smooth (0.3s delay)
- No lag or stuttering during scene change
- Player should land solidly on platform
- No physics glitches or jittering

## Return Portal Test

After teleporting to planet_1:
1. Find the return portal at (-763, 493)
2. Walk into it
3. **Expected**: Return to level1.tscn
4. **Note**: Return portal uses old portal.gd script (different system)

## Final Checklist

- [ ] Portal C works and spawns at correct location
- [ ] Portal D works and spawns at correct location
- [ ] Portal E works and spawns at correct location
- [ ] No falling through platforms
- [ ] No double teleportation
- [ ] Console output is clean and informative
- [ ] Return portal works
- [ ] No errors in console
- [ ] Smooth teleportation experience

## If All Tests Pass

Congratulations! Your portal system is working correctly. The fixes have:
- ✅ Simplified portal detection logic
- ✅ Fixed spawn point positions
- ✅ Improved error handling
- ✅ Added better debugging output
- ✅ Prevented double-teleportation issues
