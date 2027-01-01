-- Sleepscript

print("[Sleep] старт")

local function showFatal(msg)
    pcall(function() warn("[Sleep] " .. tostring(msg)) end)
    pcall(function()
        local plr = game:GetService("Players").LocalPlayer
        local parent = (gethui and gethui()) or (plr and plr:FindFirstChild("PlayerGui")) or game:GetService("CoreGui")
        local old = parent:FindFirstChild("SleepFatal")
        if old then old:Destroy() end
        local g = Instance.new("ScreenGui")
        g.Name = "SleepFatal"
        g.ResetOnSpawn = false
        g.DisplayOrder = 1000000
        local f = Instance.new("Frame")
        f.Size = UDim2.new(0, 540, 0, 200)
        f.Position = UDim2.fromOffset(20, 20)
        f.BackgroundColor3 = Color3.fromRGB(20, 12, 14)
        f.BorderSizePixel = 0
        f.Parent = g
        Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
        local t = Instance.new("TextLabel")
        t.Size = UDim2.new(1, -16, 1, -16)
        t.Position = UDim2.fromOffset(8, 8)
        t.BackgroundTransparency = 1
        t.Font = Enum.Font.Code
        t.TextSize = 11
        t.TextWrapped = true
        t.TextXAlignment = Enum.TextXAlignment.Left
        t.TextYAlignment = Enum.TextYAlignment.Top
        t.TextColor3 = Color3.fromRGB(255, 140, 140)
        t.Text = "SLEEPSCRIPT ERROR\n\n" .. tostring(msg)
        t.Parent = f
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(70, 20)
        b.Position = UDim2.new(1, -78, 1, -26)
        b.BackgroundColor3 = Color3.fromRGB(60, 30, 34)
        b.TextColor3 = Color3.fromRGB(255, 200, 200)
        b.Font = Enum.Font.GothamBold
        b.TextSize = 10
        b.Text = "закрыть"
        b.Parent = f
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        b.MouseButton1Click:Connect(function() g:Destroy() end)
        g.Parent = parent
    end)
end

local okTop, errTop = xpcall(function()

local genvFn = (type(getgenv) == "function" and getgenv) or function() return _G end
local ENV = genvFn()
if type(ENV) ~= "table" then ENV = _G end
local ref = (type(cloneref) == "function" and cloneref) or function(s) return s end

if ENV.Sleepscript then pcall(function() ENV.Sleepscript:Destroy() end) end
if ENV.SleepConns then
    for _, c in ipairs(ENV.SleepConns) do pcall(function() c:Disconnect() end) end
end
ENV.SleepConns = {}

local Players  = ref(game:GetService("Players"))
local UIS      = ref(game:GetService("UserInputService"))
local TweenS   = ref(game:GetService("TweenService"))
local Lighting = ref(game:GetService("Lighting"))
local RunS     = ref(game:GetService("RunService"))
local CAS      = ref(game:GetService("ContextActionService"))
local Stats    = ref(game:GetService("Stats"))
local WS       = ref(workspace)
local LP       = Players.LocalPlayer
local waitedLP = 0
while not LP and waitedLP < 20 do
    task.wait(0.1)
    waitedLP = waitedLP + 0.1
    LP = Players.LocalPlayer
end
if not LP then error("LocalPlayer не найден за 20 сек") end

-- ============================== палитра ==============================

local ACCENT  = Color3.fromRGB(151, 105, 255)
local ACCENT2 = Color3.fromRGB(96, 220, 255)
local PINK    = Color3.fromRGB(232, 128, 190)
local BG      = Color3.fromRGB(15, 14, 23)
local ROW     = Color3.fromRGB(32, 29, 42)
local OFF     = Color3.fromRGB(65, 62, 78)
local STROKE  = Color3.fromRGB(58, 52, 74)
local TEXT    = Color3.fromRGB(245, 242, 255)
local SUB     = Color3.fromRGB(150, 145, 170)
local OKC     = Color3.fromRGB(120, 220, 160)
local WARN    = Color3.fromRGB(240, 200, 90)
local BAD     = Color3.fromRGB(235, 95, 95)

local CONFIG = { korbloxRight = false, headless = false, force = false, infJump = false, jumpLimit = -1, noclip = false }

local S = {
    accCurrent = 0, accOffsetY = 0, accAttr = "SleepHatPart", accLast = "не запускалось",
    accTemplate = nil, accState = "idle", accMountAt = 0, accFailAt = 0, accCache = {},
    accAlpha = 0, accGen = 0, accNode = nil, accHead = nil, accHandle = nil, accAtt = nil,
    accOffsetCF = nil, accInfo = nil, accList = {}, accMode = nil, accWeld = nil, nativeFails = 0,
    accTick = 0, accHeadAt = 0,
    weldMode = false,
    hidingNow = false, origT = "SleepOrigT", partsFolder = nil,

    tailAttr = "SleepTail",
    noclipSaved = {}, noclipLock = false, touchAttr = "SleepOrigTouch",

    speedOn = false, speedVal = 32, speedMode = "both", speedSaved = nil, speedWrite = false,

    jumpBoost = false, jumpMul = 2, jumpWrite = false,
    jumpBaseHum = nil, jumpBasePower = nil, jumpBaseHeight = nil,

    slideOn = false, slideVy = 0, slideReach = 2.6, slidePress = 18,

    dashOn = false, dashKey = Enum.KeyCode.Q, dashDist = 14, dashCool = 0.6, dashCd = 0,
    dashActive = false, dashT = 0, dashDur = 0.16, dashSpeed = 0, dashLeft = 0, dashDir = nil,
    dashCapturing = false, dashKeyBtn = nil,

    skyMode = "off", skyStars = 0, skyFog = 600, skyClock = 1, skyTint = Color3.fromRGB(0, 0, 0),
    skyAmbient = Color3.fromRGB(0, 0, 0), skyOutdoor = Color3.fromRGB(0, 0, 0), skyBrightness = 1,
    skySaved = nil, ourSky = nil,

    boost = false, shadowsOff = false, fxOff = false, partsOff = false, texOff = false,
    cap = 240, capOn = false, graphics = "high",
    orig = {}, killedFx = {}, killedParts = {}, killedShadow = {}, killedTex = {},
    matSaved = setmetatable({}, { __mode = "k" }),

    gradeFx = nil, bright = 0, contrast = 0, gamma = 1,

    landMode = "off", landCount = 14,
    circleMode = "off", circleSize = 1,

    trailOn = false, trailMode = "neon", trailWidth = 1, trailLife = 0.45,
    trail = nil, trailAtt = {}, trailRainbow = 0,

    headMode = "off", headSize = 1,

    vigOn = false, vigPower = 0.55, vigColor = Color3.fromRGB(0, 0, 0), vigFrame = nil, vigParts = {},

    camSmooth = 0.4, camSmoothOn = true, camS = nil, camBound = false,

    dogOn = false, idleT = 0,

    hudOn = false, hudFrame = nil, hudFps = nil, hudPing = nil, hudPos = nil,

    fxLayer = nil, petals = nil,

    gui = nil, shell = nil, shellScale = nil, open = false, openDeb = 0, mouseSaved = nil,
    pages = {}, tabBtns = {}, activeTab = nil,
    categoryLabel = nil, statusLabel = nil, statusToken = 0, toggleBtn = nil,

    setHeadless = nil, setKorR = nil, setForce = nil, setBoost = nil, setInf = nil,
    setNoClip = nil, setHudRow = nil, setThird = nil, setSpeed = nil, setDash = nil,
    setJumpBoost = nil, visJumpMul = nil, setSlide = nil, visSlide = nil,
    rowShadow = nil, rowFx = nil, rowParts = nil, rowTex = nil,

    visOffset = nil, visAlpha = nil, visSpeed = nil, visDashDist = nil, visDashCool = nil,
    visJump = nil, visFov = nil, visCap = nil, paintMode = nil,
    visLandN = nil, visTrailW = nil, visTrailL = nil, visHeadSize = nil, visVig = nil, visSmooth = nil,

    cfg = nil,

    scanCache = {}, scanAt = 0, tmpList = {}, tmpSeen = {},

    lastJump = 0, airJumps = 0,

    fovTarget = 70, fovWriting = false,

    thirdPerson = false, camMode = nil, camMin = nil, camMax = nil,

    enfAcc = 0, bound = false,

    watched = {}, lastChar = nil,
}
S.hooked = setmetatable({}, { __mode = "k" })
S.watched = setmetatable({}, { __mode = "k" })
S.charMode = setmetatable({}, { __mode = "k" })
S.cmTries = setmetatable({}, { __mode = "k" })
S.savedCharMesh = setmetatable({}, { __mode = "k" })

local ACCS = {
    { id = 132809431,       name = "Doomsekkar" },
    { id = 74891470,        name = "Frozen Horns" },
    { id = 215718515,       name = "Fiery Horns" },
    { id = 1744060292,      name = "Poisoned Horns" },
    { id = 10159600649,     name = "8-bit Pixel Crown" },
    { id = 439945661,       name = "Silver King" },
    { id = 1223107595,      name = "Santa Tentacles" },
    { id = 102887469225690, name = "Blue Inferno Skull" },
}

local HAZ = {
    "kill", "damage", "dmg", "hurt", "lava", "spike", "saw", "trap", "hazard",
    "death", "die", "void", "poison", "acid", "burn", "crush", "squash",
    "checkpoint", "check_point", "respawn", "reset", "teleport", "killbrick",
}

local TABS = {
    { id = "look", label = "Внешка" },
    { id = "move", label = "Движение" },
    { id = "cam",  label = "Камера" },
    { id = "sky",  label = "Небо" },
    { id = "vis",  label = "Визуалы" },
    { id = "fps",  label = "FPS" },
    { id = "misc", label = "Прочее" },
}

if setthreadidentity then pcall(setthreadidentity, 7) end

local function track(c) table.insert(ENV.SleepConns, c) return c end

local function stealthGui(g)
    local h = nil
    if gethui then pcall(function() h = gethui() end) end
    local prot = protectgui or protect_gui or (syn and syn.protect_gui)
    if prot then pcall(prot, g) end
    if h then if pcall(function() g.Parent = h end) then return true end end
    return pcall(function() g.Parent = game:GetService("CoreGui") end)
end

-- ============================== сохранение настроек ==============================

local CFG_DIR = "Sleepscript"
local CFG_FILE = CFG_DIR .. "/config.json"

local function canFs()
    return type(writefile) == "function" and type(readfile) == "function"
end

local function saveNow()
    if not canFs() then return false end
    local c = {
        headless = CONFIG.headless,
        korblox = CONFIG.korbloxRight,
        force = CONFIG.force,
        infJump = CONFIG.infJump,
        jumpLimit = CONFIG.jumpLimit,
        noclip = CONFIG.noclip,
        acc = S.accCurrent,
        accOffset = S.accOffsetY,
        accAlpha = S.accAlpha,
        speedOn = S.speedOn,
        speedVal = S.speedVal,
        speedMode = S.speedMode,
        jumpBoost = S.jumpBoost,
        jumpMul = S.jumpMul,
        slideOn = S.slideOn,
        slideVy = S.slideVy,
        dashOn = S.dashOn,
        dashKey = S.dashKey.Name,
        dashDist = S.dashDist,
        dashCool = S.dashCool,
        sky = S.skyMode,
        boost = S.boost,
        shadowsOff = S.shadowsOff,
        fxOff = S.fxOff,
        partsOff = S.partsOff,
        texOff = S.texOff,
        cap = S.cap,
        fov = S.fovTarget,
        third = S.thirdPerson,
        hudOn = S.hudOn,
        hudX = S.hudPos and S.hudPos.X or nil,
        hudY = S.hudPos and S.hudPos.Y or nil,
        landMode = S.landMode,
        landCount = S.landCount,
        circleMode = S.circleMode,
        trailOn = S.trailOn,
        trailMode = S.trailMode,
        trailWidth = S.trailWidth,
        trailLife = S.trailLife,
        headMode = S.headMode,
        headSize = S.headSize,
        vigOn = S.vigOn,
        vigPower = S.vigPower,
        vigColor = { S.vigColor.R, S.vigColor.G, S.vigColor.B },
        camSmooth = S.camSmooth,
        camSmoothOn = S.camSmoothOn,
        dogOn = S.dogOn,
    }
    local ok, data = pcall(function() return game:GetService("HttpService"):JSONEncode(c) end)
    if not ok or not data then return false end
    return pcall(function()
        if isfolder and makefolder and not isfolder(CFG_DIR) then makefolder(CFG_DIR) end
        writefile(CFG_FILE, data)
    end)
end

local saveQueued = false
local function queueSave()
    if saveQueued then return end
    saveQueued = true
    task.delay(0.5, function()
        saveQueued = false
        pcall(saveNow)
    end)
end

local function withSave(fn)
    return function(...)
        pcall(queueSave)
        return fn(...)
    end
end

local function loadCfg()
    if not canFs() then return end
    local ok, raw = pcall(readfile, CFG_FILE)
    if not ok or type(raw) ~= "string" or raw == "" then return end
    local ok2, t = pcall(function() return game:GetService("HttpService"):JSONDecode(raw) end)
    if ok2 and type(t) == "table" then S.cfg = t end
end

loadCfg()

-- ============================== поиск целей ==============================

local function addModel(list, seen, m)
    if not m or seen[m] then return end
    if not m:IsA("Model") then return end
    if not m:FindFirstChildOfClass("Humanoid") then return end
    if not m:FindFirstChild("Head") then return end
    seen[m] = true
    table.insert(list, m)
end

local function scanName(list, seen, name)
    if not name or name == "" then return end
    for _, m in ipairs(WS:GetChildren()) do
        if m.Name == name then
            addModel(list, seen, m)
        elseif m:IsA("Folder") or m:IsA("Model") then
            for _, c in ipairs(m:GetChildren()) do
                if c.Name == name then addModel(list, seen, c) end
            end
        end
    end
end

local function refreshScan()
    S.scanAt = os.clock()
    local list, seen = {}, {}
    scanName(list, seen, LP.Name)
    if LP.DisplayName ~= LP.Name then scanName(list, seen, LP.DisplayName) end
    S.scanCache = list
end

local function targets()
    if os.clock() - S.scanAt > 0.6 then refreshScan() end
    table.clear(S.tmpList)
    table.clear(S.tmpSeen)
    addModel(S.tmpList, S.tmpSeen, LP.Character)
    local cam = WS.CurrentCamera
    if cam then
        local subj = cam.CameraSubject
        if subj then addModel(S.tmpList, S.tmpSeen, subj.Parent) end
    end
    local n = #S.scanCache
    for i = 1, n do addModel(S.tmpList, S.tmpSeen, S.scanCache[i]) end
    return S.tmpList
end

-- ============================== откат свойств ==============================

local function hookPart(p)
    if S.hooked[p] then return end
    S.hooked[p] = true
    track(p:GetPropertyChangedSignal("Transparency"):Connect(function()
        if S.hidingNow then return end
        if CONFIG.headless and p.Transparency ~= 1 then
            S.hidingNow = true
            pcall(function() p.Transparency = 1 end)
            S.hidingNow = false
        end
    end))
end

local function setHidden(inst, on)
    if not inst then return end
    if on then
        if inst:GetAttribute(S.origT) == nil then
            pcall(function() inst:SetAttribute(S.origT, inst.Transparency) end)
        end
        if inst.Transparency ~= 1 then
            S.hidingNow = true
            pcall(function() inst.Transparency = 1 end)
            S.hidingNow = false
        end
    else
        local o = inst:GetAttribute(S.origT)
        if o == nil then o = 0 end
        S.hidingNow = true
        pcall(function() inst.Transparency = o end)
        S.hidingNow = false
        pcall(function() inst:SetAttribute(S.origT, nil) end)
    end
end

-- ============================== голова ==============================

local function headParts(char)
    local head = char:FindFirstChild("Head")
    if not head then return {} end
    if head:IsA("BasePart") then return { head } end
    local out = {}
    for _, d in ipairs(head:GetDescendants()) do
        if d:IsA("BasePart") then table.insert(out, d) end
    end
    return out
end

local function headAccessories(char, parts)
    local set = {}
    for _, p in ipairs(parts) do set[p] = true end
    local out = {}
    for _, d in ipairs(char:GetChildren()) do
        if d:IsA("Accessory") or d:IsA("Hat") then
            local w = d:FindFirstChildWhichIsA("Weld", true)
            if w and (set[w.Part0] or set[w.Part1]) then table.insert(out, d) end
        end
    end
    return out
end

local function applyHeadless(char, on)
    if not char then return end
    local parts = headParts(char)
    if #parts == 0 then return end
    for _, p in ipairs(parts) do
        hookPart(p)
        setHidden(p, on)
        for _, d in ipairs(p:GetDescendants()) do
            if d:IsA("Decal") then setHidden(d, on) end
        end
    end
    for _, acc in ipairs(headAccessories(char, parts)) do
        if not acc:GetAttribute("SleepHat") then
            for _, d in ipairs(acc:GetDescendants()) do
                if d:IsA("BasePart") or d:IsA("Decal") then
                    if d:IsA("BasePart") then hookPart(d) end
                    setHidden(d, on)
                end
            end
        end
    end
end

-- ============================== папка частей ==============================

local function getFolder()
    if S.partsFolder and S.partsFolder.Parent then return S.partsFolder end
    local f = WS:FindFirstChild("SleepParts")
    if not f or not f:IsA("Folder") then
        if f then f = nil end
        f = Instance.new("Folder")
        f.Name = "SleepParts"
        f.Archivable = true
        f.Parent = WS
    end
    S.partsFolder = f
    return f
end

local function myChar()
    local c = LP.Character
    if c and c:FindFirstChild("Head") then return c end
    if os.clock() - S.scanAt > 0.6 then refreshScan() end
    for _, m in ipairs(S.scanCache) do
        if m.Parent and m:FindFirstChild("Head") then return m end
    end
    local cam = WS.CurrentCamera
    local subj = cam and cam.CameraSubject
    if subj and subj.Parent and subj.Parent:FindFirstChild("Head") then return subj.Parent end
    return nil
end

local function headPartOf(char)
    if not char then return nil end
    local hum = char:FindFirstChildOfClass("Humanoid")

    local direct = char:FindFirstChild("Head") or char:FindFirstChild("head")
    if direct then
        if direct:IsA("BasePart") then return direct end
        local best, bestSize = nil, -1
        for _, d in ipairs(direct:GetDescendants()) do
            if d:IsA("BasePart") then
                local s = d.Size.X * d.Size.Y * d.Size.Z
                if s > bestSize then best, bestSize = d, s end
            end
        end
        if best then return best end
    end

    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") and d.Name:lower() == "head" then return d end
    end

    local function fromMotor(m)
        if m and m:IsA("Motor6D") and m.Part1 and m.Part1:IsA("BasePart") then return m.Part1 end
        return nil
    end
    local r = fromMotor(char:FindFirstChild("Neck"))
    if r then return r end
    if hum then
        r = fromMotor(hum:FindFirstChild("Neck"))
        if r then return r end
    end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("Motor6D") and d.Name:lower():find("neck", 1, true) then
            r = fromMotor(d)
            if r then return r end
        end
    end

    if hum and hum.RootPart then return hum.RootPart end
    return char.PrimaryPart
end

local function resolveHead()
    local char = LP.Character or myChar()
    if char then
        local h = headPartOf(char)
        if h and h.Parent then return h end
    end
    local cam = WS.CurrentCamera
    local subj = cam and cam.CameraSubject
    if subj then
        if subj:IsA("BasePart") then return subj end
        local h = headPartOf(subj.Parent)
        if h and h.Parent then return h end
    end
    return nil
end

-- ============================== аксессуары ==============================

local function hasAcc()
    return S.accNode ~= nil and S.accNode.Parent ~= nil
end

local function clearAcc()
    if S.accWeld then pcall(function() S.accWeld:Destroy() end) end
    S.accWeld = nil
    if S.accNode then pcall(function() S.accNode:Destroy() end) end
    S.accNode, S.accHead, S.accHandle, S.accAtt, S.accOffsetCF = nil, nil, nil, nil, nil
    S.accMode = nil
    S.accHeadAt = 0
    table.clear(S.accList)
end

local function grab(container)
    for _, o in ipairs(container) do
        if o:IsA("Accessory") or o:IsA("Hat") then return o end
        for _, d in ipairs(o:GetDescendants()) do
            if d:IsA("Accessory") or d:IsA("Hat") then return d end
        end
    end
    for _, o in ipairs(container) do
        if o:IsA("BasePart") then return o end
        for _, d in ipairs(o:GetDescendants()) do
            if d:IsA("BasePart") then return d end
        end
    end
end

local function loadAcc(id)
    if S.accCache[id] then return S.accCache[id] end
    local errs = {}
    local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
    if ok and objs and #objs > 0 then
        local g = grab(objs)
        if g then S.accCache[id] = g return g end
        table.insert(errs, "GetObjects без частей")
    else
        table.insert(errs, "GetObjects")
    end
    local ok2, model = pcall(function() return game:GetService("InsertService"):LoadAsset(id) end)
    if ok2 and model then
        local g = grab(model:GetChildren())
        if g then S.accCache[id] = g return g end
        table.insert(errs, "LoadAsset без частей")
    else
        table.insert(errs, "LoadAsset")
    end
    return nil, table.concat(errs, " | ")
end

local mountAcc

local function loadAccAsync(id)
    S.accGen = (S.accGen or 0) + 1
    local gen = S.accGen
    S.accState = "loading"
    S.accLast = "загрузка ассета"
    task.spawn(function()
        local why = "?"
        for attempt = 1, 4 do
            if S.accGen ~= gen or S.accCurrent ~= id then return end
            local ok, res = pcall(function()
                local h, e = loadAcc(id)
                if not h then error(e or "нет частей") end
                return h
            end)
            if S.accGen ~= gen or S.accCurrent ~= id then return end
            if ok then
                S.accTemplate = res
                S.accState = "ready"
                S.accLast = "ассет готов"
                S.accMountAt = 0
                pcall(mountAcc)
                return
            end
            why = tostring(res)
            S.accLast = "ошибка: " .. why
            task.wait(0.35 * attempt)
        end
        if S.accGen ~= gen then return end
        S.accState = "failed"
        S.accFailAt = os.clock()
    end)
end

local function handleFrom(template)
    if template:IsA("Accessory") or template:IsA("Hat") then
        return template:FindFirstChild("Handle") or template:FindFirstChildWhichIsA("BasePart", true)
    end
    if template:IsA("BasePart") then return template end
    return template:FindFirstChildWhichIsA("BasePart", true)
end

local function accPartsOf(inst)
    local out = {}
    if inst:IsA("BasePart") then table.insert(out, inst) end
    for _, d in ipairs(inst:GetDescendants()) do
        if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then table.insert(out, d) end
    end
    return out
end

local function accAlphaApply(inst)
    local a = S.accAlpha or 0
    for _, p in ipairs(accPartsOf(inst)) do
        local orig = p:GetAttribute("SleepAccT")
        if orig == nil then
            orig = p.Transparency
            pcall(function() p:SetAttribute("SleepAccT", orig) end)
        end
        pcall(function() p.Transparency = math.max(orig, a) end)
    end
end

local function applyAccAlpha()
    if S.accNode then pcall(accAlphaApply, S.accNode) end
end

local function stripJoints(inst)
    for _, d in ipairs(inst:GetDescendants()) do
        if d:IsA("JointInstance") or d:IsA("WeldConstraint") then pcall(function() d:Destroy() end) end
    end
end

local function prepPart(p)
    p.Anchored = false
    p.CanCollide = false
    p.CanQuery = false
    p.CanTouch = false
    p.CastShadow = false
    p.Archivable = true
    pcall(function() p.Massless = true end)
    pcall(function() p.LocalTransparencyModifier = 0 end)
end

local function hatAttachment(handle)
    for _, n in ipairs({ "HatAttachment", "AccessoryAttachment", "HatAttachment2" }) do
        local a = handle:FindFirstChild(n)
        if a and a:IsA("Attachment") then return a end
    end
    return handle:FindFirstChildWhichIsA("Attachment")
end

local function headMountCF(head)
    local att = head:FindFirstChild("HatAttachment")
        or head:FindFirstChild("HairAttachment")
        or head:FindFirstChild("AccessoryAttachment")
    local base
    if att and att:IsA("Attachment") then
        base = att.WorldCFrame
    else
        local s = head.Size
        base = head.CFrame * CFrame.new(0, s.Y * 0.55, -s.Z * 0.35)
    end
    return base * CFrame.new(0, S.accOffsetY, 0)
end

local function syncAccPose()
    if not hasAcc() then return end
    local handle = S.accHandle
    if not handle or not handle.Parent then return end
    local head = S.accHead
    if not head or not head.Parent then return end
    handle.CFrame = headMountCF(head)
end

local function accMark(node)
    node:SetAttribute(S.accAttr, true)
    node:SetAttribute("SleepHat", true)
    for _, d in ipairs(node:GetDescendants()) do
        pcall(function() d:SetAttribute(S.accAttr, true) end)
    end
end

local function unhook(handle, head)
    for _, d in ipairs(handle:GetChildren()) do
        if d:IsA("JointInstance") or d:IsA("WeldConstraint") then pcall(function() d:Destroy() end) end
    end
    if head then
        for _, d in ipairs(head:GetChildren()) do
            if (d:IsA("JointInstance") or d:IsA("WeldConstraint")) and (d.Part0 == handle or d.Part1 == handle) then
                pcall(function() d:Destroy() end)
            end
        end
    end
    S.accWeld = nil
end

local function weldedTo(handle, head)
    if not handle or not head then return false end
    for _, d in ipairs(handle:GetChildren()) do
        if d:IsA("JointInstance") or d:IsA("WeldConstraint") then
            if d.Part0 == head or d.Part1 == head then return true end
        end
    end
    for _, d in ipairs(head:GetChildren()) do
        if d:IsA("JointInstance") or d:IsA("WeldConstraint") then
            if d.Part0 == handle or d.Part1 == handle then return true end
        end
    end
    return false
end

local function tryNative(tpl, hum, char, head)
    if S.nativeFails >= 2 then return nil end
    if not (tpl:IsA("Accessory") or tpl:IsA("Hat")) then return nil end
    local ok, clone = pcall(function() return tpl:Clone() end)
    if not ok or not clone then return nil end
    accMark(clone)
    for _, d in ipairs(clone:GetDescendants()) do
        if d:IsA("BasePart") then prepPart(d) end
    end
    pcall(function() clone:PivotTo(headMountCF(head)) end)
    local okAdd = pcall(function() hum:AddAccessory(clone) end)
    local h = clone:FindFirstChild("Handle") or clone:FindFirstChildWhichIsA("BasePart", true)
    if okAdd and h and h:IsDescendantOf(char) and weldedTo(h, head) then
        if (h.Position - head.Position).Magnitude < 4 then
            return clone, h
        end
    end
    pcall(function() clone:Destroy() end)
    S.nativeFails = S.nativeFails + 1
    return nil
end

local function buildManual(tpl, src, head)
    local node = Instance.new("Model")
    node.Name = "SleepHat"
    node.Archivable = true
    accMark(node)

    local handle = src:Clone()
    handle.Name = "Handle"
    prepPart(handle)
    handle.Transparency = 0
    handle:SetAttribute(S.accAttr, true)
    handle.Parent = node

    local parts = { handle }
    for _, d in ipairs(tpl:GetDescendants()) do
        if d:IsA("BasePart") and d ~= src then
            local c = d:Clone()
            prepPart(c)
            c:SetAttribute(S.accAttr, true)
            c.Parent = node
            table.insert(parts, c)
        end
    end

    stripJoints(node)
    for i = 2, #parts do
        local w = Instance.new("WeldConstraint")
        w.Part0 = handle
        w.Part1 = parts[i]
        w.Parent = parts[i]
    end

    local headSize = math.max(head.Size.X, head.Size.Y, head.Size.Z)
    if #parts == 1 then
        local biggest = math.max(handle.Size.X, handle.Size.Y, handle.Size.Z)
        if biggest < 0.25 then handle.Size = handle.Size * (0.6 / math.max(biggest, 0.01)) end
    end

    local okBB, bbSize = pcall(function()
        local _, s = node:GetBoundingBox()
        return s
    end)
    if okBB and bbSize then
        local big = math.max(bbSize.X, bbSize.Y, bbSize.Z)
        if big > 1e-3 then
            local ratio = big / math.max(headSize, 0.01)
            if ratio > 5 or ratio < 0.2 then
                local f = math.clamp(1.5 / ratio, 0.05, 20)
                pcall(function() node:ScaleTo(f) end)
            end
        end
    end

    return node, handle
end

function mountAcc()
    if S.accState ~= "ready" then return end
    if not S.accTemplate then
        S.accState = "idle"
        return
    end
    if hasAcc() then return end
    local char = LP.Character or myChar()
    local head = headPartOf(char)
    if not char or not head then
        S.accLast = "нет головы"
        return
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then
        S.accLast = "нет Humanoid"
        return
    end
    local tpl = S.accTemplate
    local src = handleFrom(tpl)
    if not src then
        S.accState = "failed"
        S.accFailAt = os.clock()
        return
    end

    local node, handle, mode = tryNative(tpl, hum, char, head)

    if not node then
        local okB, n2, h2 = pcall(buildManual, tpl, src, head)
        if not okB or not n2 then
            S.accLast = "сборка не удалась"
            S.accState = "failed"
            S.accFailAt = os.clock()
            return
        end
        node, handle, mode = n2, h2, "weld"
    else
        mode = "native"
    end

    S.accHead = head
    S.accHeadAt = os.clock()
    S.accHandle = handle
    S.accNode = node
    S.accMode = mode
    S.accList = accPartsOf(node)

    if mode == "native" then
        pcall(accAlphaApply, node)
        S.accLast = "надет (native)"
    else
        node.Parent = getFolder()
        handle.Anchored = false
        handle.CFrame = headMountCF(head)
        local w = Instance.new("WeldConstraint")
        w.Part0 = handle
        w.Part1 = head
        w.Parent = handle
        S.accWeld = w
        pcall(accAlphaApply, node)
        S.accLast = "надет (weld)"
    end

    task.delay(0.35, function()
        if S.accNode ~= node then return end
        if not handle.Parent then return end
        if not head.Parent then return end
        unhook(handle, head)
        if node.Parent ~= getFolder() then pcall(function() node.Parent = getFolder() end) end
        handle.Anchored = true
        handle.CFrame = headMountCF(head)
        S.accMode = "cframe"
        S.accLast = "надет (слежение)"
    end)
end

track(RunS.RenderStepped:Connect(function()
    if S.accCurrent == 0 then return end
    if not hasAcc() then return end
    local h = S.accHandle
    if not h or not h.Parent then return end

    S.accTick = S.accTick + 1
    if S.accTick % 4 == 0 then
        for i = 1, #S.accList do
            local p = S.accList[i]
            if p.Parent and p.LocalTransparencyModifier ~= 0 then p.LocalTransparencyModifier = 0 end
        end
    end

    local head = S.accHead
    if not head or not head.Parent then
        local now = os.clock()
        if now - S.accHeadAt > 0.5 then
            S.accHeadAt = now
            head = headPartOf(LP.Character or myChar())
            S.accHead = head
        end
    end
    if not head or not head.Parent then return end

    if S.accMode ~= "cframe" then
        if (h.Position - head.Position).Magnitude > 2.5 then
            h.CFrame = headMountCF(head)
        end
        return
    end

    h.CFrame = headMountCF(head)
end))

task.spawn(function()
    while true do
        task.wait(0.25)
        if S.accCurrent == 0 then continue end
        if not hasAcc() then continue end
        local c = LP.Character or myChar()
        if not c then continue end
        local want = getFolder()
        if S.accNode.Parent ~= want then
            pcall(function() S.accNode.Parent = want end)
        end
    end
end)

local function setAcc(id)
    S.accGen = (S.accGen or 0) + 1
    S.accCurrent = id
    S.nativeFails = 0
    pcall(clearAcc)
    S.accTemplate = nil
    S.accMountAt = 0
    if id == 0 then
        S.accState = "idle"
        S.accLast = "снято"
        return
    end
    S.accState = "idle"
    loadAccAsync(id)
end

local function reAcc()
    pcall(clearAcc)
    S.accMountAt = 0
    if S.accCurrent == 0 then return end
    if S.accTemplate then
        S.accState = "ready"
        task.defer(function() pcall(mountAcc) end)
    else
        loadAccAsync(S.accCurrent)
    end
end

-- ============================== коробокс (правая нога) ==============================

local LEG_R_MESH = 101851696
local LEG_R_TEX  = 101851254

local function findRightLeg(char)
    local upper = char:FindFirstChild("RightUpperLeg") or char:FindFirstChild("Right Leg") or char:FindFirstChild("RightLeg")
    if not upper then
        for _, d in ipairs(char:GetChildren()) do
            if d:IsA("BasePart") and d.Name:match("^Right.*[Uu]pper.*Leg$") then upper = d break end
        end
    end
    if not upper then
        for _, d in ipairs(char:GetChildren()) do
            if d:IsA("BasePart") and d.Name:match("^Right.*Leg$") then upper = d break end
        end
    end
    local lower = char:FindFirstChild("RightLowerLeg") or char:FindFirstChild("Right Lower Leg")
    local foot  = char:FindFirstChild("RightFoot") or char:FindFirstChild("Right Foot")
    return upper, lower, foot
end

local function findKorbloxPart(char)
    if not S.partsFolder or not S.partsFolder.Parent then return nil end
    for _, p in ipairs(S.partsFolder:GetChildren()) do
        if p:IsA("BasePart") and p.Name == "SleepKorbloxLegR" then
            local w = p:FindFirstChildWhichIsA("WeldConstraint")
            if w and w.Part1 and w.Part1:IsDescendantOf(char) then return p end
        end
    end
end

local function korbloxOk(char)
    if not char then return false end
    if char:FindFirstChild("SleepKorbloxR") then return true end
    return findKorbloxPart(char) ~= nil
end

local function clearKorblox(char)
    if not char then return end
    local cm = char:FindFirstChild("SleepKorbloxR")
    if cm then pcall(function() cm:Destroy() end) end
    local p = findKorbloxPart(char)
    if p then pcall(function() p:Destroy() end) end
    local upper, lower, foot = findRightLeg(char)
    setHidden(upper, false)
    setHidden(lower, false)
    setHidden(foot, false)
    local saved = S.savedCharMesh[char]
    if saved then
        S.savedCharMesh[char] = nil
        local m = Instance.new("CharacterMesh")
        m.Name = "SleepKorbloxRestore"
        m.BodyPart = Enum.BodyPart.RightLeg
        m.MeshId = saved.mesh
        m.OverlayTextureId = saved.tex
        m.Parent = char
    end
    S.charMode[char] = nil
    S.cmTries[char] = nil
end

local function buildKorbloxLeg(char, upper, lower, foot)
    local top = upper.CFrame * CFrame.new(0, upper.Size.Y / 2, 0)
    local bottom
    if foot and foot:IsA("BasePart") then
        bottom = foot.CFrame * CFrame.new(0, -foot.Size.Y / 2, 0)
    elseif lower and lower:IsA("BasePart") then
        bottom = lower.CFrame * CFrame.new(0, -lower.Size.Y / 2, 0)
    else
        bottom = upper.CFrame * CFrame.new(0, -upper.Size.Y, 0)
    end
    local a, b = top.Position, bottom.Position
    local delta = a - b
    local len = math.clamp(delta.Magnitude, 0.5, 9)
    local up = delta.Magnitude > 1e-3 and delta.Unit or Vector3.new(0, 1, 0)
    local mid = (a + b) / 2
    local w = math.clamp(math.max(upper.Size.X, upper.Size.Z) * 1.05, 0.3, 1.2)

    local part = Instance.new("Part")
    part.Name = "SleepKorbloxLegR"
    local sm = Instance.new("SpecialMesh", part)
    sm.MeshType = Enum.MeshType.FileMesh
    sm.MeshId = LEG_R_MESH
    sm.TextureId = LEG_R_TEX
    part.Size = Vector3.new(w, len, w)
    part.CFrame = CFrame.lookAt(mid, mid + upper.CFrame.RightVector, up)
    part.Anchored = false
    part.CanCollide = false
    part.CanQuery = false
    part.CanTouch = false
    part.CastShadow = true
    part.Transparency = 0
    pcall(function() part.Massless = true end)
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = getFolder()
    if not part.Parent then part.Parent = char end

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = part
    weld.Part1 = upper
    weld.Parent = part

    setHidden(upper, true)
    setHidden(lower, true)
    setHidden(foot, true)
end

local function applyKorbloxRight(char, on)
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    if not on then
        clearKorblox(char)
        return
    end
    if korbloxOk(char) then return end

    local mode = S.charMode[char]

    if hum.RigType == Enum.HumanoidRigType.R6 and mode ~= "weld" then
        S.cmTries[char] = (S.cmTries[char] or 0) + 1
        if S.cmTries[char] > 5 then
            S.charMode[char] = "weld"
            S.weldMode = true
        else
            for _, d in ipairs(char:GetChildren()) do
                if d:IsA("CharacterMesh") and d.BodyPart == Enum.BodyPart.RightLeg and not d.Name:match("^SleepKorblox") then
                    S.savedCharMesh[char] = { mesh = d.MeshId, tex = d.OverlayTextureId }
                    pcall(function() d:Destroy() end)
                    break
                end
            end
            local m = Instance.new("CharacterMesh")
            m.Name = "SleepKorbloxR"
            m.BodyPart = Enum.BodyPart.RightLeg
            m.MeshId = LEG_R_MESH
            m.OverlayTextureId = LEG_R_TEX
            m.Parent = char
            return
        end
    end

    local upper, lower, foot = findRightLeg(char)
    if not upper then return end
    buildKorbloxLeg(char, upper, lower, foot)
end

local function cleanupParts(list)
    if not S.partsFolder or not S.partsFolder.Parent then return end
    for _, p in ipairs(S.partsFolder:GetChildren()) do
        if S.tailAttr and p:GetAttribute(S.tailAttr) then continue end

        if p:GetAttribute(S.accAttr) then
            local alive = false
            if S.accNode and (p == S.accNode or p:IsDescendantOf(S.accNode) or S.accNode:IsDescendantOf(p)) then
                alive = true
            else
                local h = p:IsA("BasePart") and p or p:FindFirstChild("Handle", true)
                if h and h.Parent then
                    for i = 1, #list do
                        if h:IsDescendantOf(list[i]) then
                            alive = true
                            break
                        end
                    end
                end
            end
            if not alive then pcall(function() p:Destroy() end) end
            continue
        end

        local alive = false
        local function check(w)
            if not w then return end
            for i = 1, #list do
                local c = list[i]
                if (w.Part0 and w.Part0:IsDescendantOf(c)) or (w.Part1 and w.Part1:IsDescendantOf(c)) then
                    alive = true
                    return
                end
            end
        end
        if p:IsA("BasePart") then check(p:FindFirstChildWhichIsA("WeldConstraint")) end
        if not alive then
            for _, d in ipairs(p:GetDescendants()) do
                if d:IsA("WeldConstraint") then check(d) end
                if alive then break end
            end
        end
        if not alive then pcall(function() p:Destroy() end) end
    end
end

-- ============================== ноклип ==============================

local function unstick(char)
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = hum and hum.RootPart
    if not root then return end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { char }
    local hit = WS:Raycast(root.Position + Vector3.new(0, 300, 0), Vector3.new(0, -700, 0), params)
    if hit and hit.Position.Y > root.Position.Y + 1.5 then
        local delta = math.min(hit.Position.Y - root.Position.Y + 3, 400)
        char:PivotTo(char:GetPivot() + Vector3.new(0, delta, 0))
        pcall(function() root.AssemblyLinearVelocity = Vector3.zero end)
    end
end

local function noclipOne(d, on)
    if not d:IsA("BasePart") then return end
    if on then
        if S.noclipSaved[d] == nil then S.noclipSaved[d] = d.CanCollide end
        if d.CanCollide then pcall(function() d.CanCollide = false end) end
    else
        local o = S.noclipSaved[d]
        S.noclipSaved[d] = nil
        if o ~= nil then pcall(function() d.CanCollide = o end) end
    end
end

local function restoreNoclip()
    for d, o in pairs(S.noclipSaved) do
        if d.Parent then pcall(function() d.CanCollide = o end) end
        S.noclipSaved[d] = nil
    end
    table.clear(S.noclipSaved)
end

local function setNoClip(char, on)
    if on then
        if S.noclipLock then return end
        S.noclipLock = true
        if char then
            for _, d in ipairs(char:GetDescendants()) do
                if d:IsA("BasePart") then noclipOne(d, true) end
            end
        end
        S.noclipLock = false
        return
    end
    restoreNoclip()
    local mine = LP.Character or myChar()
    if mine then pcall(unstick, mine) end
end

track(RunS.RenderStepped:Connect(function()
    if not CONFIG.noclip then return end
    if S.noclipLock then return end
    local c = LP.Character
    if not c then return end
    for _, d in ipairs(c:GetChildren()) do
        if d:IsA("BasePart") and d.CanCollide then noclipOne(d, true) end
    end
    for _, acc in ipairs(c:GetChildren()) do
        if acc:IsA("Accessory") or acc:IsA("Hat") then
            for _, d in ipairs(acc:GetDescendants()) do
                if d:IsA("BasePart") and d.CanCollide then noclipOne(d, true) end
            end
        end
    end
end))

-- ============================== спидхак ==============================

local function speedHum()
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return nil, nil end
    local root = hum.RootPart
    if not root then return nil, nil end
    return hum, root
end

local function applySpeed(on)
    if on then
        local hum = speedHum()
        if hum then
            if S.speedSaved == nil then S.speedSaved = hum.WalkSpeed end
            S.speedWrite = true
            pcall(function() hum.WalkSpeed = S.speedVal end)
            S.speedWrite = false
        end
    else
        local hum = speedHum()
        if hum then
            S.speedWrite = true
            pcall(function() hum.WalkSpeed = S.speedSaved or 16 end)
            S.speedWrite = false
            local root = hum.RootPart
            if root then
                pcall(function()
                    local v = root.AssemblyLinearVelocity
                    root.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
                end)
            end
        end
        S.speedSaved = nil
    end
    S.speedOn = on
end

local function speedStep(dt)
    if not S.speedOn then return end
    if S.dashActive then return end
    local hum, root = speedHum()
    if not hum then return end

    if S.slideOn and hum.FloorMaterial == Enum.Material.Air then return end

    if S.speedMode ~= "cframe" then
        if hum.WalkSpeed ~= S.speedVal and not S.speedWrite then
            S.speedWrite = true
            pcall(function() hum.WalkSpeed = S.speedVal end)
            S.speedWrite = false
        end
    end

    local mv = hum.MoveDirection
    if mv.Magnitude < 0.1 then return end
    local dir = mv.Unit

    if S.speedMode == "cframe" then
        local cf = root.CFrame
        root.CFrame = cf + dir * (S.speedVal * dt)
        local v = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0)
        return
    end

    if S.speedMode == "walkspeed" then return end

    local want = dir * S.speedVal
    local v = root.AssemblyLinearVelocity
    local horiz = Vector3.new(v.X, 0, v.Z)
    if (horiz - want).Magnitude > 0.6 then
        pcall(function() root.AssemblyLinearVelocity = Vector3.new(want.X, v.Y, want.Z) end)
    end
end

local speedBoundOk = pcall(function()
    RunS:BindToRenderStep("SleepSpeed", Enum.RenderPriority.Last.Value - 3, speedStep)
end)
if not speedBoundOk then
    track(RunS.RenderStepped:Connect(speedStep))
end

-- ============================== дэш ==============================

local function dashDir()
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return nil end
    local mv = hum.MoveDirection
    local flat = Vector3.new(mv.X, 0, mv.Z)
    if flat.Magnitude > 0.1 then return flat.Unit end
    local cam = WS.CurrentCamera
    if not cam then return nil end
    local look = cam.CFrame.LookVector
    flat = Vector3.new(look.X, 0, look.Z)
    if flat.Magnitude < 0.05 then return nil end
    return flat.Unit
end

local function dashClamp(root, dir, dist)
    if CONFIG.noclip then return dist end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { LP.Character }
    local origin = root.Position
    local hit = WS:Raycast(origin, dir * (dist + 1.2), params)
    if hit then
        local d = (hit.Position - origin).Magnitude - 0.7
        return math.clamp(d, 2, dist)
    end
    return dist
end

local function dashStep(dt)
    if not S.dashActive then return end
    local hum, root = speedHum()
    if not hum or not root then
        S.dashActive = false
        return
    end
    if S.dashT >= S.dashDur or S.dashLeft <= 0 then
        S.dashActive = false
        local v = root.AssemblyLinearVelocity
        local keep = hum.WalkSpeed
        if keep < 1 then keep = 16 end
        local d = S.dashDir or Vector3.zero
        pcall(function()
            root.AssemblyLinearVelocity = Vector3.new(d.X * keep, v.Y, d.Z * keep)
        end)
        return
    end
    S.dashT = S.dashT + dt
    local step = math.min(S.dashLeft, S.dashSpeed * dt)
    S.dashLeft = S.dashLeft - step
    local cf = root.CFrame
    root.CFrame = cf + S.dashDir * step
    local v = root.AssemblyLinearVelocity
    pcall(function() root.AssemblyLinearVelocity = Vector3.new(0, v.Y, 0) end)
end

local function doDash()
    if not S.dashOn then return end
    if S.dashCapturing then return end
    if S.dashActive then return end
    if os.clock() < (S.dashCd or 0) then return end
    local hum, root = speedHum()
    if not hum or not root then return end
    local dir = dashDir()
    if not dir then return end
    local dist = dashClamp(root, dir, S.dashDist)
    if dist < 1 then return end

    S.dashActive = true
    S.dashT = 0
    S.dashLeft = dist
    S.dashDir = dir
    S.dashDur = math.clamp(dist / 95, 0.08, 0.22)
    S.dashSpeed = dist / S.dashDur
    S.dashCd = os.clock() + S.dashCool

    pcall(function() hum:ChangeState(Enum.HumanoidStateType.Running) end)
end

local dashBoundOk = pcall(function()
    RunS:BindToRenderStep("SleepDash", Enum.RenderPriority.Last.Value - 2, dashStep)
end)
if not dashBoundOk then
    track(RunS.RenderStepped:Connect(dashStep))
end

local function bindDash()
    pcall(function() CAS:UnbindAction("SleepDash") end)
    if not S.dashOn then return end
    pcall(function()
        CAS:BindActionAtPriority("SleepDash", function(_, state)
            if state ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Pass end
            if S.dashCapturing then return Enum.ContextActionResult.Pass end
            doDash()
            return Enum.ContextActionResult.Pass
        end, false, Enum.ContextActionPriority.High.Value, S.dashKey)
    end)
end

-- ============================== pixel slide ==============================

local function findWall(root, char)
    local best = nil
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { char }
    local reach = S.slideReach or 2.6
    for i = 0, 7 do
        local ang = (math.pi * 2 / 8) * i
        local dir = Vector3.new(math.cos(ang), 0, math.sin(ang))
        local hit = WS:Raycast(root.Position, dir * reach, params)
        if hit and hit.Normal then
            local flat = Vector3.new(hit.Normal.X, 0, hit.Normal.Z)
            if flat.Magnitude > 0.35 then
                flat = flat.Unit
                if not best or hit.Distance < best.dist then
                    best = { dist = hit.Distance, normal = flat }
                end
            end
        end
    end
    return best
end

local function slideStep(dt)
    if not S.slideOn then return end
    if S.dashActive then return end
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    local root = hum.RootPart
    if not root then return end
    if hum.FloorMaterial ~= Enum.Material.Air then return end
    if root.Anchored then return end

    local wall = findWall(root, char)
    if not wall then return end

    local into = -wall.normal
    local press = S.slidePress or 18
    local v = root.AssemblyLinearVelocity
    local target = S.slideVy or 0
    local vy = v.Y + (target - v.Y) * math.clamp(dt * 14, 0, 1)

    pcall(function()
        root.AssemblyLinearVelocity = Vector3.new(into.X * press, vy, into.Z * press)
    end)
end

local slideBoundOk = pcall(function()
    RunS:BindToRenderStep("SleepSlide", Enum.RenderPriority.Last.Value - 4, slideStep)
end)
if not slideBoundOk then
    track(RunS.RenderStepped:Connect(slideStep))
end

-- ============================== захват клавиши ==============================

local function captureKey(cb, flag, btn, label)
    if S[flag] then return end
    S[flag] = true
    local conn
    local function stop()
        S[flag] = false
        if conn then pcall(function() conn:Disconnect() end) end
    end
    conn = UIS.InputBegan:Connect(function(input)
        if not S[flag] then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if input.KeyCode == Enum.KeyCode.Unknown then return end
        stop()
        if input.KeyCode == Enum.KeyCode.Escape then
            if btn and label then btn.Text = label() end
            return
        end
        cb(input.KeyCode)
    end)
    task.delay(6, function()
        if not S[flag] then return end
        stop()
        if btn and label then btn.Text = label() end
    end)
end

-- ============================== защита ==============================

local function isHazName(name)
    local n = name:lower()
    for i = 1, #HAZ do
        if n:find(HAZ[i], 1, true) then return true end
    end
    return false
end

local function protectPart(d, on)
    if not d:IsA("BasePart") then return end
    local char = LP.Character
    if char and d:IsDescendantOf(char) then return end
    if on then
        if not isHazName(d.Name) then return end
        if d:GetAttribute(S.touchAttr) == nil then
            pcall(function() d:SetAttribute(S.touchAttr, d.CanTouch) end)
        end
        if d.CanTouch then pcall(function() d.CanTouch = false end) end
    else
        local o = d:GetAttribute(S.touchAttr)
        if o ~= nil then
            pcall(function() d.CanTouch = o end)
            pcall(function() d:SetAttribute(S.touchAttr, nil) end)
        end
    end
end

local function scanHazards()
    if not S.protectParts then return end
    local n = 0
    for _, d in ipairs(WS:GetDescendants()) do
        if d:IsA("BasePart") and isHazName(d.Name) then
            protectPart(d, true)
            n = n + 1
            if n > 8000 then break end
        end
    end
    print("[Sleep] защищено частей:", n)
end

local function clearHazards()
    for _, d in ipairs(WS:GetDescendants()) do
        if d:IsA("BasePart") and d:GetAttribute(S.touchAttr) ~= nil then
            protectPart(d, false)
        end
    end
end

local function healNow()
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 then pcall(function() hum.Health = hum.MaxHealth end) end
end

task.spawn(function()
    while true do
        task.wait(5)
        if S.protectParts then pcall(scanHazards) end
    end
end)

track(WS.DescendantAdded:Connect(function(d)
    if not S.protectParts then return end
    if d:IsA("BasePart") and isHazName(d.Name) then pcall(protectPart, d, true) end
end))

-- ============================== fov ==============================

local function applyFov()
    local cam = WS.CurrentCamera
    if not cam then return end
    if math.abs(cam.FieldOfView - S.fovTarget) > 0.2 then
        S.fovWriting = true
        pcall(function() cam.FieldOfView = S.fovTarget end)
        S.fovWriting = false
    end
end

local function bindCam(cam)
    if not cam then return end
    track(cam:GetPropertyChangedSignal("FieldOfView"):Connect(function()
        if S.fovWriting then return end
        if math.abs(cam.FieldOfView - S.fovTarget) > 0.2 then
            S.fovWriting = true
            pcall(function() cam.FieldOfView = S.fovTarget end)
            S.fovWriting = false
        end
    end))
end

bindCam(WS.CurrentCamera)
track(WS:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    S.camS = nil
    bindCam(WS.CurrentCamera)
    applyFov()
end))

-- ============================== плавность камеры ==============================

local function camSmoothStep(dt)
    if not S.camSmoothOn or S.camSmooth <= 0.01 then
        S.camS = nil
        return
    end
    local cam = WS.CurrentCamera
    if not cam then return end
    if cam.CameraType == Enum.CameraType.Scriptable then
        S.camS = nil
        return
    end
    local target = cam.CFrame
    if not S.camS then
        S.camS = target
        return
    end
    local a = 1 - math.exp(-dt * (3 + S.camSmooth * 26))
    S.camS = S.camS:Lerp(target, a)
    cam.CFrame = S.camS
end

pcall(function()
    RunS:BindToRenderStep("SleepCamSmooth", Enum.RenderPriority.Camera.Value + 1, camSmoothStep)
    S.camBound = true
end)

-- ============================== третье лицо ==============================

local THIRD_ZOOM = 12

local function applyThirdPerson(on)
    if on then
        if S.camMode == nil then
            S.camMode = LP.CameraMode
            S.camMin = LP.CameraMinZoomDistance
            S.camMax = LP.CameraMaxZoomDistance
        end
        local cam = WS.CurrentCamera
        if not cam or cam.CameraType ~= Enum.CameraType.Scriptable then
            pcall(function() LP.CameraMode = Enum.CameraMode.Classic end)
        end
        pcall(function()
            LP.CameraMinZoomDistance = THIRD_ZOOM
            if LP.CameraMaxZoomDistance < THIRD_ZOOM + 2 then
                LP.CameraMaxZoomDistance = THIRD_ZOOM + 2
            end
        end)
    else
        if S.camMode ~= nil then
            pcall(function()
                LP.CameraMode = S.camMode
                LP.CameraMinZoomDistance = S.camMin
                LP.CameraMaxZoomDistance = S.camMax
            end)
        end
        S.camMode, S.camMin, S.camMax = nil, nil, nil
    end
    S.thirdPerson = on
end

-- ============================== прыжок ==============================

local function holdingJump()
    return UIS:IsKeyDown(Enum.KeyCode.Space) or UIS:IsKeyDown(Enum.KeyCode.ButtonA)
end

local function infJump(auto)
    if not CONFIG.infJump then return end
    local now = os.clock()
    if now - S.lastJump < 0.04 then return end
    if auto and now - S.lastJump < 0.15 then return end

    local char = LP.Character or myChar()
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    local root = hum.RootPart
    if not root or root.Anchored then return end

    local grounded = hum.FloorMaterial ~= Enum.Material.Air
    if grounded then
        S.airJumps = 0
    else
        if CONFIG.jumpLimit >= 0 and S.airJumps >= CONFIG.jumpLimit then return end
        S.airJumps = S.airJumps + 1
    end
    S.lastJump = now

    pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)

    local jp = hum.JumpPower
    if not hum.UseJumpPower then
        jp = math.sqrt(2 * WS.Gravity * hum.JumpHeight)
    end
    if jp and jp > 0 then
        local v = root.AssemblyLinearVelocity
        if v.Y < jp * 0.95 then
            root.AssemblyLinearVelocity = Vector3.new(v.X, jp, v.Z)
        end
    end
end

track(UIS.JumpRequest:Connect(function() pcall(infJump) end))

track(RunS.Stepped:Connect(function()
    if not CONFIG.infJump then return end
    local char = LP.Character or myChar()
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    if hum.FloorMaterial ~= Enum.Material.Air then
        S.airJumps = 0
        if CONFIG.jumpLimit == 0 and holdingJump() then pcall(infJump, true) end
    end
end))

-- ============================== jump boost ==============================

local function jumpHum()
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return nil end
    return hum
end

local function jumpTarget()
    if S.jumpBasePower == nil then return nil end
    if S.jumpBaseUse then return S.jumpBasePower * S.jumpMul end
    return S.jumpBaseHeight * S.jumpMul
end

local function applyJumpBoost(on)
    if on then
        local hum = jumpHum()
        if not hum then return end
        if S.jumpBaseHum ~= hum or S.jumpBasePower == nil then
            S.jumpBaseHum = hum
            S.jumpBaseUse = hum.UseJumpPower
            S.jumpBasePower = hum.JumpPower
            S.jumpBaseHeight = hum.JumpHeight
        end
        S.jumpWrite = true
        if hum.UseJumpPower then
            pcall(function() hum.JumpPower = S.jumpBasePower * S.jumpMul end)
        else
            pcall(function() hum.JumpHeight = S.jumpBaseHeight * S.jumpMul end)
        end
        S.jumpWrite = false
        S.jumpBoost = true
        return
    end

    local hum = S.jumpBaseHum
    if hum and hum.Parent then
        S.jumpWrite = true
        pcall(function()
            if S.jumpBasePower ~= nil then hum.JumpPower = S.jumpBasePower end
            if S.jumpBaseHeight ~= nil then hum.JumpHeight = S.jumpBaseHeight end
        end)
        S.jumpWrite = false
    end
    S.jumpBaseHum = nil
    S.jumpBasePower = nil
    S.jumpBaseHeight = nil
    S.jumpBaseUse = nil
    S.jumpBoost = false
end

local function jumpStep()
    if not S.jumpBoost then return end
    local hum = jumpHum()
    if not hum then return end
    if S.jumpBaseHum ~= hum or S.jumpBasePower == nil then
        pcall(applyJumpBoost, true)
        return
    end
    if S.jumpWrite then return end
    local want = jumpTarget()
    if not want then return end
    local cur
    if hum.UseJumpPower then cur = hum.JumpPower else cur = hum.JumpHeight end
    if math.abs(cur - want) > 0.05 then
        S.jumpWrite = true
        if hum.UseJumpPower then
            pcall(function() hum.JumpPower = want end)
        else
            pcall(function() hum.JumpHeight = want end)
        end
        S.jumpWrite = false
    end
end

-- ============================== небо ==============================

local NIGHT = {
    Bk = "rbxassetid://159454299", Dn = "rbxassetid://159454296",
    Ft = "rbxassetid://159454293", Lf = "rbxassetid://159454290",
    Rt = "rbxassetid://159454287", Up = "rbxassetid://159454284",
}

local CLASSIC = {
    Bk = "rbxasset://textures/sky/sky512_bk.tex", Dn = "rbxasset://textures/sky/sky512_dn.tex",
    Ft = "rbxasset://textures/sky/sky512_ft.tex", Lf = "rbxasset://textures/sky/sky512_lf.tex",
    Rt = "rbxasset://textures/sky/sky512_rt.tex", Up = "rbxasset://textures/sky/sky512_up.tex",
}

local PRESETS = {
    night    = { set = NIGHT,   clock = 1,    stars = 800,  fog = 700,  tint = Color3.fromRGB(0, 0, 0),        ambient = Color3.fromRGB(12, 12, 20),   outdoor = Color3.fromRGB(20, 20, 32),   brightness = 1.0 },
    space    = { set = NIGHT,   clock = 0,    stars = 3000, fog = 6000, tint = Color3.fromRGB(0, 0, 0),        ambient = Color3.fromRGB(0, 0, 0),      outdoor = Color3.fromRGB(10, 10, 18),   brightness = 0.4 },
    sunset   = { set = NIGHT,   clock = 18.2, stars = 150,  fog = 1500, tint = Color3.fromRGB(60, 30, 24),     ambient = Color3.fromRGB(42, 22, 26),   outdoor = Color3.fromRGB(84, 46, 40),   brightness = 1.2 },
    classic  = { set = CLASSIC, clock = 14,   stars = 0,    fog = 6000, tint = Color3.fromRGB(140, 170, 200),  brightness = 2.0 },
    overcast = { set = CLASSIC, clock = 13,   stars = 0,    fog = 800,  tint = Color3.fromRGB(118, 122, 130),  ambient = Color3.fromRGB(70, 72, 78),   outdoor = Color3.fromRGB(92, 94, 100),  brightness = 1.4 },
    dusk     = { set = CLASSIC, clock = 17.6, stars = 60,   fog = 1800, tint = Color3.fromRGB(70, 55, 80),     ambient = Color3.fromRGB(45, 38, 55),   outdoor = Color3.fromRGB(70, 55, 80),   brightness = 1.1 },
    void     = { set = nil,     clock = 1,    stars = 0,    fog = 600,  tint = Color3.fromRGB(0, 0, 0),        ambient = Color3.fromRGB(0, 0, 0),      outdoor = Color3.fromRGB(0, 0, 0),      brightness = 0.6 },
    inferno  = { set = nil,     clock = 17,   stars = 0,    fog = 420,  tint = Color3.fromRGB(72, 14, 8),      ambient = Color3.fromRGB(44, 12, 8),    outdoor = Color3.fromRGB(62, 20, 12),   brightness = 1.2 },
    ice      = { set = nil,     clock = 10,   stars = 0,    fog = 520,  tint = Color3.fromRGB(150, 180, 205),  ambient = Color3.fromRGB(32, 42, 52),   outdoor = Color3.fromRGB(46, 62, 78),   brightness = 1.4 },
    matrix   = { set = nil,     clock = 2,    stars = 0,    fog = 460,  tint = Color3.fromRGB(6, 42, 12),      ambient = Color3.fromRGB(4, 18, 6),     outdoor = Color3.fromRGB(8, 30, 10),    brightness = 0.9 },
    blood    = { set = nil,     clock = 0,    stars = 0,    fog = 340,  tint = Color3.fromRGB(58, 6, 6),       ambient = Color3.fromRGB(30, 4, 4),     outdoor = Color3.fromRGB(44, 8, 8),     brightness = 0.8 },
}

local function saveLighting()
    if S.skySaved then return end
    S.skySaved = {
        sky = Lighting:FindFirstChildOfClass("Sky"),
        ambient = Lighting.Ambient,
        outdoor = Lighting.OutdoorAmbient,
        brightness = Lighting.Brightness,
        fogColor = Lighting.FogColor,
        fogStart = Lighting.FogStart,
        fogEnd = Lighting.FogEnd,
        clock = Lighting.ClockTime,
    }
end

local function restoreLighting()
    if S.ourSky then pcall(function() S.ourSky:Destroy() end) S.ourSky = nil end
    if not S.skySaved then return end
    local s = S.skySaved
    S.skySaved = nil
    if s.sky and s.sky.Parent == nil then pcall(function() s.sky.Parent = Lighting end) end
    pcall(function()
        Lighting.Ambient = s.ambient
        Lighting.OutdoorAmbient = s.outdoor
        Lighting.Brightness = s.brightness
        Lighting.FogColor = s.fogColor
        Lighting.FogStart = s.fogStart
        Lighting.FogEnd = s.fogEnd
        Lighting.ClockTime = s.clock
    end)
end

local function applySky(mode)
    local p = PRESETS[mode]
    S.skyMode = mode
    if not p then
        restoreLighting()
        return
    end
    saveLighting()
    if S.ourSky then pcall(function() S.ourSky:Destroy() end) S.ourSky = nil end
    local gameSky = Lighting:FindFirstChildOfClass("Sky")
    if gameSky and gameSky ~= S.skySaved.sky then pcall(function() gameSky.Parent = nil end) end
    if S.skySaved.sky then pcall(function() S.skySaved.sky.Parent = nil end) end

    S.skyStars = p.stars
    S.skyFog = p.fog
    S.skyClock = p.clock
    S.skyTint = p.tint
    S.skyAmbient = p.ambient or S.skySaved.ambient
    S.skyOutdoor = p.outdoor or S.skySaved.outdoor
    S.skyBrightness = p.brightness or S.skySaved.brightness

    if p.set then
        S.ourSky = Instance.new("Sky")
        S.ourSky.SkyboxBk = p.set.Bk
        S.ourSky.SkyboxDn = p.set.Dn
        S.ourSky.SkyboxFt = p.set.Ft
        S.ourSky.SkyboxLf = p.set.Lf
        S.ourSky.SkyboxRt = p.set.Rt
        S.ourSky.SkyboxUp = p.set.Up
        S.ourSky.StarCount = S.skyStars
        S.ourSky.CelestialBodiesShown = true
        S.ourSky.SunAngularSize = 11
        S.ourSky.MoonAngularSize = 14
        S.ourSky.Parent = Lighting
    end

    Lighting.ClockTime = S.skyClock
    Lighting.Ambient = S.skyAmbient
    Lighting.OutdoorAmbient = S.skyOutdoor
    Lighting.Brightness = S.skyBrightness
    Lighting.FogColor = S.skyTint
    Lighting.FogStart = 0
    Lighting.FogEnd = S.skyFog
end

local function syncSky()
    local p = PRESETS[S.skyMode]
    if not p then return end
    if p.set then
        if not S.ourSky or not S.ourSky.Parent then
            applySky(S.skyMode)
            return
        end
        if S.ourSky.StarCount ~= S.skyStars then S.ourSky.StarCount = S.skyStars end
    end
    if Lighting.FogEnd ~= S.skyFog then Lighting.FogEnd = S.skyFog end
    if Lighting.FogColor ~= S.skyTint then Lighting.FogColor = S.skyTint end
    if Lighting.Ambient ~= S.skyAmbient then Lighting.Ambient = S.skyAmbient end
end

track(Lighting.ChildAdded:Connect(function(d)
    if S.skyMode == "off" then return end
    if d:IsA("Sky") and d ~= S.ourSky then
        task.defer(function()
            if S.skyMode ~= "off" and d.Parent then pcall(function() d.Parent = nil end) end
        end)
    end
end))

-- ============================== частицы приземления ==============================

local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"
local FIRE  = "rbxasset://textures/particles/fire_main.dds"

local LAND_STYLES = {
    hearts   = { tex = "rbxassetid://5154579797", a = Color3.fromRGB(255, 105, 170), b = Color3.fromRGB(255, 210, 230), s1 = 1.0, s2 = 0.3,  sp = NumberRange.new(7, 14),  life = NumberRange.new(0.8, 1.3),  grav = -12, light = 0.5 },
    stars    = { tex = SPARK, a = Color3.fromRGB(255, 245, 170), b = Color3.fromRGB(255, 200, 80),  s1 = 0.85, s2 = 0.2, sp = NumberRange.new(9, 17),  life = NumberRange.new(0.5, 0.9),  grav = -18, light = 0.9 },
    sparks   = { tex = SPARK, a = ACCENT2, b = ACCENT, s1 = 0.6, s2 = 0.15, sp = NumberRange.new(11, 21), life = NumberRange.new(0.35, 0.7), grav = -22, light = 1 },
    smoke    = { tex = SMOKE, a = Color3.fromRGB(215, 215, 222), b = Color3.fromRGB(140, 140, 150), s1 = 1.3, s2 = 2.4, sp = NumberRange.new(3, 7),   life = NumberRange.new(0.9, 1.6),  grav = 3,   light = 0 },
    fire     = { tex = FIRE,  a = Color3.fromRGB(255, 195, 90), b = Color3.fromRGB(255, 80, 35),  s1 = 1.0, s2 = 0.2, sp = NumberRange.new(6, 13),  life = NumberRange.new(0.45, 0.9), grav = 16,  light = 1 },
    snow     = { tex = SPARK, a = Color3.fromRGB(255, 255, 255), b = Color3.fromRGB(195, 225, 255), s1 = 0.5, s2 = 0.22, sp = NumberRange.new(4, 9),  life = NumberRange.new(1.1, 1.9),  grav = -5,  light = 0.3 },
    confetti = { tex = SPARK, a = PINK, b = ACCENT, s1 = 0.55, s2 = 0.2, sp = NumberRange.new(12, 20), life = NumberRange.new(0.8, 1.4), grav = -16, light = 0.7 },
    bubbles  = { tex = SMOKE, a = Color3.fromRGB(140, 205, 255), b = Color3.fromRGB(210, 240, 255), s1 = 0.5, s2 = 0.9, sp = NumberRange.new(4, 9), life = NumberRange.new(1.0, 1.7), grav = 6, light = 0.4 },
    leaves   = { tex = SPARK, a = Color3.fromRGB(120, 200, 110), b = Color3.fromRGB(220, 190, 90), s1 = 0.7, s2 = 0.3, sp = NumberRange.new(5, 10), life = NumberRange.new(1.0, 1.8), grav = -7, light = 0.2 },
    glitch   = { tex = SPARK, a = Color3.fromRGB(120, 255, 220), b = Color3.fromRGB(200, 90, 255), s1 = 0.5, s2 = 0.1, sp = NumberRange.new(14, 24), life = NumberRange.new(0.25, 0.55), grav = 0, light = 1 },
    blood    = { tex = FIRE,  a = Color3.fromRGB(190, 20, 25), b = Color3.fromRGB(90, 5, 10), s1 = 0.75, s2 = 0.2, sp = NumberRange.new(8, 15), life = NumberRange.new(0.5, 0.95), grav = -20, light = 0.4 },
    gold     = { tex = SPARK, a = Color3.fromRGB(255, 225, 120), b = Color3.fromRGB(210, 150, 40), s1 = 0.7, s2 = 0.18, sp = NumberRange.new(10, 18), life = NumberRange.new(0.6, 1.0), grav = -14, light = 1 },
}

local LAND_LIST = {
    { t = "Выкл",     k = "off" },
    { t = "Сердечки", k = "hearts" },
    { t = "Звёзды",   k = "stars" },
    { t = "Искры",    k = "sparks" },
    { t = "Дым",      k = "smoke" },
    { t = "Огонь",    k = "fire" },
    { t = "Снег",     k = "snow" },
    { t = "Конфетти", k = "confetti" },
    { t = "Пузыри",   k = "bubbles" },
    { t = "Листья",   k = "leaves" },
    { t = "Глитч",    k = "glitch" },
    { t = "Кровь",    k = "blood" },
    { t = "Золото",   k = "gold" },
    { t = "Случайно", k = "random" },
}

local function pickLand()
    local k = S.landMode
    if k == "random" then
        local pool = {}
        for _, e in ipairs(LAND_LIST) do
            if e.k ~= "off" and e.k ~= "random" then table.insert(pool, e.k) end
        end
        return pool[math.random(#pool)]
    end
    return k
end

local function landBurst(pos)
    local key = pickLand()
    local st = LAND_STYLES[key]
    if not st then return end
    local holder = Instance.new("Part")
    holder.Name = "SleepLandFx"
    holder.Anchored = true
    holder.CanCollide = false
    holder.CanQuery = false
    holder.CanTouch = false
    holder.CastShadow = false
    holder.Transparency = 1
    holder.Size = Vector3.new(0.2, 0.2, 0.2)
    holder.CFrame = CFrame.new(pos + Vector3.new(0, 0.25, 0))
    holder:SetAttribute("SleepGrade", true)
    holder.Parent = WS

    local att = Instance.new("Attachment")
    att.Parent = holder

    local pe = Instance.new("ParticleEmitter")
    pe.Texture = st.tex
    pe.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, st.a),
        ColorSequenceKeypoint.new(1, st.b),
    })
    pe.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, st.s1),
        NumberSequenceKeypoint.new(0.6, st.s1 * 0.85),
        NumberSequenceKeypoint.new(1, st.s2),
    })
    pe.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.05),
        NumberSequenceKeypoint.new(0.7, 0.3),
        NumberSequenceKeypoint.new(1, 1),
    })
    pe.Speed = st.sp
    pe.Lifetime = st.life
    pe.SpreadAngle = Vector2.new(55, 55)
    pe.Acceleration = Vector3.new(0, st.grav, 0)
    pe.Drag = 2.2
    pe.Rotation = NumberRange.new(0, 360)
    pe.RotSpeed = NumberRange.new(-160, 160)
    pe.LightEmission = st.light
    pe.Rate = 0
    pe.Enabled = true
    pe:SetAttribute("SleepGrade", true)
    pe.Parent = att

    pe:Emit(math.max(1, math.floor(S.landCount or 14)))
    task.delay(2.6, function() pcall(function() holder:Destroy() end) end)
end

-- ============================== круги при приземлении ==============================

local CIRCLE_LIST = {
    { t = "Выкл",         k = "off" },
    { t = "Неон",         k = "neon" },
    { t = "Радуга",       k = "rainbow" },
    { t = "Сатанинский",  k = "satan" },
    { t = "Звезда",       k = "hex" },
    { t = "Руны",         k = "runes" },
    { t = "Пиксель",      k = "pixel" },
    { t = "Двойной",      k = "double" },
    { t = "Пульс",        k = "pulse" },
    { t = "Лёд",          k = "ice" },
    { t = "Огонь",        k = "fire" },
    { t = "Пустота",      k = "void" },
    { t = "Случайный",    k = "random" },
}

local function circleFx(pos, mode)
    if mode == "off" then return end
    if mode == "random" then
        local pool = {}
        for _, e in ipairs(CIRCLE_LIST) do
            if e.k ~= "off" and e.k ~= "random" then table.insert(pool, e.k) end
        end
        mode = pool[math.random(#pool)]
    end

    local folder = Instance.new("Folder")
    folder.Name = "SleepCircle"
    folder.Parent = WS
    local base = CFrame.new(pos + Vector3.new(0, 0.06, 0))
    local parts = {}
    local R = 3.6 * (S.circleSize or 1)

    local function seg(cf, size, color, glow, alpha)
        local p = Instance.new("Part")
        p.Anchored = true
        p.CanCollide = false
        p.CanQuery = false
        p.CanTouch = false
        p.CastShadow = false
        p.Material = glow and Enum.Material.ForceField or Enum.Material.Neon
        p.Color = color
        p.Size = size
        p.Transparency = alpha or 0
        p.CFrame = base * cf
        p.TopSurface = Enum.SurfaceType.Smooth
        p.BottomSurface = Enum.SurfaceType.Smooth
        p:SetAttribute("SleepGrade", true)
        p.Parent = folder
        table.insert(parts, { p = p, cf = cf, size = size, a = alpha or 0 })
    end

    local function ring(r, count, color, thick, lift, glow, alpha)
        for i = 0, count - 1 do
            local a = (i / count) * math.pi * 2
            local len = (2 * math.pi * r / count) * 1.25
            seg(CFrame.new(math.cos(a) * r, lift or 0, math.sin(a) * r) * CFrame.Angles(0, a + math.pi / 2, 0),
                Vector3.new(len, 0.05, thick or 0.09), color, glow, alpha)
        end
    end

    local function glowRing(r, count, color, thick, lift)
        for i = 0, count - 1 do
            local a = (i / count) * math.pi * 2
            local len = (2 * math.pi * r / count) * 1.6
            seg(CFrame.new(math.cos(a) * r, lift or 0, math.sin(a) * r) * CFrame.Angles(0, a + math.pi / 2, 0),
                Vector3.new(len, 0.05, (thick or 0.09) * 3.4), color, true, 0.55)
        end
    end

    local function star(points, r, skip, color, thick, lift)
        local verts = {}
        for i = 0, points - 1 do
            local a = -math.pi / 2 + (i / points) * math.pi * 2
            verts[i] = Vector3.new(math.cos(a) * r, lift or 0, math.sin(a) * r)
        end
        for i = 0, points - 1 do
            local a = verts[i]
            local b = verts[(i + skip) % points]
            local mid = (a + b) / 2
            local d = b - a
            seg(CFrame.new(mid) * CFrame.Angles(0, -math.atan2(d.Z, d.X), 0),
                Vector3.new(d.Magnitude, 0.05, thick or 0.09), color)
        end
    end

    local function runes(r, count, color)
        for i = 0, count - 1 do
            local a = (i / count) * math.pi * 2
            seg(CFrame.new(math.cos(a) * r, 0, math.sin(a) * r) * CFrame.Angles(0, a + math.pi / 2, 0),
                Vector3.new(0.09, 0.05, 0.44), color)
        end
    end

    local function beams(r, count, color, h)
        for i = 0, count - 1 do
            local a = (i / count) * math.pi * 2
            seg(CFrame.new(math.cos(a) * r, (h or 0.6) / 2, math.sin(a) * r) * CFrame.Angles(0, a + math.pi / 2, 0),
                Vector3.new(0.1, h or 0.6, 0.1), color, true, 0.45)
        end
    end

    if mode == "neon" then
        glowRing(R, 40, ACCENT, 0.1)
        ring(R, 44, Color3.fromRGB(220, 190, 255), 0.07)
        ring(R * 0.7, 30, ACCENT2, 0.06)
        beams(R * 0.7, 12, ACCENT, 0.9)
    elseif mode == "rainbow" then
        glowRing(R, 44, PINK, 0.1)
        for i = 0, 47 do
            local a = (i / 48) * math.pi * 2
            local len = (2 * math.pi * R / 48) * 1.25
            seg(CFrame.new(math.cos(a) * R, 0, math.sin(a) * R) * CFrame.Angles(0, a + math.pi / 2, 0),
                Vector3.new(len, 0.05, 0.08), Color3.fromHSV(i / 48, 0.85, 1))
        end
        ring(R * 0.68, 28, Color3.fromRGB(255, 255, 255), 0.05, 0, true, 0.4)
    elseif mode == "satan" then
        glowRing(R, 42, Color3.fromRGB(190, 20, 20), 0.12)
        ring(R, 46, Color3.fromRGB(255, 45, 40), 0.08)
        ring(R * 0.64, 30, Color3.fromRGB(120, 8, 8), 0.06)
        star(5, R * 0.9, 2, Color3.fromRGB(255, 70, 55), 0.09)
        star(5, R * 0.9, 2, Color3.fromRGB(255, 160, 140), 0.05, 0.03)
        runes(R * 1.14, 20, Color3.fromRGB(230, 40, 35))
        beams(R * 0.4, 8, Color3.fromRGB(255, 60, 40), 1.1)
        seg(CFrame.new(0, 0, 0), Vector3.new(0.16, 0.05, 0.16), Color3.fromRGB(255, 200, 180))
    elseif mode == "hex" then
        glowRing(R, 40, Color3.fromRGB(110, 170, 255), 0.1)
        ring(R, 44, Color3.fromRGB(160, 210, 255), 0.07)
        star(6, R * 0.86, 2, Color3.fromRGB(220, 240, 255), 0.08)
        star(6, R * 0.86, 3, Color3.fromRGB(120, 170, 255), 0.06, 0.02)
        ring(R * 0.3, 16, Color3.fromRGB(230, 245, 255), 0.05, 0, true, 0.4)
    elseif mode == "runes" then
        glowRing(R, 38, Color3.fromRGB(200, 210, 255), 0.09)
        ring(R, 42, Color3.fromRGB(245, 245, 255), 0.06)
        runes(R * 0.84, 24, Color3.fromRGB(220, 228, 255))
        runes(R * 0.58, 18, Color3.fromRGB(180, 190, 240))
        ring(R * 0.36, 20, Color3.fromRGB(150, 160, 220), 0.05, 0, true, 0.5)
    elseif mode == "pixel" then
        local step = 0.36
        local n = math.floor(R * 2 / step)
        for i = 0, n do
            local o = -R + i * step
            local c = Color3.fromRGB(120, 255, 150)
            seg(CFrame.new(o, 0, -R), Vector3.new(step * 1.1, 0.05, 0.11), c)
            seg(CFrame.new(o, 0, R), Vector3.new(step * 1.1, 0.05, 0.11), c)
            seg(CFrame.new(-R, 0, o), Vector3.new(0.11, 0.05, step * 1.1), c)
            seg(CFrame.new(R, 0, o), Vector3.new(0.11, 0.05, step * 1.1), c)
        end
        for i = 0, 15 do
            local a = (i / 16) * math.pi * 2
            seg(CFrame.new(math.cos(a) * R * 0.5, 0, math.sin(a) * R * 0.5) * CFrame.Angles(0, a, 0),
                Vector3.new(0.09, 0.05, R * 0.4), Color3.fromRGB(190, 255, 200), true, 0.5)
        end
    elseif mode == "double" then
        glowRing(R, 40, PINK, 0.11)
        ring(R, 44, Color3.fromRGB(255, 215, 240), 0.07)
        ring(R * 0.6, 28, PINK, 0.07)
        ring(R * 0.3, 18, Color3.fromRGB(255, 235, 250), 0.05, 0, true, 0.45)
        beams(R * 0.6, 10, Color3.fromRGB(255, 190, 230), 0.7)
    elseif mode == "pulse" then
        for k = 1, 4 do
            local r = R * (0.3 + k * 0.19)
            glowRing(r, 26 + k * 4, ACCENT, 0.07, (k - 1) * 0.02)
            ring(r, 28 + k * 4, Color3.fromRGB(210, 190, 255), 0.05, (k - 1) * 0.02)
        end
        beams(R * 0.35, 14, ACCENT2, 1.0)
    elseif mode == "ice" then
        glowRing(R, 40, Color3.fromRGB(140, 220, 255), 0.1)
        ring(R, 44, Color3.fromRGB(220, 245, 255), 0.07)
        for i = 0, 15 do
            local a = (i / 16) * math.pi * 2
            seg(CFrame.new(math.cos(a) * R * 0.52, 0, math.sin(a) * R * 0.52) * CFrame.Angles(0, a, 0),
                Vector3.new(0.08, 0.05, R * 0.46), Color3.fromRGB(235, 250, 255))
        end
        ring(R * 0.28, 16, Color3.fromRGB(255, 255, 255), 0.05, 0, true, 0.35)
    elseif mode == "fire" then
        glowRing(R, 42, Color3.fromRGB(255, 120, 40), 0.12)
        ring(R, 46, Color3.fromRGB(255, 175, 70), 0.07)
        ring(R * 0.68, 30, Color3.fromRGB(255, 60, 25), 0.06)
        for i = 0, 19 do
            local a = (i / 20) * math.pi * 2
            seg(CFrame.new(math.cos(a) * R * 0.86, 0, math.sin(a) * R * 0.86) * CFrame.Angles(0, a, 0),
                Vector3.new(0.09, 0.05, 0.55), Color3.fromRGB(255, 210, 120))
        end
        beams(R * 0.4, 10, Color3.fromRGB(255, 140, 50), 1.2)
    elseif mode == "void" then
        glowRing(R, 40, Color3.fromRGB(90, 60, 180), 0.14)
        ring(R, 44, Color3.fromRGB(30, 24, 45), 0.1)
        ring(R * 0.72, 26, Color3.fromRGB(150, 90, 255), 0.06)
        star(8, R * 0.9, 3, Color3.fromRGB(190, 130, 255), 0.06)
        beams(R * 0.45, 9, Color3.fromRGB(140, 80, 240), 1.0)
    end

    local light = Instance.new("PointLight")
    light.Brightness = 3
    light.Range = 16 * (S.circleSize or 1)
    light.Color = parts[1] and parts[1].p.Color or ACCENT
    light.Shadows = false
    local holder = Instance.new("Part")
    holder.Anchored = true
    holder.CanCollide = false
    holder.CanQuery = false
    holder.CanTouch = false
    holder.CastShadow = false
    holder.Transparency = 1
    holder.Size = Vector3.new(0.2, 0.2, 0.2)
    holder.CFrame = base
    holder:SetAttribute("SleepGrade", true)
    holder.Parent = folder
    light.Parent = holder

    task.spawn(function()
        local dur = 1.35
        local t0 = os.clock()
        while true do
            local e = (os.clock() - t0) / dur
            if e >= 1 then break end
            local grow = 1 - (1 - math.min(e / 0.42, 1)) ^ 3
            local s = 0.35 + 0.75 * grow
            local rot = CFrame.Angles(0, e * 1.9, 0)
            local fade = math.max(0, (e - 0.35) / 0.65) ^ 1.15
            light.Brightness = 3 * (1 - fade)
            for i = 1, #parts do
                local it = parts[i]
                it.p.Size = it.size * s
                it.p.Transparency = math.min(1, it.a + fade * (1 - it.a))
                it.p.CFrame = base * rot * it.cf
            end
            RunS.RenderStepped:Wait()
        end
        folder:Destroy()
    end)
end

-- ============================== трейл ==============================

local TRAIL_MODES = {
    neon    = { a = ACCENT, b = ACCENT2 },
    pink    = { a = PINK, b = Color3.fromRGB(255, 225, 240) },
    white   = { a = Color3.fromRGB(255, 255, 255), b = Color3.fromRGB(205, 215, 255) },
    fire    = { a = Color3.fromRGB(255, 150, 60), b = Color3.fromRGB(220, 40, 30) },
    ice     = { a = Color3.fromRGB(160, 230, 255), b = Color3.fromRGB(70, 140, 240) },
    toxic   = { a = Color3.fromRGB(170, 255, 90), b = Color3.fromRGB(40, 190, 110) },
    gold    = { a = Color3.fromRGB(255, 220, 110), b = Color3.fromRGB(200, 140, 30) },
    blood   = { a = Color3.fromRGB(210, 30, 35), b = Color3.fromRGB(90, 5, 10) },
    galaxy  = { a = Color3.fromRGB(150, 90, 255), b = Color3.fromRGB(40, 20, 90) },
    void    = { a = Color3.fromRGB(45, 35, 60), b = Color3.fromRGB(10, 8, 16) },
    candy   = { a = Color3.fromRGB(255, 170, 220), b = Color3.fromRGB(150, 220, 255) },
    lime    = { a = Color3.fromRGB(200, 255, 120), b = Color3.fromRGB(60, 200, 60) },
    sunset  = { a = Color3.fromRGB(255, 170, 80), b = Color3.fromRGB(190, 60, 160) },
    storm   = { a = Color3.fromRGB(190, 210, 235), b = Color3.fromRGB(60, 70, 100) },
    glitch  = { a = Color3.fromRGB(120, 255, 220), b = Color3.fromRGB(210, 90, 255) },
}

local TRAIL_LIST = {
    { t = "Неон",    k = "neon" },
    { t = "Розовый", k = "pink" },
    { t = "Радуга",  k = "rainbow" },
    { t = "Белый",   k = "white" },
    { t = "Огонь",   k = "fire" },
    { t = "Лёд",     k = "ice" },
    { t = "Токсик",  k = "toxic" },
    { t = "Золото",  k = "gold" },
    { t = "Кровь",   k = "blood" },
    { t = "Галактика", k = "galaxy" },
    { t = "Пустота", k = "void" },
    { t = "Конфета", k = "candy" },
    { t = "Лайм",    k = "lime" },
    { t = "Закат",   k = "sunset" },
    { t = "Гроза",   k = "storm" },
    { t = "Глитч",   k = "glitch" },
}

local function clearTrail()
    if S.trail then pcall(function() S.trail:Destroy() end) S.trail = nil end
    for _, a in ipairs(S.trailAtt) do
        if a and a.Parent then pcall(function() a:Destroy() end) end
    end
    table.clear(S.trailAtt)
end

local function paintTrail()
    local t = S.trail
    if not t or not t.Parent then return end
    if S.trailMode == "rainbow" then
        local c1 = Color3.fromHSV((os.clock() * 0.18) % 1, 0.75, 1)
        local c2 = Color3.fromHSV((os.clock() * 0.18 + 0.25) % 1, 0.75, 1)
        t.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, c1), ColorSequenceKeypoint.new(1, c2) })
    else
        local m = TRAIL_MODES[S.trailMode] or TRAIL_MODES.neon
        t.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, m.a),
            ColorSequenceKeypoint.new(1, m.b),
        })
    end
    t.WidthScale = NumberSequence.new({
        NumberSequenceKeypoint.new(0, S.trailWidth),
        NumberSequenceKeypoint.new(0.5, S.trailWidth * 0.65),
        NumberSequenceKeypoint.new(1, 0),
    })
    t.Lifetime = S.trailLife
end

local function applyTrail(on)
    S.trailOn = on
    clearTrail()
    if not on then return end
    local char = LP.Character
    local root = char and (char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart)
    if not root then return end

    local a0 = Instance.new("Attachment")
    a0.Name = "SleepTrailA0"
    a0.Position = Vector3.new(0, 0.75, 0.15)
    a0.Parent = root
    local a1 = Instance.new("Attachment")
    a1.Name = "SleepTrailA1"
    a1.Position = Vector3.new(0, -0.75, 0.15)
    a1.Parent = root
    S.trailAtt = { a0, a1 }

    local t = Instance.new("Trail")
    t.Name = "SleepTrail"
    t.Attachment0 = a0
    t.Attachment1 = a1
    t.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    t.TextureMode = Enum.TextureMode.Stretch
    t.FaceCamera = true
    t.LightEmission = 0.8
    t.MinLength = 0.12
    t.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.1),
        NumberSequenceKeypoint.new(0.7, 0.45),
        NumberSequenceKeypoint.new(1, 1),
    })
    t:SetAttribute("SleepGrade", true)
    t.Parent = root
    S.trail = t
    paintTrail()
end

track(RunS.RenderStepped:Connect(function()
    if not S.trailOn then return end
    if S.trailMode ~= "rainbow" then return end
    if not S.trail or not S.trail.Parent then return end
    S.trailRainbow = S.trailRainbow + 1
    if S.trailRainbow % 3 == 0 then pcall(paintTrail) end
end))

-- ============================== кольца и шапки над головой ==============================

local HEAD_LIST = {
    { t = "Выкл",      k = "off" },
    { t = "Радужное кольцо", k = "rainbow" },
    { t = "Неон-кольцо", k = "neon" },
    { t = "Гало",      k = "halo" },
    { t = "Корона",    k = "crown" },
    { t = "Двойное кольцо", k = "double" },
    { t = "Звёзды",    k = "stars" },
    { t = "Шипы",      k = "spikes" },
    { t = "Пустота",   k = "void" },
}

local HEAD = { mode = "off", folder = nil, parts = {}, spin = 0, conn = nil }

local function headClear()
    if HEAD.folder then pcall(function() HEAD.folder:Destroy() end) end
    HEAD.folder = nil
    table.clear(HEAD.parts)
end

local function headPart(size, color, mesh)
    local p = Instance.new("Part")
    p.Anchored = true
    p.CanCollide = false
    p.CanQuery = false
    p.CanTouch = false
    p.CastShadow = false
    p.Material = Enum.Material.Neon
    p.Color = color
    p.Size = size
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    if mesh then
        local sm = Instance.new("SpecialMesh", p)
        sm.MeshType = mesh
    end
    p:SetAttribute("SleepGrade", true)
    p.Parent = HEAD.folder
    table.insert(HEAD.parts, { p = p, size = size })
    return p
end

local function headBuild(mode)
    headClear()
    HEAD.mode = mode
    if mode == "off" then return end
    HEAD.folder = Instance.new("Folder")
    HEAD.folder.Name = "SleepHeadFx"
    HEAD.folder.Parent = WS

    local k = S.headSize or 1

    if mode == "rainbow" or mode == "neon" or mode == "double" or mode == "void" then
        local count = mode == "double" and 18 or 22
        for i = 0, count - 1 do
            local col
            if mode == "rainbow" then
                col = Color3.fromHSV(i / count, 0.85, 1)
            elseif mode == "void" then
                col = Color3.fromRGB(120, 70, 220)
            else
                col = ACCENT
            end
            headPart(Vector3.new(0.1 * k, 0.05 * k, 0.28 * k), col)
        end
        if mode == "double" then
            for i = 0, 14 do
                headPart(Vector3.new(0.08 * k, 0.05 * k, 0.2 * k), ACCENT2)
            end
        end
    elseif mode == "halo" then
        for i = 0, 26 do
            headPart(Vector3.new(0.09 * k, 0.05 * k, 0.24 * k), Color3.fromRGB(255, 225, 120))
        end
    elseif mode == "crown" then
        for i = 0, 15 do
            headPart(Vector3.new(0.11 * k, 0.07 * k, 0.2 * k), Color3.fromRGB(255, 200, 70))
        end
        for i = 0, 5 do
            local s = headPart(Vector3.new(0.11 * k, 0.34 * k, 0.11 * k), Color3.fromRGB(255, 240, 160), Enum.MeshType.Sphere)
            s:SetAttribute("Spike", true)
        end
    elseif mode == "stars" then
        for i = 0, 5 do
            headPart(Vector3.new(0.14 * k, 0.14 * k, 0.14 * k), Color3.fromHSV(i / 6, 0.8, 1), Enum.MeshType.Sphere)
        end
    elseif mode == "spikes" then
        for i = 0, 7 do
            headPart(Vector3.new(0.1 * k, 0.36 * k, 0.1 * k), ACCENT2, Enum.MeshType.Sphere)
        end
    end
end

local function headStep(dt)
    if HEAD.mode == "off" then return end
    if not HEAD.folder or not HEAD.folder.Parent then
        local m = HEAD.mode
        headBuild(m)
    end
    local head = resolveHead()
    if not head then return end

    HEAD.spin = HEAD.spin + dt * 1.4
    local bob = math.sin(os.clock() * 2.2) * 0.05
    local base = head.CFrame * CFrame.new(0, head.Size.Y * 0.72 + 0.5 + bob, 0) * CFrame.Angles(0, HEAD.spin, 0)
    local k = S.headSize or 1
    local n = #HEAD.parts
    for i = 1, n do
        local it = HEAD.parts[i]
        if it.p.Parent then
            if not it.p.Anchored then it.p.Anchored = true end
            local a = (i / n) * math.pi * 2
            local r = 0.5 * k
            local y = 0
            if HEAD.mode == "double" and i > 18 then
                r = 0.32 * k
                y = -0.16 * k
            elseif HEAD.mode == "stars" then
                y = math.sin(os.clock() * 2 + i) * 0.14 * k
            elseif HEAD.mode == "crown" and it.p:GetAttribute("Spike") then
                it.p.CFrame = base * CFrame.new(math.cos(a) * 0.44 * k, 0.16 * k, math.sin(a) * 0.44 * k)
                continue
            end
            it.p.CFrame = base * CFrame.new(math.cos(a) * r, y, math.sin(a) * r) * CFrame.Angles(0, a + math.pi / 2, 0)
        elseif HEAD.folder then
            it.p.Parent = HEAD.folder
        end
    end
end

local function setHead(mode)
    headBuild(mode)
    if mode ~= "off" and not HEAD.conn then
        HEAD.conn = RunS.RenderStepped:Connect(function(dt) pcall(headStep, dt) end)
        track(HEAD.conn)
    elseif mode == "off" and HEAD.conn then
        pcall(function() HEAD.conn:Disconnect() end)
        HEAD.conn = nil
    end
end

task.spawn(function()
    while true do
        task.wait(0.5)
        if HEAD.mode ~= "off" then
            if not HEAD.folder or not HEAD.folder.Parent then
                pcall(headBuild, HEAD.mode)
            elseif #HEAD.parts == 0 then
                pcall(headBuild, HEAD.mode)
            end
        end
    end
end)

-- ============================== виньетка ==============================

local function vigBuild()
    if S.vigFrame then return end
    local f = Instance.new("Frame")
    f.Name = "SleepVignette"
    f.Size = UDim2.fromScale(1, 1)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.ZIndex = 4
    f.Visible = false
    f.Parent = S.gui
    S.vigFrame = f
    table.clear(S.vigParts)

    local function band(name, size, pos, rot, main)
        local b = Instance.new("Frame")
        b.Name = name
        b.Size = size
        b.Position = pos
        b.BackgroundColor3 = S.vigColor
        b.BorderSizePixel = 0
        b.BackgroundTransparency = 0
        b.ZIndex = 4
        b.Parent = f
        local g = Instance.new("UIGradient")
        g.Rotation = rot
        g.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(0.45, 0.55),
            NumberSequenceKeypoint.new(1, 1),
        })
        g.Parent = b
        table.insert(S.vigParts, { f = b, main = main })
        return b
    end

    band("l", UDim2.fromScale(0.3, 1), UDim2.fromScale(0, 0), 0, true)
    band("r", UDim2.fromScale(0.3, 1), UDim2.fromScale(0.7, 0), 180, true)
    band("t", UDim2.fromScale(1, 0.16), UDim2.fromScale(0, 0), 90, false)
    band("b", UDim2.fromScale(1, 0.16), UDim2.fromScale(0, 0.84), 270, false)

    local haze = Instance.new("Frame")
    haze.Name = "haze"
    haze.Size = UDim2.fromScale(1, 1)
    haze.BackgroundColor3 = S.vigColor
    haze.BackgroundTransparency = 0.86
    haze.BorderSizePixel = 0
    haze.ZIndex = 3
    haze.Parent = f
    table.insert(S.vigParts, { f = haze, main = false, haze = true })
end

local function vigApply()
    if not S.vigFrame then return end
    for _, it in ipairs(S.vigParts) do
        if it.haze then
            it.f.BackgroundTransparency = 1 - S.vigPower * 0.18
            it.f.BackgroundColor3 = S.vigColor
        else
            it.f.BackgroundColor3 = S.vigColor
            it.f.BackgroundTransparency = 1 - S.vigPower * (it.main and 1 or 0.65)
        end
    end
end

local function setVig(on)
    S.vigOn = on
    vigBuild()
    if not S.vigFrame then return end
    if on then
        S.vigFrame.Visible = true
        vigApply()
    else
        S.vigFrame.Visible = false
    end
end

-- ============================== питомец ==============================

local DGS = 1.7

local DOG = {
    on = false, model = nil, folder = nil, parts = {},
    pos = Vector3.new(0, 0, 0), facing = 0, phase = 0, gait = 0,
    orbit = 0, headTurn = 0, headPitch = 0,
    idleT = 0, conn = nil, blinkT = 2, blinkPulse = 0, happy = 0.4,
}

local DC = {
    fur  = Color3.fromRGB(236, 233, 226),
    furD = Color3.fromRGB(200, 194, 184),
    dark = Color3.fromRGB(28, 26, 26),
    eye  = Color3.fromRGB(24, 22, 22),
    collar = Color3.fromRGB(212, 58, 62),
    gold = Color3.fromRGB(238, 196, 78),
    pink = Color3.fromRGB(240, 140, 160),
}

local function lerpAngle(a, b, t)
    local d = (b - a + math.pi) % (math.pi * 2) - math.pi
    return a + d * t
end

local function dogBuild()
    if DOG.model then return end
    local folder = WS:FindFirstChild("SleepDog")
    if not folder then
        folder = Instance.new("Folder")
        folder.Name = "SleepDog"
        folder.Parent = WS
    end
    DOG.folder = folder
    local m = Instance.new("Model")
    m.Name = "SleepDogModel"
    m.Parent = folder
    DOG.model = m
    table.clear(DOG.parts)

    local function add(name, size, color, wedge)
        local p = Instance.new(wedge and "WedgePart" or "Part")
        p.Name = name
        p.Size = size * DGS
        p.Color = color
        p.Material = Enum.Material.SmoothPlastic
        p.Anchored = true
        p.CanCollide = false
        p.CanQuery = false
        p.CanTouch = false
        p.CastShadow = true
        p.TopSurface = Enum.SurfaceType.Smooth
        p.BottomSurface = Enum.SurfaceType.Smooth
        p.Parent = m
        DOG.parts[name] = p
        return p
    end

    add("body", Vector3.new(0.62, 0.56, 1.2), DC.fur)
    add("chest", Vector3.new(0.58, 0.52, 0.36), DC.fur)
    add("rump", Vector3.new(0.56, 0.5, 0.32), DC.furD)
    add("head", Vector3.new(0.52, 0.5, 0.5), DC.fur)
    add("snout", Vector3.new(0.3, 0.24, 0.32), DC.furD)
    add("nose", Vector3.new(0.17, 0.13, 0.1), DC.dark)
    add("eyeL", Vector3.new(0.11, 0.11, 0.06), DC.eye)
    add("eyeR", Vector3.new(0.11, 0.11, 0.06), DC.eye)
    add("lidL", Vector3.new(0.14, 0.09, 0.07), DC.fur)
    add("lidR", Vector3.new(0.14, 0.09, 0.07), DC.fur)
    add("mouth", Vector3.new(0.19, 0.04, 0.06), DC.dark)
    add("tongue", Vector3.new(0.14, 0.04, 0.2), DC.pink)
    add("earL", Vector3.new(0.16, 0.24, 0.1), DC.furD, true)
    add("earR", Vector3.new(0.16, 0.24, 0.1), DC.furD, true)
    add("collar", Vector3.new(0.62, 0.13, 0.15), DC.collar)
    add("tag", Vector3.new(0.13, 0.13, 0.06), DC.gold)
    add("tail1", Vector3.new(0.15, 0.28, 0.15), DC.fur)
    add("tail2", Vector3.new(0.13, 0.24, 0.13), DC.fur)
    add("tail3", Vector3.new(0.11, 0.18, 0.11), DC.furD)
    for _, s in ipairs({ "L", "R" }) do
        add("legF" .. s, Vector3.new(0.16, 0.48, 0.16), DC.fur)
        add("pawF" .. s, Vector3.new(0.18, 0.1, 0.22), DC.furD)
        add("legB" .. s, Vector3.new(0.17, 0.46, 0.17), DC.fur)
        add("pawB" .. s, Vector3.new(0.19, 0.1, 0.23), DC.furD)
    end
end

local function dogPose()
    if not DOG.model then return end
    local base = CFrame.new(DOG.pos) * CFrame.Angles(0, DOG.facing, 0)
    local gait = DOG.gait
    local sw = math.sin(DOG.phase) * gait * 0.8
    local sw2 = math.cos(DOG.phase) * gait * 0.8
    local bob = math.abs(math.sin(DOG.phase * 2)) * gait * 0.05
    local breath = math.sin(os.clock() * 1.7) * 0.012
    local beg = 0

    local body = base * CFrame.new(0, (0.63 + bob + breath) * DGS, 0)
    local head = body * CFrame.new(0, 0.27 * DGS, 0.68 * DGS) * CFrame.Angles(-0.08 + DOG.headPitch, DOG.headTurn, 0)

    local function put(name, cf)
        local p = DOG.parts[name]
        if p then p.CFrame = cf end
    end

    put("body", body)
    put("chest", body * CFrame.new(0, 0.01 * DGS, 0.46 * DGS))
    put("rump", body * CFrame.new(0, 0.01 * DGS, -0.46 * DGS))
    put("collar", body * CFrame.new(0, 0.11 * DGS, 0.38 * DGS))
    put("tag", body * CFrame.new(0, -0.03 * DGS, 0.5 * DGS))
    put("head", head)
    put("snout", head * CFrame.new(0, -0.1 * DGS, 0.34 * DGS))
    put("nose", head * CFrame.new(0, -0.05 * DGS, 0.51 * DGS))
    put("mouth", head * CFrame.new(0, -0.19 * DGS, 0.42 * DGS))
    put("earL", head * CFrame.new(-0.17 * DGS, 0.28 * DGS, -0.02 * DGS) * CFrame.Angles(0, 0, 0.14))
    put("earR", head * CFrame.new(0.17 * DGS, 0.28 * DGS, -0.02 * DGS) * CFrame.Angles(0, 0, -0.14))

    local blink = DOG.blinkPulse > 0 and 1 or 0
    local lidDrop = (blink * 0.1 + DOG.happy * 0.05) * DGS
    put("eyeL", head * CFrame.new(-0.15 * DGS, 0.05 * DGS, 0.25 * DGS))
    put("eyeR", head * CFrame.new(0.15 * DGS, 0.05 * DGS, 0.25 * DGS))
    put("lidL", head * CFrame.new(-0.15 * DGS, (0.05 + 0.085) * DGS - lidDrop, 0.27 * DGS))
    put("lidR", head * CFrame.new(0.15 * DGS, (0.05 + 0.085) * DGS - lidDrop, 0.27 * DGS))

    local tongueOut = math.clamp(DOG.happy, 0, 1)
    local tongue = DOG.parts.tongue
    if tongue then
        tongue.Transparency = 1 - tongueOut * 0.85
        put("tongue", head * CFrame.new(0, -0.2 * DGS - tongueOut * 0.04, 0.46 * DGS + tongueOut * 0.07) * CFrame.Angles(0.4 * tongueOut, 0, 0))
    end

    local wag = math.sin(os.clock() * (5 + gait * 9)) * (0.32 + gait * 0.4)
    local t0 = body * CFrame.new(0, 0.14 * DGS, -0.55 * DGS) * CFrame.Angles(-1.0, wag, 0)
    put("tail1", t0 * CFrame.new(0, 0.13 * DGS, 0))
    put("tail2", t0 * CFrame.new(0, 0.28 * DGS, 0) * CFrame.Angles(wag * 0.4, 0, 0))
    put("tail3", t0 * CFrame.new(0, 0.41 * DGS, 0) * CFrame.Angles(wag * 0.7, 0, 0))

    local function leg(side, front, ang)
        local z = front and 0.36 * DGS or -0.36 * DGS
        local x = (side == "L") and -0.19 * DGS or 0.19 * DGS
        local pivot = body * CFrame.new(x, -0.27 * DGS, z)
        local a = ang + (front and sw or sw2)
        local cf = pivot * CFrame.Angles(a, 0, 0)
        put((front and "legF" or "legB") .. side, cf * CFrame.new(0, -0.24 * DGS, 0))
        put((front and "pawF" or "pawB") .. side, cf * CFrame.new(0, -0.48 * DGS, 0.02 * DGS))
    end

    leg("L", true, 0)
    leg("R", true, -1.15 * beg + math.sin(os.clock() * 9) * 0.14 * beg)
    leg("L", false, 0)
    leg("R", false, 0)
end

local function groundAt(from)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = { DOG.folder, LP.Character }
    local hit = WS:Raycast(from + Vector3.new(0, 5, 0), Vector3.new(0, -18, 0), params)
    if hit then return hit.Position.Y end
    return nil
end

local function dogStep(dt)
    if not DOG.on then return end
    if not DOG.model then dogBuild() end
    local char = LP.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local root = hum and hum.RootPart
    if not root then
        DOG.gait = DOG.gait * 0.92
        dogPose()
        return
    end

    DOG.blinkT = DOG.blinkT - dt
    if DOG.blinkT <= 0 then
        DOG.blinkT = 1.6 + math.random() * 3.8
        DOG.blinkPulse = 0.13
    end
    DOG.blinkPulse = math.max(0, DOG.blinkPulse - dt)

    local ppos = root.Position
    local moving = hum.MoveDirection.Magnitude > 0.1 or root.AssemblyLinearVelocity.Magnitude > 5
    if moving then DOG.idleT = 0 else DOG.idleT = DOG.idleT + dt end
    local idle = DOG.idleT > 1.6

    local target
    if idle then
        DOG.orbit = DOG.orbit + dt * 1.15
        local a = DOG.orbit
        target = ppos + Vector3.new(math.cos(a), 0, math.sin(a)) * 2.4
        local tan = Vector3.new(-math.sin(a), 0, math.cos(a))
        DOG.facing = lerpAngle(DOG.facing, math.atan2(tan.X, tan.Z), math.clamp(dt * 6, 0, 1))
    else
        local look = root.CFrame.LookVector
        local flatLook = Vector3.new(look.X, 0, look.Z)
        if flatLook.Magnitude < 0.05 then flatLook = Vector3.new(0, 0, 1) end
        target = ppos - flatLook.Unit * 3.2
    end

    local delta = target - DOG.pos
    local flat = Vector3.new(delta.X, 0, delta.Z)
    local dist = flat.Magnitude

    if dist > 9 or (ppos - DOG.pos).Magnitude > 40 then
        DOG.pos = Vector3.new(target.X, DOG.pos.Y, target.Z)
        DOG.gait = 0
    elseif dist > 0.5 then
        local dir = flat.Unit
        local spd = idle and 4.6 or math.min(34, 6 + dist * 2.2)
        DOG.pos = DOG.pos + dir * math.min(dist, spd * dt)
        if not idle then
            DOG.facing = lerpAngle(DOG.facing, math.atan2(dir.X, dir.Z), math.clamp(dt * 9, 0, 1))
        end
    end

    DOG.gait = DOG.gait + ((dist > 0.5 and 1 or 0) - DOG.gait) * math.clamp(dt * 6, 0, 1)
    DOG.phase = DOG.phase + dt * (4 + DOG.gait * 7)
    DOG.happy = 0.45 + math.sin(os.clock() * 0.9) * 0.35

    local lookTo = ppos - DOG.pos
    local ang = math.atan2(lookTo.X, lookTo.Z) - DOG.facing
    ang = (ang + math.pi) % (math.pi * 2) - math.pi
    DOG.headTurn = DOG.headTurn + (math.clamp(ang, -0.8, 0.8) - DOG.headTurn) * math.clamp(dt * 4, 0, 1)
    DOG.headPitch = DOG.headPitch + ((0.1 - DOG.headPitch)) * math.clamp(dt * 2, 0, 1)

    local gy = groundAt(root.Position) or groundAt(DOG.pos) or (root.Position.Y - root.Size.Y / 2)
    DOG.pos = Vector3.new(DOG.pos.X, gy + 0.02, DOG.pos.Z)

    dogPose()
end

local function setDog(on)
    DOG.on = on
    S.dogOn = on
    if on then
        dogBuild()
        local char = LP.Character
        local root = char and char:FindFirstChild("HumanoidRootPart")
        if root then
            DOG.pos = root.Position - root.CFrame.LookVector * 2.5
            DOG.facing = math.atan2(root.CFrame.LookVector.X, root.CFrame.LookVector.Z)
        end
        DOG.idleT, DOG.gait, DOG.orbit = 0, 0, 0
        pcall(dogPose)
        if not DOG.conn then
            DOG.conn = RunS.RenderStepped:Connect(function(dt) pcall(dogStep, dt) end)
            track(DOG.conn)
        end
    else
        if DOG.conn then pcall(function() DOG.conn:Disconnect() end) DOG.conn = nil end
        if DOG.folder then pcall(function() DOG.folder:Destroy() end) end
        DOG.folder, DOG.model = nil, nil
        table.clear(DOG.parts)
    end
end

-- ============================== fps ==============================

local function isEmitter(d)
    return d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail")
        or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles")
end

local function isLiteFx(d)
    return d:IsA("Light") or d:IsA("Highlight")
end

local function isAccFx(d)
    local p = d.Parent
    local depth = 0
    while p and depth < 4 do
        if p:GetAttribute(S.accAttr) then return true end
        p = p.Parent
        depth = depth + 1
    end
    return false
end

local function isOurFx(d)
    return isAccFx(d) or d:GetAttribute("SleepGrade") == true
end

local function capture()
    if S.orig.done then return end
    S.orig.done = true
    pcall(function() S.orig.quality = settings().Rendering.QualityLevel end)
    pcall(function() S.orig.mesh = settings().Rendering.MeshPartDetailLevel end)
    S.orig.shadows = Lighting.GlobalShadows
    S.orig.diffuse = Lighting.EnvironmentDiffuseScale
    S.orig.spec = Lighting.EnvironmentSpecularScale
    local t = WS:FindFirstChildOfClass("Terrain")
    if t then
        S.orig.wave = t.WaterWaveSize
        S.orig.refl = t.WaterReflectance
        S.orig.deco = t.Decoration
    end
    local at = Lighting:FindFirstChildOfClass("Atmosphere")
    if at then
        S.orig.atmDensity = at.Density
        S.orig.atmHaze = at.Haze
    end
end

local function killFx(d)
    if isOurFx(d) then return end
    if not d.Enabled then return end
    d.Enabled = false
    table.insert(S.killedFx, d)
end

local function setQuality(off)
    if off then
        capture()
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        pcall(function()
            local mdl = Enum.MeshPartDetailLevel
            if mdl and mdl.Level01 then
                settings().Rendering.MeshPartDetailLevel = mdl.Level01
            end
        end)
    else
        if not S.orig.done then return end
        pcall(function() settings().Rendering.QualityLevel = S.orig.quality or Enum.QualityLevel.Automatic end)
        pcall(function()
            local mdl = Enum.MeshPartDetailLevel
            if mdl and S.orig.mesh then
                settings().Rendering.MeshPartDetailLevel = S.orig.mesh
            end
        end)
    end
end

local function setShadows(off)
    if off then
        capture()
        Lighting.GlobalShadows = false
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
    else
        if not S.orig.done then return end
        Lighting.GlobalShadows = S.orig.shadows ~= false
        Lighting.EnvironmentDiffuseScale = S.orig.diffuse or 1
        Lighting.EnvironmentSpecularScale = S.orig.spec or 1
    end
end

local function setPostFx(off)
    if off then
        for _, d in ipairs(Lighting:GetChildren()) do
            if d:IsA("PostEffect") then killFx(d) end
        end
    else
        for i = 1, #S.killedFx do
            local d = S.killedFx[i]
            if d.Parent then pcall(function() d.Enabled = true end) end
        end
        table.clear(S.killedFx)
    end
end

local function setParticles(off)
    if off then
        capture()
        local n = 0
        for _, d in ipairs(WS:GetDescendants()) do
            if isEmitter(d) and d.Enabled and not isOurFx(d) then
                d.Enabled = false
                table.insert(S.killedParts, d)
                n = n + 1
                if n > 20000 then break end
            end
        end
        pcall(function()
            local t = WS:FindFirstChildOfClass("Terrain")
            if t then
                t.WaterWaveSize = 0
                t.WaterReflectance = 0
                t.Decoration = false
            end
        end)
    else
        for i = 1, #S.killedParts do
            local d = S.killedParts[i]
            if d.Parent then pcall(function() d.Enabled = true end) end
        end
        table.clear(S.killedParts)
        pcall(function()
            local t = WS:FindFirstChildOfClass("Terrain")
            if t then
                if S.orig.wave ~= nil then t.WaterWaveSize = S.orig.wave end
                if S.orig.refl ~= nil then t.WaterReflectance = S.orig.refl end
                if S.orig.deco ~= nil then t.Decoration = S.orig.deco end
            end
        end)
    end
end

local KEEP_MAT = {
    [Enum.Material.Neon] = true,
    [Enum.Material.Glass] = true,
    [Enum.Material.ForceField] = true,
    [Enum.Material.SmoothPlastic] = true,
}

local function flatPart(d)
    if not d:IsA("BasePart") then return end
    if d.CastShadow then
        d.CastShadow = false
        table.insert(S.killedShadow, d)
    end
    if not KEEP_MAT[d.Material] and S.matSaved[d] == nil then
        S.matSaved[d] = d.Material
        pcall(function() d.Material = Enum.Material.SmoothPlastic end)
    end
    if S.texOff then
        for _, c in ipairs(d:GetChildren()) do
            if c:IsA("Decal") or c:IsA("Texture") then
                if c:GetAttribute("SleepTex") == nil then
                    pcall(function() c:SetAttribute("SleepTex", c.Texture) end)
                end
                if c.Texture ~= "" then pcall(function() c.Texture = "" end) end
            end
        end
    end
end

local function flatTex(d)
    if not (d:IsA("Decal") or d:IsA("Texture")) then return end
    if d:GetAttribute("SleepTex") == nil then
        pcall(function() d:SetAttribute("SleepTex", d.Texture) end)
    end
    if d.Texture ~= "" then pcall(function() d.Texture = "" end) end
    table.insert(S.killedTex, d)
end

local function setTextures(off)
    if off then
        capture()
        for _, d in ipairs(WS:GetDescendants()) do
            if d:IsA("Decal") or d:IsA("Texture") then flatTex(d) end
        end
    else
        for i = 1, #S.killedTex do
            local d = S.killedTex[i]
            if d.Parent then
                local t = d:GetAttribute("SleepTex")
                if t then pcall(function() d.Texture = t end) end
            end
        end
        table.clear(S.killedTex)
    end
end

local function sweepParts()
    local t0 = os.clock()
    local n = 0
    for _, d in ipairs(WS:GetDescendants()) do
        if not S.boost then return end
        if d:IsA("BasePart") then
            flatPart(d)
        elseif isEmitter(d) then
            if d.Enabled and not isOurFx(d) then
                d.Enabled = false
                table.insert(S.killedParts, d)
            end
        elseif isLiteFx(d) then
            if d.Enabled and not isOurFx(d) then
                d.Enabled = false
                table.insert(S.killedFx, d)
            end
        elseif S.texOff and (d:IsA("Decal") or d:IsA("Texture")) then
            flatTex(d)
        end
        n = n + 1
        if n % 800 == 0 and os.clock() - t0 > 0.01 then
            task.wait()
            t0 = os.clock()
        end
    end
end

local function setCast(off)
    if off then
        capture()
        task.spawn(sweepParts)
    else
        for i = 1, #S.killedShadow do
            local d = S.killedShadow[i]
            if d.Parent then pcall(function() d.CastShadow = true end) end
        end
        table.clear(S.killedShadow)
        for d, m in pairs(S.matSaved) do
            if d.Parent then pcall(function() d.Material = m end) end
        end
        table.clear(S.matSaved)
    end
end

local lastFrameT = os.clock()

local function capStep()
    if not S.capOn then return end
    local target = 1 / math.max(S.cap or 240, 1)
    local now = os.clock()
    local remain = target - (now - lastFrameT)
    if remain > 0.0008 then
        local stop = now + remain
        while os.clock() < stop do end
    end
    lastFrameT = os.clock()
end

pcall(function()
    RunS:BindToRenderStep("SleepCap", Enum.RenderPriority.Last.Value, capStep)
end)

local function setCap(v)
    S.cap = v
    if setfpscap then
        pcall(setfpscap, S.capOn and v or 9999)
    else
        lastFrameT = os.clock()
    end
end

local function syncFps()
    S.capOn = S.boost
    setQuality(S.boost)
    setShadows(S.shadowsOff)
    setCast(S.boost)
    setPostFx(S.fxOff)
    setParticles(S.partsOff)
    setTextures(S.texOff)
    setCap(S.cap)
end

-- ============================== цветокоррекция ==============================

local function applyGrade()
    local cc = S.gradeFx
    if not cc or not cc.Parent then return end
    local g = S.gamma
    local b = S.bright + (g - 1) * 0.30
    local c = S.contrast - (g - 1) * 0.20
    pcall(function()
        cc.Brightness = math.clamp(b, -1, 1)
        cc.Contrast = math.clamp(c, -1, 1)
    end)
end

local function ensureGrade()
    if S.gradeFx and S.gradeFx.Parent then return end
    local cc = Instance.new("ColorCorrectionEffect")
    cc.Name = "SleepGrade"
    cc:SetAttribute("SleepGrade", true)
    cc.Parent = Lighting
    S.gradeFx = cc
    applyGrade()
end

track(WS.DescendantAdded:Connect(function(d)
    if not S.boost then return end
    if d:IsA("BasePart") then
        pcall(flatPart, d)
        return
    end
    if d:IsA("Decal") or d:IsA("Texture") then
        if S.texOff then pcall(flatTex, d) end
        return
    end
    if isLiteFx(d) and not isOurFx(d) then
        pcall(killFx, d)
        return
    end
    if S.partsOff and isEmitter(d) and not isOurFx(d) then pcall(killFx, d) end
end))

track(Lighting.ChildAdded:Connect(function(d)
    if not S.boost then return end
    if S.fxOff and d:IsA("PostEffect") and not isOurFx(d) then pcall(killFx, d) end
end))

task.spawn(function()
    while true do
        task.wait(0.4)
        if S.boost then
            for i = #S.killedParts, 1, -1 do
                local d = S.killedParts[i]
                if not d.Parent then
                    table.remove(S.killedParts, i)
                elseif d.Enabled then
                    pcall(function() d.Enabled = false end)
                end
            end
            for i = #S.killedFx, 1, -1 do
                local d = S.killedFx[i]
                if not d.Parent then
                    table.remove(S.killedFx, i)
                elseif d.Enabled then
                    pcall(function() d.Enabled = false end)
                end
            end
            for i = #S.killedShadow, 1, -1 do
                local d = S.killedShadow[i]
                if not d.Parent then
                    table.remove(S.killedShadow, i)
                elseif d.CastShadow then
                    pcall(function() d.CastShadow = false end)
                end
            end
        end
        if not S.gradeFx or not S.gradeFx.Parent then pcall(ensureGrade) end
    end
end)

-- ============================== фиксация ==============================

local function enforce()
    if not S.partsFolder or not S.partsFolder.Parent then pcall(getFolder) end
    local list = targets()
    local n = #list

    if n > 0 and (CONFIG.headless or CONFIG.korbloxRight) then
        for i = 1, n do
            local char = list[i]
            if CONFIG.headless then pcall(applyHeadless, char, true) end
            if CONFIG.korbloxRight then pcall(applyKorbloxRight, char, true) end
        end
    end

    if n > 0 then pcall(cleanupParts, list) end

    if S.accCurrent ~= 0 then
        if S.accState == "ready" then
            if not hasAcc() and os.clock() - S.accMountAt > 0.4 then
                S.accMountAt = os.clock()
                pcall(mountAcc)
            end
        elseif S.accState == "idle" and not S.accTemplate then
            loadAccAsync(S.accCurrent)
        elseif S.accState == "failed" and os.clock() - S.accFailAt > 3 then
            loadAccAsync(S.accCurrent)
        end
    end

    if S.jumpBoost then pcall(jumpStep) end

    pcall(applyFov)
    if S.skyMode ~= "off" then pcall(syncSky) end
end

pcall(function()
    RunS:BindToRenderStep("SleepEnforce", Enum.RenderPriority.Last.Value - 1, function(dt)
        if CONFIG.force then
            enforce()
        else
            S.enfAcc = S.enfAcc + dt
            if S.enfAcc >= 0.12 then
                S.enfAcc = 0
                enforce()
            end
        end
    end)
    S.bound = true
end)

if not S.bound then
    track(RunS.Heartbeat:Connect(function(dt)
        S.enfAcc = S.enfAcc + dt
        if S.enfAcc >= 0.12 then S.enfAcc = 0 enforce() end
    end))
end

-- ============================== слежение за персонажем ==============================

local function watchChar(char)
    if not char then return end
    if S.watched[char] then return end
    S.watched[char] = true

    S.cmTries[char] = nil
    S.charMode[char] = nil
    S.airJumps = 0
    S.accMountAt = 0
    S.accState = S.accTemplate and "ready" or "idle"
    S.accHead = nil
    S.accHeadAt = 0
    S.idleT = 0
    S.camS = nil

    enforce()
    for _, d in ipairs({ 0.2, 0.5, 0.9, 1.4, 2.2, 3.2 }) do
        task.delay(d, enforce)
    end

    if S.speedOn then
        task.delay(0.3, function()
            if S.speedOn then pcall(applySpeed, true) end
        end)
    end

    if S.jumpBoost then
        task.delay(0.35, function()
            if S.jumpBoost then pcall(applyJumpBoost, true) end
        end)
    end

    if S.trailOn then
        task.delay(0.5, function()
            if S.trailOn then pcall(applyTrail, true) end
        end)
    end

    if S.accCurrent ~= 0 and not S.accTemplate then
        task.delay(0.5, function()
            if S.accCurrent ~= 0 and not S.accTemplate and S.accState ~= "loading" then
                loadAccAsync(S.accCurrent)
            end
        end)
    end

    track(char.DescendantAdded:Connect(function(d)
        if d:IsA("BasePart") or d:IsA("Accessory") or d:IsA("Hat") or d:IsA("Decal") or d:IsA("CharacterMesh") then
            if d:IsA("BasePart") then
                hookPart(d)
                if CONFIG.noclip then pcall(noclipOne, d, true) end
                if S.boost then pcall(flatPart, d) end
            end
            task.defer(enforce)
        end
    end))

    track(char.ChildAdded:Connect(function(d)
        if not d:IsA("CharacterMesh") then return end
        if d.BodyPart ~= Enum.BodyPart.RightLeg then return end
        if not CONFIG.korbloxRight then return end
        if d.Name:match("^SleepKorblox") then return end
        pcall(function() d:Destroy() end)
        task.defer(enforce)
    end))

    track(char.ChildRemoved:Connect(function(d)
        if d.Name:match("^SleepKorblox") then
            task.defer(enforce)
        end
    end))

    track(char.AncestryChanged:Connect(function() task.defer(enforce) end))

    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        track(hum.ChildAdded:Connect(function() task.defer(enforce) end))
        track(hum:GetPropertyChangedSignal("RigType"):Connect(function() task.defer(enforce) end))
        track(hum:GetPropertyChangedSignal("Health"):Connect(function()
            if not S.godHealth or S.healthGuard then return end
            if hum.Health < hum.MaxHealth then
                S.healthGuard = true
                pcall(function() hum.Health = hum.MaxHealth end)
                S.healthGuard = false
            end
        end))
        track(hum.StateChanged:Connect(function(_, new)
            if new ~= Enum.HumanoidStateType.Landed then return end
            local root = hum.RootPart
            if not root then return end
            local p = root.Position - Vector3.new(0, root.Size.Y / 2, 0)
            if S.landMode ~= "off" then pcall(landBurst, p) end
            if S.circleMode ~= "off" then pcall(circleFx, p, S.circleMode) end
        end))
        track(hum.Died:Connect(function()
            for _, d in ipairs({ 0.2, 0.6, 1.2 }) do task.delay(d, enforce) end
        end))
    end
end

if LP.Character then watchChar(LP.Character) end
track(LP.CharacterAdded:Connect(watchChar))
track(LP.CharacterAppearanceLoaded:Connect(enforce))

S.lastChar = LP.Character
task.spawn(function()
    while true do
        task.wait(0.5)
        local c = myChar()
        if c and not S.watched[c] then watchChar(c) end
        if c and c ~= S.lastChar then
            S.lastChar = c
            watchChar(c)
        end
        if LP.Character and LP.Character ~= S.lastChar then
            S.lastChar = LP.Character
            watchChar(LP.Character)
        end
    end
end)

track(WS.ChildAdded:Connect(function(m)
    if not m:IsA("Model") then return end
    if m.Name == LP.Name or m.Name == LP.DisplayName then
        task.defer(function()
            if m:FindFirstChild("Head") and m:FindFirstChildOfClass("Humanoid") then
                watchChar(m)
            end
        end)
    end
end))

-- ============================== меню ==============================

local W_SHELL = 528
local H_SHELL = 336
local SIDE = 98

local function create(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local function corner(o, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = o
end

local function tween(o, props, t, style, dir)
    TweenS:Create(o, TweenInfo.new(t or 0.16, style or Enum.EasingStyle.Quart, dir or Enum.EasingDirection.Out), props):Play()
end

local function gradientStroke(o, a, b, thick)
    local s = Instance.new("UIStroke", o)
    s.Thickness = thick or 1
    s.Transparency = 0.25
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, a),
        ColorSequenceKeypoint.new(0.5, b),
        ColorSequenceKeypoint.new(1, a),
    })
    g.Parent = s
    return s, g
end

local function uiBurst(parent, col)
    for _ = 1, 7 do
        local ang = math.random() * math.pi * 2
        local dist = math.random(22, 56)
        local f = create("Frame", {
            Size = UDim2.fromOffset(math.random(3, 5), math.random(3, 5)),
            Position = UDim2.new(0.5, -2, 0.5, -2),
            BackgroundColor3 = col or PINK,
            BackgroundTransparency = 0.1,
            BorderSizePixel = 0,
            ZIndex = 26,
        }, parent)
        corner(f, 999)
        local sc = Instance.new("UIScale", f)
        tween(f, {
            Position = UDim2.new(0.5, math.cos(ang) * dist - 2, 0.5, math.sin(ang) * dist - 2),
            BackgroundTransparency = 1,
        }, 0.52, Enum.EasingStyle.Quint)
        tween(sc, { Scale = 0 }, 0.52, Enum.EasingStyle.Quint)
        task.delay(0.56, function() pcall(function() f:Destroy() end) end)
    end
end

local function ripple(parent)
    local r = create("Frame", {
        Size = UDim2.fromOffset(5, 5),
        Position = UDim2.new(0.5, -2, 0.5, -2),
        BackgroundColor3 = ACCENT,
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
        ZIndex = 20,
    }, parent)
    corner(r, 999)
    tween(r, {
        Size = UDim2.fromOffset(170, 170),
        Position = UDim2.new(0.5, -85, 0.5, -85),
        BackgroundTransparency = 1,
    }, 0.42)
    task.delay(0.46, function() pcall(function() r:Destroy() end) end)
    uiBurst(parent)
end

local function status(text, color)
    if not S.statusLabel then return end
    S.statusToken = S.statusToken + 1
    local token = S.statusToken
    S.statusLabel.Text = text
    S.statusLabel.TextColor3 = color or Color3.fromRGB(226, 160, 190)
    S.statusLabel.Position = UDim2.fromOffset(4, 1)
    tween(S.statusLabel, { TextTransparency = 0 }, 0.1)
    tween(S.statusLabel, { Position = UDim2.fromOffset(4, 0) }, 0.18)
    task.delay(1.8, function()
        if S.statusToken == token then tween(S.statusLabel, { TextTransparency = 1 }, 0.45) end
    end)
end

local function section(text)
    local f = create("Frame", {
        Size = UDim2.new(1, -2, 0, 14),
        BackgroundTransparency = 1,
        ZIndex = 7,
    }, S.panel)

    local l = create("TextLabel", {
        Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        TextColor3 = SUB,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = text,
    }, f)

    local line = create("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = STROKE,
        BorderSizePixel = 0,
    }, f)

    task.defer(function()
        local w = l.AbsoluteSize.X
        if w > 0 then
            line.Size = UDim2.new(1, -(w + 8), 0, 1)
            line.Position = UDim2.new(0, w + 5, 0.5, 0)
        end
    end)
end

local function row(text, default, cb, h)
    local r = create("Frame", {
        Size = UDim2.new(1, -2, 0, h or 32),
        BackgroundColor3 = ROW,
        BackgroundTransparency = 0.14,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 7,
    }, S.panel)
    corner(r, 9)
    local sc = Instance.new("UIScale", r)

    local sheen = create("Frame", {
        Size = UDim2.fromScale(0.32, 1),
        Position = UDim2.fromScale(-0.45, 0),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.93,
        BorderSizePixel = 0,
    }, r)

    create("TextLabel", {
        Size = UDim2.new(1, -64, 1, 0),
        Position = UDim2.fromOffset(11, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        TextColor3 = TEXT,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = text,
    }, r)

    local t = create("Frame", {
        Size = UDim2.fromOffset(42, 22),
        Position = UDim2.new(1, -52, 0.5, -11),
        BackgroundColor3 = OFF,
        BorderSizePixel = 0,
    }, r)
    corner(t, 999)
    if default then t.BackgroundColor3 = ACCENT end

    local kx = 3
    if default then kx = 23 end
    local k = create("Frame", {
        Size = UDim2.fromOffset(16, 16),
        Position = UDim2.fromOffset(kx, 3),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
    }, t)
    corner(k, 999)

    local state = default
    local function paint(v)
        tween(t, { BackgroundColor3 = v and ACCENT or OFF }, 0.13)
        local px = 3
        if v then px = 23 end
        tween(k, { Position = UDim2.fromOffset(px, 3) }, 0.22, Enum.EasingStyle.Back)
    end

    local btn = create("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
    }, r)
    btn.MouseButton1Click:Connect(function()
        state = not state
        paint(state)
        task.spawn(withSave(function() pcall(cb, state) end))
    end)
    btn.MouseButton1Down:Connect(function()
        ripple(r)
        tween(sc, { Scale = 0.98 }, 0.08)
    end)
    btn.MouseButton1Up:Connect(function() tween(sc, { Scale = 1.015 }, 0.15) end)
    btn.MouseEnter:Connect(function()
        tween(r, { BackgroundColor3 = ROW:Lerp(Color3.new(1, 1, 1), 0.09), BackgroundTransparency = 0 }, 0.12)
        tween(sc, { Scale = 1.012 }, 0.15)
        sheen.Position = UDim2.fromScale(-0.45, 0)
        tween(sheen, { Position = UDim2.fromScale(1.15, 0) }, 0.55, Enum.EasingStyle.Sine)
    end)
    btn.MouseLeave:Connect(function()
        tween(r, { BackgroundColor3 = ROW, BackgroundTransparency = 0.14 }, 0.14)
        tween(sc, { Scale = 1 }, 0.14)
    end)

    return function(v)
        state = v
        paint(v)
        task.spawn(withSave(function() pcall(cb, v) end))
    end
end

local function button(text, cb, highlight)
    local r = create("Frame", {
        Size = UDim2.new(1, -2, 0, 27),
        BackgroundColor3 = ROW,
        BackgroundTransparency = 0.14,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 7,
    }, S.panel)
    corner(r, 9)
    local sc = Instance.new("UIScale", r)

    local col = TEXT
    if highlight then col = ACCENT end

    local l = create("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamSemibold,
        TextSize = 11,
        TextColor3 = col,
        Text = text,
    }, r)

    local btn = create("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
    }, r)
    btn.MouseButton1Click:Connect(function()
        tween(l, { TextColor3 = OKC }, 0.09)
        task.delay(0.22, function() tween(l, { TextColor3 = col }, 0.18) end)
        task.spawn(withSave(function() pcall(cb) end))
    end)
    btn.MouseButton1Down:Connect(function()
        ripple(r)
        tween(sc, { Scale = 0.98 }, 0.08)
    end)
    btn.MouseButton1Up:Connect(function() tween(sc, { Scale = 1.015 }, 0.15) end)
    btn.MouseEnter:Connect(function()
        tween(r, { BackgroundColor3 = ROW:Lerp(Color3.new(1, 1, 1), 0.09), BackgroundTransparency = 0 }, 0.12)
        tween(sc, { Scale = 1.012 }, 0.15)
    end)
    btn.MouseLeave:Connect(function()
        tween(r, { BackgroundColor3 = ROW, BackgroundTransparency = 0.14 }, 0.14)
        tween(sc, { Scale = 1 }, 0.14)
    end)
    return l
end

local function chip(parent, text, cb)
    local b = create("TextButton", {
        BackgroundColor3 = ROW,
        BackgroundTransparency = 0.06,
        BorderSizePixel = 0,
        AutoButtonColor = false,
        ClipsDescendants = true,
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        TextColor3 = TEXT,
        Text = text,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 7,
    }, parent)
    corner(b, 7)
    local sc = Instance.new("UIScale", b)
    b.MouseButton1Click:Connect(function()
        tween(b, { BackgroundColor3 = ACCENT, TextColor3 = BG }, 0.09)
        task.delay(0.18, function() tween(b, { BackgroundColor3 = ROW, TextColor3 = TEXT }, 0.2) end)
        uiBurst(b)
        task.spawn(withSave(function() pcall(cb) end))
    end)
    b.MouseButton1Down:Connect(function() tween(sc, { Scale = 0.95 }, 0.07) end)
    b.MouseButton1Up:Connect(function() tween(sc, { Scale = 1.04 }, 0.13) end)
    b.MouseEnter:Connect(function()
        tween(b, { BackgroundColor3 = ROW:Lerp(Color3.new(1, 1, 1), 0.1), BackgroundTransparency = 0 }, 0.12)
        tween(sc, { Scale = 1.04 }, 0.13)
    end)
    b.MouseLeave:Connect(function()
        tween(b, { BackgroundColor3 = ROW, BackgroundTransparency = 0.06 }, 0.13)
        tween(sc, { Scale = 1 }, 0.13)
    end)
    return b
end

local function chipGrid(rows, cols)
    local f = create("Frame", {
        Size = UDim2.new(1, -2, 0, rows * 26),
        BackgroundTransparency = 1,
        ZIndex = 7,
    }, S.panel)
    local g = Instance.new("UIGridLayout", f)
    g.CellSize = UDim2.new(1 / cols, -3, 0, 22)
    g.CellPadding = UDim2.fromOffset(3, 3)
    return f
end

local function slider(text, min, max, default, cb, step, fmt)
    local r = create("Frame", {
        Size = UDim2.new(1, -2, 0, 38),
        BackgroundColor3 = ROW,
        BackgroundTransparency = 0.14,
        BorderSizePixel = 0,
        ZIndex = 7,
    }, S.panel)
    corner(r, 9)

    create("TextLabel", {
        Size = UDim2.new(1, -58, 0, 14),
        Position = UDim2.fromOffset(11, 5),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = TEXT,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = text,
    }, r)

    local v = create("TextLabel", {
        Size = UDim2.fromOffset(46, 14),
        Position = UDim2.new(1, -53, 0, 5),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = ACCENT,
        TextXAlignment = Enum.TextXAlignment.Right,
        Text = "",
    }, r)
    if fmt then v.Text = fmt(default) else v.Text = tostring(default) end

    local bar = create("Frame", {
        Size = UDim2.new(1, -22, 0, 4),
        Position = UDim2.fromOffset(11, 26),
        BackgroundColor3 = OFF,
        BorderSizePixel = 0,
    }, r)
    corner(bar, 999)

    local fill = create("Frame", {
        Size = UDim2.fromScale((default - min) / (max - min), 1),
        BackgroundColor3 = ACCENT,
        BorderSizePixel = 0,
    }, bar)
    corner(fill, 999)

    local knob = create("Frame", {
        Size = UDim2.fromOffset(9, 9),
        Position = UDim2.new((default - min) / (max - min), -4, 0.5, -4),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BorderSizePixel = 0,
    }, bar)
    corner(knob, 999)

    local drag = false
    local wrapped = withSave(function(val) pcall(cb, val) end)
    local function setX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        local raw = min + (max - min) * rel
        local val = math.floor(raw + 0.5)
        if step then val = math.floor(raw / step + 0.5) * step end
        if fmt then v.Text = fmt(val) else v.Text = tostring(val) end
        fill.Size = UDim2.fromScale(rel, 1)
        knob.Position = UDim2.new(rel, -4, 0.5, -4)
        wrapped(val)
    end
    track(bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag = true
            tween(knob, { Size = UDim2.fromOffset(12, 12), Position = UDim2.new(knob.Position.X.Scale, -6, 0.5, -6) }, 0.12)
            setX(i.Position.X)
        end
    end))
    track(UIS.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            setX(i.Position.X)
        end
    end))
    track(UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag = false
            tween(knob, { Size = UDim2.fromOffset(9, 9), Position = UDim2.new(knob.Position.X.Scale, -4, 0.5, -4) }, 0.12)
        end
    end))
    return function(v2)
        local rel = math.clamp((v2 - min) / (max - min), 0, 1)
        if fmt then v.Text = fmt(v2) else v.Text = tostring(v2) end
        fill.Size = UDim2.fromScale(rel, 1)
        knob.Position = UDim2.new(rel, -4, 0.5, -4)
    end
end

local function setOpen(force)
    if not S.shell then return end
    if force ~= nil then
        S.open = force
    else
        S.open = not S.open
    end
    if S.open then
        if S.mouseSaved == nil then
            S.mouseSaved = { icon = UIS.MouseIconEnabled, behavior = UIS.MouseBehavior }
        end
        S.shell.Visible = true
        pcall(function() UIS.MouseIconEnabled = true end)
        pcall(function() UIS.MouseBehavior = Enum.MouseBehavior.Default end)
        if S.shellScale then
            S.shellScale.Scale = 0.9
            tween(S.shellScale, { Scale = 1 }, 0.32, Enum.EasingStyle.Back)
        end
        uiBurst(S.shell, ACCENT)
    else
        if S.shellScale then tween(S.shellScale, { Scale = 0.94 }, 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.In) end
        task.delay(0.16, function() if not S.open and S.shell then S.shell.Visible = false end end)
        if S.mouseSaved then
            local m = S.mouseSaved
            S.mouseSaved = nil
            task.delay(0.05, function()
                pcall(function() UIS.MouseIconEnabled = m.icon end)
                pcall(function() UIS.MouseBehavior = m.behavior end)
            end)
        end
    end
end

local function setTab(id)
    S.activeTab = id
    for k, p in pairs(S.pages) do
        if k == id then
            p.Visible = true
            p.Position = UDim2.fromOffset(SIDE + 22, 108)
            tween(p, { Position = UDim2.fromOffset(SIDE + 22, 102) }, 0.18)
        else
            p.Visible = false
        end
    end
    for k, b in pairs(S.tabBtns) do
        if k == id then
            tween(b, { BackgroundColor3 = ACCENT, TextColor3 = Color3.fromRGB(20, 17, 30), BackgroundTransparency = 0 }, 0.13)
            local sc = b:FindFirstChildOfClass("UIScale")
            if sc then tween(sc, { Scale = 1.04 }, 0.2, Enum.EasingStyle.Back) end
        else
            tween(b, { BackgroundColor3 = ROW, TextColor3 = Color3.fromRGB(210, 205, 220), BackgroundTransparency = 0.08 }, 0.13)
            local sc = b:FindFirstChildOfClass("UIScale")
            if sc then tween(sc, { Scale = 1 }, 0.16) end
        end
    end
    for _, t in ipairs(TABS) do
        if t.id == id and S.categoryLabel then
            S.categoryLabel.Text = string.upper(t.label)
        end
    end
end

local function hudTone(v, good, mid)
    if v == nil then return SUB end
    if v >= good then return OKC end
    if v >= mid then return WARN end
    return BAD
end

local function setHud(on)
    S.hudOn = on
    if not S.hudFrame then return end
    if on then
        S.hudFrame.Visible = true
        S.hudFrame.BackgroundTransparency = 1
        tween(S.hudFrame, { BackgroundTransparency = 0.12 }, 0.2)
    else
        tween(S.hudFrame, { BackgroundTransparency = 1 }, 0.14)
        task.delay(0.15, function() if not S.hudOn and S.hudFrame then S.hudFrame.Visible = false end end)
    end
end

local function buildHud()
    local cam = WS.CurrentCamera
    local vp = Vector2.new(1280, 720)
    if cam then vp = cam.ViewportSize end

    S.hudFrame = create("Frame", {
        Size = UDim2.fromOffset(104, 46),
        BackgroundColor3 = BG,
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 5,
    }, S.gui)
    corner(S.hudFrame, 8)

    gradientStroke(S.hudFrame, ACCENT, ACCENT2, 1).Transparency = 0.3

    if S.hudPos then
        S.hudFrame.Position = UDim2.fromOffset(S.hudPos.X, S.hudPos.Y)
    else
        S.hudFrame.Position = UDim2.fromOffset(vp.X - 124, 66)
    end

    create("TextLabel", {
        Size = UDim2.new(1, -10, 0, 10),
        Position = UDim2.fromOffset(6, 3),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 7,
        TextColor3 = SUB,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "SLEEP STATS",
    }, S.hudFrame)

    local function line(y, label)
        create("TextLabel", {
            Size = UDim2.fromOffset(38, 13),
            Position = UDim2.fromOffset(7, y),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold,
            TextSize = 8,
            TextColor3 = SUB,
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = label,
        }, S.hudFrame)
        return create("TextLabel", {
            Size = UDim2.fromOffset(46, 13),
            Position = UDim2.new(1, -52, 0, y),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBlack,
            TextSize = 10,
            TextColor3 = TEXT,
            TextXAlignment = Enum.TextXAlignment.Right,
            Text = "--",
        }, S.hudFrame)
    end

    S.hudFps = line(14, "FPS")
    S.hudPing = line(27, "PING")

    local hudDrag = false
    local hudStart = nil
    local hudStartPos = nil
    S.hudFrame.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            hudDrag = true
            hudStart = i.Position
            hudStartPos = S.hudFrame.Position
        end
    end)
    track(UIS.InputChanged:Connect(function(i)
        if not hudDrag then return end
        if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
        local d = i.Position - hudStart
        local c2 = WS.CurrentCamera
        local size = Vector2.new(1280, 720)
        if c2 then size = c2.ViewportSize end
        local x = math.clamp(hudStartPos.X.Offset + d.X, 0, math.max(size.X - S.hudFrame.AbsoluteSize.X, 0))
        local y = math.clamp(hudStartPos.Y.Offset + d.Y, 0, math.max(size.Y - S.hudFrame.AbsoluteSize.Y, 0))
        S.hudFrame.Position = UDim2.fromOffset(x, y)
    end))
    track(UIS.InputEnded:Connect(function(i)
        if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
        if hudDrag then
            hudDrag = false
            S.hudPos = Vector2.new(S.hudFrame.Position.X.Offset, S.hudFrame.Position.Y.Offset)
            pcall(queueSave)
        end
    end))
end

local function hudLoop()
    local frames = 0
    track(RunS.RenderStepped:Connect(function() frames = frames + 1 end))
    local lastT = os.clock()
    while true do
        task.wait(0.5)
        local now = os.clock()
        local span = now - lastT
        lastT = now
        if S.hudOn and S.hudFps and S.hudPing then
            local fps = 0
            if span > 0 then fps = math.floor(frames / span + 0.5) end
            frames = 0
            local ping = nil
            local ok, v = pcall(function()
                return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
            end)
            if ok and type(v) == "number" then ping = math.floor(v + 0.5) end
            S.hudFps.Text = tostring(fps)
            S.hudFps.TextColor3 = hudTone(fps, 50, 28)
            if ping then
                S.hudPing.Text = tostring(ping)
                if ping <= 80 then
                    S.hudPing.TextColor3 = OKC
                elseif ping <= 160 then
                    S.hudPing.TextColor3 = WARN
                else
                    S.hudPing.TextColor3 = BAD
                end
            else
                S.hudPing.Text = "--"
                S.hudPing.TextColor3 = SUB
            end
        else
            frames = 0
        end
    end
end

local function spawnPetals(parent)
    S.petals = {}
    for _ = 1, 5 do
        local p = create("Frame", {
            Size = UDim2.fromOffset(4, 4),
            Position = UDim2.fromScale(math.random(), math.random()),
            BackgroundColor3 = PINK,
            BackgroundTransparency = 0.6,
            BorderSizePixel = 0,
            ZIndex = 3,
        }, parent)
        corner(p, 3)
        p.Rotation = math.random(0, 360)
        table.insert(S.petals, p)
        task.spawn(function()
            while p.Parent do
                local dur = math.random(65, 125) / 10
                tween(p, {
                    Position = UDim2.fromScale(
                        math.clamp(p.Position.X.Scale + (math.random() - 0.5) * 0.3, 0, 1),
                        -0.1
                    ),
                    Rotation = p.Rotation + math.random(-140, 140),
                }, dur, Enum.EasingStyle.Linear)
                task.wait(dur)
                if p.Parent then
                    p.Position = UDim2.fromScale(math.random(), 1.1)
                    p.BackgroundTransparency = 0.6
                end
            end
        end)
    end
end

local function build()
    S.gui = create("ScreenGui", {
        Name = "Sleepscript",
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 1000000,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    ENV.Sleepscript = S.gui
    if not stealthGui(S.gui) then
        local pg = LP:FindFirstChild("PlayerGui") or LP:WaitForChild("PlayerGui", 5)
        if pg then S.gui.Parent = pg end
    end

    pcall(ensureGrade)
    pcall(vigBuild)

    local tb = create("TextButton", {
        Size = UDim2.fromOffset(52, 20),
        Position = UDim2.fromOffset(16, 16),
        BackgroundColor3 = BG,
        BackgroundTransparency = 0.15,
        Text = "SLEEP",
        TextColor3 = TEXT,
        Font = Enum.Font.GothamBold,
        TextSize = 9,
        AutoButtonColor = false,
        ZIndex = 60,
    }, S.gui)
    corner(tb, 6)
    gradientStroke(tb, ACCENT, ACCENT2, 1)
    S.toggleBtn = tb

    local tbDrag = false
    local tbStart = nil
    local tbPos = nil
    local tbMoved = 0
    tb.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            tbDrag = true
            tbMoved = 0
            tbStart = i.Position
            tbPos = tb.Position
        end
    end)
    track(UIS.InputChanged:Connect(function(i)
        if not tbDrag then return end
        if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
        local d = i.Position - tbStart
        if d.Magnitude > tbMoved then tbMoved = d.Magnitude end
        local c2 = WS.CurrentCamera
        local size = Vector2.new(1280, 720)
        if c2 then size = c2.ViewportSize end
        local x = math.clamp(tbPos.X.Offset + d.X, 0, math.max(size.X - tb.AbsoluteSize.X, 0))
        local y = math.clamp(tbPos.Y.Offset + d.Y, 0, math.max(size.Y - tb.AbsoluteSize.Y, 0))
        tb.Position = UDim2.fromOffset(x, y)
    end))
    track(UIS.InputEnded:Connect(function(i)
        if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
        if not tbDrag then return end
        tbDrag = false
        if tbMoved < 5 then setOpen() end
    end))

    local shell = create("Frame", {
        Position = UDim2.new(0.5, -W_SHELL / 2, 0.5, -H_SHELL / 2),
        Size = UDim2.fromOffset(W_SHELL, H_SHELL),
        BackgroundColor3 = BG,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Visible = false,
        ZIndex = 1,
    }, S.gui)
    corner(shell, 12)
    S.shell = shell
    S.shellScale = Instance.new("UIScale", shell)

    local bgGrad = Instance.new("UIGradient")
    bgGrad.Rotation = 120
    bgGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(22, 18, 34)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(15, 14, 23)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 16, 32)),
    })
    bgGrad.Parent = shell

    local fx = create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 2,
    }, shell)
    S.fxLayer = fx
    spawnPetals(fx)

    local st, stg = gradientStroke(shell, ACCENT, Color3.fromRGB(220, 140, 200), 1.1)
    st.Transparency = 0.7

    task.spawn(function()
        local dir = 1
        while st.Parent do
            tween(stg, { Offset = Vector2.new(dir * 0.35, 0) }, 2.6, Enum.EasingStyle.Sine)
            task.wait(2.7)
            dir = -dir
        end
    end)

    local head = create("Frame", {
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundTransparency = 1,
        ZIndex = 8,
    }, shell)

    local dot = create("Frame", {
        Size = UDim2.fromOffset(8, 8),
        Position = UDim2.fromOffset(16, 18),
        BackgroundColor3 = PINK,
        BorderSizePixel = 0,
        ZIndex = 9,
    }, head)
    corner(dot, 999)
    local dotGlow = Instance.new("UIStroke", dot)
    dotGlow.Color = PINK
    dotGlow.Thickness = 2
    dotGlow.Transparency = 0.5
    task.spawn(function()
        while dot.Parent do
            tween(dotGlow, { Transparency = 0.85, Thickness = 5 }, 1.05, Enum.EasingStyle.Sine)
            task.wait(1.1)
            tween(dotGlow, { Transparency = 0.35, Thickness = 1.5 }, 1.05, Enum.EasingStyle.Sine)
            task.wait(1.1)
        end
    end)

    create("TextLabel", {
        Position = UDim2.fromOffset(30, 11),
        Size = UDim2.fromOffset(280, 24),
        BackgroundTransparency = 1,
        Text = "SLEEPSCRIPT",
        TextColor3 = TEXT,
        TextSize = 15,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 9,
    }, head)

    local close = create("TextButton", {
        Size = UDim2.fromOffset(26, 26),
        Position = UDim2.new(1, -36, 0, 9),
        BackgroundColor3 = ROW,
        BackgroundTransparency = 0.1,
        Text = "×",
        TextColor3 = TEXT,
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = false,
        ZIndex = 9,
    }, head)
    corner(close, 8)
    local csc = Instance.new("UIScale", close)
    close.MouseButton1Click:Connect(function() setOpen(false) end)
    close.MouseEnter:Connect(function()
        tween(close, { BackgroundColor3 = Color3.fromRGB(126, 42, 74), BackgroundTransparency = 0 }, 0.12)
        tween(csc, { Scale = 1.1 }, 0.14)
    end)
    close.MouseLeave:Connect(function()
        tween(close, { BackgroundColor3 = ROW, BackgroundTransparency = 0.1 }, 0.12)
        tween(csc, { Scale = 1 }, 0.14)
    end)

    local tabBar = create("Frame", {
        Position = UDim2.fromOffset(8, 48),
        Size = UDim2.new(0, SIDE - 16, 1, -92),
        BackgroundTransparency = 1,
        ZIndex = 8,
    }, shell)

    local tl = Instance.new("UIListLayout")
    tl.FillDirection = Enum.FillDirection.Vertical
    tl.Padding = UDim.new(0, 4)
    tl.SortOrder = Enum.SortOrder.LayoutOrder
    tl.Parent = tabBar

    create("Frame", {
        Position = UDim2.fromOffset(SIDE, 46),
        Size = UDim2.new(0, 1, 1, -62),
        BackgroundColor3 = Color3.fromRGB(120, 115, 145),
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
        ZIndex = 7,
    }, shell)

    create("Frame", {
        Position = UDim2.fromOffset(SIDE, 74),
        Size = UDim2.new(1, -(SIDE + 8), 0, 1),
        BackgroundColor3 = Color3.fromRGB(130, 125, 150),
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
        ZIndex = 7,
    }, shell)

    S.categoryLabel = create("TextLabel", {
        Position = UDim2.fromOffset(SIDE + 12, 78),
        Size = UDim2.new(1, -(SIDE + 24), 0, 16),
        BackgroundTransparency = 1,
        Text = "ВНЕШНОСТЬ",
        TextColor3 = Color3.fromRGB(200, 195, 215),
        TextSize = 10,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 7,
    }, shell)

    for i, t in ipairs(TABS) do
        local b = create("TextButton", {
            Name = t.id,
            Size = UDim2.new(1, 0, 0, 26),
            LayoutOrder = i,
            BackgroundColor3 = ROW,
            BackgroundTransparency = 0.08,
            Text = t.label,
            TextColor3 = Color3.fromRGB(210, 205, 220),
            TextSize = 10,
            Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Left,
            AutoButtonColor = false,
            ZIndex = 8,
        }, tabBar)
        corner(b, 7)
        local pad = Instance.new("UIPadding", b)
        pad.PaddingLeft = UDim.new(0, 10)
        local bsc = Instance.new("UIScale", b)
        S.tabBtns[t.id] = b
        b.MouseButton1Click:Connect(function()
            setTab(t.id)
            uiBurst(b, ACCENT2)
        end)
        b.MouseEnter:Connect(function()
            if S.activeTab ~= t.id then
                tween(b, { BackgroundColor3 = ROW:Lerp(Color3.new(1, 1, 1), 0.1), BackgroundTransparency = 0 }, 0.12)
            end
            tween(bsc, { Scale = 1.04 }, 0.13)
        end)
        b.MouseLeave:Connect(function()
            if S.activeTab ~= t.id then
                tween(b, { BackgroundColor3 = ROW, BackgroundTransparency = 0.08 }, 0.13)
                tween(bsc, { Scale = 1 }, 0.13)
            end
        end)

        local p = create("ScrollingFrame", {
            Size = UDim2.new(1, -(SIDE + 22), 1, -124),
            Position = UDim2.fromOffset(SIDE + 12, 102),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = ACCENT,
            ScrollBarImageTransparency = 0.35,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            Visible = false,
            ZIndex = 7,
        }, shell)
        local lay = Instance.new("UIListLayout", p)
        lay.Padding = UDim.new(0, 5)
        S.pages[t.id] = p
    end

    local foot = create("Frame", {
        Size = UDim2.new(1, -(SIDE + 22), 0, 12),
        Position = UDim2.new(0, SIDE + 12, 1, -16),
        BackgroundTransparency = 1,
        ZIndex = 8,
    }, shell)

    S.statusLabel = create("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 8,
        TextColor3 = Color3.fromRGB(236, 176, 200),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTransparency = 1,
        Text = "",
    }, foot)

    -- Внешка
    S.panel = S.pages.look
    section("ВНЕШКА")
    S.setHeadless = row("Headless", CONFIG.headless, function(v)
        CONFIG.headless = v
        if v and not CONFIG.force and S.setForce then S.setForce(true) end
        local list = targets()
        for i = 1, #list do pcall(applyHeadless, list[i], v) end
        if v then status("headless включён") else status("headless выключен") end
    end)
    S.setKorR = row("Korblox правая нога", CONFIG.korbloxRight, function(v)
        CONFIG.korbloxRight = v
        if v and not CONFIG.force and S.setForce then S.setForce(true) end
        local list = targets()
        for i = 1, #list do pcall(applyKorbloxRight, list[i], v) end
        if v then status("правая нога: korblox") else status("правая нога: обычная") end
    end)
    S.setForce = row("Жёсткая фиксация", CONFIG.force, function(v)
        CONFIG.force = v
        enforce()
        if v then status("фиксация: жёсткая") else status("фиксация: мягкая") end
    end, 30)

    -- Движение
    S.panel = S.pages.move
    section("ПРЫЖОК")
    S.setInf = row("Бесконечный прыжок", CONFIG.infJump, function(v)
        CONFIG.infJump = v
        S.airJumps = 0
        if v then status("прыжок: бесконечный") else status("прыжок: обычный") end
    end)
    S.visJump = slider("Прыжков в воздухе", -1, 10, CONFIG.jumpLimit, function(v)
        CONFIG.jumpLimit = v
        S.airJumps = 0
    end, 1, function(v)
        if v < 0 then return "inf" end
        if v == 0 then return "bhop" end
        return tostring(v)
    end)

    section("PIXEL SLIDE")
    S.setSlide = row("Pixel Slide (любая стена)", S.slideOn, function(v)
        S.slideOn = v
        if v then status("pixel slide включён") else status("pixel slide выключен") end
    end)
    S.visSlide = slider("Скорость по стене", -6, 8, S.slideVy, function(v)
        S.slideVy = v
        if v > 0 then status("по стене: вверх " .. tostring(v))
        elseif v == 0 then status("по стене: зависание")
        else status("по стене: вниз " .. tostring(-v)) end
    end, 1, function(v)
        if v > 0 then return "+" .. tostring(v) end
        if v == 0 then return "0" end
        return tostring(v)
    end)

    -- Камера
    S.panel = S.pages.cam
    section("КАМЕРА")
    S.visFov = slider("FOV", 40, 120, S.fovTarget, function(v)
        S.fovTarget = math.clamp(v, 40, 120)
        applyFov()
    end, 1)
    row("Плавность камеры", S.camSmoothOn, function(v)
        S.camSmoothOn = v
        S.camS = nil
        if v then status("плавность включена") else status("плавность выключена") end
    end)
    S.visSmooth = slider("Сила плавности", 0, 1, S.camSmooth, function(v)
        S.camSmooth = v
        if not S.camSmoothOn and v > 0 then
            S.camSmoothOn = true
        end
    end, 0.05, function(v) return string.format("%.2f", v) end)
    section("ТРЕТЬЕ ЛИЦО")
    S.setThird = row("Третье лицо (X)", S.thirdPerson, function(v)
        applyThirdPerson(v)
        if v then status("камера: третье лицо") else status("камера: обычная") end
    end)

    -- Небо
    S.panel = S.pages.sky
    section("НЕБО")
    local skyBox = chipGrid(6, 2)
    local SKY_LIST = {
        { t = "Выкл",     k = "off" },
        { t = "Ночь",     k = "night" },
        { t = "Космос",   k = "space" },
        { t = "Закат",    k = "sunset" },
        { t = "Сумерки",  k = "dusk" },
        { t = "Классика", k = "classic" },
        { t = "Пасмурно", k = "overcast" },
        { t = "Пустота",  k = "void" },
        { t = "Инферно",  k = "inferno" },
        { t = "Лёд",      k = "ice" },
        { t = "Матрица",  k = "matrix" },
        { t = "Кровь",    k = "blood" },
    }
    for _, sk in ipairs(SKY_LIST) do
        local key = sk.k
        chip(skyBox, sk.t, function()
            applySky(key)
            status("небо: " .. string.lower(sk.t))
        end)
    end

    -- Визуалы
    S.panel = S.pages.vis
    section("ВИНЬЕТКА")
    row("Затемнение по краям", S.vigOn, function(v)
        setVig(v)
        if v then status("виньетка включена") else status("виньетка выключена") end
    end)
    S.visVig = slider("Сила затемнения", 0.1, 1, S.vigPower, function(v)
        S.vigPower = v
        if not S.vigOn then setVig(true) end
        vigApply()
    end, 0.05, function(v) return string.format("%.2f", v) end)
    local vigBox = chipGrid(1, 4)
    local VIG_COLORS = {
        { t = "Чёрный",  c = Color3.fromRGB(0, 0, 0) },
        { t = "Серый",   c = Color3.fromRGB(90, 92, 100) },
        { t = "Белый",   c = Color3.fromRGB(235, 240, 255) },
        { t = "Фиолет",  c = Color3.fromRGB(60, 30, 110) },
    }
    for _, vc in ipairs(VIG_COLORS) do
        local col = vc.c
        chip(vigBox, vc.t, function()
            S.vigColor = col
            if not S.vigOn then setVig(true) end
            vigApply()
            status("края: " .. string.lower(vc.t))
        end)
    end

    section("ЧАСТИЦЫ ПРИЗЕМЛЕНИЯ")
    local landBox = chipGrid(7, 2)
    for _, lt in ipairs(LAND_LIST) do
        local key = lt.k
        chip(landBox, lt.t, function()
            S.landMode = key
            if key == "off" then
                status("частицы приземления: выкл")
            else
                status("частицы: " .. string.lower(lt.t))
            end
        end)
    end
    S.visLandN = slider("Количество частиц", 4, 40, S.landCount, function(v)
        S.landCount = v
    end, 1)

    section("КРУГ ПРИЗЕМЛЕНИЯ")
    local circBox = chipGrid(7, 2)
    for _, ct in ipairs(CIRCLE_LIST) do
        local key = ct.k
        chip(circBox, ct.t, function()
            S.circleMode = key
            if key == "off" then
                status("круг: выкл")
            else
                status("круг: " .. string.lower(ct.t))
            end
        end)
    end

    section("ТРЕЙЛ")
    row("Трейл за игроком", S.trailOn, function(v)
        applyTrail(v)
        if v then status("трейл включён") else status("трейл выключен") end
    end)
    local trBox = chipGrid(8, 2)
    for _, tr in ipairs(TRAIL_LIST) do
        local key = tr.k
        chip(trBox, tr.t, function()
            S.trailMode = key
            paintTrail()
            status("трейл: " .. string.lower(tr.t))
        end)
    end
    S.visTrailW = slider("Толщина трейла", 0.1, 3, S.trailWidth, function(v)
        S.trailWidth = v
        paintTrail()
    end, 0.1, function(v) return string.format("%.1f", v) end)
    S.visTrailL = slider("Длина трейла", 0.15, 1.2, S.trailLife, function(v)
        S.trailLife = v
        paintTrail()
    end, 0.05, function(v) return string.format("%.2f", v) end)

    section("НАД ГОЛОВОЙ")
    local headBox = chipGrid(5, 2)
    for _, ht in ipairs(HEAD_LIST) do
        local key = ht.k
        chip(headBox, ht.t, function()
            setHead(key)
            if key == "off" then
                status("над головой: выкл")
            else
                status("над головой: " .. string.lower(ht.t))
            end
        end)
    end
    S.visHeadSize = slider("Размер украшения", 0.6, 2, S.headSize, function(v)
        S.headSize = v
        if HEAD.mode ~= "off" then setHead(HEAD.mode) end
    end, 0.1, function(v) return string.format("%.1f", v) end)

    section("ПИТОМЕЦ")
    row("Собака-компаньон", S.dogOn, function(v)
        pcall(setDog, v)
        if v then status("пёс прибежал") else status("пёс убежал") end
    end)

    -- FPS
    S.panel = S.pages.fps
    section("FPS BOOST")
    S.setBoost = row("FPS Boost", S.boost, function(v)
        S.boost = v
        if v then
            S.shadowsOff = true
            S.fxOff = true
            S.partsOff = true
            S.texOff = true
        end
        if S.rowShadow then pcall(S.rowShadow, S.shadowsOff) end
        if S.rowFx then pcall(S.rowFx, S.fxOff) end
        if S.rowParts then pcall(S.rowParts, S.partsOff) end
        if S.rowTex then pcall(S.rowTex, S.texOff) end
        syncFps()
        if v then status("boost включён") else status("boost выключен") end
    end, 30)
    S.rowShadow = row("Тени off", S.shadowsOff, function(v)
        S.shadowsOff = v
        setShadows(v)
    end, 28)
    S.rowFx = row("Постэффекты и свет off", S.fxOff, function(v)
        S.fxOff = v
        setPostFx(v)
    end, 28)
    S.rowParts = row("Частицы off", S.partsOff, function(v)
        S.partsOff = v
        setParticles(v)
    end, 28)
    S.rowTex = row("Текстуры off", S.texOff, function(v)
        S.texOff = v
        setTextures(v)
    end, 28)
    S.visCap = slider("Лимит FPS", 30, 360, S.cap, function(v)
        setCap(v)
    end, 10)

    -- Прочее
    S.panel = S.pages.misc
    section("HUD")
    S.setHudRow = row("Счётчик FPS и пинга", S.hudOn, function(v)
        setHud(v)
        if v then status("HUD включён") else status("HUD выключен") end
    end)

    section("ПРОХОД")
    S.setNoClip = row("Noclip", CONFIG.noclip, function(v)
        CONFIG.noclip = v
        pcall(setNoClip, LP.Character or myChar(), v)
        if v then status("noclip включён") else status("noclip выключен") end
    end)

    section("СОХРАНЕНИЕ")
    button("Сохранить настройки", function()
        if saveNow() then
            status("настройки сохранены")
        else
            status("файлы недоступны", WARN)
        end
    end, true)
    button("Сбросить сохранение", function()
        if delfile then pcall(delfile, CFG_FILE) end
        S.cfg = nil
        status("сохранение удалено")
    end)

    setTab("look")
    buildHud()

    local drag = false
    local ds = nil
    local sp = nil
    head.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag = true
            ds = i.Position
            sp = shell.Position
        end
    end)
    track(UIS.InputChanged:Connect(function(i)
        if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = i.Position - ds
            shell.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
        end
    end))
    track(UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag = false
        end
    end))

    S.gui.Destroying:Connect(function()
        pcall(function() RunS:UnbindFromRenderStep("SleepEnforce") end)
        pcall(function() RunS:UnbindFromRenderStep("SleepSpeed") end)
        pcall(function() RunS:UnbindFromRenderStep("SleepDash") end)
        pcall(function() RunS:UnbindFromRenderStep("SleepSlide") end)
        pcall(function() RunS:UnbindFromRenderStep("SleepCap") end)
        pcall(function() RunS:UnbindFromRenderStep("SleepCamSmooth") end)
        pcall(function() CAS:UnbindAction("SleepDash") end)
        if S.jumpBoost then pcall(applyJumpBoost, false) end
        if S.mouseSaved then
            local m = S.mouseSaved
            S.mouseSaved = nil
            pcall(function() UIS.MouseIconEnabled = m.icon end)
            pcall(function() UIS.MouseBehavior = m.behavior end)
        end
        pcall(restoreNoclip)
        pcall(clearTrail)
        pcall(headClear)
        pcall(setDog, false)
        pcall(saveNow)
        if S.gradeFx then pcall(function() S.gradeFx:Destroy() end) end
        if S.partsFolder then
            for _, o in ipairs(S.partsFolder:GetChildren()) do pcall(function() o:Destroy() end) end
        end
    end)

    print("[Sleep] меню собрано")
end

local okBuild, buildErr = pcall(build)
if not okBuild then
    print("[Sleep] ОШИБКА СБОРКИ:", tostring(buildErr))
    showFatal("сборка меню:\n" .. tostring(buildErr))
end

if S.shell then
    task.defer(function() pcall(setOpen, true) end)
end

task.spawn(hudLoop)

task.spawn(function()
    while true do
        task.wait(0.5)
        if not S.accInfo then continue end
        if not hasAcc() then
            S.accInfo.Text = "шляпа: не надета · " .. tostring(S.accLast)
            S.accInfo.TextColor3 = SUB
            continue
        end
        local h = S.accHandle
        local head = S.accHead
        if not h or not h.Parent or not head or not head.Parent then
            S.accInfo.Text = "шляпа: потеряна, перевешиваю"
            S.accInfo.TextColor3 = WARN
            continue
        end
        local d = (h.Position - head.Position).Magnitude
        S.accInfo.Text = string.format("%s · %s · %.1f", tostring(S.accMode), head.Name, d)
        if d < 2 then
            S.accInfo.TextColor3 = OKC
        elseif d > 8 then
            S.accInfo.TextColor3 = BAD
        else
            S.accInfo.TextColor3 = WARN
        end
    end
end)

-- ============================== применение сохранения ==============================

local function applyCfg()
    local c = S.cfg
    if not c then return end

    if S.visOffset and type(c.accOffset) == "number" then
        S.accOffsetY = c.accOffset
        S.visOffset(c.accOffset)
    end
    if S.visAlpha and type(c.accAlpha) == "number" then
        S.accAlpha = c.accAlpha
        S.visAlpha(c.accAlpha)
    end
    if type(c.acc) == "number" and c.acc > 0 then pcall(setAcc, c.acc) end

    if S.visSpeed and type(c.speedVal) == "number" then
        S.speedVal = c.speedVal
        S.visSpeed(c.speedVal)
    end
    if type(c.speedMode) == "string" then S.speedMode = c.speedMode end
    if type(c.speedOn) == "boolean" and S.setSpeed then pcall(S.setSpeed, c.speedOn) end

    if type(c.jumpMul) == "number" then
        S.jumpMul = math.clamp(c.jumpMul, 1.2, 5)
        if S.visJumpMul then S.visJumpMul(math.floor(S.jumpMul * 10 + 0.5)) end
    end
    if S.visSlide and type(c.slideVy) == "number" then
        S.slideVy = math.clamp(c.slideVy, -6, 8)
        S.visSlide(S.slideVy)
    end

    if type(c.dashKey) == "string" then
        local k = Enum.KeyCode[c.dashKey]
        if k then S.dashKey = k end
    end
    if S.visDashDist and type(c.dashDist) == "number" then
        S.dashDist = c.dashDist
        S.visDashDist(c.dashDist)
    end
    if S.visDashCool and type(c.dashCool) == "number" then
        S.dashCool = c.dashCool
        S.visDashCool(c.dashCool)
    end

    if S.visJump and type(c.jumpLimit) == "number" then
        CONFIG.jumpLimit = c.jumpLimit
        S.visJump(c.jumpLimit)
    end
    if S.visFov and type(c.fov) == "number" then
        S.fovTarget = math.clamp(c.fov, 40, 120)
        S.visFov(S.fovTarget)
        pcall(applyFov)
    end

    if type(c.camSmooth) == "number" and S.visSmooth then
        S.camSmooth = c.camSmooth
        S.visSmooth(c.camSmooth)
    end
    if type(c.camSmoothOn) == "boolean" then S.camSmoothOn = c.camSmoothOn end

    if type(c.headless) == "boolean" and S.setHeadless then pcall(S.setHeadless, c.headless) end
    if type(c.korblox) == "boolean" and S.setKorR then pcall(S.setKorR, c.korblox) end
    if type(c.force) == "boolean" and S.setForce then pcall(S.setForce, c.force) end
    if type(c.infJump) == "boolean" and S.setInf then pcall(S.setInf, c.infJump) end
    if type(c.jumpBoost) == "boolean" and S.setJumpBoost then pcall(S.setJumpBoost, c.jumpBoost) end
    if type(c.slideOn) == "boolean" and S.setSlide then pcall(S.setSlide, c.slideOn) end
    if type(c.noclip) == "boolean" then
        CONFIG.noclip = c.noclip
        if S.setNoClip then pcall(S.setNoClip, c.noclip) end
        pcall(setNoClip, LP.Character or myChar(), c.noclip)
    end

    if type(c.landMode) == "string" then S.landMode = c.landMode end
    if type(c.landCount) == "number" and S.visLandN then
        S.landCount = c.landCount
        S.visLandN(c.landCount)
    end
    if type(c.circleMode) == "string" then S.circleMode = c.circleMode end

    if type(c.vigPower) == "number" and S.visVig then
        S.vigPower = c.vigPower
        S.visVig(c.vigPower)
    end
    if type(c.vigColor) == "table" and type(c.vigColor[1]) == "number" then
        S.vigColor = Color3.fromRGB(c.vigColor[1], c.vigColor[2], c.vigColor[3])
    end
    if c.vigOn == true then pcall(setVig, true) end

    if type(c.trailMode) == "string" then S.trailMode = c.trailMode end
    if type(c.trailWidth) == "number" and S.visTrailW then
        S.trailWidth = c.trailWidth
        S.visTrailW(c.trailWidth)
    end
    if type(c.trailLife) == "number" and S.visTrailL then
        S.trailLife = c.trailLife
        S.visTrailL(c.trailLife)
    end
    if c.trailOn == true then pcall(applyTrail, true) end

    if type(c.headMode) == "string" and c.headMode ~= "off" then
        pcall(setHead, c.headMode)
    end
    if type(c.headSize) == "number" and S.visHeadSize then
        S.headSize = c.headSize
        S.visHeadSize(c.headSize)
    end
    if c.dogOn == true then pcall(setDog, true) end

    if type(c.boost) == "boolean" and S.setBoost then
        pcall(S.setBoost, c.boost)
        if c.boost then
            if S.rowShadow then pcall(S.rowShadow, c.shadowsOff ~= false) end
            if S.rowFx then pcall(S.rowFx, c.fxOff ~= false) end
            if S.rowParts then pcall(S.rowParts, c.partsOff ~= false) end
            if S.rowTex then pcall(S.rowTex, c.texOff ~= false) end
        end
    end
    if type(c.cap) == "number" and S.visCap then
        S.visCap(c.cap)
        setCap(c.cap)
    end

    if type(c.sky) == "string" and c.sky ~= "off" then pcall(applySky, c.sky) end

    if S.setHudRow and c.hudOn == true then pcall(S.setHudRow, true) end
    if type(c.hudX) == "number" and type(c.hudY) == "number" then
        S.hudPos = Vector2.new(c.hudX, c.hudY)
        if S.hudFrame then S.hudFrame.Position = UDim2.fromOffset(c.hudX, c.hudY) end
    end

    if type(c.third) == "boolean" and c.third and S.setThird then pcall(S.setThird, true) end
end

if S.cfg then task.defer(function() pcall(applyCfg) end) end

track(UIS.InputBegan:Connect(function(input)
    local k = input.KeyCode
    if k == Enum.KeyCode.RightShift then
        setOpen()
        return
    end
    if UIS:GetFocusedTextBox() then return end
    if S.dashCapturing then return end
    if k == Enum.KeyCode.X then
        if S.setThird then
            S.setThird(not S.thirdPerson)
        else
            applyThirdPerson(not S.thirdPerson)
        end
    elseif k == Enum.KeyCode.H then
        if S.setHudRow then
            S.setHudRow(not S.hudOn)
        else
            setHud(not S.hudOn)
        end
    end
end))

pcall(getFolder)

task.wait(1.2)
pcall(enforce)

print("[Sleep] готово")

end, function(e)
    local tb = ""
    if debug and debug.traceback then
        pcall(function() tb = "\n" .. tostring(debug.traceback("", 2)) end)
    end
    return tostring(e) .. tb
end)

if not okTop then
    print("[Sleep] ОШИБКА:", errTop)
    pcall(showFatal, errTop)
end
