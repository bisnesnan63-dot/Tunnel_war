--[[
  CTF Toolkit v11 (movement back, battlefield, kit reskin)
  Game:     Roblox CTF (Place 86277251633288) - Red vs Blue, flags, rifles, shovels, builds
  Language: Luau, executor script (client side)
  Run:      execute in-game.

  Keys:     RightShift  open/close menu (or the round "CTF" button)
            RMB / AIM button  hold to aim (mode "Hold")
            Z           aim on/off (mode "Toggle")
            X           switch to the next target while locked
            End         panic: unload everything at once

  What changed in v11
    * Reskinned with the new Ropi Hub kit: the brand image in the header, its toggle switches, dropdown
      and primary-button look (kit pieces win over the older ones where both exist), rounder corners.
    * Movement is back, rewritten to react to the game's own Humanoid changes (property-changed signals)
      instead of racing them once a frame, so a boost does not get silently overwritten, and it survives
      respawns. A single "Speed Multiplier" slider, a jump multiplier, bunny hop.
    * Battlefield: Flag ESP (both flags, carrier status) and Flag Alerts (taken / dropped / returned).
      Grenade Warnings: flashes and names a thrown grenade or smoke model within range.
    * Weapons: No Spread (compensates the random spread on your own manual shots, not only the silent
      aim's), Full Auto (holds a semi-auto trigger), Scope Zoom (its own FOV while scoped).
    * Hit Effects: a hit/kill marker flashes on screen; it also tries to play a sound, but there is no
      game remote that confirms a hit, so this part is a guess timed off your own shots and the enemy's
      health, not a certainty, and the sound id is a placeholder.
    * Flag ESP / Alerts and Grenade Warnings are read from the game's own CaptureFlagDisplay script
      (Status / CarrierId attributes) and from instance names, so wording may not match every case.
    None of this was run in Roblox; only read from your files and checked for syntax here.

  What changed in v10
    * SILENT AIM now has two methods (Silent page -> Method):
        Imitation (default): no hook at all. The camera snaps to the closest visible enemy by itself,
          nothing to hold or press; "Auto fire" shoots when the crosshair is on the target. It uses the
          Aim page settings (target, priority, wall check, range) and its own "snap speed".
        Hook (the old method): the shot target is swapped in WeaponAction:FireServer. The __namecall hook
          is now installed only when something needs it (Hook method, knife aura / throw, grenade aim,
          turret aim), so Imitation users never touch it; the silent state is reset on every respawn.
    * ESP is highlight only (outline + fill through walls, fill strength slider). Names, health, weapon,
      distance, flag / base / turret labels are gone.
    * Movement (speed, jump, bunny hop) is removed.
    * Triggerbot / auto fire now shoot with Tool:Activate, so mouse1click is no longer required.

  What changed in v9
    * Silent aim accuracy: a wall raycast runs BEFORE the game's own trace (cheaper, catches cover the
      trace basis sometimes disagrees on), more enemies are considered (up to 6, was 3) and every hit
      offset is tried (5, was 3), so a blocked head still finds a free spot on the body.
    * Movement fix: speed/jump bonuses now react to the game's own Humanoid changes (property-changed
      signals) instead of racing them once a frame, so a boost no longer gets silently overwritten; it
      also survives respawns (CharacterAdded) and restores the true value on unload or toggle-off.
    * Interface language: English / Українська in Misc, with a small flag on the header and the launcher,
      and the accent colour switches to the flag's blue and yellow.
    * Visuals: Potato graphics flattens textures and meshes to their plain colour (and disables shadows)
      to cut lag on weak devices; restores everything when turned off.

  What changed in v8 (fixes)
    * SILENT AIM FIX. The old hook ran Roblox method calls (tool:GetAttribute, FindFirstChild, the game's
      ShotPattern.trace ...) inside the __namecall hook. Every such call overwrites the "current namecall
      method", so the original FireServer was then dispatched with a wrong method name and the shot could
      be lost. Now the target is prepared 15 times a second in a Heartbeat loop and the hook only swaps one
      argument from a cache (no method calls inside the hook). setnamecallmethod is used when available.
    * Guns are detected with the game's own TunnelWeapon attribute. Auto reload now reloads on an empty
      magazine, and "Smart reload" also reloads below 60% when no enemy is near for 1.5 s.
    * Diagnostics: a SILENT line under the aim status shows ready / the reason it cannot fire, the Info page
      shows live counters, and the Silent page has a self-test button.

  What changed in v7
    * SILENT AIM. The game's weapon client sends the server WeaponAction:FireServer(tool, "Fire", aimTarget,
      muzzleOrigin) and the server builds the bullet from muzzleOrigin towards aimTarget. A __namecall hook
      swaps aimTarget for the closest enemy. Before swapping, the game's own ShotPattern.trace is run on the
      new target, so the shot is only redirected when that trace says it will reach the enemy. Spread is
      cancelled with the game's own getDirections, and enemies are led by ping + interpolation.
    * Auto fire (Tool:Activate when a verified hit exists) and auto reload.
    * Knife aura (reports a victim within reach) and knife throw aim; grenade aim (solves the arc of the
      game's grenade launch: dir * 83 + (0, 28, 0)); turret aim.
    * Movement: small speed and jump bonuses and bunny hop (the server runs a movement check, keep them small).
    * Radar, no scope overlay, no screen effects; new Silent and Move pages, dashboard tiles, scrolling sidebar.
    * Verified math in silent_math_test.py.

  What changed in v6 (aim accuracy)
    * Moving targets: the aim point is predicted from the velocity this client actually sees
      (position difference, smoothed), so heads stay under the crosshair while the target walks,
      strafes or jumps (vertical weight 0.5 + gravity while airborne).
    * "Compensate smoothing lag": smoothing used to trail behind a moving target; now the aim leads by
      exactly the smoothing time constant, so smooth aim and accurate aim no longer fight.
    * Multi-point: if the centre of the head/body is hidden, any visible point inside the hitbox is used.
    * "Bullet speed" slider adds travel-time lead for slow projectiles (0 = hitscan).
    * Dead zone 0.16 -> 0.023 deg; HUD shows the live aim error; triggerbot fires when the crosshair is
      really inside the target hitbox. Acquisition scan runs 20 times a second instead of every frame.
    * Verified with aim_sim_test.py (16 checks on the maths).

  What changed in v5
    * The menu now uses the REAL pictures from the ROPI HUB pack instead of look-alikes: glass panels,
      sidebar with the lit "Home" pill, toggle switches, slider track and fill, dropdown rows,
      buttons (default / primary / danger), notification cards with their status icons, the white R logo
      and the round R launcher. Text baked into the pack's pictures was cut out, so the labels are live.
    * Pictures are embedded (base64), written once to workspace/ROPI_HUB_assets and loaded with
      getcustomasset. Without writefile / getcustomasset the menu falls back to plain shapes.

  What changed in v4
    * New menu in the ROPI HUB style: sidebar (Home / Aim / ESP / Visuals / Misc / Info), pill
      switches, sliders with value chips, dropdowns, notifications, live FPS / Ping / Nearest chips.
    * The PNG pack is embedded in this file (base64). On start it is written once to the executor
      workspace (folder ROPI_HUB_assets) and loaded with getcustomasset. If the executor cannot do
      that, the menu falls back to plain tiles with letters.
    * Aim now attacks the CLOSEST enemy to you first (priority "Distance") and, with
      "Switch to closer enemy", jumps to someone who comes clearly closer (hysteresis, no jitter).

  What changed in v3
    * FOV circle removed. Targets are now chosen by ANGLE to the camera direction, not by screen
      position, so it also works on a phone while you move the sticks.
    * 360 mode: every enemy around you can be locked, including the ones behind you.
    * Mobile: round AIM / NEXT buttons on screen (hold or toggle), bigger menu rows and sliders,
      draggable open button, menu size slider, sliders do not scroll the page while dragging.

  What changed in v2
    * Sticky aim lock. The target is chosen ONCE when aiming starts and is kept until it dies,
      leaves range, or stays hidden longer than "Keep lock behind cover". No more flipping
      between two enemies, which was the back-and-forth shaking.
    * Frame-rate independent smoothing, dead zone, smoothed velocity for "Lead".
    * Part fallback (Head -> torso -> root) with a slow upgrade back, so the aim point does not flicker.
    * Wall check ignores non-collidable parts (boundaries, decor).
    * Lock HUD and lock dot.
    * Target priority: Crosshair / Distance / Lowest health. Only-when-gun option.
    * Triggerbot (needs executor mouse1click): fires while aiming and an enemy is under the crosshair.
    * ESP shows weapon, coloured health, [LOCK] tag. Quick switches, presets, saved config.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local HttpService = game:GetService("HttpService")

local lp = Players.LocalPlayer
local genv = (getgenv and getgenv()) or _G
if genv.CTFToolkitUnload then pcall(genv.CTFToolkitUnload) end

----------------------------------------------------------------------
-- keys
----------------------------------------------------------------------
local TOGGLE_KEY = Enum.KeyCode.RightShift
local AIM_TOGGLE_KEY = Enum.KeyCode.Z
local AIM_SWITCH_KEY = Enum.KeyCode.X
local PANIC_KEY = Enum.KeyCode.End

local isMobile = UIS.TouchEnabled and not UIS.KeyboardEnabled

----------------------------------------------------------------------
-- settings
----------------------------------------------------------------------
local cfg = {
    -- visuals
    espOn = true, showTeam = false, espRange = 2000, espFill = 65, flagEsp = false, flagAlerts = false,
    nadeWarn = false, nadeWarnRange = 40,
    -- aim
    aimOn = false, aimMode = isMobile and "Toggle" or "Hold", aimPart = "Auto", priority = "Distance",
    aim360 = true, aimAngle = 45, aimSmooth = 7, aimRange = 600, lead = 0, holdTime = 0.4,
    aimWall = true, aimTeam = true, gunOnly = true, hud = true, touchBtns = isMobile, retarget = true,
    bulletSpeed = 0, smoothComp = true, multiPoint = true,
    -- silent aim and automation
    silentOn = false, silentMethod = "Imitation", autoSmooth = 1, silentPriority = "Distance", silentPart = "Auto", silent360 = true, silentAngle = 60,
    silentHit = 100, silentCheck = true, silentSpread = true, silentLead = true, silentLeadScale = 100,
    silentWall = true,
    autoFire = false, autoFireDelay = 40, autoReload = true, smartReload = true,
    knifeAura = false, knifeReach = 8, knifeThrow = false, noSpread = false, fullAuto = false,
    scopeZoom = false, zoomFov = 35, hitFx = false, hitSound = false, nadeAim = false, turretAim = false,
    -- movement
    speedOn = false, speedPct = 15, jumpOn = false, jumpPct = 10, bhop = false,
    -- screen
    radar = false, radarRange = 150, noScope = false, noEffects = false, potato = false,
    lang = "English",
    -- trigger
    trigger = false, trigDelay = 50,
    -- misc
    fovOn = false, fovVal = 90, bright = false, noFog = false, afk = true, uiScale = 1,
}
local DEFAULTS = table.clone(cfg)

local TEAM_COLORS = {
    Red = Color3.fromRGB(235, 70, 70),
    Blue = Color3.fromRGB(70, 130, 255),
}
local COL_LOCK = Color3.fromRGB(255, 225, 80)

local BG = Color3.fromRGB(17, 18, 23)
local ROW = Color3.fromRGB(31, 32, 40)
local ACC = Color3.fromRGB(226, 228, 236)
local TXT = Color3.fromRGB(240, 241, 245)
local DIM = Color3.fromRGB(150, 153, 165)
local BTN_ON = Color3.fromRGB(78, 81, 98)
local GREEN = Color3.fromRGB(60, 214, 100)
local RED = Color3.fromRGB(235, 70, 70)
local AMBER = Color3.fromRGB(245, 190, 60)
local BLUE = Color3.fromRGB(80, 140, 255)

local GUNS = {
    ["Kar-98K"] = true, ["Luger"] = true, ["M14"] = true,
    ["PPSH-41"] = true, ["Trench Gun"] = true, ["Type 100"] = true,
}

local m1 = mouse1click -- nil if the executor does not provide it

----------------------------------------------------------------------
-- config file (saved automatically)
----------------------------------------------------------------------
local CFG_FILE = "ctf_toolkit_v11.json"
local canFile = typeof(writefile) == "function" and typeof(readfile) == "function"
    and typeof(isfile) == "function"
local dirty = false

local function markDirty() dirty = true end

local function saveCfg()
    if not canFile then return end
    pcall(function() writefile(CFG_FILE, HttpService:JSONEncode(cfg)) end)
end

local function loadCfg()
    if not canFile then return end
    pcall(function()
        if not isfile(CFG_FILE) then return end
        local d = HttpService:JSONDecode(readfile(CFG_FILE))
        if type(d) ~= "table" then return end
        for k, v in pairs(d) do
            if cfg[k] ~= nil and type(cfg[k]) == type(v) then cfg[k] = v end
        end
    end)
end
loadCfg()

-- Prevent invalid persisted values from collapsing the entire interface.
if type(cfg.uiScale) ~= "number" or cfg.uiScale ~= cfg.uiScale then
    cfg.uiScale = 1
else
    cfg.uiScale = math.clamp(cfg.uiScale, 0.6, 1.4)
end

local conns = {}
local function connect(signal, fn)
    local c = signal:Connect(fn)
    conns[#conns + 1] = c
    return c
end

local unload, toggleWindow -- assigned below

----------------------------------------------------------------------
-- aim lock state
----------------------------------------------------------------------
local lock = { plr = nil, part = nil, off = Vector3.zero, lastPos = nil, aimPos = nil, lostAt = nil,
    vel = Vector3.zero, upT = 0, cool = 0, skip = nil, dist = 0 }

local function releaseLock(noCool)
    lock.plr = nil
    lock.part = nil
    lock.lostAt = nil
    lock.vel = Vector3.zero
    lock.lastPos = nil
    lock.aimPos = nil
    lock.off = Vector3.zero
    lock.cool = noCool and 0 or (os.clock() + 0.12)
end

----------------------------------------------------------------------
-- team helpers
----------------------------------------------------------------------
local function teamName(plr)
    if plr.Team then return plr.Team.Name end
    local ch = plr.Character
    local par = ch and ch.Parent
    if par and TEAM_COLORS[par.Name] then return par.Name end
    return nil
end

local function teamColor(plr)
    local n = teamName(plr)
    if n and TEAM_COLORS[n] then return TEAM_COLORS[n] end
    if plr.Team then return plr.TeamColor.Color end
    return Color3.fromRGB(255, 255, 255)
end

local function isEnemy(plr)
    local mine, theirs = teamName(lp), teamName(plr)
    if not mine or not theirs then return true end
    return mine ~= theirs
end

local function myRootPart()
    local ch = lp.Character
    return ch and ch:FindFirstChild("HumanoidRootPart")
end

local function heldTool()
    local ch = lp.Character
    return ch and ch:FindFirstChildOfClass("Tool")
end

local function holdingGun()
    local t = heldTool()
    return t ~= nil and GUNS[t.Name] == true
end

----------------------------------------------------------------------
-- containers
----------------------------------------------------------------------
local function guiParent()
    local ok, p = pcall(function() return gethui and gethui() end)
    if ok and p then return p end
    ok, p = pcall(function() return game:GetService("CoreGui") end)
    if ok and p then return p end
    return lp:WaitForChild("PlayerGui")
end

local rootParent = guiParent()

local holder = Instance.new("Folder")
holder.Name = "CTFToolkitWorld"
holder.Parent = rootParent

local gui = Instance.new("ScreenGui")
gui.Name = "CTFToolkit"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = rootParent

----------------------------------------------------------------------
-- ESP: players
----------------------------------------------------------------------
local esp = {}

local function killEsp(plr)
    local e = esp[plr]
    if e then
        if e.hl then e.hl:Destroy() end
        esp[plr] = nil
    end
end

-- highlight only: outline + fill through walls, team colour, yellow for the locked target
local function updateEsp()
    local myRoot = myRootPart()
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= lp then
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local show = cfg.espOn and hum and root and hum.Health > 0
            local d = (myRoot and root) and (root.Position - myRoot.Position).Magnitude or 0
            if show and d > cfg.espRange then show = false end
            if show and not cfg.showTeam and not isEnemy(plr) then show = false end

            if not show then
                killEsp(plr)
            else
                local e = esp[plr]
                if e and (e.char ~= char or not e.hl.Parent) then
                    killEsp(plr)
                    e = nil
                end
                if not e then
                    local hl = Instance.new("Highlight")
                    hl.Adornee = char
                    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    hl.OutlineTransparency = 0
                    hl.Parent = holder
                    e = { char = char, hl = hl }
                    esp[plr] = e
                end
                local col = (lock.plr == plr) and COL_LOCK or teamColor(plr)
                e.hl.FillTransparency = math.clamp(cfg.espFill / 100, 0, 1)
                e.hl.FillColor = col
                e.hl.OutlineColor = col
            end
        end
    end
end

connect(Players.PlayerRemoving, killEsp)

----------------------------------------------------------------------
-- lighting
----------------------------------------------------------------------
local origL = {
    Brightness = Lighting.Brightness,
    ClockTime = Lighting.ClockTime,
    GlobalShadows = Lighting.GlobalShadows,
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    FogEnd = Lighting.FogEnd,
    FogStart = Lighting.FogStart,
}

local function applyLighting()
    if cfg.bright then
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
        Lighting.GlobalShadows = false
        Lighting.Ambient = Color3.fromRGB(180, 180, 180)
        Lighting.OutdoorAmbient = Color3.fromRGB(180, 180, 180)
    end
    if cfg.noFog then
        Lighting.FogStart = 1e6 - 1
        Lighting.FogEnd = 1e6
    end
end

local function restoreLighting(group)
    if group == "bright" then
        for _, k in ipairs({ "Brightness", "ClockTime", "GlobalShadows", "Ambient", "OutdoorAmbient" }) do
            Lighting[k] = origL[k]
        end
    elseif group == "fog" then
        Lighting.FogEnd = origL.FogEnd
        Lighting.FogStart = origL.FogStart
    end
end

----------------------------------------------------------------------
-- aim assist (sticky lock)
----------------------------------------------------------------------
local aiming = false   -- RMB held
local toggled = false  -- Z toggle state

local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
rayParams.IgnoreWater = true
rayParams.RespectCanCollide = true

local function refreshRayFilter()
    local ex = {}
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then ex[#ex + 1] = p.Character end
    end
    for _, n in ipairs({ "TeamCharacters", "GrenadeAimPreview" }) do
        local f = Workspace:FindFirstChild(n)
        if f then ex[#ex + 1] = f end
    end
    rayParams.FilterDescendantsInstances = ex
end

local function canSee(cam, pos)
    local origin = cam.CFrame.Position
    return Workspace:Raycast(origin, pos - origin, rayParams) == nil
end

-- smoothing in use: the imitation has its own snap speed
local function smoothNow()
    if cfg.silentOn and cfg.silentMethod == "Imitation" then return cfg.autoSmooth end
    return cfg.aimSmooth
end

local function aimActive()
    if cfg.silentOn and cfg.silentMethod == "Imitation" then return true end
    if not cfg.aimOn then return false end
    if cfg.aimMode == "Always" then return true end
    if cfg.aimMode == "Hold" then return aiming end
    return toggled
end

local function partOrder(char)
    local names = (cfg.aimPart == "Auto")
        and { "Head", "UpperTorso", "HumanoidRootPart" }
        or { cfg.aimPart, "UpperTorso", "HumanoidRootPart" }
    local out = {}
    for _, n in ipairs(names) do
        local p = char:FindFirstChild(n)
        if p then out[#out + 1] = p end
    end
    return out
end

-- aim points inside a part, as fractions of its size (centre first); the others are used when the
-- centre is hidden behind cover (multi-point)
local OFFS = {
    Vector3.new(0, 0, 0),
    Vector3.new(0, 0.3, 0), Vector3.new(0, -0.3, 0),
    Vector3.new(0.3, 0, 0), Vector3.new(-0.3, 0, 0),
}
local V_WEIGHT = 0.5 -- how much of the vertical velocity is used for prediction (tuned in aim_sim_test.py)

local function partPoint(part, off)
    return part.CFrame:PointToWorldSpace(off * part.Size)
end

-- first visible aim point: parts in preferred order, centre first, then the other points
local function pickPart(char, cam)
    for _, p in ipairs(partOrder(char)) do
        if not cfg.aimWall then return p, OFFS[1] end
        local n = cfg.multiPoint and #OFFS or 1
        for i = 1, n do
            if canSee(cam, partPoint(p, OFFS[i])) then return p, OFFS[i] end
        end
    end
    return nil
end

local function firstChoice(char)
    return char:FindFirstChild(cfg.aimPart == "Auto" and "Head" or cfg.aimPart)
end

local function angleTo(cam, pos)
    local dir = pos - cam.CFrame.Position
    local m = dir.Magnitude
    if m < 0.01 then return 0 end
    return math.deg(math.acos(math.clamp(cam.CFrame.LookVector:Dot(dir / m), -1, 1)))
end

local function searchLimit()
    return cfg.aim360 and 180 or cfg.aimAngle
end

local function scanTargets(cam, skip)
    local myRoot = myRootPart()
    local limit = searchLimit()
    local bestPlr, bestPart, bestOff, bestScore

    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= lp and plr ~= skip and (not cfg.aimTeam or isEnemy(plr)) then
            local char = plr.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if hum and root and hum.Health > 0 then
                -- cheap pre-filter on the root before any raycast
                local dRoot = myRoot and (root.Position - myRoot.Position).Magnitude or 0
                if dRoot <= cfg.aimRange + 5 and (limit >= 180 or angleTo(cam, root.Position) <= limit + 10) then
                    local part, off = pickPart(char, cam)
                    if part then
                        local point = partPoint(part, off)
                        local ang = angleTo(cam, point)
                        local d3 = myRoot and (point - myRoot.Position).Magnitude or 0
                        if ang <= limit and d3 <= cfg.aimRange then
                            local score = ang
                            if cfg.priority == "Distance" then
                                score = d3 + ang * 0.001
                            elseif cfg.priority == "Health" then
                                score = hum.Health + ang * 0.01
                            end
                            if not bestScore or score < bestScore then
                                bestScore, bestPlr, bestPart, bestOff = score, plr, part, off
                            end
                        end
                    end
                end
            end
        end
    end
    return bestPlr, bestPart, bestOff
end

local function acquire(cam)
    local plr, part, off = scanTargets(cam, lock.skip)
    if not plr and lock.skip then plr, part, off = scanTargets(cam, nil) end
    if plr then
        local v0 = part.AssemblyLinearVelocity
        if v0.Magnitude > 80 then v0 = v0.Unit * 80 end
        lock.plr = plr
        lock.part = part
        lock.off = off
        lock.vel = v0
        lock.lastPos = nil
        lock.upT = os.clock()
        lock.lostAt = nil
        lock.skip = nil
        return true
    end
    return false
end

-- returns the point to aim at (with prediction), or nil (target hidden / released)
local function lockedAimPos(cam, dt)
    local plr = lock.plr
    local char = plr and plr.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not (hum and hum.Health > 0) then
        releaseLock()
        return nil
    end

    local now = os.clock()
    local part, off = lock.part, lock.off
    local good = part and part:IsDescendantOf(char)
        and (not cfg.aimWall or canSee(cam, partPoint(part, off)))
    if good then
        -- slowly go back to the preferred part and its centre (avoids head/torso flicker)
        local fc = firstChoice(char) or part
        if now - lock.upT > 0.4 and (part ~= fc or off ~= OFFS[1]) then
            lock.upT = now
            if not cfg.aimWall or canSee(cam, partPoint(fc, OFFS[1])) then
                part, off = fc, OFFS[1]
            end
        end
    else
        part, off = pickPart(char, cam)
    end

    if not part then
        lock.lostAt = lock.lostAt or now
        if now - lock.lostAt > cfg.holdTime then releaseLock() end
        return nil
    end
    lock.lostAt = nil
    if part ~= lock.part then lock.lastPos = nil end -- a part switch is not target movement
    lock.part, lock.off = part, off

    local point = partPoint(part, off)
    local myRoot = myRootPart()
    local d3 = myRoot and (point - myRoot.Position).Magnitude or 0
    if d3 > cfg.aimRange * 1.15 then
        releaseLock()
        return nil
    end
    if not cfg.aim360 and angleTo(cam, point) > math.min(180, cfg.aimAngle * 1.5 + 10) then
        releaseLock()
        return nil
    end

    -- velocity of what this client actually sees (position difference, smoothed)
    local pp = part.Position
    if lock.lastPos and dt > 1e-4 then
        local fd = (pp - lock.lastPos) / dt
        if fd.Magnitude > 120 then fd = fd.Unit * 120 end
        lock.vel = lock.vel:Lerp(fd, math.clamp(dt * 12, 0, 1))
    end
    lock.lastPos = pp

    -- prediction time: manual lead + bullet travel + the lag of our own smoothing
    local t = cfg.lead / 1000
    if cfg.bulletSpeed > 0 then t += d3 / cfg.bulletSpeed end
    if cfg.smoothComp and smoothNow() > 1 then t += smoothNow() / 60 end
    t = math.min(t, 0.6)

    local v = lock.vel
    local aim = point + Vector3.new(v.X * t, v.Y * t * V_WEIGHT, v.Z * t)
    if hum.FloorMaterial == Enum.Material.Air then
        aim += Vector3.new(0, -0.5 * Workspace.Gravity * t * t * V_WEIGHT, 0)
    end
    lock.dist = d3
    lock.aimPos = aim
    return aim
end

-- turns the camera towards pos; returns the angular error (degrees) before the step
local function applyAim(cam, pos, dt)
    local cf = cam.CFrame
    local dir = pos - cf.Position
    local m = dir.Magnitude
    if m < 0.5 then return 0 end
    dir = dir / m
    local look = cf.LookVector
    local dp = look:Dot(dir)
    local errDeg = math.deg(math.acos(math.clamp(dp, -1, 1)))
    if dp > 0 and look:Cross(dir).Magnitude < 4e-4 then return errDeg end -- dead zone (~0.023 deg)
    local goal = CFrame.lookAt(cf.Position, pos)
    local sm = smoothNow()
    local a = (sm <= 1) and 1 or (1 - math.exp(-dt * 60 / sm))
    cam.CFrame = cf:Lerp(goal, a)
    return errDeg
end

-- triggerbot helpers
local trigParams = RaycastParams.new()
trigParams.FilterType = Enum.RaycastFilterType.Exclude
trigParams.IgnoreWater = true
local trigSeen, trigNext = nil, 0

local function enemyUnderCrosshair(cam)
    local ex = {}
    if lp.Character then ex[1] = lp.Character end
    local gp = Workspace:FindFirstChild("GrenadeAimPreview")
    if gp then ex[#ex + 1] = gp end
    trigParams.FilterDescendantsInstances = ex
    local res = Workspace:Raycast(cam.CFrame.Position, cam.CFrame.LookVector * cfg.aimRange, trigParams)
    if not res then return false end
    local m = res.Instance:FindFirstAncestorOfClass("Model")
    local plr = m and Players:GetPlayerFromCharacter(m)
    return plr ~= nil and plr ~= lp and (not cfg.aimTeam or isEnemy(plr))
end

-- true when the crosshair is inside the locked target's hitbox (angular test), else a plain raycast
local function onTarget(cam)
    local part, aimPos = lock.part, lock.aimPos
    if lock.plr and part and aimPos and not lock.lostAt then
        local origin = cam.CFrame.Position
        local d = (aimPos - origin).Magnitude
        if d > 1 then
            local r = math.min(part.Size.X, part.Size.Y, part.Size.Z) * 0.45
            local ang = math.acos(math.clamp(cam.CFrame.LookVector:Dot((aimPos - origin) / d), -1, 1))
            if ang <= math.atan(r / d) then return true end
        end
    end
    return enemyUnderCrosshair(cam)
end

-- lock dot, HUD and on-screen buttons (plain GUI objects)
local btnAim, btnNext -- round on-screen buttons, created together with the menu below

local dot = Instance.new("Frame")
dot.Name = "LockDot"
dot.AnchorPoint = Vector2.new(0.5, 0.5)
dot.Size = UDim2.fromOffset(10, 10)
dot.BackgroundColor3 = COL_LOCK
dot.BorderSizePixel = 0
dot.Visible = false
dot.Parent = gui
do
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(1, 0)
    c.Parent = dot
end

local hud = Instance.new("TextLabel")
hud.Name = "Hud"
hud.AnchorPoint = Vector2.new(0.5, 0)
hud.Position = UDim2.new(0.5, 0, 0, isMobile and 12 or 52)
hud.Size = UDim2.fromOffset(300, 18)
hud.BackgroundTransparency = 1
hud.Font = Enum.Font.GothamBold
hud.TextSize = isMobile and 14 or 13
hud.TextStrokeTransparency = 0.4
hud.TextColor3 = Color3.new(1, 1, 1)
hud.Visible = false
hud.Parent = gui

local function setHud(str, color)
    if str and cfg.hud then
        hud.Text = str
        hud.TextColor3 = color or Color3.new(1, 1, 1)
        hud.Visible = true
    else
        hud.Visible = false
    end
end

local function doSwitch() -- go to the next target
    local p = lock.plr
    releaseLock(true)
    lock.skip = p
end

local function doToggle() -- aim on/off in Toggle mode
    toggled = not toggled
    if not toggled then releaseLock(true) end
end

connect(UIS.InputBegan, function(input, gpe)
    if gpe then return end
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        aiming = true
    elseif input.KeyCode == TOGGLE_KEY then
        toggleWindow()
    elseif input.KeyCode == PANIC_KEY then
        unload()
    elseif input.KeyCode == AIM_TOGGLE_KEY then
        doToggle()
    elseif input.KeyCode == AIM_SWITCH_KEY then
        doSwitch()
    end
end)

connect(UIS.InputEnded, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        aiming = false
        if cfg.aimMode == "Hold" then releaseLock(true) end
    end
end)

-- while locked: jump to a clearly closer enemy (distance priority), checked 5 times a second
local retargetAt = 0
local scanAt = 0
local function maybeRetarget(cam)
    if not (cfg.retarget and cfg.priority == "Distance") then return end
    local now = os.clock()
    if now < retargetAt then return end
    retargetAt = now + 0.2
    local plr, part, off = scanTargets(cam, nil)
    if plr and plr ~= lock.plr then
        local myRoot = myRootPart()
        local d = myRoot and (part.Position - myRoot.Position).Magnitude or math.huge
        if lock.lostAt or (d < lock.dist * 0.8 and lock.dist - d > 6) then
            lock.plr, lock.part, lock.off = plr, part, off
            local v0 = part.AssemblyLinearVelocity
            lock.vel = v0.Magnitude > 80 and v0.Unit * 80 or v0
            lock.lastPos = nil
            lock.upT = now
            lock.lostAt = nil
        end
    end
end

RunService:BindToRenderStep("CTFToolkitAim", Enum.RenderPriority.Camera.Value + 1, function(dt)
    local cam = Workspace.CurrentCamera
    if not cam then return end

    if cfg.fovOn then cam.FieldOfView = cfg.fovVal end

    local active = aimActive()
    local imitation = cfg.silentOn and cfg.silentMethod == "Imitation"

    -- on-screen buttons (phone)
    if btnAim then
        btnAim.Visible = cfg.touchBtns
        btnNext.Visible = cfg.touchBtns and cfg.aimOn
        if cfg.touchBtns then
            btnAim.BackgroundColor3 = (cfg.aimOn and active) and BTN_ON or BG
            btnAim.TextColor3 = cfg.aimOn and TXT or DIM
        end
    end

    if not (cfg.aimOn or imitation) then
        releaseLock(true)
        dot.Visible = false
        setHud(nil)
        return
    end

    local gunOk = (not cfg.gunOnly) or holdingGun()
    if not (active and gunOk) then
        releaseLock(true)
        dot.Visible = false
        trigSeen = nil
        if active and not gunOk then
            setHud("AIM  equip a gun", Color3.fromRGB(255, 150, 90))
        else
            setHud("AIM  ready", Color3.fromRGB(170, 170, 185))
        end
        return
    end

    if cfg.aimWall then refreshRayFilter() end

    if lock.plr then maybeRetarget(cam) end
    local pos
    if lock.plr then pos = lockedAimPos(cam, dt) end
    if not lock.plr and os.clock() >= lock.cool and os.clock() >= scanAt then
        scanAt = os.clock() + 0.05 -- look for a target 20 times a second
        if acquire(cam) then pos = lockedAimPos(cam, dt) end
    end

    if pos then
        local errDeg = applyAim(cam, pos, dt)
        local sp, on = cam:WorldToViewportPoint(pos)
        dot.Visible = on
        dot.Position = UDim2.fromOffset(sp.X, sp.Y)
        setHud(string.format("AIM  LOCK  %s  %dst  err %.2f", lock.plr.Name, math.floor(lock.dist), errDeg), COL_LOCK)
    else
        dot.Visible = false
        if lock.plr then
            setHud("AIM  target behind cover", Color3.fromRGB(255, 150, 90))
        else
            setHud("AIM  searching", Color3.fromRGB(170, 170, 185))
        end
    end

    -- triggerbot / auto fire: only while aiming with a gun. Shoots with Tool:Activate (no mouse1click needed).
    if cfg.trigger or (cfg.autoFire and imitation) then
        local now = os.clock()
        if onTarget(cam) then
            trigSeen = trigSeen or now
            local delay = (cfg.trigger and cfg.trigDelay or cfg.autoFireDelay) / 1000
            if now - trigSeen >= delay and now >= trigNext then
                local tool = heldTool()
                if tool and tool:GetAttribute("TunnelWeapon") then
                    if (tool:GetAttribute("Ammo") or 1) > 0 and not tool:GetAttribute("Reloading") then
                        trigNext = now + (tool:GetAttribute("ShotInterval") or 0.12) + 0.02
                        pcall(function() tool:Activate() end)
                        task.delay(0.04, function() pcall(function() tool:Deactivate() end) end)
                    end
                elseif m1 then
                    trigNext = now + 0.12
                    pcall(m1)
                end
            end
        else
            trigSeen = nil
        end
    end
end)

----------------------------------------------------------------------
-- background loop
----------------------------------------------------------------------
local acc, scanAcc = 0, 0
connect(RunService.Heartbeat, function(dt)
    acc += dt
    scanAcc += dt
    if scanAcc >= 1 then
        scanAcc = 0
        applyLighting()
        if dirty then
            dirty = false
            saveCfg()
        end
    end
    if acc < 0.1 then return end
    acc = 0
    pcall(updateEsp)
end)

connect(lp.Idled, function()
    if not cfg.afk then return end
    pcall(function()
        local vu = game:GetService("VirtualUser")
        vu:CaptureController()
        vu:ClickButton2(Vector2.new())
    end)
end)

----------------------------------------------------------------------
-- EXTRAS: silent aim, auto fire / reload, knife, grenade, turret, movement, radar, misc
-- Every module runs inside pcall, so a failure in one never breaks the rest of the script.
-- How the game works (read from its own client code):
--   WeaponAction:FireServer(tool, "Fire", aimTarget, muzzleOrigin)
--   The server builds the bullet from muzzleOrigin towards aimTarget (spread seeded by tool attributes),
--   so replacing aimTarget redirects the shot. ReplicatedStorage.ShotPattern.trace is the same trace the
--   game uses, so a shot can be verified before it is sent.
----------------------------------------------------------------------
local X = {
    dead = false, status = {}, notify = function() end,
    cache = { tool = nil, target = nil, t = 0 }, -- silent aim target prepared outside the hook
    dbg = { fires = 0, redirected = 0, computed = 0, reloads = 0, reason = "idle", lastName = "", err = "" },
}
local RepStorage = game:GetService("ReplicatedStorage")

-- latency, velocity tracking, helpers --------------------------------
pcall(function()
    local Stats = game:GetService("Stats")
    local track = {} -- [Player] = { root, pos, vel, t }
    local pingMs, pingAt = 60, 0

    function X.ping()
        local now = os.clock()
        if now - pingAt > 1 then
            pingAt = now
            pcall(function() pingMs = Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
        end
        return pingMs
    end

    connect(RunService.Heartbeat, function()
        if X.dead then return end
        local now = os.clock()
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= lp then
                local ch = plr.Character
                local root = ch and ch:FindFirstChild("HumanoidRootPart")
                local tr = track[plr]
                if root then
                    if tr and tr.root == root and now - tr.t > 1e-3 then
                        local dtt = now - tr.t
                        local fd = (root.Position - tr.pos) / dtt
                        if fd.Magnitude > 120 then fd = fd.Unit * 120 end
                        tr.vel = tr.vel:Lerp(fd, math.clamp(dtt * 10, 0, 1))
                        tr.pos, tr.t = root.Position, now
                    elseif not tr or tr.root ~= root then
                        track[plr] = { root = root, pos = root.Position, vel = Vector3.zero, t = now }
                    end
                else
                    track[plr] = nil
                end
            end
        end
    end)
    connect(Players.PlayerRemoving, function(p) track[p] = nil end)

    function X.velOf(plr)
        local tr = track[plr]
        return tr and tr.vel or Vector3.zero
    end

    -- seconds to aim ahead: our ping + interpolation delay, scaled by the slider
    function X.leadTime()
        if not cfg.silentLead then return 0 end
        return math.clamp((X.ping() / 1000 + 0.08) * (cfg.silentLeadScale / 100), 0, 0.45)
    end

    function X.predict(plr, point, hum, t)
        local v = X.velOf(plr)
        local p = point + Vector3.new(v.X * t, v.Y * t * V_WEIGHT, v.Z * t)
        if hum and hum.FloorMaterial == Enum.Material.Air then
            p += Vector3.new(0, -0.5 * Workspace.Gravity * t * t * V_WEIGHT, 0)
        end
        return p
    end

    -- straight line check that ignores every character
    local vparams = RaycastParams.new()
    vparams.FilterType = Enum.RaycastFilterType.Exclude
    vparams.IgnoreWater = true
    vparams.RespectCanCollide = true
    function X.visible(a, b)
        local ex = {}
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character then ex[#ex + 1] = p.Character end
        end
        local tc = Workspace:FindFirstChild("TeamCharacters")
        if tc then ex[#ex + 1] = tc end
        vparams.FilterDescendantsInstances = ex
        return Workspace:Raycast(a, b - a, vparams) == nil
    end

    -- closest living enemy: returns plr, character, humanoid, root, distance
    function X.pickEnemy(maxDist, needVisible)
        local myRoot = myRootPart()
        if not myRoot then return nil end
        local eye = myRoot.Position + Vector3.new(0, 1.5, 0)
        local best, bestD
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= lp and isEnemy(plr) then
                local ch = plr.Character
                local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                local root = ch and ch:FindFirstChild("HumanoidRootPart")
                if hum and root and hum.Health > 0 and not ch:FindFirstChildWhichIsA("ForceField") then
                    local d = (root.Position - myRoot.Position).Magnitude
                    if d <= maxDist and (not bestD or d < bestD)
                        and (not needVisible or X.visible(eye, root.Position)) then
                        best, bestD = { plr, ch, hum, root, d }, d
                    end
                end
            end
        end
        if best then return table.unpack(best) end
        return nil
    end
end)

-- silent aim -----------------------------------------------------------
pcall(function()
    local okSP, SP = pcall(function() return require(RepStorage:WaitForChild("ShotPattern", 6)) end)
    X.SP = okSP and SP or nil
    X.status.shotPattern = okSP and "loaded" or "missing"

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.IgnoreWater = true
    local okCG = pcall(function() params.CollisionGroup = "TunnelWeaponRay" end)
    X.status.rayGroup = okCG and "TunnelWeaponRay" or "default (group not found)"

    local function partsFor(char)
        local names
        if cfg.silentPart == "Head" then
            names = { "Head" }
        elseif cfg.silentPart == "Body" then
            names = { "UpperTorso", "HumanoidRootPart" }
        else
            names = { "Head", "UpperTorso", "HumanoidRootPart" }
        end
        local out = {}
        for _, n in ipairs(names) do
            local p = char:FindFirstChild(n)
            if p then out[#out + 1] = p end
        end
        return out
    end

    -- moves the aim target so that the game's own spread lands the bullet on `want`
    local function compensate(tool, origin, want)
        local wantDir = want - origin
        local dist = wantDir.Magnitude
        if dist < 1 then return want end
        wantDir = wantDir / dist
        local d = wantDir
        for _ = 1, 5 do
            local dirs = SP.getDirections(tool, d)
            local out = dirs and dirs[1]
            if not out then return want end
            d = (d + (wantDir - out)).Unit
        end
        -- never make it worse: for near-vertical shots the spread basis is unstable
        local plain = SP.getDirections(tool, wantDir)[1]
        local fixed = SP.getDirections(tool, d)[1]
        if plain and fixed and fixed:Dot(wantDir) < plain:Dot(wantDir) then return want end
        return origin + d * dist
    end

    -- the game's own bullet trace: does this shot reach the enemy?
    local function verify(tool, head, origin, target, char)
        if not cfg.silentCheck then return true end
        local ok, _, results = pcall(SP.trace, tool, head, origin, target, params)
        if not ok then
            X.dbg.err = "trace: " .. tostring(_)
            return false
        end
        if type(results) ~= "table" then return false end
        for _, r in ipairs(results) do
            local inst = r and r.Instance
            local m = inst and inst:FindFirstAncestorOfClass("Model")
            if m == char then return true end
        end
        return false
    end

    -- cheap straight-line check (ignores every character), run before the game's own bullet trace
    local function wallClear(origin, pt)
        if not cfg.silentWall then return true end
        return Workspace:Raycast(origin, pt - origin, params) == nil
    end

    -- returns target, candidate  or  nil, reason
    function X.chooseTarget(tool, origin, head)
        local char = lp.Character
        if not SP then return nil, "ShotPattern module not loaded" end
        if not (char and head) then return nil, "no character" end
        local range = tool:GetAttribute("Range") or 400
        params.FilterDescendantsInstances = SP.projectileExclusions(char)
        local cam = Workspace.CurrentCamera

        local list = {}
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= lp and isEnemy(plr) then
                local ch = plr.Character
                local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                local root = ch and ch:FindFirstChild("HumanoidRootPart")
                if hum and root and hum.Health > 0 and not ch:FindFirstChildWhichIsA("ForceField") then
                    local d = (root.Position - origin).Magnitude
                    if d <= range then
                        local ang = cam and angleTo(cam, root.Position) or 0
                        if cfg.silent360 or ang <= cfg.silentAngle then
                            local score = d
                            if cfg.silentPriority == "Crosshair" then
                                score = ang
                            elseif cfg.silentPriority == "Health" then
                                score = hum.Health
                            end
                            list[#list + 1] = { plr = plr, ch = ch, hum = hum, score = score }
                        end
                    end
                end
            end
        end
        if #list == 0 then return nil, "no enemy in range" end
        table.sort(list, function(a, b) return a.score < b.score end)

        local lead = X.leadTime()
        local blocked = false
        for i = 1, math.min(#list, 6) do
            local c = list[i]
            for _, part in ipairs(partsFor(c.ch)) do
                for oi = 1, (cfg.multiPoint and #OFFS or 1) do
                    local pt = X.predict(c.plr, partPoint(part, OFFS[oi]), c.hum, lead)
                    if (pt - origin).Magnitude <= range then
                        if wallClear(origin, pt) then
                            local target = cfg.silentSpread and compensate(tool, origin, pt) or pt
                            if verify(tool, head, origin, target, c.ch) then
                                return target, c
                            end
                        else
                            blocked = true
                        end
                    end
                end
            end
        end
        return nil, blocked and "enemy found but the shot is blocked (cover)" or "enemy found but no clear hit point"
    end

    -- Heavy version, only used by the hook when the cache is stale AND setnamecallmethod exists.
    function X.handleFire(args)
        if not cfg.silentOn or args[2] ~= "Fire" then return end
        local tool, origin = args[1], args[4]
        if typeof(tool) ~= "Instance" or typeof(origin) ~= "Vector3" then return end
        local char = lp.Character
        local target = X.chooseTarget(tool, origin, char and char:FindFirstChild("Head"))
        if target then
            args[3] = target
            X.dbg.redirected += 1
        end
    end

    -- the gun in hand, if it is a normal gun (guns carry the game's TunnelWeapon attribute)
    function X.heldGun()
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local tool = char and char:FindFirstChildOfClass("Tool")
        if not (hum and hum.Health > 0 and tool) then return nil end
        if not tool:GetAttribute("TunnelWeapon") then return nil end
        if tool:GetAttribute("KnifeWeapon") or tool:GetAttribute("GrenadeKind")
            or tool:GetAttribute("MortarWeapon") then return nil end
        return tool, char, hum
    end

    -- Prepares the silent target 15 times a second. The __namecall hook only reads this cache,
    -- because Roblox method calls inside the hook would corrupt the original FireServer call.
    local acc = 0
    local function refresh()
        local cache, dbg = X.cache, X.dbg
        if not cfg.silentOn then
            cache.target = nil
            dbg.reason = "off"
            return
        end
        if cfg.silentMethod ~= "Hook" then
            cache.target = nil
            dbg.reason = "imitation (camera)"
            return
        end
        local tool, char, hum = X.heldGun()
        if not tool then
            cache.target = nil
            dbg.reason = "no gun in hand"
            return
        end
        if tool:GetAttribute("RocketWeapon") then
            cache.target = nil
            dbg.reason = "rocket launchers are not supported"
            return
        end
        local ok, origin = pcall(SP.getOrigin, tool, char:FindFirstChild("HumanoidRootPart"), hum)
        if not (ok and typeof(origin) == "Vector3") then
            cache.target = nil
            dbg.reason = "no muzzle origin"
            return
        end
        local ok2, target, info = pcall(X.chooseTarget, tool, origin, char:FindFirstChild("Head"))
        dbg.computed += 1
        if not ok2 then
            cache.target = nil
            dbg.err = tostring(target)
            dbg.reason = "error: " .. tostring(target)
            return
        end
        if target then
            cache.tool, cache.target, cache.t = tool, target, os.clock()
            dbg.reason = "ready"
            dbg.lastName = info.plr.Name
            dbg.lastDist = math.floor((target - origin).Magnitude)
        else
            cache.target = nil
            dbg.reason = tostring(info)
        end
    end
    if SP then
        connect(RunService.Heartbeat, function(dt)
            if X.dead then return end
            acc += dt
            if acc < 0.066 then return end
            acc = 0
            refresh()
        end)
    end

    -- a reset gives a new character and new tools: drop everything prepared for the old ones
    connect(lp.CharacterAdded, function()
        X.cache.target, X.cache.tool = nil, nil
        X.dbg.reason = "respawned"
        releaseLock(true)
    end)

    -- one-shot check used by the self-test button
    function X.selfTest()
        local out = {}
        out[#out + 1] = "hook: " .. tostring(X.status.hook) .. " / " .. tostring(X.status.hookMode)
        out[#out + 1] = "ShotPattern: " .. tostring(X.status.shotPattern) .. ", ray group: " .. tostring(X.status.rayGroup)
        local tool = X.heldGun()
        if not tool then
            out[#out + 1] = "take a gun in your hands first"
            return out
        end
        out[#out + 1] = string.format("%s  ammo %s/%s", tool.Name, tostring(tool:GetAttribute("Ammo")), tostring(tool:GetAttribute("Capacity")))
        local was, wasM = cfg.silentOn, cfg.silentMethod
        cfg.silentOn, cfg.silentMethod = true, "Hook"
        pcall(refresh)
        cfg.silentOn, cfg.silentMethod = was, wasM
        out[#out + 1] = "silent aim: " .. tostring(X.dbg.reason) .. (X.dbg.reason == "ready" and ("  -> " .. tostring(X.dbg.lastName)) or "")
        return out
    end

    -- small status line under the aim status
    pcall(function()
        local lbl = Instance.new("TextLabel")
        lbl.Name = "SilentHud"
        lbl.AnchorPoint = Vector2.new(0.5, 0)
        lbl.Position = UDim2.new(0.5, 0, 0, (isMobile and 12 or 52) + 20)
        lbl.Size = UDim2.fromOffset(340, 18)
        lbl.BackgroundTransparency = 1
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = isMobile and 13 or 12
        lbl.TextStrokeTransparency = 0.4
        lbl.Visible = false
        lbl.Parent = gui
        local a2 = 0
        connect(RunService.Heartbeat, function(dt)
            if X.dead then return end
            a2 += dt
            if a2 < 0.2 then return end
            a2 = 0
            if not (cfg.silentOn and cfg.hud) then lbl.Visible = false return end
            local d = X.dbg
            lbl.Visible = true
            if cfg.silentMethod == "Imitation" then
                lbl.Text = "SILENT  imitation  " .. (lock.plr and lock.plr.Name or "searching")
                lbl.TextColor3 = lock.plr and Color3.fromRGB(110, 235, 140) or Color3.fromRGB(170, 170, 185)
                return
            end
            if d.reason == "ready" then
                lbl.Text = string.format("SILENT  ready  %s  %dst   sent %d/%d", d.lastName, d.lastDist or 0, d.redirected, d.fires)
                lbl.TextColor3 = Color3.fromRGB(110, 235, 140)
            else
                lbl.Text = "SILENT  " .. tostring(d.reason) .. "   sent " .. d.redirected .. "/" .. d.fires
                lbl.TextColor3 = Color3.fromRGB(255, 170, 100)
            end
        end)
    end)
end)

-- auto fire and auto reload ----------------------------------------------
pcall(function()
    local WeaponAction = RepStorage:FindFirstChild("WeaponAction")
    local nextFire, nextReload, accum, quietSince = 0, 0, 0, os.clock()
    connect(RunService.Heartbeat, function(dt)
        if X.dead then return end
        accum += dt
        if accum < 0.05 then return end
        accum = 0
        if not (cfg.autoFire or cfg.autoReload) then return end
        local tool = X.heldGun and X.heldGun()
        if not tool then return end

        local now = os.clock()
        local ammo = tool:GetAttribute("Ammo") or 0
        local cap = tool:GetAttribute("Capacity") or ammo
        local reloading = tool:GetAttribute("Reloading")

        -- reload: when empty, or (smart) when low and nobody is around
        if cfg.autoReload and WeaponAction and not reloading and now >= nextReload then
            local need = ammo <= 0
            if not need and cfg.smartReload and ammo < cap * 0.6 then
                if X.pickEnemy(110, false) then
                    quietSince = now
                elseif now - quietSince > 1.5 then
                    need = true
                end
            end
            if need then
                nextReload = now + 1.3
                X.dbg.reloads += 1
                pcall(function() WeaponAction:FireServer(tool, "Reload") end)
                return
            end
        end

        -- auto fire: only when the silent target is verified (see the cache loop above)
        if cfg.autoFire and cfg.silentOn and cfg.silentMethod == "Hook" and ammo > 0 and not reloading and now >= nextFire
            and not tool:GetAttribute("RocketWeapon") then
            local cache = X.cache
            if cache.target and cache.tool == tool and now - cache.t < 0.2 then
                nextFire = now + (tool:GetAttribute("ShotInterval") or 0.2) + cfg.autoFireDelay / 1000 + 0.02
                pcall(function() tool:Activate() end)
                task.delay(0.04, function() pcall(function() tool:Deactivate() end) end)
            end
        end
    end)
end)

-- knife: throw aim and aura -----------------------------------------------
pcall(function()
    local KnifeSlash = RepStorage:FindFirstChild("KnifeSlash")
    local lastBegin, sentVictim = nil, {}

    function X.handleKnifeSlash(args)
        -- (tool, id) = slash begins; (tool, id, victim, backstab) = hit report
        if type(args[2]) == "number" then
            if args.n == 2 then
                lastBegin = { tool = args[1], id = args[2], t = os.clock() }
            else
                sentVictim[args[2]] = true
            end
        end
    end

    function X.handleKnifeThrow(args)
        if not cfg.knifeThrow or args[2] ~= "release" then return end
        if typeof(args[4]) ~= "Vector3" then return end
        local plr, _, hum, root = X.pickEnemy(140, true)
        if not plr then return end
        args[4] = X.predict(plr, root.Position + Vector3.new(0, 0.5, 0), hum, X.leadTime())
    end

    local acc, nextSlash = 0, 0
    connect(RunService.Heartbeat, function(dt)
        if X.dead or not cfg.knifeAura then return end
        acc += dt
        if acc < 0.08 then return end
        acc = 0
        local char = lp.Character
        local tool = char and char:FindFirstChildOfClass("Tool")
        if not (tool and tool:GetAttribute("KnifeWeapon")) then return end
        local now = os.clock()
        if now < nextSlash then return end
        local plr, ch, _, eroot = X.pickEnemy(cfg.knifeReach, true)
        if not plr then return end

        nextSlash = now + 0.65
        pcall(function() tool:Activate() end)
        task.delay(0.03, function() pcall(function() tool:Deactivate() end) end)
        task.delay(0.15, function()
            -- the game only reports a victim it finds in front of us; report ours if it did not
            local li = lastBegin
            if not (li and li.tool == tool and li.t >= now - 0.02 and not sentVictim[li.id]) then return end
            sentVictim[li.id] = true
            local myRoot = myRootPart()
            if not (myRoot and eroot.Parent and KnifeSlash) then return end
            local back = false
            local vf = eroot.CFrame.LookVector * Vector3.new(1, 0, 1)
            local to = (myRoot.Position - eroot.Position) * Vector3.new(1, 0, 1)
            if vf.Magnitude > 0.01 and to.Magnitude > 0.01 then
                back = vf.Unit:Dot(to.Unit) <= -0.5
            end
            pcall(function() KnifeSlash:FireServer(tool, li.id, ch, back) end)
        end)
    end)
end)

-- grenade aim -------------------------------------------------------------
pcall(function()
    -- the game launches a grenade with velocity = dir * 83 + (0, 28, 0) under workspace gravity
    function X.solveGrenade(startPos, targetPos)
        local delta = targetPos - startPos
        local hv = Vector3.new(delta.X, 0, delta.Z)
        local D = hv.Magnitude
        if D < 6 then return nil end
        local hdir = hv / D
        local G = Workspace.Gravity
        local function err(phi)
            local c, s = math.cos(phi), math.sin(phi)
            local vh = 83 * c
            if vh < 1 then return nil end
            local t = D / vh
            return (83 * s + 28) * t - 0.5 * G * t * t - delta.Y, t
        end
        local prev, prevPhi
        for deg = -75, 75 do
            local phi = math.rad(deg)
            local e = err(phi)
            if e then
                if prev and ((prev <= 0 and e >= 0) or (prev >= 0 and e <= 0)) then
                    local lo, hi = prevPhi, phi
                    local elo = err(lo)
                    for _ = 1, 24 do
                        local mid = (lo + hi) / 2
                        local em = err(mid)
                        if elo and em and ((elo <= 0) == (em <= 0)) then lo, elo = mid, em else hi = mid end
                    end
                    local best = (lo + hi) / 2
                    local c, s = math.cos(best), math.sin(best)
                    return (hdir * c + Vector3.new(0, s, 0)).Unit, D / (83 * c)
                end
                prev, prevPhi = e, phi
            end
        end
        -- out of reach: throw as far as possible towards the target (about 38 degrees)
        if D <= 100 then
            local c, s = math.cos(math.rad(38)), math.sin(math.rad(38))
            return (hdir * c + Vector3.new(0, s, 0)).Unit, D / (83 * c)
        end
        return nil
    end

    function X.handleGrenade(args)
        if not cfg.nadeAim then return end
        local tool, dir = args[1], args[2]
        if typeof(tool) ~= "Instance" or typeof(dir) ~= "Vector3" then return end
        local plr, _, hum, root = X.pickEnemy(130, false)
        local myRoot = myRootPart()
        if not (plr and myRoot) then return end
        local start = myRoot.Position + Vector3.new(0, 1.2, 0)
        local feet = root.Position - Vector3.new(0, 1.5, 0)
        local best, flight = nil, 0
        for _ = 1, 3 do -- re-aim at where the enemy will be when the grenade arrives
            local aimAt = X.predict(plr, feet, hum, flight + X.leadTime())
            local d, t = X.solveGrenade(start, aimAt)
            if not d then break end
            best, flight = d, t
        end
        if best then args[2] = best end
    end
end)

-- mounted turret aim ---------------------------------------------------------
pcall(function()
    function X.handleTurret(args)
        if not cfg.turretAim or typeof(args[4]) ~= "Vector3" then return end
        local char = lp.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local seat = hum and hum.SeatPart
        local gun = seat and seat.Parent and seat.Parent:FindFirstChild("MountedMachineGun")
        if not gun then return end
        local plr, _, ehum, root = X.pickEnemy(650, true)
        if not plr then return end
        local tgt = X.predict(plr, root.Position + Vector3.new(0, 1.2, 0), ehum, X.leadTime())
        local v = tgt - gun:GetPivot().Position
        if v.Magnitude < 1 then return end
        args[1] = v.Unit
        args[4] = tgt
    end
end)

-- the __namecall hook for the old (Hook) method and the knife / grenade / turret aim ----------------
-- Installed lazily: only when something really needs it, so the Imitation method never touches it.
-- Rule: inside the hook there are NO Roblox method calls for the weapon remote. Method calls change
-- the "current namecall method", and the original FireServer would then be dispatched wrongly.
pcall(function()
    local remotes = {} -- [RemoteEvent] = { fn, light }
    local function reg(name, handler, light)
        local r = RepStorage:FindFirstChild(name)
        if r and handler then remotes[r] = { fn = handler, light = light } end
    end
    local weaponRemote = RepStorage:FindFirstChild("WeaponAction")
    reg("WeaponAction", X.handleFire, false)
    reg("KnifeSlash", X.handleKnifeSlash, true)   -- light: plain table work only
    reg("KnifeThrow", X.handleKnifeThrow, false)
    reg("ThrowGrenade", X.handleGrenade, false)
    reg("TurretInput", X.handleTurret, false)

    local function needHook()
        return (cfg.silentOn and cfg.silentMethod == "Hook")
            or cfg.knifeAura or cfg.knifeThrow or cfg.nadeAim or cfg.turretAim or cfg.noSpread
    end

    function X.installHook()
        if X.hookInstalled then return true end
        if typeof(hookmetamethod) ~= "function" or typeof(getnamecallmethod) ~= "function" then
            X.status.hook = "unsupported by this executor"
            return false
        end
        local canSet = typeof(setnamecallmethod) == "function"
        local wrap = (typeof(newcclosure) == "function") and newcclosure or function(f) return f end
        local cache, dbg = X.cache, X.dbg
        local old
        old = hookmetamethod(game, "__namecall", wrap(function(self, ...)
            local method = getnamecallmethod()
            if method == "FireServer" and not X.dead then
                local entry = remotes[self]
                if entry then
                    local args = table.pack(...)
                    if self == weaponRemote then
                        if args[2] == "Fire" then
                            dbg.fires += 1
                            if cfg.silentOn and cfg.silentMethod == "Hook" and cache.target and cache.tool == args[1]
                                and os.clock() - cache.t < 0.2
                                and (cfg.silentHit >= 100 or math.random() * 100 <= cfg.silentHit) then
                                args[3] = cache.target
                                dbg.redirected += 1
                            elseif cfg.noSpread and X.handleNoSpread then
                                pcall(X.handleNoSpread, args)
                            end
                        end
                    elseif entry.light then
                        entry.fn(args)
                    elseif canSet then
                        pcall(entry.fn, args)
                        setnamecallmethod("FireServer")
                    end
                    return old(self, table.unpack(args, 1, args.n))
                end
            end
            return old(self, ...)
        end))
        X.hookInstalled = true
        X.status.hook = "active"
        X.status.hookMode = canSet and "full" or "weapon only (no setnamecallmethod: knife, grenade, turret off)"
        return true
    end

    X.status.hook = "not installed (the Imitation method needs no hook)"
    X.status.hookMode = "-"
    local acc = 0
    connect(RunService.Heartbeat, function(dt)
        if X.dead or X.hookInstalled then return end
        acc += dt
        if acc < 0.5 then return end
        acc = 0
        if needHook() then pcall(X.installHook) end
    end)
end)

-- battlefield: flag ESP + flag alerts (reads the game's own CaptureFlags attributes) ------------
pcall(function()
    local cf = Workspace:WaitForChild("CaptureFlags", 10)
    local ped = Workspace:WaitForChild("FlagPedestals", 10)
    if not cf then return end
    local labels = {}

    local function setFlagLabel(key, adornee, text, color)
        local l = labels[key]
        if l and l.bb.Adornee ~= adornee then l.bb:Destroy() labels[key] = nil l = nil end
        if not l then
            local bb = Instance.new("BillboardGui")
            bb.Adornee = adornee
            bb.AlwaysOnTop = true
            bb.Size = UDim2.fromOffset(170, 20)
            bb.StudsOffset = Vector3.new(0, 3, 0)
            bb.Parent = holder
            local tl = Instance.new("TextLabel")
            tl.Size = UDim2.fromScale(1, 1)
            tl.BackgroundTransparency = 1
            tl.Font = Enum.Font.GothamBold
            tl.TextSize = 12
            tl.TextStrokeTransparency = 0.3
            tl.Parent = bb
            l = { bb = bb, tl = tl }
            labels[key] = l
        end
        l.tl.Text = text
        l.tl.TextColor3 = color
    end

    local acc = 0
    connect(RunService.Heartbeat, function(dt)
        if X.dead then return end
        acc += dt
        if acc < 0.2 then return end
        acc = 0
        local seen = {}
        if cfg.flagEsp then
            local myRoot = myRootPart()
            for _, t in ipairs({ "Red", "Blue" }) do
                local m = cf:FindFirstChild(t)
                local pole = m and m:FindFirstChild("Pole")
                if pole then
                    seen["flag" .. t] = true
                    local status = m:GetAttribute("Status")
                    local extra = status and (" [" .. tostring(status) .. "]") or ""
                    local d = myRoot and math.floor((pole.Position - myRoot.Position).Magnitude) or 0
                    setFlagLabel("flag" .. t, pole, t .. " flag" .. extra .. "  " .. d .. "st", TEAM_COLORS[t])
                end
                local base = ped and ped:FindFirstChild(t)
                if base and base:IsA("BasePart") then
                    seen["base" .. t] = true
                    local d = myRoot and math.floor((base.Position - myRoot.Position).Magnitude) or 0
                    setFlagLabel("base" .. t, base, t .. " base  " .. d .. "st", TEAM_COLORS[t])
                end
            end
        end
        for k, l in pairs(labels) do
            if not seen[k] then l.bb:Destroy() labels[k] = nil end
        end
    end)

    -- flag alerts: the flag models carry a "Status" attribute (see CaptureFlagDisplay); report every change
    for _, t in ipairs({ "Red", "Blue" }) do
        local m = cf:FindFirstChild(t)
        if m then
            local last = m:GetAttribute("Status")
            m:GetAttributeChangedSignal("Status"):Connect(function()
                if not cfg.flagAlerts then return end
                local now = m:GetAttribute("Status")
                if now == last then return end
                last = now
                if now == nil or now == "Home" then
                    notify("ok", t .. " flag", "returned / captured")
                elseif now == "Dropped" then
                    notify("warn", t .. " flag", "dropped")
                else
                    notify("info", t .. " flag", tostring(now))
                end
            end)
        end
    end
end)

-- grenade warnings: flashes when a thrown grenade or smoke lands near you (heuristic: matched by name,
-- since the exact runtime class of a thrown grenade was not available to read) ------------------------
pcall(function()
    local tracked = {}
    local function looksLikeThrow(inst)
        if not (inst:IsA("BasePart") or inst:IsA("Model")) then return false end
        local n = inst.Name:lower()
        return n:find("grenade") or n:find("frag") or n:find("smoke") or inst:GetAttribute("GrenadeKind") ~= nil
    end
    local function trackPos(inst)
        if inst:IsA("BasePart") then return inst end
        if inst:IsA("Model") then return inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart", true) end
        return nil
    end

    connect(Workspace.DescendantAdded, function(inst)
        if not cfg.nadeWarn then return end
        if not looksLikeThrow(inst) then return end
        if inst:IsDescendantOf(Workspace:FindFirstChild("GrenadeAimPreview") or Instance.new("Folder")) then return end
        task.defer(function()
            local part = trackPos(inst)
            if part and not tracked[inst] then
                tracked[inst] = true
                notify("warn", "Grenade", inst.Name .. " thrown", 1.6)
            end
        end)
    end)

    local warned = {}
    local acc = 0
    connect(RunService.Heartbeat, function(dt)
        if X.dead or not cfg.nadeWarn then return end
        acc += dt
        if acc < 0.15 then return end
        acc = 0
        local myRoot = myRootPart()
        if not myRoot then return end
        for inst in pairs(tracked) do
            if not inst.Parent then
                tracked[inst] = nil
                warned[inst] = nil
            else
                local part = trackPos(inst)
                if part then
                    local d = (part.Position - myRoot.Position).Magnitude
                    if d <= cfg.nadeWarnRange and not warned[inst] then
                        warned[inst] = true
                        notify("err", "Grenade close!", math.floor(d) .. " studs away", 1.6)
                    elseif d > cfg.nadeWarnRange * 1.3 then
                        warned[inst] = nil
                    end
                end
            end
        end
    end)
end)

-- weapons: no spread (manual shots), full auto, scope zoom ------------------------------------------
pcall(function()
    local manualParams = RaycastParams.new()
    manualParams.FilterType = Enum.RaycastFilterType.Exclude
    manualParams.IgnoreWater = true

    -- our own best guess at where the player is aiming: a ray from the camera through the screen centre
    local function manualAimPoint(range)
        local cam = Workspace.CurrentCamera
        if not cam then return nil end
        local char = lp.Character
        manualParams.FilterDescendantsInstances = char and { char } or {}
        local origin = cam.CFrame.Position
        local dir = cam.CFrame.LookVector * range
        local hit = Workspace:Raycast(origin, dir, manualParams)
        return hit and hit.Position or (origin + dir)
    end

    function X.handleNoSpread(args)
        if not cfg.noSpread then return end
        if args[2] ~= "Fire" or not X.SP then return end
        local tool, origin = args[1], args[4]
        if typeof(tool) ~= "Instance" or typeof(origin) ~= "Vector3" then return end
        local range = tool:GetAttribute("Range") or 400
        local want = manualAimPoint(range)
        if not want then return end
        local dir = want - origin
        local dist = dir.Magnitude
        if dist < 1 then return end
        dir = dir.Unit
        local d = dir
        local ok = pcall(function()
            for _ = 1, 5 do
                local out = X.SP.getDirections(tool, d)[1]
                if not out then return end
                d = (d + (dir - out)).Unit
            end
        end)
        if ok then args[3] = origin + d * dist end
    end

    -- full auto: holds a semi-auto trigger down for you
    local holding = false
    connect(UIS.InputBegan, function(input, gpe)
        if not gpe and input.UserInputType == Enum.UserInputType.MouseButton1 then holding = true end
    end)
    connect(UIS.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then holding = false end
    end)
    local nextShot = 0
    connect(RunService.Heartbeat, function()
        if X.dead or not cfg.fullAuto or not holding then return end
        local tool = heldTool()
        if not (tool and tool:GetAttribute("TunnelWeapon")) then return end
        if tool:GetAttribute("KnifeWeapon") or tool:GetAttribute("GrenadeKind") then return end
        local now = os.clock()
        if now < nextShot then return end
        if (tool:GetAttribute("Ammo") or 1) <= 0 or tool:GetAttribute("Reloading") then return end
        nextShot = now + (tool:GetAttribute("ShotInterval") or 0.15) + 0.01
        pcall(function() tool:Activate() end)
        task.delay(0.03, function() pcall(function() tool:Deactivate() end) end)
    end)

    -- scope zoom: our own FOV while the game's Scope overlay is showing
    local savedFov
    connect(RunService.Heartbeat, function()
        if X.dead then return end
        local cam = Workspace.CurrentCamera
        if not cam then return end
        local pg = lp:FindFirstChild("PlayerGui")
        local scoped = pg and pg:FindFirstChild("Scope") and pg.Scope:IsA("ScreenGui") and pg.Scope.Enabled
        if cfg.scopeZoom and scoped then
            if not savedFov then savedFov = cam.FieldOfView end
            if math.abs(cam.FieldOfView - cfg.zoomFov) > 0.1 then cam.FieldOfView = cfg.zoomFov end
        elseif savedFov then
            if not cfg.fovOn then cam.FieldOfView = savedFov end
            savedFov = nil
        end
    end)
end)

-- hit effects: a hit/kill marker, timed off your own shots and the enemy's health (no hit-confirm
-- remote was available to read, so this is a guess, not a certainty) --------------------------------
pcall(function()
    local watch = {} -- [Humanoid] = { health, t }
    local lastFire = 0
    local SoundId = "rbxassetid://9125975798" -- placeholder: replace if it stays silent

    local function ding(pitch)
        pcall(function()
            local s = Instance.new("Sound")
            s.SoundId = SoundId
            s.Volume = 0.6
            s.PlaybackSpeed = pitch or 1
            s.Parent = Workspace.CurrentCamera or Workspace
            s:Play()
            game:GetService("Debris"):AddItem(s, 2)
        end)
    end

    local marker = Instance.new("TextLabel")
    marker.AnchorPoint = Vector2.new(0.5, 0.5)
    marker.Position = UDim2.fromScale(0.5, 0.5)
    marker.Size = UDim2.fromOffset(60, 60)
    marker.BackgroundTransparency = 1
    marker.Text = "+"
    marker.Font = Enum.Font.GothamBold
    marker.TextSize = 34
    marker.TextColor3 = Color3.fromRGB(255, 80, 80)
    marker.TextTransparency = 1
    marker.Visible = false
    marker.Parent = gui

    local function flash(color, text)
        marker.TextColor3 = color
        marker.Text = text
        marker.Visible = true
        marker.TextTransparency = 0
        task.spawn(function()
            for i = 1, 10 do
                marker.TextTransparency = i / 10
                task.wait(0.03)
            end
            marker.Visible = false
        end)
    end

    connect(RunService.Heartbeat, function()
        if X.dead or not (cfg.hitFx or cfg.hitSound) then return end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= lp and isEnemy(plr) then
                local ch = plr.Character
                local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                if hum then
                    local w = watch[hum]
                    if not w then
                        watch[hum] = { health = hum.Health }
                    elseif hum.Health < w.health - 0.5 and os.clock() - lastFire < 0.35 then
                        if hum.Health <= 0 then
                            if cfg.hitFx then flash(Color3.fromRGB(255, 210, 60), "K") end
                            if cfg.hitSound then ding(1.3) end
                        else
                            if cfg.hitFx then flash(Color3.fromRGB(255, 80, 80), "+") end
                            if cfg.hitSound then ding(1) end
                        end
                        w.health = hum.Health
                    else
                        w.health = hum.Health
                    end
                end
            end
        end
    end)

    connect(UIS.InputBegan, function(input, gpe)
        if not gpe and input.UserInputType == Enum.UserInputType.MouseButton1 then lastFire = os.clock() end
    end)
end)

-- movement ---------------------------------------------------------------------
pcall(function()
    local state = {} -- [Humanoid] = { trueWS, setWS, trueJ, setJ, jprop, conns }

    local function jumpProp(hum)
        return hum.UseJumpPower and "JumpPower" or "JumpHeight"
    end

    local function applySpeed(st, hum)
        if cfg.speedOn and not hum.Sit and st.trueWS and st.trueWS > 0 then
            st.setWS = st.trueWS * (1 + cfg.speedPct / 100)
            if math.abs(hum.WalkSpeed - st.setWS) > 0.02 then hum.WalkSpeed = st.setWS end
        elseif st.setWS and st.trueWS then
            st.setWS = nil
            if math.abs(hum.WalkSpeed - st.trueWS) > 0.02 then hum.WalkSpeed = st.trueWS end
        end
    end

    local function applyJump(st, hum)
        local jprop = st.jprop
        if cfg.jumpOn and st.trueJ and st.trueJ > 0 then
            st.setJ = st.trueJ * (1 + cfg.jumpPct / 100)
            if math.abs(hum[jprop] - st.setJ) > 0.02 then hum[jprop] = st.setJ end
        elseif st.setJ and st.trueJ then
            st.setJ = nil
            if math.abs(hum[jprop] - st.trueJ) > 0.02 then hum[jprop] = st.trueJ end
        end
    end

    -- reacts to the game's own changes instead of racing them once a frame: whichever script runs
    -- last in a frame used to win, so a boost could be silently overwritten
    local function onWalkSpeedChanged(st, hum)
        if st.setWS and math.abs(hum.WalkSpeed - st.setWS) < 0.02 then return end -- our own write
        st.trueWS = hum.WalkSpeed
        applySpeed(st, hum)
    end
    local function onJumpChanged(st, hum)
        local jprop = st.jprop
        if st.setJ and math.abs(hum[jprop] - st.setJ) < 0.02 then return end
        st.trueJ = hum[jprop]
        applyJump(st, hum)
    end

    local function hook(hum)
        if state[hum] then return end
        local jprop = jumpProp(hum)
        local st = { trueWS = hum.WalkSpeed, trueJ = hum[jprop], jprop = jprop, conns = {} }
        state[hum] = st
        st.conns[#st.conns + 1] = hum:GetPropertyChangedSignal("WalkSpeed"):Connect(function() onWalkSpeedChanged(st, hum) end)
        st.conns[#st.conns + 1] = hum:GetPropertyChangedSignal(jprop):Connect(function() onJumpChanged(st, hum) end)
        st.conns[#st.conns + 1] = hum.Died:Connect(function()
            for _, c in ipairs(st.conns) do pcall(function() c:Disconnect() end) end
            state[hum] = nil
        end)
        applySpeed(st, hum)
        applyJump(st, hum)
    end

    local function onChar(char)
        local hum = char:WaitForChild("Humanoid", 5)
        if hum then hook(hum) end
    end
    connect(lp.CharacterAdded, onChar)
    if lp.Character then onChar(lp.Character) end

    -- when a toggle or slider changes, reapply immediately instead of waiting for the next game update
    connect(RunService.Heartbeat, function()
        if X.dead then return end
        local hum = lp.Character and lp.Character:FindFirstChildOfClass("Humanoid")
        local st = hum and state[hum]
        if st then
            applySpeed(st, hum)
            applyJump(st, hum)
            -- bunny hop: keep jumping while moving and holding jump
            if cfg.bhop and hum.Health > 0 and hum.MoveDirection.Magnitude > 0.1
                and hum.FloorMaterial ~= Enum.Material.Air and not hum:GetAttribute("Crawling") then
                if isMobile or UIS:IsKeyDown(Enum.KeyCode.Space) then hum.Jump = true end
            end
        end
    end)

    function X.restoreMovement()
        for hum, st in pairs(state) do
            if hum.Parent then
                if st.setWS and st.trueWS then hum.WalkSpeed = st.trueWS end
                if st.setJ and st.trueJ then hum[st.jprop] = st.trueJ end
            end
        end
    end
end)

-- radar ----------------------------------------------------------------------------
pcall(function()
    local size = isMobile and 124 or 144
    local radar = Instance.new("Frame")
    radar.Name = "Radar"
    radar.AnchorPoint = Vector2.new(1, 0)
    radar.Position = UDim2.new(1, -12, 0, isMobile and 210 or 200)
    radar.Size = UDim2.fromOffset(size, size)
    radar.BackgroundColor3 = Color3.fromRGB(14, 15, 19)
    radar.BackgroundTransparency = 0.2
    radar.BorderSizePixel = 0
    radar.Visible = false
    radar.Parent = gui
    do
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(1, 0)
        c.Parent = radar
        local s = Instance.new("UIStroke")
        s.Color = Color3.new(1, 1, 1)
        s.Transparency = 0.7
        s.Thickness = 1.5
        s.Parent = radar
        local me = Instance.new("Frame")
        me.AnchorPoint = Vector2.new(0.5, 0.5)
        me.Position = UDim2.fromScale(0.5, 0.5)
        me.Size = UDim2.fromOffset(7, 7)
        me.BackgroundColor3 = Color3.new(1, 1, 1)
        me.BorderSizePixel = 0
        me.Parent = radar
        local mc = Instance.new("UICorner")
        mc.CornerRadius = UDim.new(1, 0)
        mc.Parent = me
        local ring = Instance.new("Frame")
        ring.AnchorPoint = Vector2.new(0.5, 0.5)
        ring.Position = UDim2.fromScale(0.5, 0.5)
        ring.Size = UDim2.fromScale(0.5, 0.5)
        ring.BackgroundTransparency = 1
        ring.Parent = radar
        local rc = Instance.new("UICorner")
        rc.CornerRadius = UDim.new(1, 0)
        rc.Parent = ring
        local rs = Instance.new("UIStroke")
        rs.Color = Color3.new(1, 1, 1)
        rs.Transparency = 0.88
        rs.Parent = ring
    end

    local dots = {}
    local function getDot(i)
        local d = dots[i]
        if not d then
            d = Instance.new("Frame")
            d.AnchorPoint = Vector2.new(0.5, 0.5)
            d.Size = UDim2.fromOffset(7, 7)
            d.BorderSizePixel = 0
            local c = Instance.new("UICorner")
            c.CornerRadius = UDim.new(1, 0)
            c.Parent = d
            d.Parent = radar
            dots[i] = d
        end
        return d
    end

    -- maps a world offset to radar pixels; the top of the radar is where the camera looks
    function X.radarMap(rel, look, range, half)
        local fwd = Vector3.new(look.X, 0, look.Z)
        if fwd.Magnitude < 1e-3 then return nil end
        fwd = fwd.Unit
        local right = fwd:Cross(Vector3.yAxis)
        local x, y = rel:Dot(right), rel:Dot(fwd)
        local v = Vector2.new(x, -y) / range * half
        local clipped = false
        if v.Magnitude > half then
            v = v.Unit * half
            clipped = true
        end
        return v, clipped
    end

    local acc = 0
    connect(RunService.Heartbeat, function(dt)
        if X.dead then return end
        radar.Visible = cfg.radar
        if not cfg.radar then return end
        acc += dt
        if acc < 0.1 then return end
        acc = 0
        local cam = Workspace.CurrentCamera
        local myRoot = myRootPart()
        if not (cam and myRoot) then return end
        local half = size / 2 - 6
        local n = 0
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= lp then
                local ch = plr.Character
                local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                local root = ch and ch:FindFirstChild("HumanoidRootPart")
                local enemy = isEnemy(plr)
                if hum and root and hum.Health > 0 and (enemy or cfg.showTeam) then
                    local v, clipped = X.radarMap(root.Position - myRoot.Position, cam.CFrame.LookVector,
                        cfg.radarRange, half)
                    if v then
                        n += 1
                        local d = getDot(n)
                        d.Visible = true
                        d.Position = UDim2.new(0.5, v.X, 0.5, v.Y)
                        d.BackgroundTransparency = clipped and 0.55 or 0
                        d.BackgroundColor3 = (lock.plr == plr) and COL_LOCK
                            or (enemy and Color3.fromRGB(235, 70, 70) or Color3.fromRGB(70, 130, 255))
                    end
                end
            end
        end
        for i = n + 1, #dots do dots[i].Visible = false end
    end)
end)

-- screen clean-up: scope overlay and blur / colour effects ------------------------------
pcall(function()
    local saved = {}
    local EFFECTS = { "BlurEffect", "ColorCorrectionEffect", "BloomEffect", "SunRaysEffect", "DepthOfFieldEffect" }
    local acc = 0
    connect(RunService.Heartbeat, function(dt)
        if X.dead then return end
        acc += dt
        if acc < 0.25 then return end
        acc = 0

        if cfg.noScope then
            local pg = lp:FindFirstChild("PlayerGui")
            local sc = pg and pg:FindFirstChild("Scope")
            if sc and sc:IsA("ScreenGui") and sc.Enabled then sc.Enabled = false end
        end

        local cam = Workspace.CurrentCamera
        for _, parent in ipairs({ Lighting, cam }) do
            if parent then
                for _, e in ipairs(parent:GetChildren()) do
                    if table.find(EFFECTS, e.ClassName) then
                        if cfg.noEffects then
                            if saved[e] == nil then saved[e] = e.Enabled end
                            e.Enabled = false
                        elseif saved[e] ~= nil then
                            e.Enabled = saved[e]
                            saved[e] = nil
                        end
                    end
                end
            end
        end
    end)

    function X.restoreEffects()
        for e, was in pairs(saved) do
            pcall(function() e.Enabled = was end)
        end
        table.clear(saved)
    end
end)

-- potato graphics: flattens textures and meshes to their plain colour --------------
pcall(function()
    local saved = {}      -- [Instance] = { prop = original value, ... }
    local conn

    local function flatten(inst)
        if saved[inst] then return end
        if inst:IsA("BasePart") then
            saved[inst] = { Material = inst.Material, CastShadow = inst.CastShadow }
            pcall(function() inst.Material = Enum.Material.SmoothPlastic end)
            pcall(function() inst.CastShadow = false end)
            if inst:IsA("MeshPart") and inst.TextureID ~= "" then
                saved[inst].TextureID = inst.TextureID
                pcall(function() inst.TextureID = "" end)
            end
        elseif inst:IsA("Decal") or inst:IsA("Texture") then
            saved[inst] = { Transparency = inst.Transparency }
            pcall(function() inst.Transparency = 1 end)
        elseif inst:IsA("SurfaceAppearance") then
            saved[inst] = { Parent = inst.Parent }
            pcall(function() inst.Parent = nil end)
        end
    end

    local function restoreAll()
        for inst, data in pairs(saved) do
            if inst then
                for prop, val in pairs(data) do
                    pcall(function() inst[prop] = val end)
                end
            end
        end
        table.clear(saved)
    end

    local function sweep()
        for _, inst in ipairs(Workspace:GetDescendants()) do
            flatten(inst)
        end
    end

    local on = false
    connect(RunService.Heartbeat, function()
        if X.dead then return end
        if cfg.potato and not on then
            on = true
            task.spawn(sweep)
            conn = Workspace.DescendantAdded:Connect(flatten)
        elseif not cfg.potato and on then
            on = false
            if conn then conn:Disconnect() conn = nil end
            restoreAll()
        end
    end)

    function X.restorePotato()
        if conn then conn:Disconnect() conn = nil end
        restoreAll()
    end
end)


----------------------------------------------------------------------
-- ROPI HUB skin pack (your PNGs cut into skins, embedded as base64)
----------------------------------------------------------------------
local imgs, imgCount, totalImgs = {}, 0, 0
local canAssets = typeof(writefile) == "function" and typeof(isfile) == "function"
    and typeof(getcustomasset) == "function" and typeof(makefolder) == "function"

local SKIN = {
    row = { 54, 62, 26, 0, 28, 62 },
    btn = { 54, 83, 26, 0, 28, 83 },
    btn_hover = { 62, 85, 30, 0, 32, 85 },
    btn_primary = { 70, 92, 34, 0, 36, 92 },
    btn_second = { 54, 74, 26, 0, 28, 74 },
    btn_danger = { 78, 78, 38, 0, 40, 78 },
    toast_ok = { 28, 62, 13, 0, 15, 62 },
    toast_info = { 28, 62, 13, 0, 15, 62 },
    toast_warn = { 28, 60, 13, 0, 15, 60 },
    toast_err = { 28, 64, 13, 0, 15, 64 },
    panel = { 276, 130, 32, 32, 244, 98 },
    nav_pill = { 30, 57, 14, 0, 16, 57 },
    ic_home = { 40, 40 },
    ic_aim = { 40, 40 },
    ic_esp = { 40, 40 },
    ic_eye = { 40, 40 },
    ic_gear = { 40, 40 },
    ic_info = { 40, 40 },
    logo_r = { 155, 118 },
    chev = { 24, 24 },
    tg_off = { 114, 63 },
    tg_on = { 119, 87 },
    track = { 46, 30, 22, 0, 24, 30 },
    fill = { 22, 16, 10, 0, 12, 16 },
    ti_ok = { 36, 36 },
    ti_info = { 36, 36 },
    ti_warn = { 36, 36 },
    ti_err = { 36, 36 },
    ic_bars = { 40, 40 },
    ic_user = { 40, 40 },
    launcher = { 112, 115 },
    tgb_on = { 120, 61 },
    tgb_off = { 120, 61 },
    dd_b = { 46, 88, 22, 0, 24, 88 },
    btn_b = { 74, 110, 36, 0, 38, 110 },
    brand = { 274, 77 },
}

do -- keeps the helper locals out of the main chunk (Luau limit: 200 locals)
local ASSET_DIR = "ROPI_HUB_assets"
local ASSET_DATA = {
    row = [==[
iVBORw0KGgoAAAANSUhEUgAAADYAAAA+CAMAAABXyBiCAAABIFBMVEUAAAAdISgZHSQjJy8tMjomKTMmKzQlJi4nLDQAAFUmKjMz
NjYrMTknKjMoLDUsMjoAf38qMTcsMTlVVVUKOzswFzAAADkAAH8XFxkaGjUYJyweIi0tMjv/AAAXF0UAVQAAVVU/AD8lGCogHSgx
MT5VAFUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA1Nvd5AAAAYHRSTlMA+fr29SzNErIDbgpvUo3OAk+1AwUNBAINCRMulAELAwME
OHk5AwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACQWgxDAAACUklEQVR4
2s2X27ajIAyGQUDYKFi153b2zD69/ysOgpSg4GHNzeTC1eXK1z8hNEkR+k/set3PVPz6eFx5tZ04Vuy7retaSvNov1l13AKx+tk0
1JgQw7NpnjVbBau6o9YIKUtC3OeuXg6Wt51DoFmw5XmKPZsJ8kKbJ8tA721DM9Qg2bTv6awiCFuLwFSGXAcKRxY4PUvwFLTwzILe
KYIOSOW0Yj1lXF/2hliX14J6HTPO3n4hHyIGWFEADPswjfNofxDz9YIKEPN6tGHG3YtJ6qRIQLwFzJJUerkecZdZLBVTXpB23AC2
zogRmqFmHCUMVePpy6xYQk76Gtw1JUkkgRKq72PRuJiUKwsNgoLb0pnUIDb4TTCIGswlZ7ASYniOYYiVDvuZYEmLsR+DnfdjZ9cL
9mLj9Q9YkcMKiL15bFEqEowwshV7qYHcimKVS+a2Qw1gxQKHizy2Mch/OJJ+P9bH2NYg++nlWq92KMBDpFpW+lKa39vD5nZBd0HW
ONBNxN0gdmxo0IFWQiREv8aH2hOkCoNjz5H4m3wYWhdeLl1o6KZx+VnFZZgbizUzJsFEbbdj7QvqbYPdhgk/Oez0AFGm+iSIsYKj
e7hfjkv95ixoHczNOsChrwKGx68fQ/MvrIOarSVbhvB0MbnAU8li5jwusz1NzHaFyZ4gEtvab8T08jqjmXFKbZOyJDPFUYmUMrtR
3pQo03thKdRtaX1NggbiK8syV1I7VAiHaLkKuVgZU1LKry/zUIzdtv1x8B8+P2evlu3MeXX8OJ0+jhXn55THX2/RIIUfYhDQAAAA
AElFTkSuQmCC
]==],
    btn = [==[
iVBORw0KGgoAAAANSUhEUgAAADYAAABTCAMAAADjogQGAAABIFBMVEUtMjoAAAApLjc1OkRUVVV+fn46Ojs7QUtVWWg7O3g0OUM1
OUNXZGtISExCR1FkZWsAAH84PUczR0s3PEU4PUcAf389Qk0tVlZKSmc1OkRESFNCRlFcZXAwNT0zM0o6QUs8QkxDSFNUWWQAAFUo
KC47QUxBR1P///8YGBYnJ04vMzkwNDs6QlBHN1BCR1JMVV5janIAAP8cHDgeLS0fPz8AVVUnKSgrLjE/Px80OD8uMTc4QEc4VTgz
ZjM/f39VKipPV19mMzNmZjP//wAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACiIsEeAAAAYHRSTlP4APnxBAIG8RQERDIXC/APAtAOkqwC1QYLcE7IISgPV6+O
KAMIjW8BCQapzy0QqkshAQkRCAMoUghEf2cJBQQGIAUFAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADd8GM/AAAD80lEQVR4
2uXXaXeiShAGYJCiWBsVGRGMRo1LMpNJZt/3+f//6VZ1twSwUZNPc85tOQa0H95qGgNY9pOa9f9k19dPYXh9jY9iYOONWOOHD7gW
N0ibZzFElfLxY2PzOBvIThiFxZcvRRiprcEpBjvbnodFNnS85889Z5gV4dy2d3CyyFmRjT1uxLiNs2J2ssh1mHFfx3GsFy8s+sNb
Wbg+znAkjcWNGDcpR3iMRaMK1RrDUdTNosyANMyiLjZbdCjpFjMz4yyrszXzrNMVmurUDPkYHkEqj44nNtjfeeG1Wa/XZl4x/1tn
aEfDg7A2IzeMdJxVTbNzmjnVtFvqB/bZMYQZ4pzP6udnHYT1KlTB3kGcJcNmDyOjnr1WeyiXRjeTccx2GD7U2OOliWpxnhPibl/k
m6JWYs/QamUWb6qxvR155zJv9FYzbA7N3OqDQ8mA59o6j1k84yCZa4cPU32iSBpcSEAzr84ME1BjnpmdKLKLnSryn0h72iExFdr8
7ewZTXc9zTINrJa2n+4Gs8zMMrFGkceOoyoS9Kn8yLHhnjnnF+l0seNp/wprwva/WM2uDtNqJ1j9xKrYlUqLWmndNRKLqiKfwq5w
ED1mbNFAFnnFVymn+1g2kcPXKmYDSmuyI2ckMwKSHaQdObVkmmKv0+z8IrP0tWYDeXnrcC1FFzhVJOD7A9aY7jZ7jyDZj/QrM+dU
GvfxvqY/mA0ARRCNvfOYN44CgTBgdvPddAdkuuTzndD3G83wU7ppHxMT47RN+gmZPSOWzi/H592XjC/nKbFnzMT8W7Q4jy2ib3Oh
WY7py8M4w8lPYS9T6q7TBKa3m/at2iHzvM1tyr0V+7nGVISL9ty1DweVGIoU1z8VAwzyd2lajpPjLBmXafouDxAUgyDIc6DhJVSn
+RabKkxoYJDnQQDMXJDuN4C4nCbdd+bJ9FIA/JYKXM0A+a28SzzH9BxA6q6kDtRtz1wJkUb4B2+XyWEgo2R5i39oVCiRqxi9+BOR
78RymuwT9Ruj6VLscsH7lp0VoziViMKGLTv5bDQcqicjUluwBaokGaaZgrQzzP2SAzmSmMdr02Xp5ygLlP0ks10FXRmHAfircns3
pUe4xYIe3qZ323LlQ4AyzFXItS2tQLH+RAhf+Kv7crtZLjfb8n5Fm0JM+orpMLdivARBH2AC/sSPfbd/f993aWXi00fQ5wmraqyK
lIq+JMQv/5cPqxXQH7kJE9phUB0QKrLGGE5g4ssWx6tVHKt1+lBPMzTHBuoUoxoh9uUrji8u6E1tgK5ST3Y1tr0SVF/cj/u0XFBT
a5RJX+ydZro8atQFZHmMXl28ooWhLBVoB9xHler+BxkhTZWyXWbpAAAAAElFTkSuQmCC
]==],
    btn_hover = [==[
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
b/ckLw7ez9VC3Wu3MkyZ3Ev0zVlZ85X6HJua5bfyO/EltjjzSl1q3uF/icFOFomfFL3L2un38NPaZQ/vWOQtyNGegHNUaM7Ma853
ZG51XvQ2tW+s39pe2/SK8xXyxvn+GmCo/sKrtsLh/Mm6Ut/KV+JQX2N7l1U4Xut/qbf6na15Cf19sXPeDrCFxfXiXgJva/6dfguc
uzL9d53Or1rFSV/t5F/svZ9wu39StFZ0vf635t4MuFMuFyI/nd0X653zh3itti7uZ1MrbpcLp1xtcu5tUsq3i2rSPTIe061oUzzl
3ibfLtT6i7yhZS8+xU78MPX7Sce+fGp35Xw/f5GlkhPX3EjssZ22wX9SXcLOTTXjfmO4TFDdSHPm5fXgqnkN+XavXwVb2beLfbn2
0FRMr5tXQZ1xx67YQP2tRndktGyOfJGfFNjUbvWrT29GxUTEfdkYAXENIx8a1i02CLm0b2L+jt/R1nQ2dDk2B6xYEzrE5VVtKvnp
jPylUrt2QGE/Cno2rcSNbAqIo5uV1HFjWbfyM9uM7KRtMzKz4nXZT8uGSnqZkJ9NZNh0I/cVj1aI6cKf5XpLp+xlPDxMxZC9TIkj
jpCvSyeVsQfsjTdLNmLLzbjHTjCTTqrOHSEernD0ceIHTBI8+MT2ddZCV9EbbZbLzaiHLoLancanQHA8KPEq20DULWon8sR7uh+j
GZMBxh8+jAVGExZL1El7iDvkQ8GNE2KxRiTe3STsKVA8MkCWYYCPHwFnmcAoGPYRyc07xtoNQ0d6WOPIDgPFxyVXWn8ZoJNlw8+f
hxnMJmyPALDAsty4s+ARhJLuHXE4Q3skbvl0AHwjrk4PALPS8YM8gMfOtDQzVQMeSvQ58XQZgCCFCfbsAsJpULrNJ1yJerjXv1Nf
7hpdBlAGQFOJttHCNmicHfJkefqhyjMbKV1OY11mEKZiALRd8BlfbL7YqhpbrvboRVWHXVx1SvNppMdjHx7dUBewlmRb0yVn9uBL
VWdGoWyxXC8R9z08vKAFVF7giyeOJ57svyVnFjcvy7MT3JPNFicfpz/4BU/MFgvunOiUuI1iC0txkGp3VheW9oOPGCMjZ0/8y4hG
ZdBEe3tmp3bHbSGqT85PuHjRfWCQpjEMKW7zzATVFu6O3NTeWWFo058kPBugmtGLBVOF+R1p3LYJD/fOC/8H5Zjwp1pHH/kAAAAA
SUVORK5CYII=
]==],
    btn_primary = [==[
iVBORw0KGgoAAAANSUhEUgAAAEYAAABcCAMAAADkvTNLAAABIFBMVEV8fn4AAAD4+vszOUUnKzNVVap5eo4sMjuIiZV4iY1oaJWP
lqOTmqU7Qk9oaGuGi5eMk5tDSVdVVVWao7BylJWvt8Wiq7iZo66bpLLn6vCJkpaTmqejrLqzucWstcNcfn5XV3+nsL2OlaN8hY6J
d5ScprOlrbyiqrfDydNPV2WGjJiUnKm8ws7T2OO8xNHN09vd4eo/P39wd4Zsl3iKkpyosb3Dy9cAAP94fYqTmaWrtMJJUF3U2uRc
ZHN7g4+lq7WnsL6DiZSFiKGKjKKMk56Zoqico66gp7Oosb3M095zi3OLc6KNjXGRmm2eprY/P79ff59mbHVtc31xqo2NcXGPlJ2/
v3+tsrmsssC7w87d4+vg4uoAAAAAAAAAAAAAAAD3pC69AAAAYHRSTlMFAPb7+wMO+xURBTNN+wYpK/sDbwvQk1GL8hdtr/CyBwau
FCgOrMpx8/pIiezvzfXwBPoJTpLQASP4kfrY+vnv0/gVI2Q49Vd71wsLCQnBBAj59wkJ8AT6fr7d2AAAAACku3TsAAAKwElEQVR4
2pWZh3rbyA6Fx2LEcKhCFVK2qGZZzXKvcUkc25vetvd9//fYc4AhJXvt3Bt+WVOF8+sAg8EAs2blkcusGF4N/GvIDRc+fPTpRy+h
gFGtyo2YlW/EOC3FYtEUq9WivPianq9idLDv5y+/BSOIIkfiHoah7+OP0ffFR1DmYZ/g+SIZJlMjr+XDB31k7ulYkdnJISEp5IQL
UEMVmcfVmIVHQtoTGmvdP3kXLrxkHlHjJke0mFCl+LQoivjXV0GiSKPI3Bl8V4qzXyBQ4fvWRpHlHW/VytxF5gE1ao5KFvlWvBL4
tlazuNFDVkx14VRcBj2EqRozoEPGgbU2jsrlKMaLYEwfDQy+/jpGvnXTzF/HUJtGxEQpXlqds2zGhHMP42ZIMLGJhUE1Ua1WajZL
tVpENULC1w6zpEdv5uzMRa2JB/GPfgAr4iBIASmVWi38qdXSQD/1f8QjzgUct8CYszweYvzYr+Y48OM0EEipfHpaLgkoSGM/ODa/
xnwqG6CcTI1+GOOHODuBhZQSKeXV1X5/dZWgWgmCbMBZw2OxcpbVnDlL8VVqgjjYwFUj5c3qu9Vmv9/E7Q05NX6DB/CYiZ03zzLM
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
]==],
    btn_second = [==[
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
AElFTkSuQmCC
]==],
    btn_danger = [==[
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
]==],
    toast_ok = [==[
iVBORw0KGgoAAAANSUhEUgAAABwAAAA+CAMAAAAPt4ubAAABIFBMVEUAAAAYHiIcIiYTGh4GJygdKSsZLCogJioENjYZLCkdKCsd
Ky0gKywAVVUeKisANwAYMCwAf38gKywhLS0gLi8gKy4NEhIYHiMgKyszMzMqVVUAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADH0ag7AAAAYHRSTlMA+fb6CdFI9QU0lGzSA7IERAK5FlOPBNsvBQYAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAB0YnX7AAABc0lEQVR4
2r3VDY+DIAwGYKgUBFHn17bb//+hV3DOgmLuksuZzWR78nZYVxTib477/QKVukBrL3CeyzY4NxSxRWzLUcRycH485lJUeym9Lhga
KQ2e6nMEkBJgfJ40xwFAVdHJ5W2qRYMUrCqKYkMf08bFooShcNrEL9GYHU1DX7CiCg1ZRAkGFSushAbYEUALxZJLDK5I0WVP9u3U
GZ403dT2GwrrY3A7wFvRf6pajAjxRSe0n7qX2J9hv1/Jiu/VEu7X8jMMd+X/0KfosyRv/O8v5RxvOd5SjH0N/774m7dDcv3fHpI6
x3RBhqPJmpBi0gT7Tq5vStoEgSMwpEnxadLzaVnLfo5QlmPWIY51l45DxwZUiSW9ZQtbj6Lx5CNIA8qnTHUcOz6f4pVP9osvaFCj
2dCMaqjT3USHwQ/3M3Q9201a0Wz7UCPaw0ZUuxVdnQfjil1Ap462qpTnFnSScjq3oFKWjBSxLu/xzl08OrROHh3frYYOQwa/V/IA
AAAASUVORK5CYII=
]==],
    toast_info = [==[
iVBORw0KGgoAAAANSUhEUgAAABwAAAA+CAMAAAAPt4ubAAABIFBMVEUAAAAXHCIcISkdJCsaJjAAADYBJykdJC0cJi4nJy0bHi4c
JiwdJS0HNzctNjYXHCQAAFUgKi8iJS4gJS8XGBwVFx0VGSEAVQAAVVUAf38uFy4hJzMhJjAkSEhVVVX/AP8AAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABUkVNJAAAAYHRSTlMA9/PLNAQGjlIMEWyyBQnQAzNoxCJWnAMDAgtVgwcDAQAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAByDlv7AAABIklEQVR4
2s3U2Y7DIAwFUOOELRSydN///y8LylSxG8hIraoZvx7ZyFF8AWg5B8U6GnMsa13Dm2hM2Q5aH0rmbdtanzcZoG0hyKzdr0YIc71n
9eRQCHSnnDUOE6JrcmtU0aJWs3Uk9KMl7YE9u++U/rGoWnV7guo59DlYEez81JhafUcb60qQqmrSqsAJVo6gDJqjph+xWSE1XDVk
ybriGB+VBPnY/45fWEXlUP0xzvb8HH/9fEWEHMLHnQD9muO6p+H0irTTvv7xlhhojhom9WCQ3ica8GQXNjdNlfR6h6kVcWBnL+kR
pgNkceLhPEXNGWbpeBkHI14yCRb0GG86QF7TiiEfuHYQYrClqL4JcSuHfEzqcu12C7jdLuBms4ANj/AHK9wMKyAhJeQAAAAASUVO
RK5CYII=
]==],
    toast_warn = [==[
iVBORw0KGgoAAAANSUhEUgAAABwAAAA8CAMAAABCfyqQAAABIFBMVEUAAAAZHSIUGBwnJycdIScjJiogIyklJyglJyc1NTUkJSkj
JioAAC4YGBkeJCkxHR0jJSo5OQ9VAABVVVUfHz8cHSAcHyMcHCAaHSMA//8gHyEqKgB/AAB/f38AAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABdQm5PAAAAYHRSTlMA9/kJ9M7xSzMEjrcFD8wQaAYDAwhNkrnMAXcGAgIAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACnLB5pAAABMElEQVR4
2tXV23KDIBAGYFgQWNB4SHNs8v6v2SViOShOpxftxDv9hl0G/VfGfnx13W/xdNrB87lu7fXa1pXzumnOddUOAAddMwkgt1U30qNs
Vtoy45TkAFwqZ1ixZ2HJPJJakZMvymfkvnDCyHqr+IJc2Z4exYWmSbExydIPNviOC0o10KO417lqQKob94tMOJmidOK7qW+ZY9L0
3VCXqN8AAcILLTB/n3+BpkTz3+hydBH9R53HIfmoGY6UzhhBSugYU9bFk1/OPc45cQtNQwSducUI4jinPpSl3Cdld2PP8JgPjCMW
E8N39ahcvpCWfuJAp0SomoFu8jn0KqwA1KroSx+khFY8cD378CksgBXPDWMTYg/QI06bMxUFgMDKMJ7wcqms89f9vvPrMCa7/QJI
+Q65CG9LSAAAAABJRU5ErkJggg==
]==],
    toast_err = [==[
iVBORw0KGgoAAAANSUhEUgAAABwAAABACAMAAAA+n+cqAAABIFBMVEUAAAAaHSMhIyoWGB0oJSwuJCsoJScdICcsJys1HTYmJCtV
AFUfHx8YGyEoJSt/AH8fHz8vAC8oJCsAAD8zMzN/AAAAAFUcHCMfICQqAFUjHCchHSUqKlVVAABDKChIJEgAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABbr4SAAAAYHRSTlMA+PT4zkYO8zIMkgMI1LgCCAV4BAUCA66JBjt2BgMTBwAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD16aEpAAABSUlEQVR4
2q3UWZKDIBAA0AYUBIPELeskuf8t07iBBkiVGT591VsJDeCfPIf4KYq9mEx7ucTtofUjrlrHjRPCo71WjFWRfouMMkazIhxHBWOC
hmK5ooIwRgRVn3UbOiNt1lLbgoJYRMWy9SZQzCjWofXQDRmRDD250D/IMx+zHD+5SDVknRAb9os+x6wj2rzPhTrbK3FIbL/dPH8I
+c946PMt5v1hxnnMpVscdEJzhM9IOJoByzCWP6KRIZRTzVcIX6U3yhanUcpw2vI7phtKReIPCKD7ZXsxNWcav9Tce8E64Fvky6U2
V/tW/Aum4GrAdbRG1w+efso7ImbtnZnavmz3PhuojdP2xCu3Eyp+av2H32JVOiLFiu1m1Ui3h2R4S9kNpoK7ERV3n4rszUJpraJb
Xmot921qOJ8TeL8n8HZLoEz0A5z/E74ByYcQFwWlMO0AAAAASUVORK5CYII=
]==],
    panel = [==[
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
AAAAAElFTkSuQmCC
]==],
    nav_pill = [==[
iVBORw0KGgoAAAANSUhEUgAAAB4AAAA5CAMAAAAWR2seAAABIFBMVEU1O0Zrd4wzO0b5+vw7Qk0mKjN3hJpLU2EnLDSXpLomKjMj
KDBaZXhbZnhDS1jZ3ed7iqNIUV5QW2tYY3RLVWUjKDBiboEjKC9NWGjm6e9NWGnc4eouMzw7RFFCSllga34eIik1PEk8RFFQWmtW
YXONl6qttcUfIyoeIikeIyo1PEdCTFxGUF5ea4C6w9EfJCwhJi0tND0sMjwtMjtDSltWYHJteIuDipyAj6YeIik1PkkvNUA8RFY9
RlM+RVNIT2BqdIaCi52jr77FzdnS1t4AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAANv69eAAAAYHRSTlP+/gD+/vn+/jL/zgfO+Pz+//4xNQmx/Eqy/kr/+wcF/C4u
1c2y//kHss6qTAn9/e5vL2/aKUrR9v9PT8wzR68CuNT///8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAC6UT8RAAAB10lEQVR4
2sXV6XKiQBQF4NvQDSq22ZBNBKNxN5nsmZkssyTv/0y5fRsQUFNJJVXhj1V+3gN2NafByK5+P+kfH19eDgbT6dTJv4XsM1ldPyyD
0WIxn/0aDBynwsnKXQa3t54cDuO4NZ/5TvYDYtc9jP5OziyWdjoAEIuZ39AOpFHwby9sMnZKjD7v+uTEN8FdaOJwzgDiB7pm9/CE
7ZlmE9nLWXnDUey6N+2JaYZjZFYwiJaKR45OJA7TdIlBqHjAaOkhh8QHB2sWGI/clkyzVWGMVxy1T3ex74DKZnTv/RrHmA6YXWLb
hkq6YvZOtr6OOfHRDuY5pxn/rDHX7G1jDnWu/DFeTLPv5d6neCOcfxVvWTX+KYb3c/r2qn2Ai9cgZ9qKvTrztxk+zpX3O9vIuzkm
HuEbGm6WB2YTBzL1tjG1h2oHKV+IrVJxgRr2VbeMpJxsMgjdLZgurbBee6jUTNhr6GemOUFO160odK8Zf9Td8dmfkWXRqSJvRUPF
2+PQHK9Z6GjdyCuMt+96vbEnsz7PojUnSRSMbNn8zyQuJWGr1Ofo18ugwztqMwg9WjoN1DHUf3waDgGurnCSRp3KSWTgKfV7cd/t
ojUatZMouy4uzs+VFWq8AmPDOBco2wReAAAAAElFTkSuQmCC
]==],
    ic_home = [==[
iVBORw0KGgoAAAANSUhEUgAAACgAAAAoCAMAAAC7IEhfAAABIFBMVEX///////8AAAD///////////////////////8AAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARDzIaAAAAYHRSTlMK7wAtr9ZLkW0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADHLxtgAAABCElEQVR4
2q2V67KFIAiFkavv/8RH0p15o36cNdVM+olAQoBFMGp4xyZYOSCaSH/AzCEom85rHZzHlFPihVxEuXAfSMqSLkmmkLPGFdICUi09
dCaV06CTozN3IlduS7a0zJJ8DnchcQj3wF0JxdC9tCaUQq4n9BDGQHrwqJJeZcVPLMdAQrZMioNqZhIGY+wWy8GPo2GlVhuIMUi9
Wl4sbs+DsLlYduBza/dIB68XiyKeJf8KBEj2AfQYP4LlXrfGG7yuuvXOooO/9f8IWnUxjDoAZQumetoMAovPYSsDE9iKC2sVcpPe
ZS7M7g3n3ktrO67q7Zn0EsEAbjr50p07OtD332AaeJvHP7/ICNwnWHtiAAAAAElFTkSuQmCC
]==],
    ic_aim = [==[
iVBORw0KGgoAAAANSUhEUgAAACgAAAAoCAMAAAC7IEhfAAABIFBMVEX///8AAAD///////////////////////////8AAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAZDhujAAAAYHRSTlMFANGy7S1Ojm0AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADUG7ItAAAB20lEQVR4
2nVVCZLDMAjDB+D/v7hC2E6cpJ5p14cK4hAr5XvJXNfFE1BEzVTuyPx62VHvdchznUDeaOt9XBblRWIxWcDyFxh7EByt1zaGaSmf
wNgB5a1yteZDyxtIugZU7z1wPf663v1vezJgDF5bC3uENntaXDiQ00iPm3klshzAjXOLXe+wpAgKSC0nUIw4RjoqnrGxQPqmmRzV
E8fSjKRWAlntshgfI04y+ryMNICnL+eZ1oE4LL0g6TqfENeMfDVFePaFsxa/4QHOK+tO4L7gkfvFYnfS6j+GEjHgxBoSqRq5QE7Z
n/hV41tDtoUk4owY5gNKRfpFZ30jvcLwWUTlQ83Cj7SYh0re1g6L82SZDbMRCUMLZqJuHD05zsBRDHZ1LiB7ksIBwHHkcesE++E+
pphwX23LM5W3qlpYmZl7dNCuzPLHqt66L1t+dtSeCPQdQbMAmXlsIh8m5+gIky1pRj+SrLfZejdgQXzQC2vlDIBSq2SYEpDdUoF0
i9yFcii1K5Ib+0AGlNVIeR8qXNgQyxT/LGlze+t6zpMR5Z0t43boX+6DLHJNcgCpyNfsWXoqs8OllP/TbEumV38OvfIepEHU7T1F
5WPGL7kebuU56h+l/QPckPf/kx/qcguEYGL9LgAAAABJRU5ErkJggg==
]==],
    ic_esp = [==[
iVBORw0KGgoAAAANSUhEUgAAACgAAAAoCAMAAAC7IEhfAAABIFBMVEX///8AAAD///////////////////////////8AAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAZDhujAAAAYHRSTlMFAOzRULFuK44AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACQ05CvAAABnElEQVR4
2o2U2xLDIAhERVH8/y+usICX9qHONNMkJysul0JFF65YtFZ5FxU8pIMS5vKipCDhj98Lz9aHlC3rUBAEemF1LUMfxfMGWFuX9qAb
1F1HV6xitWkBPCCwtsTwc1WWR3EdNbDaBo9U7RxKZhAwcOvVOlKvGQBQ4HYGyE0YIym6dhCAhO8turl32qJ1IkIqA8FrQEdK4IGZ
KkiKgtCTMx0kX+DaxT3mnXXxHOnWD3ilIzB9scAdd+snmljvX+AYM1COE3d4f4Oc3qX4ZDjygnQ4opSEI7M8oJaj5VKd99L9BXpJ
qmhnOjz+Aa47mfW4u8Fxg+0vsARIfylqvSLt3FA936A5d4HvYYhuECbo1uOMw50rJUAMA7N1XqAXmStaEa3SsKoaUeFqXVPUOoEN
1Kc92yja1XJs6BD9rw3tchZSgJglWHNM0x69+ZcRYHbdbBDtLRaad89HwjATxqwIypo3u5JyDvr0SbHt1wad1VAdPduMYpBSonrB
FFJsT2EL7gQTnXxEFO9jJufxVqz38D/ADHjP83wQ4AeFvwyNvq8hlQAAAABJRU5ErkJggg==
]==],
    ic_eye = [==[
iVBORw0KGgoAAAANSUhEUgAAACgAAAAoCAMAAAC7IEhfAAABIFBMVEUAAAD///////////////////////////////8AAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADgwHFJAAAAYHRSTlMABu7Qb7MvTo8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABdMKmLAAABX0lEQVR4
2t2USZYEIQhERQa9/4krGLS0snrXi37Niky/ASjY2l8yIvpNLTr90y4s1w2WCwF8gu4CGiITJjIs/yz2UhxTmbm7MavYk3E9YOxA
mrOBPuKaaEltsncd1K4CG9nkE9uqQm2DwUGOEQx1eJpwBDs5yeMihkILP80TDYMrHJvFhQosDglVBt0/aPDy1glr/WgkfZlac4Hy
/Eihkhz8wRvsXsZJkufCGeAQ9GVa0SWCj+KgTfMAa+s6pNbEayv1Cwwd5A90eo6RIk8nr9Cu2FJRw21RdKhfxaSKrvNomTHXZb1j
h4op10peoNfNoZlHWiq4MM4E68QXOW1dDUfbjOjOaastDjKW0eKCRfQdx+67fZJ8t2phPKsjPknvrzEgGljnKP05CWWqexY+uJzB
itbXRGikTN/eEUNILVEU9JzBAzefbKRplGP9nTqekh3lq+YRabs/B38+Sv/PXqCwCYBNTvKbAAAAAElFTkSuQmCC
]==],
    ic_gear = [==[
iVBORw0KGgoAAAANSUhEUgAAACgAAAAoCAMAAAC7IEhfAAABIFBMVEUAAAD///////////////////////////////8AAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADgwHFJAAAAYHRSTlMA7AbVLU+QsHAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADtmPeaAAABs0lEQVR4
2n2VWZYkIQhFERnc/4pbRrUqqvmIk3HiCgIPEuAxRKxfgPCnOYZEFDz+RRmItGTbYopXxG8QcM0xzRZCkzef/pB0hCnhY42BnwQO
hwZmQi/oOdgzwTmEMq/7qkYsFUaguuJQRmRRXUlmZAOGLl46w8aUtey+M8nMwxyNeZkhmRVfubOO+nrAsnAZ4Hrcjdd2WgmeFH5T
XtEGLfQ4d3vxyCalQFJV8dx5yTwcVXXsaeQwboonSU0KvvJy0LhoBWCRQuXPyk2sASpVeUkytGkOve24RPP61YbsQefNLi5OZZnP
7AKGjk4pvYMcUT0yd7egz88RUsLraHp0uz263KFF3X2NO57jcUdPRjt2gR15y62ytvJUwfdhL5pz89Sxy+4ZBbm/EOuRRGN4Cy1i
yZXIHobcGg5KC62lfZUCehT4Um5XL7swVs7z5kjHMzFHkVGJAknmT+7SrtTMALTD8cHlbsnpj+JsSUmDU0WOTvCMQqj+DMUm9ovy
vSl2NrYVXCMXuO/0sXtYvFkl7IhZa/haj1n37fHu3e+V2+uvR1z4i2t/JiV2I4T//S98REn7B6n2DLq4WkyZAAAAAElFTkSuQmCC
]==],
    ic_info = [==[
iVBORw0KGgoAAAANSUhEUgAAACgAAAAoCAMAAAC7IEhfAAABIFBMVEX///////8AAAD///////////////////////8AAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAARDzIaAAAAYHRSTlPrBQDVTrItbI8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADdSKPrAAABi0lEQVR4
2oWUWZbEIAhFHQDd/4qLyQgkfZqfKskV5Im04dbVxijrx92GrYcteycCIPLFMQHDf6bWRpwTcS+gwCroK/6BPdtjExd5Hk9t+wpm
KJwTGWiHXGhfj+linXgHZK6Eky1Cavpxivnimkadmw44/uCemH7OpnVgCjTjtgmWXEDawb8BYEUBkDSknBGiWwNA3KrJRfAYUEA5
THIRKyMR4wllf68uSSJV55JFD8qXtCV3y5l1f1Vri+oMYivu6tEC3yCuFHD6IduA5EbTEV+aF9A766XEFyhG6z9Qu1V6+CN1LYYV
X1ZEBauOdgUhJpqORV4Eaztvt/kInptHvRec7end2j3m5bu+IOfQ7sm5pafUc1+jPRtp3BgSF9+MyPNwU6WVNhsj3IPME5kqJWAP
r3CWB+Yca2Ov0N9/i8pFzh/hmRTe0zNb4HxIjXMbH1wCw9C7I6rhpjvOztjjFfdWKmhDP58O6KO0E3hrs0g6cu/AdfBs1Am+Foue
p/gFQ46e/73AtL0n068/MIoKk0XTpwcAAAAASUVORK5CYII=
]==],
    logo_r = [==[
iVBORw0KGgoAAAANSUhEUgAAAJsAAAB2CAMAAADoZRHiAAABIFBMVEX///////////////////////////////8AAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAbY5zPAAAAYHRSTlMA+dErka5vTwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABWJ97TAAAB/UlEQVR4
2u2b3W7DMAiFbczP+7/xmmRTl7lrjF0IF3wX01St05mBA6ZZKWGRkiRJkiRJkiRJMgnBA9q/6iBCabbaGtQFiG3lcV2CTK9ysh/d
Hqg5daZnx7QB0+EVY3GwknhsWREPbUtZZylO6iKWOYer4kyjuqiNIotrgcWBaYdYzDkJLI5MtS2G1XhkaoMIugdVNfl12rDEFUdx
tDVfF1kr60ja2LlQl4aXEjfhILVNxTSQh3QGh3FDGqhn9X0hrvMGKoUArf45Fp1eRecLw+Iex9dBdGOw3JtRUY4NY10Wup1ckGXN
Sjg9/aPVsNI4rjT9/dkt19T7S2hhU82vQLWnhi2mdwD5nZn21Dwb6ItcY8Yfbu2g7X2e4422Vq4OBu6LKlwdS7tt+OBr4xLv3fi/
EeWhRuuRct0qTQbtT7xrFHC4XuxvV6dCAB7fuNmnHA4PFuxtwazIIXKeRKDCeJR8U45Vs2K/ubdMOdSlD/fi0KdIccILwczlWG2l
4BZVuuoG1/VgJU4muqM4pRzNNEc8u86WcgYu1379fhDFX9SJMzOQ43G7Sb8G9bu1BgLAU+dtlnK8XTP3exQrHwHk+nxs7uDTLkfz
T9a11yv0D1ZCoM+g/gYm/+8tSZIkSZIkSZIkSSS4OinHdqwilqslA3bfDP78+cXvT9LfvvULPvoPf0BIhBwAAAAASUVORK5CYII=
]==],
    chev = [==[
iVBORw0KGgoAAAANSUhEUgAAABgAAAAYCAYAAADgdz34AAAB0ElEQVR42u3Vu2pUYRAH8PnOZnMhEATt7QwoWKi4FoKlnb0QEAtt
vCCoYBGw9CWCiigiFlY+gD5CUqqgpBEtjBckKLs/C+eEL0sSs8KChQMHzpnLf+5zIv7TEKHU32Ur5oawFKOCtzb1e6CDplKcqL//
JvKW12Sk/VLKoFIyCnAG01ZjL2aGlWZxFg+wiG7yJ3fhYKoNDGfwFHewv1Y6jRW/6SOuYi5l3R3AJyrwHp4nxhecR9OkwkxEfM1n
X0TcjogFzJVSfm5X34joR0TBsYi4FhEnI2IQEaspa6Iqx3E8wo+M4j2ut83OWm+auuT18BjfMMAbXNooHTpVVPNYwno6eYdbFdgU
piunp/AEn1N/Fecwu2myMFE5OYB7+J5Gr7Mn03XjcSIjr8EvVuCd4Zp2WyYO4z7WqkwuVMZH8BCfKvlNTA03f6upaJ0cwt2sLbzF
Ao4mf63q1SIm253Y7jJEpdCpyrWEfoKt4EWO8iAzuJF7VEbZzG7VyPlcwH6CtpF/wJVqX8ood6UZcnIwR7jN5BUuV+CdkRxUmUy2
E5aNfYblBO/u2ND6XP/hQnYiQimlj15E7ImIlxGxnvZGPeu7uZzj/1ONy0kztgz+WfoFjmimR0Mkky4AAAAASUVORK5CYII=
]==],
    tg_off = [==[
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
]==],
    tg_on = [==[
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
]==],
    track = [==[
iVBORw0KGgoAAAANSUhEUgAAAC4AAAAeCAMAAABkHdyoAAABIFBMVEUAAAAcISkhJi4ZHiQiJy4CODg2ODklJi8jJy8oKislKjAA
ADwlKTEkKC8KKysAAFUAAH8ZGRkYGh0fKCwfIygeJCoAKlUAf38A//8kJEgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA38awUAAAAYHRSTlMA+Pf4kQUHL9IQSQR3tgkDAgo5OXrKBgIBBwAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABzUC1rAAABHElEQVR4
2qWU6Y6DMAyEfeSGQO9t3/9F14F2VzFJi1T/QRp/Gg1OYkCiESZQ5ZxWJhiJEATPR92DGDfSMS84UvBgVS8lJVjwgXDBKcFDdY1R
wgMSFZyb4a/XZnR+4kPdvCPea2X4w5HMJjvzJruRLB3cM/sOzgWvxzwZZlP/jis4t/FEzJT24s4U3LideMwFz7GPV4P0QRoYfD3I
Pk7FnXo4qkGeV/ysBon/7vZTGFuF+QZvTeYNbte52ybeuDONU63vTI27cmcctNwRN6f6AwkxyUef6vPxGVAv2SGqVRAFpx4uKvTx
cY/7+MJDgpsyy1kJN0ivxdHYM5dLb89I9PmgV9bppJXDbNalJ+YDfKxhsQcxdzPsqFneJP0CKcAJA+CRttIAAAAASUVORK5CYII=
]==],
    fill = [==[
iVBORw0KGgoAAAANSUhEUgAAABYAAAAQCAMAAAAlM38UAAABIFBMVEX5+fklKTDk5uktMjlPVFyzt7sbHiMeIylGS1MRFhtYW2O4
u8HS09djZm14fIOXmZ6cnqeeo6imprDPz9Xb3+Td4eYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAyzAYJAAAAYHRSTlP7+/v7+/v8+/v8+/z8/Pv8/Pz8/Pz8AAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADxobwXAAAAa0lEQVR4
2s2QSw6AMAhEp7UFbOu39f5XVTBqYjyAbzG8YUUAMTulM0yZCdT3RKQtJc2jHBvwsEQl52nK2XQZGCsuSrn1WQLe44/UrwMrZC5e
2VqMbTMts4CdhBSUcbSRgjiGuxF5HOdT37kDl8sDY4zlELcAAAAASUVORK5CYII=
]==],
    ti_ok = [==[
iVBORw0KGgoAAAANSUhEUgAAACQAAAAkCAMAAADW3miqAAABIFBMVEVlBgYgk1EhpFAg4l9FXHMAAAAZ2lsb5GMj5mca2mMZ4lwk
22Yk824YdzokulgkxlkTZjIAfwAYlUUQSicAVVUdt1UjpU4BGg4SVysLNhsQUykSaDMSZDAby1kA//8NExMFKBMZNzcAVQAUXC4A
ZjMWhz8bo0kA/38knE4j2FwFLhQLLCYYLioJMxcANRQLPiYNRxgOSBsWRyoTRyIQXCcPYS8Afz8SeDYbjUUAqlUA/wAe9W0nJyci
l0wsxmUCAgIADg4HFg8AJwwKPRQGPxkIPR4HPSITPyAMRB8UQCINTScGVR0AVSoQXS4WXzMCVFQWajoSYiwAbUgOcDgZcDwAf38T
ij8OlTkclUoAvz8xEBA4ODgiVTMqfyohdT4hjUvWVdoiAAAAYHRSTlMLstT/CwD+/f3+/v75+/7+8wL8TQf+/iZ3Qsqvx/8BDXMV
A7QF+vQC+P4sDixxrjcTayy24pYE2PMDAfcG1v5stEOPGSjIQp0pls63BkyWyE9iB5qoAtr7zgQfCQ8G3dQXvrf+AAAB80lEQVR4
2sXT13bbMAwGYHVAAEVS05b3SBwnTrNXs5p07713+/5vUVDuEelEp8ld6Qvp+HwCoV+gN7hz+/rgFvxzebXX3up3uAB53+YuqMMI
5lbgEggugeD/ouTMtQLVqu69c1W2m7HW8W5zA2CpCi0AZHEeESEGvcVuq6rSAjQ+5KSCwPd9RCXT5nl02H/wRR4jC98wn1T4Cvqz
qPZx8yqhEBhMFzMV7cFXFyWweUIkuJuizHSp6C38dCsNfpmG0ZJls+ViBjcdlJ0qU6ZEyxErlO+5LYt0UadElO/mxCp9BDWLcmUQ
iqnB+s7dlPwe1t/AUolWQxMhtxSwZdNe05KxEB2n8acR+rwZHrNB6nXXUsIC6YZFO4y4ShRKDrvXGR5QsbPA8Q2LHofcpqDxlpZK
7A/3JQnitxCoHdQKJadNp1eGOtT3YkmSCiRiZzuYSMGflejT+rOHzyMlpaRrgY9iz01cMzJKjte36gq5EJfi13wJhxa1JfmE/KP0
MzdNBUKVttwwf+Tcqkmd4xLTYeCnZAeO3HnqmmbLIeC9Bbc1+4ETeHfC8ZVTIMyisGkG3VY6SloTM3SuiUbwYnZ8E9j4zUFaROGo
AfNnDkIfGp0JJ83LpFQchPmqI7U9OuDo2dTT7pO/puJwrmTtOI7b2X379x9PbjlKi2Po7wAAAABJRU5ErkJggg==
]==],
    ti_info = [==[
iVBORw0KGgoAAAANSUhEUgAAACQAAAAkCAMAAADW3miqAAABIFBMVEUAAAAdadEias4jcdYicuQaS44cV6YAf38qVX8AVVUlZbYh
UpsiW6kQHDE3N3ANBAEAAH8UGSwAP38ZOWQYOmodQ3cbQ3keUpcA//8gU5YRKEkbRHcdcdwfcuMgTo8PExcSJDMULFEAOTkYMFUZ
N2QcTIoAVaoeY7kqKlUqKn8AAFUAAP8SEiUHFywcKioUKEEXLU0QI0kXM14WNV8VO3IYRX8cQoQeTYYdUZEdUJYdV6YAZmYAfwAq
Kio/Pz8gNlYkREQkSEgjRXggUpUqVapVVap/f/8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACUVGhDAAAAYHRSTlMA/v7+/vPtAgYD/vj3SwQmAjcEibSGz/ABzTN+/Pv7OiZw
BIpmgAP+BgYDARthElmApzZowPo2toDF0AUCGAQvOFzDpgYDAgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABHUFOBAAABYElEQVR4
2tWU13aDMAyGJYs9klAghCTNbtN0773X+z9SbWNaEgK97Ol/Y5/jD0mWfgMAj/DyDCb8f00WlmXt1CJmQ23sWswPe3F4LPhKZJx6
jIg5aQjQqGAih7gYQ2LJKXTKwL0NbSJkQohIzmxtYTE/FAiJlVNnpVjmZOagEJvrEkbN67ZKgXTKIP1A76PM2IbtJcKGKUMFNdt9
uds0jmCjCDV41RmExoWXbfoshEUR+oRUU9DcUTGRemAVmBY0DS1PN3ZzaKsMyf6gZgwHOXQN78V0Hbj9hvxEQWw5Er/FDWEOuZsK
6q1CkfpcS4YDBTlTWHFWYIg286noJ252B0qCUsfPxcRYPmCRLVrpOPdk15DzxVyk75eM9wGXXjESud01jjLhyWU/Skewt8ZPdzB6
9aShiHlR1WPgJfjx28DVr2K/5iUI8zeDQDauWnbWYsv+5Q237N0//488HNaffwEAHxKus4pEvgAAAABJRU5ErkJggg==
]==],
    ti_warn = [==[
iVBORw0KGgoAAAANSUhEUgAAACQAAAAkCAMAAADW3miqAAABIFBMVEUkHhtgShtcIhNLNRhaSB6UaxoXFQ45LBZhVQt8XSCRbibM
mTP//wD//38A/wB/f3+qhSyqqlXCfBLCjiTBiiH/qlX/wif///8AAADopxj1shroqiPztSbamxmMZhvOmCU5KRSMaCLcohh1Vhq0
hyU2NjHYoifinRIbGxYuJxMnJyeDXBkzJxMpGBQpHBEyKBSseRsCAgwuKxs/PQpIMxFKNRWXdCcXFQ9BLBa4hRptSRNlSRejdiNV
AABYOh1LOhdbRhlbQhhZRBdYWApuNwBuNzdmRxRnTRx6Wx52Vxx2WBx8WiB/fwCbcxqsex4FBwwoHA8pHRUiGCIoJSJMORtNOxVV
VVVyTBllTBZ4VTF+YiWKZRuZZjOYdSiqqgDDjhyHVF86AAAAYHRSTlMe3gdUXZtgowie0wUBAgEC3wP/g/8D/wEA/vz9/P7+/ZX+
/Pr7C/3/DRML+m0ThVP3Ky0IUY3/T5X+qvf7Awi4R4mpBAQERIsIrsf/Av7SQ0h9Gigu8wMKdwf4ywWwA//SzTKNAAACbElEQVR4
2n3TZ3eiQBQG4NG0Tdte7hQcehFBNHZNTO+99/z/f7EzoAg5m30/cBjO453LZUSQy9YS1GoAK/mnKLdaA9h4edkDeP4QfbbAu28x
Zu4FcPwR8ix3ukUZY4ON4PUDVL5cVh9thjGjvrqd7StFX9yVAApcGAeznz2A138g6+oZml8ZwSKEnjaypVLkIbjW7NgIxfuefNV3
6La+cn5j4lEIjhpwl0OWa7llC9Y1LguR+MIPr2Eni8plK7harM9wKqsoirzSwUZtK4/cOoJhi2IdU9P3u0JiboQAxRRZwtQtOBSF
FEy1SsVXRDlqHgB8GiPLQq4wmyaVBeyjdtuQCNOo6S3tjNDtKrpEqCpfX5G7xJWwI277CPbTnlYDqA1lId3B/Kg6FSMH46iZbbwI
uyWeTEigRslJ7pXSOjyMUbB2tjmaI6GaQHg0+LfDyjJsxcgrg2rYKWpMEI6G8SkV6Bu4ByZNnjKqTe2miChP7WS7nWN3riQL0aTS
9ARh0i3ciWHFb9k32QTNnktEabJ7Sa3te2h10Zse0PSnLOr1ohjFjPACEqeoCBWDj41sI/ruyO0SRejJffCAfsHeuOs4lDqZFWaK
oRYRTC3YE0QY/zHTxZnKrLspGu/xidEJa7XPDJtkSukzVRQuUJZFWmW2n+lR5OQGFcyJkYfupBmOv+N4VgZq8RzCyunpmy7/fNhJ
DjPjGmrZDOdD8ktmFpBh/ibvkzP8oI0qTzajdDRgrOu6oieJl5SaRlWMYH3+UUtSEvENGd8vJRlo89X4qNRCtdNR59Qk4cVFGCa3
nU6z2UmOyjH8N3+2Af4CnVieb25+K0wAAAAASUVORK5CYII=
]==],
    ti_err = [==[
iVBORw0KGgoAAAANSUhEUgAAACQAAAAkCAMAAADW3miqAAABIFBMVEUAAADTKjLVMjfjLDWtKjGPJS1/AABVAADjMjkQFxb/AAAz
FxtsISc1NTVxIymKJSwXFRlSGh1ZHSN3IicEBwsAAwY0FyNVKiqqAACqAFUSDxooFB4sLCxVAFVKGh1NFhxGGR1VVVVrJClmMzMA
AAANERQwDBY/AD8+Gx81Gx07GyA0FyEoKCgvKyszMwBIDhdcHB9XHyVbIih/AH9/KipjJCtrIyd/f3+RJjCyJS2zMzj/AP8AAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADXtkxwAAAAYHRSTlMA/v79/PgCA/0UATbUCrTPMk149FppUQYDAzAZCAM4eYMD
MAWZSZQESXgvmixBBY2pgHACBk2OArTe/wEAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABNhuzeAAABR0lEQVR4
2sWU13KDMBBFF7ELiN4d24njkt57/f//ikCIBBmCXzK5M4wGdGZ1twgAoeurFYxqH/5TwWQyQljTeplaw4gtHn6+XM4qbphJo3c0
EKOUw14v48KCDLOSYRiUiPceO5BgtS1l4mFPLAsWKPcdJlRTun371aM2jKTIg6ALPcELa865JRmL+ZotC1Qgk44lxBz06qL8gNao
oDyTEGNp15UFz6xJjU6ISVviPK1G94bZ2lbuM70ADy0UoqK3oLWAWJ1dkSn8Toc8lJCDZ9RAmGhFd3ko3YrEFUQz1+6OWt25GrpU
pU9BH78D8JvUPhrG54/bY8B91TZ52LxnVFYwj9h3j6MLEbxvoECWSARDn0P/nIuvZfhGRFFYQre3uuIylo0avlKbz2rZ2CNXzz61
//by8x2gOLgZh/J8h/9YcVTEv+1/ASt4DkgzchFSAAAAAElFTkSuQmCC
]==],
    ic_bars = [==[
iVBORw0KGgoAAAANSUhEUgAAACgAAAAoCAMAAAC7IEhfAAABIFBMVEUAAAD///////////////////////////////8AAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADgwHFJAAAAYHRSTlMA6gbXNW9Rr4gAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABBzX69AAAA8klEQVR4
2pWU0RbEEAxESQj//8UryEprRXZOH6puZxCEYAmWgg+0oQApDxGYZgEqdsWSzNAGxiGkS3QDu+MdlGgaY+nf+7M7Ns9n9LYI/GdF
BrdoeKywDToc4VUzAZ+zngPkWoh6dH6BwkFItbBqUwIG8QSWKMXIYDoOEA/gdxodlLQDuBwnmK/geYx91Vb0EdRVs0FVnR2MLseq
wNYk4gNUc9rBqEHi19mVUMC4g1l1ucCrI53BjH4QdzB6QeU4N0X4BeIfIA0QIzpA2Y+IhzHiBQR71lU31qzpAqYyxCd5nmsWp5Fu
rNsB9E0xrgrdcOoDO2ULk1LIO1YAAAAASUVORK5CYII=
]==],
    ic_user = [==[
iVBORw0KGgoAAAANSUhEUgAAACgAAAAoCAMAAAC7IEhfAAABIFBMVEUAAAD///////////////////////////////8AAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADgwHFJAAAAYHRSTlMA6AfYcVEwjbMAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAOQ7ZgAAABPElEQVR4
2pWUjbKEIAiFDUR8/yfe+FGDzLn3NONuzddBECplCW7Zj67lQ4ZBI1GDb1Q4aJXxVmc6YMIxXibktvd07lriBr7pl6NyqJ6y8G6f
alhROAPlL20c1bAPP/e8g5eMShQzfICdtqBkjDhJeav+FeQj6OgCQ0p7sG5BSQYXafXZgFqeBcrS2xYssGIbXBtABhUlrfg07Sty
AJ2cklTsaFOJNJ/+4Bp4GXMpRcTdQjOtLkuGdgdURdQeTzMID2dIDyN1D9bt5ao2YSVnLAWvY4OmzppP9mu145WEYcRs/ohfmA8j
zDxjqTHI52E6hiO5Aqi9NsAwz+kVPfICa6x2mHYb8gC/Db0tCRyMO3zFtjaSS3oGD5aWuIJ4UACfn4i3Y4UB4nXU3CPxMTTSALW9
vmXttlr1pPIP/QAEVwpmG7v5UgAAAABJRU5ErkJggg==
]==],
    launcher = [==[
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
G73yP3IMnbaxqgBVAAAAAElFTkSuQmCC
]==],
    tgb_on = [==[
iVBORw0KGgoAAAANSUhEUgAAAHgAAAA9CAMAAABRL10/AAABIFBMVEUAkf7z9/4AAAABjPspKjQNdscrKS8bVokVVZQ7OzsoN0so
Nkqu4v8XSXVQsv4OZ64ITYbH5/4rKjNVVVUZNVIsLDVJq/iHy/2o2v4AVVUTZpgqVpMuMj0oLjsbN1JwxP0WcbgtMDwjRmc4qP2U
1P8aSXULgt4qLDctMj4sM0IAAH8A//8qKionOk0qNEYnLTsqKlUyMTcmPE8mNEYoQFooRWspZ5AKPG8WPmYJS40eUXwAbMcAv/8m
RFUpiNB/f39ivPwAAFUXLkUAPz8fP1ocVXEXXKIAXKwcY54VaqoAZswAf38Ae+QOov8/AAAjLkAnMT8oMD0qM0AnOmIkW38hWYku
XKIgdbkxkN4mnf9FndxHn+JbwP920f8AAAAAAACqBoHiAAAAYHRSTlP+/gD+9v6s/gsE/E38/f38/v7LA/6L/f79AwkMTU4N/fz6
//39Evxuzc8CAQY0ZiwGjBmK/xQMDP8K//8EFv4C/gMLBDASC///DAUC+vsE9jSprQ0O/wv6+v/7+v/7AADxwk2CAAADb0lEQVR4
2u2ZZ3PiMBCGJVmGWG64YSCmJPQQSO/JJdd77+3//42TC0lMMNhSjszc3DsDwwfQwxZLuyuApqssSegWJCUuAxKw/vv+EquWQ+0v
B/C04OBPvpM9B/PL8+Qzf8nyfPAaxVa6ObJLVJFRJyeXH23b7uW80ylmT4LpF+QuXs2LQABsEsAvTYGRNK35NE9MeXgDfcNimRrb
EKIlMkMFUCwZMCbld+eZjT8coYfJ4E30eIRXdSZmwG26cJqUYt42ZZqzCWAJHZikAQCzj0swSRS94sTIMYtlk8aWNbiCZsAZqjfU
reG1QF+B19HOis6OFVw4WwZQsXxFvmbxDtbZU7k5j0vJmk+eBEs1315mbhGmkUvJkhUDbyL573MD8qTFtT47FwhKSjAE6lYU5hC8
vm0ec3DdtFyaYcR5KV2CJTTa7bA/v3WYXoZOatcsljH73gyAkQEMNdXctiKwVDNXAbvBmbgQfrNHfpiB72iZcGS0lo0LWyp+EVos
lbs8BisZwfAePotcPeCIcGaDISwVctTLgL4clcPgi+xggVSR5YNzeY6Uhtml2R6SgIWqROA4gxnAdd1cQkCiYA5PlxjAUMSffLDH
Y3GLBazTowKcV2iImbnfDRZw0a7SrH6y2IcpqMDyOQquLB7cKtwRWPkP/ufBpTu12BpwncZMW+a9t8NwrxYWDG7gU+5DwmXgGiKu
0BhbG32dncx0HhecyjmgXSJXIWCwnBF+IUBrLq4gM9Rcen/DCgt6k6c/zQx2VSco9oK6epF5LeJBWN5atEVdYLlXt3u1cQuD3vOY
nO2JMr4SOWphEFprmwvpjsMO2XkgXbWpXN1TMUvxMZ4JgGgC4vBs2OnJrVcr0RTkcurD1cekLnI7xIvPQKQ3jzAHOe3+9ZOYKD71
QWUkc5CFdOQfdq8tTQ7YJC5ymji7HdI7mDpS5CPP2ztdkfTaY0fHRoprqOYQncPd9dmTTOIdJYyNyzS3ico8vxWEYuJWctE4xMMZ
E/r7aM8M0MGwnQVdmpJlSr1hE6dNXZp8NWCh9gjjYzFaJ6P8XwAtvncrWlM/xP2J+fzU65+PezlCdFFknvW9BnUlVEkURZX0u8ub
qDz33sl/0DZkE2OSZ9Jn/60QCWO8JW+jFNc/Y/Zg+Xk1x6+9L/tBALNd8d2Spq/1B+iYUTsIdqHfAAAAAElFTkSuQmCC
]==],
    tgb_off = [==[
iVBORw0KGgoAAAANSUhEUgAAAHgAAAA9CAMAAABRL10/AAABIFBMVEUXHirz9/4AAAAnM0QbJDEpNkcpKTw3OzsjKzkpNUYqN0jo
7PMECxcqNkgpMT6vs7svNElVVVXQ09lSWGMJER1zeYMsOUpcYm0PODkAVVWVmaHHytEAAH8mMkO3vMMYKzJjaXNwdHyPlZ4iLkCG
i5UAAFUYHjIYLEQrK0o0QVM+RFBBSVRNU12kqbIlLkIkMz0kMT8zM2YwRE1/f3+coasAPwAAf38jLj8lL0U0QVNVVQB/AH8AAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABFSrASAAAAYHRSTlP+/gD6/qwLBv5OzP7+i/78DwP+/f79a/wJA/7+AjL+Dfz9
/fz9Aw0NC1P8+/v8Ri1IBQ0C/wQCSDBiAwIAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABjHLDuAAADQUlEQVR4
2u2Z2VLjMBBFW2rZWmw58ZKd7GGHgQFm////GtkJCYEslkQx88CtSp5SPrlqqd3dArpbPc7pO4jvfQzswZbfzQdeKXTWuILXBVd/
cngpNfpLStksH9k7Dj4xWN4OkDGWrAQAQjAnGbYK5C7br8HmB7KNAmDS6ZOIGEVk1pkUMQADJwnDlsM36DeO743ZJLkdkS2NGomI
XdHMsIOQdveDL+j4FzKcRmSHoqmImQuaVbaVpCe9PeAuHas5LDKyR9nC2XTpWpvTssexVOy6Tw6of104mS7/L0N99yLQG3BINcIN
OaLc3TQg/tiQXzg253ZKjqol3MkCv7xxzM80iozUUMa8yF/TLXBIJeKA1FLm5fm14zNVtEhNtWJnMMz1KsxLcBgqlpPaygt3Muo/
fA3mtC2uiIWu3Beb4UvH9whPNuAnD8tz1fy9AvOuggWx0iL2sNwu34BQLrTZ0Zkd2G9n86VjnrZZi1iqVXhYbj7HGEVkC47cgwwY
mFUG89ECibXQHcxQ0rQEB9CwBzc8sogBc0jN1oKRPXgEzD3KqkvB7Gk2IQ6aFF5JpALnLuDc5yibXf3IA3HrAr71SZvS7OoLTIiT
hNeBAtp0OMXVSf4Ef4L/Z/A/OU4pdXgbV29knwRyV6bMS7dc3fFJmd+WufrGIchR7uN4bGKcDtVHv4+F7j6C6V4CNrMHzwrPQqBs
i5HZgz1qLqaG6bLYU0lmy818ij1dFXuUf5es88FlQFXellUXG9hxB+ARYfVcV5s609Zyx6/84KuC/sQ0T1bZy6dDRn3ON22qXff0
HjOBZZvKu5rVD/NAeC30cgqynvpoyD9kR8vtGQjnP7Fu/pr5+FU0fT3nMp1Mvw63H3t0a2o9sYfNvNic5uOTriwB93kmqnDnSNGQ
j+2wAXPv1Qz3/Hmht0aKJ/RMIzs4zczB5xzJcM/Y+LScZx6Y3/avCg+7ODwwoT+lTTVn2NjRL48aCRQeWB2aJd1/NZDScRuRQWd7
Sh9NO0XsHN3qVqJa0CPXP83AoBORN1bKQcSx44C8vIhR7TCkvaP3TstbJ1X6Xo/1hcfVk672FK9101b+6iGUgb8uqjdRannF907a
/ay/5Ts6cT2gsPYAAAAASUVORK5CYII=
]==],
    dd_b = [==[
iVBORw0KGgoAAAANSUhEUgAAAC4AAABYCAYAAACKwsXrAAAB4ElEQVR42u3bT04CMRgF8Ncy8k8IIS6IG9zpAdy59hB4Qi/hFTyA
7sSFceECIQgCrQuYZGKmM+20JSjvS2Zl55tfm0fdtECkSurNYVJvDqP1j9W4ddq7AYDp92Ico7/wefnq+lab/jb5eLsHgN7Z+Z1p
zNPjg9gbvAibrcV8+gIAzXb3wma86yREaHBaX7PJEgBanV7D5T3bCQgf9Pv42fhOo93RALCcz4zfGAwvK+OFK7gImy1ZS1YAoDbr
E5vxeZMomoCMgQYArRS0Utbj83oXxTOp2jTGDz/9jilCpSuenWlFNAAtto97Zb9pWnXpu3sY2YDUBVH03YJlhIikcgFd/R9c2bdF
+IiErWzes7uMxB+teHC9e2LDDzEmRTsMo0I44YQTTjjhhBNOOOGEE0444YQTTjjhhBNOOOGEE0444YQTTjjhhBNOOOGEE0444YQf
Dzx74Nbm4Pm+ynQoONoFJr8bRseS8bBxEd7LbopJ6Yp74cXuzH4AtFVUfO6f/VpvJQAVoleeSZYNrL7qQm+fsBFx2lXSRo4H4nXo
eFhlPG+mLo2FlBBSeqGLYvs/L+nZ4E11ENciq0zgYC6iuk4i9tXfaNXtD0bd/mAUq38tVmOlNp/r1fJVbdaTGP1/AG15xW0RMKro
AAAAAElFTkSuQmCC
]==],
    btn_b = [==[
iVBORw0KGgoAAAANSUhEUgAAAEoAAABuCAMAAAC3M3VjAAABIFBMVEUAkf4AAAAyr/8FFB4RPFgfcaYfoPgmluAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADfAClVAAAAYHRSTlP+AP8eWKb44AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAACggwJIAAAAvklEQVR4
2u3ZSw7DIBRDUYf89r/jThoKKlSE50FUXQ8DOnKmWMtA1nXklkYubdsUlRrZ99bX31Rq5zw7B10q9XIc3aM29T7UYL4s1ZJupbZU
Srqd0lJIqixlSZPJlkKdql6KSh9Lwd8rflHhUrmW4qWuWl4qOah0UZKhFhQUFBQUFBQUFBQUFBQUFBQUFBQU1F9SrufoZ763OwcF
48zhHF+Mk5BzqHLOZ85Rzzk1OgdQ5yzrHIutE7Z3WJ+f+1+5BQuFRIXaVAAAAABJRU5ErkJggg==
]==],
    brand = [==[
iVBORw0KGgoAAAANSUhEUgAAARIAAABNCAMAAABdRhuHAAABCGlDQ1BJQ0MgUHJvZmlsZQAAeJxjYGA8wQAELAYMDLl5JUVB7k4K
EZFRCuwPGBiBEAwSk4sLGHADoKpv1yBqL+viUYcLcKakFicD6Q9ArFIEtBxopAiQLZIOYWuA2EkQtg2IXV5SUAJkB4DYRSFBzkB2
CpCtkY7ETkJiJxcUgdT3ANk2uTmlyQh3M/Ck5oUGA2kOIJZhKGYIYnBncAL5H6IkfxEDg8VXBgbmCQixpJkMDNtbGRgkbiHEVBYw
MPC3MDBsO48QQ4RJQWJRIliIBYiZ0tIYGD4tZ2DgjWRgEL7AwMAVDQsIHG5TALvNnSEfCNMZchhSgSKeDHkMyQx6QJYRgwGDIYMZ
AKbWPz9HbOBQAAABIFBMVEUFChEFePUBDCgEEyz19/oKg/MPExnn6vABGEwAAQITdtQlKC1maW4SaMsyNTlFSE2GiY4OV6sJSZEE
bfRydXoCJ2iRlJnGyMtSVFkEI1QHN3ESZLY4PEOlqa4EChF4fILV19mztbg8QUZ9gYcDOohXW2KYnKMpedEDCA0cISgDHWZcYmgU
VJW2u8UETKadoacNQ3kWg9q8wsut1PnY2+MkhecADETd4+knaLIpg9sQXsclVZAPke8AACoKM10heudpboBpkLUAERcdIB8dYJMY
dLshQ3ohW6cgYZ0gadkic70skd4gm/NAPUFCR2BdYF5De8WeoZ+aye++wL8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
AAAAAAALQCm0AAAAYHRSTlP+//////////8E///////////////////////////T////////////Lv//////////////////////
////Bv////8r//////////////////////8AAAAAAAAAAAAAAADnMBaQAAAN2klEQVR42u2ciWLiOBKGjQXCaxtZGGMMtsMVIDS5
J2f37M7M3vf5/u+yVSX5IIEEk3RmN2l1h4BxQPr816GSwPhF3o6MD9yOCg5GxuPg4OAjI4HhH60jOfrQPDSVoxKSb0DKUADJL3cn
Yj5s75EJquRgLxrQGHtvYA4UkqNnMMDAmWqPkeRH31HkMZ5wJGsD38AkO6ieeDemY2w1m8dAnmzmuzGdrUjMikjeCxRA8oTdsI0+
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
AAAAAElFTkSuQmCC
]==],
}

local B64CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64LUT = {}
for i = 1, #B64CHARS do B64LUT[string.byte(B64CHARS, i)] = i - 1 end

local function b64decode(data)
    data = string.gsub(data, "[^%w%+/=]", "")
    local out, n = {}, 0
    for i = 1, #data, 4 do
        local a, b, c, d = string.byte(data, i, i + 3)
        local va, vb = B64LUT[a], B64LUT[b]
        local vc = c and B64LUT[c]
        local vd = d and B64LUT[d]
        local n24 = va * 262144 + vb * 4096 + (vc or 0) * 64 + (vd or 0)
        n += 1
        out[n] = string.char(math.floor(n24 / 65536) % 256)
        if vc then
            n += 1
            out[n] = string.char(math.floor(n24 / 256) % 256)
            if vd then
                n += 1
                out[n] = string.char(n24 % 256)
            end
        end
    end
    return table.concat(out)
end

if canAssets then
    pcall(function()
        if typeof(isfolder) ~= "function" or not isfolder(ASSET_DIR) then makefolder(ASSET_DIR) end
    end)
end
for name, data in pairs(ASSET_DATA) do
    totalImgs += 1
    if canAssets then
        local path = ASSET_DIR .. "/" .. name .. "_v5.png"
        local ok = pcall(function()
            if not isfile(path) then writefile(path, b64decode(data)) end
            imgs[name] = getcustomasset(path)
        end)
        if ok and imgs[name] then imgCount += 1 end
    end
end
end -- assets

----------------------------------------------------------------------
-- helpers
----------------------------------------------------------------------
local TweenService = game:GetService("TweenService")
local Stats = game:GetService("Stats")

local TS = isMobile and 14 or 13          -- body text
local TSS = TS - 2                        -- small text
local NH = isMobile and 44 or 38          -- nav item height
local HH = isMobile and 50 or 46          -- header height
local RT = isMobile and 58 or 50          -- toggle row with description
local RT0 = isMobile and 46 or 40         -- row without description
local RS = isMobile and 70 or 60          -- slider row
local RB = isMobile and 46 or 40          -- button / dropdown header

local PANEL = Color3.fromRGB(21, 22, 28)
local WHITE = Color3.new(1, 1, 1)

local refreshers = {}
local function refreshAll()
    for _, f in ipairs(refreshers) do f() end
end

local function corner(o, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = o
    return c
end

local function stroke(o, color, transp, thick)
    local s = Instance.new("UIStroke")
    s.Color = color or WHITE
    s.Transparency = transp or 0.88
    s.Thickness = thick or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = o
    return s
end

local function mkText(parent, str, size, color, align, bold)
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Text = str
    t.TextSize = size
    t.TextColor3 = color
    t.TextXAlignment = align or Enum.TextXAlignment.Left
    t.Font = bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
    t.Parent = parent
    return t
end

local function overlayButton(parent)
    local b = Instance.new("TextButton")
    b.BackgroundTransparency = 1
    b.Text = ""
    b.Size = UDim2.fromScale(1, 1)
    b.AutoButtonColor = false
    b.Parent = parent
    return b
end

-- skin: a sliced image from the pack. h = display height for 3-slice skins,
-- scale = SliceScale for panels, tint = ImageColor3.
local function sk(parent, key, h, scale, tint)
    local m = SKIN[key]
    local o
    if imgs[key] and m then
        o = Instance.new("ImageLabel")
        o.Image = imgs[key]
        -- Keep a solid dark backing under the skin image. Some executor/image
        -- loaders render the pack's semi-transparent pixels almost invisibly.
        -- The image remains on top; this only improves panel and row contrast.
        o.BackgroundColor3 = PANEL
        o.BackgroundTransparency = 0.08
        o.ScaleType = Enum.ScaleType.Slice
        if m[3] then o.SliceCenter = Rect.new(m[3], m[4], m[5], m[6]) end
        o.SliceScale = h and (h / m[2]) or (scale or 0.5)
        if tint then o.ImageColor3 = tint end
    else
        o = Instance.new("Frame")
        o.BackgroundColor3 = (key == "panel") and PANEL or ROW
        corner(o, h and math.floor(h / 3) or 14)
        stroke(o, WHITE, 0.9, 1)
    end
    o.BorderSizePixel = 0
    o.Parent = parent
    return o
end

local function setTint(o, color)
    if o:IsA("ImageLabel") then
        o.ImageColor3 = color
    elseif o:IsA("TextLabel") then
        o.TextColor3 = color
    elseif o:IsA("Frame") then
        o.BackgroundColor3 = color
    end
end

-- Ukrainian theme: accent colour + flag chip, applied to a few key elements
local UA_BLUE = Color3.fromRGB(0, 87, 183)
local UA_YELLOW = Color3.fromRGB(255, 213, 0)
local function isUA() return cfg.lang == "Українська" end
local THEMED = {}
local function themed(ctrl, prop, default)
    if not ctrl then return ctrl end
    THEMED[#THEMED + 1] = { ctrl = ctrl, prop = prop, default = default }
    return ctrl
end
local function flagChip(parent, w, h)
    local f = Instance.new("Frame")
    f.Size = UDim2.fromOffset(w, h)
    f.BackgroundColor3 = UA_BLUE
    f.BorderSizePixel = 0
    corner(f, math.max(2, math.floor(h / 6)))
    stroke(f, Color3.new(0, 0, 0), 0.8, 1)
    local bottom = Instance.new("Frame")
    bottom.Size = UDim2.new(1, 0, 0.5, 0)
    bottom.Position = UDim2.new(0, 0, 0.5, 0)
    bottom.BackgroundColor3 = UA_YELLOW
    bottom.BorderSizePixel = 0
    bottom.ZIndex = f.ZIndex
    bottom.Parent = f
    local c2 = Instance.new("UICorner")
    c2.CornerRadius = UDim.new(0, math.max(2, math.floor(h / 6)))
    c2.Parent = bottom
    f.Parent = parent
    return f
end
local FLAGS = {}
local function applyTheme()
    local on = isUA()
    for _, t in ipairs(THEMED) do
        if t.ctrl.Parent then
            t.ctrl[t.prop] = on and UA_BLUE or t.default
        end
    end
    for _, f in ipairs(FLAGS) do
        if f.Parent then f.Visible = on end
    end
end

-- glyph / image icon, with a letter fallback when images are unavailable
local function icon(parent, key, size, letter)
    if imgs[key] then
        local im = Instance.new("ImageLabel")
        im.BackgroundTransparency = 1
        im.Image = imgs[key]
        im.ScaleType = Enum.ScaleType.Fit
        im.Size = UDim2.fromOffset(size, size)
        im.Parent = parent
        return im
    end
    local l = mkText(parent, letter or "?", math.floor(size * 0.8), TXT, Enum.TextXAlignment.Center, true)
    l.Size = UDim2.fromOffset(size, size)
    return l
end

----------------------------------------------------------------------
-- window
----------------------------------------------------------------------
local vp = (Workspace.CurrentCamera and Workspace.CurrentCamera.ViewportSize) or Vector2.new(1000, 700)
local winW = math.clamp(vp.X - 24, 300, isMobile and 560 or 640)
local winH = math.clamp(vp.Y - (isMobile and 40 or 140), 250, isMobile and 360 or 410)
local compact = winW < 480
local sbW = compact and 62 or 138

local win = sk(gui, "panel", nil, 0.55, Color3.fromRGB(190, 190, 200))
win.Name = "Window"
win.AnchorPoint = Vector2.new(0.5, 0.5)
win.Position = UDim2.fromScale(0.5, 0.5)
win.Size = UDim2.fromOffset(winW, winH)

local winScale = Instance.new("UIScale")
winScale.Scale = cfg.uiScale
winScale.Parent = win

-- header
local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, HH)
header.BackgroundTransparency = 1
header.Parent = win

local logoW
if imgs.brand then
    local bh = HH - 14
    local brand = Instance.new("ImageLabel")
    brand.BackgroundTransparency = 1
    brand.Image = imgs.brand
    brand.ScaleType = Enum.ScaleType.Fit
    brand.Size = UDim2.fromOffset(math.floor(bh * SKIN.brand[1] / SKIN.brand[2]), bh)
    brand.Position = UDim2.fromOffset(14, 7)
    brand.Parent = header
    logoW = brand.Size.X.Offset + 4
else
    local logoH = HH - 20
    local logo = icon(header, "logo_r", logoH, "R")
    if imgs.logo_r and SKIN.logo_r then
        logo.Size = UDim2.fromOffset(math.floor(logoH * SKIN.logo_r[1] / SKIN.logo_r[2]), logoH)
    end
    logo.Position = UDim2.fromOffset(16, 10)
    logoW = logo.Size.X.Offset

    local title = mkText(header, '<b>ROPI</b> <font color="rgb(150,153,165)">HUB</font>', TS + 4, TXT,
        Enum.TextXAlignment.Left, true)
    title.RichText = true
    title.Position = UDim2.fromOffset(16 + logoW + 8, 0)
    title.Size = UDim2.fromOffset(110, HH)
    logoW = logoW + 118
end

local headerFlag = flagChip(header, isMobile and 26 or 22, isMobile and 17 or 14)
headerFlag.Position = UDim2.fromOffset(16 + logoW, (HH - headerFlag.Size.Y.Offset) / 2)
headerFlag.Visible = false
FLAGS[#FLAGS + 1] = headerFlag

-- window controls drawn as plain shapes (like the reference: minimise, maximise, close)
local function winCtl(kind, xOff)
    local b = Instance.new("TextButton")
    b.BackgroundTransparency = 1
    b.Text = ""
    b.AutoButtonColor = false
    b.AnchorPoint = Vector2.new(1, 0.5)
    b.Position = UDim2.new(1, xOff, 0.5, 0)
    b.Size = UDim2.fromOffset(isMobile and 38 or 30, isMobile and 38 or 30)
    b.Parent = header
    local function bar(w, h, rot)
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Position = UDim2.fromScale(0.5, 0.5)
        f.Size = UDim2.fromOffset(w, h)
        f.BackgroundColor3 = TXT
        f.BackgroundTransparency = 0.1
        f.BorderSizePixel = 0
        f.Rotation = rot or 0
        f.Parent = b
        return f
    end
    corner(b, isMobile and 19 or 15)
    if kind == "min" then
        bar(14, 2)
    elseif kind == "max" then
        local f = bar(12, 12)
        f.BackgroundTransparency = 1
        corner(f, 4)
        stroke(f, TXT, 0.1, 2)
    else
        bar(18, 2, 45)
        bar(18, 2, -45)
    end
    return b
end
local closeBtn = winCtl("close", -8)
local maxBtn = winCtl("max", isMobile and -46 or -38)
local minBtn = winCtl("min", isMobile and -84 or -68)

local headLine = Instance.new("Frame")
headLine.Position = UDim2.new(0, 12, 0, HH)
headLine.Size = UDim2.new(1, -24, 0, 1)
headLine.BackgroundColor3 = WHITE
headLine.BackgroundTransparency = 0.93
headLine.BorderSizePixel = 0
headLine.Parent = win

-- drag the window by the header
do
    local dragging, startPos, startWin = false, nil, nil
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startPos = input.Position
            startWin = win.Position
        end
    end)
    connect(UIS.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - startPos
            win.Position = UDim2.new(startWin.X.Scale, startWin.X.Offset + delta.X,
                startWin.Y.Scale, startWin.Y.Offset + delta.Y)
        end
    end)
    connect(UIS.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- sidebar
local sidebar = sk(win, "panel", nil, 0.42, Color3.fromRGB(205, 205, 215))
sidebar.Position = UDim2.fromOffset(10, HH + 6)
sidebar.Size = UDim2.new(0, sbW, 1, -(HH + 16))

local navList = Instance.new("ScrollingFrame")
navList.BackgroundTransparency = 1
navList.BorderSizePixel = 0
navList.ScrollBarThickness = 0
navList.CanvasSize = UDim2.new()
navList.AutomaticCanvasSize = Enum.AutomaticSize.Y
navList.Position = UDim2.fromOffset(6, 10)
navList.Size = UDim2.new(1, -12, 1, -46)
navList.Parent = sidebar
do
    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 6)
    lay.Parent = navList
end

local ver = mkText(sidebar, compact and "v11" or "ROPI HUB v11", TSS - 1, DIM, Enum.TextXAlignment.Center, false)
ver.AnchorPoint = Vector2.new(0, 1)
ver.Position = UDim2.new(0, 0, 1, -10)
ver.Size = UDim2.new(1, 0, 0, 16)

-- content panel
local content = sk(win, "panel", nil, 0.42, Color3.fromRGB(215, 215, 225))
content.Position = UDim2.fromOffset(sbW + 20, HH + 6)
content.Size = UDim2.new(1, -(sbW + 30), 1, -(HH + 16))

local pages, navItems = {}, {}
local L = {
    ["ESP highlight"] = "Підсвітка ESP", ["Highlight"] = "Підсвітка", ["Fill transparency"] = "Прозорість заливки",
    ["Method"] = "Метод", ["Imitation"] = "Імітація", ["Hook"] = "Хук", ["Snap speed"] = "Швидкість наведення",
    ["Hook method (old)"] = "Метод через хук (старий)", ["Other weapons (need the hook)"] = "Інша зброя (потрібен хук)",
    ["Hits the closest enemy without you aiming"] = "Влучає в найближчого ворога без вашого прицілювання",
    ["Shoots when the shot will hit"] = "Стріляє, коли постріл влучить",
    ["Home"] = "Головна",
    ["Aim"] = "Приціл",
    ["Silent"] = "Сайлент",
    ["ESP"] = "ESP",
    ["Visuals"] = "Візуали",
    ["Move"] = "Рух",
    ["Misc"] = "Інше",
    ["Info"] = "Інфо",
    ["Welcome to ROPI HUB!"] = "Ласкаво просимо до ROPI HUB!",
    ["Enjoy your experience!"] = "Насолоджуйтесь грою!",
    ["Online"] = "Онлайн",
    ["Quick toggles"] = "Швидкі перемикачі",
    ["Aim assist"] = "Автоприціл",
    ["Silent aim"] = "Сайлент-аїм",
    ["Auto fire"] = "Автовогонь",
    ["Radar"] = "Радар",
    ["Knife aura"] = "Аура ножа",
    ["Grenade aim"] = "Приціл гранати",
    ["Bunny hop"] = "Банні-хоп",
    ["Highlights enemies, flags and builds"] = "Підсвічує ворогів, прапори та споруди",
    ["Camera lock on the closest enemy"] = "Камера наводиться на найближчого ворога",
    ["Redirects your shots to the closest enemy"] = "Перенаправляє постріли на найближчого ворога",
    ["Fires while aiming at an enemy"] = "Стріляє, поки приціл на ворозі",
    ["Shoots when a hit is guaranteed"] = "Стріляє, коли влучання гарантоване",
    ["Enemies around you, top = where you look"] = "Вороги навколо вас, верх = напрямок погляду",
    ["Slashes enemies within reach"] = "Атакує ворогів у межах досяжності",
    ["Throws onto the closest enemy"] = "Кидає в найближчого ворога",
    ["Keeps jumping while you move and hold jump"] = "Продовжує стрибати, поки ви рухаєтесь і тримаєте стрибок",
    ["mouse1click is not available here"] = "mouse1click недоступний у цьому executor",
    ["360 mode"] = "Режим 360°",
    ["Targets in every direction"] = "Цілі з будь-якого напрямку",
    ["Priority"] = "Пріоритет",
    ["Switch to closer enemy"] = "Перемикатись на ближчого ворога",
    ["Re-targets when someone gets closer"] = "Перенаводиться, коли хтось підходить ближче",
    ["Mode"] = "Режим",
    ["Aim at"] = "Ціль наведення",
    ["Presets"] = "Пресети",
    ["Legit"] = "Легіт",
    ["Balanced"] = "Збалансований",
    ["Strong"] = "Сильний",
    ["Conditions"] = "Умови",
    ["Wall check"] = "Перевірка стін",
    ["Skips targets behind walls"] = "Пропускає цілі за стінами",
    ["Skips a hit point with a wall in the way"] = "Пропускає точку влучання, якщо на шляху стіна",
    ["Ignore teammates"] = "Ігнорувати союзників",
    ["Only with a gun"] = "Лише зі зброєю в руках",
    ["Works when a gun is equipped"] = "Працює, коли в руках зброя",
    ["Compensate smoothing lag"] = "Компенсація згладжування",
    ["Aims ahead so smoothing never trails"] = "Наводиться наперед, щоб згладжування не відставало",
    ["Multi-point"] = "Багато точок",
    ["Any visible spot of the head or body"] = "Будь-яка видима точка голови чи тіла",
    ["Tuning"] = "Налаштування",
    ["Smoothing"] = "Згладжування",
    ["Max distance"] = "Макс. дистанція",
    ["Search angle (360 off)"] = "Кут пошуку (без 360)",
    ["Keep lock behind cover"] = "Утримувати ціль за укриттям",
    ["Lead (moving targets)"] = "Випередження (рухомі цілі)",
    ["Bullet speed (0 = instant)"] = "Швидкість кулі (0 = миттєво)",
    ["Controls"] = "Керування",
    ["On-screen buttons"] = "Кнопки на екрані",
    ["AIM and NEXT buttons for phones"] = "Кнопки AIM і NEXT для телефонів",
    ["Status text"] = "Текст статусу",
    ["Shows lock state at the top"] = "Показує стан наведення зверху",
    ["Triggerbot"] = "Тригербот",
    ["Reaction delay"] = "Затримка реакції",
    ["Rotates the camera to the target"] = "Повертає камеру на ціль",
    ["Hit zone"] = "Зона влучання",
    ["Hit chance"] = "Шанс влучання",
    ["Accuracy"] = "Точність",
    ["Verify the hit"] = "Перевіряти влучання",
    ["Runs the game's own bullet trace first"] = "Спочатку перевіряє власною трасою гри",
    ["Cancel spread"] = "Скасувати розкид",
    ["Corrects the random bullet spread"] = "Компенсує випадковий розкид куль",
    ["Latency lead"] = "Випередження за пінгом",
    ["Aims ahead by ping + interpolation"] = "Наводиться наперед з урахуванням пінгу",
    ["Lead strength"] = "Сила випередження",
    ["Automation"] = "Автоматизація",
    ["Auto fire delay"] = "Затримка автовогню",
    ["Auto reload"] = "Автоперезарядка",
    ["Reloads an empty magazine"] = "Перезаряджає порожній магазин",
    ["Smart reload"] = "Розумна перезарядка",
    ["Also reloads below 60% when no enemy is near"] = "Також перезаряджає нижче 60%, якщо ворогів немає поруч",
    ["Diagnostics"] = "Діагностика",
    ["Run silent aim self-test"] = "Запустити самоперевірку сайлент-аїму",
    ["Other weapons"] = "Інша зброя",
    ["Knife reach"] = "Дальність ножа",
    ["Knife throw aim"] = "Приціл кидка ножа",
    ["Throws at the closest enemy"] = "Кидає в найближчого ворога",
    ["Turret aim"] = "Приціл турелі",
    ["Mounted gun follows the closest enemy"] = "Встановлена гармата наводиться на найближчого ворога",
    ["Players"] = "Гравці",
    ["ESP master switch"] = "Головний перемикач ESP",
    ["Chams"] = "Кольорові контури",
    ["Outline and fill through walls"] = "Контур і заливка крізь стіни",
    ["Names"] = "Імена",
    ["Health"] = "Здоров'я",
    ["Health (coloured)"] = "Здоров'я (кольорове)",
    ["Coloured by remaining health"] = "Колір залежить від здоров'я",
    ["Held weapon"] = "Зброя в руках",
    ["Distance"] = "Дистанція",
    ["Show teammates"] = "Показувати союзників",
    ["ESP range"] = "Дальність ESP",
    ["World"] = "Світ",
    ["Flags and bases"] = "Прапори та бази",
    ["Turrets and mortars"] = "Турелі та міномети",
    ["Overlays"] = "Накладки",
    ["Radar range"] = "Дальність радара",
    ["No scope overlay"] = "Без накладки прицілу",
    ["Hides the black scope screen"] = "Приховує чорний екран прицілу",
    ["No screen effects"] = "Без ефектів екрану",
    ["Turns off blur and colour filters"] = "Вимикає розмиття та кольорові фільтри",
    ["Graphics"] = "Графіка",
    ["Potato graphics"] = "Картопляна графіка",
    ["Flattens textures and meshes to a plain colour to cut lag"] = "Робить текстури та моделі суцільним кольором, щоб зменшити лаги",
    ["Camera"] = "Камера",
    ["FOV changer"] = "Зміна FOV",
    ["Field of view"] = "Поле зору",
    ["Light"] = "Освітлення",
    ["Fullbright"] = "Повна яскравість",
    ["Removes shadows and darkness"] = "Прибирає тіні й темряву",
    ["No fog"] = "Без туману",
    ["Speed and jump"] = "Швидкість і стрибок",
    ["Speed bonus"] = "Бонус швидкості",
    ["A little extra on top of your speed"] = "Трохи додаткової швидкості",
    ["Jump bonus"] = "Бонус стрибка",
    ["A little extra jump height"] = "Трохи додаткової висоти стрибка",
    ["Hopping"] = "Стрибки",
    ["The server runs a movement check, so speed and jump bonuses stay small and there is no fly or teleport."] = "Сервер перевіряє рух, тому бонуси швидкості й стрибка невеликі, а польоту чи телепорту немає.",
    ["The server checks movement, keep bonuses small"] = "Сервер перевіряє рух, тримайте бонуси невеликими",
    ["Menu"] = "Меню",
    ["Menu size"] = "Розмір меню",
    ["Interface"] = "Інтерфейс",
    ["Interface language"] = "Мова інтерфейсу",
    ["General"] = "Загальне",
    ["Anti-AFK"] = "Анти-АФК",
    ["Prevents idle kick"] = "Запобігає кіку за бездіяльність",
    ["Settings are saved automatically between sessions."] = "Налаштування зберігаються автоматично між сесіями.",
    ["This executor cannot save files; settings reset on rejoin."] = "Цей executor не вміє зберігати файли; налаштування скидаються після перезаходу.",
    ["Reset all settings"] = "Скинути всі налаштування",
    ["Unload script"] = "Вивантажити скрипт",
    ["Settings reset"] = "Налаштування скинуто",
    ["Defaults restored"] = "Відновлено типові значення",
    ["About"] = "Про скрипт",
    ["Live"] = "Наживо",
    ["Open / close menu"] = "Відкрити / закрити меню",
    ["Hold to aim"] = "Утримувати для прицілювання",
    ["Aim on/off (Toggle mode)"] = "Приціл увімк/вимк (режим Toggle)",
    ["Next target"] = "Наступна ціль",
    ["Panic: unload"] = "Паніка: вивантажити",
    ["Version"] = "Версія",
    ["Skins"] = "Скіни",
    ["Config"] = "Конфіг",
    ["Movement guard is enabled on the server, so there is no speed, fly or teleport."] = "На сервері увімкнено перевірку руху, тому немає швидкості, польоту чи телепорту.",
    ["Auto"] = "Авто",
    ["Head"] = "Голова",
    ["Body"] = "Тіло",
    ["Crosshair"] = "Приціл",
    ["UpperTorso"] = "Торс",
    ["HumanoidRootPart"] = "Корпус",
    ["Hold"] = "Утримувати",
    ["Toggle"] = "Перемикач",
    ["Always"] = "Завжди",
}
local I18N = {}
local function tr(str)
    if str and isUA() and L[str] then return L[str] end
    return str
end
local function trackLabel(ctrl, key, fmt)
    if ctrl and key then I18N[#I18N + 1] = { ctrl = ctrl, key = key, fmt = fmt } end
    return ctrl
end
local function retranslateAll()
    for _, e in ipairs(I18N) do
        if e.ctrl.Parent then
            e.ctrl.Text = e.fmt and e.fmt(e.key) or tr(e.key)
        end
    end
end

local NAV = {
    { "Home", "ic_home", "H" },
    { "Aim", "ic_aim", "A" },
    { "Silent", "ic_bars", "S" },
    { "ESP", "ic_esp", "E" },
    { "Visuals", "ic_eye", "V" },
    { "Move", "ic_user", "M" },
    { "Misc", "ic_gear", "G" },
    { "Info", "ic_info", "i" },
}

local function showTab(name)
    for n, p in pairs(pages) do p.Visible = (n == name) end
    for n, it in pairs(navItems) do
        local on = (n == name)
        it.pill.Visible = on
        it.label.TextColor3 = on and TXT or DIM
        setTint(it.icon, on and WHITE or Color3.fromRGB(150, 153, 165))
    end
end

for _, def in ipairs(NAV) do
    local name, iconKey, letter = def[1], def[2], def[3]

    local item = Instance.new("Frame")
    item.Size = UDim2.new(1, 0, 0, NH)
    item.BackgroundTransparency = 1
    item.Parent = navList

    local pill = sk(item, "nav_pill", NH)
    pill.Size = UDim2.fromScale(1, 1)
    pill.Visible = false
    if pill:IsA("ImageLabel") then themed(pill, "ImageColor3", WHITE) end

    local isz = NH - 16
    local ic = icon(item, iconKey, isz, letter)
    ic.Position = compact and UDim2.new(0.5, -isz / 2, 0.5, -isz / 2) or UDim2.new(0, 14, 0.5, -isz / 2)

    local lbl = mkText(item, tr(name), TS, DIM, Enum.TextXAlignment.Left, true)
    lbl.Position = UDim2.fromOffset(14 + isz + 10, 0)
    lbl.Size = UDim2.new(1, -(14 + isz + 12), 1, 0)
    lbl.Visible = not compact
    trackLabel(lbl, name)

    navItems[name] = { pill = pill, icon = ic, label = lbl }
    overlayButton(item).Activated:Connect(function() showTab(name) end)

    local p = Instance.new("ScrollingFrame")
    p.Size = UDim2.new(1, -10, 1, -12)
    p.Position = UDim2.fromOffset(5, 6)
    p.BackgroundTransparency = 1
    p.BorderSizePixel = 0
    p.ScrollBarThickness = isMobile and 4 or 3
    p.ScrollBarImageColor3 = Color3.fromRGB(110, 113, 128)
    p.CanvasSize = UDim2.new()
    p.AutomaticCanvasSize = Enum.AutomaticSize.Y
    p.Visible = false
    p.Parent = content
    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 6)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Parent = p
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 6)
    pad.PaddingBottom = UDim.new(0, 8)
    pad.PaddingLeft = UDim.new(0, 6)
    pad.PaddingRight = UDim.new(0, 10)
    pad.Parent = p
    pages[name] = p
end

-- minimise / restore / close
local collapsed = false
local function setCollapsed(v)
    collapsed = v
    sidebar.Visible = not v
    content.Visible = not v
    headLine.Visible = not v
    win.Size = UDim2.fromOffset(winW, v and (HH + 8) or winH)
end
minBtn.Activated:Connect(function() setCollapsed(true) end)
maxBtn.Activated:Connect(function() setCollapsed(false) end)

----------------------------------------------------------------------
-- notifications (top right)
----------------------------------------------------------------------
local toastHost = Instance.new("Frame")
toastHost.BackgroundTransparency = 1
toastHost.AnchorPoint = Vector2.new(1, 0)
toastHost.Position = UDim2.new(1, -12, 0, isMobile and 58 or 52)
toastHost.Size = UDim2.fromOffset(isMobile and 260 or 280, 300)
toastHost.Parent = gui
do
    local lay = Instance.new("UIListLayout")
    lay.Padding = UDim.new(0, 6)
    lay.HorizontalAlignment = Enum.HorizontalAlignment.Right
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Parent = toastHost
end

local TOAST = {
    ok = { "toast_ok", "ti_ok" },
    info = { "toast_info", "ti_info" },
    warn = { "toast_warn", "ti_warn" },
    err = { "toast_err", "ti_err" },
}

local function notify(kind, head, msg, secs)
    local k = TOAST[kind] or TOAST.info
    local th = isMobile and 58 or 54
    local card = sk(toastHost, k[1], th)
    card.Size = UDim2.new(1, 0, 0, th)

    local ic = icon(card, k[2], 28, "!")
    ic.Position = UDim2.fromOffset(12, (th - 28) / 2)
    local h = mkText(card, head, TS, TXT, Enum.TextXAlignment.Left, true)
    h.Position = UDim2.fromOffset(50, 8)
    h.Size = UDim2.new(1, -60, 0, 18)
    local m = mkText(card, msg or "", TSS, DIM, Enum.TextXAlignment.Left, false)
    m.Position = UDim2.fromOffset(50, 28)
    m.Size = UDim2.new(1, -60, 0, 16)
    m.TextTruncate = Enum.TextTruncate.AtEnd

    task.delay(secs or 2.8, function()
        if card and card.Parent then card:Destroy() end
    end)
end

X.notify = notify

----------------------------------------------------------------------
-- components
----------------------------------------------------------------------
local order = 0
local function nextOrder()
    order += 1
    return order
end


local function addSection(page, str)
    local t = mkText(page, "  " .. string.upper(tr(str)), TSS - 1, DIM, Enum.TextXAlignment.Left, true)
    t.Size = UDim2.new(1, 0, 0, 20)
    t.LayoutOrder = nextOrder()
    trackLabel(t, str, function(k) return "  " .. string.upper(tr(k)) end)
end

local function addNote(page, str, h)
    local t = mkText(page, "  " .. tr(str), TSS, DIM, Enum.TextXAlignment.Left, false)
    t.Size = UDim2.new(1, 0, 0, h or (isMobile and 44 or 34))
    t.TextWrapped = true
    t.TextYAlignment = Enum.TextYAlignment.Top
    t.LayoutOrder = nextOrder()
    trackLabel(t, str, function(k) return "  " .. tr(k) end)
end

-- pill switch built from the pack's toggle images
local function makeSwitch(parent)
    local k = isMobile and 0.5 or 0.44
    local W, H = 114 * k, 63 * k
    local holder = Instance.new("Frame")
    holder.BackgroundTransparency = 1
    holder.AnchorPoint = Vector2.new(1, 0.5)
    holder.Position = UDim2.new(1, -14, 0.5, 0)
    holder.Size = UDim2.fromOffset(W, H)
    holder.Parent = parent

    if imgs.tgb_on and imgs.tgb_off then
        local off = Instance.new("ImageLabel")
        off.BackgroundTransparency = 1
        off.Image = imgs.tgb_off
        off.Size = UDim2.fromOffset(W, H)
        off.Parent = holder
        local on = Instance.new("ImageLabel")
        on.BackgroundTransparency = 1
        on.Image = imgs.tgb_on
        on.Size = UDim2.fromOffset(W, H)
        on.Parent = holder
        return function(state)
            off.Visible = not state
            on.Visible = state
        end
    elseif imgs.tg_off and imgs.tg_on then
        local off = Instance.new("ImageLabel")
        off.BackgroundTransparency = 1
        off.Image = imgs.tg_off
        off.Size = UDim2.fromOffset(114 * k, 63 * k)
        off.Parent = holder
        local on = Instance.new("ImageLabel")
        on.BackgroundTransparency = 1
        on.Image = imgs.tg_on
        on.Size = UDim2.fromOffset(119 * k, 87 * k)
        on.Position = UDim2.fromOffset(-2.5 * k, -12 * k)
        on.Parent = holder
        themed(on, "ImageColor3", WHITE)
        return function(state)
            off.Visible = not state
            on.Visible = state
        end
    end

    -- fallback without images
    local track = Instance.new("Frame")
    track.Size = UDim2.fromScale(1, 1)
    track.BorderSizePixel = 0
    corner(track, H / 2)
    stroke(track, WHITE, 0.85, 1)
    track.Parent = holder
    local knob = Instance.new("Frame")
    knob.AnchorPoint = Vector2.new(0, 0.5)
    knob.Size = UDim2.fromOffset(H - 6, H - 6)
    knob.BorderSizePixel = 0
    corner(knob, (H - 6) / 2)
    knob.Parent = track
    return function(state)
        track.BackgroundColor3 = state and Color3.fromRGB(78, 81, 98) or Color3.fromRGB(30, 31, 38)
        knob.BackgroundColor3 = state and WHITE or Color3.fromRGB(185, 188, 198)
        knob.Position = state and UDim2.new(1, -(H - 3), 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
    end
end

local function addToggle(page, label, desc, key, cb)
    local h = desc and RT or RT0
    local row = sk(page, "row", h)
    row.Size = UDim2.new(1, 0, 0, h)
    row.LayoutOrder = nextOrder()

    local t = mkText(row, tr(label), TS, TXT, Enum.TextXAlignment.Left, true)
    t.Position = UDim2.fromOffset(14, desc and (isMobile and 8 or 6) or 0)
    t.Size = UDim2.new(1, -96, 0, desc and 22 or h)
    trackLabel(t, label)
    if desc then
        local d = mkText(row, tr(desc), TSS, DIM, Enum.TextXAlignment.Left, false)
        d.Position = UDim2.fromOffset(14, isMobile and 30 or 26)
        d.Size = UDim2.new(1, -96, 0, 16)
        d.TextTruncate = Enum.TextTruncate.AtEnd
        trackLabel(d, desc)
    end

    local set = makeSwitch(row)
    local function refresh() set(cfg[key]) end
    refreshers[#refreshers + 1] = refresh

    overlayButton(row).Activated:Connect(function()
        cfg[key] = not cfg[key]
        markDirty()
        refreshAll()
        if cb then cb(cfg[key]) end
    end)
    refresh()
end

local function addSlider(page, label, key, min, max, step, fmt, cb)
    local row = sk(page, "row", RS)
    row.Size = UDim2.new(1, 0, 0, RS)
    row.LayoutOrder = nextOrder()

    local t = mkText(row, tr(label), TS, TXT, Enum.TextXAlignment.Left, true)
    t.Position = UDim2.fromOffset(14, 8)
    t.Size = UDim2.new(1, -110, 0, 22)
    trackLabel(t, label)

    local chipW = isMobile and 78 or 70
    local chip = sk(row, "row", 24, nil, Color3.fromRGB(120, 120, 130))
    chip.AnchorPoint = Vector2.new(1, 0)
    chip.Position = UDim2.new(1, -12, 0, 8)
    chip.Size = UDim2.fromOffset(chipW, 24)
    local v = mkText(chip, "", TSS + 1, TXT, Enum.TextXAlignment.Center, true)
    v.Size = UDim2.fromScale(1, 1)

    local barH = isMobile and 14 or 12
    local track = sk(row, "track", barH)
    track.Position = UDim2.new(0, 14, 0, RS - barH - 12)
    track.Size = UDim2.new(1, -28, 0, barH)

    local fillH = barH - 4
    local fill = sk(track, "fill", fillH)
    fill.Position = UDim2.new(0, 2, 0.5, -fillH / 2)
    if fill:IsA("ImageLabel") then themed(fill, "ImageColor3", WHITE) end

    local knob = Instance.new("Frame")
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    local ks = isMobile and 22 or 18
    knob.Size = UDim2.fromOffset(ks, ks)
    knob.BackgroundColor3 = Color3.fromRGB(236, 237, 242)
    knob.BorderSizePixel = 0
    corner(knob, ks / 2)
    stroke(knob, Color3.fromRGB(10, 10, 13), 0, 3)
    knob.ZIndex = 3
    knob.Parent = track

    local function refresh()
        local rel = math.clamp((cfg[key] - min) / (max - min), 0, 1)
        fill.Visible = rel > 0.05
        fill.Size = UDim2.new(math.max(rel, 0.05), -4, 0, fillH)
        knob.Position = UDim2.new(rel, 0, 0.5, 0)
        v.Text = fmt and fmt(cfg[key]) or tostring(cfg[key])
    end
    refreshers[#refreshers + 1] = refresh

    local hit = Instance.new("TextButton")
    hit.BackgroundTransparency = 1
    hit.Text = ""
    hit.Position = UDim2.new(0, 6, 0, RS - 40)
    hit.Size = UDim2.new(1, -12, 0, 40)
    hit.Parent = row

    local dragging = false
    local function setFromX(x)
        local rel = math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        local val = min + rel * (max - min)
        val = math.floor(val / step + 0.5) * step
        cfg[key] = math.floor(val * 1000 + 0.5) / 1000
        markDirty()
        refresh()
        if cb then cb(cfg[key]) end
    end
    hit.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            page.ScrollingEnabled = false -- do not scroll the page while sliding
            setFromX(input.Position.X)
        end
    end)
    connect(UIS.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            setFromX(input.Position.X)
        end
    end)
    connect(UIS.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            if dragging then page.ScrollingEnabled = true end
            dragging = false
        end
    end)
    refresh()
end

local function addDropdown(page, label, key, options, cb)
    local box = Instance.new("Frame")
    box.Size = UDim2.new(1, 0, 0, RB)
    box.AutomaticSize = Enum.AutomaticSize.Y
    box.BackgroundTransparency = 1
    box.LayoutOrder = nextOrder()
    box.Parent = page
    do
        local lay = Instance.new("UIListLayout")
        lay.Padding = UDim.new(0, 4)
        lay.SortOrder = Enum.SortOrder.LayoutOrder
        lay.Parent = box
    end

    local head = sk(box, imgs.dd_b and "dd_b" or "row", RB)
    head.Size = UDim2.new(1, 0, 0, RB)
    head.LayoutOrder = 1
    local l = mkText(head, tr(label), TS, DIM, Enum.TextXAlignment.Left, true)
    l.Position = UDim2.fromOffset(14, 0)
    l.Size = UDim2.new(0.5, -14, 1, 0)
    trackLabel(l, label)
    local val = mkText(head, "", TS, TXT, Enum.TextXAlignment.Right, true)
    val.Position = UDim2.new(0.4, 0, 0, 0)
    val.Size = UDim2.new(0.6, -40, 1, 0)
    local chev = icon(head, "chev", 16, "v")
    chev.AnchorPoint = Vector2.new(1, 0.5)
    chev.Position = UDim2.new(1, -14, 0.5, 0)
    setTint(chev, TXT)

    local list = sk(box, "panel", nil, 0.3, Color3.fromRGB(150, 150, 160))
    list.Size = UDim2.new(1, 0, 0, 0)
    list.AutomaticSize = Enum.AutomaticSize.Y
    list.LayoutOrder = 2
    list.Visible = false
    do
        local lay = Instance.new("UIListLayout")
        lay.Padding = UDim.new(0, 3)
        lay.Parent = list
        local pad = Instance.new("UIPadding")
        pad.PaddingTop = UDim.new(0, 8)
        pad.PaddingBottom = UDim.new(0, 8)
        pad.PaddingLeft = UDim.new(0, 8)
        pad.PaddingRight = UDim.new(0, 8)
        pad.Parent = list
    end

    local optH = isMobile and 38 or 32
    local opts = {}
    local function refresh()
        val.Text = tr(tostring(cfg[key]))
        for opt, o in pairs(opts) do
            local sel = (opt == cfg[key])
            o.hl.Visible = sel
            o.label.TextColor3 = sel and TXT or DIM
        end
    end
    refreshers[#refreshers + 1] = refresh

    for _, opt in ipairs(options) do
        local f = Instance.new("Frame")
        f.Size = UDim2.new(1, 0, 0, optH)
        f.BackgroundTransparency = 1
        f.Parent = list
        local hl = sk(f, "btn", optH)
        hl.Size = UDim2.fromScale(1, 1)
        hl.Visible = false
        local lb = mkText(f, tr(opt), TS, DIM, Enum.TextXAlignment.Left, true)
        lb.Position = UDim2.fromOffset(14, 0)
        lb.Size = UDim2.new(1, -20, 1, 0)
        trackLabel(lb, opt)
        opts[opt] = { hl = hl, label = lb }
        overlayButton(f).Activated:Connect(function()
            cfg[key] = opt
            markDirty()
            list.Visible = false
            chev.Rotation = 0
            refreshAll()
            if cb then cb(opt) end
        end)
    end

    overlayButton(head).Activated:Connect(function()
        list.Visible = not list.Visible
        chev.Rotation = list.Visible and 180 or 0
    end)
    refresh()
end

local BTN_SKIN = { default = "btn", primary = "btn_b", danger = "btn_danger", secondary = "btn_second" }

local function styledButton(parent, label, style, h)
    local f = sk(parent, BTN_SKIN[style or "default"], h)
    local l = mkText(f, tr(label), TS, style == "danger" and Color3.fromRGB(255, 150, 150) or TXT,
        Enum.TextXAlignment.Center, true)
    l.Size = UDim2.fromScale(1, 1)
    l.TextWrapped = true
    trackLabel(l, label)
    local b = overlayButton(f)
    b.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            setTint(f, Color3.fromRGB(165, 165, 175))
        end
    end)
    b.InputEnded:Connect(function() setTint(f, WHITE) end)
    return f, l, b
end

local function addButton(page, label, cb, style)
    local f, l, b = styledButton(page, label, style, RB)
    f.Size = UDim2.new(1, 0, 0, RB)
    f.LayoutOrder = nextOrder()
    b.Activated:Connect(function() cb(l) end)
end

local function addButtonRow(page, defs)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, RB)
    row.BackgroundTransparency = 1
    row.LayoutOrder = nextOrder()
    row.Parent = page
    local n = #defs
    for i, d in ipairs(defs) do
        local f, l, b = styledButton(row, d[1], d[3], RB)
        f.Size = UDim2.new(1 / n, -6, 1, 0)
        f.Position = UDim2.new((i - 1) / n, 3, 0, 0)
        b.Activated:Connect(function() d[2](l) end)
    end
end

local function addInfo(page, left, right)
    local h = isMobile and 40 or 34
    local row = sk(page, "row", h)
    row.Size = UDim2.new(1, 0, 0, h)
    row.LayoutOrder = nextOrder()
    local a = mkText(row, tr(left), TS, TXT, Enum.TextXAlignment.Left, true)
    a.Position = UDim2.fromOffset(14, 0)
    a.Size = UDim2.new(0.42, 0, 1, 0)
    trackLabel(a, left)
    local b = mkText(row, right, TSS, DIM, Enum.TextXAlignment.Right, false)
    b.Position = UDim2.new(0.4, 0, 0, 0)
    b.Size = UDim2.new(0.6, -14, 1, 0)
    b.TextTruncate = Enum.TextTruncate.AtEnd
    return b
end

-- grid of small on/off tiles: defs = { { label, cfgKey }, ... }, cb(key, newValue)
local function addTiles(page, defs, cb)
    local grid = Instance.new("Frame")
    grid.BackgroundTransparency = 1
    grid.AutomaticSize = Enum.AutomaticSize.Y
    grid.Size = UDim2.new(1, 0, 0, 0)
    grid.LayoutOrder = nextOrder()
    grid.Parent = page
    local lay = Instance.new("UIGridLayout")
    lay.CellSize = UDim2.new(0.5, -4, 0, RB)
    lay.CellPadding = UDim2.fromOffset(6, 6)
    lay.SortOrder = Enum.SortOrder.LayoutOrder
    lay.Parent = grid
    for _, d in ipairs(defs) do
        local label, key = d[1], d[2]
        local tile = sk(grid, "row", RB)
        local t = mkText(tile, tr(label), TS, TXT, Enum.TextXAlignment.Left, true)
        t.Position = UDim2.fromOffset(14, 0)
        t.Size = UDim2.new(1, -40, 1, 0)
        trackLabel(t, label)
        local dotF = Instance.new("Frame")
        dotF.AnchorPoint = Vector2.new(1, 0.5)
        dotF.Position = UDim2.new(1, -14, 0.5, 0)
        dotF.Size = UDim2.fromOffset(10, 10)
        dotF.BorderSizePixel = 0
        corner(dotF, 5)
        dotF.Parent = tile
        local function refresh()
            dotF.BackgroundColor3 = cfg[key] and GREEN or Color3.fromRGB(70, 72, 84)
            t.TextColor3 = cfg[key] and TXT or DIM
        end
        refreshers[#refreshers + 1] = refresh
        overlayButton(tile).Activated:Connect(function()
            cfg[key] = not cfg[key]
            markDirty()
            refreshAll()
            if cb then cb(key, cfg[key]) end
        end)
        refresh()
    end
end

local function mkChip(parent, str, dotColor)
    local chip = sk(parent, "row", 28, nil, Color3.fromRGB(140, 140, 150))
    chip.AutomaticSize = Enum.AutomaticSize.X
    chip.Size = UDim2.fromOffset(0, 28)
    do
        local lay = Instance.new("UIListLayout")
        lay.FillDirection = Enum.FillDirection.Horizontal
        lay.VerticalAlignment = Enum.VerticalAlignment.Center
        lay.Padding = UDim.new(0, 6)
        lay.Parent = chip
        local pad = Instance.new("UIPadding")
        pad.PaddingLeft = UDim.new(0, 12)
        pad.PaddingRight = UDim.new(0, 12)
        pad.Parent = chip
    end
    if dotColor then
        local d = Instance.new("Frame")
        d.Size = UDim2.fromOffset(9, 9)
        d.BackgroundColor3 = dotColor
        d.BorderSizePixel = 0
        corner(d, 5)
        d.Parent = chip
    end
    local l = mkText(chip, str, TSS, TXT, Enum.TextXAlignment.Left, true)
    l.AutomaticSize = Enum.AutomaticSize.X
    l.Size = UDim2.fromOffset(0, 28)
    return l
end

----------------------------------------------------------------------
-- pages
----------------------------------------------------------------------
local chipFps, chipPing, chipPlayers, chipNear

-- Home
do
    local p = pages.Home
    local cardH = isMobile and 130 or 120
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, 0, 0, cardH)
    card.BackgroundTransparency = 1
    card.LayoutOrder = nextOrder()
    card.Parent = p

    local lh = 44
    local lg = icon(card, "logo_r", lh, "R")
    if imgs.logo_r and SKIN.logo_r then
        lg.Size = UDim2.fromOffset(math.floor(lh * SKIN.logo_r[1] / SKIN.logo_r[2]), lh)
    end
    lg.AnchorPoint = Vector2.new(0.5, 0)
    lg.Position = UDim2.new(0.5, 0, 0, 8)
    local wt = mkText(card, tr("Welcome to ROPI HUB!"), TS + 5, TXT, Enum.TextXAlignment.Center, true)
    wt.Position = UDim2.new(0, 0, 0, 62)
    wt.Size = UDim2.new(1, 0, 0, 26)
    trackLabel(wt, "Welcome to ROPI HUB!")
    local ws = mkText(card, tr("Enjoy your experience!"), TS, DIM, Enum.TextXAlignment.Center, false)
    ws.Position = UDim2.new(0, 0, 0, 88)
    ws.Size = UDim2.new(1, 0, 0, 20)
    trackLabel(ws, "Enjoy your experience!")

    local chips = Instance.new("Frame")
    chips.AutomaticSize = Enum.AutomaticSize.Y
    chips.Size = UDim2.new(1, 0, 0, 28)
    chips.BackgroundTransparency = 1
    chips.LayoutOrder = nextOrder()
    chips.Parent = p
    do
        local lay = Instance.new("UIListLayout")
        lay.FillDirection = Enum.FillDirection.Horizontal
        lay.Wraps = true
        lay.Padding = UDim.new(0, 6)
        lay.Parent = chips
    end
    trackLabel(mkChip(chips, tr("Online"), GREEN), "Online")
    chipFps = mkChip(chips, "FPS: --", nil)
    chipPing = mkChip(chips, "Ping: --", nil)
    chipPlayers = mkChip(chips, "Players: --", nil)
    chipNear = mkChip(chips, "Nearest: --", RED)

    addSection(p, "Quick toggles")
    addTiles(p, {
        { "ESP", "espOn" }, { "Aim assist", "aimOn" },
        { "Silent aim", "silentOn" }, { "Auto fire", "autoFire" },
        { "Radar", "radar" }, { "Knife aura", "knifeAura" },
        { "Grenade aim", "nadeAim" }, { "Potato graphics", "potato" },
    })
end

-- Aim
do
    local p = pages.Aim
    local PRESETS = {
        { "Legit",    { aimAngle = 35, aimSmooth = 12, lead = 0,  aimPart = "Auto", priority = "Distance", holdTime = 0.3, trigDelay = 90 } },
        { "Balanced", { aimAngle = 45, aimSmooth = 7,  lead = 20, aimPart = "Auto", priority = "Distance", holdTime = 0.4, trigDelay = 50 } },
        { "Strong",   { aimAngle = 75, aimSmooth = 3,  lead = 40, aimPart = "Head", priority = "Distance", holdTime = 0.6, trigDelay = 20 } },
    }
    local function applyPreset(i)
        local pr = PRESETS[i]
        for k, v in pairs(pr[2]) do cfg[k] = v end
        markDirty()
        refreshAll()
        notify("ok", "Preset: " .. pr[1], "Closest enemy first")
    end

    addSection(p, "Aim assist")
    addToggle(p, "Aim assist", "Rotates the camera to the target", "aimOn")
    addToggle(p, "360 mode", "Targets in every direction", "aim360")
    addDropdown(p, "Priority", "priority", { "Distance", "Crosshair", "Health" })
    addToggle(p, "Switch to closer enemy", "Re-targets when someone gets closer", "retarget")
    addDropdown(p, "Mode", "aimMode", { "Hold", "Toggle", "Always" }, function()
        toggled = false
        aiming = false
        releaseLock(true)
    end)
    addDropdown(p, "Aim at", "aimPart", { "Auto", "Head", "UpperTorso", "HumanoidRootPart" })

    addSection(p, "Presets")
    addButtonRow(p, {
        { "Legit", function() applyPreset(1) end, "secondary" },
        { "Balanced", function() applyPreset(2) end, "primary" },
        { "Strong", function() applyPreset(3) end, "secondary" },
    })

    addSection(p, "Conditions")
    addToggle(p, "Wall check", "Skips targets behind walls", "aimWall")
    addToggle(p, "Ignore teammates", nil, "aimTeam")
    addToggle(p, "Only with a gun", "Works when a gun is equipped", "gunOnly")
    addToggle(p, "Compensate smoothing lag", "Aims ahead so smoothing never trails", "smoothComp")
    addToggle(p, "Multi-point", "Any visible spot of the head or body", "multiPoint")

    addSection(p, "Tuning")
    addSlider(p, "Smoothing", "aimSmooth", 1, 20, 1, function(x) return x == 1 and "snap" or tostring(x) end)
    addSlider(p, "Max distance", "aimRange", 100, 2000, 50, function(x) return x .. " st" end)
    addSlider(p, "Search angle (360 off)", "aimAngle", 10, 120, 5, function(x) return x .. " deg" end)
    addSlider(p, "Keep lock behind cover", "holdTime", 0, 1.5, 0.1, function(x) return x .. " s" end)
    addSlider(p, "Lead (moving targets)", "lead", 0, 200, 5, function(x) return x .. " ms" end)
    addSlider(p, "Bullet speed (0 = instant)", "bulletSpeed", 0, 1500, 50,
        function(x) return x == 0 and "instant" or (x .. " st/s") end)

    addSection(p, "Controls")
    addToggle(p, "On-screen buttons", "AIM and NEXT buttons for phones", "touchBtns")
    addToggle(p, "Status text", "Shows lock state at the top", "hud")

    addSection(p, "Triggerbot")
    addToggle(p, "Triggerbot", "Fires while aiming at an enemy", "trigger")
    addSlider(p, "Reaction delay", "trigDelay", 0, 300, 5, function(x) return x .. " ms" end)

    addSection(p, "Weapons")
    addToggle(p, "No spread", "Corrects the random spread on your own manual shots", "noSpread")
    addToggle(p, "Full auto", "Holds a semi-auto trigger down for you", "fullAuto")
end

-- Silent
do
    local p = pages.Silent
    addSection(p, "Silent aim")
    addToggle(p, "Silent aim", "Hits the closest enemy without you aiming", "silentOn", function(on)
        if on and cfg.silentMethod == "Hook" then
            task.delay(1.2, function()
                if not X.hookInstalled then notify("warn", "Silent aim", "Shot hook: " .. tostring(X.status.hook)) end
            end)
        end
    end)
    addDropdown(p, "Method", "silentMethod", { "Imitation", "Hook" })
    addNote(p, "Imitation: the camera snaps to the closest enemy by itself, no hook (uses the Aim page settings). Hook: the old method, the shot target is swapped.", isMobile and 58 or 46)

    addSection(p, "Imitation")
    addSlider(p, "Snap speed", "autoSmooth", 1, 12, 1, function(x) return x == 1 and "instant" or tostring(x) end)

    addSection(p, "Hook method (old)")
    addDropdown(p, "Priority", "silentPriority", { "Distance", "Crosshair", "Health" })
    addDropdown(p, "Hit zone", "silentPart", { "Auto", "Head", "Body" })
    addToggle(p, "360 mode", "Any direction, not only in front", "silent360")
    addSlider(p, "Angle (360 off)", "silentAngle", 10, 180, 5, function(x) return x .. " deg" end)
    addSlider(p, "Hit chance", "silentHit", 10, 100, 5, function(x) return x .. "%" end)
    addToggle(p, "Verify the hit", "Runs the game's own bullet trace first", "silentCheck")
    addToggle(p, "Cancel spread", "Corrects the random bullet spread", "silentSpread")
    addToggle(p, "Wall check", "Skips a hit point with a wall in the way", "silentWall")
    addToggle(p, "Latency lead", "Aims ahead by ping + interpolation", "silentLead")
    addSlider(p, "Lead strength", "silentLeadScale", 0, 150, 5, function(x) return x .. "%" end)

    addSection(p, "Automation")
    addToggle(p, "Auto fire", "Shoots when the shot will hit", "autoFire")
    addSlider(p, "Auto fire delay", "autoFireDelay", 0, 300, 10, function(x) return x .. " ms" end)
    addToggle(p, "Auto reload", "Reloads an empty magazine", "autoReload")
    addToggle(p, "Smart reload", "Also reloads below 60% when no enemy is near", "smartReload")

    addSection(p, "Diagnostics")
    addButton(p, "Run silent aim self-test", function()
        local ok, lines = pcall(X.selfTest)
        if ok and lines then
            for i, l in ipairs(lines) do notify(i == #lines and "ok" or "info", "Self-test", l, 6) end
        else
            notify("err", "Self-test", tostring(lines), 6)
        end
    end, "primary")

    addSection(p, "Other weapons (need the hook)")
    addToggle(p, "Knife aura", "Slashes enemies within reach", "knifeAura")
    addSlider(p, "Knife reach", "knifeReach", 3, 9.5, 0.5, function(x) return x .. " st" end)
    addToggle(p, "Knife throw aim", "Throws at the closest enemy", "knifeThrow")
    addToggle(p, "Grenade aim", "Throws onto the closest enemy", "nadeAim")
    addToggle(p, "Turret aim", "Mounted gun follows the closest enemy", "turretAim")
end

-- ESP
do
    local p = pages.ESP
    addSection(p, "Highlight")
    addToggle(p, "ESP highlight", "Outline and fill through walls", "espOn")
    addToggle(p, "Show teammates", nil, "showTeam")
    addSlider(p, "Fill transparency", "espFill", 0, 100, 5, function(x) return x .. "%" end)
    addSlider(p, "ESP range", "espRange", 200, 3000, 100, function(x) return x .. " st" end)

    addSection(p, "Battlefield")
    addToggle(p, "Flag ESP", "Both flags and bases, with distance", "flagEsp")
    addToggle(p, "Flag alerts", "Notifies when a flag is taken, dropped or returned", "flagAlerts")
    addToggle(p, "Grenade warnings", "Flashes when a thrown grenade lands near you", "nadeWarn")
    addSlider(p, "Warning range", "nadeWarnRange", 10, 80, 5, function(x) return x .. " st" end)
end

-- Visuals
do
    local p = pages.Visuals
    addSection(p, "Camera")
    addToggle(p, "FOV changer", nil, "fovOn")
    addSlider(p, "Field of view", "fovVal", 40, 120, 1, function(x) return tostring(x) end)
    addSection(p, "Light")
    addToggle(p, "Fullbright", "Removes shadows and darkness", "bright", function(on)
        if on then applyLighting() else restoreLighting("bright") end
    end)
    addToggle(p, "No fog", nil, "noFog", function(on)
        if on then applyLighting() else restoreLighting("fog") end
    end)
    addSection(p, "Scope")
    addToggle(p, "Scope zoom", "Its own FOV while the scope overlay is showing", "scopeZoom")
    addSlider(p, "Zoom FOV", "zoomFov", 10, 70, 1, function(x) return tostring(x) end)
    addSection(p, "Hit effects")
    addNote(p, "There is no hit-confirm remote to read, so this is timed off your shots and the enemy's health, not a certainty.")
    addToggle(p, "Hit / kill marker", "Flashes on a hit or kill", "hitFx")
    addToggle(p, "Hit / kill sound", "Placeholder sound id, replace if silent", "hitSound")
end

-- Move
do
    local p = pages.Move
    local function warn(on)
        if on then notify("warn", "Movement check", "The server checks movement, keep bonuses small") end
    end
    addSection(p, "Speed and jump")
    addToggle(p, "Speed multiplier", "A little extra on top of your speed", "speedOn", warn)
    addSlider(p, "Speed multiplier", "speedPct", 1, 60, 1, function(x) return "+" .. x .. "%" end)
    addToggle(p, "Jump multiplier", "A little extra jump height", "jumpOn", warn)
    addSlider(p, "Jump multiplier", "jumpPct", 1, 60, 1, function(x) return "+" .. x .. "%" end)
    addSection(p, "Hopping")
    addToggle(p, "Bunny hop", "Keeps jumping while you move and hold jump", "bhop")
    addNote(p, "The server runs a movement check, so keep the multipliers modest.")
end

-- Visuals (overlays)
do
    local p = pages.Visuals
    addSection(p, "Overlays")
    addToggle(p, "Radar", "Enemies around you, top = where you look", "radar")
    addSlider(p, "Radar range", "radarRange", 50, 400, 10, function(x) return x .. " st" end)
    addToggle(p, "No scope overlay", "Hides the black scope screen", "noScope")
    addToggle(p, "No screen effects", "Turns off blur and colour filters", "noEffects")
    addSection(p, "Graphics")
    addToggle(p, "Potato graphics", "Flattens textures and meshes to a plain colour to cut lag", "potato")
end

-- Misc
do
    local p = pages.Misc
    addSection(p, "Interface")
    addDropdown(p, "Interface language", "lang", { "English", "Українська" }, function()
        retranslateAll()
        applyTheme()
        refreshAll()
    end)
    addSection(p, "Menu")
    addSlider(p, "Menu size", "uiScale", 0.6, 1.4, 0.05, function(x) return math.floor(x * 100) .. "%" end,
        function(v) winScale.Scale = v end)
    addSection(p, "General")
    addToggle(p, "Anti-AFK", "Prevents idle kick", "afk")
    addNote(p, canFile and "Settings are saved automatically between sessions."
        or "This executor cannot save files; settings reset on rejoin.")
    addButton(p, "Reset all settings", function()
        if cfg.bright then restoreLighting("bright") end
        if cfg.noFog then restoreLighting("fog") end
        for k, v in pairs(DEFAULTS) do cfg[k] = v end
        winScale.Scale = cfg.uiScale
        toggled = false
        aiming = false
        releaseLock(true)
        markDirty()
        refreshAll()
        notify("info", "Settings reset", "Defaults restored")
    end, "primary")
    addButton(p, "Unload script", function() unload() end, "danger")
end

-- Info
do
    local p = pages.Info
    addSection(p, "Controls")
    addInfo(p, "RightShift", "Open / close menu")
    addInfo(p, "RMB / AIM button", "Hold to aim")
    addInfo(p, "Z", "Aim on/off (Toggle mode)")
    addInfo(p, "X / NEXT button", "Next target")
    addInfo(p, "End", "Panic: unload")
    addSection(p, "About")
    addInfo(p, "Version", "ROPI HUB v11")
    addInfo(p, "Skins", canAssets and (imgCount .. " / " .. totalImgs .. " loaded") or "off (no writefile / getcustomasset)")
    addInfo(p, "Config", canFile and "ctf_toolkit_v11.json" or "not saved")
    addInfo(p, "Shot hook", tostring(X.status.hook))
    addInfo(p, "Hook mode", tostring(X.status.hookMode))
    addInfo(p, "ShotPattern", tostring(X.status.shotPattern))
    addInfo(p, "Ray group", tostring(X.status.rayGroup))
    addSection(p, "Live")
    local stLbl = addInfo(p, "Silent aim", "-")
    local cnLbl = addInfo(p, "Shots / redirected", "-")
    local rlLbl = addInfo(p, "Reloads sent", "-")
    do
        local acc = 0
        connect(RunService.Heartbeat, function(dt)
            acc += dt
            if acc < 0.4 or not pages.Info.Visible then return end
            acc = 0
            local d = X.dbg
            stLbl.Text = tostring(d.reason) .. (d.lastName ~= "" and ("  " .. d.lastName) or "")
            cnLbl.Text = d.fires .. " / " .. d.redirected
            rlLbl.Text = tostring(d.reloads)
        end)
    end
    addNote(p, "Silent aim has two methods: Imitation (camera, no hook) and Hook (the old swap of the shot target).")
end

showTab("Home")

-- live stats on the Home page
do
    local fpsAcc, fpsFrames = 0, 0
    connect(RunService.Heartbeat, function(dt)
        fpsAcc += dt
        fpsFrames += 1
        if fpsAcc < 0.5 then return end
        local fps = math.floor(fpsFrames / fpsAcc + 0.5)
        fpsAcc, fpsFrames = 0, 0
        if not (win.Visible and pages.Home.Visible) then return end

        chipFps.Text = "FPS: " .. fps
        pcall(function()
            chipPing.Text = "Ping: " .. math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) .. "ms"
        end)
        chipPlayers.Text = "Players: " .. #Players:GetPlayers()

        local myRoot = myRootPart()
        local best
        if myRoot then
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= lp and isEnemy(plr) then
                    local ch = plr.Character
                    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                    local r = ch and ch:FindFirstChild("HumanoidRootPart")
                    if hum and r and hum.Health > 0 then
                        local d = (r.Position - myRoot.Position).Magnitude
                        if not best or d < best then best = d end
                    end
                end
            end
        end
        chipNear.Text = best and ("Nearest: " .. math.floor(best) .. "st") or "Nearest: --"
    end)
end

----------------------------------------------------------------------
-- open/close, launcher button, on-screen aim buttons
----------------------------------------------------------------------
toggleWindow = function()
    win.Visible = not win.Visible
end
closeBtn.Activated:Connect(function() toggleWindow() end)

do
    -- floating launcher (the round R from the pack): tap = open/close, drag = move
    local fab = Instance.new("ImageButton")
    fab.Name = "Launcher"
    fab.Size = UDim2.fromOffset(isMobile and 54 or 46, isMobile and 54 or 46)
    fab.Position = UDim2.fromOffset(12, isMobile and 52 or 60)
    fab.BackgroundTransparency = 1
    fab.AutoButtonColor = false
    fab.Parent = gui
    if imgs.launcher then
        fab.Image = imgs.launcher
    else
        fab.BackgroundTransparency = 0
        fab.BackgroundColor3 = ROW
        corner(fab, 27)
        stroke(fab, WHITE, 0.6, 1.5)
        local l = mkText(fab, "R", 22, TXT, Enum.TextXAlignment.Center, true)
        l.Size = UDim2.fromScale(1, 1)
    end

    local launcherFlag = flagChip(fab, 16, 11)
    launcherFlag.AnchorPoint = Vector2.new(1, 1)
    launcherFlag.Position = UDim2.new(1, -2, 1, -2)
    launcherFlag.Visible = false
    FLAGS[#FLAGS + 1] = launcherFlag

    local dragging, moved, startPos, startFab = false, false, nil, nil
    fab.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging, moved = true, false
            startPos = input.Position
            startFab = fab.Position
        end
    end)
    connect(UIS.InputChanged, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - startPos
            if d.Magnitude > 8 then moved = true end
            if moved then
                fab.Position = UDim2.new(startFab.X.Scale, startFab.X.Offset + d.X,
                    startFab.Y.Scale, startFab.Y.Offset + d.Y)
            end
        end
    end)
    connect(UIS.InputEnded, function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            if not moved then toggleWindow() end
        end
    end)
end

-- on-screen round buttons for aiming (phone): AIM and NEXT
local function makeRoundBtn(label, yScale, size)
    local b = Instance.new("TextButton")
    b.AnchorPoint = Vector2.new(1, 0.5)
    b.Position = UDim2.new(1, -18, yScale, 0)
    b.Size = UDim2.fromOffset(size, size)
    b.BackgroundColor3 = BG
    b.BackgroundTransparency = 0.15
    b.AutoButtonColor = false
    b.Text = label
    b.TextColor3 = TXT
    b.TextSize = isMobile and 15 or 13
    b.Font = Enum.Font.GothamBold
    b.Visible = false
    b.Parent = gui
    corner(b, size / 2)
    stroke(b, WHITE, 0.45, 2)
    return b
end

btnAim = makeRoundBtn("AIM", 0.40, isMobile and 70 or 56)
btnNext = makeRoundBtn("NEXT", 0.56, isMobile and 56 or 46)

btnAim.InputBegan:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.Touch
        and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
    if not cfg.aimOn then
        cfg.aimOn = true
        markDirty()
        refreshAll()
        return
    end
    if cfg.aimMode == "Hold" then
        aiming = true
    elseif cfg.aimMode == "Toggle" then
        doToggle()
    else -- Always: tap switches aim off
        cfg.aimOn = false
        markDirty()
        refreshAll()
    end
end)
btnAim.InputEnded:Connect(function(input)
    if (input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1) and cfg.aimMode == "Hold" then
        aiming = false
        releaseLock(true)
    end
end)
btnNext.Activated:Connect(doSwitch)

----------------------------------------------------------------------
-- unload
----------------------------------------------------------------------
unload = function()
    X.dead = true
    pcall(function() if X.restoreMovement then X.restoreMovement() end end)
    pcall(function() if X.restoreEffects then X.restoreEffects() end end)
    pcall(function() if X.restorePotato then X.restorePotato() end end)
    pcall(function() RunService:UnbindFromRenderStep("CTFToolkitAim") end)
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    for plr in pairs(esp) do killEsp(plr) end
    if cfg.bright then restoreLighting("bright") end
    if cfg.noFog then restoreLighting("fog") end
    saveCfg()
    holder:Destroy()
    gui:Destroy()
    genv.CTFToolkitUnload = nil
end
genv.CTFToolkitUnload = unload

applyTheme()
notify("ok", "ROPI HUB loaded", isMobile and "Tap the R button to open the menu" or "Press RightShift to open the menu")
if not canAssets then
    notify("info", "Skins off", "Executor has no writefile / getcustomasset", 4)
end
