-- ContractVille 10 Players Mod
-- Raises the cooperative multiplayer player limit from 4 up to Config.MaxPlayers (default: 10)
-- and extends BP_GameplayGM.PlayerColorsArray so players 5..10 also have distinct colors.

local okCfg, Config = pcall(require, "config")
if not okCfg or type(Config) ~= "table" then
    Config = { MaxPlayers = 10, DebugLog = true }
end

local MAX_PLAYERS = tonumber(Config.MaxPlayers) or 10
if MAX_PLAYERS < 2 then MAX_PLAYERS = 2 end
local DEBUG = Config.DebugLog ~= false

local LOG_PATH = "ue4ss\\Mods\\ContractVille10Players\\mod.log"

local function log(msg)
    if not DEBUG then return end
    local line = string.format("[%s] %s", os.date("%H:%M:%S"), tostring(msg))
    print("[CV10P] " .. line .. "\n")
    local f = io.open(LOG_PATH, "a")
    if f then
        f:write(line .. "\n")
        f:close()
    end
end

-- Reset log on startup
do
    local f = io.open(LOG_PATH, "w")
    if f then
        f:write(string.format("=== ContractVille %d-Players Mod Log ===\n", MAX_PLAYERS))
        f:close()
    end
end

-- Extra distinct colors (normalized 0..1 RGBA) for players 5..16
local EXTRA_COLORS_LINEAR = {
    { R = 0.00, G = 0.85, B = 0.90, A = 1.0 }, -- 5: Cyan
    { R = 1.00, G = 0.45, B = 0.00, A = 1.0 }, -- 6: Orange
    { R = 0.85, G = 0.15, B = 0.85, A = 1.0 }, -- 7: Magenta
    { R = 0.55, G = 0.95, B = 0.15, A = 1.0 }, -- 8: Lime
    { R = 0.55, G = 0.25, B = 0.95, A = 1.0 }, -- 9: Purple
    { R = 1.00, G = 0.85, B = 0.15, A = 1.0 }, -- 10: Gold
    { R = 1.00, G = 0.40, B = 0.60, A = 1.0 }, -- 11: Pink
    { R = 0.15, G = 0.70, B = 0.55, A = 1.0 }, -- 12: Teal
    { R = 0.90, G = 0.90, B = 0.90, A = 1.0 }, -- 13: Silver
    { R = 0.65, G = 0.35, B = 0.15, A = 1.0 }, -- 14: Brown
    { R = 0.30, G = 0.60, B = 1.00, A = 1.0 }, -- 15: Sky Blue
    { R = 0.90, G = 0.25, B = 0.35, A = 1.0 }, -- 16: Crimson
}

local function patchGameInstance(gi)
    if not gi or not gi:IsValid() then return false end
    local ok, err = pcall(function()
        local before = gi["Maximum Joinable Players"]
        if before ~= MAX_PLAYERS then
            gi["Maximum Joinable Players"] = MAX_PLAYERS
            log(string.format("GameInfoInstance: Maximum Joinable Players %s -> %d", tostring(before), MAX_PLAYERS))
        end
    end)
    if not ok then
        log("Warning: failed to patch GameInfoInstance: " .. tostring(err))
    end
    return ok
end

local function patchGameSession(gs)
    if not gs or not gs:IsValid() then return end
    pcall(function()
        if gs.MaxPlayers < MAX_PLAYERS then
            log(string.format("GameSession: MaxPlayers %d -> %d", gs.MaxPlayers, MAX_PLAYERS))
            gs.MaxPlayers = MAX_PLAYERS
        end
    end)
end

local function patchPlayerColors(gm)
    if not gm or not gm:IsValid() then return end
    local ok, err = pcall(function()
        local arr = gm.PlayerColorsArray
        if not arr then return end
        local curLen = arr:GetArrayNum()
        if curLen >= MAX_PLAYERS then
            log(string.format("[BP_GameplayGM] PlayerColorsArray already has %d entries.", curLen))
            return
        end

        local newColors = {}
        local isByteColor = false

        -- Preserve existing game colors (players 1..4) and detect FLinearColor (0..1) vs FColor (0..255)
        arr:ForEach(function(index, elem)
            local c = elem:get()
            local r, g, b, a = c.R, c.G, c.B, c.A
            if (r and r > 1.0) or (g and g > 1.0) or (b and b > 1.0) or (a and a > 1.0) then
                isByteColor = true
            end
            table.insert(newColors, { R = r, G = g, B = b, A = a })
        end)

        -- Append extra distinct colors until we reach MAX_PLAYERS
        local extraIdx = 1
        while #newColors < MAX_PLAYERS do
            local src = EXTRA_COLORS_LINEAR[((extraIdx - 1) % #EXTRA_COLORS_LINEAR) + 1]
            if isByteColor then
                table.insert(newColors, {
                    R = math.floor(src.R * 255 + 0.5),
                    G = math.floor(src.G * 255 + 0.5),
                    B = math.floor(src.B * 255 + 0.5),
                    A = math.floor(src.A * 255 + 0.5),
                })
            else
                table.insert(newColors, { R = src.R, G = src.G, B = src.B, A = src.A })
            end
            extraIdx = extraIdx + 1
        end

        gm.PlayerColorsArray = newColors
        local afterLen = gm.PlayerColorsArray:GetArrayNum()
        log(string.format("[BP_GameplayGM] Extended PlayerColorsArray: %d -> %d (byteColor=%s)", curLen, afterLen, tostring(isByteColor)))
    end)
    if not ok then
        log("[BP_GameplayGM] Warning: failed to extend PlayerColorsArray: " .. tostring(err))
    end
end

local function applyAllPatches(source)
    log("Applying patches (" .. source .. ") -> MaxPlayers = " .. tostring(MAX_PLAYERS))

    local gis = FindAllOf("GameInfoInstance_C")
    if gis then
        for _, gi in ipairs(gis) do
            patchGameInstance(gi)
        end
    else
        local gi = FindFirstOf("GameInstance")
        if gi and gi:IsValid() then
            patchGameInstance(gi)
        end
    end

    local gss = FindAllOf("GameSession")
    if gss then
        for _, gs in ipairs(gss) do
            patchGameSession(gs)
        end
    end

    local gms = FindAllOf("BP_GameplayGM_C")
    if gms then
        for _, gm in ipairs(gms) do
            patchPlayerColors(gm)
        end
    end
end

local hooksRegistered = false
local function tryRegisterHooks()
    if hooksRegistered then return end

    local ok1 = pcall(function()
        RegisterHook("/Game/SW/CoreBlueprints/AllLevels/GameInfoInstance.GameInfoInstance_C:Get Maximum Joinable Players", function(self)
            patchGameInstance(self:get())
        end)
    end)

    local ok2 = pcall(function()
        RegisterHook("/Game/SW/CoreBlueprints/AllLevels/GameInfoInstance.GameInfoInstance_C:F_Save Session Settings in Game Instance", function(self, NumPlayers, EnableLan, SessionPublic)
            patchGameInstance(self:get())
            log(string.format("[HOOK] F_Save Session Settings: NumberOfPlayers=%s, EnableLan=%s, Public=%s",
                tostring(NumPlayers:get()), tostring(EnableLan:get()), tostring(SessionPublic:get())))
        end)
    end)

    local ok3 = pcall(function()
        RegisterHook("/Game/SW/CoreBlueprints/AllLevels/GameInfoInstance.GameInfoInstance_C:StartSession", function(self, Password, LevelName, WorldName, NumPlayers, EnableLan)
            patchGameInstance(self:get())
            log(string.format("[HOOK] StartSession: NumberOfPlayers=%s, EnableLan=%s",
                tostring(NumPlayers:get()), tostring(EnableLan:get())))
        end)
    end)

    local ok4 = pcall(function()
        RegisterHook("/Game/SW/CoreBlueprints/AllLevels/GameInfoInstance.GameInfoInstance_C:GI Update Session", function(self, Delta)
            patchGameInstance(self:get())
            log(string.format("[HOOK] GI Update Session: Delta=%s", tostring(Delta:get())))
        end)
    end)

    local ok5 = pcall(function()
        RegisterHook("/Game/SW/CoreBlueprints/Lobby/BP_LobbyGM.BP_LobbyGM_C:LaunchLobby", function(self, NumPlayers, EnableLan)
            log(string.format("[HOOK] BP_LobbyGM:LaunchLobby: NumberOfPlayers=%s, EnableLan=%s",
                tostring(NumPlayers:get()), tostring(EnableLan:get())))
        end)
    end)

    if ok1 or ok2 or ok3 then
        hooksRegistered = true
        log(string.format("Hooks registered: GetMax=%s, SaveSettings=%s, StartSession=%s, UpdateSession=%s, LaunchLobby=%s",
            tostring(ok1), tostring(ok2), tostring(ok3), tostring(ok4), tostring(ok5)))
    end
end

-- Watch for GameInstance, GameSession, GameplayGM, and MaxPlayer widget creation
NotifyOnNewObject("/Script/Engine.GameInstance", function(gi)
    ExecuteWithDelay(500, function()
        if gi and gi:IsValid() then
            patchGameInstance(gi)
            tryRegisterHooks()
        end
    end)
end)

NotifyOnNewObject("/Script/Engine.GameSession", function(gs)
    ExecuteWithDelay(200, function()
        patchGameSession(gs)
    end)
end)

NotifyOnNewObject("/Script/UMG.UserWidget", function(w)
    if w and w:IsValid() then
        local name = w:GetFullName()
        if string.find(name, "WBP_SelectGame_Option_MaxPlayer", 1, true) then
            ExecuteWithDelay(200, function()
                if w and w:IsValid() then
                    applyAllPatches("MaxPlayerWidgetCreated")
                end
            end)
        end
    end
end)

NotifyOnNewObject("/Script/Engine.GameModeBase", function(gm)
    ExecuteWithDelay(800, function()
        if gm and gm:IsValid() then
            local name = gm:GetFullName()
            if string.find(name, "BP_GameplayGM", 1, true) then
                patchPlayerColors(gm)
            end
        end
    end)
end)

-- Hotkey F9: manually re-apply patches & log status
RegisterKeyBind(Key.F9, function()
    ExecuteInGameThread(function()
        applyAllPatches("F9_Manual")
        tryRegisterHooks()
    end)
end)

-- Initial delayed apply after game boots
ExecuteWithDelay(3000, function()
    ExecuteInGameThread(function()
        applyAllPatches("Startup_3s")
        tryRegisterHooks()
    end)
end)

ExecuteWithDelay(8000, function()
    ExecuteInGameThread(function()
        applyAllPatches("Startup_8s")
        tryRegisterHooks()
    end)
end)

log(string.format("ContractVille %d-Players Mod loaded! Press F9 anytime to re-apply.", MAX_PLAYERS))
