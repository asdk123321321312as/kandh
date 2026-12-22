-- Sleepscript

print("[Sleep] старт")

-- сюда можно вписать id картинки фона (декаль или картинка), например "rbxassetid://123456789"
local BG_IMAGE = "117438939102145"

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
        f.Size = UDim2.new(0, 520, 0, 170)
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

local genv = (type(getgenv) == "function" and getgenv) or function() return _G end
local ref = (type(cloneref) == "function" and cloneref) or function(s) return s end -- пизда

if genv().Sleepscript then pcall(function() genv().Sleepscript:Destroy() end) end
if genv().SleepConns then
    for _, c in ipairs(genv().SleepConns) do pcall(function() c:Disconnect() end) end
end
genv().SleepConns = {}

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

local ACCENT  = Color3.fromRGB(150, 122, 255)
local ACCENT2 = Color3.fromRGB(96, 220, 255)
local BG      = Color3.fromRGB(9, 9, 11)
local ROW     = Color3.fromRGB(38, 34, 50)
local OFF     = Color3.fromRGB(74, 70, 88)
local STROKE  = Color3.fromRGB(58, 54, 74)
local TEXT    = Color3.fromRGB(238, 238, 244)
local SUB     = Color3.fromRGB(148, 144, 164)
local OKC     = Color3.fromRGB(120, 220, 160)
local WARN    = Color3.fromRGB(240, 200, 90)
local BAD     = Color3.fromRGB(235, 95, 95)
local PINK    = Color3.fromRGB(236, 120, 160)

local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

local CONFIG = { korbloxRight = false, headless = false, force = false, infJump = false, jumpLimit = -1, noclip = false }

-- ============ ВСЁ СОСТОЯНИЕ В ОДНОЙ ТАБЛИЦЕ ============
local S = {
    accCurrent = 0, accOffsetY = 0, accAttr = "SleepHatPart", accLast = "не запускалось",
    accTemplate = nil, accState = "idle", accMountAt = 0, accFailAt = 0, accCache = {},
    accAlpha = 0, accGen = 0, accNode = nil, accHead = nil, accHandle = nil, accAtt = nil,
    accOffsetCF = nil, accInfo = nil,
    weldMode = false,
    hidingNow = false, origT = "SleepOrigT", partsFolder = nil,

    tailAttr = "SleepTail",

    noclipSaved = {}, noclipLock = false, touchAttr = "SleepOrigTouch",

    speedOn = false, speedVal = 32, speedMode = "both", speedSaved = nil, speedWrite = false,

    dashOn = false, dashKey = Enum.KeyCode.Q, dashDist = 14, dashCool = 0.6, dashCd = 0,
    dashActive = false, dashT = 0, dashDur = 0.16, dashSpeed = 0, dashLeft = 0, dashDir = nil,
    dashCapturing = false, dashKeyBtn = nil,

    auraOn = false, auraSize = 1, auraSpeed = 1, auraHue = 0, auraMode = "rainbow",
    auraTint = Color3.fromRGB(152, 132, 255), auraStyle = "ring",
    auraChar = nil, auraParts = nil, auraSpin = nil, auraRoot = nil,

    skyMode = "off", skyStars = 0, skyFog = 600, skyClock = 1, skyTint = Color3.fromRGB(0, 0, 0),
    skyAmbient = Color3.fromRGB(0, 0, 0), skyOutdoor = Color3.fromRGB(0, 0, 0), skyBrightness = 1,
    skySaved = nil, ourSky = nil,

    boost = false, shadowsOff = false, fxOff = false, partsOff = false, cap = 240, capOn = false,
    orig = {}, killedFx = {}, killedParts = {}, killedShadow = {},
    matSaved = setmetatable({}, { __mode = "k" }),

    gradeFx = nil, bright = 0, contrast = 0, gamma = 1,

    protectParts = false, godHealth = false, healthGuard = false,

    hudOn = false, hudFrame = nil, hudFps = nil, hudPing = nil, hudPos = nil,

    bgOn = true, bgSpeed = 1, bgImage = BG_IMAGE, bgWrap = nil, bgImg = nil,

    gui = nil, panel = nil, shell = nil, open = false, pages = {}, tabBtns = {}, activeTab = nil,
    statusLabel = nil, statusToken = 0, shellScale = nil,

    setHeadless = nil, setKorR = nil, setForce = nil, setBoost = nil, setInf = nil,
    setAura = nil, setNoClip = nil, setHudRow = nil, setThird = nil, setSpeed = nil, setDash = nil,

    visOffset = nil, visAlpha = nil, visSpeed = nil, visDashDist = nil, visDashCool = nil,
    visJump = nil, visFov = nil, visBgSpeed = nil,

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

local AURA_COLORS = {
    { name = "Радуга",  mode = "rainbow" },
    { name = "Фиолет",  color = Color3.fromRGB(152, 132, 255) },
    { name = "Индиго",  color = Color3.fromRGB(96, 92, 220) },
    { name = "Лиловый", color = Color3.fromRGB(196, 130, 255) },
    { name = "Магента", color = Color3.fromRGB(255, 60, 190) },
    { name = "Розовый", color = Color3.fromRGB(255, 140, 200) },
    { name = "Красный", color = Color3.fromRGB(255, 60, 60) },
    { name = "Коралл",  color = Color3.fromRGB(255, 120, 100) },
    { name = "Оранж",   color = Color3.fromRGB(255, 145, 40) },
    { name = "Янтарь",  color = Color3.fromRGB(255, 180, 70) },
    { name = "Золото",  color = Color3.fromRGB(255, 210, 70) },
    { name = "Лайм",    color = Color3.fromRGB(175, 255, 70) },
    { name = "Зелёный", color = Color3.fromRGB(60, 230, 110) },
    { name = "Изумруд", color = Color3.fromRGB(40, 220, 160) },
    { name = "Мята",    color = Color3.fromRGB(120, 255, 200) },
    { name = "Циан",    color = Color3.fromRGB(70, 230, 255) },
    { name = "Бирюза",  color = Color3.fromRGB(60, 200, 210) },
    { name = "Небо",    color = Color3.fromRGB(110, 175, 255) },
    { name = "Синий",   color = Color3.fromRGB(60, 110, 255) },
    { name = "Лаванда", color = Color3.fromRGB(190, 170, 255) },
    { name = "Белый",   color = Color3.fromRGB(255, 255, 255) },
    { name = "Пепел",   color = Color3.fromRGB(190, 190, 205) },
}

local TABS = {
    { id = "look", label = "Внешка" },
    { id = "head", label = "Голова" },
    { id = "move", label = "Движение" },
    { id = "cam",  label = "Камера" },
    { id = "sky",  label = "Небо" },
    { id = "fps",  label = "FPS" },
    { id = "misc", label = "Прочее" },
}

if setthreadidentity then pcall(setthreadidentity, 7) end

local function track(c) table.insert(genv().SleepConns, c) return c end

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
        dashOn = S.dashOn,
        dashKey = S.dashKey.Name,
        dashDist = S.dashDist,
        dashCool = S.dashCool,
        sky = S.skyMode,
        boost = S.boost,
        shadowsOff = S.shadowsOff,
        fxOff = S.fxOff,
        partsOff = S.partsOff,
        cap = S.cap,
        fov = S.fovTarget,
        third = S.thirdPerson,
        hudOn = S.hudOn,
        hudX = S.hudPos and S.hudPos.X or nil,
        hudY = S.hudPos and S.hudPos.Y or nil,
        bgOn = S.bgOn,
        bgSpeed = S.bgSpeed,
        bgImage = S.bgImage,
        protect = S.protectParts,
        godHealth = S.godHealth,
    }
    local ok, data = pcall(function() return game:GetService("HttpService"):JSONEncode(c) end)
    if not ok or not data then return false end
    local wrote = pcall(function()
        if isfolder and makefolder and not isfolder(CFG_DIR) then makefolder(CFG_DIR) end
        writefile(CFG_FILE, data)
    end)
    return wrote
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

if S.cfg then
    if type(S.cfg.bgImage) == "string" then S.bgImage = S.cfg.bgImage end
    if type(S.cfg.bgSpeed) == "number" then S.bgSpeed = S.cfg.bgSpeed end
end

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
    if os.clock() - S.scanAt > 0.3 then refreshScan() end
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
    if os.clock() - S.scanAt > 0.3 then refreshScan() end
    for _, m in ipairs(S.scanCache) do
        if m.Parent and m:FindFirstChild("Head") then return m end
    end
    local cam = WS.CurrentCamera
    local subj = cam and cam.CameraSubject
    if subj and subj.Parent and subj.Parent:FindFirstChild("Head") then return subj.Parent end
    return nil
end

-- голова ищется жёстко: напрямую, по имени, затем через сустав Neck.
-- HumanoidRootPart НЕ используется, иначе шляпа висит на корпусе и не крутится
local function headPartOf(char)
    if not char then return nil end
    local h = char:FindFirstChild("Head")
    if h then
        if h:IsA("BasePart") then return h end
        local inner = h:FindFirstChildWhichIsA("BasePart", true)
        if inner then return inner end
    end
    for _, d in ipairs(char:GetDescendants()) do
        if d:IsA("BasePart") and d.Name:lower() == "head" then return d end
    end
    local neck = char:FindFirstChild("Neck")
    if neck and neck:IsA("Motor6D") and neck.Part1 and neck.Part1:IsA("BasePart") then
        return neck.Part1
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        local n = hum:FindFirstChild("Neck")
        if n and n:IsA("Motor6D") and n.Part1 and n.Part1:IsA("BasePart") then return n.Part1 end
    end
    return nil
end

-- ============================== аксессуары ==============================

local function hasAcc()
    return S.accNode ~= nil and S.accNode.Parent ~= nil
end

local function clearAcc()
    if S.accNode then pcall(function() S.accNode:Destroy() end) end
    S.accNode, S.accHead, S.accHandle, S.accAtt, S.accOffsetCF = nil, nil, nil, nil, nil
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

local mountAcc -- forward decl (важно: используется ниже в loadAccAsync)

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
    p.CastShadow = true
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

local function accBaseOffset(head)
    return CFrame.new(0, head.Size.Y * 0.5 + S.accOffsetY, 0)
end

-- настоящая приварка: Part0 = голова, C0 = смещение
local function accWeldOf(handle)
    if not handle then return nil end
    return handle:FindFirstChild("SleepAccWeld")
end

local function weldAcc(handle, head, offset)
    local old = accWeldOf(handle)
    if old then pcall(function() old:Destroy() end) end
    local w = Instance.new("Weld")
    w.Name = "SleepAccWeld"
    w.Part0 = head
    w.Part1 = handle
    w.C0 = offset
    w.C1 = CFrame.new()
    w.Parent = handle
    handle.Anchored = false
    return w
end

local function rebindAcc()
    local char = LP.Character or myChar()
    local head = headPartOf(char)
    local handle = S.accHandle
    if not head or not handle or not handle.Parent then return end
    S.accHead = head
    S.accOffsetCF = accBaseOffset(head)
    handle.CFrame = head.CFrame * S.accOffsetCF
    pcall(weldAcc, handle, head, S.accOffsetCF)
end

local function syncAccPose()
    if not hasAcc() then return end
    local handle = S.accHandle
    if not handle or not handle.Parent then return end
    local head = headPartOf(LP.Character or myChar())
    if not head then return end
    if head ~= S.accHead or not S.accOffsetCF then
        rebindAcc()
        return
    end
    local w = accWeldOf(handle)
    if not w or w.Part0 ~= head then
        handle.CFrame = head.CFrame * S.accOffsetCF
        pcall(weldAcc, handle, head, S.accOffsetCF)
    else
        if w.C0 ~= S.accOffsetCF then pcall(function() w.C0 = S.accOffsetCF end) end
        if handle.Anchored then handle.Anchored = false end
    end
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
    local tpl = S.accTemplate
    local src = handleFrom(tpl)
    if not src then S.accState = "failed" S.accFailAt = os.clock() return end

    local acc = Instance.new("Accessory")
    acc.Name = "SleepHat"
    acc.Archivable = true
    acc:SetAttribute(S.accAttr, true)

    local handle = src:Clone()
    handle.Name = "Handle"
    handle.Archivable = true
    handle:SetAttribute(S.accAttr, true)
    prepPart(handle)
    handle.Transparency = 0
    handle.Parent = acc

    local parts = { handle }
    for _, d in ipairs(tpl:GetDescendants()) do
        if d:IsA("BasePart") and d ~= src then
            local c = d:Clone()
            c.Archivable = true
            c:SetAttribute(S.accAttr, true)
            prepPart(c)
            c.Parent = acc
            table.insert(parts, c)
        end
    end

    stripJoints(acc)
    for i = 2, #parts do
        local w = Instance.new("WeldConstraint")
        w.Part0 = handle
        w.Part1 = parts[i]
        w.Parent = parts[i]
    end

    if #parts == 1 then
        local biggest = math.max(handle.Size.X, handle.Size.Y, handle.Size.Z)
        if biggest < 0.25 then handle.Size = handle.Size * (0.6 / math.max(biggest, 0.01)) end
    end

    S.accHead = head
    S.accHandle = handle
    S.accAtt = hatAttachment(handle)
    S.accNode = acc
    S.accOffsetCF = accBaseOffset(head)

    handle.CFrame = head.CFrame * S.accOffsetCF
    acc.Parent = char
    if not acc.Parent then acc.Parent = getFolder() end
    weldAcc(handle, head, S.accOffsetCF)

    pcall(accAlphaApply, acc)
    S.accLast = "надет"
end

-- каждый кадр следим, чтобы сварка была жива и на нужной голове
track(RunS.RenderStepped:Connect(function()
    if S.accCurrent == 0 then return end
    if not hasAcc() then return end
    local h = S.accHandle
    if not h or not h.Parent then return end
    local head = headPartOf(LP.Character or myChar())
    if not head then return end
    if head ~= S.accHead or not S.accOffsetCF then
        S.accHead = head
        S.accOffsetCF = accBaseOffset(head)
        h.CFrame = head.CFrame * S.accOffsetCF
        pcall(weldAcc, h, head, S.accOffsetCF)
        return
    end
    local w = accWeldOf(h)
    if not w or w.Part0 ~= head then
        h.CFrame = head.CFrame * S.accOffsetCF
        pcall(weldAcc, h, head, S.accOffsetCF)
    elseif h.Anchored then
        h.Anchored = false
    end
end))

-- сторож: игра может снести ноду или варку, персонаж может пересоздаться
task.spawn(function()
    local lostAt = 0
    while true do
        task.wait(0.2)
        if S.accCurrent == 0 then
            lostAt = 0
        else
            local node = S.accNode
            local h = S.accHandle
            if not node then
                lostAt = 0
            elseif not h or not h.Parent then
                if lostAt == 0 then lostAt = os.clock() end
                if os.clock() - lostAt > 1.2 then
                    lostAt = 0
                    pcall(clearAcc)
                    S.accState = "ready"
                    pcall(mountAcc)
                end
            else
                lostAt = 0
                local c = LP.Character or myChar()
                if c and node.Parent ~= c then
                    pcall(function() node.Parent = c end)
                end
                if not accWeldOf(h) then pcall(rebindAcc) end
                pcall(syncAccPose)
            end
        end
    end
end)

local function setAcc(id)
    S.accGen = (S.accGen or 0) + 1
    S.accCurrent = id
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

-- ID как в оригинале: числами, без префикса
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
        if p:GetAttribute(S.tailAttr) then continue end

        if p:GetAttribute(S.accAttr) then
            local h = p:IsA("BasePart") and p or p:FindFirstChild("Handle", true)
            local alive = false
            if h and h.Parent then
                for i = 1, #list do
                    if h:IsDescendantOf(list[i]) then
                        alive = true
                        break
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

-- держим ноклип каждый кадр: анти-чит не успевает вернуть коллизию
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

-- основной шаг движения: пишется поздно, чтобы перебивать контроллеры игр
local function speedStep(dt)
    if not S.speedOn then return end
    if S.dashActive then return end
    local hum, root = speedHum()
    if not hum then return end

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

    -- прямое перемещение корня: работает там, где скорость гасится игрой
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

-- если ноклип выключен — обрезаем рывок перед стеной, чтобы не влезать в геометрию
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
    -- чем короче рывок по времени, тем выше мгновенная скорость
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

local function captureKey(cb)
    if S.dashCapturing then return end
    S.dashCapturing = true
    local conn
    local function stop()
        S.dashCapturing = false
        if conn then pcall(function() conn:Disconnect() end) end
    end
    conn = UIS.InputBegan:Connect(function(input)
        if not S.dashCapturing then return end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
        if input.KeyCode == Enum.KeyCode.Unknown then return end
        stop()
        if input.KeyCode == Enum.KeyCode.Escape then
            if S.dashKeyBtn then S.dashKeyBtn.Text = "Клавиша: " .. S.dashKey.Name end
            return
        end
        cb(input.KeyCode)
    end)
    task.delay(6, function()
        if not S.dashCapturing then return end
        stop()
        if S.dashKeyBtn then S.dashKeyBtn.Text = "Клавиша: " .. S.dashKey.Name end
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
        task.wait(4)
        if S.protectParts then pcall(scanHazards) end
    end
end)

track(WS.DescendantAdded:Connect(function(d))
    if not S.protectParts then return end
    if d:IsA("BasePart") and isHazName(d.Name) then pcall(protectPart, d, true) end
end))

-- ============================== аура ==============================

local function rainbow(h) return Color3.fromHSV(h % 1, 1, 1) end

local function rainbowSeq(phase)
    return ColorSequence.new({
        ColorSequenceKeypoint.new(0, rainbow(phase)),
        ColorSequenceKeypoint.new(0.5, rainbow(phase + 0.33)),
        ColorSequenceKeypoint.new(1, rainbow(phase + 0.66)),
    })
end

local function auraColor(off)
    if S.auraMode == "rainbow" then return rainbow(S.auraHue + (off or 0)) end
    return S.auraTint
end

local function auraSeq()
    if S.auraMode == "rainbow" then return rainbowSeq(S.auraHue) end
    return ColorSequence.new(S.auraTint)
end

local function clearAura()
    if S.auraParts then
        for i = 1, #S.auraParts do pcall(function() S.auraParts[i]:Destroy() end) end
    end
    S.auraChar, S.auraParts, S.auraSpin, S.auraRoot = nil, nil, nil, nil
end

local function auraBase(made, tex, rate)
    local e = Instance.new("ParticleEmitter")
    e.Texture = tex or SPARK
    e.LightEmission = 1
    e.LightInfluence = 0
    e.Color = auraSeq()
    e.Rate = rate
    e:SetAttribute("SleepAura", true)
    e:SetAttribute("SleepRate", rate)
    table.insert(made, e)
    return e
end

local function spinAtt(made, radius, y, phase)
    local a = Instance.new("Attachment")
    a.Name = "SleepAuraSpin"
    a:SetAttribute("SleepAura", true)
    a:SetAttribute("R", radius)
    a:SetAttribute("Y", y)
    a:SetAttribute("Ph", phase or 0)
    a.CFrame = CFrame.new(0, y, 0) * CFrame.Angles(0, phase or 0, 0) * CFrame.new(radius, 0, 0)
    a.Parent = S.auraRoot
    table.insert(made, a)
    table.insert(S.auraSpin, a)
    return a
end

local function discAtt(made, y)
    local a = Instance.new("Attachment")
    a.Name = "SleepAuraDisc"
    a.Orientation = Vector3.new(-90, 0, 0)
    a.Position = Vector3.new(0, y, 0)
    a:SetAttribute("SleepAura", true)
    a.Parent = S.auraRoot
    table.insert(made, a)
    return a
end

local STYLE_FN = {
    ring = function(att, made)
        local sz = S.auraSize
        local e = auraBase(made, SPARK, 22 * sz)
        e.Name = "SleepAuraRing"
        e.Shape = Enum.ParticleEmitterShape.Disc
        e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
        e.ShapePartial = 1
        e.Lifetime = NumberRange.new(0.6, 1.1)
        e.Speed = NumberRange.new(0.6, 2.2)
        e.Drag = 3
        e.Acceleration = Vector3.new(0, 2.6, 0)
        e.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.5 * sz),
            NumberSequenceKeypoint.new(0.35, 0.85 * sz),
            NumberSequenceKeypoint.new(1, 0),
        })
        e.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.15),
            NumberSequenceKeypoint.new(1, 1),
        })
        e.RotSpeed = NumberRange.new(-120, 120)
        e.Parent = att
    end,
    mist = function(att, made)
        local sz = S.auraSize
        local e = auraBase(made, SMOKE, 9 * sz)
        e.Name = "SleepAuraMist"
        e.Shape = Enum.ParticleEmitterShape.Sphere
        e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
        e.ShapeRadius = 2.2
        e.Lifetime = NumberRange.new(1, 1.8)
        e.Speed = NumberRange.new(0.2, 0.9)
        e.Drag = 4
        e.Acceleration = Vector3.new(0, 1.1, 0)
        e.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1.1 * sz),
            NumberSequenceKeypoint.new(1, 0),
        })
        e.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.55),
            NumberSequenceKeypoint.new(1, 1),
        })
        e.Parent = att
    end,
    vortex = function(att, made)
        local sz = S.auraSize
        local e = auraBase(made, SPARK, 30 * sz)
        e.Name = "SleepAuraVortex"
        e.Shape = Enum.ParticleEmitterShape.Disc
        e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
        e.ShapePartial = 1
        e.Lifetime = NumberRange.new(0.45, 0.85)
        e.Speed = NumberRange.new(1.6, 3.6)
        e.Drag = 7
        e.Acceleration = Vector3.new(0, 4.5, 0)
        e.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.55 * sz),
            NumberSequenceKeypoint.new(1, 0),
        })
        e.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.1),
            NumberSequenceKeypoint.new(1, 1),
        })
        e.RotSpeed = NumberRange.new(200, 420)
        e.Parent = att
    end,
    spiral = function(att, made)
        local sz = S.auraSize
        local s = spinAtt(made, 1.7, 0, 0)
        local e = auraBase(made, SPARK, 55 * sz)
        e.Name = "SleepAuraSpiral"
        e.Lifetime = NumberRange.new(0.8, 1.3)
        e.Speed = NumberRange.new(0.05, 0.2)
        e.Drag = 0
        e.Acceleration = Vector3.new(0, 1.4, 0)
        e.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.5 * sz),
            NumberSequenceKeypoint.new(1, 0),
        })
        e.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.2),
            NumberSequenceKeypoint.new(1, 1),
        })
        e.Parent = s
    end,
    burst = function(att, made)
        local sz = S.auraSize
        local e = auraBase(made, SPARK, 110 * sz)
        e.Name = "SleepAuraBurst"
        e.Lifetime = NumberRange.new(0.3, 0.6)
        e.Speed = NumberRange.new(4, 9)
        e.Drag = 9
        e.Acceleration = Vector3.new(0, -2.5, 0)
        e.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.45 * sz),
            NumberSequenceKeypoint.new(1, 0),
        })
        e.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.1),
            NumberSequenceKeypoint.new(1, 1),
        })
        e.Parent = att
    end,
    halo = function(att, made)
        local sz = S.auraSize
        local d = discAtt(made, 2.6)
        local e = auraBase(made, SPARK, 14 * sz)
        e.Name = "SleepAuraHalo"
        e.Shape = Enum.ParticleEmitterShape.Disc
        e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
        e.ShapePartial = 1
        e.Lifetime = NumberRange.new(1, 1.6)
        e.Speed = NumberRange.new(0.1, 0.4)
        e.Acceleration = Vector3.new(0, 0.8, 0)
        e.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.45 * sz),
            NumberSequenceKeypoint.new(1, 0),
        })
        e.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.2),
            NumberSequenceKeypoint.new(1, 1),
        })
        e.Parent = d
    end,
    orbit = function(att, made)
        local sz = S.auraSize
        for i = 1, 3 do
            local s = spinAtt(made, 1.9 + i * 0.15, 0.4 * (i - 2), (i - 1) * 2.1)
            local e = auraBase(made, SPARK, 40 * sz)
            e.Name = "SleepAuraOrbit"
            e.Lifetime = NumberRange.new(0.3, 0.45)
            e.Speed = NumberRange.new(0, 0.05)
            e.Drag = 0
            e.Size = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.45 * sz),
                NumberSequenceKeypoint.new(1, 0),
            })
            e.Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.1),
                NumberSequenceKeypoint.new(1, 1),
            })
            e.Parent = s
        end
    end,
    pulse = function(att, made)
        local sz = S.auraSize
        local e = auraBase(made, SPARK, 34 * sz)
        e.Name = "SleepAuraPulse"
        e:SetAttribute("SleepPulse", true)
        e.Shape = Enum.ParticleEmitterShape.Disc
        e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
        e.ShapePartial = 1
        e.Lifetime = NumberRange.new(0.4, 0.7)
        e.Speed = NumberRange.new(1, 3)
        e.Drag = 5
        e.Acceleration = Vector3.new(0, 3, 0)
        e.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.6 * sz),
            NumberSequenceKeypoint.new(1, 0),
        })
        e.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.1),
            NumberSequenceKeypoint.new(1, 1),
        })
        e.Parent = att
    end,
    storm = function(att, made)
        local sz = S.auraSize
        local e = auraBase(made, SPARK, 18 * sz)
        e.Name = "SleepAuraStorm"
        e.Shape = Enum.ParticleEmitterShape.Sphere
        e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
        e.ShapeRadius = 3
        e.Lifetime = NumberRange.new(0.5, 1)
        e.Speed = NumberRange.new(1, 4)
        e.Drag = 2
        e.Acceleration = Vector3.new(0, 1.5, 0)
        e.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.5 * sz),
            NumberSequenceKeypoint.new(1, 0),
        })
        e.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.15),
            NumberSequenceKeypoint.new(1, 1),
        })
        e.RotSpeed = NumberRange.new(-300, 300)
        e.Parent = att
    end,
    snow = function(att, made)
        local sz = S.auraSize
        local e = auraBase(made, SPARK, 22 * sz)
        e.Name = "SleepAuraSnow"
        e.Shape = Enum.ParticleEmitterShape.Sphere
        e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
        e.ShapeRadius = 3.2
        e.Lifetime = NumberRange.new(1.5, 2.6)
        e.Speed = NumberRange.new(0.1, 0.5)
        e.Drag = 0.5
        e.Acceleration = Vector3.new(0, -2.6, 0)
        e.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.35 * sz),
            NumberSequenceKeypoint.new(1, 0.2 * sz),
        })
        e.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.2),
            NumberSequenceKeypoint.new(1, 1),
        })
        e.RotSpeed = NumberRange.new(-60, 60)
        e.Parent = att
    end,
    flame = function(att, made)
        local sz = S.auraSize
        local e = auraBase(made, SMOKE, 32 * sz)
        e.Name = "SleepAuraFlame"
        e.Shape = Enum.ParticleEmitterShape.Disc
        e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
        e.ShapePartial = 1
        e.Lifetime = NumberRange.new(0.4, 0.8)
        e.Speed = NumberRange.new(1, 3)
        e.Drag = 4
        e.Acceleration = Vector3.new(0, 6, 0)
        e.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.8 * sz),
            NumberSequenceKeypoint.new(1, 0),
        })
        e.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.25),
            NumberSequenceKeypoint.new(1, 1),
        })
        e.RotSpeed = NumberRange.new(-90, 90)
        e.Parent = att
    end,
    stars = function(att, made)
        local sz = S.auraSize
        local e = auraBase(made, SPARK, 7 * sz)
        e.Name = "SleepAuraStars"
        e.Shape = Enum.ParticleEmitterShape.Sphere
        e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
        e.ShapeRadius = 2.8
        e.Lifetime = NumberRange.new(1.5, 2.6)
        e.Speed = NumberRange.new(0, 0.1)
        e.Drag = 0
        e.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.4 * sz),
            NumberSequenceKeypoint.new(0.5, 0.15 * sz),
            NumberSequenceKeypoint.new(1, 0),
        })
        e.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.1),
            NumberSequenceKeypoint.new(0.5, 0.6),
            NumberSequenceKeypoint.new(1, 1),
        })
        e.Parent = att
    end,
}

local function applyAura(char, on)
    if not on then clearAura() return end
    if not char or S.auraChar == char then return end
    clearAura()
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = (hum and hum.RootPart) or char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart
    if not root then return end

    local made = {}
    S.auraSpin = {}
    S.auraRoot = root

    local ok = pcall(function()
        local att = Instance.new("Attachment")
        att.Name = "SleepAuraAtt"
        att.Orientation = Vector3.new(-90, 0, 0)
        att:SetAttribute("SleepAura", true)
        att.Parent = root
        table.insert(made, att)

        local fn = STYLE_FN[S.auraStyle] or STYLE_FN.ring
        fn(att, made)

        local light = Instance.new("PointLight")
        light.Name = "SleepAuraLight"
        light.Brightness = 2
        light.Range = 12
        light.Color = auraColor()
        light.Parent = att
        table.insert(made, light)

        local hl = Instance.new("Highlight")
        hl.Name = "SleepAuraHL"
        hl.Adornee = char
        hl.FillTransparency = 0.72
        hl.OutlineTransparency = 0.25
        hl.DepthMode = Enum.HighlightDepthMode.Occluded
        hl.FillColor = auraColor()
        hl.OutlineColor = auraColor(0.5)
        hl.Parent = char
        table.insert(made, hl)
    end)

    if ok then
        S.auraChar = char
        S.auraParts = made
    else
        for i = 1, #made do pcall(function() made[i]:Destroy() end) end
        S.auraSpin, S.auraRoot = nil, nil
    end
end

local function refreshAura()
    clearAura()
    if S.auraOn then
        local c = myChar()
        if c then pcall(applyAura, c, true) end
    end
end

task.spawn(function()
    local t = 0
    while true do
        local dt = task.wait(0.05)
        t = t + dt
        if S.auraChar and not S.auraChar.Parent then clearAura() end
        if S.auraOn and S.auraChar and S.auraParts and S.auraSpin and S.auraRoot then
            if S.auraMode == "rainbow" then
                S.auraHue = (S.auraHue + dt * 0.22 * S.auraSpeed) % 1
                local c = rainbow(S.auraHue)
                local seq = rainbowSeq(S.auraHue)
                for i = 1, #S.auraParts do
                    local o = S.auraParts[i]
                    if o:IsA("Highlight") then
                        o.FillColor = c
                        o.OutlineColor = rainbow(S.auraHue + 0.5)
                    elseif o:IsA("PointLight") then
                        o.Color = c
                    elseif o:IsA("ParticleEmitter") then
                        o.Color = seq
                    end
                end
            end
            local ph = t * S.auraSpeed * 1.6
            for i = 1, #S.auraSpin do
                local s = S.auraSpin[i]
                local r = s:GetAttribute("R") or 1.5
                local y = s:GetAttribute("Y") or 0
                s.CFrame = CFrame.new(0, y, 0)
                    * CFrame.Angles(0, ph + (s:GetAttribute("Ph") or 0), 0)
                    * CFrame.new(r, 0, 0)
            end
            local mod = 0.55 + 0.45 * math.sin(t * 5 * S.auraSpeed)
            for i = 1, #S.auraParts do
                local o = S.auraParts[i]
                if o:IsA("ParticleEmitter") and o:GetAttribute("SleepPulse") then
                    o.Rate = (o:GetAttribute("SleepRate") or 20) * mod
                end
            end
        end
    end
end)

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
    bindCam(WS.CurrentCamera)
    applyFov()
end))

-- ============================== третье лицо ==============================

local THIRD_ZOOM = 12

local function applyThirdPerson(on)
    if on then
        if S.camMode == nil then
            S.camMode = LP.CameraMode
            S.camMin = LP.CameraMinZoomDistance
            S.camMax = LP.CameraMaxZoomDistance
        end
        pcall(function() LP.CameraMode = Enum.CameraMode.Classic end)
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

-- ============================== fps ==============================

local function isEmitter(d)
    return d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail")
        or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles")
end

local function isAuraFx(d)
    return d:GetAttribute("SleepAura") == true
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
    return isAuraFx(d) or isAccFx(d) or d:GetAttribute("SleepGrade") == true
end

local function capture()
    if S.orig.done then return end
    S.orig.done = true
    pcall(function() S.orig.quality = settings().Rendering.QualityLevel end)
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

local function killEmitter(d)
    if isOurFx(d) then return end
    if not d.Enabled then return end
    d.Enabled = false
    table.insert(S.killedParts, d)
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
    else
        if not S.orig.done then return end
        pcall(function() settings().Rendering.QualityLevel = S.orig.quality or Enum.QualityLevel.Automatic end)
    end
end

local function setShadows(off)
    if off then
        capture()
        Lighting.GlobalShadows = false
        Lighting.EnvironmentDiffuseScale = 0
        Lighting.EnvironmentSpecularScale = 0
        local at = Lighting:FindFirstChildOfClass("Atmosphere")
        if at then
            at.Density = 0
            at.Haze = 0
        end
    else
        if not S.orig.done then return end
        Lighting.GlobalShadows = S.orig.shadows ~= false
        Lighting.EnvironmentDiffuseScale = S.orig.diffuse or 1
        Lighting.EnvironmentSpecularScale = S.orig.spec or 1
        local at = Lighting:FindFirstChildOfClass("Atmosphere")
        if at then
            at.Density = S.orig.atmDensity or 0.3
            at.Haze = S.orig.atmHaze or 0
        end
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
                if n > 12000 then break end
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
end

local function sweepParts()
    local t0 = os.clock()
    local n = 0
    for _, d in ipairs(WS:GetDescendants()) do
        if not S.boost then return end
        if d:IsA("BasePart") then
            flatPart(d)
        elseif isEmitter(d) and d.Enabled and not isOurFx(d) then
            d.Enabled = false
            table.insert(S.killedParts, d)
        end
        n = n + 1
        if n % 500 == 0 and os.clock() - t0 > 0.012 then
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

-- рабочий кап: setfpscap, если есть; иначе точный лимитер на рендер-шаге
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
    setShadows(S.boost and S.shadowsOff)
    setCast(S.boost)
    setPostFx(S.boost and S.fxOff)
    setParticles(S.boost and S.partsOff)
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

local function resetGrade()
    S.bright, S.contrast, S.gamma = 0, 0, 1
    applyGrade()
end

track(WS.DescendantAdded:Connect(function(d)
    if not S.boost then return end
    if d:IsA("BasePart") then
        pcall(flatPart, d)
        return
    end
    if S.partsOff and isEmitter(d) and not isOurFx(d) then pcall(killEmitter, d) end
end))

track(Lighting.ChildAdded:Connect(function(d)
    if not S.boost then return end
    if S.fxOff and d:IsA("PostEffect") and not isOurFx(d) then pcall(killFx, d) end
end))

task.spawn(function()
    while true do
        task.wait(1.5)
        if S.boost then
            for i = 1, #S.killedParts do
                local d = S.killedParts[i]
                if d.Parent and d.Enabled then pcall(function() d.Enabled = false end) end
            end
            for i = 1, #S.killedFx do
                local d = S.killedFx[i]
                if d.Parent and d.Enabled then pcall(function() d.Enabled = false end) end
            end
            for i = 1, #S.killedShadow do
                local d = S.killedShadow[i]
                if d.Parent and d.CastShadow then pcall(function() d.CastShadow = false end) end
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

    if S.auraOn then
        local mine = LP.Character or myChar()
        if mine then pcall(applyAura, mine, true) end
    end

    if S.accCurrent ~= 0 then
        if S.accState == "ready" then
            if hasAcc() then
                pcall(syncAccPose)
            elseif os.clock() - S.accMountAt > 0.4 then
                S.accMountAt = os.clock()
                pcall(mountAcc)
            end
        elseif S.accState == "idle" and not S.accTemplate then
            loadAccAsync(S.accCurrent)
        elseif S.accState == "failed" and os.clock() - S.accFailAt > 3 then
            loadAccAsync(S.accCurrent)
        end
    end

    if S.thirdPerson then
        if LP.CameraMode ~= Enum.CameraMode.Classic then pcall(function() LP.CameraMode = Enum.CameraMode.Classic end) end
        if LP.CameraMinZoomDistance < THIRD_ZOOM - 0.5 then pcall(function() LP.CameraMinZoomDistance = THIRD_ZOOM end) end
    end

    pcall(applyFov)
    if S.skyMode ~= "off" then pcall(syncSky) end
end

pcall(function()
    RunS:BindToRenderStep("SleepEnforce", Enum.RenderPriority.Last.Value - 1, function(dt)
        if CONFIG.force then
            enforce()
        else
            S.enfAcc = S.enfAcc + dt
            if S.enfAcc >= 0.1 then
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
        if S.enfAcc >= 0.1 then S.enfAcc = 0 enforce() end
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

    enforce()
    for _, d in ipairs({ 0.2, 0.5, 0.9, 1.4, 2.2, 3.2 }) do
        task.delay(d, enforce)
    end

    if S.speedOn then
        task.delay(0.3, function()
            if S.speedOn then pcall(applySpeed, true) end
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
        task.wait(0.4)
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

local BASE_W, BASE_H = 1200, 830

local function tw(o, t, p) TweenS:Create(o, TweenInfo.new(t), p):Play() end

local function twe(o, t, p, style, dir)
    TweenS:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), p):Play()
end

local function ripple(parent)
    local r = Instance.new("Frame")
    r.Size = UDim2.fromOffset(6, 6)
    r.Position = UDim2.new(0.5, -3, 0.5, -3)
    r.BackgroundColor3 = ACCENT
    r.BackgroundTransparency = 0.6
    r.BorderSizePixel = 0
    r.ZIndex = 6
    r.Parent = parent
    Instance.new("UICorner", r).CornerRadius = UDim.new(1, 0)
    TweenS:Create(r, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(300, 300),
        Position = UDim2.new(0.5, -150, 0.5, -150),
        BackgroundTransparency = 1,
    }):Play()
    task.delay(0.55, function() pcall(function() r:Destroy() end) end)
end

local function status(text, color)
    if not S.statusLabel then return end
    S.statusToken = S.statusToken + 1
    local token = S.statusToken
    S.statusLabel.Text = text
    S.statusLabel.TextColor3 = color or Color3.fromRGB(226, 160, 190)
    S.statusLabel.Position = UDim2.fromOffset(20, 2)
    tw(S.statusLabel, 0.12, { TextTransparency = 0 })
    twe(S.statusLabel, 0.22, { Position = UDim2.fromOffset(20, 0) })
    task.delay(1.8, function()
        if S.statusToken == token then tw(S.statusLabel, 0.5, { TextTransparency = 1 }) end
    end)
end

local function section(text)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 22)
    f.BackgroundTransparency = 1
    f.Parent = S.panel

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(0, 0, 1, 0)
    l.AutomaticSize = Enum.AutomaticSize.X
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.GothamBold
    l.TextSize = 13
    l.TextColor3 = SUB
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Text = text
    l.Parent = f

    local line = Instance.new("Frame")
    line.AnchorPoint = Vector2.new(0, 0.5)
    line.Size = UDim2.new(1, -110, 0, 1)
    line.Position = UDim2.new(0, 110, 0.5, 0)
    line.BackgroundColor3 = STROKE
    line.BorderSizePixel = 0
    line.Parent = f
end

local function row(text, default, cb, h)
    local r = Instance.new("Frame")
    r.Size = UDim2.new(1, 0, 0, h or 62)
    r.BackgroundColor3 = ROW
    r.BackgroundTransparency = 0.25
    r.BorderSizePixel = 0
    r.ClipsDescendants = true
    r.Parent = S.panel
    Instance.new("UICorner", r).CornerRadius = UDim.new(0, 14)
    local sc = Instance.new("UIScale", r)

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -110, 1, 0)
    l.Position = UDim2.fromOffset(22, 0)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.GothamSemibold
    l.TextSize = 19
    l.TextColor3 = TEXT
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Text = text
    l.Parent = r

    local t = Instance.new("Frame")
    t.Size = UDim2.fromOffset(62, 34)
    t.Position = UDim2.new(1, -84, 0.5, -17)
    t.BackgroundColor3 = default and ACCENT or OFF
    t.BorderSizePixel = 0
    t.Parent = r
    Instance.new("UICorner", t).CornerRadius = UDim.new(1, 0)

    local k = Instance.new("Frame")
    k.Size = UDim2.fromOffset(28, 28)
    k.Position = default and UDim2.fromOffset(31, 3) or UDim2.fromOffset(3, 3)
    k.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    k.BorderSizePixel = 0
    k.Parent = t
    Instance.new("UICorner", k).CornerRadius = UDim.new(1, 0)

    local state = default
    local function paint(v)
        tw(t, 0.16, { BackgroundColor3 = v and ACCENT or OFF })
        twe(k, 0.2, { Position = v and UDim2.fromOffset(31, 3) or UDim2.fromOffset(3, 3) }, Enum.EasingStyle.Back)
    end

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromScale(1, 1)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = r
    btn.MouseButton1Click:Connect(function()
        state = not state
        paint(state)
        task.spawn(withSave(function() pcall(cb, state) end))
    end)
    btn.MouseButton1Down:Connect(function()
        ripple(r)
        twe(sc, 0.09, { Scale = 0.99 })
    end)
    btn.MouseButton1Up:Connect(function() twe(sc, 0.16, { Scale = 1 }) end)
    btn.MouseEnter:Connect(function()
        tw(r, 0.14, { BackgroundColor3 = ROW:Lerp(Color3.new(1, 1, 1), 0.1), BackgroundTransparency = 0.12 })
    end)
    btn.MouseLeave:Connect(function()
        tw(r, 0.16, { BackgroundColor3 = ROW, BackgroundTransparency = 0.25 })
    end)

    return function(v)
        state = v
        paint(v)
        task.spawn(withSave(function() pcall(cb, v) end))
    end
end

local function button(text, cb, highlight)
    local r = Instance.new("Frame")
    r.Size = UDim2.new(1, 0, 0, 46)
    r.BackgroundColor3 = ROW
    r.BackgroundTransparency = 0.25
    r.BorderSizePixel = 0
    r.ClipsDescendants = true
    r.Parent = S.panel
    Instance.new("UICorner", r).CornerRadius = UDim.new(0, 12)
    local sc = Instance.new("UIScale", r)

    local l = Instance.new("TextLabel")
    l.Size = UDim2.fromScale(1, 1)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.GothamSemibold
    l.TextSize = 16
    l.TextColor3 = highlight and ACCENT or TEXT
    l.Text = text
    l.Parent = r

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromScale(1, 1)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = r
    btn.MouseButton1Click:Connect(function()
        tw(l, 0.1, { TextColor3 = OKC })
        task.delay(0.25, function() tw(l, 0.2, { TextColor3 = highlight and ACCENT or TEXT }) end)
        task.spawn(withSave(function() pcall(cb) end))
    end)
    btn.MouseButton1Down:Connect(function()
        ripple(r)
        twe(sc, 0.09, { Scale = 0.99 })
    end)
    btn.MouseButton1Up:Connect(function() twe(sc, 0.16, { Scale = 1 }) end)
    btn.MouseEnter:Connect(function()
        tw(r, 0.14, { BackgroundColor3 = ROW:Lerp(Color3.new(1, 1, 1), 0.1), BackgroundTransparency = 0.12 })
    end)
    btn.MouseLeave:Connect(function()
        tw(r, 0.16, { BackgroundColor3 = ROW, BackgroundTransparency = 0.25 })
    end)
    return l
end

local function chip(parent, text, cb, color)
    local b = Instance.new("TextButton")
    b.BackgroundColor3 = ROW
    b.BackgroundTransparency = 0.2
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.ClipsDescendants = true
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.TextColor3 = TEXT
    b.Text = text
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    local sc = Instance.new("UIScale", b)
    if color then
        local dot = Instance.new("Frame")
        dot.Size = UDim2.fromOffset(8, 8)
        dot.Position = UDim2.new(0, 6, 0.5, -4)
        dot.BackgroundColor3 = color
        dot.BorderSizePixel = 0
        dot.ZIndex = 2
        dot.Parent = b
        Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
        b.TextXAlignment = Enum.TextXAlignment.Center
        b.Text = "    " .. text
    end
    b.MouseButton1Click:Connect(function()
        tw(b, 0.1, { BackgroundColor3 = ACCENT, TextColor3 = BG })
        task.delay(0.22, function() tw(b, 0.24, { BackgroundColor3 = ROW, TextColor3 = TEXT }) end)
        task.spawn(withSave(function() pcall(cb) end))
    end)
    b.MouseButton1Down:Connect(function() twe(sc, 0.09, { Scale = 0.95 }) end)
    b.MouseButton1Up:Connect(function() twe(sc, 0.16, { Scale = 1.03 }) end)
    b.MouseEnter:Connect(function()
        tw(b, 0.14, { BackgroundColor3 = ROW:Lerp(Color3.new(1, 1, 1), 0.12), BackgroundTransparency = 0.08 })
    end)
    b.MouseLeave:Connect(function()
        tw(b, 0.16, { BackgroundColor3 = ROW, BackgroundTransparency = 0.2 })
    end)
    return b
end

local function gridBox(rows, cols)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, rows * 46)
    f.BackgroundTransparency = 1
    f.Parent = S.panel
    local g = Instance.new("UIGridLayout", f)
    g.CellSize = UDim2.new(1 / cols, -5, 0, 42)
    g.CellPadding = UDim2.fromOffset(5, 5)
    return f
end

local function slider(text, min, max, default, cb, step, fmt)
    local r = Instance.new("Frame")
    r.Size = UDim2.new(1, 0, 0, 64)
    r.BackgroundColor3 = ROW
    r.BackgroundTransparency = 0.25
    r.BorderSizePixel = 0
    r.Parent = S.panel
    Instance.new("UICorner", r).CornerRadius = UDim.new(0, 14)

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -70, 0, 22)
    l.Position = UDim2.fromOffset(22, 9)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.GothamSemibold
    l.TextSize = 17
    l.TextColor3 = TEXT
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Text = text
    l.Parent = r

    local v = Instance.new("TextLabel")
    v.Size = UDim2.fromOffset(62, 22)
    v.Position = UDim2.new(1, -76, 0, 9)
    v.BackgroundTransparency = 1
    v.Font = Enum.Font.GothamBold
    v.TextSize = 16
    v.TextColor3 = ACCENT
    v.TextXAlignment = Enum.TextXAlignment.Right
    v.Text = fmt and fmt(default) or tostring(default)
    v.Parent = r

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -44, 0, 6)
    bar.Position = UDim2.fromOffset(22, 46)
    bar.BackgroundColor3 = OFF
    bar.BorderSizePixel = 0
    bar.Parent = r
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale((default - min) / (max - min), 1)
    fill.BackgroundColor3 = ACCENT
    fill.BorderSizePixel = 0
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local drag = false
    local wrapped = withSave(function(val) pcall(cb, val) end)
    local function setX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
        local raw = min + (max - min) * rel
        local val = step and (math.floor(raw / step + 0.5) * step) or math.floor(raw + 0.5)
        v.Text = fmt and fmt(val) or tostring(val)
        fill.Size = UDim2.fromScale(rel, 1)
        wrapped(val)
    end
    track(bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag = true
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
        end
    end))
    return function(v2)
        local rel = math.clamp((v2 - min) / (max - min), 0, 1)
        v.Text = fmt and fmt(v2) or tostring(v2)
        fill.Size = UDim2.fromScale(rel, 1)
    end
end

local function textbox(text, default, cb)
    local r = Instance.new("Frame")
    r.Size = UDim2.new(1, 0, 0, 68)
    r.BackgroundColor3 = ROW
    r.BackgroundTransparency = 0.25
    r.BorderSizePixel = 0
    r.Parent = S.panel
    Instance.new("UICorner", r).CornerRadius = UDim.new(0, 14)

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -44, 0, 16)
    l.Position = UDim2.fromOffset(22, 8)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.GothamSemibold
    l.TextSize = 12
    l.TextColor3 = SUB
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Text = text
    l.Parent = r

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, -44, 0, 28)
    box.Position = UDim2.fromOffset(22, 28)
    box.BackgroundColor3 = BG
    box.BorderSizePixel = 0
    box.Font = Enum.Font.GothamMedium
    box.TextSize = 13
    box.TextColor3 = TEXT
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.PlaceholderText = "id или rbxasset://..."
    box.PlaceholderColor3 = SUB
    box.Text = default or ""
    box.ClearTextOnFocus = false
    box.Parent = r
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)
    local bs = Instance.new("UIStroke", box)
    bs.Color = STROKE
    bs.Thickness = 1
    bs.Transparency = 0.35

    box.Focused:Connect(function() tw(bs, 0.14, { Color = ACCENT, Transparency = 0 }) end)
    box.FocusLost:Connect(function()
        tw(bs, 0.16, { Color = STROKE, Transparency = 0.35 })
        task.spawn(withSave(function() pcall(cb, box.Text) end))
    end)
    return box
end

local function setBg(on)
    S.bgOn = on
    if S.bgWrap then S.bgWrap.Visible = on end
end

-- достаём настоящую текстуру из ассета-декали и ставим её в картинку
local function applyBgImage(txt)
    txt = tostring(txt or ""):gsub("%s", "")
    if txt:match("^%d+$") then txt = "rbxassetid://" .. txt end
    S.bgImage = txt
    local img = S.bgImg
    if not img then return end
    if txt == "" then
        img.Visible = false
        img.Image = ""
        return
    end
    img.Visible = true
    img.ImageTransparency = 0

    local id = txt:match("(%d+)%s*$")
    if not id then
        img.Image = txt
        return
    end

    img.Image = "rbxthumb://type=Asset&id=" .. id .. "&w=768&h=768"

    task.spawn(function()
        local real
        local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
        if ok and objs then
            for _, o in ipairs(objs) do
                if o:IsA("Decal") or o:IsA("Texture") then real = o.Texture break end
                if o:IsA("ImageLabel") or o:IsA("ImageButton") then real = o.Image break end
            end
            if not real then
                for _, o in ipairs(objs) do
                    for _, d in ipairs(o:GetDescendants()) do
                        if d:IsA("Decal") or d:IsA("Texture") then real = d.Texture break end
                    end
                    if real then break end
                end
            end
        end
        if real and real ~= "" and img.Parent then
            img.Image = real
            pcall(function() game:GetService("ContentProvider"):PreloadAsync({ img }) end)
            return
        end
        for _, f in ipairs({ "rbxassetid://" .. id, "http://www.roblox.com/asset/?id=" .. id }) do
            if not img.Parent then return end
            if img.IsLoaded then return end
            img.Image = f
            task.wait(1.5)
        end
    end)
end

local function setOpen(force)
    if not S.shell then return end
    if force ~= nil then
        S.open = force
    else
        S.open = not S.open
    end
    if S.open then
        S.shell.Visible = true
        S.shell.BackgroundTransparency = 1
        S.shell.Size = UDim2.fromOffset(BASE_W - 40, BASE_H - 30)
        TweenS:Create(S.shell, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            BackgroundTransparency = 0.06,
            Size = UDim2.fromOffset(BASE_W, BASE_H),
        }):Play()
    else
        TweenS:Create(S.shell, TweenInfo.new(0.17, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(BASE_W - 30, BASE_H - 22),
        }):Play()
        task.delay(0.19, function() if not S.open and S.shell then S.shell.Visible = false end end)
    end
end

local function setTab(id)
    S.activeTab = id
    for k, p in pairs(S.pages) do
        if k == id then
            p.Visible = true
            p.Position = UDim2.fromOffset(18, 184)
            twe(p, 0.18, { Position = UDim2.fromOffset(18, 176) })
        else
            p.Visible = false
        end
    end
    for k, b in pairs(S.tabBtns) do
        if k == id then
            tw(b, 0.16, { BackgroundColor3 = ACCENT, TextColor3 = Color3.fromRGB(24, 20, 34), BackgroundTransparency = 0 })
        else
            tw(b, 0.16, { BackgroundColor3 = ROW, TextColor3 = TEXT, BackgroundTransparency = 0.25 })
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
        twe(S.hudFrame, 0.22, { BackgroundTransparency = 0.12 })
    else
        twe(S.hudFrame, 0.16, { BackgroundTransparency = 1 })
        task.delay(0.17, function() if not S.hudOn and S.hudFrame then S.hudFrame.Visible = false end end)
    end
end

local function buildHud()
    local cam = WS.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)

    S.hudFrame = Instance.new("Frame")
    S.hudFrame.Size = UDim2.fromOffset(132, 58)
    S.hudFrame.BackgroundColor3 = BG
    S.hudFrame.BackgroundTransparency = 0.12
    S.hudFrame.BorderSizePixel = 0
    S.hudFrame.Visible = false
    S.hudFrame.Parent = S.gui
    Instance.new("UICorner", S.hudFrame).CornerRadius = UDim.new(0, 10)

    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(Color3.fromRGB(20, 18, 28), Color3.fromRGB(10, 10, 14))
    g.Rotation = 90
    g.Parent = S.hudFrame

    local st = Instance.new("UIStroke", S.hudFrame)
    st.Thickness = 1
    st.Transparency = 0.3
    local sg = Instance.new("UIGradient")
    sg.Color = ColorSequence.new(ACCENT, ACCENT2)
    sg.Parent = st

    if S.hudPos then
        S.hudFrame.Position = UDim2.fromOffset(S.hudPos.X, S.hudPos.Y)
    else
        S.hudFrame.Position = UDim2.fromOffset(vp.X - 152, 70)
    end

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -14, 0, 12)
    title.Position = UDim2.fromOffset(8, 5)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 8
    title.TextColor3 = SUB
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = "SLEEP STATS"
    title.Parent = S.hudFrame

    local function line(y, label)
        local nl = Instance.new("TextLabel")
        nl.Size = UDim2.fromOffset(48, 16)
        nl.Position = UDim2.fromOffset(9, y)
        nl.BackgroundTransparency = 1
        nl.Font = Enum.Font.GothamBold
        nl.TextSize = 9
        nl.TextColor3 = SUB
        nl.TextXAlignment = Enum.TextXAlignment.Left
        nl.Text = label
        nl.Parent = S.hudFrame

        local nv = Instance.new("TextLabel")
        nv.Size = UDim2.fromOffset(58, 16)
        nv.Position = UDim2.new(1, -68, 0, y)
        nv.BackgroundTransparency = 1
        nv.Font = Enum.Font.GothamBlack
        nv.TextSize = 12
        nv.TextColor3 = TEXT
        nv.TextXAlignment = Enum.TextXAlignment.Right
        nv.Text = "--"
        nv.Parent = S.hudFrame
        return nv
    end

    S.hudFps = line(18, "FPS")
    S.hudPing = line(35, "PING")

    local hudDrag = false
    local hudStart, hudStartPos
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
        local size = c2 and c2.ViewportSize or Vector2.new(1280, 720)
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
            local fps = span > 0 and math.floor(frames / span + 0.5) or 0
            frames = 0
            local ping
            local ok, v = pcall(function()
                return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
            end)
            if ok and type(v) == "number" then ping = math.floor(v + 0.5) end
            S.hudFps.Text = tostring(fps)
            S.hudFps.TextColor3 = hudTone(fps, 50, 28)
            S.hudPing.Text = ping and tostring(ping) or "--"
            if ping then
                if ping <= 80 then S.hudPing.TextColor3 = OKC
                elseif ping <= 160 then S.hudPing.TextColor3 = WARN
                else S.hudPing.TextColor3 = BAD end
            else
                S.hudPing.TextColor3 = SUB
            end
        else
            frames = 0
        end
    end
end

local function build()
    print("[Sleep] меню: старт")

    local gui = Instance.new("ScreenGui")
    gui.Name = "Sleepscript"
    gui.ResetOnSpawn = false
    gui.IgnoreGuiInset = true
    gui.DisplayOrder = 1000000
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    S.gui = gui
    genv().Sleepscript = gui
    if not stealthGui(gui) then gui.Parent = LP:WaitForChild("PlayerGui") end
    print("[Sleep] меню: gui")

    pcall(ensureGrade)

    local shell = Instance.new("Frame")
    shell.AnchorPoint = Vector2.new(0.5, 0.5)
    shell.Position = UDim2.fromScale(0.5, 0.5)
    shell.Size = UDim2.fromOffset(BASE_W, BASE_H)
    shell.BackgroundColor3 = Color3.fromRGB(22, 19, 30)
    shell.BackgroundTransparency = 0.06
    shell.BorderSizePixel = 0
    shell.Visible = false
    shell.ClipsDescendants = true
    shell.Parent = gui
    S.shell = shell
    Instance.new("UICorner", shell).CornerRadius = UDim.new(0, 22)

    local shellScale = Instance.new("UIScale", shell)
    S.shellScale = shellScale
    local function fitScale()
        local cam = WS.CurrentCamera
        local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
        shellScale.Scale = math.min(vp.X / (BASE_W + 100), vp.Y / (BASE_H + 100), 1)
    end
    fitScale()
    track(WS:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        local cam = WS.CurrentCamera
        if cam then
            track(cam:GetPropertyChangedSignal("ViewportSize"):Connect(fitScale))
        end
        fitScale()
    end))

    local st = Instance.new("UIStroke", shell)
    st.Thickness = 1
    st.Transparency = 0.4
    local stg = Instance.new("UIGradient")
    stg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(150, 120, 220)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(58, 50, 74)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(190, 130, 190)),
    })
    stg.Parent = st

    local bgWrap = Instance.new("Frame")
    bgWrap.Name = "SleepBG"
    bgWrap.Size = UDim2.fromScale(1, 1)
    bgWrap.BackgroundColor3 = Color3.fromRGB(20, 16, 26)
    bgWrap.BorderSizePixel = 0
    bgWrap.ZIndex = 0
    bgWrap.ClipsDescendants = true
    bgWrap.Parent = shell
    S.bgWrap = bgWrap

    local bgImg = Instance.new("ImageLabel")
    bgImg.Name = "SleepBGImage"
    bgImg.Size = UDim2.fromScale(1.25, 1.25)
    bgImg.Position = UDim2.fromScale(-0.125, -0.125)
    bgImg.BackgroundTransparency = 1
    bgImg.BorderSizePixel = 0
    bgImg.ScaleType = Enum.ScaleType.Crop
    bgImg.ImageTransparency = 0
    bgImg.ZIndex = 1
    bgImg.Parent = bgWrap
    S.bgImg = bgImg
    pcall(applyBgImage, S.bgImage)

    local bgDim = Instance.new("Frame")
    bgDim.Size = UDim2.fromScale(1, 1)
    bgDim.BackgroundColor3 = Color3.fromRGB(14, 10, 20)
    bgDim.BackgroundTransparency = 0.42
    bgDim.BorderSizePixel = 0
    bgDim.ZIndex = 2
    bgDim.Parent = bgWrap

    local bgGrad = Instance.new("UIGradient")
    bgGrad.Rotation = 90
    bgGrad.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.15),
        NumberSequenceKeypoint.new(0.55, 0.45),
        NumberSequenceKeypoint.new(1, 0.2),
    })
    bgGrad.Parent = bgDim
    print("[Sleep] меню: фон")

    task.spawn(function()
        local t = 0
        while bgWrap.Parent do
            local dt = task.wait(0.03)
            if S.bgOn and bgImg.Visible then
                t = t + dt * (S.bgSpeed or 1)
                bgImg.Position = UDim2.fromScale(
                    -0.125 + math.sin(t * 0.22) * 0.025,
                    -0.125 + math.cos(t * 0.17) * 0.025
                )
            end
        end
    end)

    local head = Instance.new("Frame")
    head.Size = UDim2.new(1, 0, 0, 92)
    head.BackgroundTransparency = 1
    head.ZIndex = 3
    head.Parent = shell

    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(15, 15)
    dot.Position = UDim2.fromOffset(32, 38)
    dot.BackgroundColor3 = PINK
    dot.BorderSizePixel = 0
    dot.Parent = head
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
    task.spawn(function()
        while dot.Parent do
            twe(dot, 0.9, { BackgroundTransparency = 0.55 })
            task.wait(0.95)
            twe(dot, 0.9, { BackgroundTransparency = 0 })
            task.wait(0.95)
        end
    end)

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -180, 0, 34)
    title.Position = UDim2.fromOffset(58, 30)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 25
    title.TextColor3 = TEXT
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.TextYAlignment = Enum.TextYAlignment.Center
    title.Text = "SLEEPSCRIPT"
    title.Parent = head

    local close = Instance.new("TextButton")
    close.AnchorPoint = Vector2.new(1, 0)
    close.Size = UDim2.fromOffset(46, 46)
    close.Position = UDim2.new(1, -26, 0, 26)
    close.BackgroundColor3 = Color3.fromRGB(44, 40, 56)
    close.BackgroundTransparency = 0.1
    close.BorderSizePixel = 0
    close.AutoButtonColor = false
    close.Font = Enum.Font.GothamBold
    close.TextSize = 20
    close.TextColor3 = TEXT
    close.Text = "x"
    close.Parent = head
    Instance.new("UICorner", close).CornerRadius = UDim.new(0, 12)
    close.MouseButton1Click:Connect(function() setOpen(false) end)
    close.MouseEnter:Connect(function() tw(close, 0.14, { BackgroundColor3 = Color3.fromRGB(126, 52, 92), BackgroundTransparency = 0 }) end)
    close.MouseLeave:Connect(function() tw(close, 0.14, { BackgroundColor3 = Color3.fromRGB(44, 40, 56), BackgroundTransparency = 0.1 }) end)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -36, 0, 46)
    bar.Position = UDim2.fromOffset(18, 104)
    bar.BackgroundTransparency = 1
    bar.ZIndex = 3
    bar.Parent = shell
    local bl = Instance.new("UIListLayout", bar)
    bl.FillDirection = Enum.FillDirection.Horizontal
    bl.Padding = UDim.new(0, 8)
    bl.SortOrder = Enum.SortOrder.LayoutOrder
    bl.VerticalAlignment = Enum.VerticalAlignment.Center

    for i, t in ipairs(TABS) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(#t.label * 9 + 40, 46)
        b.LayoutOrder = i
        b.BackgroundColor3 = ROW
        b.BackgroundTransparency = 0.25
        b.BorderSizePixel = 0
        b.AutoButtonColor = false
        b.Font = Enum.Font.GothamBold
        b.TextSize = 15
        b.TextColor3 = TEXT
        b.Text = t.label
        b.Parent = bar
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 12)
        local bsc = Instance.new("UIScale", b)
        S.tabBtns[t.id] = b
        b.MouseButton1Click:Connect(function() setTab(t.id) end)
        b.MouseEnter:Connect(function()
            twe(bsc, 0.16, { Scale = 1.04 })
            if S.activeTab ~= t.id then tw(b, 0.14, { BackgroundColor3 = ROW:Lerp(Color3.new(1, 1, 1), 0.12) }) end
        end)
        b.MouseLeave:Connect(function()
            twe(bsc, 0.16, { Scale = 1 })
            if S.activeTab ~= t.id then tw(b, 0.14, { BackgroundColor3 = ROW }) end
        end)

        local p = Instance.new("ScrollingFrame")
        p.Size = UDim2.new(1, -36, 1, -226)
        p.Position = UDim2.fromOffset(18, 176)
        p.BackgroundTransparency = 1
        p.BorderSizePixel = 0
        p.ScrollBarThickness = 3
        p.ScrollBarImageColor3 = ACCENT
        p.ScrollBarImageTransparency = 0.3
        p.ScrollingDirection = Enum.ScrollingDirection.Y
        p.CanvasSize = UDim2.new()
        p.AutomaticCanvasSize = Enum.AutomaticSize.Y
        p.Visible = false
        p.ZIndex = 3
        p.Parent = shell
        local lay = Instance.new("UIListLayout", p)
        lay.Padding = UDim.new(0, 9)
        local padding = Instance.new("UIPadding", p)
        padding.PaddingBottom = UDim.new(0, 26)
        S.pages[t.id] = p
    end
    print("[Sleep] меню: вкладки")

    local foot = Instance.new("Frame")
    foot.Size = UDim2.new(1, -36, 0, 22)
    foot.Position = UDim2.new(0, 18, 1, -32)
    foot.BackgroundTransparency = 1
    foot.ZIndex = 3
    foot.Parent = shell

    S.statusLabel = Instance.new("TextLabel")
    S.statusLabel.Size = UDim2.new(1, -220, 1, 0)
    S.statusLabel.Position = UDim2.fromOffset(20, 0)
    S.statusLabel.BackgroundTransparency = 1
    S.statusLabel.Font = Enum.Font.GothamBold
    S.statusLabel.TextSize = 12
    S.statusLabel.TextColor3 = Color3.fromRGB(236, 176, 200)
    S.statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    S.statusLabel.TextTransparency = 1
    S.statusLabel.Text = ""
    S.statusLabel.Parent = foot

    local hint = Instance.new("TextLabel")
    hint.AnchorPoint = Vector2.new(1, 0)
    hint.Size = UDim2.fromOffset(210, 22)
    hint.Position = UDim2.new(1, -20, 0, 0)
    hint.BackgroundTransparency = 1
    hint.Font = Enum.Font.GothamBold
    hint.TextSize = 13
    hint.TextColor3 = Color3.fromRGB(196, 192, 208)
    hint.TextXAlignment = Enum.TextXAlignment.Right
    hint.Text = "Z меню · X камера"
    hint.Parent = foot

    S.panel = S.pages.look
    section("ВНЕШКА")
    S.setHeadless = row("Headless", CONFIG.headless, function(v)
        CONFIG.headless = v
        if v and not CONFIG.force and S.setForce then S.setForce(true) end
        for i = 1, #targets() do
            local c = S.tmpList[i]
            pcall(applyHeadless, c, v)
        end
        status(v and "headless включён" or "headless выключен")
    end)
    S.setKorR = row("Korblox правая нога", CONFIG.korbloxRight, function(v)
        CONFIG.korbloxRight = v
        if v and not CONFIG.force and S.setForce then S.setForce(true) end
        for i = 1, #targets() do
            pcall(applyKorbloxRight, S.tmpList[i], v)
        end
        status(v and "правая нога: korblox" or "правая нога: обычная")
    end)
    S.setForce = row("Жёсткая фиксация", CONFIG.force, function(v)
        CONFIG.force = v
        enforce()
        status(v and "фиксация: жёсткая" or "фиксация: мягкая")
    end, 56)

    S.panel = S.pages.head
    section("АКСЕССУАРЫ")
    local ag = gridBox(5, 2)
    for _, a in ipairs(ACCS) do
        chip(ag, a.name, function()
            setAcc(a.id)
            status("аксессуар: " .. a.name)
            task.delay(2.5, function() status("состояние: " .. tostring(S.accLast)) end)
        end)
    end
    chip(ag, "Снять", function()
        setAcc(0)
        status("аксессуар снят")
    end)

    S.accInfo = Instance.new("TextLabel")
    S.accInfo.Size = UDim2.new(1, 0, 0, 20)
    S.accInfo.BackgroundTransparency = 1
    S.accInfo.Font = Enum.Font.GothamBold
    S.accInfo.TextSize = 12
    S.accInfo.TextColor3 = SUB
    S.accInfo.TextXAlignment = Enum.TextXAlignment.Left
    S.accInfo.Text = "шляпа: не надета"
    S.accInfo.Parent = S.pages.head

    S.visOffset = slider("Смещение", -0.6, 1.2, S.accOffsetY, function(v)
        S.accOffsetY = v
        if S.accCurrent ~= 0 then reAcc() end
    end, 0.05)
    S.visAlpha = slider("Прозрачность", 0, 1, S.accAlpha, function(v)
        S.accAlpha = v
        applyAccAlpha()
    end, 0.05, function(v) return tostring(math.floor(v * 100 + 0.5)) .. "%" end)

    S.panel = S.pages.move
    section("ПРЫЖОК")
    S.setInf = row("Бесконечный прыжок", CONFIG.infJump, function(v)
        CONFIG.infJump = v
        S.airJumps = 0
        status(v and "прыжок: бесконечный" or "прыжок: обычный")
    end)
    S.visJump = slider("Прыжков в воздухе", -1, 10, CONFIG.jumpLimit, function(v)
        CONFIG.jumpLimit = v
        S.airJumps = 0
    end, 1, function(v)
        if v < 0 then return "inf" end
        if v == 0 then return "bhop" end
        return tostring(v)
    end)

    section("СКОРОСТЬ")
    S.setSpeed = row("Спидхак", S.speedOn, function(v)
        applySpeed(v)
        status(v and "скорость: " .. tostring(S.speedVal) or "скорость: обычная")
    end)
    S.visSpeed = slider("Скорость", 16, 250, S.speedVal, function(v)
        S.speedVal = v
        if S.speedOn then
            local hum = speedHum()
            if hum then
                S.speedWrite = true
                pcall(function() hum.WalkSpeed = v end)
                S.speedWrite = false
            end
        end
    end, 1)
    local modeBox = gridBox(1, 4)
    local modeChips = {}
    local function paintMode()
        for k, b in pairs(modeChips) do
            if k == S.speedMode then
                b.BackgroundColor3 = ACCENT
                b.TextColor3 = BG
            else
                b.BackgroundColor3 = ROW
                b.TextColor3 = TEXT
            end
        end
    end
    for _, m in ipairs({
        { id = "both", t = "Обход" },
        { id = "velocity", t = "Импульс" },
        { id = "cframe", t = "CFrame" },
        { id = "walkspeed", t = "WalkSpeed" },
    }) do
        local b = chip(modeBox, m.t, function()
            S.speedMode = m.id
            paintMode()
            if m.id == "cframe" then
                status("режим: CFrame (Evade / Violence District)")
            else
                status("режим: " .. m.t)
            end
        end)
        modeChips[m.id] = b
    end
    S.paintMode = paintMode
    paintMode()

    section("ДЭШ")
    S.setDash = row("Дэш", S.dashOn, function(v)
        S.dashOn = v
        S.dashActive = false
        bindDash()
        status(v and "дэш включён" or "дэш выключен")
    end)
    S.visDashDist = slider("Дистанция", 6, 40, S.dashDist, function(v)
        S.dashDist = v
    end, 1)
    S.visDashCool = slider("Перезарядка", 0.2, 1.5, S.dashCool, function(v)
        S.dashCool = v
    end, 0.1, function(v) return string.format("%.1f", v) .. "с" end)
    S.dashKeyBtn = button("Клавиша: " .. S.dashKey.Name, function()
        S.dashKeyBtn.Text = "нажми клавишу..."
        captureKey(function(k)
            S.dashKey = k
            S.dashKeyBtn.Text = "Клавиша: " .. k.Name
            bindDash()
            pcall(queueSave)
            status("дэш на клавише: " .. k.Name)
        end)
    end)

    S.panel = S.pages.cam
    section("КАМЕРА")
    S.visFov = slider("FOV", 40, 120, S.fovTarget, function(v)
        S.fovTarget = v
        applyFov()
    end, 1)
    section("ТРЕТЬЕ ЛИЦО")
    S.setThird = row("Третье лицо (X)", S.thirdPerson, function(v)
        applyThirdPerson(v)
        status(v and "камера: третье лицо" or "камера: обычная")
    end)

    local skyPage = S.pages.sky
    local skyList = skyPage:FindFirstChildOfClass("UIListLayout")
    if skyList then skyList:Destroy() end
    local skyPad = skyPage:FindFirstChildOfClass("UIPadding")
    if skyPad then skyPad:Destroy() end
    local skyGrid = Instance.new("UIGridLayout", skyPage)
    skyGrid.CellSize = UDim2.new(0.333, -5, 0, 46)
    skyGrid.CellPadding = UDim2.fromOffset(5, 5)
    S.panel = skyPage
    button("Выкл", function() applySky("off") status("небо: выкл") end)
    button("Ночь", function() applySky("night") status("небо: ночь") end)
    button("Космос", function() applySky("space") status("небо: космос") end)
    button("Закат", function() applySky("sunset") status("небо: закат") end)
    button("Сумерки", function() applySky("dusk") status("небо: сумерки") end)
    button("Классика", function() applySky("classic") status("небо: классика") end)
    button("Пасмурно", function() applySky("overcast") status("небо: пасмурно") end)
    button("Пустота", function() applySky("void") status("небо: пустота") end)
    button("Инферно", function() applySky("inferno") status("небо: инферно") end)
    button("Лёд", function() applySky("ice") status("небо: лёд") end)
    button("Матрица", function() applySky("matrix") status("небо: матрица") end)
    button("Кровь", function() applySky("blood") status("небо: кровь") end)

    S.panel = S.pages.fps
    section("FPS")
    S.setBoost = row("FPS Boost", S.boost, function(v)
        S.boost = v
        if v then S.shadowsOff, S.fxOff, S.partsOff = true, true, true end
        syncFps()
        status(v and "boost включён" or "boost выключен")
    end)
    S.rowShadow = row("Тени off", S.shadowsOff, function(v)
        S.shadowsOff = v
        setShadows(S.boost and v)
    end, 52)
    S.rowFx = row("Эффекты off", S.fxOff, function(v)
        S.fxOff = v
        setPostFx(S.boost and v)
    end, 52)
    S.rowParts = row("Частицы off", S.partsOff, function(v)
        S.partsOff = v
        setParticles(S.boost and v)
    end, 52)

    S.panel = S.pages.misc
    section("HUD")
    S.setHudRow = row("Счётчик FPS и пинга", S.hudOn, function(v)
        setHud(v)
        status(v and "HUD включён" or "HUD выключен")
    end)
    section("КОЛЛИЗИИ")
    S.setNoClip = row("Ноклип", CONFIG.noclip, function(v)
        CONFIG.noclip = v
        local mine = LP.Character or myChar()
        pcall(setNoClip, v and mine or nil, v)
        status(v and "ноклип включён" or "ноклип выключен")
    end)
    section("ЗАЩИТА")
    S.rowProtect = row("Иммунитет к урону и чекпоинтам", S.protectParts, function(v)
        S.protectParts = v
        if v then scanHazards() else clearHazards() end
        status(v and "иммунитет включён" or "иммунитет выключен")
    end)
    S.rowHealth = row("Держать здоровье", S.godHealth, function(v)
        S.godHealth = v
        if v then healNow() end
        status(v and "здоровье зафиксировано" or "здоровье свободно")
    end, 52)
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
    print("[Sleep] меню: страницы")

    setTab("look")
    buildHud()

    local drag, ds, sp
    head.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag, ds, sp = true, i.Position, shell.Position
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

    gui.Destroying:Connect(function()
        pcall(function() RunS:UnbindFromRenderStep("SleepEnforce") end)
        pcall(function() RunS:UnbindFromRenderStep("SleepSpeed") end)
        pcall(function() RunS:UnbindFromRenderStep("SleepDash") end)
        pcall(function() RunS:UnbindFromRenderStep("SleepCap") end)
        pcall(function() CAS:UnbindAction("SleepMenu") end)
        pcall(function() CAS:UnbindAction("SleepHud") end)
        pcall(function() CAS:UnbindAction("SleepThird") end)
        pcall(function() CAS:UnbindAction("SleepDash") end)
        pcall(clearAura)
        pcall(restoreNoclip)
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

task.spawn(hudLoop)

-- индикатор состояния шляпы
task.spawn(function()
    while true do
        task.wait(0.5)
        if S.accInfo then
            if not hasAcc() then
                S.accInfo.Text = "шляпа: не надета"
                S.accInfo.TextColor3 = SUB
            else
                local h = S.accHandle
                local head = S.accHead
                if not h or not h.Parent or not head or not head.Parent then
                    S.accInfo.Text = "шляпа: потеряна, перевешиваю"
                    S.accInfo.TextColor3 = WARN
                else
                    local w = accWeldOf(h)
                    local d = (h.Position - head.Position).Magnitude
                    S.accInfo.Text = string.format("шляпа: %.2f от головы · %s", d, w and "приварена" or "без сварки")
                    S.accInfo.TextColor3 = (w and d < 4) and OKC or WARN
                end
            end
        end
    end
end)

-- ============================== применение сохранения ==============================

local function applyCfg()
    local c = S.cfg
    if not c then return end

    if S.visOffset and type(c.accOffset) == "number" then S.accOffsetY = c.accOffset S.visOffset(c.accOffset) end
    if S.visAlpha and type(c.accAlpha) == "number" then S.accAlpha = c.accAlpha S.visAlpha(c.accAlpha) end
    if type(c.acc) == "number" and c.acc > 0 then pcall(setAcc, c.acc) end

    if S.visSpeed and type(c.speedVal) == "number" then S.speedVal = c.speedVal S.visSpeed(c.speedVal) end
    if type(c.speedMode) == "string" then
        S.speedMode = c.speedMode
        if S.paintMode then pcall(S.paintMode) end
    end

    if type(c.dashKey) == "string" then
        local k = Enum.KeyCode[c.dashKey]
        if k then S.dashKey = k end
    end
    if S.visDashDist and type(c.dashDist) == "number" then S.dashDist = c.dashDist S.visDashDist(c.dashDist) end
    if S.visDashCool and type(c.dashCool) == "number" then S.dashCool = c.dashCool S.visDashCool(c.dashCool) end
    if S.dashKeyBtn then S.dashKeyBtn.Text = "Клавиша: " .. S.dashKey.Name end

    if S.visJump and type(c.jumpLimit) == "number" then CONFIG.jumpLimit = c.jumpLimit S.visJump(c.jumpLimit) end
    if S.visFov and type(c.fov) == "number" then S.fovTarget = c.fov S.visFov(c.fov) pcall(applyFov) end
    if S.visBgSpeed and type(c.bgSpeed) == "number" then S.bgSpeed = c.bgSpeed S.visBgSpeed(c.bgSpeed) end
    if type(c.bgImage) == "string" then pcall(applyBgImage, c.bgImage) end

    if type(c.headless) == "boolean" and S.setHeadless then pcall(S.setHeadless, c.headless) end
    if type(c.korblox) == "boolean" and S.setKorR then pcall(S.setKorR, c.korblox) end
    if type(c.force) == "boolean" and S.setForce then pcall(S.setForce, c.force) end
    if type(c.infJump) == "boolean" and S.setInf then pcall(S.setInf, c.infJump) end
    if type(c.noclip) == "boolean" and S.setNoClip then pcall(S.setNoClip, c.noclip) end
    if type(c.godHealth) == "boolean" and S.rowHealth then pcall(S.rowHealth, c.godHealth) end
    if type(c.protect) == "boolean" and S.rowProtect then pcall(S.rowProtect, c.protect) end

    if type(c.boost) == "boolean" and S.setBoost then
        pcall(S.setBoost, c.boost)
        if c.boost then
            if S.rowShadow then pcall(S.rowShadow, c.shadowsOff ~= false) end
            if S.rowFx then pcall(S.rowFx, c.fxOff ~= false) end
            if S.rowParts then pcall(S.rowParts, c.partsOff ~= false) end
        end
    end
    if type(c.cap) == "number" then S.cap = c.cap end

    if type(c.sky) == "string" and c.sky ~= "off" then pcall(applySky, c.sky) end

    if S.setHudRow and c.hudOn == true then pcall(S.setHudRow, true) end
    if type(c.hudX) == "number" and type(c.hudY) == "number" then
        S.hudPos = Vector2.new(c.hudX, c.hudY)
        if S.hudFrame then S.hudFrame.Position = UDim2.fromOffset(c.hudX, c.hudY) end
    end

    setBg(true)

    if type(c.third) == "boolean" and c.third and S.setThird then pcall(S.setThird, true) end
end

if S.cfg then task.defer(function() pcall(applyCfg) end) end

pcall(function()
    CAS:BindActionAtPriority("SleepMenu", function(_, state, input)
        if state ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Pass end
        if UIS:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
        if input.KeyCode == Enum.KeyCode.Z then
            setOpen()
            return Enum.ContextActionResult.Sink
        end
        return Enum.ContextActionResult.Pass
    end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Z)
end)

pcall(function()
    CAS:BindActionAtPriority("SleepHud", function(_, state, input)
        if state ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Pass end
        if UIS:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
        if input.KeyCode == Enum.KeyCode.H then
            if S.setHudRow then S.setHudRow(not S.hudOn) else setHud(not S.hudOn) end
            return Enum.ContextActionResult.Sink
        end
        return Enum.ContextActionResult.Pass
    end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.H)
end)

pcall(function()
    CAS:BindActionAtPriority("SleepThird", function(_, state, input)
        if state ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Pass end
        if UIS:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
        if input.KeyCode == Enum.KeyCode.X then
            if S.setThird then S.setThird(not S.thirdPerson) else applyThirdPerson(not S.thirdPerson) end
            return Enum.ContextActionResult.Sink
        end
        return Enum.ContextActionResult.Pass
    end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.X)
end)

track(UIS.InputBegan:Connect(function(input, gp)
    if gp then return end
    if UIS:GetFocusedTextBox() then return end
    if input.KeyCode == Enum.KeyCode.Z then
        setOpen()
    elseif input.KeyCode == Enum.KeyCode.X then
        if S.setThird then S.setThird(not S.thirdPerson) else applyThirdPerson(not S.thirdPerson) end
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
    showFatal(errTop)
end
