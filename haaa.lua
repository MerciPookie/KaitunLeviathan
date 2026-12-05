do
    local alreadyRunning = getgenv().DungeonScriptLoaded == true
    if not alreadyRunning then
        local oldUiExists = false
        local function checkUi(parent)
            if parent and parent:FindFirstChild("DungeonHubUI") then oldUiExists = true end
        end
        pcall(function()
            if typeof(gethui) == "function" then checkUi(gethui()) end
        end)
        pcall(function() checkUi(game:GetService("CoreGui")) end)
        pcall(function()
            local localPlayer = game:GetService("Players").LocalPlayer
            checkUi(localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui"))
        end)
        alreadyRunning = oldUiExists
    end
    if alreadyRunning then
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "Notice",
            Text = "The script is already running; please do not execute it again!",
            Duration = 5
        })
        return
    end
end
getgenv().DungeonScriptLoaded = true
repeat
    task.wait(0.1)
until game:IsLoaded() and game.Players.LocalPlayer
pcall(function()
    setfflag("RemoteEventSingleInvocationSizeLimit", "2900")
end)
if game.PlaceId == 73902483975735 then
    bloxFruitsMode = true
    sea = "Dungeon"
else
    game:GetService("StarterGui"):SetCore("SendNotification", {
        Title = "Notice",
        Text = "This map is not supported. Please use it in the dungeon!",
        Duration = 5
    })
    warn("Unsupported PlaceID: " .. tostring(game.PlaceId))
    getgenv().DungeonScriptLoaded = nil
    return
end
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local hrp = character:WaitForChild("HumanoidRootPart")
local humanoid = character:WaitForChild("Humanoid")
local PlayerGui = player:WaitForChild("PlayerGui", 10)
local isMobileDevice = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
-- ===== Clean up leftover character physics changes from the previous run at startup =====
pcall(function()
    local c = character
    if not c then return end
    local r = c:FindFirstChild("HumanoidRootPart")
    local hd = c:FindFirstChild("Head")
    local h = c:FindFirstChildOfClass("Humanoid")
    if r then
        local fv = r:FindFirstChild("FlyVelocity"); if fv then fv:Destroy() end
        local pc = r:FindFirstChild("PadBodyClip"); if pc then pc:Destroy() end
        r.AssemblyLinearVelocity  = Vector3.zero
        r.AssemblyAngularVelocity = Vector3.zero
    end
    if hd then
        local nv = hd:FindFirstChild("NightVelocity"); if nv then nv:Destroy() end
    end
    for _, part in ipairs(c:GetDescendants()) do
        if part:IsA("BasePart") and not part.CanCollide then
            part.CanCollide = (part.Name ~= "HumanoidRootPart")
        end
    end
    if h and h.Health > 0 then
        h.PlatformStand = false
        if h:GetState() == Enum.HumanoidStateType.Physics then
            h:ChangeState(Enum.HumanoidStateType.Running)
        end
    end
end)
if not LPH_OBFUSCATED then
    function LPH_ASSUME(expression, expected) return expression end
    function LPH_OPAQUE(bool) return bool end
    function LPH_ENCSTR(toEncrypt, ...) return toEncrypt end
    function LPH_ENCBUF(toEncrypt, ...) return toEncrypt end
    function LPH_ENCNUM(toEncrypt, ...) return toEncrypt end
    function LPH_CRASH() end
    function LPH_STACKALLOC(size, zeroOrOne)
        return table.create and table.create(size) or {}
    end
    function LPH_PRECHECK(check, expectedKey) end
    function LPH_REWRITE(expression, options) return expression end
    if VM == nil then function VM(mode) return mode end end
    if NONE == nil then NONE = "NONE" end
    function LPH_ATTRIBUTES(...) end
    if ENCRYPT == nil then function ENCRYPT(key, expr) return expr end end
    LPH_LINE = 0
end
local function isTyping()
    return UserInputService:GetFocusedTextBox() ~= nil
end
local connections = {}
local scriptRunning = true
local followingPlayerNow = false
local function addConnection(conn)
    table.insert(connections, conn)
    return conn
end
_G.AutoEquip_SelectedType = "Sword"
_G.AutoEquip_Enabled      = true
_G.AutoCard_Enabled   = true
_G.AutoCard_ModeIndex = 1
local FOLDER = "DungeonHubSettings"
local FILE = FOLDER .. "/config_" .. tostring(player.UserId) .. ".json"
local LEGACY_FILE = FOLDER .. "/config.json"
local CONFIG = {
    CheckInterval = 0.5,
    TweenSpeed = 350,
    TweenSpeedV4 = 400,
    BringFlySpeed = 250,
    AboveMonsterOffset = 10,
    KeepAwayDist = 80,
    DangerHP = 80000,
    BossHoverHeight = 5,
    InstantBossTeleport = true,
    BossTeleportSnapDist = 12,
    BossDetectByName = true,
    EnterRoomWaitTime = 2.5,
    PyroWaitDist = 160,
    PyroWaitTime = 3.0,
    PyroRegap = 8,
    PyroDodgeSpeed = 600,
    PyroEquipGun = true,
    StuckRestartSec = 12,
    PadFollowSpeed = 250,
    NoClip = true,
    StallTime = 5,
    PropMaxHP = 5000,
    PropRadius = 700,
    FinalDungeonLevel = 20,
    BossBarGap = 1.5,
    BringInterval = 0.01,
    BringOwnerRetry = 0.5,
    FlyMinTweenTime = 0.12,
    CombatOrbitRadius = 4,
    CombatOrbitSpeed = 1.6,
    CombatOrbitYBob = 0.5,
    CombatOrbitYSpeed = 2.5,
    CombatOrbitJitter = 1.2,
    FlyPathJitter = 2.0,
    FlySnapDist = 45,
    FastAttackRange = 500,
    StallSkipSec = 4,
    V3Interval = 30,
    HookDoubleAttack = true,
    BringFocusRange = 60,
    BringZeroP     = 25000,
    BringZeroD     = 600,
    BringSpread    = 0,
    BringTick      = 0.05,
    BringScanInterval = 0.08,
    BringBelowFloorY = 25,

    BringPileLiftY = 5,
    BringRestoreCollideOnLock = true,
    BringPassWall = false,
    BringClampPileY = true,
    BringFallRescueY = 40,
    BringYBand     = 450,
    BringYFlat     = 200,
    BringPullStep  = 120,
    BringLockDist  = 8,
    BringLockP     = 3000,
    BringYank      = true,
    BringYankDist  = 14,
    BringYankStep  = 40,
    BossSkillFlee = 5,
    BossSkillDodge = 0.5,
    BossDodgeSpeed = 900,
    BossSkillCooldown = 1.5,
    BossSkillSafeDist = 80,
    BossSkillRoomMargin = 40,
    RoomMargin = 40,
    BringSimRadius = 500,
    BringFarDrag   = 0,
    BringStuckTime = 0.9,
    BringStuckDist = 26,
    BringMaxSpeed  = 300,
    BringBrakeDist = 100,
    BringBrakeMinSpeed = 30,
    BringUnanchor  = true,
    BringScanCharacters = false,
    BringAnchorMax = 400,
    BringFixedPoint = true,
    BringHoldShift = 12,
    BringUnifyY    = true,
    BringNeverRelease = true,
    BringPauseOnBoss = false,
}
local Config = {
    FastAttackMob = true,
    FastAttackPlayer = false,
    FastAttackDelay = 0,
    BypassFastAttack = true,
    AttackRange = 200,
    HealthMobThreshold = 0,
    SuperRange = false,
    BuddhaRange = 500,
    NormalRange = 200,
    M1FruitEnabled = false,
    M1FruitDelay = 0,
    M1MaxShots = 4,
    M1MaxDist = 18,
    SuperFPSBoost = true,
    AutoFastMode = true,
    AutoCameraShakeOff = true,
    OneShotEnabled = false,
    OneShotMode = "fruit",
    AutoReturnToHub = true,
    AutoStartDungeon = false,
    AutoStartDelay = 3,
    FollowPlayerEnabled = false,
    FollowPlayerName = "__SELF__",
    Mode = "team",
    Role = "member",
    ExpectedMembers = 0,

    DungeonDifficulty = "Hard",
    DragonGunM1 = false,
    DragonGunDelay = 0,
    BringMonsterEnabled = true,
    BringSpeed = 300,
    BringMobs = true,
    BringMonsterRange = 0,
    BringDuringBoss = false,
    BringIgnoreSlot6 = false,
    AutoFuseCleanTrinkets = false,
    AutoBuyTrinkets = false,
    Language = "en"
}
local State = {
    AutoFarm = false,
    AutoBuso = true,
    AutoV3 = true,
    AutoV4 = true,
    LockedLevel = 1,
    CurrentTarget = nil,
    LastMobAttackTarget = nil,
    LastMobAttackAt = 0,
    StatusText = "Idle",
    FindingNextFloor = false,
    FloorCleared = false,
    BossCasting = false,
    BossCastSeen = false,
    BossCastCd = 0,
    BossFleeUntil = 0,
    BossCastingAt = 0,
    WideScan = false,
    BringHoldPoint = nil,
    BringGatherCenter = nil,
    BringPilePoint = nil,
    BringGatherFixed = nil,
    BringInfo = nil,
    M1Shots = nil,
    BringSimRadius = nil,
    BringOrig = nil
}
local TRANSLATIONS = {
    ["功能開關"] = "Toggles",
    ["運行狀態"] = "Status",
    ["參數設定"] = "Settings",
    ["快速攻擊"] = "Fast Attack",
    ["果實 M1"] = "Fruit M1",
    ["龍炮 M1"] = "Dragon Gun M1",
    ["自動完成地下城"] = "Auto Complete Dungeon",
    ["超級fps提升"] = "Super FPS Boost",
    ["自動裝備"] = "Auto Equip",
    ["自動選卡"] = "Auto Card",
    ["關閉相機震動"] = "Disable Camera Shake",
    ["快速模式"] = "Fast Mode",
    ["裝備類型"] = "Equip Type",
    ["卡片模式"] = "Card Mode",
    ["果實 M1 延遲"] = "Fruit M1 Delay",
    ["龍炮延遲"] = "Dragon Gun Delay",
    ["攻速延遲"] = "Attack Speed Delay",
    ["攻擊範圍"] = "Attack Range",
    ["怪頭高度"] = "Mob Height Offset",
    ["繞圈半徑"] = "Orbit Radius",
    ["果實 M1 距離"] = "Fruit M1 Max Distance",
    ["自動地下城"] = "Auto Dungeon",
    ["🔒 龍炮 M1 (需持有 Dragonstorm)"] = "🔒 Dragon Gun M1 (Requires Dragonstorm)",
    ["🔒 龍炮延遲 (需持有 Dragonstorm)"] = "🔒 Dragon Gun Delay (Requires Dragonstorm)",
    ["One Shot"] = "One Shot",
    ["切切果實不支援"] = "Blade fruit is not supported",
    ["自動返回大廳"] = "Auto Return To Hub",
    ["自動開始"] = "Auto Start",
    ["自動開始等待 (秒)"] = "Auto Start Delay (s)",
    ["飛往控制台延遲 (秒)"] = "Console Flight Delay (s)",
    ["跟隨玩家"] = "Follow Player",
    ["選擇跟隨玩家"] = "Select Player",
    ["自己（本帳號／啟動者）"] = "Me (this account / leader)",
    ["跟隨玩家中..."] = "Following selected player...",
    ["自動執行腳本"] = "Auto Execute Script",
    ["🔒 自動執行腳本 (執行器不支援)"] = "🔒 Auto Execute Script (Executor Not Supported)",
    ["選擇難度"] = "Select Difficulty",
    ["聚怪"] = "Bring Mob",
    ["選擇卡片"] = "Select Cards",
    ["選卡模式"] = "Card Mode",
    ["設定"] = "Settings",
    ["戒指"] = "Trinkets",
    ["戒指功能"] = "Trinket Automation",
    ["自動合成戒指"] = "Auto Fuse Trinkets",
    ["自動購買戒指"] = "Auto-Buy Trinkets",
    ["單次購買戒指"] = "Buy one Trinket",
    ["購買請求已送出"] = "Purchase request sent",
    ["購買失敗"] = "Purchase failed",
    ["未選擇"] = "None",
    [" 張"] = " cards",
}
local i18nRegistry = {}
local i18nCurrent = Config.Language or "zh"
local langToggleObj = nil
local refreshFollowPlayerDropdown
local function T(zh, en)
    if i18nCurrent == "en" then return en or zh end
    return zh
end
local function TranslateStatic(zh)
    if i18nCurrent == "en" then return TRANSLATIONS[zh] or zh end
    return zh
end
local function RegisterText(obj, zhText)
    if not obj then return end
    table.insert(i18nRegistry, { obj = obj, zh = zhText })
    obj.Text = TranslateStatic(zhText)
end
local SetLanguage = (function(lang)
    i18nCurrent = (lang == "en") and "en" or "zh"
    for _, entry in ipairs(i18nRegistry) do
        pcall(function()
            if entry._update then
                entry._update()
            elseif entry.obj and entry.obj.Parent ~= nil then
                entry.obj.Text = TranslateStatic(entry.zh)
            end
        end)
    end
    if langToggleObj then
        pcall(function()
            langToggleObj:SetTitle((i18nCurrent == "en") and "Switch to Chinese" or "Switch to English")
        end)
    end
    if refreshFollowPlayerDropdown then pcall(refreshFollowPlayerDropdown) end
end)
local function SaveSettings()
    if not isfolder or not writefile then return end
    pcall(function()
        if not isfolder(FOLDER) then makefolder(FOLDER) end
        local dataToSave = {
            FastAttackMob = Config.FastAttackMob,
            FastAttackDelay = Config.FastAttackDelay,
            AttackRange = Config.AttackRange,
            DragonGunM1 = Config.DragonGunM1,
            DragonGunDelay = Config.DragonGunDelay,
            TweenSpeed = CONFIG.TweenSpeed,
            BringSpeed = Config.BringSpeed,
            BringMobs = Config.BringMonsterEnabled,
            ExpectedMembers = Config.ExpectedMembers,
            Mode = Config.Mode,
            Role = Config.Role,
            AutoCameraShakeOff = Config.AutoCameraShakeOff,
            AutoFastMode = Config.AutoFastMode,
            M1FruitDelay = Config.M1FruitDelay,
            Theme = Config.Theme,
            UIFlags = _G.DungeonUIFlags or {},
            AboveMonsterOffset = CONFIG.AboveMonsterOffset,
            M1FruitEnabled = Config.M1FruitEnabled,
            OneShotEnabled = Config.OneShotEnabled,
            OneShotMode = Config.OneShotMode,
            SuperFPSBoost = Config.SuperFPSBoost,
            AutoReturnToHub = Config.AutoReturnToHub,
            AutoStartDungeon = Config.AutoStartDungeon,
            AutoStartDelay = Config.AutoStartDelay,
            FollowPlayerEnabled = Config.FollowPlayerEnabled,
            FollowPlayerName = Config.FollowPlayerName,

            DungeonDifficulty = Config.DungeonDifficulty,
            BringMonsterEnabled = Config.BringMonsterEnabled,
            BringMonsterRange = Config.BringMonsterRange,
            BringDuringBoss = Config.BringDuringBoss,
            BringIgnoreSlot6 = Config.BringIgnoreSlot6,
            AutoFuseCleanTrinkets = Config.AutoFuseCleanTrinkets,
            AutoBuyTrinkets = Config.AutoBuyTrinkets,
            Language = Config.Language,
            AutoFarm = State.AutoFarm,
            AutoBuso = State.AutoBuso,
            AutoV3 = State.AutoV3,
            AutoV4 = State.AutoV4,
            AutoEquip_Enabled = _G.AutoEquip_Enabled,
            AutoEquip_SelectedType = _G.AutoEquip_SelectedType,
            AutoCard_Enabled = _G.AutoCard_Enabled,
            AutoCard_ModeIndex = _G.AutoCard_ModeIndex
        }
        writefile(FILE, HttpService:JSONEncode(dataToSave))
    end)
end
local function LoadSettings()
    if not isfile or not readfile then SaveSettings() return end
    pcall(function()
        local settingsPath = isfile(FILE) and FILE or (isfile(LEGACY_FILE) and LEGACY_FILE or nil)
        if settingsPath then
            local decoded = HttpService:JSONDecode(readfile(settingsPath))
            if decoded then
                Config.FastAttackMob = true
                if decoded.FastAttackDelay ~= nil then Config.FastAttackDelay = math.clamp(tonumber(decoded.FastAttackDelay) or 0, 0, 1) end
                if decoded.AttackRange ~= nil then Config.AttackRange = math.clamp(tonumber(decoded.AttackRange) or 200, 50, 2000) end
                if decoded.DragonGunM1 ~= nil then Config.DragonGunM1 = decoded.DragonGunM1 == true end
                if decoded.DragonGunDelay ~= nil then Config.DragonGunDelay = math.clamp(tonumber(decoded.DragonGunDelay) or 0, 0, 2) end
                if decoded.TweenSpeed ~= nil then CONFIG.TweenSpeed = math.clamp(tonumber(decoded.TweenSpeed) or 350, 25, 500) end
                if decoded.BringSpeed ~= nil then Config.BringSpeed = math.clamp(tonumber(decoded.BringSpeed) or 300, 10, 300) end
                if decoded.BringMobs ~= nil then Config.BringMonsterEnabled = decoded.BringMobs == true end
                if decoded.ExpectedMembers ~= nil then Config.ExpectedMembers = math.clamp(math.floor((tonumber(decoded.ExpectedMembers) or 0) + 0.5), 0, 10) end
                local savedMode = tostring(decoded.Mode or Config.Mode):lower()
                Config.Mode = (savedMode == "single") and "single" or "team"
                local savedRole = tostring(decoded.Role or Config.Role):lower()
                if Config.Mode == "single" then
                    Config.Role = "solo"
                elseif savedRole == "leader" or savedRole == "captain" then
                    Config.Role = "leader"
                else
                    Config.Role = "member"
                end
                if decoded.AutoCameraShakeOff ~= nil then Config.AutoCameraShakeOff = decoded.AutoCameraShakeOff == true end
                if decoded.AutoFastMode ~= nil then
                    Config.AutoFastMode = decoded.AutoFastMode == true
                elseif decoded.SuperFPSBoost ~= nil then
                    Config.AutoFastMode = decoded.SuperFPSBoost == true
                end
                if decoded.M1FruitDelay ~= nil then Config.M1FruitDelay = math.clamp(tonumber(decoded.M1FruitDelay) or 0, 0, 0.5) end
                if decoded.Theme ~= nil then Config.Theme = tostring(decoded.Theme) end
                if type(decoded.UIFlags) == "table" then _G.DungeonUIFlags = decoded.UIFlags end
                if decoded.AboveMonsterOffset ~= nil then CONFIG.AboveMonsterOffset = decoded.AboveMonsterOffset end
                if decoded.M1FruitEnabled ~= nil then Config.M1FruitEnabled = decoded.M1FruitEnabled end
                if decoded.OneShotEnabled ~= nil then Config.OneShotEnabled = decoded.OneShotEnabled end
                if decoded.OneShotMode ~= nil then Config.OneShotMode = tostring(decoded.OneShotMode) end
                if decoded.SuperFPSBoost ~= nil then Config.SuperFPSBoost = decoded.SuperFPSBoost end
                if decoded.AutoReturnToHub ~= nil then Config.AutoReturnToHub = decoded.AutoReturnToHub end
                if decoded.AutoStartDungeon ~= nil then Config.AutoStartDungeon = decoded.AutoStartDungeon end
                if decoded.AutoStartDelay ~= nil then Config.AutoStartDelay = math.clamp(math.floor(decoded.AutoStartDelay + 0.5), 1, 60) end
                if decoded.FollowPlayerEnabled ~= nil then Config.FollowPlayerEnabled = decoded.FollowPlayerEnabled end
                if decoded.FollowPlayerName ~= nil then Config.FollowPlayerName = tostring(decoded.FollowPlayerName) end


                if decoded.DungeonDifficulty ~= nil then Config.DungeonDifficulty = decoded.DungeonDifficulty end
                if decoded.BringMonsterEnabled ~= nil and decoded.BringMobs == nil then
                    Config.BringMonsterEnabled = decoded.BringMonsterEnabled == true
                end
                Config.BringMobs = Config.BringMonsterEnabled
                if decoded.BringMonsterRange ~= nil then
                    Config.BringMonsterRange = math.clamp(tonumber(decoded.BringMonsterRange) or 0, 0, 10000)
                end
                if decoded.BringDuringBoss ~= nil then Config.BringDuringBoss = decoded.BringDuringBoss == true end

                if decoded.BringIgnoreSlot6 ~= nil then Config.BringIgnoreSlot6 = decoded.BringIgnoreSlot6 == true end
                if decoded.AutoFuseCleanTrinkets ~= nil then Config.AutoFuseCleanTrinkets = decoded.AutoFuseCleanTrinkets end
                if decoded.AutoBuyTrinkets ~= nil then Config.AutoBuyTrinkets = decoded.AutoBuyTrinkets end
                Config.Language = "en"
                if decoded.AutoFarm ~= nil then State.AutoFarm = decoded.AutoFarm end
                if decoded.AutoBuso ~= nil then State.AutoBuso = decoded.AutoBuso end
                if decoded.AutoV3 ~= nil then State.AutoV3 = decoded.AutoV3 end
                if decoded.AutoV4 ~= nil then State.AutoV4 = decoded.AutoV4 end
                if decoded.AutoEquip_Enabled ~= nil then _G.AutoEquip_Enabled = decoded.AutoEquip_Enabled end
                if decoded.AutoEquip_SelectedType ~= nil then _G.AutoEquip_SelectedType = decoded.AutoEquip_SelectedType end
                if decoded.AutoCard_Enabled ~= nil then _G.AutoCard_Enabled = decoded.AutoCard_Enabled end
                if decoded.AutoCard_ModeIndex ~= nil then _G.AutoCard_ModeIndex = decoded.AutoCard_ModeIndex end
            end
            if settingsPath == LEGACY_FILE then
                Config.AutoStartDungeon = false
                Config.AutoStartDelay = 3
                Config.FollowPlayerEnabled = false
                Config.FollowPlayerName = "__SELF__"
            end
        end
    end)
    SaveSettings()
    SetLanguage(Config.Language)
end
LoadSettings()
Config.AutoReturnToHub = true
SaveSettings()

State.ApplyRole = function(role)
    local normalized = tostring(role or "member"):lower()
    if normalized == "single" or normalized == "solo" then
        Config.Mode = "single"
        Config.Role = "solo"
        Config.FollowPlayerEnabled = false
        Config.FollowPlayerName = "__SELF__"
    elseif normalized == "leader" or normalized == "captain" then
        Config.Mode = "team"
        Config.Role = "leader"
        Config.FollowPlayerEnabled = false
        Config.FollowPlayerName = "__SELF__"
    else
        Config.Mode = "team"
        Config.Role = "member"
        Config.FollowPlayerEnabled = false
        Config.FollowPlayerName = "__SELF__"
    end
    State.ResolvedRole = nil
    SaveSettings()
end

local function getRef()
    character = player.Character
    if character then
        hrp = character:FindFirstChild("HumanoidRootPart")
        humanoid = character:FindFirstChild("Humanoid")
    else
        hrp = nil
        humanoid = nil
    end
end
addConnection(player.CharacterAdded:Connect(function(newChar)
    character = newChar
    hrp = character:WaitForChild("HumanoidRootPart")
    humanoid = character:WaitForChild("Humanoid")
    padTweenActive = false
end))
addConnection(player.Idled:Connect(function()
    VirtualUser:Button2Down(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
    task.wait(1)
    VirtualUser:Button2Up(Vector2.new(0, 0), workspace.CurrentCamera.CFrame)
end))
local currentTween = nil
local currentFlyCFrame = nil
local flyHeartbeatConn = nil
local FLY_EASING_STYLE = Enum.EasingStyle.Linear
local FLY_EASING_DIRECTION = Enum.EasingDirection.Out
local function removeNightVelocity()
    local char = player and player.Character
    if not char then return end
    local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
    if head then
        local nv = head:FindFirstChild("NightVelocity")
        if nv then nv:Destroy() end
    end
end
local function tweenSpeed()
    local plr = game.Players.LocalPlayer
    local ch = plr and plr.Character
    local rt = ch and ch:FindFirstChild("RaceTransformed")
    if rt ~= nil and rt:IsA("BoolValue") and rt.Value == true then
        return tonumber(CONFIG.TweenSpeedV4) or 400
    end
    return tonumber(CONFIG.TweenSpeed) or 350
end
local steppedCanCollideConn = nil
local steppedCharCache = nil
local steppedPartsCache = {}
local steppedCacheTime = 0
local startSteppedCanCollide = (function()
    if steppedCanCollideConn then return end
    steppedCanCollideConn = RunService.Stepped:Connect((function()
        local char = player and player.Character
        if not char then steppedPartsCache = {}; steppedCharCache = nil; return end
        local now = os.clock()
        if char ~= steppedCharCache or now - steppedCacheTime > 3 then
            steppedCharCache = char
            steppedCacheTime = now
            steppedPartsCache = {}
            for _, desc in ipairs(char:GetDescendants()) do
                if desc:IsA("BasePart") then
                    steppedPartsCache[#steppedPartsCache + 1] = desc
                end
            end
        end
        for _, part in ipairs(steppedPartsCache) do
            if part.CanCollide then part.CanCollide = false end
        end
    end))
end)
local function stopSteppedCanCollide()
    if steppedCanCollideConn then
        steppedCanCollideConn:Disconnect()
        steppedCanCollideConn = nil
    end
    steppedPartsCache = {}
    steppedCharCache = nil
end
local function stopFlyHeartbeat()
    if flyHeartbeatConn then
        flyHeartbeatConn:Disconnect()
        flyHeartbeatConn = nil
    end
end
local lastFlyTarget = nil
local lastFlyDist = nil
local function flyTo(targetCFrame, customSpeed, snapByTime)
    LPH_ATTRIBUTES(VM(NONE))
    if not hrp then return end
    local blocked = false
    pcall(function()
        blocked = game:GetService("CollectionService"):HasTag(player, "Teleporting")
            or (humanoid and humanoid.PlatformStand == true)
    end)
    if blocked then
        if currentTween then pcall(function() currentTween:Cancel() end); currentTween = nil end
        return
    end
    local pathJit = tonumber(CONFIG.FlyPathJitter) or 0
    if pathJit > 0 then
        local jx = (math.random() * 2 - 1) * pathJit
        local jy = (math.random() * 2 - 1) * pathJit
        local jz = (math.random() * 2 - 1) * pathJit
        targetCFrame = targetCFrame + Vector3.new(jx, jy, jz)
    end
    local distance = (hrp.Position - targetCFrame.Position).Magnitude

    if distance ~= distance then return end

    local skip = currentTween ~= nil
        and currentTween.PlaybackState == Enum.PlaybackState.Playing
        and currentTween.Instance == hrp
        and lastFlyTarget ~= nil
        and (lastFlyTarget - targetCFrame.Position).Magnitude < 5
        and distance > 14
        and lastFlyDist ~= nil
        and distance < lastFlyDist - 0.3
    lastFlyDist = distance
    if skip then return end
    local speed = customSpeed or tweenSpeed()
    local time = distance / speed
    if currentTween then
        pcall(function() currentTween:Cancel() end)
        currentTween = nil
    end
    lastFlyTarget = targetCFrame.Position
    local minTime = CONFIG.FlyMinTweenTime or 0.12
    local info = TweenInfo.new(math.max(time, minTime), FLY_EASING_STYLE, FLY_EASING_DIRECTION)
    pcall(function()
        currentTween = TweenService:Create(hrp, info, {CFrame = targetCFrame})
        currentTween:Play()
    end)
end
local function stopFly()
    local hadFly = (currentTween ~= nil)
    if currentTween then pcall(function() currentTween:Cancel() end); currentTween = nil end
    currentFlyCFrame = nil
    local char2 = player and player.Character
    local root2 = char2 and char2:FindFirstChild("HumanoidRootPart")
    pcall(function()
        if root2 then
            local flyBv = root2:FindFirstChild("FlyVelocity")
            if flyBv then flyBv:Destroy(); hadFly = true end
        end
    end)
    pcall(removeNightVelocity)
    local hum2 = char2 and char2:FindFirstChildOfClass("Humanoid")
    local wasPhysics = false
    pcall(function()
        if hum2 then
            wasPhysics = (hum2:GetState() == Enum.HumanoidStateType.Physics) or hum2.PlatformStand == true
        end
    end)
    -- Do not alter velocity when no flight residue remains: the main loop calls this every 0.15s.
    -- Zeroing AssemblyLinearVelocity each time would prevent the character from accelerating downward, making it drift slowly.
    if not hadFly and not wasPhysics then return end
    pcall(function()
        if hum2 then
            hum2.PlatformStand = false
            if hum2:GetState() == Enum.HumanoidStateType.Physics then
                hum2:ChangeState(Enum.HumanoidStateType.Running)
            end
        end
        if root2 then
            root2.AssemblyLinearVelocity  = Vector3.zero
            root2.AssemblyAngularVelocity = Vector3.zero
        end
    end)
end
;(function()
    local lastPos = nil
    local lastPosAt = 0
    flyHeartbeatConn = addConnection(RunService.Heartbeat:Connect(function()
        if not currentTween then return end
        local char = player and player.Character
        local curHrp = char and char:FindFirstChild("HumanoidRootPart")
        if not curHrp then return end
        local now = os.clock()
        local pos = curHrp.Position
        if lastPos and (now - lastPosAt) < 1 and (pos - lastPos).Magnitude > 200 then
            pcall(function() currentTween:Cancel() end)
            currentTween = nil
            currentFlyCFrame = nil
            lastPos = pos
            lastPosAt = now
            return
        end
        lastPos = pos
        lastPosAt = now
        local blocked = false
        pcall(function()
            blocked = game:GetService("CollectionService"):HasTag(player, "Teleporting")
                or (humanoid and humanoid.PlatformStand == true)
        end)
        if blocked then
            pcall(function() currentTween:Cancel() end)
            currentTween = nil
            currentFlyCFrame = nil
            return
        end
        pcall(function()
            curHrp.AssemblyLinearVelocity = Vector3.zero
        end)
    end))
end)()
local function ensureFlyVelocity()
    if not hrp then return end
    -- Do not create a hover constraint when neither auto-farming nor following a player; otherwise, it will keep counteracting gravity after the feature is disabled.
    if not State.AutoFarm and not followingPlayerNow then
        local exist = hrp:FindFirstChild("FlyVelocity")
        if exist then exist:Destroy() end
        return
    end
    local flyBv = hrp:FindFirstChild("FlyVelocity")
    if not flyBv then
        flyBv = Instance.new("BodyVelocity")
        flyBv.Name = "FlyVelocity"
        flyBv.Velocity = Vector3.new(0, 0, 0)
        flyBv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
        flyBv.Parent = hrp
    end
end
local padTweenActive = false
local padTweenTo
do
    local padActiveTween = nil
    local padActiveTarget = nil
    local function padSetPlatformStand(state)
        local char = player and player.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum.PlatformStand = state end
    end
    local padResetCharPhysics = (function()
        local char = player and player.Character
        if not char then return end
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                pcall(function() part.Velocity = Vector3.zero end)
            end
        end
    end)
    local function padStopTween()
        padTweenActive = false
        stopSteppedCanCollide()
        if padActiveTween then
            local activeTween = padActiveTween
            padActiveTween = nil
            padActiveTarget = nil
            pcall(function() activeTween:Cancel() end)
        end
        local char = player and player.Character
        if char then
            local HRP = char:FindFirstChild("HumanoidRootPart")
            local hum = char:FindFirstChildOfClass("Humanoid")
            if HRP then
                pcall(function()
                    HRP.AssemblyLinearVelocity  = Vector3.zero
                    HRP.AssemblyAngularVelocity = Vector3.zero
                end)
                local bodyClip = HRP:FindFirstChild("PadBodyClip")
                if bodyClip then bodyClip:Destroy() end
            end
            if hum and hum.Health > 0 then
                hum:ChangeState(Enum.HumanoidStateType.Running)
            end
        end
        padSetPlatformStand(false)
        padResetCharPhysics()
    end
    padTweenTo = function(targetCFrame, callback)
        local char = player and player.Character
        local HRP  = char and char:FindFirstChild("HumanoidRootPart")
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if not HRP or not hum or hum.Health <= 0 then return end
        if padActiveTween then
            padActiveTween:Cancel()
            padActiveTween = nil
        end
        local lockMovement = State.AutoFarm == true
        if lockMovement then
            local bodyClip = HRP:FindFirstChild("PadBodyClip")
            if not bodyClip then
                bodyClip = Instance.new("BodyVelocity")
                bodyClip.Name   = "PadBodyClip"
                bodyClip.Parent = HRP
            end
            bodyClip.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
            bodyClip.Velocity = Vector3.zero
            pcall(function()
                HRP.AssemblyLinearVelocity  = Vector3.zero
                HRP.AssemblyAngularVelocity = Vector3.zero
            end)
            hum:ChangeState(Enum.HumanoidStateType.Physics)
        else
            local oldClip = HRP:FindFirstChild("PadBodyClip")
            if oldClip then oldClip:Destroy() end
        end
        padSetPlatformStand(lockMovement)
        padTweenActive = true
        startSteppedCanCollide()
        local distance = (targetCFrame.Position - HRP.Position).Magnitude
        local speed    = 300
        local tweenTime = math.max(distance / speed, 0.1)
        local info = TweenInfo.new(tweenTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
        padActiveTween = TweenService:Create(HRP, info, {CFrame = targetCFrame})
        padActiveTween:Play()
        local conn
        conn = padActiveTween.Completed:Connect(function(state)
            conn:Disconnect()
            if state == Enum.PlaybackState.Completed then
                padStopTween()
                if callback then callback() end
            end
        end)
    end
end
local ONE_SHOT_LEVELS = {
    [5] = true,
    [10] = true,
    [15] = true,
    [20] = true,
}

local BossFloors = {
    cache = {},
    at = 0,
    ready = false,
}
function BossFloors.Refresh()
    local now = os.clock()
    if now - BossFloors.at < 2 then return end
    BossFloors.at = now
    local rs = ReplicatedStorage
    local dro = rs and rs:FindFirstChild("DungeonReplicationObjects")
    if not dro then return end

    local floors = nil
    for _, child in ipairs(dro:GetChildren()) do
        local f = child:FindFirstChild("Floors")
        if f then floors = f break end
    end
    if not floors then return end
    local cache = {}
    local ok = pcall(function()
        for _, f in ipairs(floors:GetChildren()) do
            local n = tonumber(f.Name)
            if n then cache[n] = (f:GetAttribute("HasBoss") == true) end
        end
    end)
    if ok and next(cache) ~= nil then
        BossFloors.cache = cache
        BossFloors.ready = true
    end
end
function BossFloors.IsBoss(lv)
    if lv == nil then return false end
    if BossFloors.ready then
        local v = BossFloors.cache[lv]
        if v ~= nil then return v end

        return false
    end
    return ONE_SHOT_LEVELS[lv] == true
end
function BossFloors.IsPlayerOnBossFloor()
    local character = player and player.Character
    local hrp = character and character:FindFirstChild("HumanoidRootPart")
    local map = workspace:FindFirstChild("Map")
    local dungeon = map and map:FindFirstChild("Dungeon")
    if not hrp or not dungeon then return false end

    local nearestLevel, nearestDistance = nil, math.huge
    for _, floorModel in ipairs(dungeon:GetChildren()) do
        local level = tonumber(floorModel.Name)
        if level and floorModel:IsA("Model") then
            local ok, center, extents = pcall(function()
                return floorModel:GetPivot().Position, floorModel:GetExtentsSize()
            end)
            if ok and center and extents then
                local dx = hrp.Position.X - center.X
                local dy = hrp.Position.Y - center.Y
                local dz = hrp.Position.Z - center.Z
                local radius = math.max(extents.X, extents.Z) * 0.5 + 300
                local horizontalDistance = math.sqrt(dx * dx + dz * dz)
                local distance = math.sqrt(dx * dx + dy * dy + dz * dz)
                if horizontalDistance <= radius and distance < nearestDistance then
                    nearestDistance = distance
                    nearestLevel = level
                end
            end
        end
    end

    return nearestLevel ~= nil
        and nearestLevel == tonumber(State.LockedLevel)
        and BossFloors.IsBoss(nearestLevel) == true
end
local BOSS_M1_GRACE_LEVELS = {
    [5]  = true,
    [10] = true,
    [15] = true,
}
local BOSS_M1_GRACE = 0.5
local BOSS_M1_GRACE_ARRIVE = 20
local function bossM1GraceActive()
    return BOSS_M1_GRACE_LEVELS[State.LockedLevel] == true
        and tick() < (State.BossM1GraceUntil or 0)
end
local function getAboveMonsterOffset()
    LPH_ATTRIBUTES(VM(NONE))
    if State.BossHoverActive then
        return CONFIG.BossHoverHeight or 5
    end
    if Config.OneShotEnabled and BossFloors.IsBoss(State.LockedLevel) then
        return CONFIG.BossHoverHeight or 5
    end
    return CONFIG.AboveMonsterOffset
end
State.isBossModel = function(model)
    if not model then return false end
    if model:IsA("BasePart") then model = model.Parent end
    if not model then return false end
    local p = model.Parent
    local guard = 0
    while p and p ~= workspace and guard < 12 do
        if p.Name == "Boss" then return true end
        p = p.Parent
        guard = guard + 1
    end
    local okA, a = pcall(function() return model:GetAttribute("Boss") end)
    if okA and a == true then return true end
    local okB, b = pcall(function() return model:GetAttribute("IsBoss") end)
    if okB and b == true then return true end
    if CONFIG.BossDetectByName ~= false then
        if string.find(string.lower(model.Name or ""), "boss", 1, true) then return true end
    end
    return false
end
local function isBringBossMob(mob)
    if not mob or not mob:IsA("Model") then return false end
    if mob.Parent and mob.Parent.Name == "Boss" then return true end
    local ok, flagged = pcall(function()
        return mob:GetAttribute("Boss") == true
            or mob:GetAttribute("IsBoss") == true
            or mob:GetAttribute("BossIndicatorType") ~= nil
    end)
    if ok and flagged then return true end
    return State.isBossModel(mob) == true
end
State.flyYBob = function()
    LPH_ATTRIBUTES(VM(NONE))
    local now = os.clock()
    local t0  = State.FlyBobT0
    if not t0 then
        t0 = now
        State.FlyBobT0 = t0
    end
    local amp = CONFIG.CombatOrbitYBob or 2.0
    local spd = CONFIG.CombatOrbitYSpeed or 2.0
    return math.sin((now - t0) * spd) * amp
end
State.flyXBob = function()
    LPH_ATTRIBUTES(VM(NONE))
    local now = os.clock()
    local t0  = State.FlyBobT0
    if not t0 then
        t0 = now
        State.FlyBobT0 = t0
    end
    local amp = CONFIG.CombatOrbitYBob or 2.0
    local spd = CONFIG.CombatOrbitYSpeed or 2.0
    return math.sin((now - t0) * spd + math.pi / 3) * amp
end
State.flyZBob = function()
    LPH_ATTRIBUTES(VM(NONE))
    local now = os.clock()
    local t0  = State.FlyBobT0
    if not t0 then
        t0 = now
        State.FlyBobT0 = t0
    end
    local amp = CONFIG.CombatOrbitYBob or 2.0
    local spd = CONFIG.CombatOrbitYSpeed or 2.0
    return math.sin((now - t0) * spd + math.pi * 2 / 3) * amp
end
local function isM1FruitTool(item)
    if not item or not item:IsA("Tool") then return false end

    local lowName = string.lower(item.Name or "")
    if string.find(lowName, "trex", 1, true) or string.find(lowName, "t-rex", 1, true) then
        return true
    end
    if item:GetAttribute("WeaponType") == "Demon Fruit" then return true end
    if item.ToolTip == "Blox Fruit" then return true end
    if item:FindFirstChild("LeftClickRemote") then return true end
    return false
end
local function getMaxCombo(tool)
    if not tool then return 5 end
    local lower = string.lower(tool.Name or "")
    if lower:find("trex", 1, true) then return 4 end
    if lower:find("pain", 1, true) then return 4 end
    if lower:find("control", 1, true) then return 4 end
    if lower:find("gas", 1, true) then return 5 end
    if lower:find("dragon", 1, true) then
        local char = player.Character
        return (char and char:FindFirstChild("DragonHybrid")) and 5 or 3
    end
    return 5
end
local function isOneShotFruit(name)
    if not name then return false end
    return string.lower(name):find("blade", 1, true) == nil
end
local getM1FruitTool = (function()
    local char = player.Character
    if not char then return nil end
    local fallback = nil
    for _, item in ipairs(char:GetChildren()) do
        if isM1FruitTool(item) then
            if isOneShotFruit(item.Name) then return item end
            if not fallback then fallback = item end
        end
    end
    local backpack = player:FindFirstChild("Backpack")
    if backpack then
        for _, item in ipairs(backpack:GetChildren()) do
            if isM1FruitTool(item) then
                if isOneShotFruit(item.Name) then return item end
                if not fallback then fallback = item end
            end
        end
    end
    return fallback
end)
local function autoEquipOneShotFruit()
    local char = player.Character
    if not char then return false end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return false end
    local fruit = getM1FruitTool()
    if not fruit or not isOneShotFruit(fruit.Name) then return false end
    local equipped = hum:FindFirstChildOfClass("Tool")
    if equipped == fruit then return true end
    pcall(function()
        hum:EquipTool(fruit)
    end)
    return true
end
local equipByType = (function(toolType)
    _G.AutoEquip_SelectedType = toolType
    if State.PyroGunActive then return end
    if not _G.AutoEquip_Enabled then return end
    if Config.OneShotEnabled and BossFloors.IsBoss(State.LockedLevel) then
        if autoEquipOneShotFruit() then return end
    end
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    local backpack = player:FindFirstChild("Backpack")
    if not backpack then return end
    for _, tool in ipairs(backpack:GetChildren()) do
        if tool:IsA("Tool") and tool.ToolTip == toolType then
            pcall(function()
                hum:EquipTool(tool)
            end)
            break
        end
    end
end)
local monitorCurrentTool = (function()
    task.spawn((function()
        while scriptRunning do
            task.wait(0.1)
            pcall(function()
                if not _G.AutoEquip_Enabled then return end
                if State.PyroGunActive then return end
                if Config.OneShotEnabled and BossFloors.IsBoss(State.LockedLevel) then
                    equipByType(_G.AutoEquip_SelectedType)
                    return
                end
                if _G.AutoBird and _G.isHuntingBird and _G.HuntingType == "Tree" then
                    return
                end
                local char = player.Character
                if not char then return end
                local hum = char:FindFirstChildOfClass("Humanoid")
                if not hum or hum.Health <= 0 then return end
                local tool = hum:FindFirstChildOfClass("Tool")
                if not tool or tool.ToolTip ~= _G.AutoEquip_SelectedType then
                    equipByType(_G.AutoEquip_SelectedType)
                end
            end)
        end
    end))
end)
monitorCurrentTool()

local function isShadow(name)
    if not name then return false end
    local lower = string.lower(name)
    return string.find(lower, "shadow") ~= nil
        or string.find(name, "'s Shadow") ~= nil
        or string.find(name, "\u{2019}s Shadow") ~= nil
end
local IGNORE_SLOT_INDEX = 6

State.RuntimeIgnored = setmetatable({}, { __mode = "k" })
local ignoreSlotMob, ignoreSlotAt = nil, -1
local getIgnoreSlotMob = (function()
    LPH_ATTRIBUTES(VM(NONE))
    local now = os.clock()
    if (ignoreSlotMob ~= nil and ignoreSlotMob.Parent == nil) or now - ignoreSlotAt >= 0.25 then
        ignoreSlotAt  = now
        ignoreSlotMob = nil
        local ef = workspace:FindFirstChild("Enemies")
        if ef then
            local kids = ef:GetChildren()
            if #kids >= 6 then
                ignoreSlotMob = kids[6]
            end
        end
    end
    return ignoreSlotMob
end)
local function isIgnoredSlotMob(mob)
    if not mob then return false end
    return getIgnoreSlotMob() == mob
end
State.MobNameIgnore = setmetatable({}, { __mode = "k" })
local function isIgnoredMob(mob)
    if not mob then return true end

    if State.RuntimeIgnored[mob] then return true end
    local nameCache = State.MobNameIgnore
    local cached = nameCache[mob]
    if cached == nil then
        local n = mob.Name
        cached = (n == "Blank Buddy") or (n == "Player") or isShadow(n)
        if not cached then
            local low = string.lower(n)
            cached = string.find(low, "blank buddy", 1, true) ~= nil
                or string.find(low, "blankbuddy", 1, true) ~= nil
        end
        nameCache[mob] = cached
    end
    if cached then return true end
    if isIgnoredSlotMob(mob) then

        if Config.BringIgnoreSlot6 == true then return true end
        local hum = mob:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return true end
        if not (mob:FindFirstChild("HumanoidRootPart") or (mob:IsA("Model") and mob.PrimaryPart)) then return true end
        if Players:GetPlayerFromCharacter(mob) then return true end
        return false
    end
    return false
end
local Net           = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net")
local RegisterHit   = Net:WaitForChild("RE/RegisterHit")
local RegisterAttack = Net:WaitForChild("RE/RegisterAttack")
local RemoteSeed = Net:FindFirstChild("seed")
local CancelEquipAnim = Net:FindFirstChild("RE/CancelEquipAnim") or Net:FindFirstChild("RE/RemoveAnimation")
local LeftClickRemote = Net:FindFirstChild("RE/LeftClickRemote") or Net:FindFirstChild("RE/FruitClick")
local hasDragonstorm = false
local hasOneShotFruit = false
local M1Fruit = false
local dragonM1SliderObj = nil
local oneShotToggleObj = nil
local detectionLoop = (function()
    LPH_ATTRIBUTES(VM(NONE))
    while scriptRunning do
        task.wait(1)
        local foundDragonstorm = false
        local foundBlade = false
        local flagFruit = false
        local scanContainer = (function(container)
            if not container then return end
            for _, item in ipairs(container:GetChildren()) do
                if item:IsA("Tool") then
                    if item.Name == "Dragonstorm" then
                        foundDragonstorm = true
                    end
                    if string.find(string.lower(item.Name), "blade", 1, true) then
                        foundBlade = true
                    end
                    local isChop = string.find(string.lower(item.Name), "chop") ~= nil
                    if (item:GetAttribute('WeaponType') == 'Demon Fruit' or item.ToolTip == "Blox Fruit") and item:FindFirstChild("LeftClickRemote") and not isChop then
                        M1Fruit = item
                        flagFruit = true
                    end
                end
            end
        end)
        if player.Character then scanContainer(player.Character) end
        scanContainer(player:FindFirstChild("Backpack"))
        if not flagFruit then M1Fruit = nil end
        hasDragonstorm = foundDragonstorm
        hasOneShotFruit = flagFruit
        if dragonM1SliderObj then
            if hasDragonstorm then
                if type(dragonM1SliderObj.SetTitle) == "function" then pcall(dragonM1SliderObj.SetTitle, TranslateStatic("龍炮延遲")) end
                if type(dragonM1SliderObj.SetLocked) == "function" then pcall(dragonM1SliderObj.SetLocked, false) end
            else
                if type(dragonM1SliderObj.SetTitle) == "function" then pcall(dragonM1SliderObj.SetTitle, TranslateStatic("🔒 龍炮延遲 (需持有 Dragonstorm)")) end
                if type(dragonM1SliderObj.SetLocked) == "function" then pcall(dragonM1SliderObj.SetLocked, true) end
            end
        end
        if oneShotToggleObj then
            local activeFruit = getM1FruitTool()
            local bladeActive = activeFruit and string.find(string.lower(activeFruit.Name), "blade", 1, true) ~= nil
            if bladeActive then
                if type(oneShotToggleObj.SetTitle) == "function" then pcall(oneShotToggleObj.SetTitle, TranslateStatic("切切果實不支援")) end
                if type(oneShotToggleObj.SetLocked) == "function" then pcall(oneShotToggleObj.SetLocked, true) end
            else
                if type(oneShotToggleObj.SetTitle) == "function" then pcall(oneShotToggleObj.SetTitle, TranslateStatic("One Shot")) end
                if type(oneShotToggleObj.SetLocked) == "function" then pcall(oneShotToggleObj.SetLocked, false) end
            end
        end
    end
end)
task.spawn(detectionLoop)
local remoteId = nil
local remoteEvent = nil
local Folders = {
    ReplicatedStorage.Util,
    ReplicatedStorage.Common,
    ReplicatedStorage.Remotes,
    ReplicatedStorage.Assets,
    ReplicatedStorage.FX,
}
(function()
for _, Remotes in ipairs(Folders) do
    pcall((function()
        for _, remote in ipairs(Remotes:GetChildren()) do
            if remote:IsA('RemoteEvent') and remote:GetAttribute('Id') then
                remoteId = remote:GetAttribute('Id')
                remoteEvent = remote
            end
        end
        Remotes.ChildAdded:Connect(function(add)
            if add:IsA('RemoteEvent') and add:GetAttribute('Id') then
                remoteId = add:GetAttribute('Id')
                remoteEvent = add
            end
        end)
    end))
end
end)()
local lastAttackTime = 0
local quantumOrigDelay = nil
local hasHookFunction = (type(hookfunction) == "function")
local function enableQuantumAttack()
    if quantumOrigDelay or not hasHookFunction then return end
    pcall(function()
        quantumOrigDelay = hookfunction(task.delay, function(t, fn, ...)
            if type(t) == "number" and t > 0.1 then
                return quantumOrigDelay(0, fn, ...)
            end
            return quantumOrigDelay(t, fn, ...)
        end)
    end)
    pcall(function()
        require(ReplicatedStorage.Util.CameraShaker):Stop()
    end)
end
local function disableQuantumAttack()
    if not quantumOrigDelay then return end
    pcall(function()
        hookfunction(task.delay, quantumOrigDelay)
    end)
    quantumOrigDelay = nil
end
local function safeDelay(t, fn, ...)
    if quantumOrigDelay then
        return quantumOrigDelay(t, fn, ...)
    end
    return task.delay(t, fn, ...)
end
local function generateRegisterHitToken()
    return tostring(player.UserId):sub(2, 4) .. tostring(coroutine.running()):sub(11, 15)
end

----------------------------------------
-- Main logic for combining advanced fast attacks.
----------------------------------------
local function fastAttackLoop()
    while scriptRunning do
        if (Config.FastAttackDelay or 0) > 0 then
            task.wait(Config.FastAttackDelay)
        else
            local delta = tick() - lastAttackTime
            if delta < 0.033 then
                task.wait(0.033 - delta)
            else
                task.wait()
            end
        end

        if isTyping() then continue end
        if not Config.FastAttackPlayer and not Config.FastAttackMob then continue end

        -- On One Shot floors (5 / 10 / 15 / 20), keep only the One Shot logic enabled.
        if Config.OneShotEnabled and BossFloors.IsBoss(State.LockedLevel) then continue end

        local Character = player.Character
        local myHrp = Character and Character:FindFirstChild('HumanoidRootPart')
        if not Character or not myHrp then continue end

        local hum = Character:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then continue end

        local attackRange = Config.AttackRange or 380

        local BladeHits = {}
        local MobFolders = { workspace:FindFirstChild("Enemies"), workspace:FindFirstChild("Characters") }
        for _, Mobs in ipairs(MobFolders) do
            if not Mobs then continue end
            if Mobs.Name == "Enemies" and not Config.FastAttackMob then continue end
            if Mobs.Name == "Characters" and not Config.FastAttackPlayer then continue end
            for _, Mob in ipairs(Mobs:GetChildren()) do
                if Mob == Character or not Mob:IsA("Model") or isShadow(Mob.Name) or Mob.Name == "Blank Buddy" then continue end
                local mobHrp = Mob:FindFirstChild('HumanoidRootPart')
                local mobHum = Mob:FindFirstChild('Humanoid')
                if mobHrp and mobHum and mobHum.Health > (Config.HealthMobThreshold or 0) then
                    if (mobHrp.Position - myHrp.Position).Magnitude <= attackRange then
                        BladeHits[#BladeHits + 1] = {Mob, mobHrp}
                    end
                end
            end
        end

        local Tool = Character:FindFirstChildOfClass('Tool')

        if #BladeHits > 0 then
            local isChop = Tool and string.find(string.lower(Tool.Name), "chop") ~= nil
            
            if not Tool or (Tool and (
                Tool:GetAttribute('WeaponType') == 'Melee' or
                Tool:GetAttribute('WeaponType') == 'Sword' or
                isChop or
                (Tool:GetAttribute('WeaponType') == 'Demon Fruit' and (Tool.Name == "Light-Light" or Tool.Name == "Ice-Ice"))
            )) then
                local _Head = BladeHits[1][1]:FindFirstChild('Head') or BladeHits[1][2]
                if _Head then
                    lastAttackTime = tick()
                    local currentTarget = State.CurrentTarget
                    for _, hit in ipairs(BladeHits) do
                        local hitMob = hit[1]
                        if hitMob and hitMob:IsA("Model")
                            and (hitMob == currentTarget or followingPlayerNow)
                            and not Players:GetPlayerFromCharacter(hitMob)
                            and not isBringBossMob(hitMob) then
                            local targetHumanoid = hitMob:FindFirstChildOfClass("Humanoid")
                            if targetHumanoid and targetHumanoid.Health > 0 then
                                State.LastMobAttackTarget = hitMob
                                State.LastMobAttackAt = os.clock()
                                break
                            end
                        end
                    end
                    local sessionToken = generateRegisterHitToken()

                    pcall(function()
                        RegisterAttack:FireServer(0.1)
                        RegisterHit:FireServer(_Head, BladeHits, {}, sessionToken)
                    end)

                    if Config.M1FruitEnabled and LeftClickRemote then
                        pcall(function() LeftClickRemote:FireServer(_Head.Position) end)
                    end

                    if Config.RemoveAnimationFast and CancelEquipAnim then
                        pcall(function() CancelEquipAnim:FireServer() end)
                    end

                    if Config.DoubleAttack then
                        pcall(function()
                            RegisterAttack:FireServer(0.1)
                            RegisterHit:FireServer(_Head, BladeHits, {}, sessionToken)
                        end)
                        if Config.M1FruitEnabled and LeftClickRemote then
                            pcall(function() LeftClickRemote:FireServer(_Head.Position) end)
                        end
                        if Config.RemoveAnimationFast and CancelEquipAnim then
                            pcall(function() CancelEquipAnim:FireServer() end)
                        end
                    end

                    if Config.BypassFastAttack and remoteEvent then
                        task.spawn(function()
                            pcall(function()
                                require(ReplicatedStorage.Modules.Net):RemoteEvent('RegisterHit', true)
                                cloneref(remoteEvent):FireServer(
                                    string.gsub('RE/RegisterHit', '.', function(p)
                                        return string.char(bit32.bxor(string.byte(p), math.floor(workspace:GetServerTimeNow() / 10 % 10) + 1))
                                    end),
                                    bit32.bxor(remoteId + 909090, ReplicatedStorage.Modules.Net.seed:InvokeServer() * 2),
                                    _Head, BladeHits
                                )
                            end)
                        end)
                    end
                end
            end
        end
    end
end

task.spawn(fastAttackLoop)
if State.AutoFarm then
    enableQuantumAttack()
end
if CONFIG.HookDoubleAttack ~= false
    and type(getgc) == "function" and type(hookfunction) == "function" then
    task.spawn(function()
        local okGc, gc = pcall(getgc, true)
        if not okGc or type(gc) ~= "table" then return end
        local seen = {}
        local hooked = 0
        for _, v in pairs(gc) do
            if hooked >= 6 then break end
            if type(v) == "function" and not seen[v] then
                seen[v] = true
                local okInfo, info = pcall(debug.getinfo, v)
                if okInfo and info then
                    local nm = info.name
                    if nm == "Attack" or nm == "RegisterHit" then
                        local okHook = pcall(function()
                            hookfunction(v, function(...)
                                lastAttackTime = 0
                                return v(...)
                            end)
                        end)
                        if okHook then hooked = hooked + 1 end
                    end
                end
            end
        end
        State.HookedAttackCount = hooked
    end)
end
local bringBodyPositions = {}
local bringAnchorMob = nil
local bringSlots = setmetatable({}, { __mode = "k" })
local bringLocked = setmetatable({}, { __mode = "k" })
local isRealMob
local bringSpawnPending = setmetatable({}, { __mode = "k" })
local function markBringSpawnDirty(instance, folder)
    local mob = instance
    if not mob:IsA("Model") then
        mob = mob:FindFirstAncestorOfClass("Model")
    end
    if not mob or not mob:IsA("Model") or not mob:IsDescendantOf(folder)
        or bringSpawnPending[mob] then return end
    bringSpawnPending[mob] = true
    if Config.BringMonsterEnabled and State.AutoFarm and not isBringBossMob(mob) then
        State.BringSpawnDirty = true
    end
    task.spawn(function()
        local deadline = os.clock() + 0.5
        while scriptRunning and mob.Parent and Config.BringMonsterEnabled and State.AutoFarm
            and os.clock() < deadline do
            if isBringBossMob(mob) then break end
            if isRealMob(mob) then
                State.BringSpawnDirty = true
                break
            end
            task.wait(0.02)
        end
        if scriptRunning and mob.Parent and Config.BringMonsterEnabled and State.AutoFarm
            and not isBringBossMob(mob) then
            State.BringSpawnDirty = true
        end
        bringSpawnPending[mob] = nil
    end)
end
local bringEnemiesFolder = nil
local bringEnemiesConnection = nil
local function watchBringEnemies(folder)
    if folder == bringEnemiesFolder then return end
    if bringEnemiesConnection then
        pcall(function() bringEnemiesConnection:Disconnect() end)
        bringEnemiesConnection = nil
    end
    bringEnemiesFolder = folder
    if folder and folder.Parent == workspace then
        bringEnemiesConnection = addConnection(folder.DescendantAdded:Connect(function(instance)
            markBringSpawnDirty(instance, folder)
        end))
        State.BringSpawnDirty = true
    end
end
State.BringFloorFolder = nil
State.BringFloorConnection = nil
State.WatchBringFloor = function(folder)
    if folder == State.BringFloorFolder then return end
    if State.BringFloorConnection then
        pcall(function() State.BringFloorConnection:Disconnect() end)
        State.BringFloorConnection = nil
    end
    State.BringFloorFolder = folder
    if folder then
        State.BringFloorConnection = addConnection(folder.DescendantAdded:Connect(function(instance)
            markBringSpawnDirty(instance, folder)
        end))
        State.BringSpawnDirty = true
    end
end
watchBringEnemies(workspace:FindFirstChild("Enemies"))
addConnection(workspace.ChildAdded:Connect(function(child)
    if child.Name == "Enemies" then watchBringEnemies(child) end
end))
local function isLocalNetworkOwner(part)
    if typeof(isnetworkowner) == "function" then
        local ok, result = pcall(isnetworkowner, part)
        if ok then return result end
    end
    return true
end
-- [A1] SetNetworkOwner can only be called from the server; skip the call when
-- CanSetNetworkOwnership() is false (cached per part) to avoid error spam.
local ownerAllowedCache = setmetatable({}, { __mode = "k" })
local function canSetOwner(part)
    if not part then return false end
    local cached = ownerAllowedCache[part]
    if cached ~= nil then return cached end
    local ok, v = pcall(function() return part:CanSetNetworkOwnership() end)
    cached = (ok and v == true)
    ownerAllowedCache[part] = cached
    return cached
end
local cleanBringBodyPos = (function(mob)
    LPH_ATTRIBUTES(VM(NONE))
    local bp = bringBodyPositions[mob]
    if typeof(bp) == "Instance" then
        pcall(function()
            if bp.Parent then bp:Destroy() end
        end)
    end
    bringBodyPositions[mob] = nil
    bringSlots[mob] = nil
    bringLocked[mob] = nil
    pcall(function()
        local mhrp = mob:FindFirstChild("HumanoidRootPart") or (mob:IsA("Model") and mob.PrimaryPart)
        if mhrp then
            mhrp.AssemblyLinearVelocity  = Vector3.zero
            mhrp.AssemblyAngularVelocity = Vector3.zero
        end
    end)
    pcall(function()
        local hum = mob:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.WalkSpeed = 16
        end
    end)
    pcall(function()
        for _, part in ipairs(mob:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
                part.CollisionGroup = "Default"
            end
        end
    end)
end)

local isFakeMobName = (function()
    LPH_ATTRIBUTES(VM(NONE))
    local KEYS = {
        "blank buddy", "blankbuddy",
        "prophitbox", "hitboxplaceholder", "hitbox",
        "placeholder", "hitboxproxy",
        "dummy", "training",
        "decoy", "illusion", "mirage", "fake",
        "marker", "indicator",
    }
    return function(name)
        local low = string.lower(name or "")
        for i = 1, #KEYS do
            if string.find(low, KEYS[i], 1, true) then return true end
        end
        return false
    end
end)()
isRealMob = (function(mob)
    LPH_ATTRIBUTES(VM(NONE))
    if not mob or not mob.Parent then return false end
    if not mob:IsA("Model") then return false end

    local ok, result = pcall(function()
        if isFakeMobName(mob.Name) then return false end
        if isIgnoredMob(mob) then return false end
        if Players:GetPlayerFromCharacter(mob) then return false end
        if mob:GetAttribute("Friendly") == true then return false end
        if mob:GetAttribute("Dead") == true then return false end
        if mob:GetAttribute("Sunk") == true then return false end
        local hum = mob:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return false end
        local root = mob:FindFirstChild("HumanoidRootPart") or (mob:IsA("Model") and mob.PrimaryPart)
        if not root or not root:IsA("BasePart") then return false end
        return true
    end)
    return ok and result == true
end)
local mobModels = (function(folder)
    LPH_ATTRIBUTES(VM(NONE))
    return function(folder)
        local out = {}
        if not folder then return out end
        local ok, descendants = pcall(function()
            return folder:GetDescendants()
        end)
        if not ok or type(descendants) ~= "table" then return out end
        for _, instance in ipairs(descendants) do
            if instance:IsA("Model") and instance:FindFirstChildOfClass("Humanoid") then
                out[#out + 1] = instance
            end
        end
        return out
    end
end)()
local function getBringFloorModel()
    local map = workspace:FindFirstChild("Map")
    local dungeon = map and map:FindFirstChild("Dungeon")
    return dungeon and State.LockedLevel and dungeon:FindFirstChild(tostring(State.LockedLevel)) or nil
end
State.WatchBringFloor(getBringFloorModel())
local function isWithinBringFloor(floorModel, position)
    if not floorModel then return true end
    local ok, floorCF, floorSize = pcall(function()
        return floorModel:GetPivot(), floorModel:GetExtentsSize()
    end)
    if not ok or typeof(floorCF) ~= "CFrame" or typeof(floorSize) ~= "Vector3" then
        return true
    end
    local localPosition = floorCF:PointToObjectSpace(position)
    local horizontalPadding = 800
    return math.abs(localPosition.X) <= floorSize.X * 0.5 + horizontalPadding
        and math.abs(localPosition.Z) <= floorSize.Z * 0.5 + horizontalPadding
end
-- [A4] Cache workspace direct-child folder lookups (getLiveMobs runs every 0.08s
--      and used to do 3 string-based FindFirstChild calls each time).
local _mobFolderCache = { at = 0, enemies = nil, boss = nil, chars = nil }
local function getMobFolders()
    local nowF = os.clock()
    local e, b, c = _mobFolderCache.enemies, _mobFolderCache.boss, _mobFolderCache.chars
    if (nowF - _mobFolderCache.at > 1.0) or (e == nil) or (e.Parent ~= workspace) then
        _mobFolderCache.at = nowF
        e = workspace:FindFirstChild("Enemies")
        b = workspace:FindFirstChild("Boss")
        c = workspace:FindFirstChild("Characters")
        _mobFolderCache.enemies, _mobFolderCache.boss, _mobFolderCache.chars = e, b, c
    end
    return e, b, c
end

local getLiveMobs = (function(myPos, range, excludeBosses, floorModel)
    LPH_ATTRIBUTES(VM(NONE))
    local enemies, boss, chars = getMobFolders()
    local folders = {}
    if enemies then folders[#folders + 1] = enemies end
    if boss then folders[#folders + 1] = boss end
    if chars and CONFIG.BringScanCharacters ~= false then folders[#folders + 1] = chars end
    if floorModel then folders[#folders + 1] = floorModel end
    local list, seen = {}, {}
    local function addMob(mob)
        if seen[mob] or not mob:IsA("Model") then return end
        seen[mob] = true
        if isRealMob(mob) and not (excludeBosses and isBringBossMob(mob)) then
            local mobHRP = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
            if mobHRP and mobHRP:IsA("BasePart") then
                local p = mobHRP.Position
                local dxz = Vector2.new(p.X - myPos.X, p.Z - myPos.Z).Magnitude
                local withinVerticalRange = floorModel ~= nil or math.abs(p.Y - myPos.Y) <= 1200
                if dxz == dxz and dxz <= range and withinVerticalRange
                    and isWithinBringFloor(floorModel, p) then
                    list[#list + 1] = { mob = mob, hrp = mobHRP, dist = dxz }
                end
            end
        end
    end
    for _, folder in ipairs(folders) do
        local queue = folder:GetChildren()
        local cursor = 1
        while cursor <= #queue do
            local instance = queue[cursor]
            cursor = cursor + 1
            if instance:IsA("Model") then
                addMob(instance)
                if not instance:FindFirstChildOfClass("Humanoid") then
                    for _, child in ipairs(instance:GetChildren()) do
                        if child:IsA("Folder") or child:IsA("Model") then
                            queue[#queue + 1] = child
                        end
                    end
                end
            elseif instance:IsA("Folder") then
                for _, child in ipairs(instance:GetChildren()) do
                    if child:IsA("Folder") or child:IsA("Model") then
                        queue[#queue + 1] = child
                    end
                end
            end
        end
    end
    table.sort(list, function(a, b) return a.dist < b.dist end)
    return list
end)
local getMobBelowPlayer = (function(myPos, threshold)
    LPH_ATTRIBUTES(VM(NONE))
    threshold = threshold or 12
    local folders = {}
    local enemies0, boss0 = getMobFolders()
    if enemies0 then folders[#folders + 1] = enemies0 end
    if boss0 then folders[#folders + 1] = boss0 end
    local best, bestDist = nil, threshold
    for _, folder in ipairs(folders) do
        if folder then
            for _, mob in ipairs(mobModels(folder)) do
                if isRealMob(mob) then
                    local mobHRP = mob:FindFirstChild("HumanoidRootPart") or (mob:IsA("Model") and mob.PrimaryPart)
                    local xzDist = mobHRP
                        and Vector2.new(mobHRP.Position.X - myPos.X, mobHRP.Position.Z - myPos.Z).Magnitude
                    if xzDist and xzDist == xzDist and xzDist < bestDist then
                        bestDist = xzDist
                        best = mob
                    end
                end
            end
        end
    end
    return best
end)
-- [A2] Hoist the two per-tick closures out of applyToMob into named functions.
--      Statements and their order are unchanged; only closure allocation is gone.
local function applyMobMotion(mhrp, bp, isLocked, maxSpeed, center, pos, mag, targetPos)
    mhrp.AssemblyAngularVelocity = Vector3.zero
    if isLocked then
        if mag <= 1.5 then
            mhrp.AssemblyLinearVelocity = Vector3.zero
        else
            local v = mhrp.AssemblyLinearVelocity
            if v.Magnitude > maxSpeed then
                mhrp.AssemblyLinearVelocity = v.Unit * maxSpeed
            end
        end
    else
        if mag > 450 then
            local dxp, dyp, dzp = center.X - pos.X, center.Y - pos.Y, center.Z - pos.Z
            local dp = math.sqrt(dxp*dxp + dyp*dyp + dzp*dzp)
            if dp > 0.5 then
                local sp = math.min(maxSpeed * 0.6, dp * 3)
                mhrp.AssemblyLinearVelocity = Vector3.new(
                    dxp / dp * sp, dyp / dp * sp, dzp / dp * sp)
            end
        else
            local capSpeed = maxSpeed
            local brakeDist = tonumber(CONFIG.BringBrakeDist) or 100
            if mag < brakeDist then
                capSpeed = math.max(maxSpeed * (mag / brakeDist), tonumber(CONFIG.BringBrakeMinSpeed) or 30)
            end
            local v = mhrp.AssemblyLinearVelocity
            if v.Magnitude > capSpeed then
                mhrp.AssemblyLinearVelocity = v.Unit * capSpeed
            end
        end
    end
    bp.Position = targetPos
end
local function applyMobWalkSpeed(mob, mobHum, mhrp)
    local hum = mobHum[mob] or mob:FindFirstChildOfClass("Humanoid")
    mobHum[mob] = hum
    if hum and hum.WalkSpeed ~= 0 then hum.WalkSpeed = 0 end
end
local bringMonsterLoop = (function()
    return function()
        LPH_ATTRIBUTES(VM(NONE))

        local TICK        = tonumber(CONFIG.BringTick) or 0.05
        local SCAN_EVERY  = tonumber(CONFIG.BringScanInterval) or 0.15
        local SPREAD      = tonumber(CONFIG.BringSpread) or 0
        local PULL_STEP   = tonumber(CONFIG.BringPullStep) or 120
        local P_CONST     = tonumber(CONFIG.BringZeroP) or 25000
        local D_CONST     = tonumber(CONFIG.BringZeroD) or 600
        local LOCK_P      = tonumber(CONFIG.BringLockP) or 8000
        local LOCK_DIST   = tonumber(CONFIG.BringLockDist) or 8
        local Y_FLAT      = tonumber(CONFIG.BringYFlat) or 200
        local Y_BAND      = tonumber(CONFIG.BringYBand) or 450
        local MAX_SPEED   = tonumber(Config.BringSpeed) or tonumber(CONFIG.BringMaxSpeed) or 300
        local YANK_DIST   = tonumber(CONFIG.BringYankDist) or 14
        local YANK_STEP   = tonumber(CONFIG.BringYankStep) or 40
        local FAR_DRAG    = tonumber(CONFIG.BringFarDrag) or 0
        local STUCK_TIME  = tonumber(CONFIG.BringStuckTime) or 0.9
        local STUCK_DIST  = tonumber(CONFIG.BringStuckDist) or 26
        local HOLD_RADIUS = tonumber(CONFIG.BringFocusRange) or 60
        local HOLD_LOST   = tonumber(CONFIG.BringHoldLost) or 1.2
        local ANCHOR_MAX  = tonumber(CONFIG.BringAnchorMax) or 400
        local UNANCHOR    = CONFIG.BringUnanchor ~= false
        local YANK_ON     = CONFIG.BringYank ~= false

        local FIXED_POINT = CONFIG.BringFixedPoint ~= false
        local HOLD_SHIFT  = tonumber(CONFIG.BringHoldShift) or 12
        local FORCE_V     = Vector3.new(1e6, 1e6, 1e6)
        local GOLDEN      = 2.399963229728653
        local OWNER_RETRY = tonumber(Config.BringOwnerRetry) or 0.35
        local bossPauseSince = nil

        local function bossFloorActive()
            if CONFIG.BringPauseOnBoss ~= true then return false end
            return BossFloors.IsBoss(State.LockedLevel) == true
        end
        local lastBringFloor        = State.LockedLevel
        local lastMobCount          = 1
        local floorClearedAt        = -math.huge
        local floorChangePauseUntil = 0
        local holdEmptySince        = nil
        local mobCache, mobCacheAt  = nil, 0
        local ownerClaimAt          = 0
        local simRadiusAt           = 0
        local fallbackAt            = 0

        local mobHum     = setmetatable({}, { __mode = "k" })
        local mobWalkAt  = setmetatable({}, { __mode = "k" })
        local mobLastD   = setmetatable({}, { __mode = "k" })
        local mobStuckAt = setmetatable({}, { __mode = "k" })
        local mobHpWatch = setmetatable({}, { __mode = "k" })
        local mobPendAt  = setmetatable({}, { __mode = "k" })

        local mobBossFlag = setmetatable({}, { __mode = "k" })

        local mobOwnedV  = setmetatable({}, { __mode = "k" })
        local mobOwnedAt = setmetatable({}, { __mode = "k" })

        local mobSeenAt  = setmetatable({}, { __mode = "k" })

        local bringLockPos = setmetatable({}, { __mode = "k" })
        local mobCollideAt = setmetatable({}, { __mode = "k" })
        local freeIdx    = {}
        local nextIdx    = 0
        local function takeIdx()
            local n = #freeIdx
            if n > 0 then
                local v = freeIdx[n]
                freeIdx[n] = nil
                return v
            end
            nextIdx = nextIdx + 1
            return nextIdx
        end

        local function dropMob(mob)
            local idx = bringSlots[mob]
            if idx then freeIdx[#freeIdx + 1] = idx end
            bringBodyPositions[mob] = nil
            mobHum[mob], mobWalkAt[mob], mobLastD[mob] = nil, nil, nil
            mobStuckAt[mob] = nil
            bringLockPos[mob] = nil
            mobOwnedV[mob], mobOwnedAt[mob] = nil, nil
            mobSeenAt[mob] = nil
            cleanBringBodyPos(mob)
        end

        local function slotOffset(center, idx)
            local i = idx or 1
            if i < 1 then i = 1 end
            if SPREAD <= 0 then
                return Vector3.new(center.X, center.Y, center.Z)
            end
            local r = SPREAD * math.sqrt(i)
            local a = i * GOLDEN
            return Vector3.new(center.X + math.cos(a) * r, center.Y, center.Z + math.sin(a) * r)
        end
        local function applyToMob(mob, mhrp, center, pileY, now)
            local pos = mhrp.Position
            mobSeenAt[mob] = now
            if pos.X ~= pos.X or pos.Y ~= pos.Y or pos.Z ~= pos.Z then
                return false, false, false, false
            end
            local ownedPre
            do
                local oat0 = mobOwnedAt[mob]
                if oat0 and (now - oat0) < 0.5 then
                    ownedPre = mobOwnedV[mob] == true
                else
                    ownedPre = isLocalNetworkOwner(mhrp)
                    mobOwnedV[mob] = ownedPre
                    mobOwnedAt[mob] = now
                end
            end
            if not ownedPre and not bringBodyPositions[mob] then
                return false, false, ownedPre, false
            end
            local idx = bringSlots[mob]
            if not idx then
                idx = takeIdx()
                bringSlots[mob] = idx
            end
            local bp = bringBodyPositions[mob]
            local fresh = false
            if typeof(bp) ~= "Instance" or not bp.Parent then
                if typeof(bp) == "Instance" then
                    pcall(function() bp:Destroy() end)
                end
                bp = Instance.new("BodyPosition")
                bp.Name     = "DungeonBringBodyPos"
                bp.MaxForce = FORCE_V

                local mMass = 1
                pcall(function() mMass = mhrp.AssemblyMass or 1 end)
                if type(mMass) ~= "number" or mMass ~= mMass or mMass < 1 then mMass = 1 end
                bp.P        = P_CONST * math.clamp(mMass, 1, 6)
                bp.D        = D_CONST
                bp.Position = pos
                bp.Parent   = mhrp
                bringBodyPositions[mob] = bp
                bringLocked[mob] = nil
                fresh = true
                pcall(function()
                    for _, part in ipairs(mob:GetDescendants()) do
                        if part:IsA("BasePart") then
                            part.CollisionGroup = "DungeonBringMobs"
                        end
                    end
                end)
            end
            if not bringLocked[mob] and CONFIG.BringPassWall == true then
                local cat = mobCollideAt[mob]
                if fresh or not cat or (now - cat) > 2 then
                    mobCollideAt[mob] = now
                    pcall(function()
                        for _, part in ipairs(mob:GetDescendants()) do
                            if part:IsA("BasePart") and part.CanCollide then
                                part.CanCollide = false
                            end
                        end
                    end)
                end
            end

            if not bringLocked[mob] then
                local fyR = State.FloorY
                local rescueMargin = tonumber(CONFIG.BringFallRescueY) or 40
                local outY = (fyR ~= nil) and (pos.Y < fyR - rescueMargin)
                local dxR, dzR = pos.X - center.X, pos.Z - center.Z
                local outXZ = (dxR * dxR + dzR * dzR) > 4000000
                if outY or outXZ then
                    local rx = center.X + (math.random() * 2 - 1) * 4
                    local rz = center.Z + (math.random() * 2 - 1) * 4
                    local ry = pileY
                    if fyR ~= nil and ry < fyR then ry = fyR + 3 end
                    pcall(function()
                        mhrp.CFrame = CFrame.new(Vector3.new(rx, ry, rz))
                        mhrp.AssemblyLinearVelocity = Vector3.zero
                        mhrp.AssemblyAngularVelocity = Vector3.zero
                    end)
                    mobStuckAt[mob] = nil
                    mobPendAt[mob] = nil
                    State.BringRescueCount = (State.BringRescueCount or 0) + 1
                    return false, false, ownedPre, false
                end
            end
            local owned = ownedPre
            local anch = false
            pcall(function() anch = (mhrp.Anchored == true) end)
            local lockPos = bringLockPos[mob]
            local targetPos
            local destPos
            if lockPos then

                local sdx, sdz = center.X - lockPos.X, center.Z - lockPos.Z
                local sdxz = math.sqrt(sdx*sdx + sdz*sdz)
                if sdxz > HOLD_SHIFT then
                    local kL = HOLD_SHIFT / sdxz
                    lockPos = Vector3.new(lockPos.X + sdx * kL, lockPos.Y, lockPos.Z + sdz * kL)
                    bringLockPos[mob] = lockPos
                elseif sdxz > 0.5 then
                    lockPos = Vector3.new(center.X, lockPos.Y, center.Z)
                    bringLockPos[mob] = lockPos
                end

                local dyL = pileY - lockPos.Y
                local fyL = State.FloorY
                local belowL = (fyL ~= nil)
                    and (lockPos.Y < fyL - (tonumber(CONFIG.BringBelowFloorY) or 25))
                if math.abs(dyL) > 1 and (math.abs(dyL) <= 600 or belowL) then
                    lockPos = Vector3.new(lockPos.X, lockPos.Y + dyL * 0.15, lockPos.Z)
                end
                if fyL ~= nil and lockPos.Y < fyL then
                    lockPos = Vector3.new(lockPos.X, fyL, lockPos.Z)
                end
                if lockPos then bringLockPos[mob] = lockPos end
                destPos = lockPos
            else

                local slot = FIXED_POINT and Vector3.new(center.X, center.Y, center.Z)
                    or slotOffset(center, idx)
                local ty = pos.Y
                local fyA = State.FloorY
                local belowA = (fyA ~= nil)
                    and (pos.Y < fyA - (tonumber(CONFIG.BringBelowFloorY) or 25))
                if CONFIG.BringUnifyY ~= false or belowA then
                    local dy0 = pileY - pos.Y
                    if math.abs(dy0) <= Y_FLAT or belowA then ty = pileY end
                end
                if fyA ~= nil and ty < fyA then ty = pileY end
                destPos = Vector3.new(slot.X, ty, slot.Z)
                targetPos = destPos
            end
            if not targetPos then
                targetPos = lockPos
            end
            local dx, dyy, dz = 0, 0, 0
            local mag = 0
            if targetPos then
                dx = targetPos.X - pos.X
                dyy = targetPos.Y - pos.Y
                dz = targetPos.Z - pos.Z
                mag = math.sqrt(dx * dx + dyy * dyy + dz * dz)
                if not bringLocked[mob] then
                    if mag <= LOCK_DIST then
                        bringLocked[mob] = true
                        pcall(function()
                            bp.P = LOCK_P

                            mhrp.AssemblyLinearVelocity = Vector3.zero
                        end)
                        if CONFIG.BringRestoreCollideOnLock ~= false then
                            pcall(function()
                                for _, part in ipairs(mob:GetDescendants()) do
                                    if part:IsA("BasePart") and not part.CanCollide then
                                        part.CanCollide = true
                                    end
                                end
                            end)
                            mobCollideAt[mob] = nil
                        end

                        bringLockPos[mob] = targetPos
                        lockPos = targetPos
                    elseif mag > PULL_STEP then

                        local k = PULL_STEP / mag
                        targetPos = Vector3.new(pos.X + dx * k, pos.Y + dyy * k, pos.Z + dz * k)
                    end
                end
            end
            local unstuck = false
            if not owned then

                local p0 = mobPendAt[mob]
                if not p0 then
                    mobPendAt[mob] = now
                elseif now - p0 >= 0.8 then
                    mobPendAt[mob] = now + 0.8
                    if anch and UNANCHOR then
                        pcall(function()
                            if typeof(setproperty) == "function" then
                                setproperty(mhrp, "Anchored", false)
                            else
                                mhrp.Anchored = false
                            end
                            if canSetOwner(mhrp) then
                                mhrp:SetNetworkOwner(player)
                            end
                        end)
                    end
                end
            else
                mobPendAt[mob] = nil
            end

            if FAR_DRAG > 0 and mag > FAR_DRAG then

                local step = math.min(
                    math.clamp(mag * 0.3, 24, YANK_STEP),
                    math.max(mag - 8, 4)
                )
                local k2 = step / mag
                local nx = pos.X + dx * k2
                local ny = pos.Y + dyy * k2
                local nz = pos.Z + dz * k2
                pcall(function()
                    mhrp.CFrame = CFrame.new(nx, ny, nz)
                    mhrp.AssemblyLinearVelocity = Vector3.zero
                end)
                targetPos = Vector3.new(nx, ny, nz)
                mobStuckAt[mob] = nil
            end
            if owned and not bringLocked[mob] then

                if mag > STUCK_DIST then
                    local lastD = mobLastD[mob]
                    if lastD and (lastD - mag) < 1.0 then
                        local st = mobStuckAt[mob] or now
                        mobStuckAt[mob] = st
                        if now - st >= STUCK_TIME then

                            local dest = Vector3.new(destPos.X, math.max(destPos.Y, pos.Y), destPos.Z)
                            pcall(function()
                                mhrp.CFrame = CFrame.new(dest)
                                mhrp.AssemblyLinearVelocity = Vector3.zero
                            end)
                            mobStuckAt[mob] = now + 1.5
                            targetPos = dest
                            mag = 0
                            unstuck = true
                        end
                    else
                        mobStuckAt[mob] = nil
                    end
                else
                    mobStuckAt[mob] = nil
                end
            end
            mobLastD[mob] = mag
            pcall(applyMobMotion, mhrp, bp, bringLocked[mob] == true, MAX_SPEED, center, pos, mag, targetPos)
            if fresh or (now - (mobWalkAt[mob] or 0) >= 0.5) then
                mobWalkAt[mob] = now
                pcall(applyMobWalkSpeed, mob, mobHum, mhrp)
            end
            if anch and UNANCHOR and owned then
                pcall(function()
                    if typeof(setproperty) == "function" then
                        setproperty(mhrp, "Anchored", false)
                    else
                        mhrp.Anchored = false
                    end
                end)
            end
            return bringLocked[mob] == true, anch, owned, unstuck
        end

        local function scanFloorMobs(myPos, range)
            local out = {}
            local mapObj = workspace:FindFirstChild("Map")
            local dungeonObj = mapObj and mapObj:FindFirstChild("Dungeon")
            local floorModel = dungeonObj and dungeonObj:FindFirstChild(tostring(State.LockedLevel))
            if not floorModel then return out end
            local visited = 0
            local function walk(node, depth)
                for _, child in ipairs(node:GetChildren()) do
                    visited = visited + 1
                    if visited > 4000 then return end
                    local isModel = child:IsA("Model")
                    if isModel and child:FindFirstChildOfClass("Humanoid") then
                        if isRealMob(child) then
                            local h3 = child:FindFirstChild("HumanoidRootPart") or (child:IsA("Model") and child.PrimaryPart)
                            if h3 and h3.Position then
                                local d = (h3.Position - myPos).Magnitude
                                if d == d and d <= range then
                                    out[#out + 1] = { mob = child, hrp = h3, dist = d }
                                end
                            end
                        end
                    elseif depth < 6 and (child:IsA("Folder") or isModel) then
                        walk(child, depth + 1)
                    end
                end
            end
            walk(floorModel, 0)
            table.sort(out, function(a, b) return a.dist < b.dist end)
            return out
        end

        State.BringWorkers = State.BringWorkers or setmetatable({}, { __mode = "k" })
        State.BringCtx     = State.BringCtx or { center = nil, pileY = 0 }
        local bringWorkers = State.BringWorkers
        local function ensureBringWorker(mob, mhrp)
            if bringWorkers[mob] then return end
            bringWorkers[mob] = true
            task.spawn(function()
                repeat
                    local cx = State.BringCtx
                    if cx.center then
                        pcall(applyToMob, mob, mhrp, cx.center, cx.pileY, os.clock())
                    end
                    task.wait(0.04)
                until not (scriptRunning and mob.Parent and bringBodyPositions[mob])
                bringWorkers[mob] = nil
            end)
        end
        while scriptRunning do
            local frameStart = os.clock()
            local now = frameStart
            local curFloor = State.LockedLevel
            if curFloor ~= lastBringFloor then
                lastBringFloor = curFloor

                mobCache, mobCacheAt = nil, 0
                State.BringHoldPoint    = nil
                State.BringGatherCenter = nil
                State.BringPilePoint    = nil
                bringAnchorMob = nil
                holdEmptySince = nil
                if now - floorClearedAt < 60 then
                    floorChangePauseUntil = now + 0.1
                end
            end
            local floorChangePaused = now < floorChangePauseUntil

            local bossPaused = bossFloorActive()
            if bossPaused then
                bossPauseSince = bossPauseSince or now
            else
                bossPauseSince = nil
            end
            local paused = (not Config.BringMonsterEnabled)
                or (not State.AutoFarm)
                or bossPaused
                or floorChangePaused
            if paused then

                local hardPause = (not Config.BringMonsterEnabled)
                    or (not State.AutoFarm)
                    or bossPaused
                local keepHeld = (CONFIG.BringNeverRelease ~= false)
                    and Config.BringMonsterEnabled
                    and next(bringBodyPositions) ~= nil
                if hardPause and next(bringBodyPositions) ~= nil and not keepHeld then
                    local toClean = {}
                    for mob in pairs(bringBodyPositions) do toClean[#toClean + 1] = mob end
                    for _, mob in ipairs(toClean) do dropMob(mob) end
                end
                if keepHeld then
                    local holdC = State.BringHoldPoint or State.BringPilePoint or State.BringGatherCenter
                    local goneList = nil
                    for mP, bpP in pairs(bringBodyPositions) do
                        if not mP.Parent or typeof(bpP) ~= "Instance" or not bpP.Parent then
                            goneList = goneList or {}
                            goneList[#goneList + 1] = mP
                        else
                            local tgtP = bringLockPos[mP] or holdC
                            if tgtP then
                                pcall(function()
                                    bpP.Position = tgtP
                                    local rP = mP:FindFirstChild("HumanoidRootPart")
                                        or (mP:IsA("Model") and mP.PrimaryPart)
                                    if rP then
                                        rP.AssemblyLinearVelocity  = Vector3.zero
                                        rP.AssemblyAngularVelocity = Vector3.zero
                                    end
                                end)
                            end
                        end
                    end
                    if goneList then
                        for _, mob in ipairs(goneList) do dropMob(mob) end
                    end
                elseif hardPause then
                    bringAnchorMob = nil
                    nextIdx        = 0
                    freeIdx        = {}
                    State.BringGatherCenter = nil
                    State.BringHoldPoint    = nil
                    State.BringPilePoint    = nil
                end
                holdEmptySince = nil
                mobCache, mobCacheAt = nil, 0
                State.BringSimRadius    = nil
                if not Config.BringMonsterEnabled then
                    State.BringInfo = " | " .. T("聚怪暫停", "bring paused") .. "(" .. T("未開啟", "off") .. ")"
                elseif not State.AutoFarm then
                    State.BringInfo = " | " .. T("聚怪暫停", "bring paused") .. "(" .. T("未開自動農場", "no autofarm") .. ")"
                elseif floorChangePaused then
                    local remain = math.ceil(floorChangePauseUntil - now)
                    State.BringInfo = " | " .. T("聚怪暫停", "bring paused")
                        .. "(" .. T("換關等待 ", "floor change ") .. tostring(remain) .. "s)"
                else
                    local secs = bossPauseSince and math.floor(now - bossPauseSince) or 0
                    State.BringInfo = " | " .. T("聚怪暫停", "bring paused")
                        .. "(" .. T("第 ", "floor ") .. tostring(State.LockedLevel)
                        .. T(" 關（王關）", " boss floor") .. " " .. tostring(secs) .. "s)"
                end
            else
                local char  = player and player.Character
                local myHrp = char and char:FindFirstChild("HumanoidRootPart")
                if myHrp then
                    local myPos = myHrp.Position

                    if now - simRadiusAt >= 0.5 then
                        simRadiusAt = now

                        local simR = tonumber(CONFIG.BringSimRadius) or 500
                        pcall(sethiddenproperty, player, "SimulationRadius",    simR)
                        pcall(sethiddenproperty, player, "MaxSimulationRadius", simR)
                        State.BringSimRadius = simR
                    end
                    local scanRange = tonumber(Config.BringMonsterRange) or 0
                    if scanRange <= 0 then scanRange = math.huge end
                    if not mobCache or now - mobCacheAt >= SCAN_EVERY then
                        mobCache   = getLiveMobs(myPos, scanRange)

                        do
                            local mapObj0 = workspace:FindFirstChild("Map")
                            local dun0 = mapObj0 and mapObj0:FindFirstChild("Dungeon")
                            local lvl0 = State.LockedLevel
                            local fm0 = dun0 and lvl0 and dun0:FindFirstChild(tostring(lvl0))
                            if fm0 then
                                local okP, fy0 = pcall(function() return fm0:GetPivot().Position.Y end)
                                State.FloorY = (okP and type(fy0) == "number") and fy0 or nil
                            else
                                State.FloorY = nil
                            end
                        end
                        if #mobCache > 1 then
                            local fyS = State.FloorY
                            local mS = tonumber(CONFIG.BringBelowFloorY) or 25
                            table.sort(mobCache, function(a, b)
                                if fyS then
                                    local ab = (a.hrp and a.hrp.Position.Y < fyS - mS) and true or false
                                    local bb = (b.hrp and b.hrp.Position.Y < fyS - mS) and true or false
                                    if ab ~= bb then return ab end
                                end
                                return (a.dist or 0) < (b.dist or 0)
                            end)
                        end
                        mobCacheAt = now
                    end
                    local mobs = mobCache or {}

                    if now - fallbackAt >= 1.0 then
                        fallbackAt = now
                        local extra = scanFloorMobs(myPos, scanRange)
                        if #extra > 0 then
                            if #mobs == 0 then
                                mobs     = extra
                                mobCache = extra
                            else
                                local have = {}
                                for i = 1, #mobs do have[mobs[i].mob] = true end
                                local added = false
                                for i = 1, #extra do
                                    if not have[extra[i].mob] then
                                        mobs[#mobs + 1] = extra[i]
                                        added = true
                                    end
                                end
                                if added then
                                    table.sort(mobs, function(a, b) return a.dist < b.dist end)
                                end
                            end
                        end
                    end

                    if now - ownerClaimAt >= OWNER_RETRY then
                        ownerClaimAt = now
                        for i = 1, #mobs do
                            local entry = mobs[i]
                            local hrp2 = entry.hrp

                            if hrp2 and hrp2.Parent and (entry.dist or 0) <= 1400 and canSetOwner(hrp2) then
                                pcall(function()
                                    if typeof(isnetworkowner) == "function" and isnetworkowner(hrp2) then
                                        return
                                    end
                                    hrp2:SetNetworkOwner(player)
                                end)
                            end
                        end
                    end
                    local aliveMobCount = 0
                    local soleMob, soleHum = nil, nil
                    for i = 1, #mobs do
                        local m0 = mobs[i].mob
                        local h = m0 and m0.Parent and m0:FindFirstChildOfClass("Humanoid")
                        if h and h.Health > 0 then
                            aliveMobCount = aliveMobCount + 1
                            soleMob, soleHum = m0, h
                        end
                    end

                    if aliveMobCount == 1 and soleMob and soleHum then
                        local soleRoot = soleMob:FindFirstChild("HumanoidRootPart") or (soleMob:IsA("Model") and soleMob.PrimaryPart)
                        local nearPlayer = soleRoot and (soleRoot.Position - myPos).Magnitude <= 250
                        if not nearPlayer then
                            mobHpWatch[soleMob] = nil
                        else
                            local rec = mobHpWatch[soleMob]
                            if not rec or rec.hp ~= soleHum.Health then
                                mobHpWatch[soleMob] = { hp = soleHum.Health, at = now }
                            elseif now - rec.at >= 8 then
                                State.RuntimeIgnored[soleMob] = true
                                mobHpWatch[soleMob] = nil
                                mobCache = nil
                                warn("[Bring] The last mob has not lost health for 8 seconds; skipping it automatically: " .. tostring(soleMob.Name))
                            end
                        end
                    end
                    if aliveMobCount == 0 and lastMobCount > 0 then
                        floorClearedAt = now
                    end
                    lastMobCount = aliveMobCount

                    local hold = State.BringHoldPoint
                    local wantMob  = State.CurrentTarget
                    local wantRoot = nil
                    if wantMob and wantMob.Parent then
                        wantRoot = wantMob:IsA("BasePart") and wantMob
                            or (wantMob:FindFirstChild("HumanoidRootPart") or (wantMob:IsA("Model") and wantMob.PrimaryPart))
                        if wantRoot then
                            local wh = wantMob:FindFirstChildOfClass("Humanoid")
                            if wh and wh.Health <= 0 then wantRoot = nil end
                        end
                    end
                    local holdFar = (hold == nil)
                        or (Vector2.new(hold.X - myPos.X, hold.Z - myPos.Z).Magnitude > HOLD_RADIUS)
                        or (holdEmptySince ~= nil and (now - holdEmptySince) >= HOLD_LOST)
                    if wantRoot and wantRoot.Position then

                        local wp = wantRoot.Position
                        local cur = State.BringHoldPoint
                        if cur then
                            local ddx, ddz = wp.X - cur.X, wp.Z - cur.Z
                            local dxz = math.sqrt(ddx*ddx + ddz*ddz)
                            local holdStep = tonumber(CONFIG.BringHoldStep) or 25
                            if dxz > holdStep then
                                cur = Vector3.new(cur.X + ddx / dxz * holdStep, cur.Y, cur.Z + ddz / dxz * holdStep)
                            else
                                cur = Vector3.new(wp.X, cur.Y, wp.Z)
                            end

                            local dyH = wp.Y - cur.Y
                            if math.abs(dyH) > 25 then dyH = (dyH > 0 and 25 or -25) end
                            cur = Vector3.new(cur.X, cur.Y + dyH, cur.Z)
                        else
                            cur = Vector3.new(wp.X, wp.Y, wp.Z)
                        end
                        State.BringHoldPoint = cur
                        bringAnchorMob = wantMob
                        hold = State.BringHoldPoint
                        holdEmptySince = nil
                    elseif holdFar then

                        local cHrp = nil

                        local fullE, fullD = nil, math.huge
                        local anyE,  anyD  = nil, math.huge
                        for i = 1, #mobs do
                            local e = mobs[i]
                            if e.hrp and e.hrp.Parent then
                                local h = e.mob and e.mob:FindFirstChildOfClass("Humanoid")
                                local d = (e.hrp.Position - myPos).Magnitude
                                if h and h.MaxHealth > 0 and h.Health >= h.MaxHealth * 0.99 then
                                    if d < fullD then fullD = d; fullE = e end
                                end
                                if d < anyD then anyD = d; anyE = e end
                            end
                        end
                        local bestE = fullE or anyE
                        local bestD = fullE and fullD or anyD
                        if bestE and (not bestD or bestD <= ANCHOR_MAX * 2) then
                            cHrp = bestE.hrp
                            bringAnchorMob = bestE.mob
                        end
                        if cHrp and cHrp.Position then
                            State.BringHoldPoint = Vector3.new(cHrp.Position.X, cHrp.Position.Y, cHrp.Position.Z)
                        else
                            State.BringHoldPoint = Vector3.new(myPos.X, myPos.Y, myPos.Z)
                            bringAnchorMob = nil
                        end
                        hold = State.BringHoldPoint
                        holdEmptySince = nil
                    end
                    local pileY = hold.Y
                    if not bringAnchorMob then

                        pileY = myPos.Y - (tonumber(CONFIG.AboveMonsterOffset) or 4)
                    end
                    local fyP = State.FloorY
                    if fyP ~= nil and CONFIG.BringClampPileY ~= false and pileY < fyP then
                        pileY = fyP
                    end
                    local liftY = tonumber(CONFIG.BringPileLiftY) or 0
                    if liftY ~= 0 then pileY = pileY + liftY end
                    local center = Vector3.new(hold.X, pileY, hold.Z)
                    State.BringPilePoint    = center
                    State.BringGatherCenter = center

                    State.BringCtx.center = center
                    State.BringCtx.pileY  = pileY

                    local droppedCount = 0
                    local dead = nil
                    for mob in pairs(bringBodyPositions) do
                        local hum = mobHum[mob] or mob:FindFirstChildOfClass("Humanoid")
                        local mhrp2 = mob.Parent and (mob:FindFirstChild("HumanoidRootPart") or (mob:IsA("Model") and mob.PrimaryPart))
                        local aliveNow = hum ~= nil and hum.Health > 0

                        if not mob.Parent or not hum or hum.Health <= 0 or not mhrp2 then
                            if (not mob.Parent) and aliveNow then
                                State.BringLostCount = (State.BringLostCount or 0) + 1
                                State.BringLostName = tostring(mob.Name)
                                State.BringLostAt = os.clock()
                            end
                            dead = dead or {}
                            dead[#dead + 1] = mob
                        end
                    end
                    if dead then
                        for _, mob in ipairs(dead) do dropMob(mob) end
                        droppedCount = #dead
                    end

                    local held, lockedCount, pend = 0, 0, 0
                    local ySkip, anchoredCount, tickErr, unstuckCount, nearHold = 0, 0, 0, 0, 0
                    local pinnedCount = 0

                    local workerCount = 0
                    for _ in pairs(bringWorkers) do workerCount = workerCount + 1 end
                    local workerFull = workerCount >= 150
                    for i = 1, #mobs do
                        local entry = mobs[i]
                        local mob, mhrp = entry.mob, entry.hrp
                        if bringLocked[mob] and mob.Parent and mhrp and mhrp.Parent then
                            held = held + 1
                            continue
                        end
                        if mhrp and mhrp.Parent and mob.Parent then
                            local hum0 = mobHum[mob] or mob:FindFirstChildOfClass("Humanoid")
                            mobHum[mob] = hum0
                            if hum0 then

                                local skipBoss = mobBossFlag[mob]
                                if skipBoss == nil then
                                    skipBoss = false
                                    local pp = mob.Parent
                                    if pp and pp.Name == "Boss" then
                                        skipBoss = true
                                    else
                                        local okB, isB = pcall(function()
                                            return mob:GetAttribute("Boss") == true
                                                or mob:GetAttribute("IsBoss") == true
                                        end)
                                        if okB and isB == true then skipBoss = true end
                                    end
                                    mobBossFlag[mob] = skipBoss
                                end
                                local dy = mhrp.Position.Y - pileY

                                local nearXZ = Vector2.new(
                                    mhrp.Position.X - center.X,
                                    mhrp.Position.Z - center.Z
                                ).Magnitude <= 400
                                local fyB = State.FloorY
                                local belowB = (fyB ~= nil)
                                    and (mhrp.Position.Y < fyB - (tonumber(CONFIG.BringBelowFloorY) or 25))
                                if skipBoss then

                                elseif belowB then
                                    if bringLocked[mob] then
                                        held = held + 1
                                    elseif not workerFull then
                                        ensureBringWorker(mob, mhrp)
                                        held = held + 1
                                    end
                                elseif math.abs(dy) > Y_BAND and not nearXZ then
                                    ySkip = ySkip + 1
                                else

                                    if bringLocked[mob] then
                                        held = held + 1
                                    elseif not workerFull then
                                        ensureBringWorker(mob, mhrp)
                                        held = held + 1
                                    end
                                end
                            end
                        end
                    end

                    do
                        local sHeld, sLocked, sNear = 0, 0, 0
                        for m2, bp2 in pairs(bringBodyPositions) do
                            if bp2 and bp2.Parent and m2.Parent then
                                sHeld = sHeld + 1
                                if bringLocked[m2] then sLocked = sLocked + 1 end
                                local r2 = m2:FindFirstChild("HumanoidRootPart") or (m2:IsA("Model") and m2.PrimaryPart)
                                if r2 and (r2.Position - center).Magnitude <= 45 then
                                    sNear = sNear + 1
                                end
                            end
                        end
                        held, lockedCount, nearHold = sHeld, sLocked, sNear
                        pend = math.max(0, #mobs - sHeld)
                    end

                    do
                        local pinned = 0
                        for mob in pairs(bringBodyPositions) do
                            local seenAt = mobSeenAt[mob]
                            if not seenAt or (now - seenAt) > 0.1 then
                                local lp = bringLockPos[mob]
                                local bp2 = bringBodyPositions[mob]
                                local h2 = mob.Parent and (mob:FindFirstChild("HumanoidRootPart") or (mob:IsA("Model") and mob.PrimaryPart))
                                if bp2 and bp2.Parent and h2 then
                                    local hp = h2.Position
                                    local tgt
                                    if lp then
                                        tgt = lp
                                    else

                                        if math.abs(hp.Y - center.Y) <= Y_BAND * 1.5 then
                                            tgt = center
                                        end
                                    end
                                    if tgt then

                                        pcall(function()
                                            bp2.Position = tgt
                                            if lp then
                                                h2.AssemblyLinearVelocity  = Vector3.zero
                                                h2.AssemblyAngularVelocity = Vector3.zero
                                            end
                                        end)
                                        pinned = pinned + 1
                                    end
                                end
                            end
                        end
                        if pinned > 0 then pinnedCount = pinned end
                    end
                    if nearHold == 0 then
                        holdEmptySince = holdEmptySince or now
                    else
                        holdEmptySince = nil
                    end
                    if now - (State._bringInfoAt or 0) >= 0.25 then
                        State._bringInfoAt = now
                        local extra = ""
                        if ySkip > 0 then extra = extra .. " " .. T("跳", "skip ") .. ySkip end
                        local lostN = State.BringLostCount or 0
                        if lostN > 0 then extra = extra .. " " .. T("消失", "lost ") .. lostN end
                        if anchoredCount > 0 then extra = extra .. " " .. T("錨", "anch ") .. anchoredCount end
                        if unstuckCount > 0 then extra = extra .. " " .. T("拉", "unstick ") .. unstuckCount end
                        if pend > 0 then extra = extra .. " " .. T("待", "pending ") .. pend end
                        if droppedCount > 0 then extra = extra .. " " .. T("放", "drop ") .. droppedCount end
                        if pinnedCount > 0 then extra = extra .. " " .. T("釘", "pin ") .. pinnedCount end
                        if tickErr > 0 then extra = extra .. " " .. T("錯", "err ") .. tickErr end
                        State.BringInfo = " | " .. T("聚", "Bring ") .. held
                            .. " " .. T("鎖", "lock ") .. lockedCount
                            .. " " .. T("掃", "scan ") .. #mobs
                            .. extra
                            .. " " .. (FIXED_POINT and T("定點", "fixed")
                                or (T("散", "spread ") .. string.format("%.1f", SPREAD)))
                    end
                end
            end

            local spent = os.clock() - frameStart
            if spent < TICK then task.wait(TICK - spent) else task.wait() end
        end
        local toClean = {}
        for mob in pairs(bringBodyPositions) do toClean[#toClean + 1] = mob end
        for _, mob in ipairs(toClean) do cleanBringBodyPos(mob) end
    end
end)()
task.spawn((function()
    local lastCrashWarn = 0
    while scriptRunning do
        local ok, err = pcall(bringMonsterLoop)
        if ok then break end
        if os.clock() - lastCrashWarn > 8 then
            lastCrashWarn = os.clock()
            warn("[Bring] Loop error; restarted automatically: " .. tostring(err))
        end
        task.wait(1)
    end
end))
local FRUIT_M1_LIST = {
    ["Blade-Blade"] = true,
    ["Pain-Pain"] = true,
    ["Kitsune-Kitsune"] = true,
    ["T-Rex-T-Rex"] = true,
    ["T-RexT-Rex"] = true,
}
local function isListedFruit(name)
    if not name then return false end
    if FRUIT_M1_LIST[name] then return true end
    local low = string.lower(name)
    if string.find(low, "kitsune", 1, true) then return true end

    if string.find(low, "trex", 1, true) then return true end
    if string.find(low, "t-rex", 1, true) then return true end
    return false
end

local fruitM1Loop = (function()
    LPH_ATTRIBUTES(VM(NONE))
    local m1Rotate    = 0
    local m1ListCache      = {}
    local m1ListTime       = 0
    local M1_SCAN_INTERVAL = 0.1
    while scriptRunning do
        if not Config.M1FruitEnabled then
            State.M1Shots = 0
            task.wait(0.1)
            continue
        end
        local m1MaxDist = math.clamp(Config.M1MaxDist or 18, 8, Config.AttackRange or 250)
        local Character = player.Character
        local hrp = Character and Character:FindFirstChild('HumanoidRootPart')
        local activeFruit = nil
        if Character and hrp then
            local heldTool = Character:FindFirstChildOfClass("Tool")
            if heldTool and (heldTool:GetAttribute('WeaponType') == 'Demon Fruit' or heldTool.ToolTip == "Blox Fruit") and heldTool:FindFirstChild("LeftClickRemote") then
                activeFruit = heldTool
            elseif M1Fruit and type(M1Fruit) == "userdata" and M1Fruit.Parent and M1Fruit:FindFirstChild("LeftClickRemote") then
                activeFruit = M1Fruit
            end
        end
        local listedFruit = (activeFruit ~= nil) and isListedFruit(activeFruit.Name)
        local minDelay = 0
        if listedFruit then
            minDelay = 0.04
        end
        local m1GateDist = listedFruit and (Config.AttackRange or 250) or m1MaxDist
        local clickDelay = Config.M1FruitDelay or 0
        if clickDelay < minDelay then
            clickDelay = minDelay
        end
        task.wait(clickDelay)
        if not State.AutoFarm then continue end
        if Config.OneShotEnabled and BossFloors.IsBoss(State.LockedLevel)
            and not bossM1GraceActive() then continue end
        if not Character or not hrp then continue end
        local hum = Character:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then continue end
        if not activeFruit then continue end
        local myPos = hrp.Position
        local attackRange = Config.AttackRange or 380
        local nowScan = os.clock()
        if nowScan - m1ListTime >= M1_SCAN_INTERVAL then
            m1ListTime = nowScan
            m1ListCache = getLiveMobs(myPos, attackRange)
            if Config.FastAttackPlayer then
                local chars = workspace:FindFirstChild("Characters")
                if chars then
                    for _, mob in ipairs(chars:GetChildren()) do
                        if mob ~= Character and mob:IsA("Model") and not isShadow(mob.Name) then
                            local mhrp = mob:FindFirstChild("HumanoidRootPart")
                            local mhum = mob:FindFirstChildOfClass("Humanoid")
                            if mhrp and mhum and mhum.Health > 0 then
                                local d = (mhrp.Position - myPos).Magnitude
                                if d <= attackRange then
                                    m1ListCache[#m1ListCache + 1] = { mob = mob, hrp = mhrp, dist = d }
                                end
                            end
                        end
                    end
                    table.sort(m1ListCache, function(a, b) return a.dist < b.dist end)
                end
            end
        end
        local m1Targets = {}
        for i = 1, #m1ListCache do
            local t = m1ListCache[i]
            local mhrp = t.hrp
            if mhrp and mhrp.Parent and t.mob and t.mob.Parent then
                local d = (mhrp.Position - myPos).Magnitude
                if d <= m1GateDist then
                    m1Targets[#m1Targets + 1] = { hrp = mhrp, mob = t.mob, dist = d }
                end
            end
        end
        if #m1Targets > 0 then
            local total    = #m1Targets
            local maxShots = listedFruit and 1 or math.clamp(Config.M1MaxShots or 4, 1, 10)
            local shots    = math.min(maxShots, total)
            State.M1Shots  = shots
            for k = 1, shots do
                local combo = 1
                local idx = ((m1Rotate + k - 1) % total) + 1
                local t = m1Targets[idx]
                local mhrp = t.hrp
                local mob  = t.mob
                local wasAnchored = true
                if not listedFruit and not bringLocked[mob] then
                    wasAnchored = false
                    pcall(function() wasAnchored = mhrp.Anchored end)
                    pcall(function()
                        mhrp.Anchored = true
                        mhrp.AssemblyLinearVelocity  = Vector3.zero
                        mhrp.AssemblyAngularVelocity = Vector3.zero
                        local ehum = mob:FindFirstChildOfClass("Humanoid")
                        if ehum then ehum.WalkSpeed = 0 end
                    end)
                end
                local dir = nil
                if mhrp and mhrp.Parent then
                    local dv = mhrp.Position - hrp.Position
                    if dv.Magnitude > 0.05 then dir = dv.Unit end
                end
                if not dir then
                    local aimMob = State.CurrentTarget
                    if aimMob and aimMob.Parent then
                        local ap = aimMob:FindFirstChild("HumanoidRootPart") or (aimMob:IsA("Model") and aimMob.PrimaryPart)
                        if ap then
                            local dv = ap.Position - hrp.Position
                            if dv.Magnitude > 0.05 and dv.Magnitude <= m1MaxDist then
                                dir = dv.Unit
                            end
                        end
                    end
                end
                if dir then
                    pcall(function()
                        activeFruit.LeftClickRemote:FireServer(dir, combo, true)
                    end)
                end
                if not wasAnchored then
                    task.defer(function()
                        pcall(function()
                            if mhrp and mhrp.Parent then mhrp.Anchored = false end
                        end)
                    end)
                end
            end
            m1Rotate = (m1Rotate + 1) % total
        else
            State.M1Shots = 0
        end
    end
end)
task.spawn(fruitM1Loop)
local getupval  = debug.getupvalue  or getupvalue
local setupval  = debug.setupvalue  or setupvalue
local getupvals = debug.getupvalues or getupvalues
local findShootRemote = (function()
    local Modules = ReplicatedStorage:FindFirstChild("Modules")
    local NetFolder = Modules and Modules:FindFirstChild("Net")
    if NetFolder then
        local exact = NetFolder:FindFirstChild("RE/ShootGunEvent")
        if exact and exact:IsA("RemoteEvent") and exact.Parent then return exact end
        for _, child in ipairs(NetFolder:GetChildren()) do
            if child:IsA("RemoteEvent") and child.Parent and child.Name:find("ShootGun", 1, true) then
                return child
            end
        end
        for _, child in ipairs(NetFolder:GetChildren()) do
            if child:IsA("RemoteEvent") and child.Parent then
                if not (child.Name:find("RegisterHit", 1, true) or child.Name:find("RegisterAttack", 1, true)) then
                    return child
                end
            end
        end
    end
    return nil
end)
local ShootGunEvent = Net:FindFirstChild("RE/ShootGunEvent") or findShootRemote() or Net:WaitForChild("RE/ShootGunEvent", 5) or nil
local ShootFunction = nil
local RemotesFolder = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage:WaitForChild("Remotes", 10)
local GunValidator = RemotesFolder and (RemotesFolder:FindFirstChild("Validator2") or RemotesFolder:WaitForChild("Validator2", 5))
local refreshCombatRemotes = (function()
    local Modules = ReplicatedStorage:FindFirstChild("Modules")
    local NetModule = Modules and Modules:FindFirstChild("Net")
    if NetModule then
        if not RegisterHit or RegisterHit.Parent == nil then
            RegisterHit = NetModule:FindFirstChild("RE/RegisterHit")
            if not RegisterHit then
                for _, child in ipairs(NetModule:GetChildren()) do
                    if child:IsA("RemoteEvent") and child.Name:find("RegisterHit", 1, true) then
                        RegisterHit = child
                        break
                    end
                end
            end
        end
        if not RegisterAttack or RegisterAttack.Parent == nil then
            RegisterAttack = NetModule:FindFirstChild("RE/RegisterAttack")
            if not RegisterAttack then
                for _, child in ipairs(NetModule:GetChildren()) do
                    if child:IsA("RemoteEvent") and child.Name:find("RegisterAttack", 1, true) then
                        RegisterAttack = child
                        break
                    end
                end
            end
        end
        if not ShootGunEvent or ShootGunEvent.Parent == nil then
            local newShootRemote = findShootRemote()
            if newShootRemote then
                ShootGunEvent = newShootRemote
            end
        end
    end
    if not GunValidator or GunValidator.Parent == nil then
        local Remotes = ReplicatedStorage:FindFirstChild("Remotes")
        local gv = Remotes and Remotes:FindFirstChild("Validator2")
        if gv then GunValidator = gv end
    end
end)
local function isRemoteValid(remote)
    return remote and remote.Parent and remote:IsDescendantOf(game)
end
local function freshVIdx()
    return { v21 = nil, v22 = nil, v23 = nil, v24 = nil, v25 = nil, v26 = nil, v27 = nil }
end
local V_Idx = freshVIdx()
local analyzeShootFunction = (function(f)
    if type(f) ~= "function" or not getupvals then return nil end
    local ok, uvs = pcall(getupvals, f)
    if not ok or type(uvs) ~= "table" or #uvs < 7 then return nil end
    local best
    for pivot = 4, (#uvs - 3) do
        local a, b, c, d = uvs[pivot], uvs[pivot - 2], uvs[pivot + 1], uvs[pivot + 2]
        local e, s2, g = uvs[pivot - 1], uvs[pivot - 3], uvs[pivot + 3]
        if type(a) == "number" and type(b) == "number" and type(c) == "number" and type(d) == "number"
            and type(e) == "number" and type(s2) == "number" and type(g) == "number"
            and c > 1 and d > 1 and a ~= 0 and b ~= 0
            and s2 == math.floor(s2) and e == math.floor(e) and g == math.floor(g)
            and s2 >= 0 and s2 < c and e >= 0 and g >= 0 then
            local v8 = s2 * b
            local v9 = (e * b + s2 * a) % c
            v9 = (v9 * c + v8) % d
            local code = math.floor(v9 / d * 16777215)
            if code >= 0 and code <= 16777215 then
                local score = 0
                if c > 1000 then score = score + 1 end
                if d > 1000 then score = score + 1 end
                if b > 1000 then score = score + 1 end
                if g > 0 then score = score + 1 end
                if #uvs >= 19 then score = score + 1 end
                if not best or score > best.score then
                    best = {
                        score = score,
                        idx = { v21 = pivot, v22 = pivot - 2, v25 = pivot - 1, v26 = pivot - 3,
                                v23 = pivot + 1, v24 = pivot + 2, v27 = pivot + 3 },
                    }
                end
            end
        end
    end
    return best
end)
local collectCandidates = (function()
    local pool = {}
    local Controllers = ReplicatedStorage:FindFirstChild("Controllers")
    local ccModule = Controllers and (Controllers:FindFirstChild("CombatController") or Controllers:WaitForChild("CombatController", 5))
    if not ccModule then return pool end
    local ok, cc = pcall(require, ccModule)
    if not ok or type(cc) ~= "table" or type(cc.Attack) ~= "function" then return pool end
    pool[#pool + 1] = cc.Attack
    if not getupvals then return pool end
    local layer1 = {}
    local ok1, uvs1 = pcall(getupvals, cc.Attack)
    if ok1 and type(uvs1) == "table" then
        for _, v in ipairs(uvs1) do
            if type(v) == "function" then
                layer1[#layer1 + 1] = v
                pool[#pool + 1] = v
            end
        end
    end
    for _, f in ipairs(layer1) do
        local ok2, uvs2 = pcall(getupvals, f)
        if ok2 and type(uvs2) == "table" then
            for _, v in ipairs(uvs2) do
                if type(v) == "function" then pool[#pool + 1] = v end
            end
        end
    end
    return pool
end)
local initDragonGun = (function()
    if ShootFunction and V_Idx.v21 then return end
    if not getupvals then return end
    local pool = collectCandidates()
    if #pool == 0 then return end
    local bestF, bestData, bestScore = nil, nil, -1
    for _, f in ipairs(pool) do
        local r = analyzeShootFunction(f)
        if r and r.score > bestScore then
            bestF, bestData, bestScore = f, r, r.score
        end
    end
    if bestF and bestData then
        ShootFunction = bestF
        V_Idx = bestData.idx
    else
        ShootFunction = nil
        V_Idx = freshVIdx()
    end
end)
local function GetValidator2()
    if not ShootFunction or not V_Idx.v21 then
        initDragonGun()
    end
    if not ShootFunction or not V_Idx.v21 or not getupval or not setupval then return 0, 0 end
    local okValues, v1, v2, v3, v4, v5, v6, v7 = pcall(function()
        return getupval(ShootFunction, V_Idx.v21), getupval(ShootFunction, V_Idx.v22),
            getupval(ShootFunction, V_Idx.v23), getupval(ShootFunction, V_Idx.v24),
            getupval(ShootFunction, V_Idx.v25), getupval(ShootFunction, V_Idx.v26),
            getupval(ShootFunction, V_Idx.v27)
    end)
    if not okValues or type(v1) ~= "number" or type(v2) ~= "number" or type(v3) ~= "number"
        or type(v4) ~= "number" or type(v5) ~= "number" or type(v6) ~= "number" or type(v7) ~= "number"
        or v3 == 0 or v4 == 0 then
        ShootFunction = nil
        V_Idx = freshVIdx()
        return 0, 0
    end
    local v8 = v6 * v2
    local v9 = (v5 * v2 + v6 * v1) % v3
    v9 = (v9 * v3 + v8) % v4
    v5 = math.floor(v9 / v3)
    v6 = v9 - v5 * v3
    v7 = v7 + 1
    local okSetup = pcall(function()
        setupval(ShootFunction, V_Idx.v25, v5)
        setupval(ShootFunction, V_Idx.v26, v6)
        setupval(ShootFunction, V_Idx.v27, v7)
    end)
    if not okSetup then
        ShootFunction = nil
        V_Idx = freshVIdx()
        return 0, 0
    end
    return math.floor(v9 / v4 * 16777215), v7
end
task.spawn((function()
    while scriptRunning do
        task.wait(3)
        pcall(refreshCombatRemotes)
        if not ShootFunction then
            pcall(function()
                local Modules = ReplicatedStorage:FindFirstChild("Modules")
                if Modules then
                    initDragonGun()
                end
            end)
        end
    end
end))
local LIMB_PARTS = {
    "Head", "UpperTorso", "LowerTorso",
    "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm",
    "LeftUpperLeg", "RightUpperLeg", "LeftLowerLeg", "RightLowerLeg",
    "HumanoidRootPart"
}
local getRandomLimb = (function(characterModel)
    if not characterModel then return nil end
    local available = {}
    for _, name in ipairs(LIMB_PARTS) do
        local part = characterModel:FindFirstChild(name)
        if part and part:IsA("BasePart") then
            available[#available + 1] = part
        end
    end
    if #available == 0 then return characterModel:FindFirstChild("HumanoidRootPart") or (characterModel:IsA("Model") and characterModel.PrimaryPart) end
    return available[math.random(1, #available)]
end)
local function fireShot(pos, hit)
    if not ShootFunction or not V_Idx.v21 then initDragonGun() end
    if not ShootFunction or not V_Idx.v21 or not isRemoteValid(ShootGunEvent) or not isRemoteValid(GunValidator) then return end
    pcall(function()
        local code, v7 = GetValidator2()
        if code and v7 then
            GunValidator:FireServer(code, v7)
            ShootGunEvent:FireServer(pos, { hit })
        end
    end)
end
local GetClosestDragonTarget = (function()
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return {} end
    local myPos = root.Position
    local range = Config.AttackRange or 250
    local found = {}
    local enemiesFolder = workspace:FindFirstChild("Enemies")
    if enemiesFolder then
        for _, enemy in ipairs(enemiesFolder:GetChildren()) do
            if not isIgnoredMob(enemy) then
                local eHum = enemy:FindFirstChildOfClass("Humanoid")
                local eRoot = enemy:FindFirstChild("HumanoidRootPart") or (enemy:IsA("Model") and enemy.PrimaryPart)
                if eHum and eHum.Health > (Config.HealthMobThreshold or 0) and eRoot then
                    local d = (eRoot.Position - myPos).Magnitude
                    if d <= range then
                        found[#found + 1] = { part = getRandomLimb(enemy) or eRoot, dist = d }
                    end
                end
            end
        end
    end
    table.sort(found, function(a, b) return a.dist < b.dist end)
    local out = {}
    for i = 1, math.min(18, #found) do
        out[#out + 1] = found[i].part
    end
    return out
end)
local lastM1Shot = 0
local dragonGunHeartbeat = (function()
    LPH_ATTRIBUTES(VM(NONE))
    if not Config.DragonGunM1 then return end
    if not State.AutoFarm then return end
    if not hasDragonstorm then return end
    if isTyping() then return end
    local interval = Config.DragonGunDelay or 0
    if interval > 0 then
        if tick() - lastM1Shot < interval then return end
        lastM1Shot = tick()
    end
    local char = player.Character
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool or (tool.Name ~= "Dragonstorm" and tool.ToolTip ~= "Gun") then return end
    local targets = GetClosestDragonTarget()
    for i = 1, #targets do
        local targetPart = targets[i]
        pcall(function()
            tool:SetAttribute("LocalOverheat", 0)
            tool:SetAttribute("LocalTotalShots", (tool:GetAttribute("LocalTotalShots") or 0) + 1)
        end)
        fireShot(targetPart.Position, targetPart)
    end
end)
addConnection(RunService.Heartbeat:Connect(dragonGunHeartbeat))
local function isPointInFloorXZ(floorModel, pos)
    if not floorModel or not floorModel:IsA("Model") then return false end
    local ok, result = pcall(function()
        local center = floorModel:GetPivot().Position
        local size   = floorModel:GetExtentsSize()

        local halfX  = size.X * 0.5 + 800
        local halfZ  = size.Z * 0.5 + 800
        local dx = math.abs(pos.X - center.X)
        local dz = math.abs(pos.Z - center.Z)
        return dx <= halfX and dz <= halfZ
    end)
    if not ok then return false end
    return result
end
local BossZero = {}
do
    local boss = {
        transitions = setmetatable({}, { __mode = "k" }),
    }
    function boss:MarkTransition(mob)
        if mob then
            self.transitions[mob] = { Until = os.clock() + (CONFIG.BossBarGap or 1.5) }
        end
    end
    boss.Transitioning = (function(self)
        local now = os.clock()
        for mob, tr in pairs(self.transitions) do
            if not mob.Parent or now >= tr.Until then
                self.transitions[mob] = nil
            else
                local hum = mob:FindFirstChildOfClass("Humanoid")
                if not hum or hum.Health <= 0 then return true end
            end
        end
        return false
    end)
    function boss:NoteOneShot(mob)
        self:MarkTransition(mob)
    end
    BossZero = boss
end
BossFloors.AliveBossCache = { Value = false, Level = nil, At = 0 }
BossFloors.FindAliveBoss = function(hrp)
    if not hrp or not BossFloors.IsPlayerOnBossFloor() then return nil end

    local level = tonumber(State.LockedLevel)
    local now = os.clock()
    if BossFloors.AliveBossCache.Level == level and now - BossFloors.AliveBossCache.At < 0.15 then
        local cached = BossFloors.AliveBossCache.Value
        if cached == false then return nil end
        if cached and cached.Parent then
            local hum = cached:FindFirstChildOfClass("Humanoid")
            local root = cached:FindFirstChild("HumanoidRootPart") or cached.PrimaryPart
            if hum and hum.Health > 0 and cached:GetAttribute("Dead") ~= true
                and root and root:IsA("BasePart") and root:IsDescendantOf(workspace)
                and (root.Position - hrp.Position).Magnitude <= 8000 then
                return cached, (root.Position - hrp.Position).Magnitude
            end
        end
    end

    BossFloors.AliveBossCache.At = now
    BossFloors.AliveBossCache.Level = level
    BossFloors.AliveBossCache.Value = false

    local map = workspace:FindFirstChild("Map")
    local dungeon = map and map:FindFirstChild("Dungeon")
    local floorModel = dungeon and level and dungeon:FindFirstChild(tostring(level)) or nil
    local folders = {}
    local enemiesFolder = workspace:FindFirstChild("Enemies")
    local bossFolder = workspace:FindFirstChild("Boss")
    if enemiesFolder then folders[#folders + 1] = enemiesFolder end
    if bossFolder then folders[#folders + 1] = bossFolder end
    if floorModel then folders[#folders + 1] = floorModel end

    local seen = {}
    local best, bestD = nil, math.huge
    for _, folder in ipairs(folders) do
        for _, model in ipairs(mobModels(folder)) do
            if not seen[model] then
                seen[model] = true
                local hum = model:FindFirstChildOfClass("Humanoid")
                local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
                local isBoss = isBringBossMob(model) or model:GetAttribute("RaidBoss") == true
                if isBoss and hum and hum.Health > 0 and model:GetAttribute("Dead") ~= true
                    and root and root:IsA("BasePart") and root:IsDescendantOf(workspace)
                    and floorModel and isPointInFloorXZ(floorModel, root.Position) then
                    local distance = (root.Position - hrp.Position).Magnitude
                    if distance <= 8000 and distance < bestD then
                        best, bestD = model, distance
                    end
                end
            end
        end
    end
    BossFloors.AliveBossCache.Value = best or false
    return best, bestD
end
local getOneShotEnemies = (function(hrp)
    local valid = {}
    local folders = {}
    local enemiesFolder = workspace:FindFirstChild("Enemies")
    local bossFolder = workspace:FindFirstChild("Boss")
    if enemiesFolder then folders[#folders + 1] = enemiesFolder end
    if bossFolder then folders[#folders + 1] = bossFolder end
    local seen = {}
    for _, folder in ipairs(folders) do
        for _, e in ipairs(folder:GetChildren()) do
            if e:IsA("Model") and not seen[e] and not e.Name:lower():find("blank") then
                seen[e] = true
                local isBossE = isBringBossMob(e) or e:GetAttribute("RaidBoss") == true
                if isBossE or not isIgnoredMob(e) then
                    local ehrp = e:FindFirstChild("HumanoidRootPart") or e.PrimaryPart
                    local hum = e:FindFirstChildOfClass("Humanoid")
                    local cap = isBossE and 8000 or 800
                    if ehrp and hum and hum.Health > 0 and e:GetAttribute("Dead") ~= true
                        and (ehrp.Position - hrp.Position).Magnitude <= cap then
                        valid[#valid + 1] = e
                    end
                end
            end
        end
    end
    return valid
end)

local ExitPortal = {}
do
    local lastTouchPart, lastTouchAt = nil, 0
    local function findLevelRoot(level)
        local tp = level:FindFirstChild("ExitTeleporter")
        if tp then
            if tp:IsA("BasePart") then return tp end
            local root = tp:FindFirstChild("Root") or tp:FindFirstChildWhichIsA("BasePart")
            if root and root:IsA("BasePart") then return root end
        end

        for _, child in ipairs(level:GetChildren()) do
            if string.find(string.lower(child.Name), "exit", 1, true) then
                if child:IsA("BasePart") then return child end
                local root = child:FindFirstChild("Root") or child:FindFirstChild("Pad")
                    or child:FindFirstChildWhichIsA("BasePart")
                if root and root:IsA("BasePart") then return root end
            end
        end
        return nil
    end

    function ExitPortal.find(hrp, curLevel, maxDist)
        if not hrp then return nil, math.huge end
        local map = workspace:FindFirstChild("Map")
        local dungeon = map and map:FindFirstChild("Dungeon")
        if not dungeon then return nil, math.huge end
        local cap = tonumber(maxDist) or 5000
        local best, bestD = nil, math.huge
        local any, anyD = nil, math.huge
        for _, level in ipairs(dungeon:GetChildren()) do
            local lv = tonumber(level.Name)
            if lv then
                local root = findLevelRoot(level)
                if root then
                    local d = (root.Position - hrp.Position).Magnitude
                    if d <= cap then
                        if d < anyD then anyD = d; any = root end
                        local wanted = (curLevel == nil)
                            or (lv == curLevel) or (lv == curLevel + 1)
                        if wanted and d < bestD then bestD = d; best = root end
                    end
                end
            end
        end
        if best then return best, bestD end
        return any, anyD
    end

    function ExitPortal.touch(part, hrp)
        if not part or not part.Parent or not hrp or not hrp.Parent then return false end
        local now = os.clock()
        if part == lastTouchPart and now - lastTouchAt < 0.4 then return false end
        lastTouchPart, lastTouchAt = part, now
        if type(firetouchinterest) ~= "function" then return false end
        pcall(function()
            firetouchinterest(part, hrp, 0)
            task.wait(0.05)
            firetouchinterest(part, hrp, 1)
            task.wait(0.05)
            firetouchinterest(hrp, part, 0)
            task.wait(0.05)
            firetouchinterest(hrp, part, 1)
        end)
        return true
    end
    function ExitPortal.reset()
        lastTouchPart, lastTouchAt = nil, 0
    end
end
local doOneShotOnTarget = (function(tar, hrp)
    if not Config.OneShotEnabled or not BossFloors.IsPlayerOnBossFloor() then return false end
    local MAX_VEC = Vector3.new(9e30, 9e30, 9e30)
    if not tar or not tar:FindFirstChild("HumanoidRootPart") then return false end
    local char = player.Character
    if not char then return false end
    local tarHrp = tar.HumanoidRootPart

    local targetPos
    local keepAway = tonumber(CONFIG.KeepAwayDist) or 0
    local dangerHp = tonumber(CONFIG.DangerHP) or 80000
    local tarHum = tar:FindFirstChildOfClass("Humanoid")

    if keepAway > 0 and tarHum and tarHum.MaxHealth >= dangerHp
        and not BossFloors.IsBoss(State.LockedLevel) then
        local myP = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local away = myP and (myP.Position - tarHrp.Position) or Vector3.new(0, 0, 1)
        away = Vector3.new(away.X, 0, away.Z)
        if away.Magnitude < 1 then away = Vector3.new(0, 0, 1) end
        targetPos = tarHrp.Position
            + away.Unit * keepAway
            + Vector3.new(0, getAboveMonsterOffset(), 0)
    else
        targetPos = tarHrp.Position + Vector3.new(0, getAboveMonsterOffset(), 0)
    end
    flyTo(CFrame.new(targetPos), tweenSpeed())
    local maxWait = math.clamp((hrp.Position - targetPos).Magnitude / math.max(1, tweenSpeed()) + 3, 4, 20)
    local arriveStart = tick()
    local lastReissue = tick()
    local arrived = false
    while scriptRunning do
        local curChar = player.Character
        local curHrp = curChar and curChar:FindFirstChild("HumanoidRootPart")
        if not curHrp then return false end
        if (curHrp.Position - targetPos).Magnitude <= 12 then
            arrived = true
            break
        end
        if tick() - arriveStart > maxWait then return false end
        if tick() - lastReissue > 0.5 then
            lastReissue = tick()
            flyTo(CFrame.new(targetPos), tweenSpeed())
        end
        task.wait(0.05)
    end
    if not arrived then return false end
    local checkHrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
    if not checkHrp or (checkHrp.Position - targetPos).Magnitude > 20 then return false end
    task.wait(1)
    if not Config.OneShotEnabled or not BossFloors.IsPlayerOnBossFloor() or not tar.Parent then return false end
    char = player.Character
    if not char then return false end
    local fruit = getM1FruitTool()
    if not fruit or not isOneShotFruit(fruit.Name) then return false end
    if fruit.Parent ~= char then
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hum then hum:EquipTool(fruit) end
        task.wait(0.15)
        fruit = getM1FruitTool()
        if not fruit or not isOneShotFruit(fruit.Name) then return false end
    end
    local remote = fruit:FindFirstChild("LeftClickRemote")
        or fruit:FindFirstChild("ClickRemote")
        or fruit:FindFirstChild("M1Remote")
    if not remote then
        for _, v in ipairs(fruit:GetChildren()) do
            if v:IsA("RemoteEvent") and v.Name:lower():find("click") then
                remote = v
                break
            end
        end
    end
    if not remote then
        remote = LeftClickRemote
    end
    if remote then
        if not Config.OneShotEnabled or not BossFloors.IsPlayerOnBossFloor() or not tar.Parent then return false end
        local combo = getMaxCombo(fruit)
        pcall(function() remote:FireServer(MAX_VEC, combo, false) end)
        task.wait(0.4)
        return true
    end
    task.wait(0.4)
    return false
end)
local oneShotTargetIndex = 1
local oneShotLoop = (function()
    LPH_ATTRIBUTES(VM(NONE))
    local lastOneShotFire = 0
    while scriptRunning do
        task.wait(0.05)
        if not State.AutoFarm then continue end
        if followingPlayerNow then continue end
        if not Config.OneShotEnabled then continue end
        if not BossFloors.IsPlayerOnBossFloor() then continue end
        if isTyping() then continue end
        if bossM1GraceActive() then continue end
        local instantMode = (Config.OneShotMode == "instant") and State.LockedLevel ~= 15
        local activeFruit = getM1FruitTool()
        if not instantMode then
            if not activeFruit or not isOneShotFruit(activeFruit.Name) then continue end
        end
        local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then
            task.wait(0.5)
            continue
        end
        local enemies = getOneShotEnemies(hrp)
        local bossAlive = BossFloors.FindAliveBoss(hrp)
        if bossAlive then enemies = { bossAlive } end
        if #enemies == 0 then
            task.wait(BossZero:Transitioning() and 0.1 or 0.2)
        else
            if oneShotTargetIndex > #enemies then oneShotTargetIndex = 1 end
            local tar = enemies[oneShotTargetIndex] or enemies[1]
            if instantMode then
                if not Config.OneShotEnabled or not BossFloors.IsPlayerOnBossFloor() then continue end
                local tarHrp = tar:FindFirstChild("HumanoidRootPart") or tar.PrimaryPart
                local tarHum = tar:FindFirstChildOfClass("Humanoid")
                local head = tar:FindFirstChild("Head") or tarHrp
                if tarHrp and head then
                    local hpY = head.Position + Vector3.new(0, CONFIG.BossHoverHeight or 5, 0)
                    pcall(function() hrp.CFrame = CFrame.new(hpY) end)
                    if tarHum and tarHum.Health > 0 then
                        pcall(function() tarHum.Health = 0 end)
                    end
                    State.OSInfo = "instant " .. tostring(tar.Name)
                end
                lastOneShotFire = tick()
                BossZero:NoteOneShot(tar)
                oneShotTargetIndex = (oneShotTargetIndex % #enemies) + 1
                task.wait(0.2)
            else
                local fired = doOneShotOnTarget(tar, hrp)
                if fired then
                    lastOneShotFire = tick()
                    BossZero:NoteOneShot(tar)
                    oneShotTargetIndex = (oneShotTargetIndex % #enemies) + 1
                elseif tick() - lastOneShotFire > 2 then
                    oneShotTargetIndex = 1
                    lastOneShotFire = tick()
                end
            end
        end
    end
end)
task.spawn(oneShotLoop)
local AutoHub = {}
do
local AUTO_ROLE_SWITCH_FILE = FOLDER .. "/AutoRoleSwitch.file"
local autoRole = { mode = nil, nextCheck = 0, hasRead = false }
local autoRoleSupported = (type(isfile) == "function") and (type(readfile) == "function")
    and (type(writefile) == "function") and (type(isfolder) == "function") and (type(makefolder) == "function")
local function autoRoleAllows(kind)
    if autoRole.mode == nil then return true end
    return autoRole.mode == kind
end
local function autoRoleNormalize(raw)
    if type(raw) ~= "string" then return nil end
    local trimmed = raw:match("^%s*(.-)%s*$")
    if not trimmed then return nil end
    trimmed = trimmed:lower()
    if trimmed == "true" then return "start" end
    if trimmed == "false" then return "hub" end
    return nil
end
local function autoRoleDescribe(mode)
    if mode == "start" then return "\"true\" (auto-start)" end
    if mode == "hub" then return "\"false\" (auto-return to hub)" end
    return "Could not read the value, or it is neither true nor false (not overwriting)"
end
local function autoRoleWrite(text)
    if not autoRoleSupported then return false end
    local ok = pcall(function()
        if not isfolder(FOLDER) then makefolder(FOLDER) end
        writefile(AUTO_ROLE_SWITCH_FILE, text)
    end)
    return ok
end
local autoRoleRefresh
autoRoleRefresh = (function()
    local now = os.clock()
    if autoRole.hasRead and now < autoRole.nextCheck then return end
    autoRole.hasRead = true
    autoRole.nextCheck = now + 1
    if not autoRoleSupported then return end
    local ok, raw = pcall(function()
        if not isfile(AUTO_ROLE_SWITCH_FILE) then
            local seed = Config.AutoStartDungeon and "true" or "false"
            autoRoleWrite(seed)
            return seed
        end
        return readfile(AUTO_ROLE_SWITCH_FILE)
    end)
    local nextMode = ok and autoRoleNormalize(raw) or nil
    if nextMode ~= autoRole.mode then
        autoRole.mode = nextMode
    end
end)
local function autoRoleHintIfBlocked(kind, wantedText, label)
end
local autoReturn = {
    shared = nil,
    finalFired = false,
    bound = setmetatable({}, { __mode = "k" }),
    guis  = setmetatable({}, { __mode = "k" }),
    pending = nil,
    uiWasVisible = false,
    timerWasOn = false,
    wasInDungeon = false,
}
local function autoReturnInDungeon()

    local map = workspace:FindFirstChild("Map")
    return (map and map:FindFirstChild("Dungeon")) ~= nil
end
local AUTO_RETURN_READY_DELAY = 0.75
local AUTO_RETURN_DEADLINE = 90
local AUTO_RETURN_RETRY_GAP = 5
local AUTO_RETURN_LOBBY_CONFIRM = 2
local function autoReturnReset()
    autoReturn.pending = nil
    autoReturn.uiWasVisible = false
end
local function autoReturnNewRun()
    autoReturnReset()
    autoReturn.finalFired = false
end
local function autoReturnArm(source)
    if not scriptRunning or not Config.AutoReturnToHub then return end
    if autoReturn.pending then return end
    autoReturn.pending = {
        ReadyAt = os.clock() + AUTO_RETURN_READY_DELAY,
        Deadline = os.clock() + AUTO_RETURN_DEADLINE,
        RetryAt = 0,
        Attempts = 0,
        HadDungeon = autoReturnInDungeon(),
        LobbySince = nil,
        Source = source,
    }
end
local autoReturnBind = function(obj)
    if not obj:IsA("RemoteEvent") then return end
    local n = obj.Name
    if n ~= "ResultsScreen" and n ~= "ReturnToHub" then return end
    if autoReturn.bound[obj] then return end
    autoReturn.bound[obj] = true
    addConnection(obj.OnClientEvent:Connect(function()
        if n == "ResultsScreen" then
            autoReturnArm("ResultsScreen event")
        else
            autoReturnReset()
        end
    end))
end
local autoReturnBindShared = (function(shared)
    if shared.Name ~= "DungeonShared" or autoReturn.bound[shared] then return end
    autoReturn.bound[shared] = true
    autoReturn.shared = shared
    addConnection(shared.DescendantAdded:Connect(autoReturnBind))
    for _, child in ipairs(shared:GetDescendants()) do autoReturnBind(child) end
end)
addConnection(ReplicatedStorage.ChildAdded:Connect(autoReturnBindShared))
local sharedNow = ReplicatedStorage:FindFirstChild("DungeonShared")
if sharedNow then autoReturnBindShared(sharedNow) end
local autoReturnTrackGui = function(gui)
    if (gui.Name == "ReturningToHubShortly" or gui.Name == "ResultsScreen")
        and (gui:IsA("ScreenGui") or gui:IsA("GuiObject")) then
        autoReturn.guis[gui] = true
    end
end
local autoReturnGuiVisible = (function()
    for gui in pairs(autoReturn.guis) do
        local candidates = gui:IsA("ScreenGui") and gui:GetDescendants() or { gui }
        for _, leaf in ipairs(candidates) do
            if leaf:IsA("GuiObject") then
                local visible, node = true, leaf
                while node and node ~= PlayerGui do
                    if (node:IsA("ScreenGui") and not node.Enabled)
                        or (node:IsA("GuiObject") and not node.Visible) then
                        visible = false
                        break
                    end
                    node = node.Parent
                end
                if visible and node == PlayerGui then return true end
            end
        end
    end
    return false
end)
addConnection(PlayerGui.DescendantAdded:Connect(autoReturnTrackGui))
for _, gui in ipairs(PlayerGui:GetDescendants()) do autoReturnTrackGui(gui) end
local function autoReturnResolveRemote()
    local shared = autoReturn.shared
    if not shared then
        shared = ReplicatedStorage:FindFirstChild("DungeonShared")
        if shared then autoReturn.shared = shared end
    end
    return shared and shared:FindFirstChild("ReturnToHub") or nil
end

autoReturn.bindEvents = function()
    local shared = autoReturn.shared
    if not shared then
        shared = ReplicatedStorage:FindFirstChild("DungeonShared")
        if shared then autoReturn.shared = shared end
    end
    if not shared then return end
    for _, evName in ipairs({ "ResultsScreen", "ReturnToHub" }) do
        local rem = shared:FindFirstChild(evName)
        if rem and rem:IsA("RemoteEvent") and not autoReturn.bound[rem] then
            local ok = pcall(function()
                rem.OnClientEvent:Connect(function()
                    autoReturnArm("Dungeon end event: " .. evName)
                end)
            end)
            if ok then autoReturn.bound[rem] = true end
        end
    end
end

local autoReturnFire = (function()
    local rem = autoReturnResolveRemote()
    if not rem then return false end
    return pcall(function() rem:FireServer() end)
end)
local autoReturnStep = (function()
    pcall(autoReturn.bindEvents)
    if not scriptRunning or not Config.AutoReturnToHub then
        autoReturnReset()
        return
    end
    local inDungeon = autoReturnInDungeon()
    if inDungeon and not autoReturn.wasInDungeon then autoReturn.timerWasOn = false end
    autoReturn.wasInDungeon = inDungeon
    local visible = autoReturnGuiVisible()
    if visible and not autoReturn.uiWasVisible then autoReturnArm("Results screen visible") end
    autoReturn.uiWasVisible = visible
    local hubRem = autoReturnResolveRemote()
    local timerVal
    if hubRem then
        local okT, vT = pcall(function() return hubRem:GetAttribute("Timer") end)
        timerVal = okT and vT or nil
    end
    if type(timerVal) == "number" and timerVal >= 0 then
        if not autoReturn.timerWasOn then autoReturnArm("Timer countdown") end
    end
    autoReturn.timerWasOn = (type(timerVal) == "number" and timerVal >= 0)
    local pending = autoReturn.pending
    if not pending then return end
    local now = os.clock()
    if now > pending.Deadline then
        autoReturn.pending = nil
        return
    end
    if inDungeon then
        pending.HadDungeon = true
        pending.LobbySince = nil
    elseif pending.HadDungeon and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
        pending.LobbySince = pending.LobbySince or now
        if now - pending.LobbySince >= AUTO_RETURN_LOBBY_CONFIRM then
            autoReturn.pending = nil
            return
        end
    end
    if now < pending.ReadyAt or now < pending.RetryAt then return end
    pending.RetryAt = now + AUTO_RETURN_RETRY_GAP
    pending.Attempts = pending.Attempts + 1
    local fired = autoReturnFire()
    if pending.Attempts == 1 or pending.Attempts % 3 == 0 then
    end
end)
local autoReturnLoop = (function()
    LPH_ATTRIBUTES(VM(NONE))
    while scriptRunning do
        task.wait(0.25)
        autoRoleRefresh()
        autoReturnStep()
        if not autoReturnInDungeon() and not autoReturn.pending then autoReturnNewRun() end
    end
end)
task.spawn(autoReturnLoop)
local function autoHubEndRun()
    if autoReturn.finalFired then return false, "The end-of-run return has already been triggered for this run" end
    autoReturnReset()
    local ok = autoReturnFire()
    if not ok then return false, "FireServer failed" end
    autoReturn.finalFired = true
    autoRoleWrite("true")
    autoRole.mode = "start"
    autoRole.nextCheck = 0
    return true
end
AutoHub.allows = autoRoleAllows
AutoHub.endRun = autoHubEndRun
AutoHub.switchFile = AUTO_ROLE_SWITCH_FILE
AutoHub.supported = autoRoleSupported
AutoHub.reset = autoReturnReset
AutoHub.hintIfBlocked = autoRoleHintIfBlocked
end
local DUNGEON_DETECTION_RADIUS = 15
local DUNGEON_START_COOLDOWN = 10
local DUNGEON_MAX_TWEEN_DIST = 10000
local dungeonLastStartTime = 0
local function getPadsFolder()
    local map = workspace:FindFirstChild("Map")
    local simHub = map and map:FindFirstChild("Simulation Hub")
    return simHub and simHub:FindFirstChild("Pads")
end
local function getPadPosition(pad)
    if not pad then return nil end
    if pad:IsA("Model") then
        return pad:GetPivot().Position
    elseif pad:IsA("BasePart") then
        return pad.Position
    else
        local part = pad:FindFirstChildWhichIsA("BasePart", true)
        return part and part.Position or nil
    end
end
local function getPlayerDistanceToPad(pad, root)
    if not root then return math.huge end
    local padPos = getPadPosition(pad)
    return padPos and (root.Position - padPos).Magnitude or math.huge
end
local countPlayersAtPad = (function(pad, excludeLocal)
    local padPos = getPadPosition(pad)
    if not padPos then return 0 end
    local count = 0
    for _, p in ipairs(Players:GetPlayers()) do
        if excludeLocal and p == player then continue end
        local char = p.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root and (root.Position - padPos).Magnitude <= DUNGEON_DETECTION_RADIUS then
            count = count + 1
        end
    end
    return count
end)
local findEmptyPad = (function(padsFolder)
    if not padsFolder then return nil end
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local best, bestDist = nil, math.huge
    for _, pad in ipairs(padsFolder:GetChildren()) do
        if not pad.Name:match("DUNGEON_TELEPORTER") then continue end
        local initOwner = pad:GetAttribute("Initiator")
        if initOwner ~= nil and initOwner ~= 0 and initOwner ~= player.UserId then continue end
        if countPlayersAtPad(pad, true) > 0 then continue end
        local d = getPlayerDistanceToPad(pad, root)
        if d < bestDist then
            bestDist = d
            best = pad
        end
    end
    return best
end)
local getCurrentPad = (function(padsFolder)
    if not padsFolder then return nil end
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return nil end
    local closest, minDist = nil, DUNGEON_DETECTION_RADIUS
    for _, pad in ipairs(padsFolder:GetChildren()) do
        if not pad.Name:match("DUNGEON_TELEPORTER") then continue end
        local initOwner = pad:GetAttribute("Initiator")
        if initOwner ~= nil and initOwner ~= 0 and initOwner ~= player.UserId then continue end
        local d = getPlayerDistanceToPad(pad, root)
        if d <= minDist then
            minDist = d
            closest = pad
        end
    end
    return closest
end)
local getCharacterDungeonLevel = (function(targetPlayer)
    local targetChar = targetPlayer and targetPlayer.Character
    local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
    if not targetRoot then return nil end
    local map = workspace:FindFirstChild("Map")
    local dungeon = map and map:FindFirstChild("Dungeon")
    if not dungeon then return nil end
    for _, level in ipairs(dungeon:GetChildren()) do
        if not tonumber(level.Name) then continue end
        local floor = level:FindFirstChild("Floor") or level:FindFirstChildWhichIsA("BasePart")
        if floor and (targetRoot.Position - floor.Position).Magnitude < 600 then
            return tonumber(level.Name)
        end
    end
    return nil
end)
local detectPadDifficulty = (function(pad)
    if not pad then return nil end
    for _, attrName in ipairs({"Difficulty", "Mode", "Diff"}) do
        local attr = pad:GetAttribute(attrName)
        if attr then return tostring(attr) end
    end
    for _, valName in ipairs({"Difficulty", "Mode", "Diff"}) do
        local val = pad:FindFirstChild(valName, true)
        if val and val:IsA("ValueBase") then return tostring(val.Value) end
    end
    for _, descendant in ipairs(pad:GetDescendants()) do
        if descendant:IsA("TextLabel") or descendant:IsA("TextButton") then
            local text = descendant.Text:lower()
            if text:find("normal") or text:find("普通") then return "Normal"
            elseif text:find("hard") or text:find("困難") then return "Hard"
            elseif text:find("challenge") or text:find("挑戰") or text:find("nightmare") or text:find("噩夢") then return "Challenge"
            end
        end
    end
    return nil
end)
local findDifficultyMatchPad = (function(padsFolder)
    if not padsFolder then return nil end
    local char = player.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local selected = Config.DungeonDifficulty or "Normal"
    local best, bestDist = nil, math.huge
    for _, pad in ipairs(padsFolder:GetChildren()) do
        if not pad.Name:match("DUNGEON_TELEPORTER") then continue end
        local initOwner = pad:GetAttribute("Initiator")
        if initOwner ~= nil and initOwner ~= 0 and initOwner ~= player.UserId then continue end
        if detectPadDifficulty(pad) ~= selected then continue end
        local d = getPlayerDistanceToPad(pad, root)
        if d < bestDist then
            bestDist = d
            best = pad
        end
    end
    return best
end)
local function syncPadDifficulty(pad)
    local remote = pad and pad:FindFirstChild("DungeonSettingsChanged")
    if not remote then return end
    local selected = Config.DungeonDifficulty or "Normal"
    local current = detectPadDifficulty(pad)
    if current and current ~= selected then
        pcall(function() remote:FireServer("Difficulty", selected) end)
    end
end
local function startDungeonAtPad(pad)
    local remote = pad and pad:FindFirstChild("DungeonSettingsChanged")
    if not remote then return end
    dungeonLastStartTime = os.clock()
    task.spawn(function()
        local selected = Config.DungeonDifficulty or "Normal"
        local current = detectPadDifficulty(pad)
        if current and current ~= selected then
            pcall(function() remote:FireServer("Difficulty", selected) end)
            task.wait(0.3)
        end
        pcall(function() remote:FireServer("Start") end)
    end)
end
local autoStartFlying = false
local autoStartDelayStart = os.clock()
local autoStartDelayDone = false
local function hasAnotherPlayerSelected()
    return Config.FollowPlayerName ~= ""
        and Config.FollowPlayerName ~= "__SELF__"
end
local function isFollowingAnotherPlayer()
    return Config.FollowPlayerEnabled and hasAnotherPlayerSelected()
end
local autoStartLoop = (function()
    LPH_ATTRIBUTES(VM(NONE))
    local lastStreamPad = nil
    local lastStreamTime = 0
    local stickyPad, stickyUntil = nil, 0
    while scriptRunning do
        task.wait(0.5)
        autoStartFlying = false
        if not Config.AutoStartDungeon then
            autoStartDelayDone = false
            autoStartDelayStart = os.clock()
            continue
        end
        if not AutoHub.allows("start") then
            autoStartDelayDone = false
            autoStartDelayStart = os.clock()
            continue
        end

        local isLeader = true
        if hasAnotherPlayerSelected() then
            local tpSel = Players:FindFirstChild(Config.FollowPlayerName)
            isLeader = (tpSel == nil) or (player.UserId <= tpSel.UserId)
        end
        if isTyping() then continue end
        if not autoStartDelayDone then
            if (os.clock() - autoStartDelayStart) >= (Config.AutoStartDelay or 15) then
                autoStartDelayDone = true
            else
                continue
            end
        end
        local padsFolder = getPadsFolder()
        if not padsFolder then continue end
        local myPad = getCurrentPad(padsFolder)
        if myPad then
            syncPadDifficulty(myPad)

            local padInitiator = nil
            pcall(function() padInitiator = myPad:GetAttribute("Initiator") end)
            local amInitiator = (padInitiator ~= nil and padInitiator == player.UserId)
            local nobodyIsInitiator = (padInitiator == nil or padInitiator == 0)
            if (amInitiator or (nobodyIsInitiator and isLeader))
                and countPlayersAtPad(myPad, true) >= 1
                and (os.clock() - dungeonLastStartTime) > DUNGEON_START_COOLDOWN then
                startDungeonAtPad(myPad)
            end
        else
            if padTweenActive then
                autoStartFlying = true
            else
                local targetPad = nil
                if stickyPad and stickyPad.Parent and os.clock() < stickyUntil then
                    targetPad = stickyPad
                end

                if not isLeader then
                    for _, pdL in ipairs(padsFolder:GetChildren()) do
                        local initL = pdL:GetAttribute("Initiator")
                        if initL and initL ~= player.UserId then
                            targetPad = pdL
                            break
                        end
                    end
                end
                if not targetPad then
                    targetPad = findEmptyPad(padsFolder)
                end
                if not targetPad then
                    targetPad = findDifficultyMatchPad(padsFolder)
                end
                if targetPad and targetPad ~= stickyPad then
                    stickyPad = targetPad
                    stickyUntil = os.clock() + 6
                end
                if targetPad then
                    local padPos = getPadPosition(targetPad)
                    local char = player.Character
                    local root = char and char:FindFirstChild("HumanoidRootPart")
                    if padPos and root then
                        local targetPos = padPos + Vector3.new(0, 3, 0)
                        local dist = (targetPos - root.Position).Magnitude
                        if dist > 3 and dist <= DUNGEON_MAX_TWEEN_DIST then
                            if lastStreamPad ~= targetPad and (os.clock() - lastStreamTime) > 5 then
                                lastStreamPad = targetPad
                                lastStreamTime = os.clock()
                                pcall(function()
                                    player:RequestStreamAroundAsync(targetPos)
                                end)
                            end
                            autoStartFlying = true
                            padTweenTo(CFrame.new(targetPos))
                        end
                    end
                end
            end
        end
    end
end)
task.spawn(autoStartLoop)
local followSelectedPlayerLoop = (function()
    LPH_ATTRIBUTES(VM(NONE))

    local lastLevelCheck = 0
    local sameLevel = true

    local lastSeenLevel = nil
    local followPauseUntil = 0
    while scriptRunning do
        task.wait(0.03)
        if not isFollowingAnotherPlayer() then
            followingPlayerNow = false
            local r0 = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            local bp0 = r0 and r0:FindFirstChild("FollowBodyPos")
            if bp0 then pcall(function() bp0:Destroy() end) end
            continue
        end
        local targetPlayer = Players:FindFirstChild(Config.FollowPlayerName)
        local targetChar = targetPlayer and targetPlayer.Character
        local targetRoot = targetChar and targetChar:FindFirstChild("HumanoidRootPart")
        local localChar = player.Character
        local localHum = localChar and localChar:FindFirstChildOfClass("Humanoid")
        local root = localChar and localChar:FindFirstChild("HumanoidRootPart")
        if not localHum or localHum.Health <= 0 or not targetRoot or not root then
            followingPlayerNow = false
            continue
        end

        local curLevel = State.LockedLevel
        if curLevel ~= lastSeenLevel then
            lastSeenLevel = curLevel
            followPauseUntil = os.clock() + 0.5
            local bpOld = root:FindFirstChild("FollowBodyPos")
            if bpOld then pcall(function() bpOld:Destroy() end) end
        end
        if os.clock() < followPauseUntil then
            followingPlayerNow = false
            continue
        end

        local now = os.clock()
        if now - lastLevelCheck >= 0.3 then
            lastLevelCheck = now
            local hasMob = false
            local enF = workspace:FindFirstChild("Enemies")
            if enF then
                for _, mF in ipairs(enF:GetChildren()) do
                    if mF:IsA("Model") then
                        local hF = mF:FindFirstChildOfClass("Humanoid")
                        if hF and hF.Health > 0 then hasMob = true; break end
                    end
                end
            end
            sameLevel = (tonumber(State.LockedLevel) == 1) and not hasMob
        end
        if not sameLevel then
            followingPlayerNow = false
            local rX = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
            local fvX = rX and rX:FindFirstChild("FlyVelocity")
            if fvX then pcall(function() fvX.Velocity = Vector3.new(0, 0, 0) end) end
            continue
        end
        followingPlayerNow = true

        local delta = targetRoot.Position - root.Position
        local dist = delta.Magnitude
        if dist > 120 then

            root.CFrame = targetRoot.CFrame
            pcall(function()
                root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
            end)
        else
            ensureFlyVelocity()
            local flyBv = root:FindFirstChild("FlyVelocity")
            if flyBv then
                if dist > 2 then

                    local followCap = 250
                    local efF = workspace:FindFirstChild("Enemies")
                    if efF ~= nil and #efF:GetChildren() > 0 then
                        followCap = tweenSpeed()
                    end
                    local speed = math.min(dist * 6, followCap)
                    flyBv.Velocity = delta.Unit * speed
                else

                    flyBv.Velocity = Vector3.new(0, 0, 0)
                end
            end
        end
    end
end)
task.spawn(followSelectedPlayerLoop)
local function SetCameraShakeEnabled(enabled)
    pcall(function()
        local CameraShake = require(ReplicatedStorage.Util.CameraShake)
        if CameraShake.SetEnabled then
            CameraShake:SetEnabled(enabled)
        end
    end)
    pcall(function()
        local CameraShaker = require(ReplicatedStorage.Util.CameraShaker)
        if CameraShaker.SetEnabled then
            CameraShaker:SetEnabled(enabled)
        end
    end)
end
local SetFastMode = (function(enabled)
    local Global = require(ReplicatedStorage.Global)
    if enabled then
        if Global.FastMode then return end
        Global.reducing = true
        Global.FastMode = true
        Global.FastModeCache = {}
        local Map = workspace:WaitForChild("Map", 30)
        local Unloaded = ReplicatedStorage:WaitForChild("Unloaded", 30)
        if not Map or not Unloaded then
            Global.FastMode = false
            Global.reducing = false
            return
        end
        local os_clock = os.clock
        local task_wait = task.wait
        local SmoothPlastic = Enum.Material.SmoothPlastic
        local optimize = (function(container)
            local stamp = os_clock()
            for _, v in next, container do
                if v:IsA("BasePart") then
                    Global.FastModeCache[v] = v.Material
                    v.Material = SmoothPlastic
                    if os_clock() - stamp > 0.008333333333333333 then
                        task_wait()
                        stamp = os_clock()
                    end
                elseif v:IsA("Texture") and not v:GetAttribute("Offset") then
                    v:Destroy()
                end
            end
        end)
        optimize(Map:GetDescendants())
        optimize(Unloaded:GetDescendants())
        local OptimizerClientActor = player.PlayerScripts:FindFirstChild("OptimizerClientActor")
        if OptimizerClientActor and OptimizerClientActor.SendMessage then
            OptimizerClientActor:SendMessage("Optimize", true)
        end
        local function applyFPSBoostToNew(obj)
            if obj:IsA("ParticleEmitter") then
                if not (obj.Parent and obj.Parent.Name == "ElectricFire") then
                    obj.Enabled = false
                    obj.Lifetime = NumberRange.new(0)
                end
            elseif obj:IsA("Trail") then
                obj.Lifetime = NumberRange.new(0)
            elseif obj:IsA("Decal") or obj:IsA("Texture") then
                obj.Transparency = 1
            elseif obj:IsA("Fire") or obj:IsA("SpotLight") or obj:IsA("Smoke") then
                obj.Enabled = false
            elseif obj:IsA("Explosion") then
                obj.BlastPressure, obj.BlastRadius = 1, 1
            elseif obj:IsA("BasePart") or obj:IsA("UnionOperation")
                or obj:IsA("CornerWedgePart") or obj:IsA("TrussPart") then
                obj.Material = Enum.Material.SmoothPlastic
                obj.Reflectance = 0
            end
        end
        if not Global.FPSBoostApplied then
            Global.FPSBoostApplied = true
            local cache = Global.FPSBoostCache or {}
            Global.FPSBoostCache = cache
            pcall((function()
                local lighting = game:GetService("Lighting")
                cache.GlobalShadows = lighting.GlobalShadows
                lighting.GlobalShadows = false
                cache.Blurs = cache.Blurs or {}
                for _, item in ipairs(lighting:GetDescendants()) do
                    if item:IsA("BlurEffect") and item.Enabled then
                        item.Enabled = false
                        cache.Blurs[#cache.Blurs + 1] = item
                    end
                end
                local atmosphere = lighting:FindFirstChild("BaseAtmosphere")
                if atmosphere then atmosphere:Destroy() end
            end))
            pcall((function()
                cache.Quality = settings().Rendering.QualityLevel
                settings().Rendering.QualityLevel = "Level01"
            end))
            pcall((function()
                local terrain = workspace.Terrain
                if not terrain then return end
                cache.Water = {
                    WaveSize = terrain.WaterWaveSize,
                    WaveSpeed = terrain.WaterWaveSpeed,
                    Reflectance = terrain.WaterReflectance,
                    Transparency = terrain.WaterTransparency
                }
                terrain.WaterWaveSize = 0
                terrain.WaterWaveSpeed = 0
                terrain.WaterReflectance = 0
                terrain.WaterTransparency = 0
            end))
            task.spawn((function()
                pcall((function()
                    local stamp = os_clock()
                    for _, item in ipairs(game:GetDescendants()) do
                        if item:IsA("ParticleEmitter") or item:IsA("Trail") then
                            item.Lifetime = NumberRange.new(0)
                        elseif item:IsA("Decal") or item:IsA("Texture") then
                            item.Transparency = 1
                        elseif item:IsA("Fire") or item:IsA("SpotLight") or item:IsA("Smoke") then
                            item.Enabled = false
                        elseif item:IsA("Explosion") then
                            item.BlastPressure, item.BlastRadius = 1, 1
                        elseif item:IsA("BasePart") or item:IsA("UnionOperation")
                            or item:IsA("CornerWedgePart") or item:IsA("TrussPart") then
                            item.Reflectance = 0
                        end
                        if os_clock() - stamp >= 0.0042 then
                            task_wait()
                            stamp = os_clock()
                        end
                    end
                end))
                if not Global.FPSBoostHook then
                    local origin = workspace:WaitForChild("_WorldOrigin", 60)
                    if origin then
                        Global.FPSBoostHook = origin.DescendantAdded:Connect(function(obj)
                            if not Global.FastMode then return end
                            pcall(applyFPSBoostToNew, obj)
                        end)
                    end
                end
            end))
        end
    else
        Global.FastMode = false
        Global.reducing = false
        if Global.FastModeCache then
            for part, material in pairs(Global.FastModeCache) do
                if part and part.Parent then
                    part.Material = material
                end
            end
        end
        Global.FastModeCache = nil
        local OptimizerClientActor = player.PlayerScripts:FindFirstChild("OptimizerClientActor")
        if OptimizerClientActor and OptimizerClientActor.SendMessage then
            OptimizerClientActor:SendMessage("Optimize", false)
        end
        if Global.FPSBoostApplied then
            local cache = Global.FPSBoostCache
            if cache then
                pcall((function()
                    if cache.Quality ~= nil then settings().Rendering.QualityLevel = cache.Quality end
                end))
                pcall((function()
                    if cache.GlobalShadows ~= nil then
                        game:GetService("Lighting").GlobalShadows = cache.GlobalShadows
                    end
                    if cache.Blurs then
                        for _, item in ipairs(cache.Blurs) do
                            if item and item.Parent then item.Enabled = true end
                        end
                    end
                    local w = cache.Water
                    if w then
                        local terrain = workspace.Terrain
                        if terrain then
                            terrain.WaterWaveSize = w.WaveSize
                            terrain.WaterWaveSpeed = w.WaveSpeed
                            terrain.WaterReflectance = w.Reflectance
                            terrain.WaterTransparency = w.Transparency
                        end
                    end
                end))
            end
            Global.FPSBoostApplied = false
        end
    end
end)
local function ApplyAutoCameraShake()
    local shakeEnabled = Config.AutoCameraShakeOff ~= true
    SetCameraShakeEnabled(shakeEnabled)
    pcall(function()
        ReplicatedStorage.Remotes.ChangeSetting:FireServer("CameraShake", shakeEnabled)
    end)
end
local function ApplyAutoFastMode()
    task.spawn(function()
        pcall(function()
            local analytics = Net:FindFirstChild("RE/OnAnalyticsActivity")
            if analytics then
                analytics:FireServer("HUD/Button/Settings/FastMode")
            end
        end)
        pcall(function()
            SetFastMode(true)
        end)
    end)
end
ApplyAutoCameraShake()
if Config.AutoFastMode then
    ApplyAutoFastMode()
else
    pcall(SetFastMode, false)
end
addConnection(player.CharacterAdded:Connect(function()
    safeDelay(1, function()
        if scriptRunning then ApplyAutoCameraShake() end
    end)
end))
task.spawn((function()
    while scriptRunning do
        task.wait(5)
        if Config.AutoCameraShakeOff then
            pcall(function() SetCameraShakeEnabled(false) end)
        end
    end
end))
local function callV4()
    if State.AutoV4 and not isTyping() then
        local ch = player.Character
        local re = ch and ch:FindFirstChild("RaceEnergy")
        local rt = ch and ch:FindFirstChild("RaceTransformed")
        if not re or not rt then return end
        local okReady, ready = pcall(function()
            return tonumber(re.Value) ~= nil and re.Value >= 1 and rt.Value ~= true
        end)
        if not okReady or not ready then return end
        local b = player:FindFirstChild("Backpack")
        local a = b and b:FindFirstChild("Awakening")
        local r = a and a:FindFirstChild("RemoteFunction")
        if r then pcall(function() r:InvokeServer({ true }) end) end
    end
end
local function doBuffs()
    local currentCharacter = player.Character
    if not currentCharacter or isTyping() then return end
    if State.AutoBuso and not currentCharacter:FindFirstChild("HasBuso") then
        pcall(function() ReplicatedStorage.Remotes.CommF_:InvokeServer("Buso") end)
    end
    if State.AutoV3 then
        local nowV3 = tick()
        if nowV3 - (State.V3At or 0) >= (tonumber(CONFIG.V3Interval) or 30) then
            State.V3At = nowV3
            pcall(function() ReplicatedStorage.Remotes.CommE:FireServer("ActivateAbility") end)
        end
    end
end
local startCardAuto, stopCardAuto, CARD_MODE_NAMES
do
local MATCH_RULES = {
    [1]  = {{"Unbreakable", "堅不可摧", "不可破壞"}, {}},
    [2]  = {{"Fortress", "堅固", "堡壘"}, {}},
    [3]  = {{"Lifesteal", "吸血"}, {}},
    [4]  = {{"Armor", "護甲", "裝甲"}, {}},
    [5]  = {{"Sniper", "狙擊"}, {}},
    [6]  = {{"HYPER", "狂熱"}, {}},
    [7]  = {{"Fruit M1 Speed", "果實M1速度", "果實 M1 速度", "果實M1", "果實 M1"}, {}},
    [8]  = {{"Fruit", "果實"}, {"Cooldown", "M1", "Meter", "Speed", "冷卻", "計量", "速度"}},
    [9]  = {{"Sword", "劍"}, {"Cooldown", "冷卻"}},
    [10] = {{"Melee", "近戰", "格鬥"}, {"Cooldown", "冷卻"}},
    [11] = {{"Gun", "槍"}, {"Cooldown", "冷卻"}},
    [12] = {{"Defense", "防禦"}, {}},
    [13] = {{"Race Meter", "種族計量", "種族能量"}, {}},
    [14] = {{"Fruit Meter", "果實計量"}, {}},
    [15] = {{"All Cooldowns", "所有冷卻", "全部冷卻"}, {}},
    [16] = {{"Fruit Cooldowns", "果實冷卻", "果實技能冷卻"}, {"(Z Skill)", "(X Skill)", "(C Skill)", "(V Skill)", "Z 技能", "X 技能", "C 技能", "V 技能", "Z技能", "X技能", "C技能", "V技能"}},
    [17] = {{"Sword Cooldowns", "劍冷卻", "劍技能冷卻"}, {"(Z Skill)", "(X Skill)", "Z 技能", "X 技能", "Z技能", "X技能"}},
    [18] = {{"Melee Cooldowns", "近戰冷卻", "近戰技能冷卻"}, {"(Z Skill)", "(X Skill)", "(C Skill)", "Z 技能", "X 技能", "C 技能", "Z技能", "X技能", "C技能"}},
    [19] = {{"Gun Cooldowns", "槍冷卻", "槍技能冷卻"}, {"(Z Skill)", "(X Skill)", "Z 技能", "X 技能", "Z技能", "X技能"}},
    [20] = {{"Fruit Cooldown (Z Skill)", "果實冷卻 (Z", "果實冷卻(Z", "果實冷卻（Z"}, {}},
    [21] = {{"Fruit Cooldown (X Skill)", "果實冷卻 (X", "果實冷卻(X", "果實冷卻（X"}, {}},
    [22] = {{"Fruit Cooldown (C Skill)", "果實冷卻 (C", "果實冷卻(C", "果實冷卻（C"}, {}},
    [23] = {{"Fruit Cooldown (V Skill)", "果實冷卻 (V", "果實冷卻(V", "果實冷卻（V"}, {}},
    [24] = {{"Sword Cooldown (Z Skill)", "劍冷卻 (Z", "劍冷卻(Z", "劍冷卻（Z"}, {}},
    [25] = {{"Sword Cooldown (X Skill)", "劍冷卻 (X", "劍冷卻(X", "劍冷卻（X"}, {}},
    [26] = {{"Melee Cooldown (Z Skill)", "近戰冷卻 (Z", "近戰冷卻(Z", "近戰冷卻（Z", "格鬥冷卻 (Z", "格鬥冷卻(Z", "格鬥冷卻（Z"}, {}},
    [27] = {{"Melee Cooldown (X Skill)", "近戰冷卻 (X", "近戰冷卻(X", "近戰冷卻（X", "格鬥冷卻 (X", "格鬥冷卻(X", "格鬥冷卻（X"}, {}},
    [28] = {{"Melee Cooldown (C Skill)", "近戰冷卻 (C", "近戰冷卻(C", "近戰冷卻（C", "格鬥冷卻 (C", "格鬥冷卻(C", "格鬥冷卻（C"}, {}},
    [29] = {{"Gun Cooldown (Z Skill)", "槍冷卻 (Z", "槍冷卻(Z", "槍冷卻（Z"}, {}},
    [30] = {{"Gun Cooldown (X Skill)", "槍冷卻 (X", "槍冷卻(X", "槍冷卻（X"}, {}},
    [31] = {{"Overflow", "溢出"}, {}},
    [32] = {{"Shadow", "暗影"}, {}},
    [33] = {{"Size", "體型", "大小"}, {}},
    [34] = {{"Skyjumps", "空中跳躍", "空跳"}, {}},
    [35] = {{"Healing Constructs", "治療構造", "治療"}, {}},
}
local MODES = {
    {name = "Melee",      priority = { 10, 6, 3, 4, 1, 2, 12, 31, 13, 15, 18, 26, 27, 28, 32, 34 }},
    {name = "Blox fruit", priority = { 8, 7, 6, 3, 4, 1, 2, 12, 31, 13, 14, 15, 16, 20, 21, 22, 23, 32, 34 }},
    {name = "Sword",      priority = { 9, 6, 3, 4, 1, 2, 12, 31, 13, 15, 17, 24, 25, 34 }},
    {name = "Gun",        priority = { 11, 5, 6, 3, 4, 1, 2, 12, 31, 13, 15, 19, 29, 30, 32, 34 }},
}
local modeNames = {"Melee", "Blox fruit", "Sword", "Gun"}
CARD_MODE_NAMES = modeNames
local runtimeState = {
    hasLifesteal = false, Running = true, Busy = false,
    LastAttempt = setmetatable({}, {__mode = "k"}),
    GroupAttempt = setmetatable({}, {__mode = "k"}),
    Managers = setmetatable({}, {__mode = "k"}),
    Trace = {}, SourceScripts = {}, LastWarning = -math.huge, LastReport = -math.huge,
}
runtimeState.read = function(obj, key)
    local ok, value = pcall(function() return obj[key] end)
    if ok then return value end
end
runtimeState.path = function(obj)
    local ok, value = pcall(function() return obj:GetFullName() end)
    return ok and value or tostring(obj)
end
runtimeState.isGuiObjectVisible = (function(obj)
    if not obj or not obj:IsA("GuiObject") then return false end
    local current = obj
    while current and current ~= PlayerGui do
        if current:IsA("GuiObject") and (not current.Visible or current.AbsoluteSize.X <= 0 or current.AbsoluteSize.Y <= 0) then return false end
        if current:IsA("ScreenGui") and not current.Enabled then return false end
        current = current.Parent
    end
    return current == PlayerGui
end)
runtimeState.onScreen = (function(obj)
    if not runtimeState.isGuiObjectVisible(obj) then return false end
    local camera = workspace.CurrentCamera
    if not camera then return false end
    local viewport, pos, size = camera.ViewportSize, obj.AbsolutePosition, obj.AbsoluteSize
    local left, top = math.max(0, pos.X), math.max(0, pos.Y)
    local right, bottom = math.min(viewport.X, pos.X + size.X), math.min(viewport.Y, pos.Y + size.Y)
    local parent = obj.Parent
    while parent and parent ~= PlayerGui do
        if parent:IsA("GuiObject") and parent.ClipsDescendants then
            local p, s = parent.AbsolutePosition, parent.AbsoluteSize
            left, top = math.max(left, p.X), math.max(top, p.Y)
            right, bottom = math.min(right, p.X + s.X), math.min(bottom, p.Y + s.Y)
        end
        parent = parent.Parent
    end
    return right - left >= math.min(8, size.X * 0.5) and bottom - top >= math.min(8, size.Y * 0.5)
end)
runtimeState.upvalues = function(fn)
    local reader = (debug and debug.getupvalues) or getupvalues
    if type(reader) ~= "function" then return {} end
    local ok, values = pcall(reader, fn)
    return ok and type(values) == "table" and values or {}
end
runtimeState.selectionTarget = (function(binding, button)
    if binding.Kind ~= "react" then return nil, "not a React card" end
    if rawget(binding.Manager, "_status") ~= "Enabled" then return nil, "React manager not enabled" end
    local listener = rawget(rawget(binding.Manager, "_listeners"), "Activated")
    if type(listener) ~= "function" then return nil, "missing listener" end
    local ok, env = pcall(getfenv, listener)
    local scriptObject = ok and type(env) == "table" and rawget(env, "script") or nil
    if not scriptObject or runtimeState.path(scriptObject) ~= "ReplicatedStorage.DungeonClient.Interface.BuffSelector" then
        return nil, "unverified component source"
    end
    for _, props in pairs(runtimeState.upvalues(listener)) do
        if type(props) == "table" and type(rawget(props, "buffName")) == "string"
            and type(rawget(props, "onClose")) == "function" then
            local ref = rawget(props, "cardInstanceRef")
            if type(ref) == "table" and runtimeState.read(ref, "current") == button and not rawget(props, "nonSelectable") then
                for _, selector in pairs(runtimeState.upvalues(rawget(props, "onClose"))) do
                    if type(selector) == "table" and type(rawget(selector, "buffs")) == "table"
                        and type(rawget(selector, "onClose")) == "function" then
                        for _, offered in pairs(rawget(selector, "buffs")) do
                            if type(offered) == "table" and rawget(offered, "buffName") == rawget(props, "buffName") then
                                local submit = rawget(selector, "onClose")
                                runtimeState.rememberSource(submit)
                                return {Group = selector, Function = submit, BuffName = rawget(props, "buffName")}
                            end
                        end
                    end
                end
            end
        end
    end
    return nil, "selector callback chain unavailable"
end)
runtimeState.reactManager = (function(fn, button)
    local cached = runtimeState.Managers[fn]
    if cached and rawget(cached, "_instance") == button then return cached end
    local readUpvalues = (debug and debug.getupvalues) or getupvalues
    if type(readUpvalues) ~= "function" then return nil end
    local ok, values = pcall(readUpvalues, fn)
    if not ok or type(values) ~= "table" then return nil end
    for _, value in pairs(values) do
        if type(value) == "table" and rawget(value, "_instance") == button
            and type(rawget(value, "_listeners")) == "table"
            and type(rawget(value, "_status")) == "string" then
            runtimeState.Managers[fn] = value
            return value
        end
    end
end)
runtimeState.rememberSource = function(fn)
    if type(fn) ~= "function" or type(getfenv) ~= "function" then return end
    local ok, env = pcall(getfenv, fn)
    local obj = ok and type(env) == "table" and rawget(env, "script") or nil
    if typeof(obj) == "Instance" and (obj:IsA("ModuleScript") or obj:IsA("LocalScript")) then
        local name = runtimeState.path(obj)
        if not name:find("SingleEventManager", 1, true) and not name:find("SchedulerHostConfig", 1, true) then runtimeState.SourceScripts[obj] = true end
    end
end
runtimeState.bindings = (function(button)
    local ready, states = {}, {}
    if type(getconnections) ~= "function" then return ready, "getconnections unavailable" end
    local ok, list = pcall(function() return getconnections(button.Activated) end)
    if not ok then return ready, "getconnections error: " .. tostring(list) end
    for _, connection in ipairs(list) do
        local fn = runtimeState.read(connection, "Function")
        if runtimeState.read(connection, "Enabled") ~= false and type(fn) == "function" then
            local manager = runtimeState.reactManager(fn, button)
            if manager then
                local status = rawget(manager, "_status")
                local listener = rawget(rawget(manager, "_listeners"), "Activated")
                runtimeState.rememberSource(listener)
                states[#states + 1] = "React=" .. tostring(status) .. "/listener=" .. type(listener)
                if status == "Enabled" and type(listener) == "function" then
                    ready[#ready + 1] = {Kind = "react", Manager = manager, Connection = connection, Function = fn}
                end
            else
                local di, source = pcall(function() return debug.info(fn, "s") end)
                if di and tostring(source):find("SingleEventManager", 1, true) then
                    states[#states + 1] = "React manager unavailable"
                else
                    runtimeState.rememberSource(fn)
                    ready[#ready + 1] = {Kind = "plain", Connection = connection, Function = fn}
                    states[#states + 1] = "plain Activated"
                end
            end
        else
            states[#states + 1] = "disabled/foreign/no-function"
        end
    end
    return ready, #states > 0 and table.concat(states, ",") or "no Activated listener"
end)
runtimeState.matchCard = (function(text)
    local order = {35,34,33,32,31,20,21,22,23,24,25,26,27,28,29,30,15,16,17,18,19,13,14,7,6,1,2,3,4,5,8,9,10,11,12}
    for _, index in ipairs(order) do
        local rule = MATCH_RULES[index]
        if rule then
            local words = rule[1]
            if type(words) == "string" then words = { words } end
            for _, word in ipairs(words) do
                if text:find(word, 1, true) then
                    local excluded = false
                    for _, ex in ipairs(rule[2]) do
                        if text:find(ex, 1, true) then excluded = true; break end
                    end
                    if not excluded then return index end
                    break
                end
            end
        end
    end
end)
runtimeState.findCards = (function()
    local cards, seen = {}, {}
    runtimeState.Trace = {}
    for _, label in ipairs(PlayerGui:GetDescendants()) do
        if label:IsA("TextLabel") and label.Name == "DisplayName" and runtimeState.onScreen(label) then
            local root = label.Parent
            while root and root ~= PlayerGui and not root:IsA("ScreenGui") do
                if root:IsA("GuiObject") and root:FindFirstChild("BuffDescription", true) and root:FindFirstChildWhichIsA("GuiButton", true) then
                    if not seen[root] then
                        seen[root] = true
                        local name = label.Text:gsub("<[^>]+>", "")
                        local matched = runtimeState.matchCard(name)
                        if matched == nil then matched = 0 end
                        do
                            local chosen, binding, target
                            for _, obj in ipairs(root:GetDescendants()) do
                                if obj:IsA("GuiButton") and runtimeState.onScreen(obj) and runtimeState.read(obj, "Interactable") ~= false then
                                    local ready, status = runtimeState.bindings(obj)
                                    if #runtimeState.Trace < 80 then runtimeState.Trace[#runtimeState.Trace + 1] = name .. " | " .. runtimeState.path(obj) .. " | " .. status end
                                    for _, candidate in ipairs(ready) do
                                        local found, why = runtimeState.selectionTarget(candidate, obj)
                                        if found then chosen, binding, target = obj, candidate, found; break end
                                        if #runtimeState.Trace < 80 then runtimeState.Trace[#runtimeState.Trace + 1] = "callback: " .. tostring(why) end
                                    end
                                end
                            end
                            if chosen then cards[#cards + 1] = {object = root, button = chosen, keywordIndex = matched, binding = binding, target = target, name = name} end
                        end
                    end
                    break
                end
                root = root.Parent
            end
        end
    end
    runtimeState.VisibleContainers = 0
    for _ in pairs(seen) do runtimeState.VisibleContainers = runtimeState.VisibleContainers + 1 end
    runtimeState.ActiveCards = #cards
    return cards
end)
runtimeState.bestCard = (function(cards)
    if not runtimeState.hasLifesteal then
        for _, card in ipairs(cards) do if card.keywordIndex == 3 then return card end end
    end
    local mode = MODES[_G.AutoCard_ModeIndex] or MODES[1]
    for _, priority in ipairs(mode.priority) do
        for _, card in ipairs(cards) do if card.keywordIndex == priority then return card end end
    end
    return cards[1]
end)
runtimeState.report = (function(reason)
    if os.clock() - runtimeState.LastReport < 10 then return end
    runtimeState.LastReport = os.clock()
    local file = "DungeonHubSettings/AutoCard_Runtime_" .. tostring(player.UserId) .. ".txt"
    local lines = {"AutoCard selector fix v3.1", "reason=" .. tostring(reason), "userId=" .. tostring(player.UserId),
        "visibleContainers=" .. tostring(runtimeState.VisibleContainers), "activeCards=" .. tostring(runtimeState.ActiveCards)}
    for _, line in ipairs(runtimeState.Trace) do lines[#lines + 1] = line end
    local function save()
        pcall(function()
            if type(isfolder) == "function" and type(makefolder) == "function" and not isfolder("DungeonHubSettings") then makefolder("DungeonHubSettings") end
            if type(writefile) == "function" then writefile(file, table.concat(lines, "\n")) end
        end)
    end
    if runtimeState.SourceText then lines[#lines + 1] = runtimeState.SourceText end
    save()
    if not runtimeState.SourceDumpStarted and type(decompile) == "function" then
        local targets = {}
        for obj in pairs(runtimeState.SourceScripts) do if #targets < 2 then targets[#targets + 1] = obj end end
        if #targets > 0 then
            runtimeState.SourceDumpStarted = true
            local generation = runtimeState.LastReport
            task.spawn((function()
                local sourceLines = {}
                for _, obj in ipairs(targets) do
                    sourceLines[#sourceLines + 1] = "===== COMPONENT SOURCE " .. runtimeState.path(obj) .. " ====="
                    local done, good, source = false, false, nil
                    local worker = task.spawn(function() good, source = pcall(decompile, obj); done = true end)
                    local deadline = os.clock() + 8
                    while not done and runtimeState.Running and os.clock() < deadline do task.wait(0.1) end
                    if done then sourceLines[#sourceLines + 1] = good and tostring(source):sub(1, 100000) or ("decompile failed: " .. tostring(source))
                    else pcall(task.cancel, worker); sourceLines[#sourceLines + 1] = "decompile timed out" end
                end
                runtimeState.SourceText = table.concat(sourceLines, "\n")
                if runtimeState.LastReport == generation then lines[#lines + 1] = runtimeState.SourceText; save() end
            end))
        end
    end
end)
runtimeState.invoke = function(card)
    if not runtimeState.onScreen(card.button) then return false, "card left viewport" end
    local target, why = runtimeState.selectionTarget(card.binding, card.button)
    if not target or target.Group ~= card.target.Group then return false, why or "selector changed" end
    local ok, err = pcall(target.Function, target.BuffName)
    return ok, ok and "selector onClose (skip Sound)" or tostring(err), card.binding
end
runtimeState.changed = function(pending)
    local card = pending.Card
    if not runtimeState.isGuiObjectVisible(card.object) or not runtimeState.isGuiObjectVisible(card.button) then return true end
    local binding = pending.Binding
    if binding and binding.Manager and rawget(binding.Manager, "_status") == "Disabled" then
        pending.DisabledAt = pending.DisabledAt or os.clock()
        return os.clock() - pending.DisabledAt >= 0.4
    end
    pending.DisabledAt = nil
    return false
end
runtimeState.scan = function()
    if runtimeState.Busy then return end
    if runtimeState.Pending then
        local pending = runtimeState.Pending
        if runtimeState.changed(pending) then
            if pending.Card.keywordIndex == 3 then runtimeState.hasLifesteal = true end
            runtimeState.Pending = nil
        elseif os.clock() >= pending.Deadline then
            runtimeState.report("Callback ran, but the selection UI did not confirm: " .. pending.Card.name .. " | " .. pending.Route)
            runtimeState.Pending = nil
        end
        return
    end
    local cards = runtimeState.findCards()
    if #cards == 0 then
        if runtimeState.VisibleContainers > 0 then runtimeState.report("Found cards on screen, but could not verify the selection submission callback") end
        return
    end
    local card = runtimeState.bestCard(cards)
    local now = os.clock()
    if now - (runtimeState.LastAttempt[card.button] or -math.huge) < 1.5 then return end
    runtimeState.LastAttempt[card.button] = now
    local group = card.target.Group
    if now - (runtimeState.GroupAttempt[group] or -math.huge) < 8 then return end
    runtimeState.GroupAttempt[group] = now
    runtimeState.Busy = true
    local ok, invoked, detail, binding = pcall(runtimeState.invoke, card)
    runtimeState.Busy = false
    if not ok or not invoked then
        runtimeState.report("Invocation failed: " .. card.name .. " | " .. tostring(ok and detail or invoked))
        return
    end
    runtimeState.Pending = {Card = card, Binding = binding, Route = detail, Deadline = os.clock() + 1.4}
end
runtimeState.Stop = (function()
    runtimeState.Running = false
    if runtimeState.UiCloseConnection then pcall(function() runtimeState.UiCloseConnection:Disconnect() end) end
    for _, thread in pairs({runtimeState.ScanThread, runtimeState.Supervisor}) do
        if type(thread) == "thread" and thread ~= coroutine.running() then pcall(task.cancel, thread) end
    end
end)
runtimeState.ensure = (function()
    if not runtimeState.Running or getgenv().DungeonCardWorker ~= runtimeState then return end
    if type(runtimeState.ScanThread) == "thread" and coroutine.status(runtimeState.ScanThread) ~= "dead" then return end
    runtimeState.ScanThread = task.spawn((function()
        while scriptRunning and runtimeState.Running and getgenv().DungeonCardWorker == runtimeState do
            task.wait(0.4)
            if _G.AutoCard_Enabled then
                local ok, err = pcall(runtimeState.scan)
                if not ok then runtimeState.Busy = false; runtimeState.report("Scan error: " .. tostring(err)) end
            else runtimeState.Pending = nil end
        end
    end))
end)
do
    local env = getgenv()
    if env.DungeonCardWorker and env.DungeonCardWorker.Stop then pcall(env.DungeonCardWorker.Stop) end
    if type(env.cardScanTask) == "thread" then pcall(task.cancel, env.cardScanTask) end
    env.DungeonCardWorker = runtimeState
    runtimeState.Supervisor = task.spawn((function()
        while scriptRunning and runtimeState.Running and env.DungeonCardWorker == runtimeState do runtimeState.ensure(); task.wait(2) end
    end))
    env.cardScanTask = runtimeState.Supervisor
end
if getgenv().cardStateWatchTask then pcall(task.cancel, getgenv().cardStateWatchTask) end
getgenv().cardStateWatchTask = task.spawn((function()
    local wasInDungeon = false
    while task.wait(2) do
        if not scriptRunning then break end
        local map = workspace:FindFirstChild("Map")
        local inDungeon = (map and map:FindFirstChild("Dungeon")) ~= nil
        if wasInDungeon and not inDungeon then runtimeState.hasLifesteal = false end
        wasInDungeon = inDungeon
    end
end))
startCardAuto = (function()
    runtimeState.Running = true
    runtimeState.ensure()
end)
stopCardAuto = function()
    runtimeState.Pending = nil
    runtimeState.Busy = false
end
end
function runMercifulUI()
local function safeTitleText(value)
    if type(value) == "string" then return value end
    if type(value) == "number" or type(value) == "boolean" then return tostring(value) end
    if type(value) == "table" then
        if type(value.Text) == "string" then return value.Text end
        if type(value.Title) == "string" then return value.Title end
        if type(value.Name) == "string" then return value.Name end
    end
    return ""
end
local function buildUI()
    local genv = (getgenv and getgenv()) or _G
    if type(_G.DungeonUIFlags) ~= "table" then _G.DungeonUIFlags = {} end
    local bridgeValues = {
        UI_Island = _G.DungeonUIFlags.UI_Island ~= false,
        UI_Anim = _G.DungeonUIFlags.UI_Anim ~= false,
        UI_Orb = _G.DungeonUIFlags.UI_Orb ~= false
    }

    local function getBridgeValue(flag)
        if flag == "FastAttackMob" then return true end
        if flag == "AutoFarm" then return State.AutoFarm end
        if flag == "AutoBuso" then return State.AutoBuso end
        if flag == "AutoV3" then return State.AutoV3 end
        if flag == "AutoV4" then return State.AutoV4 end
        if flag == "OneShotEnabled" then return Config.OneShotEnabled end
        if flag == "M1FruitEnabled" then return Config.M1FruitEnabled end
        if flag == "DragonGunM1" then return Config.DragonGunM1 end
        if flag == "AutoEquip_Enabled" then return _G.AutoEquip_Enabled end
        if flag == "AutoEquip_SelectedType" then return _G.AutoEquip_SelectedType end
        if flag == "AutoCard_Enabled" then return _G.AutoCard_Enabled end
        if flag == "AutoCard_AltClick" then return _G.AutoCard_AltClick end
        if flag == "AutoCard_Mode" then return modeNames[_G.AutoCard_ModeIndex] or modeNames[1] end
        if flag == "AutoCameraShakeOff" then return Config.AutoCameraShakeOff end
        if flag == "AutoFastMode" then return Config.AutoFastMode end
        if flag == "AutoStartDungeon" then return Config.AutoStartDungeon end
        if flag == "AutoStartDelay" then return Config.AutoStartDelay end
        if flag == "FollowPlayerEnabled" then return Config.FollowPlayerEnabled end
        if flag == "FollowPlayerName" then
            return (Config.FollowPlayerName == "" or Config.FollowPlayerName == "__SELF__") and "Me (leader)" or Config.FollowPlayerName
        end

        if flag == "DungeonDifficulty" then return Config.DungeonDifficulty end
        if flag == "FastAttackDelay" then return Config.FastAttackDelay end
        if flag == "M1FruitDelay" then return Config.M1FruitDelay end
        if flag == "DragonGunDelay" then return Config.DragonGunDelay end
        if flag == "AttackRange" then return Config.AttackRange end
        if flag == "AboveMonsterOffset" then return CONFIG.AboveMonsterOffset end
        if flag == "TweenSpeed" then return CONFIG.TweenSpeed end
        if flag == "Theme" then return Config.Theme end
        if flag == "Mode" then return Config.Mode == "single" and "Single" or "Team" end
        if flag == "Role" then
            return Config.Role == "leader" and "Captain" or "Member"
        end
        if flag == "ExpectedMembers" then return Config.ExpectedMembers end
        if flag == "BringSpeed" then return Config.BringSpeed end
        if flag == "BringMobs" then return Config.BringMonsterEnabled end
        if flag == "AutoFuseCleanTrinkets" then return Config.AutoFuseCleanTrinkets end
        if flag == "AutoBuyTrinkets" then return Config.AutoBuyTrinkets end
        if flag == "LeaderName" then return Config.FollowPlayerName == "__SELF__" and "" or Config.FollowPlayerName end
        if flag == "UI_Island" or flag == "UI_Anim" or flag == "UI_Orb" then return bridgeValues[flag] end
        return nil
    end

    local saveQueued = false
    local function saveSoon()
        if saveQueued then return end
        saveQueued = true
        task.delay(0.3, function()
            saveQueued = false
            if scriptRunning then SaveSettings() end
        end)
    end

    local function setBridgeValue(flag, value)
        if flag == "FastAttackMob" then
            Config.FastAttackMob = true
            local toggle = MercifulUI and MercifulUI.Elements and MercifulUI.Elements.FastAttackMob
            if toggle and toggle.Set then pcall(toggle.Set, true) end
        elseif flag == "AutoFarm" then State.AutoFarm = value
        elseif flag == "AutoBuso" then
            State.AutoBuso = value
            if value then task.spawn(function() doBuffs() end) end
        elseif flag == "AutoV3" then State.AutoV3 = value
        elseif flag == "AutoV4" then State.AutoV4 = value
        elseif flag == "OneShotEnabled" then Config.OneShotEnabled = value
        elseif flag == "M1FruitEnabled" then Config.M1FruitEnabled = value
        elseif flag == "DragonGunM1" then Config.DragonGunM1 = value
        elseif flag == "AutoEquip_Enabled" then
            _G.AutoEquip_Enabled = value
            if value then equipByType(_G.AutoEquip_SelectedType) end
        elseif flag == "AutoEquip_SelectedType" then
            _G.AutoEquip_SelectedType = value
            if _G.AutoEquip_Enabled then equipByType(value) end
        elseif flag == "AutoCard_Enabled" then _G.AutoCard_Enabled = value
        elseif flag == "AutoCard_AltClick" then _G.AutoCard_AltClick = value
        elseif flag == "AutoCard_Mode" then
            for i, name in ipairs(modeNames) do
                if name == value then _G.AutoCard_ModeIndex = i; break end
            end
        elseif flag == "AutoCameraShakeOff" then
            Config.AutoCameraShakeOff = value
            task.spawn(function()
                pcall(function()
                    SetCameraShakeEnabled(not value)
                    ReplicatedStorage.Remotes.ChangeSetting:FireServer("CameraShake", not value)
                end)
            end)
        elseif flag == "AutoFastMode" then
            Config.AutoFastMode = value
            task.spawn(function() pcall(function() SetFastMode(value) end) end)
        elseif flag == "AutoStartDungeon" then
            Config.AutoStartDungeon = value
            autoStartDelayStart = os.clock()
            autoStartDelayDone = false
        elseif flag == "AutoStartDelay" then Config.AutoStartDelay = math.clamp(math.floor(value + 0.5), 1, 60)
        elseif flag == "FollowPlayerEnabled" then
            Config.FollowPlayerEnabled = value
        elseif flag == "FollowPlayerName" or flag == "LeaderName" then
            local v = tostring(value or ""):gsub("^%s+", ""):gsub("%s+$", "")
            Config.FollowPlayerName = (v == "" or v == "Me (leader)") and "__SELF__" or v
            if Config.Mode == "team" then
                Config.FollowPlayerEnabled = (Config.FollowPlayerName ~= "__SELF__")
            end
            if flag == "LeaderName" and MercifulUI and MercifulUI.Elements.FollowPlayerName then
                MercifulUI.Elements.FollowPlayerName.Set(Config.FollowPlayerName == "__SELF__" and "Me (leader)" or Config.FollowPlayerName)
            elseif MercifulUI and MercifulUI.Elements.LeaderName then
                MercifulUI.Elements.LeaderName.Set(Config.FollowPlayerName == "__SELF__" and "" or Config.FollowPlayerName)
            end
            autoStartDelayStart = os.clock()
            autoStartDelayDone = false
        elseif flag == "DungeonDifficulty" then Config.DungeonDifficulty = value
        elseif flag == "FastAttackDelay" then Config.FastAttackDelay = value
        elseif flag == "M1FruitDelay" then Config.M1FruitDelay = value
        elseif flag == "DragonGunDelay" then Config.DragonGunDelay = value
        elseif flag == "AttackRange" then Config.AttackRange = value; Config.NormalRange = value
        elseif flag == "AboveMonsterOffset" then CONFIG.AboveMonsterOffset = value
        elseif flag == "TweenSpeed" then CONFIG.TweenSpeed = math.clamp(math.floor((tonumber(value) or 350) + 0.5), 25, 500)
        elseif flag == "Mode" then
            if tostring(value):lower() == "single" then
                State.ApplyRole("solo")
            elseif Config.Mode ~= "team" then
                State.ApplyRole("member")
            else
                Config.Mode = "team"
                if Config.Role ~= "leader" then Config.Role = "member" end
                SaveSettings()
            end
            autoStartDelayStart = os.clock()
            autoStartDelayDone = false
        elseif flag == "Role" then
            local v = tostring(value):lower()
            if v == "leader" or v == "captain" then
                State.ApplyRole("leader")
            else
                State.ApplyRole("member")
            end
            autoStartDelayStart = os.clock()
            autoStartDelayDone = false
            for _, f in ipairs({"Mode", "Role", "AutoStartDungeon", "FastAttackMob", "AutoFarm", "AutoCard_Enabled"}) do
                local e = MercifulUI and MercifulUI.Elements[f]
                if e and e.Set then e.Set(getBridgeValue(f)) end
            end
        elseif flag == "ExpectedMembers" then Config.ExpectedMembers = math.clamp(math.floor((tonumber(value) or 0) + 0.5), 0, 10)
        elseif flag == "BringSpeed" then Config.BringSpeed = math.clamp(tonumber(value) or 300, 10, 300)
        elseif flag == "BringMobs" then
            local enabled = value == true
            Config.BringMobs = enabled
            Config.BringMonsterEnabled = enabled
        elseif flag == "AutoFuseCleanTrinkets" then
            Config.AutoFuseCleanTrinkets = value and true or false
            if Config.AutoFuseCleanTrinkets then TrinketAutomation.StartWorker() end
        elseif flag == "AutoBuyTrinkets" then
            Config.AutoBuyTrinkets = value and true or false
            if Config.AutoBuyTrinkets then TrinketAutomation.StartWorker() end

        elseif flag == "Theme" then Config.Theme = value
        elseif flag == "UI_Island" or flag == "UI_Anim" or flag == "UI_Orb" then
            bridgeValues[flag] = value
            _G.DungeonUIFlags[flag] = value
        end
        saveSoon()
    end

    genv.MercifulBridge = {
        Get = getBridgeValue,
        Set = setBridgeValue,
        Players = function()
            local names = {}
            for _, other in ipairs(Players:GetPlayers()) do
                if other ~= player then names[#names + 1] = other.Name end
            end
            return names
        end,
    }

    local UI = loadstring([=[--[[
    MERCIFUL HUB AUTO DUNGEONS  -  UI only
    Made by Merciful
    Hotkey: LEFT CTRL toggles the menu      |   Pages: MAIN (2 columns) + CREDITS

    WIRING (optional - works standalone with demo values):

        getgenv().MercifulBridge = {
            Get     = function(flag) ... end,          -- current value of a flag
            Set     = function(flag, value) ... end,   -- called when the user changes something
            Players = function() return {"a","b"} end, -- optional
            Close   = function() ... end,              -- optional, on X
        }
        local UI = loadstring(...)()

        UI.SetStatus(State.LockedLevel, State.StatusText)   -- island + status card
        UI.SetLocked("DragonGunM1", not hasDragonstorm)
        UI.SetTitle("OneShotEnabled", "Blade Not supported")
        UI.SetMin("M1FruitDelay", 0.04)
        UI.RefreshPlayers()

    Flags: FastAttackMob OneShotEnabled M1FruitEnabled DragonGunM1 AutoFarm AutoBuso AutoV3 AutoV4
           AutoEquip_Enabled AutoEquip_SelectedType AutoCard_Enabled AutoCard_AltClick AutoCard_Mode
           AutoCameraShakeOff AutoFastMode AutoStartDungeon FollowPlayerEnabled FollowPlayerName
           
           sliders: FastAttackDelay M1FruitDelay DragonGunDelay AttackRange AboveMonsterOffset AutoStartDelay
]]

local TweenService     = game:GetService("TweenService")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Players          = game:GetService("Players")

local genv = (getgenv and getgenv()) or _G
if genv.MercifulUI then pcall(function() genv.MercifulUI.Destroy() end) end

----------------------------------------------------------------------
-- BRIDGE
----------------------------------------------------------------------
local demo = {}
local bridge = genv.MercifulBridge
local api = {
    Get = (bridge and bridge.Get) or function(f) return demo[f] end,
    Set = (bridge and bridge.Set) or function(f, v) demo[f] = v end,
    Players = bridge and bridge.Players,
    Close = bridge and bridge.Close,
}
local function Get(f) local ok, v = pcall(api.Get, f); return ok and v or nil end

----------------------------------------------------------------------
-- THEMES (each has its own bg / panel / element / stroke)
----------------------------------------------------------------------
local H = Color3.fromHex
local THEMES = {
    {name = "Neon Crypt", A = H"ff3afd", B = H"008eff", bg = H"0b0814", panel = H"150f26", elem = H"1f1638", stroke = H"3a2a66"},
    {name = "Abyss",      A = H"22d3ee", B = H"3b82f6", bg = H"050d1a", panel = H"0b1a2e", elem = H"11263f", stroke = H"1d4268"},
    {name = "Ember",      A = H"ff5a36", B = H"ffb020", bg = H"140803", panel = H"24110a", elem = H"331a0f", stroke = H"5c2f18"},
    {name = "Blood Moon", A = H"ff2b4a", B = H"b0176e", bg = H"13040a", panel = H"220811", elem = H"310c19", stroke = H"561429"},
    {name = "Emerald",    A = H"34d399", B = H"a3e635", bg = H"04120b", panel = H"0a2014", elem = H"102e1d", stroke = H"1b5232"},
    {name = "Sakura",     A = H"ffa6d0", B = H"c084fc", bg = H"150a14", panel = H"26122a", elem = H"361a3c", stroke = H"5d2f66"},
    {name = "Void",       A = H"f3f4f6", B = H"7c8091", bg = H"08080a", panel = H"121215", elem = H"1b1b20", stroke = H"34343d"},
}

local T = {text = H"f1eefc", sub = H"8f8aae"}
local function loadTheme(name)
    local pick = THEMES[2]  -- default: Abyss (blue)
    for _, t in ipairs(THEMES) do if t.name == name then pick = t end end
    for k, v in pairs(pick) do T[k] = v end
    return pick
end
loadTheme(Get("Theme"))

----------------------------------------------------------------------
-- HELPERS
----------------------------------------------------------------------
local reg, grads, repaints, conns = {}, {}, {}, {}
local WHITE = Color3.new(1, 1, 1)
local function C(sig, fn) local c = sig:Connect(fn); conns[#conns + 1] = c; return c end
local function New(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do o[k] = v end
    o.Parent = parent
    return o
end
local function R(inst, prop, role) inst[prop] = T[role]; reg[#reg + 1] = {inst, prop, role} end
local function Grad(parent, rot)
    local g = New("UIGradient", {Color = ColorSequence.new(T.A, T.B), Rotation = rot or 0}, parent)
    grads[#grads + 1] = g
    return g
end
local function Corner(p, r) return New("UICorner", {CornerRadius = UDim.new(0, r)}, p) end
local function Pad(p, t, r, b, l)
    return New("UIPadding", {PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r or t),
        PaddingBottom = UDim.new(0, b or t), PaddingLeft = UDim.new(0, l or r or t)}, p)
end
local function List(p, gap, dir)
    return New("UIListLayout", {Padding = UDim.new(0, gap or 0), SortOrder = Enum.SortOrder.LayoutOrder,
        FillDirection = dir or Enum.FillDirection.Vertical}, p)
end
local function Stroke(p, role, th, tr)
    local s = New("UIStroke", {Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, p)
    if role then R(s, "Color", role) else s.Color = WHITE end
    return s
end
-- snappy: short, no overshoot unless asked
local FAST = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local function Tw(o, props, t, style)
    TweenService:Create(o, (t or style) and TweenInfo.new(t or 0.12, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out) or FAST, props):Play()
end
local function Text(parent, txt, size, role, font, props)
    local l = New("TextLabel", {BackgroundTransparency = 1, Text = txt, TextSize = size or 13, Font = font or Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = false}, parent)
    R(l, "TextColor3", role or "text")
    for k, v in pairs(props or {}) do l[k] = v end
    return l
end
local function Set(f, v) pcall(api.Set, f, v) end

local UI = {Elements = {}}

----------------------------------------------------------------------
-- ROOT + WINDOW
----------------------------------------------------------------------
local Gui = New("ScreenGui", {Name = "MercifulAutoDungeons", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 9999})
do
    local ok = pcall(function() Gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
    if not ok or not Gui.Parent then Gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end
end

local WIDTH, HEIGHT = 680, 500
local Main = New("Frame", {Name = "Main", Size = UDim2.fromOffset(WIDTH, HEIGHT), AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.new(0.5, 0, 0.55, 0), ClipsDescendants = true, BorderSizePixel = 0}, Gui)
R(Main, "BackgroundColor3", "bg"); Corner(Main, 16)
local MainStroke = Stroke(Main, nil, 1.5, 0.05)
local MainStrokeGrad = Grad(MainStroke, 0)
local Scale = New("UIScale", {Scale = 1}, Main)
local baseScale = 1
local function fit()
    local cam = workspace.CurrentCamera
    if not cam then return end
    local vp = cam.ViewportSize
    baseScale = math.clamp(math.min(vp.X / (WIDTH + 40), vp.Y / (HEIGHT + 100), 1), 0.4, 1)
    Scale.Scale = baseScale
end
fit()
if workspace.CurrentCamera then C(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), fit) end

local Glow = New("Frame", {Size = UDim2.new(1, 0, 0, 190), BackgroundColor3 = WHITE, BackgroundTransparency = 0.8, BorderSizePixel = 0}, Main)
Grad(Glow, 90).Transparency = NumberSequence.new({NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1)})

----------------------------------------------------------------------
-- HEADER (logo + segmented page switch + window buttons)
----------------------------------------------------------------------
local Head = New("Frame", {Size = UDim2.new(1, 0, 0, 58), BackgroundTransparency = 1}, Main)
local Crest = New("Frame", {Size = UDim2.fromOffset(36, 36), Position = UDim2.fromOffset(16, 11), BackgroundColor3 = WHITE, BorderSizePixel = 0}, Head)
Corner(Crest, 11); Grad(Crest, 45)
New("TextLabel", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "B", Font = Enum.Font.GothamBlack, TextSize = 21, TextColor3 = WHITE}, Crest)
local Title = Text(Head, "MERCIFUL HUB AUTO DUNGEONS", 16, nil, Enum.Font.GothamBlack, {Position = UDim2.fromOffset(62, 10), Size = UDim2.fromOffset(250, 20)})
Title.TextColor3 = WHITE; Grad(Title, 0)
Text(Head, "Made by Merciful", 11, "sub", Enum.Font.GothamMedium, {Position = UDim2.fromOffset(62, 31), Size = UDim2.fromOffset(250, 14)})

-- segmented control
local Seg = New("Frame", {Size = UDim2.fromOffset(176, 32), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.62, 0, 0.5, 0), BorderSizePixel = 0}, Head)
R(Seg, "BackgroundColor3", "panel"); Corner(Seg, 16); Stroke(Seg, "stroke", 1, 0.3)
local SegPill = New("Frame", {Size = UDim2.new(0.5, -4, 1, -4), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = WHITE, BorderSizePixel = 0}, Seg)
Corner(SegPill, 14); Grad(SegPill, 0)
local segBtns = {}
local function SegBtn(txt, i)
    local b = New("TextButton", {Text = txt, Font = Enum.Font.GothamBold, TextSize = 12, AutoButtonColor = false, BackgroundTransparency = 1,
        Size = UDim2.fromScale(0.5, 1), Position = UDim2.fromScale((i - 1) * 0.5, 0), TextColor3 = WHITE}, Seg)
    segBtns[i] = b
    return b
end
local SegMain, SegCred = SegBtn("MAIN", 1), SegBtn("CREDITS", 2)

local function HeadBtn(txt, x)
    local b = New("TextButton", {Text = txt, Font = Enum.Font.GothamBold, TextSize = 15, AutoButtonColor = false,
        Size = UDim2.fromOffset(28, 28), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, x, 0.5, 0)}, Head)
    R(b, "BackgroundColor3", "panel"); R(b, "TextColor3", "sub"); Corner(b, 9)
    C(b.MouseEnter, function() Tw(b, {TextColor3 = WHITE}) end)
    C(b.MouseLeave, function() Tw(b, {TextColor3 = T.sub}) end)
    return b
end
local CloseBtn, MinBtn = HeadBtn("×", -14), HeadBtn("–", -48)

-- window drag (listener only while dragging)
do
    local drag, start, orig, moveC
    C(Head.InputBegan, function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag, start, orig = true, i.Position, Main.Position
            moveC = UserInputService.InputChanged:Connect(function(m)
                if drag and (m.UserInputType == Enum.UserInputType.MouseMovement or m.UserInputType == Enum.UserInputType.Touch) then
                    local d = (m.Position - start) / Scale.Scale
                    Main.Position = UDim2.new(orig.X.Scale, orig.X.Offset + d.X, orig.Y.Scale, orig.Y.Offset + d.Y)
                end
            end)
        end
    end)
    C(UserInputService.InputEnded, function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
            drag = false
            if moveC then moveC:Disconnect(); moveC = nil end
        end
    end)
end

----------------------------------------------------------------------
-- PAGES
----------------------------------------------------------------------
local Body = New("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 64), Size = UDim2.new(1, -28, 1, -76), ClipsDescendants = true}, Main)
local MainPage = New("Frame", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1)}, Body)
local CredPage = New("Frame", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false}, Body)

local currentPage = 1
local function showPage(i)
    if i == currentPage then return end
    currentPage = i
    MainPage.Visible, CredPage.Visible = (i == 1), (i == 2)
    local pg = (i == 1) and MainPage or CredPage
    pg.Position = UDim2.fromOffset(0, 10)
    Tw(pg, {Position = UDim2.fromOffset(0, 0)}, 0.16)
    Tw(SegPill, {Position = UDim2.new((i - 1) * 0.5, (i == 1) and 2 or 2, 0, 2)}, 0.16)
end
C(SegMain.MouseButton1Click, function() showPage(1) end)
C(SegCred.MouseButton1Click, function() showPage(2) end)

----------------------------------------------------------------------
-- ELEMENT FACTORY (rows live inside cards)
----------------------------------------------------------------------
local function Elements(parent)
    local E = {}

    function E.Toggle(flag, title, desc)
        local forceOn = flag == "FastAttackMob"
        local locked, value = forceOn, forceOn or (Get(flag) and true or false)
        local r = New("TextButton", {Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, desc and 44 or 36), BorderSizePixel = 0}, parent)
        R(r, "BackgroundColor3", "elem"); Corner(r, 9)
        local st = Stroke(r, nil, 1, 1)
        local t = Text(r, title, 13, "text", Enum.Font.GothamBold, {Position = UDim2.fromOffset(12, desc and 6 or 0),
            Size = UDim2.new(1, -72, 0, desc and 17 or 36), TextTruncate = Enum.TextTruncate.AtEnd})
        if desc then Text(r, desc, 11, "sub", Enum.Font.Gotham, {Position = UDim2.fromOffset(12, 23), Size = UDim2.new(1, -72, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd}) end
        local sw = New("Frame", {Size = UDim2.fromOffset(38, 20), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), BorderSizePixel = 0}, r)
        R(sw, "BackgroundColor3", "stroke"); Corner(sw, 10)
        local fill = New("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1}, sw)
        Corner(fill, 10); Grad(fill, 0)
        local knob = New("Frame", {Size = UDim2.fromOffset(14, 14), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = WHITE}, sw)
        Corner(knob, 7)
        local o = {}
        local function paint(anim)
            local d = anim and 0.12 or 0
            local on = value and (not locked or forceOn)
            Tw(fill, {BackgroundTransparency = on and 0 or 1}, d)
            Tw(knob, {Position = value and UDim2.fromOffset(21, 3) or UDim2.fromOffset(3, 3)}, d)
            Tw(st, {Transparency = on and 0.35 or 1}, d)
            t.TextTransparency = locked and 0.55 or 0
            sw.BackgroundTransparency = locked and 0.5 or 0
        end
        function o.Set(v) value = forceOn or (v and true or false); paint(true) end
        function o.SetLocked(b) locked = forceOn or b; if forceOn then value = true elseif b and value then value = false; Set(flag, false) end; paint(true) end
        function o.SetTitle(x) t.Text = safeTitleText(x) end
        C(r.MouseButton1Click, function()
            if locked then return end
            value = not value; paint(true); Set(flag, value)
        end)
        C(r.MouseEnter, function() if not locked then Tw(r, {BackgroundColor3 = T.stroke}, 0.1) end end)
        C(r.MouseLeave, function() Tw(r, {BackgroundColor3 = T.elem}, 0.1) end)
        paint(false)
        UI.Elements[flag] = o
        return o
    end

    function E.Slider(flag, title, min, max, step)
        local locked = false
        local value = tonumber(Get(flag)) or min
        local r = New("Frame", {Size = UDim2.new(1, 0, 0, 48), BorderSizePixel = 0}, parent)
        R(r, "BackgroundColor3", "elem"); Corner(r, 9)
        local t = Text(r, title, 13, "text", Enum.Font.GothamBold, {Position = UDim2.fromOffset(12, 6), Size = UDim2.new(1, -80, 0, 16)})
        local v = Text(r, "", 12, "A", Enum.Font.GothamBold, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 6),
            Size = UDim2.fromOffset(64, 16), TextXAlignment = Enum.TextXAlignment.Right})
        local track = New("Frame", {Position = UDim2.new(0, 12, 0, 32), Size = UDim2.new(1, -24, 0, 5), BorderSizePixel = 0}, r)
        R(track, "BackgroundColor3", "stroke"); Corner(track, 3)
        local fill = New("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0}, track)
        Corner(fill, 3); Grad(fill, 0)
        local knob = New("Frame", {Size = UDim2.fromOffset(13, 13), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = WHITE}, track)
        Corner(knob, 7)
        local o = {}
        local function render()
            local p = (max > min) and (value - min) / (max - min) or 0
            fill.Size = UDim2.fromScale(p, 1); knob.Position = UDim2.fromScale(p, 0.5)
            v.Text = string.format("%g", math.floor(value * 100 + 0.5) / 100)
        end
        local function setv(x, fire)
            x = math.clamp(x, min, max)
            if step and step > 0 then x = math.floor(x / step + 0.5) * step end
            x = math.clamp(math.floor(x * 1000 + 0.5) / 1000, min, max)
            value = x; render()
            if fire then Set(flag, x) end
        end
        local dragging, moveC = false, nil
        local function fromX(x)
            local w = track.AbsoluteSize.X
            if w > 0 and not locked then setv(min + (max - min) * math.clamp((x - track.AbsolutePosition.X) / w, 0, 1), true) end
        end
        C(r.InputBegan, function(i)
            if locked then return end
            if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                dragging = true; fromX(i.Position.X)
                Tw(knob, {Size = UDim2.fromOffset(17, 17)}, 0.08)
                moveC = UserInputService.InputChanged:Connect(function(m)
                    if dragging and (m.UserInputType == Enum.UserInputType.MouseMovement or m.UserInputType == Enum.UserInputType.Touch) then fromX(m.Position.X) end
                end)
            end
        end)
        C(UserInputService.InputEnded, function(i)
            if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
                dragging = false; Tw(knob, {Size = UDim2.fromOffset(13, 13)}, 0.08)
                if moveC then moveC:Disconnect(); moveC = nil end
            end
        end)
        function o.Set(x) setv(x, false) end
        function o.SetMin(m) min = m; setv(value, true) end
        function o.SetTitle(x) t.Text = safeTitleText(x) end
        function o.SetLocked(b) locked = b; t.TextTransparency = b and 0.55 or 0; track.BackgroundTransparency = b and 0.6 or 0 end
        render()
        UI.Elements[flag] = o
        return o
    end

    function E.Dropdown(flag, title, values)
        local cur = Get(flag) or values[1]
        local wrap = New("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, ClipsDescendants = true}, parent)
        R(wrap, "BackgroundColor3", "elem"); Corner(wrap, 9)
        List(wrap, 0)
        local head = New("TextButton", {Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36)}, wrap)
        Text(head, title, 13, "text", Enum.Font.GothamBold, {Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0.5, -12, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd})
        local val = Text(head, tostring(cur), 12, "A", Enum.Font.GothamBold, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -28, 0, 0),
            Size = UDim2.new(0.5, -36, 1, 0), TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd})
        local arrow = New("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0, 18), Size = UDim2.fromOffset(16, 16)}, head)
        for _, d in ipairs({{5.5, 45}, {10.5, -45}}) do
            local bar = New("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(d[1], 7.5), Size = UDim2.fromOffset(8, 2), Rotation = d[2], BorderSizePixel = 0}, arrow)
            R(bar, "BackgroundColor3", "sub"); Corner(bar, 1)
        end
        local list = New("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false, LayoutOrder = 1}, wrap)
        Pad(list, 0, 6, 6, 6); List(list, 3)
        local items, o = {}, {}
        local function paint()
            for name, it in pairs(items) do
                local on = name == cur
                it.bg.BackgroundColor3 = on and T.stroke or T.panel
                it.l.TextColor3 = on and T.text or T.sub
            end
        end
        local function build(vals)
            for _, it in pairs(items) do it.bg:Destroy() end
            items = {}
            for i, name in ipairs(vals) do
                local bg = New("TextButton", {Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = i, BorderSizePixel = 0}, list)
                Corner(bg, 7)
                local l = Text(bg, tostring(name), 12, "sub", Enum.Font.GothamMedium, {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -14, 1, 0)})
                items[name] = {bg = bg, l = l}
                bg.MouseButton1Click:Connect(function() cur = name; val.Text = tostring(name); paint(); Set(flag, name) end)
            end
            paint()
        end
        build(values)
        repaints[#repaints + 1] = paint
        local open = false
        C(head.MouseButton1Click, function()
            open = not open; list.Visible = open
            Tw(arrow, {Rotation = open and 180 or 0})
        end)
        function o.Set(x) cur = x; val.Text = tostring(x); paint() end
        function o.SetValues(vals) build(vals) end
        UI.Elements[flag] = o
        return o
    end

    function E.Textbox(flag, title, placeholder)
        local r = New("Frame", {Size = UDim2.new(1, 0, 0, 36), BorderSizePixel = 0}, parent)
        R(r, "BackgroundColor3", "elem"); Corner(r, 9)
        Text(r, title, 13, "text", Enum.Font.GothamBold, {Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0.5, -12, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd})
        local box = New("TextBox", {Text = tostring(Get(flag) or ""), PlaceholderText = placeholder or "", ClearTextOnFocus = false,
            Font = Enum.Font.GothamBold, TextSize = 12, BackgroundTransparency = 1, Size = UDim2.new(0.5, -12, 1, 0),
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0), TextXAlignment = Enum.TextXAlignment.Right}, r)
        R(box, "TextColor3", "A"); R(box, "PlaceholderColor3", "sub")
        C(box.FocusLost, function() Set(flag, box.Text) end)
        local o = {}
        function o.Set(x) box.Text = tostring(x or "") end
        UI.Elements[flag] = o
        return o
    end

    return E
end

local function Card(col, title, slot)
    local f = New("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BorderSizePixel = 0}, col)
    R(f, "BackgroundColor3", "panel"); Corner(f, 12); Stroke(f, "stroke", 1, 0.25)
    Pad(f, 10, 10, 10, 10); List(f, 6)
    local h = New("Frame", {Size = UDim2.new(1, 0, 0, 18), BackgroundTransparency = 1}, f)
    local bar = New("Frame", {Size = UDim2.fromOffset(3, 12), Position = UDim2.fromOffset(0, 3), BorderSizePixel = 0, BackgroundColor3 = WHITE}, h)
    Corner(bar, 2); Grad(bar, 90)
    local l = Text(h, string.upper(title), 11, nil, Enum.Font.GothamBlack, {Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -10, 1, 0)})
    l.TextColor3 = WHITE; Grad(l, 0)
    return Elements(f), f
end

----------------------------------------------------------------------
-- MAIN PAGE: theme strip + LEFT / RIGHT columns
----------------------------------------------------------------------
local ThemeStrip = New("Frame", {Size = UDim2.new(1, 0, 0, 54), BorderSizePixel = 0}, MainPage)
R(ThemeStrip, "BackgroundColor3", "panel"); Corner(ThemeStrip, 12); Stroke(ThemeStrip, "stroke", 1, 0.25)
local themeName = Text(ThemeStrip, "", 12, "A", Enum.Font.GothamBlack, {Position = UDim2.fromOffset(14, 8), Size = UDim2.fromOffset(120, 16)})
Text(ThemeStrip, "THEME", 10, "sub", Enum.Font.GothamBold, {Position = UDim2.fromOffset(14, 26), Size = UDim2.fromOffset(120, 14)})
local themeRow = New("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.new(1, -150, 1, -16)}, ThemeStrip)
List(themeRow, 6, Enum.FillDirection.Horizontal)
local themeCards = {}

local function Column(xScale, xOff, anchor)
    local c = New("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
        Size = UDim2.new(0.5, -5, 1, -64), Position = UDim2.new(xScale, xOff, 0, 62), AnchorPoint = Vector2.new(anchor, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new()}, MainPage)
    R(c, "ScrollBarImageColor3", "A")
    Pad(c, 0, 4, 8, 0); List(c, 10)
    return c
end
local Left = Column(0, 0, 0)
local Right = Column(1, 0, 1)

-- LEFT -----------------------------------------------------------
local liveE, liveCard = Card(Left, "Live", 2)
local floorLbl = Text(liveCard, "FLOOR 1", 11, "A", Enum.Font.GothamBlack, {Size = UDim2.new(1, 0, 0, 14), LayoutOrder = 5})
local statusLbl = Text(liveCard, "Idle", 14, "text", Enum.Font.GothamBold, {Size = UDim2.new(1, 0, 0, 20), TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 6})

local auto = Card(Left, "Automation", 3)
auto.Toggle("AutoFarm", "Auto Fly & Farm", "Flies to mobs and clears floors")
auto.Toggle("AutoBuso", "Auto Buso")
auto.Toggle("AutoV3", "Auto V3")
auto.Toggle("AutoV4", "Auto V4")
auto.Toggle("OneShotEnabled", "One Shot", "Boss floors 5 / 10 / 15 / 20")
auto.Toggle("BringMobs", "Bring Mobs", "Stacks room mobs below you while attacking")

local atk = Card(Left, "Combat", 4)
atk.Toggle("FastAttackMob", "Fast Attack (Always On)")
atk.Toggle("M1FruitEnabled", "Fruit M1")
atk.Toggle("DragonGunM1", "Dragon Gun M1", "Needs Dragonstorm")
atk.Toggle("AutoEquip_Enabled", "Auto Equip")
atk.Dropdown("AutoEquip_SelectedType", "Equip Type", {"Melee", "Blox Fruit", "Sword", "Gun"})

local cards = Card(Left, "Card Picker", 5)
cards.Toggle("AutoCard_Enabled", "Auto Card", "Picks a card between floors")
cards.Toggle("AutoCard_AltClick", "Alt Click")

-- RIGHT ----------------------------------------------------------
local tune = Card(Right, "Tuning", 6)
tune.Slider("FastAttackDelay", "Attack Speed Delay", 0, 1, 0.01)
tune.Slider("M1FruitDelay", "Fruit M1 Delay", 0, 0.5, 0.01)
tune.Slider("DragonGunDelay", "Dragon Gun Delay", 0, 2, 0.05)
tune.Slider("AttackRange", "Attack Range", 50, 2000, 10)
tune.Slider("AboveMonsterOffset", "Mob Height Offset", 0, 50, 1)
tune.Slider("TweenSpeed", "Tween Speed", 25, 500, 5)
tune.Slider("BringSpeed", "Bring Mobs Drag Speed", 10, 300, 10)

local dun = Card(Right, "Dungeon", 7)
dun.Dropdown("Mode", "Mode", {"Single", "Team"})
dun.Dropdown("Role", "Team Role", {"Member", "Captain"})
dun.Slider("ExpectedMembers", "Expected Members (0 = auto)", 0, 10, 1)
dun.Toggle("AutoStartDungeon", "Auto Start", "Flies above a pad and starts the run")
dun.Slider("AutoStartDelay", "Console Flight Delay (s)", 1, 60, 1)
dun.Dropdown("DungeonDifficulty", "Difficulty", {"Normal", "Hard", "Challenge"})



local trinkets = Card(Right, "Trinkets", 8)
trinkets.Toggle("AutoFuseCleanTrinkets", "Auto Fuse Clean Trinkets", "Fuse three matching clean Grade I/II trinkets")
trinkets.Toggle("AutoBuyTrinkets", "Auto Buy Trinkets", "Purchase trinkets using available Data")

local sys = Card(Right, "System", 9)


sys.Toggle("AutoCameraShakeOff", "Disable Camera Shake")
sys.Toggle("AutoFastMode", "Fast Mode", "Smooths map materials")
sys.Toggle("UI_Island", "Dynamic Island")
sys.Toggle("UI_Anim", "Animated Borders", "Off = max FPS")
sys.Toggle("UI_Orb", "Floating Button")

----------------------------------------------------------------------
-- CREDITS PAGE
----------------------------------------------------------------------
local CredScroll = New("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, Size = UDim2.fromScale(1, 1),
    AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new()}, CredPage)
R(CredScroll, "ScrollBarImageColor3", "A")
Pad(CredScroll, 0, 4, 8, 0); List(CredScroll, 10)

local hero = New("Frame", {Size = UDim2.new(1, 0, 0, 96), BorderSizePixel = 0}, CredScroll)
hero.BackgroundColor3 = WHITE; Corner(hero, 14); Grad(hero, 20)
New("TextLabel", {BackgroundTransparency = 1, Text = "MERCIFUL HUB AUTO DUNGEONS", Font = Enum.Font.GothamBlack, TextSize = 22, TextColor3 = WHITE,
    TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(20, 18), Size = UDim2.new(1, -40, 0, 28)}, hero)
New("TextLabel", {BackgroundTransparency = 1, Text = "Built and maintained by Merciful.", Font = Enum.Font.GothamMedium, TextSize = 12,
    TextColor3 = WHITE, TextTransparency = 0.15, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(20, 50), Size = UDim2.new(1, -40, 0, 16)}, hero)
New("TextLabel", {BackgroundTransparency = 1, Text = "Press Left Ctrl to hide / show the menu", Font = Enum.Font.Gotham, TextSize = 11,
    TextColor3 = WHITE, TextTransparency = 0.3, TextXAlignment = Enum.TextXAlignment.Left, Position = UDim2.fromOffset(20, 68), Size = UDim2.new(1, -40, 0, 14)}, hero)

local owners = CredScroll
local ownerGrid = New("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1}, CredScroll)
New("UIGridLayout", {CellSize = UDim2.new(0.5, -5, 0, 74), CellPadding = UDim2.fromOffset(10, 10), SortOrder = Enum.SortOrder.LayoutOrder}, ownerGrid)

local function OwnerCard(name, handle, order)
    local f = New("Frame", {BorderSizePixel = 0, LayoutOrder = order}, ownerGrid)
    R(f, "BackgroundColor3", "panel"); Corner(f, 14); Stroke(f, "stroke", 1, 0.2)
    local av = New("Frame", {Size = UDim2.fromOffset(46, 46), Position = UDim2.fromOffset(14, 14), BackgroundColor3 = WHITE, BorderSizePixel = 0}, f)
    Corner(av, 23); Grad(av, 45)
    New("TextLabel", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = string.sub(name, 1, 1), Font = Enum.Font.GothamBlack, TextSize = 22, TextColor3 = WHITE}, av)
    Text(f, name, 17, "text", Enum.Font.GothamBlack, {Position = UDim2.fromOffset(70, 15), Size = UDim2.new(1, -84, 0, 22)})
    -- "Discord" sits under the name: hover reacts, click copies the handle (never shown)
    local pill = New("TextButton", {Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(70, 40), Size = UDim2.fromOffset(96, 22), BorderSizePixel = 0}, f)
    R(pill, "BackgroundColor3", "elem"); Corner(pill, 11); Stroke(pill, "stroke", 1, 0.3)
    local fillP = New("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 2}, pill)
    Corner(fillP, 11); Grad(fillP, 0)
    local lbl = New("TextLabel", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "Discord", Font = Enum.Font.GothamBold,
        TextSize = 11, TextColor3 = WHITE, ZIndex = 3}, pill)
    local busy, hover = false, false
    C(pill.MouseEnter, function() hover = true; if not busy then Tw(fillP, {BackgroundTransparency = 0.55}, 0.1) end end)
    C(pill.MouseLeave, function() hover = false; if not busy then Tw(fillP, {BackgroundTransparency = 1}, 0.1) end end)
    C(pill.MouseButton1Click, function()
        pcall(function() (setclipboard or toclipboard)(handle) end)
        if busy then return end
        busy = true; lbl.Text = "Copied ✓"; Tw(fillP, {BackgroundTransparency = 0}, 0.08)
        task.delay(1.2, function()
            lbl.Text = "Discord"; busy = false
            Tw(fillP, {BackgroundTransparency = hover and 0.55 or 1}, 0.15)
        end)
    end)
end
OwnerCard("Merciful", "mercifuldragon_", 1)

local note = New("Frame", {Size = UDim2.new(1, 0, 0, 56), BorderSizePixel = 0}, CredScroll)
R(note, "BackgroundColor3", "panel"); Corner(note, 12); Stroke(note, "stroke", 1, 0.25)
Text(note, "Need help or want to report a bug? Message either owner on Discord.", 12, "sub", Enum.Font.Gotham,
    {Position = UDim2.fromOffset(16, 0), Size = UDim2.new(1, -32, 1, 0), TextWrapped = true})

----------------------------------------------------------------------
-- DYNAMIC ISLAND
----------------------------------------------------------------------
local Island = New("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.fromOffset(440, 230), ZIndex = 50}, Gui)
local Pill = New("TextButton", {Text = "", AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0),
    BackgroundColor3 = Color3.fromRGB(3, 3, 7), Size = UDim2.fromOffset(400, 40), ClipsDescendants = true, ZIndex = 50, BorderSizePixel = 0}, Island)
Corner(Pill, 20)
local PillGrad = Grad(Stroke(Pill, nil, 1.5, 0), 0)

local Dot = New("Frame", {Size = UDim2.fromOffset(10, 10), Position = UDim2.fromOffset(16, 15), ZIndex = 51, BorderSizePixel = 0}, Pill)
R(Dot, "BackgroundColor3", "A"); Corner(Dot, 5)
local Ring = New("Frame", {Size = UDim2.fromOffset(10, 10), Position = UDim2.fromOffset(16, 15), ZIndex = 50, BackgroundTransparency = 0.6, BorderSizePixel = 0}, Pill)
R(Ring, "BackgroundColor3", "A"); Corner(Ring, 10)
local PillFloor = Text(Pill, "F1", 12, "B", Enum.Font.GothamBlack, {Position = UDim2.fromOffset(36, 0), Size = UDim2.fromOffset(34, 40), ZIndex = 51})
local PillText = Text(Pill, "Idle", 12, "text", Enum.Font.GothamBold, {Position = UDim2.fromOffset(70, 0), Size = UDim2.new(1, -244, 0, 40), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 51})
local PillTimers = Text(Pill, "", 11, "sub", Enum.Font.GothamBold, {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 0), Size = UDim2.fromOffset(160, 40), TextXAlignment = Enum.TextXAlignment.Right, ZIndex = 51})

local Detail = New("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 44), Size = UDim2.new(1, 0, 1, -44), Visible = false, ZIndex = 51}, Pill)
Pad(Detail, 2, 18, 12, 18)
Text(Detail, "MERCIFUL HUB AUTO DUNGEONS", 11, "sub", Enum.Font.GothamBlack, {Size = UDim2.new(1, 0, 0, 14), ZIndex = 51})
local DStatus = Text(Detail, "Idle", 14, "text", Enum.Font.GothamBold, {Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 22), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 51})
local DTag = Text(Detail, "", 11, "A", Enum.Font.GothamBold, {Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 0, 14), ZIndex = 51})
local PipRow = New("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 66), Size = UDim2.new(1, 0, 0, 12), ZIndex = 51}, Detail)
List(PipRow, 3, Enum.FillDirection.Horizontal)
local BOSS = {[5] = true, [10] = true, [15] = true, [20] = true}
local pips = {}
for i = 1, 20 do
    local p = New("Frame", {Size = UDim2.new(1 / 20, -3, 0, BOSS[i] and 12 or 7), BorderSizePixel = 0, ZIndex = 51, LayoutOrder = i,
        Position = UDim2.fromOffset(0, BOSS[i] and 0 or 5)}, PipRow)
    Corner(p, 2)
    pips[i] = p
end
local DLeader = Text(Detail, "LEADER  -", 11, "text", Enum.Font.GothamBold, {Position = UDim2.fromOffset(0, 88), Size = UDim2.new(1, 0, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 51})
local DMembers = Text(Detail, "MEMBERS  -", 11, "sub", Enum.Font.GothamMedium, {Position = UDim2.fromOffset(0, 106), Size = UDim2.new(1, 0, 0, 30), TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 51})
local DTimes = Text(Detail, "", 11, "A", Enum.Font.GothamBold, {Position = UDim2.fromOffset(0, 140), Size = UDim2.new(1, 0, 0, 14), TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 51})

local curFloor, curStatus, expanded = 1, "Idle", false
local function paintPips()
    for i, p in ipairs(pips) do
        p.BackgroundColor3 = (i < curFloor and T.A) or (i == curFloor and T.B) or T.elem
    end
end
local function setExpanded(x)
    expanded = x
    if x then
        Tw(Pill, {Size = UDim2.fromOffset(440, 214)}, 0.22, Enum.EasingStyle.Quint)
        task.delay(0.06, function() if expanded then Detail.Visible = true end end)
    else
        Detail.Visible = false
        Tw(Pill, {Size = UDim2.fromOffset(400, 40)}, 0.18, Enum.EasingStyle.Quint)
    end
end
C(Pill.MouseButton1Click, function() setExpanded(not expanded) end)

function UI.SetStatus(floor, status)
    floor = tonumber(floor) or curFloor
    status = tostring(status or curStatus)
    if floor ~= curFloor or status ~= curStatus then
        curFloor, curStatus = floor, status
        PillFloor.Text = "F" .. floor
        PillText.Text = status
        DStatus.Text = status
        DTag.Text = BOSS[floor] and ("BOSS FLOOR  •  " .. floor .. " / 20") or ("FLOOR  " .. floor .. " / 20")
        floorLbl.Text = BOSS[floor] and ("FLOOR " .. floor .. "  •  BOSS") or ("FLOOR " .. floor)
        statusLbl.Text = status
        paintPips()
    end
end
function UI.SetLocked(flag, b) local e = UI.Elements[flag]; if e and e.SetLocked then e.SetLocked(b) end end
function UI.SetTitle(flag, s) local e = UI.Elements[flag]; if e and e.SetTitle then e.SetTitle(s) end end
function UI.SetMin(flag, n) local e = UI.Elements[flag]; if e and e.SetMin then e.SetMin(n) end end
function UI.SetTimers(compact, detail)
    compact = tostring(compact or "")
    detail = tostring(detail or "")
    if PillTimers.Text ~= compact then PillTimers.Text = compact end
    if DTimes.Text ~= detail then DTimes.Text = detail end
end
function UI.SetTeam(leaderLine, membersLine)
    leaderLine = tostring(leaderLine or "")
    membersLine = tostring(membersLine or "")
    if DLeader.Text ~= leaderLine then DLeader.Text = leaderLine end
    if DMembers.Text ~= membersLine then DMembers.Text = membersLine end
end
function UI.RefreshPlayers() end

----------------------------------------------------------------------
-- ORB + OPEN/CLOSE (LEFT CTRL)
----------------------------------------------------------------------
local Orb = New("TextButton", {Text = "B", Font = Enum.Font.GothamBlack, TextSize = 18, TextColor3 = WHITE, AutoButtonColor = false,
    Size = UDim2.fromOffset(46, 46), Position = UDim2.new(0, 14, 0.5, -23), ZIndex = 40, BorderSizePixel = 0}, Gui)
R(Orb, "BackgroundColor3", "bg"); Corner(Orb, 23)
local OrbGrad = Grad(Stroke(Orb, nil, 2, 0), 0)

local orbWanted = true
local isOpen, openToken = true, 0
local function setOpen(x)
    if x == isOpen then return end
    isOpen = x
    Orb.Visible = orbWanted or not x   -- always have a way back when minimized
    openToken += 1
    local tok = openToken
    if x then
        Main.Visible = true
        Scale.Scale = baseScale * 0.94
        Tw(Scale, {Scale = baseScale}, 0.16, Enum.EasingStyle.Quint)
    else
        Tw(Scale, {Scale = baseScale * 0.94}, 0.1)
        task.delay(0.1, function() if openToken == tok and not isOpen then Main.Visible = false; Scale.Scale = baseScale end end)
    end
end
UI.SetOpen = setOpen
C(MinBtn.MouseButton1Click, function() setOpen(false) end)
C(CloseBtn.MouseButton1Click, function() setOpen(false) end)
C(UserInputService.InputBegan, function(i)
    if i.KeyCode == Enum.KeyCode.LeftControl and not UserInputService:GetFocusedTextBox() then setOpen(not isOpen) end
end)
do
    local down, start, orig, moved
    local function isPtr(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
    C(Orb.InputBegan, function(i)
        if isPtr(i) then down, start, orig, moved = true, i.Position, Orb.Position, 0 end
    end)
    C(UserInputService.InputChanged, function(i)
        if down and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local dx, dy = i.Position.X - start.X, i.Position.Y - start.Y
            moved = math.max(moved, math.sqrt(dx * dx + dy * dy))
            if moved >= 6 then
                Orb.Position = UDim2.new(orig.X.Scale, orig.X.Offset + dx, orig.Y.Scale, orig.Y.Offset + dy)
            end
        end
    end)
    C(UserInputService.InputEnded, function(i)
        if down and isPtr(i) then
            down = false
            if moved < 6 then setOpen(not isOpen) end
        end
    end)
end

----------------------------------------------------------------------
-- THEME SWITCHING
----------------------------------------------------------------------
local function applyTheme(name)
    local pick = loadTheme(name)
    for i = #reg, 1, -1 do
        local r = reg[i]
        if r[1] and r[1].Parent then r[1][r[2]] = T[r[3]] else table.remove(reg, i) end
    end
    for _, g in ipairs(grads) do if g.Parent then g.Color = ColorSequence.new(T.A, T.B) end end
    for _, fn in ipairs(repaints) do pcall(fn) end
    paintPips()
    for n, c in pairs(themeCards) do c.stroke.Transparency = (n == pick.name) and 0 or 0.8 end
    themeName.Text = string.upper(pick.name)
    Set("Theme", pick.name)
end
for i, th in ipairs(THEMES) do
    local card = New("TextButton", {Text = "", AutoButtonColor = false, Size = UDim2.new(1 / #THEMES, -6, 1, 0), BorderSizePixel = 0, LayoutOrder = i}, themeRow)
    card.BackgroundColor3 = th.bg; Corner(card, 9)
    local st = New("UIStroke", {Color = th.A, Thickness = 2, Transparency = 0.8, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, card)
    local top = New("Frame", {Size = UDim2.new(1, -8, 0.5, -3), Position = UDim2.fromOffset(4, 4), BackgroundColor3 = WHITE, BorderSizePixel = 0}, card)
    Corner(top, 5)
    New("UIGradient", {Color = ColorSequence.new(th.A, th.B), Rotation = 20}, top)
    local lo = New("Frame", {Size = UDim2.new(1, -8, 0.5, -7), Position = UDim2.new(0, 4, 0.5, 3), BackgroundColor3 = th.elem, BorderSizePixel = 0}, card)
    Corner(lo, 4)
    themeCards[th.name] = {stroke = st}
    C(card.MouseEnter, function() themeName.Text = string.upper(th.name) end)
    C(card.MouseLeave, function() themeName.Text = string.upper(T.name or "") end)
    C(card.MouseButton1Click, function() applyTheme(th.name) end)
end

----------------------------------------------------------------------
-- INTERFACE FLAGS (live)
----------------------------------------------------------------------
local animated = true
local rawSet = api.Set
api.Set = function(flag, v)
    if flag == "UI_Island" then Island.Visible = v and true or false
    elseif flag == "UI_Anim" then animated = v and true or false
    elseif flag == "UI_Orb" then orbWanted = v and true or false; Orb.Visible = orbWanted or not isOpen end
    pcall(rawSet, flag, v)
end
for flag in pairs({UI_Island = true, UI_Anim = true, UI_Orb = true}) do
    local v = Get(flag); if v == nil then v = true; demo[flag] = true end
    UI.Elements[flag].Set(v)
    api.Set(flag, v)
end

----------------------------------------------------------------------
-- ANIMATION: one connection, skipped when off / hidden
----------------------------------------------------------------------
local t0 = os.clock()
C(RunService.RenderStepped, function()
    if not animated then return end
    local t = os.clock() - t0
    if Main.Visible then MainStrokeGrad.Rotation = (t * 30) % 360 end
    if Island.Visible then
        PillGrad.Rotation = (t * 80) % 360
        local s = 10 + (math.sin(t * 3) * 0.5 + 0.5) * 10
        Ring.Size = UDim2.fromOffset(s, s)
        Ring.Position = UDim2.fromOffset(21 - s / 2, 20 - s / 2)
        Ring.BackgroundTransparency = 0.45 + (s - 10) / 20
    end
    if Orb.Visible then OrbGrad.Rotation = (t * 100) % 360 end
end)

----------------------------------------------------------------------
-- CLEANUP + START
----------------------------------------------------------------------
function UI.Destroy()
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    conns = {}
    pcall(function() Gui:Destroy() end)
    genv.MercifulUI = nil
end
genv.MercifulUI = UI

applyTheme(T.name)
UI.SetStatus(1, "Idle")

return UI]=])()

    MercifulUI = UI
    fruitM1SliderObj = UI.Elements.M1FruitDelay
    dragonM1SliderObj = UI.Elements.DragonGunDelay
    dragonM1ToggleObj = UI.Elements.DragonGunM1
    oneShotToggleObj = UI.Elements.OneShotEnabled

    -- Keep the original combat/farm status update interface.
    local statusAdapter = {}
    function statusAdapter:SetTitle(_)
        if MercifulUI then MercifulUI.SetStatus(State.LockedLevel, State.StatusText) end
    end

    -- Keep the original floor/status display current from the first frame.
    UI.SetStatus(State.LockedLevel, State.StatusText)

    -- Preserve the original low-overhead physics stabilizer used by Auto Farm.
    local zeroVelocity = Vector3.new(0, 0, 0)
    local supportsAssemblyVelocity = pcall(function()
        return workspace.Terrain.AssemblyLinearVelocity ~= nil
    end)
    addConnection(RunService.Heartbeat:Connect(function()
        if State.AutoFarm and character and hrp and humanoid and humanoid.Health > 0 then
            for _, part in ipairs(character:GetChildren()) do
                if part:IsA("BasePart") then
                    part.Velocity = zeroVelocity
                    part.RotVelocity = zeroVelocity
                    if supportsAssemblyVelocity then
                        part.AssemblyLinearVelocity = zeroVelocity
                        part.AssemblyAngularVelocity = zeroVelocity
                    end
                end
            end
        end
    end))

    return statusAdapter
end

local uiOk, statusLabel = pcall(buildUI)
if not uiOk or not statusLabel then
    warn("Failed to build UI: ", tostring(statusLabel))
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "UI Error",
            Text = "Failed to build the interface. Check executor compatibility.",
            Duration = 5,
        })
    end)
    getgenv().DungeonScriptLoaded = nil
    return
end
if Config.AutoBuyTrinkets or Config.AutoFuseCleanTrinkets then
    TrinketAutomation.StartWorker()
end


-- ============================================================
-- MEYY-STYLE TEAM SERVER SYNC
-- All team accounts must share the executor's local script folder.
-- Auto mode: first account without a fresh leader record becomes captain;
-- subsequent accounts register as members and follow the captain in the same server.
-- ============================================================
do
    local SYNC_FILE = FOLDER .. "/API_JobID.json"
    local MEMBER_PREFIX = "Member_"
    local MEMBER_TTL = 30
    local LEADER_TTL = 30
    local lastRole = nil

    local function fsReady()
        return type(isfile) == "function" and type(readfile) == "function"
            and type(writefile) == "function" and type(isfolder) == "function"
            and type(makefolder) == "function"
    end

    local function readJson(path)
        local okFile, exists = pcall(isfile, path)
        if not okFile or not exists then return nil end
        local ok, data = pcall(function()
            return HttpService:JSONDecode(readfile(path))
        end)
        if ok and type(data) == "table" then return data end
        return nil
    end

    local function memberPath(name)
        return FOLDER .. "/" .. MEMBER_PREFIX .. string.lower(name) .. ".json"
    end

    local function clearTeam()
        State.MemberList = {}
        State.MemberNames = {}
        State.TeamSet = {}
        State.MemberSig = ""
        State.MemberSigAt = os.clock()
        State.TeamNote = nil
    end

    local function setFollowTarget(name, enabled)
        name = tostring(name or "__SELF__")
        enabled = enabled == true
        if Config.FollowPlayerName ~= name or Config.FollowPlayerEnabled ~= enabled then
            Config.FollowPlayerName = name
            Config.FollowPlayerEnabled = enabled
            SaveSettings()
        end
    end

    local function scanMembers()
        local out = {}
        if type(listfiles) ~= "function" then return out end
        local ok, files = pcall(listfiles, FOLDER)
        if not ok or type(files) ~= "table" then return out end
        local me = string.lower(player.Name)
        for _, path in ipairs(files) do
            local lname = tostring(path):match(MEMBER_PREFIX .. "([^/\\]+)%.json$")
            if lname and lname ~= me then
                local d = readJson(path)
                if d and d.name and type(d.time) == "number"
                    and math.abs(os.time() - d.time) <= MEMBER_TTL then
                    out[#out + 1] = {
                        name = tostring(d.name),
                        lname = string.lower(tostring(d.name)),
                        jobid = d.jobid
                    }
                end
            end
        end
        table.sort(out, function(a, b) return a.lname < b.lname end)
        return out
    end



    local function resolveRole()
        if Config.Mode == "single" then return "solo" end
        return Config.Role == "leader" and "leader" or "member"
    end

    local function teamStep()
        local role = resolveRole()
        State.ResolvedRole = role

        if role ~= lastRole then
            if lastRole == "member" and fsReady() and type(delfile) == "function" then
                pcall(function()
                    local path = memberPath(player.Name)
                    if isfile(path) then delfile(path) end
                end)
            end
            clearTeam()
            lastRole = role
        end

        if role == "solo" then
            setFollowTarget("__SELF__", false)
            State.TeamNote = nil
            State.MemberNames = {}
            return
        elseif role == "leader" then
            setFollowTarget("__SELF__", false)
        end

        if not fsReady() then
            State.TeamNote = "Team sync requires executor file access"
            return
        end
        if not isfolder(FOLDER) then makefolder(FOLDER) end

        if role == "leader" then
            local list = scanMembers()
            local lnames, names, set = {}, {}, {}
            for _, member in ipairs(list) do
                lnames[#lnames + 1] = member.lname
                names[#names + 1] = member.name
                set[member.lname] = true
            end
            local signature = table.concat(lnames, ",")
            if signature ~= State.MemberSig then
                State.MemberSig = signature
                State.MemberSigAt = os.clock()
            end
            State.MemberList = list
            State.MemberNames = names
            State.TeamSet = set
            State.TeamNote = nil
            writefile(SYNC_FILE, HttpService:JSONEncode({
                success = true,
                data = {
                    jobid = game.JobId,
                    placeid = game.PlaceId,
                    count = #Players:GetPlayers(),
                    leader = string.lower(player.Name),
                    leaderName = player.Name,
                    time = os.time()
                },
                members = names
            }))
            return
        end

        -- Member heartbeat and leader lookup; server hopping is disabled.
        writefile(memberPath(player.Name), HttpService:JSONEncode({
            name = player.Name,
            jobid = game.JobId,
            placeid = game.PlaceId,
            time = os.time()
        }))

        local d = readJson(SYNC_FILE)
        local info = d and d.success and d.data
        if type(info) ~= "table" or type(info.time) ~= "number"
            or math.abs(os.time() - info.time) > LEADER_TTL
            or info.placeid ~= game.PlaceId then
            setFollowTarget("__SELF__", false)
            State.TeamNote = "Member: waiting for captain..."
            return
        end

        local leaderName = tostring(info.leaderName or info.leader or "")
        if leaderName == "" then
            setFollowTarget("__SELF__", false)
            State.TeamNote = "Member: waiting for captain..."
            return
        end

        local leaderInServer = false
        for _, other in ipairs(Players:GetPlayers()) do
            if string.lower(other.Name) == string.lower(leaderName) then
                leaderName = other.Name
                leaderInServer = true
                break
            end
        end
        setFollowTarget(leaderName, true)

        local names = {}
        if type(d.members) == "table" then
            for _, name in ipairs(d.members) do names[#names + 1] = tostring(name) end
        end
        State.MemberNames = names

        if leaderInServer then
            State.TeamNote = nil
        elseif info.jobid and info.jobid ~= game.JobId then
            State.TeamNote = "Member: captain is in another server (server hop disabled)"
        else
            State.TeamNote = "Member: waiting for captain to appear..."
        end
    end

    task.spawn(function()
        while scriptRunning do
            local ok, err = pcall(teamStep)
            if not ok and os.clock() - (State.LastTeamWarn or 0) > 10 then
                State.LastTeamWarn = os.clock()
                warn("[Merciful Team Sync] " .. tostring(err))
            end
            task.wait(2)
        end
    end)
end


do
    local scriptStartClock = os.clock()
    local function serverElapsed()
        local ok, value = pcall(function() return time() end)
        if ok and type(value) == "number" and value > 0 then return value end
        return os.clock() - scriptStartClock
    end
    local function fmt(seconds)
        seconds = math.max(0, math.floor(seconds))
        local h = seconds // 3600
        local m = (seconds % 3600) // 60
        local s = seconds % 60
        if h > 0 then return string.format("%d:%02d:%02d", h, m, s) end
        return string.format("%02d:%02d", m, s)
    end

    local inRun, runStart, runMaxFloor, leftAt = false, 0, 0, nil
    local lastDur, lastCleared, lastFloor = nil, false, 0

    task.spawn(function()
        while scriptRunning do
            task.wait(0.5)
            pcall(function()
                local char = player.Character
                if not (char and char:FindFirstChild("HumanoidRootPart")) then return end
                local level = getCharacterDungeonLevel(player)
                if level then
                    if not inRun then
                        inRun = true
                        runStart = tick()
                        runMaxFloor = level
                    end
                    if level > runMaxFloor then runMaxFloor = level end
                    leftAt = nil
                elseif inRun then
                    leftAt = leftAt or tick()
                    if tick() - leftAt >= 4 then
                        inRun = false
                        lastDur = leftAt - runStart
                        lastFloor = runMaxFloor
                        lastCleared = runMaxFloor >= 20
                    end
                end
            end)
        end
    end)

    local function joinNames(list, selfName)
        if #list == 0 then return "none yet" end
        local out = {}
        for i, name in ipairs(list) do
            if i > 6 then
                out[#out + 1] = "+" .. tostring(#list - 6) .. " more"
                break
            end
            if selfName and string.lower(name) == string.lower(selfName) then
                out[#out + 1] = name .. " (you)"
            else
                out[#out + 1] = name
            end
        end
        return table.concat(out, ", ")
    end

    task.spawn(function()
        while scriptRunning do
            task.wait(1)
            pcall(function()
                if not MercifulUI then return end
                local runNow = inRun and fmt(tick() - runStart) or nil
                local lastText = "--:--"
                if lastDur then
                    lastText = fmt(lastDur) .. (lastCleared and " (cleared)" or (" (ended F" .. tostring(lastFloor) .. ")"))
                end
                local compactRun = runNow and ("RUN " .. runNow) or (lastDur and ("LAST " .. fmt(lastDur)) or "RUN --:--")
                MercifulUI.SetTimers(
                    "SRV " .. fmt(serverElapsed()) .. " | " .. compactRun,
                    "SERVER " .. fmt(serverElapsed()) .. "   RUN " .. (runNow or "--:--") .. "   LAST " .. lastText
                )

                local role = State.ResolvedRole or Config.Role
                local leaderLine, membersLine
                if role == "leader" then
                    leaderLine = "CAPTAIN  " .. player.Name .. " (you)"
                    membersLine = "MEMBERS (" .. #State.MemberNames .. ")  " .. joinNames(State.MemberNames, nil)
                elseif role == "member" then
                    local leaderName = Config.FollowPlayerName
                    local known = leaderName ~= "" and leaderName ~= "__SELF__"
                    leaderLine = "CAPTAIN  " .. (known and leaderName or "searching...") .. "   |   you: member"
                    local names, hasSelf = {}, false
                    for _, name in ipairs(State.MemberNames) do
                        names[#names + 1] = name
                        if string.lower(name) == string.lower(player.Name) then hasSelf = true end
                    end
                    if not hasSelf then names[#names + 1] = player.Name end
                    membersLine = "MEMBERS (" .. #names .. ")  " .. joinNames(names, player.Name)
                else
                    leaderLine = "SINGLE  " .. player.Name
                    membersLine = "MEMBERS  none (single mode)"
                end
                MercifulUI.SetTeam(leaderLine, membersLine)
            end)
        end
    end)
end

-- ============================================================
-- ============================================================
return statusLabel
end
statusLabel = runMercifulUI()
if not statusLabel then return end
local mainLoop = (function()
    LPH_ATTRIBUTES(ENCRYPT("037169a687051f14a0c4855cd5f3b1e319ea2e2d7ceb3d92b8d2217804316d6b", "037169a687051f14a0c4855cd5f3b1e319ea2e2d7ceb3d92b8d2217804316d6b"))
    local dungeonTeleporting = false
    local lastDungeonTeleport = 0
    local pyroState = { mob = nil, untilT = 0, nextT = 0 }
    local enterRoomTime = tick()
    local lastSeenTargetTime = 0
    local lastAttackedFloor = 0
    local lastVoidRescue = 0
    local pendingLevel, pendingLevelCount = nil, 0
    local stuckSince = 0
    local stuckFor, lastMovePos = 0, nil
    local WIDE_SCAN_RANGE = 5000
    local WIDE_SCAN_TRIGGER = 2
    local WIDE_SCAN_WAIT = 0
    local clearPhaseStart = 0
    local lastTargetPos = nil
    local lastTargetFocus = nil
    local wideScanTarget = nil
    local wideScanTime = 0
    local ORBIT_RADIUS  = CONFIG.CombatOrbitRadius or 4
    local ORBIT_SPEED   = CONFIG.CombatOrbitSpeed or 1.6
    local orbitAngle    = math.random() * math.pi * 2
    local orbitLastTick = os.clock()
    local orbitCenter   = nil
    local hoverBaseY    = nil
    local orbitArrived  = false
    local function orbitOffset()
        LPH_ATTRIBUTES(VM(NONE))
        local now = os.clock()
        local dt = math.clamp(now - orbitLastTick, 0, 0.5)
        orbitLastTick = now
        orbitAngle = orbitAngle + dt * ORBIT_SPEED
        if orbitAngle > math.pi * 2 then orbitAngle = orbitAngle - math.pi * 2 end
        local bob = orbitArrived
        local jit = tonumber(CONFIG.CombatOrbitJitter) or 0
        local jx, jy, jz = 0, 0, 0
        if jit > 0 then
            jx = (math.random() * 2 - 1) * jit
            jy = (math.random() * 2 - 1) * jit
            jz = (math.random() * 2 - 1) * jit
        end
        return Vector3.new(
            math.cos(orbitAngle) * ORBIT_RADIUS + (bob and State.flyXBob() or 0) + jx,
            getAboveMonsterOffset()              + (bob and State.flyYBob() or 0) + jy,
            math.sin(orbitAngle) * ORBIT_RADIUS + (bob and State.flyZBob() or 0) + jz
        )
    end
    local stallTrack = { target = nil, lastHp = 0, lastChange = 0 }
    local function isPropModel(model)
        if not model then return false end
        if model.Name == "PropHitboxPlaceholder" then return true end
        local head = model:FindFirstChild("Head")
        local root = model:FindFirstChild("HumanoidRootPart")
        if head and root and head:IsA("BasePart") and root:IsA("BasePart")
            and head.Size.Y <= 0.5 and root.Size.X >= 6 then
            local hum = model:FindFirstChildOfClass("Humanoid")
            return hum and hum.MaxHealth > 0 and hum.MaxHealth <= (CONFIG.PropMaxHP or 5000)
        end
        return false
    end
    local function bringFocusPoint(mobHRP)
        return mobHRP.Position
    end
    local function faceCFrame(pos, focus)
        LPH_ATTRIBUTES(VM(NONE))
        if focus then
            local flatFocus = Vector3.new(focus.X, pos.Y, focus.Z)
            local d = pos - flatFocus
            if d.Magnitude > 0.6 then
                local ok, cf = pcall(CFrame.lookAt, pos, flatFocus)
                if ok and cf then return cf end
            end
        end
        return CFrame.new(pos)
    end
    local function isStalled(model)
        if not model then return false end
        local hum = model:FindFirstChildOfClass("Humanoid")
        if not hum then
            stallTrack.target = nil
            return false
        end
        if model ~= stallTrack.target then
            stallTrack.target = model
            stallTrack.lastHp = hum.Health
            stallTrack.lastChange = os.clock()
            return false
        end
        if hum.Health < stallTrack.lastHp - 1 then
            stallTrack.lastHp = hum.Health
            stallTrack.lastChange = os.clock()
            return false
        end
        return os.clock() - stallTrack.lastChange > (CONFIG.StallTime or 5)
    end
    while scriptRunning do
        task.wait(0.15)
        getRef()

        pcall(BossFloors.Refresh)
        if not character or not hrp or not humanoid or humanoid.Health <= 0 then
            State.WasDead = true
            State.FindingNextFloor = false
            State.StatusText = T("等待角色重生...", "Waiting for respawn...")
            do

            local m0 = workspace:FindFirstChild("Map")
            local inDungeonNow = (m0 and m0:FindFirstChild("Dungeon")) ~= nil
            statusLabel:SetTitle(
                followingPlayerNow
                    and (T("跟隨玩家 | 狀態：", "Following | Status: ") .. tostring(State.StatusText))
                    or ((not inDungeonNow)
                        and (T("大廳 | 狀態：", "Hub | Status: ") .. tostring(State.StatusText)))
                    or (T("關卡：第 ", "Floor: ") .. tostring(State.LockedLevel) .. T(" 關 | 狀態：", " | Status: ") .. tostring(State.StatusText))
            )
            end
            continue
        end
        if State.WasDead then
            State.WasDead = false
            enterRoomTime = 0
            lastSeenTargetTime = tick() - 1
            clearPhaseStart = 0
            stuckSince = tick()
            State.WideScan = false
            State.FindingNextFloor = false
            if currentTween then pcall(function() currentTween:Cancel() end); currentTween = nil end
            currentFlyCFrame = nil
            lastFlyTarget = nil
            lastFlyDist = nil
        end

        do
            local goal = lastTargetPos
            if goal and State.AutoFarm then
                local farAway = (hrp.Position - goal).Magnitude > 40
                if farAway and lastMovePos and (hrp.Position - lastMovePos).Magnitude < 3 then
                    stuckFor = stuckFor + 0.15
                else
                    stuckFor = 0
                end
                lastMovePos = hrp.Position
                if stuckFor >= 1.0 then
                    stuckFor = 0
                    pcall(function() if currentTween then currentTween:Cancel() end end)
                    currentTween = nil
                    currentFlyCFrame = nil
                    lastFlyTarget = nil
                    lastFlyDist = nil
                    pcall(function()
                        local bv = hrp:FindFirstChild("FlyVelocity")
                        if bv then bv:Destroy() end
                    end)
                    pcall(removeNightVelocity)
                    pcall(function()
                        local hum2 = character:FindFirstChildOfClass("Humanoid")
                        if hum2 then
                            hum2.PlatformStand = false
                            if hum2:GetState() == Enum.HumanoidStateType.Physics then
                                hum2:ChangeState(Enum.HumanoidStateType.Running)
                            end
                        end
                    end)
                    lastTargetPos = nil

                    pcall(function() flyTo(CFrame.new(goal), tweenSpeed()) end)
                end
            else
                stuckFor = 0
                lastMovePos = hrp.Position
            end
        end
        local map = workspace:FindFirstChild("Map")
        local dungeon = map and map:FindFirstChild("Dungeon")
        if dungeon then
            local nearestLevel, nearestDist = nil, math.huge
            for _, lv in pairs(dungeon:GetChildren()) do
                local n = tonumber(lv.Name)
                if n and lv:IsA("Model") then
                    local ok, center, extents = pcall(function()
                        return lv:GetPivot().Position, lv:GetExtentsSize()
                    end)
                    if ok and center then
                        local radius = math.max(extents.X, extents.Z) * 0.5 + 300
                        local dx = hrp.Position.X - center.X
                        local dy = hrp.Position.Y - center.Y
                        local dz = hrp.Position.Z - center.Z
                        local dxz = math.sqrt(dx*dx + dz*dz)
                        local d = math.sqrt(dx*dx + dy*dy + dz*dz)
                        if d < nearestDist and dxz <= radius then
                            nearestDist = d
                            nearestLevel = n
                        end
                    end
                end
            end
            if nearestLevel and State.LockedLevel ~= nearestLevel then

                if pendingLevel == nearestLevel then
                    pendingLevelCount = pendingLevelCount + 1
                else
                    pendingLevel, pendingLevelCount = nearestLevel, 1
                end

                local forwardStep = (nearestLevel == State.LockedLevel + 1)
                if forwardStep or pendingLevelCount >= 3 then
                    State.LockedLevel = nearestLevel
                    State.BringSpawnDirty = true
                    pendingLevel, pendingLevelCount = nil, 0
                    enterRoomTime = tick()

                    lastSeenTargetTime = tick()

                    State.FloorCleared = false
                    State.WideScan = false
                    clearPhaseStart = 0
                    wideScanTarget = nil
                    dungeonTeleporting = false
                    lastTargetPos = nil
                    lastTargetFocus = nil
                    State.BossM1GraceLevel = nil
                    State.BossM1GraceUntil = 0
                    State.BossHoverActive = false
                    State.BossHoverAt     = 0
                    State.BringGatherCenter = nil
                    State.BringHoldPoint    = nil
                    State.BringPilePoint    = nil
                end
            else
                pendingLevel, pendingLevelCount = nil, 0
            end
        end
        if State.AutoFarm and not followingPlayerNow and not State.FindingNextFloor
            and State.LockedLevel and (tick() - enterRoomTime) > 5 then
            local floorModel = dungeon and dungeon:FindFirstChild(tostring(State.LockedLevel))
            if floorModel and (os.clock() - lastVoidRescue) > 2 then
                local ok, floorPos, extents = pcall(function()
                    return floorModel:GetPivot().Position, floorModel:GetExtentsSize()
                end)
                if ok and floorPos then
                    local bottomY = floorPos.Y - ((extents and extents.Y or 0) * 0.5)
                    if hrp.Position.Y < bottomY - 150 then
                        lastVoidRescue = os.clock()
                        local upY = floorPos.Y + getAboveMonsterOffset()
                        local landing
                        if isPointInFloorXZ(floorModel, hrp.Position) then
                            landing = Vector3.new(hrp.Position.X, upY, hrp.Position.Z)
                        else
                            landing = Vector3.new(floorPos.X, upY, floorPos.Z)
                        end
                        State.StatusText = T("掉到樓層下方，飛回場內...", "Below the floor, returning...")
                        pcall(function() flyTo(CFrame.new(landing), CONFIG.BringFlySpeed) end)
                        continue
                    end
                end
            end
        end
        doBuffs()
        callV4()
        if followingPlayerNow then
            State.StatusText = T("跟隨玩家中...", "Following selected player...")
        elseif State.AutoFarm then

            local nowE = os.clock()
            local ef = State.EnemiesDir
            if not ef or ef.Parent ~= workspace or nowE - (State.EnemiesAt or 0) > 0.5 then
                ef = workspace:FindFirstChild("Enemies")
                State.EnemiesDir = ef
                State.EnemiesAt = nowE
            end
            local enemyList = State.EnemyBuf
            if not enemyList then
                enemyList = {}
                State.EnemyBuf = enemyList
            else
                table.clear(enemyList)
            end
            if ef then for _, m0 in ipairs(mobModels(ef)) do enemyList[#enemyList + 1] = m0 end end
            local eb = State.BossDir
            if not eb or eb.Parent ~= workspace or nowE - (State.BossAt or 0) > 0.5 then
                eb = workspace:FindFirstChild("Boss")
                State.BossDir = eb
                State.BossAt = nowE
            end
            if eb then for _, m0 in ipairs(mobModels(eb)) do enemyList[#enemyList + 1] = m0 end end
            State.OneShotBossRoomActive = Config.OneShotEnabled and BossFloors.IsPlayerOnBossFloor() == true
            State.OneShotBossTarget = State.OneShotBossRoomActive and BossFloors.FindAliveBoss(hrp) or nil
            if State.OneShotBossTarget then enemyList[#enemyList + 1] = State.OneShotBossTarget end
            local closest, minDist = nil, math.huge
            local bestProp, bestPropDist = nil, math.huge
            local gatheredTarget, gatheredDist = nil, math.huge
            local unGatheredTarget, unGatheredDist = nil, math.huge

            local scanRange = State.WideScan and WIDE_SCAN_RANGE or 1200
            local currentFloorModel = nil
            do
                local mapObj = workspace:FindFirstChild("Map")
                local dungeonObj = mapObj and mapObj:FindFirstChild("Dungeon")
                if dungeonObj then
                    currentFloorModel = dungeonObj:FindFirstChild(tostring(State.LockedLevel))
                end
            end
            if #enemyList > 0 then

                for _, npc in ipairs(enemyList) do
                    if isIgnoredMob(npc) and not (State.OneShotBossRoomActive and (npc == State.OneShotBossTarget or isBringBossMob(npc) or npc:GetAttribute("RaidBoss") == true)) then continue end
                    local npcHum  = npc:FindFirstChild("Humanoid")

                    local npcRoot = npc:FindFirstChild("HumanoidRootPart")
                    if not npcRoot and npc:IsA("Model") then npcRoot = npc.PrimaryPart end
                    if npcHum and (npcHum.Health > (Config.HealthMobThreshold or 0) or (State.OneShotBossRoomActive and (npc == State.OneShotBossTarget or isBringBossMob(npc) or npc:GetAttribute("RaidBoss") == true)))
                        and npcRoot and npcRoot:IsDescendantOf(workspace)
                        and not npc:GetAttribute("Dead")
                    then
                        if currentFloorModel and not State.WideScan and not (State.OneShotBossRoomActive and (npc == State.OneShotBossTarget or isBringBossMob(npc) or npc:GetAttribute("RaidBoss") == true)) then
                            if not isPointInFloorXZ(currentFloorModel, npcRoot.Position) then
                                continue
                            end
                        end
                        local d = (npcRoot.Position - hrp.Position).Magnitude
                        if d > scanRange and not (State.OneShotBossRoomActive and (npc == State.OneShotBossTarget or isBringBossMob(npc) or npc:GetAttribute("RaidBoss") == true)) then continue end

                        local pyroLow = string.lower(npc.Name or "")
                        local isPyro = string.find(pyroLow, "pyro", 1, true) ~= nil
                            or npc:FindFirstChild("FlameVisionGoggles") ~= nil
                        local pyroHP = npcHum.Health
                        local pyroMax = npcHum.MaxHealth or 0
                        local pyroLowHP = (pyroHP <= 1500)
                            or (pyroMax > 0 and pyroHP <= pyroMax * 0.10)

                        if isPyro and pyroLowHP and not BossFloors.IsBoss(State.LockedLevel) then
                            local now2 = tick()
                            local reach = (CONFIG.PyroWaitDist or 160) + 20
                            if now2 >= pyroState.nextT and d <= reach then
                                pyroState.mob = npc
                                if pyroState.untilT == 0 then
                                    pyroState.untilT = now2 + (CONFIG.PyroWaitTime or 1.0)
                                end
                            end
                        end
                        if isPropModel(npc) then
                            if d < bestPropDist then
                                bestPropDist = d
                                bestProp = npcRoot
                            end
                        else
                            local pileC = State.BringGatherCenter
                            local nearPile = (pileC == nil)
                                or ((npcRoot.Position - pileC).Magnitude <= 150)
                            if Config.BringMonsterEnabled and nearPile
                                and (bringBodyPositions[npc] ~= nil or npc == bringAnchorMob)
                                and d < gatheredDist then
                                gatheredDist = d
                                gatheredTarget = npcRoot
                            end

                            if Config.BringMonsterEnabled and pileC
                                and ((npcRoot.Position - pileC).Magnitude > 150)
                                and d < unGatheredDist then
                                unGatheredDist = d
                                unGatheredTarget = npcRoot
                            end
                            if d < minDist then
                                minDist = d
                                closest = npcRoot
                            end
                        end
                    end
                end
            end

            local target

            local gatheredCount = 0
            for _ in pairs(bringBodyPositions) do gatheredCount = gatheredCount + 1 end
            if gatheredTarget then
                target = gatheredTarget
            elseif unGatheredTarget then
                target = unGatheredTarget
            else
                target = closest
            end
            local targetIsProp = false

            local pyroActive = false
            if pyroState.mob and pyroState.mob.Parent then
                local regap = CONFIG.PyroRegap or 8
                if pyroState.untilT <= 0 then
                    pyroState.mob    = nil
                    pyroState.nextT  = tick() + regap
                elseif tick() >= pyroState.untilT then
                    pyroState.mob    = nil
                    pyroState.untilT = 0
                    pyroState.nextT  = tick() + regap
                    orbitCenter      = nil
                    orbitArrived     = false
                else
                    local pr = pyroState.mob:FindFirstChild("HumanoidRootPart") or pyroState.mob.PrimaryPart
                    if pr then
                        target = pr
                        targetIsProp = false
                        pyroActive = true
                    end
                end
            end
            State.PyroGunActive = (pyroActive and hasDragonstorm and CONFIG.PyroEquipGun ~= false) == true
            if pyroActive and hasDragonstorm and CONFIG.PyroEquipGun ~= false then
                local chG = player and player.Character
                local humG = chG and chG:FindFirstChildOfClass("Humanoid")
                if humG then
                    local curG = humG:FindFirstChildOfClass("Tool")
                    if not (curG ~= nil and curG.Name == "Dragonstorm") then
                        local bpG = player:FindFirstChild("Backpack")
                        local toolG = (bpG and bpG:FindFirstChild("Dragonstorm"))
                            or (chG and chG:FindFirstChild("Dragonstorm"))
                        if toolG then
                            pcall(function() humG:EquipTool(toolG) end)
                        end
                    end
                end
            end
            local onBossFloor = BossFloors.IsPlayerOnBossFloor() == true
            local ignoreProp = onBossFloor and Config.OneShotEnabled
            if bestProp and not ignoreProp and not pyroActive and bestPropDist <= (CONFIG.PropRadius or 700) then
                target = bestProp
                targetIsProp = true
            end
            if State.OneShotBossTarget then
                local bossRoot = State.OneShotBossTarget:FindFirstChild("HumanoidRootPart") or State.OneShotBossTarget.PrimaryPart
                if bossRoot and bossRoot:IsDescendantOf(workspace) then
                    target = bossRoot
                    targetIsProp = false
                end
            end

            local bossMode = onBossFloor
            State.BossHoverActive = bossMode
            State.BossHoverAt = tick()
            State.CurrentTarget = (target and not targetIsProp) and target.Parent or nil
            if target then
                lastSeenTargetTime = tick()
                lastAttackedFloor = State.LockedLevel
            end
            local clearConfirmed = false

            if target == nil and (tick() - lastSeenTargetTime) >= 0.5
                and (tick() - enterRoomTime) >= CONFIG.EnterRoomWaitTime then
                local confirmStart = tick()
                while true do
                    task.wait(0.5)
                    local ef2 = workspace:FindFirstChild("Enemies")
                    local recheck = false
                    if ef2 then

                        for _, npc in ipairs(mobModels(ef2)) do
                            if npc.Name == "Blank Buddy" or isShadow(npc.Name) then continue end
                            if npc.Name == "Player" and npc.Parent == workspace:FindFirstChild("Enemies") then continue end
                            local npcHum2  = npc:FindFirstChild("Humanoid")
                            local npcRoot2 = npc:FindFirstChild("HumanoidRootPart") or (npc:IsA("Model") and npc.PrimaryPart)
                            if npcHum2 and npcHum2.Health > (Config.HealthMobThreshold or 0)
                                and npcRoot2 and npcRoot2:IsDescendantOf(workspace)
                                and not npc:GetAttribute("Dead")
                            then
                                if currentFloorModel and not State.WideScan and not (State.OneShotBossRoomActive and (npc == State.OneShotBossTarget or isBringBossMob(npc) or npc:GetAttribute("RaidBoss") == true)) then
                                    if not isPointInFloorXZ(currentFloorModel, npcRoot2.Position) then
                                        continue
                                    end
                                end
                                recheck = true
                                break
                            end
                        end
                    end
                    if recheck then
                        target = nil
                        clearConfirmed = false
                        break
                    end
                    if tick() - confirmStart > 2 then
                        clearConfirmed = true
                        break
                    end
                end
            end
            State.FindingNextFloor = clearConfirmed
                and (State.LockedLevel <= lastAttackedFloor or lastAttackedFloor == 0)
                and ((tick() - enterRoomTime) >= CONFIG.EnterRoomWaitTime)

            if target then
                enterRoomTime = 0
                clearPhaseStart = 0
                stuckSince = 0
                pcall(function() target.CanCollide = false end)
                ensureFlyVelocity()
                local canFly = true
                if State.WideScan then
                    if wideScanTarget ~= target then
                        wideScanTarget = target
                        wideScanTime = tick()
                    end
                    local waitLeft = WIDE_SCAN_WAIT - (tick() - wideScanTime)
                    if waitLeft > 0 then
                        canFly = false
                        State.StatusText = T("偵測到遠處怪物，等待 ", "Far monster detected, waiting ") .. string.format("%.1f", waitLeft) .. T(" 秒...", "s...")
                    end
                else
                    wideScanTarget = nil
                end

                local rawCasting = false
                if target and target.Parent and not targetIsProp then
                    pcall(function()
                        local bm = target.Parent
                        local isBossMob = (bm:GetAttribute("BossIndicatorType") ~= nil)
                            or State.isBossModel(bm)
                            or BossFloors.IsBoss(State.LockedLevel)
                        if isBossMob then
                            rawCasting = (bm:FindFirstChild("Highlight") ~= nil)
                                and (bm:FindFirstChild("DungeonHighlight") == nil)
                        end
                    end)
                end

                local castCd = CONFIG.BossSkillCooldown or 1.5
                if rawCasting and not State.BossCastSeen and tick() >= (State.BossCastCd or 0) then
                    State.BossCastSeen = true
                    State.BossFleeUntil = tick() + (CONFIG.BossSkillDodge or 0.5)
                    State.BossCastCd = tick() + castCd
                    local nm = target and target.Parent and target.Parent.Name or "?"
                elseif not rawCasting then
                    State.BossCastSeen = false
                end

                local castingSkill = (not BossFloors.IsBoss(State.LockedLevel))
                    and tick() < (State.BossFleeUntil or 0)
                if castingSkill ~= State.BossCasting then
                    State.BossCasting = castingSkill
                    State.BossCastingAt = tick()
                end
                if canFly then
                    local targetPos
                    if castingSkill then

                        local bPos = target.CFrame.Position
                        local away = (hrp and (hrp.Position - bPos)) or Vector3.new(1, 0, 0)
                        away = Vector3.new(away.X, 0, away.Z)
                        if away.Magnitude < 1 then away = Vector3.new(1, 0, 0) end

                        local safeDist = CONFIG.BossSkillSafeDist or 80
                        local curDist = away.Magnitude
                        if curDist < safeDist then
                            local keepY = hrp and hrp.Position.Y or (bPos.Y + (CONFIG.BossHoverHeight or 5))
                            targetPos = Vector3.new(
                                bPos.X + away.Unit.X * safeDist,
                                keepY,
                                bPos.Z + away.Unit.Z * safeDist
                            )
                        else

                            targetPos = hrp and hrp.Position or bPos
                        end
                    elseif pyroActive then

                        local prPos = target.CFrame.Position
                        local need  = tonumber(CONFIG.PyroWaitDist) or 160
                        local keepY = hrp and hrp.Position.Y or (prPos.Y + getAboveMonsterOffset())
                        local dirX, dirZ = nil, nil
                        local fmP = currentFloorModel
                        if fmP then
                            local okB, bcP, bsP = pcall(function() return fmP:GetBoundingBox() end)
                            if okB and bcP and bsP then
                                local cxP, czP = bcP.Position.X, bcP.Position.Z
                                local mgP = tonumber(CONFIG.RoomMargin) or 40
                                local hxP = math.max(bsP.X * 0.5 - mgP, 10)
                                local hzP = math.max(bsP.Z * 0.5 - mgP, 10)
                                local bestD, bestX, bestZ = -1, nil, nil
                                for _, c in ipairs({
                                    {cxP - hxP, czP - hzP}, {cxP + hxP, czP - hzP},
                                    {cxP - hxP, czP + hzP}, {cxP + hxP, czP + hzP},
                                }) do
                                    local dxC, dzC = c[1] - prPos.X, c[2] - prPos.Z
                                    local dC = dxC * dxC + dzC * dzC
                                    if dC > bestD then bestD, bestX, bestZ = dC, c[1], c[2] end
                                end
                                if bestX then
                                    local dxC, dzC = bestX - prPos.X, bestZ - prPos.Z
                                    local mC = math.sqrt(dxC * dxC + dzC * dzC)
                                    if mC > 0.5 then
                                        dirX, dirZ = dxC / mC, dzC / mC
                                    end
                                end
                            end
                        end
                        if not dirX then
                            local away = hrp and (hrp.Position - prPos) or Vector3.new(1, 0, 0)
                            away = Vector3.new(away.X, 0, away.Z)
                            if away.Magnitude < 1 then away = Vector3.new(1, 0, 0) end
                            dirX, dirZ = away.Unit.X, away.Unit.Z
                        end
                        targetPos = Vector3.new(
                            prPos.X + dirX * need,
                            keepY,
                            prPos.Z + dirZ * need
                        )
                    elseif bossMode then
                        local bossModel = target.Parent
                        local bossHead = bossModel and (bossModel:FindFirstChild("Head") or target)
                        local bossBase = bossHead and bossHead.Position or target.CFrame.Position
                        targetPos = bossBase
                            + Vector3.new(0, (CONFIG.BossHoverHeight or 5) + State.flyYBob(), 0)
                        if Config.OneShotEnabled and Config.OneShotMode == "instant" and bossModel
                            and State.LockedLevel ~= 15
                            and BossFloors.IsPlayerOnBossFloor()
                            and State.isBossModel(bossModel) then
                            local nowK = tick()
                            if nowK - (State.BossKillAt or 0) >= 0.2 then
                                State.BossKillAt = nowK
                                local bossHum = bossModel:FindFirstChildOfClass("Humanoid")
                                local meHrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
                                if meHrp then
                                    pcall(function()
                                        meHrp.CFrame = CFrame.new(targetPos)
                                    end)
                                end
                                if bossHum and bossHum.Health > 0 then
                                    pcall(function()
                                        bossHum.Health = 0
                                    end)
                                    State.BossKillInfo = "hp=" .. tostring(math.floor(bossHum.Health))
                                        .. "/" .. tostring(math.floor(bossHum.MaxHealth))
                                end
                            end
                        end
                    else
                        local rawFocus = bringFocusPoint(target)
                        if orbitCenter then
                            if (rawFocus - orbitCenter).Magnitude > 30 then
                                orbitCenter = rawFocus
                                orbitArrived = false
                            else
                                orbitCenter = orbitCenter:Lerp(rawFocus, 0.35)
                            end
                        else
                            orbitCenter = rawFocus
                            orbitArrived = false
                        end

                        local off = orbitOffset()
                        targetPos = Vector3.new(
                            orbitCenter.X + off.X,
                            rawFocus.Y + off.Y,
                            orbitCenter.Z + off.Z
                        )
                        if hrp and orbitCenter then
                            local dx = hrp.Position.X - orbitCenter.X
                            local dz = hrp.Position.Z - orbitCenter.Z
                            orbitArrived = (dx*dx + dz*dz) <= (ORBIT_RADIUS + 3) * (ORBIT_RADIUS + 3)
                        end
                    end
                    if onBossFloor and Config.OneShotEnabled and not targetIsProp
                        and BOSS_M1_GRACE_LEVELS[State.LockedLevel]
                        and State.BossM1GraceLevel ~= State.LockedLevel
                        and (hrp.Position - targetPos).Magnitude <= BOSS_M1_GRACE_ARRIVE then
                        State.BossM1GraceLevel = State.LockedLevel
                        State.BossM1GraceUntil = tick() + BOSS_M1_GRACE
                    end
                    local flyFocus = bossMode and target.CFrame.Position
                        or (orbitCenter or bringFocusPoint(target))

                    local flySpeed = castingSkill and (CONFIG.BossDodgeSpeed or 900)
                        or pyroActive and (CONFIG.PyroDodgeSpeed or 600)
                        or tweenSpeed()

                    do
                        local mapR = workspace:FindFirstChild("Map")
                        local dunR = mapR and mapR:FindFirstChild("Dungeon")
                        local lvR = State.LockedLevel
                        local flR = dunR and lvR and dunR:FindFirstChild(tostring(lvR))
                        if flR then
                            local bcR, bsR = nil, nil
                            pcall(function()
                                bcR = flR:GetAttribute("BoundingCF")
                                bsR = flR:GetAttribute("BoundingSize")
                            end)
                            if bcR and bsR and bsR.X > 0 and bsR.Z > 0 then
                                local mgR = CONFIG.RoomMargin or 40
                                local cxR, czR = bcR.Position.X, bcR.Position.Z
                                local hxR = math.max(bsR.X * 0.5 - mgR, 10)
                                local hzR = math.max(bsR.Z * 0.5 - mgR, 10)
                                targetPos = Vector3.new(
                                    math.clamp(targetPos.X, cxR - hxR, cxR + hxR),
                                    targetPos.Y,
                                    math.clamp(targetPos.Z, czR - hzR, czR + hzR)
                                )
                            end
                        end
                    end
                    local snapDist = tonumber(CONFIG.FlySnapDist) or 45
                    local bossModelForTeleport = target:FindFirstAncestorOfClass("Model") or target.Parent
                    local isBossTarget = not targetIsProp and bossModelForTeleport ~= nil
                        and State.isBossModel(bossModelForTeleport)
                    local npcModelForTeleport = not targetIsProp and (State.CurrentTarget or target:FindFirstAncestorOfClass("Model") or target.Parent) or nil
                    local isNpcTarget = not targetIsProp
                        and npcModelForTeleport ~= nil
                        and npcModelForTeleport:IsA("Model")
                        and npcModelForTeleport:FindFirstChildOfClass("Humanoid") ~= nil
                        and not isPropModel(npcModelForTeleport)
                        and not isBossTarget
                    local hasNearbyClearableProp = bestProp ~= nil
                        and bestPropDist <= (CONFIG.PropRadius or 700)
                    local bossTeleportBlocked = false
                    pcall(function()
                        bossTeleportBlocked = game:GetService("CollectionService"):HasTag(player, "Teleporting")
                            or (humanoid and humanoid.PlatformStand == true)
                    end)
                    local npcNearDistance = isNpcTarget and Vector2.new(hrp.Position.X - (npcModelForTeleport:FindFirstChild("HumanoidRootPart") or npcModelForTeleport.PrimaryPart or target).Position.X, hrp.Position.Z - (npcModelForTeleport:FindFirstChild("HumanoidRootPart") or npcModelForTeleport.PrimaryPart or target).Position.Z).Magnitude or math.huge
                    local shouldSnapToNearbyNpc = isNpcTarget
                        and not dungeonTeleporting
                        and npcNearDistance <= 5
                    if shouldSnapToNearbyNpc then
                        targetPos = (npcModelForTeleport:FindFirstChild("HumanoidRootPart") or npcModelForTeleport.PrimaryPart or target).Position + Vector3.new(0, getAboveMonsterOffset(), 0)
                    end
                    local moveCF = faceCFrame(targetPos, flyFocus)
                    local shouldInstantBossTeleport = CONFIG.InstantBossTeleport ~= false
                        and isBossTarget
                        and not hasNearbyClearableProp
                        and not pyroActive
                        and not castingSkill
                        and not dungeonTeleporting
                        and not bossTeleportBlocked
                        and (hrp.Position - targetPos).Magnitude > (tonumber(CONFIG.BossTeleportSnapDist) or 12)
                    if shouldInstantBossTeleport then
                        if currentTween then pcall(function() currentTween:Cancel() end); currentTween = nil end
                        pcall(function()
                            hrp.CFrame = moveCF
                            hrp.AssemblyLinearVelocity = Vector3.zero
                            hrp.AssemblyAngularVelocity = Vector3.zero
                            local flyBv = hrp:FindFirstChild("FlyVelocity")
                            if flyBv then flyBv.Velocity = Vector3.zero end
                        end)
                        lastFlyTarget = nil
                        lastFlyDist = nil
                    elseif shouldSnapToNearbyNpc then
                        if currentTween then pcall(function() currentTween:Cancel() end); currentTween = nil end
                        pcall(function()
                            hrp.CFrame = moveCF
                            hrp.AssemblyLinearVelocity = Vector3.zero
                            hrp.AssemblyAngularVelocity = Vector3.zero
                            local flyBv = hrp:FindFirstChild("FlyVelocity")
                            if flyBv then flyBv.Velocity = Vector3.zero end
                        end)
                        lastFlyTarget = nil
                        lastFlyDist = nil
                    elseif not castingSkill and not pyroActive and not bossMode
                        and ((isNpcTarget and npcNearDistance <= 5)
                            or (not isNpcTarget and not isBossTarget and (hrp.Position - targetPos).Magnitude <= snapDist)) then
                        if currentTween then pcall(function() currentTween:Cancel() end); currentTween = nil end
                        pcall(function()
                            hrp.CFrame = moveCF
                            hrp.AssemblyLinearVelocity  = Vector3.zero
                            hrp.AssemblyAngularVelocity = Vector3.zero
                        end)
                        lastFlyTarget = nil
                        lastFlyDist   = nil
                    else
                        flyTo(moveCF, flySpeed, bossMode)
                    end
                    lastTargetPos   = targetPos
                    lastTargetFocus = flyFocus
                    local prefix = targetIsProp and T("清障 ", "Clear prop ") or T("飛往目標: ", "Flying to: ")
                    State.StatusText = prefix .. (target.Parent and target.Parent.Name or "?")
                end
            elseif BossZero:Transitioning() then
                State.FindingNextFloor = false
                clearPhaseStart = 0
                ensureFlyVelocity()
                if lastTargetPos then
                    pcall(function()
                        flyTo(faceCFrame(lastTargetPos, lastTargetFocus), tweenSpeed(), bossMode)
                    end)
                end
                State.StatusText = T("等待 Boss 下一段血條...", "Waiting for the next boss bar...")
            else

                if dungeonTeleporting and (tick() - lastDungeonTeleport) > 3 then
                    dungeonTeleporting = false
                end
                if clearPhaseStart == 0 then clearPhaseStart = tick() end

                if stuckSince == 0 then stuckSince = tick() end
                if not State.WideScan and (tick() - stuckSince) >= WIDE_SCAN_TRIGGER then
                    State.WideScan = true
                end
                local STUCK_BYPASS_TIME = 25
                if State.WideScan and (tick() - stuckSince) >= STUCK_BYPASS_TIME then
                    local function getFloorInfo()
                        local guid = pcall and (function()
                            local ok, v = pcall(function() return player:GetAttribute("ExplorerGUID") end)
                            return ok and v or nil
                        end)() or nil
                        if not guid then return nil, nil end
                        local dro = ReplicatedStorage:FindFirstChild("DungeonReplicationObjects")
                        if not dro then return nil, nil end
                        local info = dro:FindFirstChild(guid, true)
                        if not info then return nil, nil end

                        local highFloor = nil
                        pcall(function() highFloor = info:GetAttribute("CurrentExploredLevel") end)
                        local currentFloor = nil
                        pcall(function()
                            local ex = info:FindFirstChild("Explorers")
                            local me = ex and ex:FindFirstChild(guid)
                            if me then currentFloor = me:GetAttribute("FloorId") end
                        end)
                        return currentFloor, highFloor
                    end
                    local curFloor, highFloor = getFloorInfo()
                    local canBypass = (curFloor and highFloor and highFloor > curFloor) or
                                      (not curFloor)
                    if canBypass and not dungeonTeleporting then
                        State.StatusText = T("卡關偵測：強制走出口...", "Stuck bypass: forcing exit...")
                        local targetExit = ExitPortal.find(hrp, tonumber(State.LockedLevel), 5000)
                        if targetExit and tick() - lastDungeonTeleport >= 2 then
                            dungeonTeleporting = true
                            lastDungeonTeleport = tick()
                            ExitPortal.touch(targetExit, hrp)
                            safeDelay(1.2, function() dungeonTeleporting = false end)
                        end
                    end
                end
                do
                    local nowS = os.clock()
                    if nowS - (State.StuckChkAt or 0) >= 1 then
                        State.StuckChkAt = nowS
                        local sessS = nil
                        pcall(function()
                            local droS = ReplicatedStorage:FindFirstChild("DungeonReplicationObjects")
                            if droS then
                                for _, cS in ipairs(droS:GetChildren()) do
                                    if cS:FindFirstChild("Floors") then sessS = cS break end
                                end
                            end
                        end)
                        if sessS then
                            local totalS = sessS:GetAttribute("TotalEnemies")
                            local deadS = sessS:GetAttribute("DeadEnemies")
                            local enS = workspace:FindFirstChild("Enemies")
                            local aliveS = enS and #enS:GetChildren() or 0
                            if totalS and deadS and aliveS == 0 and deadS < totalS
                                and State.LockedLevel and (tick() - enterRoomTime) > 8 then
                                State.StuckSince = State.StuckSince or nowS
                                local spent = nowS - State.StuckSince
                                State.StatusText = T("卡關偵測：", "Stuck: ")
                                    .. tostring(deadS) .. "/" .. tostring(totalS)
                                    .. T(" 隻，等待 ", ", waiting ") .. string.format("%.0f", spent) .. "s"
                                if spent >= (tonumber(CONFIG.StuckRestartSec) or 12) then
                                    State.StuckSince = nil
                                    State.StatusText = T("卡關無法恢復，重新開始...", "Unrecoverable, restarting...")
                                    pcall(function() AutoHub.endRun() end)
                                    task.wait(2)
                                end
                            else
                                State.StuckSince = nil
                            end
                        end
                    end
                end
                local timeSinceEnter = tick() - enterRoomTime
                if timeSinceEnter < CONFIG.EnterRoomWaitTime then
                    local timeLeft = string.format("%.1f", CONFIG.EnterRoomWaitTime - timeSinceEnter)
                    State.StatusText = T("已進入第 ", "Entered floor ") .. tostring(State.LockedLevel) .. T(" 關，等待生怪 (", ", waiting for mobs (") .. timeLeft .. "s)..."
                    ensureFlyVelocity()
                else
                    if not dungeonTeleporting then

                        local targetExit = ExitPortal.find(
                            hrp,
                            tonumber(State.LockedLevel),
                            (State.LockedLevel == 15) and 2500 or 1200
                        )
                        if targetExit and tick() - lastDungeonTeleport >= 2 then
                            if Config.AutoReturnToHub and State.LockedLevel == (CONFIG.FinalDungeonLevel or 20) then
                                lastDungeonTeleport = tick()
                                AutoHub.endRun()
                                State.StatusText = T("最後一關打完，返回大廳...", "Final floor cleared, returning to hub...")
                            else
                                dungeonTeleporting = true
                                lastDungeonTeleport = tick()
                                local exitLevel = State.LockedLevel

                                ensureFlyVelocity()
                                ExitPortal.touch(targetExit, hrp)
                                State.StatusText = T("遠端開門 → 下一關...", "Opening exit remotely...")
                                task.spawn((function()
                                    local deadline = os.clock() + 15
                                    while scriptRunning and dungeonTeleporting
                                        and State.LockedLevel == exitLevel and os.clock() < deadline do
                                        if not targetExit.Parent then break end

                                        ExitPortal.touch(targetExit, hrp)
                                        task.wait(0.6)
                                    end
                                    if State.LockedLevel == exitLevel then
                                        dungeonTeleporting = false
                                    end
                                end))
                            end
                        else

                            ensureFlyVelocity()
                            if autoStartFlying then
                                State.StatusText = T("飛往開始點...", "Flying to start pad...")
                            else
                                State.StatusText = State.LockedLevel == 15 and T("第15關Boss打完，擴大搜尋出口中...", "Floor 15 boss cleared, expanding exit search...") or T("尋找出口中...", "Searching for exit...")
                            end
                        end
                    end
                end
            end
        else
            State.FindingNextFloor = false
            State.WideScan = false

            State.FloorCleared = false
            clearPhaseStart = 0
            wideScanTarget = nil
            if followingPlayerNow then
                State.StatusText = T("跟隨玩家中...", "Following selected player...")
            elseif autoStartFlying then
                State.StatusText = T("飛往開始點...", "Flying to start pad...")
            else
                pcall(function()
                    local flyBv = hrp:FindFirstChild("FlyVelocity")
                    if flyBv then flyBv:Destroy() end
                end)
                stopFly()
                State.StatusText = State.AutoFarm and T("攻擊待命", "Attack Ready") or T("待機中", "Idle")
            end
        end
        do

            local m0 = workspace:FindFirstChild("Map")
            local inDungeonNow = (m0 and m0:FindFirstChild("Dungeon")) ~= nil
            statusLabel:SetTitle(
                followingPlayerNow
                    and (T("跟隨玩家 | 狀態：", "Following | Status: ") .. tostring(State.StatusText))
                    or ((not inDungeonNow)
                        and (T("大廳 | 狀態：", "Hub | Status: ") .. tostring(State.StatusText)))
                    or (T("關卡：第 ", "Floor: ") .. tostring(State.LockedLevel) .. T(" 關 | 狀態：", " | Status: ") .. tostring(State.StatusText))
            )
        end
    end
end)
if _G.AutoCard_Enabled then startCardAuto() end
if Config.AutoBuyTrinkets or Config.AutoFuseCleanTrinkets then
    TrinketAutomation.StartWorker()
end
task.spawn((function()
    local lastChar = nil
    while scriptRunning do
        task.wait(0.25)
        local want = (CONFIG.NoClip ~= false) and (State.AutoFarm or Config.AutoStartDungeon)
        if want then
            if not steppedCanCollideConn then startSteppedCanCollide() end
            local ch = player.Character
            if ch and ch ~= lastChar then
                lastChar = ch
                steppedCharCache = nil
                steppedCacheTime = 0
            end
        elseif steppedCanCollideConn then
            stopSteppedCanCollide()
        end
    end
end))
task.spawn(mainLoop)
