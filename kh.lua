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
local ref = (type(cloneref) == "function" and cloneref) or function(s) return s end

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
local SoundS   = game:GetService("SoundService")
local WS       = ref(workspace)
local LP       = Players.LocalPlayer
local waited   = 0
while not LP and waited < 20 do
    task.wait(0.1)
    waited = waited + 0.1
    LP = Players.LocalPlayer
end
if not LP then error("LocalPlayer не найден") end

local ACCENT = Color3.fromRGB(152, 132, 255)
local ACCENT2 = Color3.fromRGB(96, 220, 255)
local BG = Color3.fromRGB(9, 9, 11)
local ROW = Color3.fromRGB(23, 23, 28)
local OFF = Color3.fromRGB(45, 45, 54)
local STROKE = Color3.fromRGB(48, 46, 62)
local TEXT = Color3.fromRGB(238, 238, 244)
local SUB = Color3.fromRGB(128, 128, 144)
local OKC = Color3.fromRGB(120, 220, 160)
local WARN = Color3.fromRGB(240, 200, 90)
local BAD = Color3.fromRGB(235, 95, 95)

local SPARK = "rbxasset://textures/particles/sparkles_main.dds"
local SMOKE = "rbxasset://textures/particles/smoke_main.dds"

local CONFIG = {
    korbloxRight = false, korbloxLeft = false, headless = false, force = false,
    infJump = false, jumpLimit = -1, noclip = false, boost = false,
    shadowsOff = false, fxOff = false, partsOff = false, cap = 240,
    protect = false, god = false,
}

local S = {
    accId = 0, accTpl = nil, accState = "idle", accNode = nil, accHandle = nil, accHead = nil,
    accAtt = nil, accOffset = nil, accSubs = {}, accAlpha = 0, accOffsetY = 0, accGen = 0,
    accTry = 0, accCache = {},
    folder = nil, hidden = false,
    noclipSaved = {},
    auraOn = false, auraSize = 1, auraSpeed = 1, hue = 0, auraMode = "rainbow",
    auraTint = Color3.fromRGB(152, 132, 255), auraStyle = "ring", auraChar = nil, auraParts = nil,
    auraSpins = nil,
    skyMode = "off", skySaved = nil, ourSky = nil, skyFog = 600, skyStars = 0, skyTint = Color3.new(0, 0, 0),
    grade = nil, bright = 0, contrast = 0, gamma = 1,
    hudOn = false, hudFrame = nil, hudFps = nil, hudPing = nil,
    gui = nil, panel = nil, shell = nil, open = false, pages = {}, tabs = {}, active = nil,
    statusLabel = nil, statusToken = 0, setters = {},
    scan = {}, scanAt = 0, list = {}, seen = {},
    lastJump = 0, airJumps = 0, fov = 70, fovW = false, enfAcc = 0,
    watched = {}, lastChar = nil, hooked = {}, charMode = {}, cmTries = {}, savedMesh = {},
    sndOn = true, sndId = "rbxasset://sounds/electronicpingshort.wav", sndVol = 0.45, lastBind = 0,
    orig = {}, killedFx = {}, killedParts = {},
}
S.hooked = setmetatable({}, { __mode = "k" })
S.watched = setmetatable({}, { __mode = "k" })
S.charMode = setmetatable({}, { __mode = "k" })
S.cmTries = setmetatable({}, { __mode = "k" })
S.savedMesh = setmetatable({}, { __mode = "k" })

local ACCS = {
    { id = 132809431, name = "Doomsekkar" },
    { id = 74891470, name = "Frozen Horns" },
    { id = 215718515, name = "Fiery Horns" },
    { id = 1744060292, name = "Poisoned Horns" },
    { id = 10159600649, name = "8-bit Pixel Crown" },
    { id = 439945661, name = "Silver King" },
    { id = 1223107595, name = "Santa Tentacles" },
    { id = 102887469225690, name = "Blue Inferno Skull" },
}

local COLORS = {
    { "Радуга", "rainbow" }, { "Фиолет", Color3.fromRGB(152, 132, 255) },
    { "Индиго", Color3.fromRGB(96, 92, 220) }, { "Лиловый", Color3.fromRGB(196, 130, 255) },
    { "Магента", Color3.fromRGB(255, 60, 190) }, { "Розовый", Color3.fromRGB(255, 140, 200) },
    { "Красный", Color3.fromRGB(255, 60, 60) }, { "Оранж", Color3.fromRGB(255, 145, 40) },
    { "Золото", Color3.fromRGB(255, 210, 70) }, { "Лайм", Color3.fromRGB(175, 255, 70) },
    { "Зелёный", Color3.fromRGB(60, 230, 110) }, { "Изумруд", Color3.fromRGB(40, 220, 160) },
    { "Циан", Color3.fromRGB(70, 230, 255) }, { "Небо", Color3.fromRGB(110, 175, 255) },
    { "Синий", Color3.fromRGB(60, 110, 255) }, { "Белый", Color3.fromRGB(255, 255, 255) },
}

local STYLES = {
    { "ring",   { rate = 22, life = {0.6, 1.1}, speed = {0.6, 2.2}, drag = 3, accel = Vector3.new(0, 2.6, 0), size = {0.5, 0.85, 0}, transp = {0.15, 1}, rot = {-120, 120} } },
    { "mist",   { rate = 9, tex = SMOKE, sphere = true, vol = true, radius = 2.2, life = {1, 1.8}, speed = {0.2, 0.9}, drag = 4, accel = Vector3.new(0, 1.1, 0), size = {1.1, 0, 0}, transp = {0.55, 1} } },
    { "vortex", { rate = 30, life = {0.45, 0.85}, speed = {1.6, 3.6}, drag = 7, accel = Vector3.new(0, 4.5, 0), size = {0.55, 0, 0}, transp = {0.1, 1}, rot = {200, 420} } },
    { "spiral", { rate = 55, spin = 1.7, life = {0.8, 1.3}, speed = {0.05, 0.2}, drag = 0, accel = Vector3.new(0, 1.4, 0), size = {0.5, 0, 0}, transp = {0.2, 1} } },
    { "burst",  { rate = 110, life = {0.3, 0.6}, speed = {4, 9}, drag = 9, accel = Vector3.new(0, -2.5, 0), size = {0.45, 0, 0}, transp = {0.1, 1} } },
    { "halo",   { rate = 14, disc = 2.6, life = {1, 1.6}, speed = {0.1, 0.4}, accel = Vector3.new(0, 0.8, 0), size = {0.45, 0, 0}, transp = {0.2, 1} } },
    { "orbit",  { rate = 40, spin = 1.9, three = true, life = {0.3, 0.45}, speed = {0, 0.05}, size = {0.45, 0, 0}, transp = {0.1, 1} } },
    { "pulse",  { rate = 34, pulse = true, life = {0.4, 0.7}, speed = {1, 3}, drag = 5, accel = Vector3.new(0, 3, 0), size = {0.6, 0, 0}, transp = {0.1, 1} } },
    { "storm",  { rate = 18, sphere = true, vol = true, radius = 3, life = {0.5, 1}, speed = {1, 4}, drag = 2, accel = Vector3.new(0, 1.5, 0), size = {0.5, 0, 0}, transp = {0.15, 1}, rot = {-300, 300} } },
    { "snow",   { rate = 22, sphere = true, vol = true, radius = 3.2, life = {1.5, 2.6}, speed = {0.1, 0.5}, drag = 0.5, accel = Vector3.new(0, -2.6, 0), size = {0.35, 0.2, 0}, transp = {0.2, 1}, rot = {-60, 60} } },
    { "flame",  { rate = 32, tex = SMOKE, life = {0.4, 0.8}, speed = {1, 3}, drag = 4, accel = Vector3.new(0, 6, 0), size = {0.8, 0, 0}, transp = {0.25, 1}, rot = {-90, 90} } },
    { "stars",  { rate = 7, sphere = true, vol = true, radius = 2.8, life = {1.5, 2.6}, speed = {0, 0.1}, size = {0.4, 0.15, 0}, transp = {0.1, 0.6, 1} } },
}

local TABS = {
    { "look", "Внешка" }, { "aura", "Аура" }, { "head", "Голова" }, { "move", "Движение" },
    { "cam", "Камера" }, { "sky", "Небо" }, { "fps", "FPS" }, { "misc", "Прочее" },
}

local NIGHT = {
    Bk = "rbxassetid://159454299", Dn = "rbxassetid://159454296", Ft = "rbxassetid://159454293",
    Lf = "rbxassetid://159454290", Rt = "rbxassetid://159454287", Up = "rbxassetid://159454284",
}
local CLASSIC = {
    Bk = "rbxasset://textures/sky/sky512_bk.tex", Dn = "rbxasset://textures/sky/sky512_dn.tex",
    Ft = "rbxasset://textures/sky/sky512_ft.tex", Lf = "rbxasset://textures/sky/sky512_lf.tex",
    Rt = "rbxasset://textures/sky/sky512_rt.tex", Up = "rbxasset://textures/sky/sky512_up.tex",
}
local SKIES = {
    { "Ночь", "night", NIGHT, 1, 800, 700, Color3.fromRGB(0, 0, 0) },
    { "Космос", "space", NIGHT, 0, 3000, 6000, Color3.fromRGB(0, 0, 0) },
    { "Закат", "sunset", NIGHT, 18.2, 150, 1500, Color3.fromRGB(60, 30, 24) },
    { "Классика", "classic", CLASSIC, 14, 0, 6000, Color3.fromRGB(140, 170, 200) },
    { "Сумерки", "dusk", CLASSIC, 17.6, 60, 1800, Color3.fromRGB(70, 55, 80) },
    { "Пустота", "void", nil, 1, 0, 600, Color3.fromRGB(0, 0, 0) },
    { "Инферно", "inferno", nil, 17, 0, 420, Color3.fromRGB(72, 14, 8) },
    { "Лёд", "ice", nil, 10, 0, 520, Color3.fromRGB(150, 180, 205) },
    { "Матрица", "matrix", nil, 2, 0, 460, Color3.fromRGB(6, 42, 12) },
    { "Кровь", "blood", nil, 0, 0, 340, Color3.fromRGB(58, 6, 6) },
}

if setthreadidentity then pcall(setthreadidentity, 7) end

local function track(c) table.insert(genv().SleepConns, c) return c end

local function tw(o, t, p) TweenS:Create(o, TweenInfo.new(t), p):Play() end
local function twe(o, t, p, style, dir)
    TweenS:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), p):Play()
end

local function stealth(g)
    local h = nil
    if gethui then pcall(function() h = gethui() end) end
    local prot = protectgui or protect_gui or (syn and syn.protect_gui)
    if prot then pcall(prot, g) end
    if h and pcall(function() g.Parent = h end) then return true end
    return pcall(function() g.Parent = game:GetService("CoreGui") end)
end

local function weldTo(p0, p1, off, name)
    if not p0 or not p1 then return nil end
    local old = p1:FindFirstChild(name)
    if old then pcall(function() old:Destroy() end) end
    local w = Instance.new("Weld")
    w.Name = name
    w.Part0 = p0
    w.Part1 = p1
    w.C0 = off
    w.C1 = CFrame.new()
    w.Parent = p1
    return w
end

local function torsoOf(char)
    if not char then return nil end
    return char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
        or char:FindFirstChild("LowerTorso") or char:FindFirstChild("HumanoidRootPart")
end

local function normId(id)
    if not id then return nil end
    id = tostring(id):gsub("%s", "")
    if id == "" then return nil end
    if id:match("^%d+$") then return "rbxassetid://" .. id end
    if id:match("^rbxasset") then return id end
    return nil
end

local function bindSound()
    if not S.sndOn then return end
    local now = os.clock()
    if now - S.lastBind < 0.08 then return end
    S.lastBind = now
    local src = normId(S.sndId)
    if not src then return end
    local s = Instance.new("Sound")
    s.SoundId = src
    s.Volume = S.sndVol
    pcall(function() s.Parent = SoundS end)
    pcall(function() SoundS:PlayLocalSound(s) end)
    task.delay(4, function() pcall(function() s:Destroy() end) end)
end

local function addModel(out, seen, m)
    if not m or seen[m] or not m:IsA("Model") then return end
    if not m:FindFirstChildOfClass("Humanoid") or not m:FindFirstChild("Head") then return end
    seen[m] = true
    table.insert(out, m)
end

local function rescan()
    S.scanAt = os.clock()
    local out, seen = {}, {}
    for _, m in ipairs(WS:GetChildren()) do
        if m.Name == LP.Name or m.Name == LP.DisplayName then addModel(out, seen, m) end
    end
    S.scan = out
end

local function targets()
    if os.clock() - S.scanAt > 0.3 then rescan() end
    table.clear(S.list)
    table.clear(S.seen)
    addModel(S.list, S.seen, LP.Character)
    local cam = WS.CurrentCamera
    if cam and cam.CameraSubject then addModel(S.list, S.seen, cam.CameraSubject.Parent) end
    for _, m in ipairs(S.scan) do addModel(S.list, S.seen, m) end
    return S.list
end

local function myChar()
    local c = LP.Character
    if c and c:FindFirstChild("Head") then return c end
    if os.clock() - S.scanAt > 0.3 then rescan() end
    for _, m in ipairs(S.scan) do
        if m.Parent and m:FindFirstChild("Head") then return m end
    end
    return nil
end

local function hookPart(p)
    if S.hooked[p] then return end
    S.hooked[p] = true
    track(p:GetPropertyChangedSignal("Transparency"):Connect(function()
        if S.hidden and CONFIG.headless and p.Transparency ~= 1 then
            S.hidden = false
            pcall(function() p.Transparency = 1 end)
        end
    end))
end

local function setHidden(inst, on)
    if not inst then return end
    if on then
        if inst:GetAttribute("SleepOrig") == nil then
            pcall(function() inst:SetAttribute("SleepOrig", inst.Transparency) end)
        end
        S.hidden = true
        pcall(function() inst.Transparency = 1 end)
        S.hidden = false
    else
        local o = inst:GetAttribute("SleepOrig")
        if o == nil then o = 0 end
        S.hidden = true
        pcall(function() inst.Transparency = o end)
        S.hidden = false
        pcall(function() inst:SetAttribute("SleepOrig", nil) end)
    end
end

local function headParts(char)
    local h = char:FindFirstChild("Head")
    if not h then return {} end
    if h:IsA("BasePart") then return { h } end
    local out = {}
    for _, d in ipairs(h:GetDescendants()) do
        if d:IsA("BasePart") then table.insert(out, d) end
    end
    return out
end

local function applyHeadless(char, on)
    if not char then return end
    for _, p in ipairs(headParts(char)) do
        hookPart(p)
        setHidden(p, on)
        for _, d in ipairs(p:GetDescendants()) do
            if d:IsA("Decal") then setHidden(d, on) end
        end
    end
end

local function folder()
    if S.folder and S.folder.Parent then return S.folder end
    local f = WS:FindFirstChild("SleepParts")
    if not f then
        f = Instance.new("Folder")
        f.Name = "SleepParts"
        f.Parent = WS
    end
    S.folder = f
    return f
end

local function prep(p)
    p.Anchored = false
    p.CanCollide = false
    p.CanQuery = false
    p.CanTouch = false
    p.CastShadow = true
    pcall(function() p.Massless = true end)
end

-- ============================== АКСЕССУАР ==============================

local function accGrab(list)
    for _, o in ipairs(list) do
        if o:IsA("Accessory") or o:IsA("Hat") then return o end
    end
    for _, o in ipairs(list) do
        local d = o:FindFirstChildWhichIsA("Accessory", true) or o:FindFirstChildWhichIsA("Hat", true)
        if d then return d end
    end
    for _, o in ipairs(list) do
        if o:IsA("BasePart") then return o end
        local d = o:FindFirstChildWhichIsA("BasePart", true)
        if d then return d end
    end
    return nil
end

local function accLoad(id)
    if S.accCache[id] then return S.accCache[id] end
    local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. id) end)
    if ok and objs then
        local g = accGrab(objs)
        if g then S.accCache[id] = g return g end
    end
    local ok2, model = pcall(function() return game:GetService("InsertService"):LoadAsset(id) end)
    if ok2 and model then
        local g = accGrab(model:GetChildren())
        if g then S.accCache[id] = g return g end
    end
    return nil
end

local mountAcc

local function accLoadAsync(id)
    S.accGen = S.accGen + 1
    local gen = S.accGen
    S.accState = "loading"
    task.spawn(function()
        for _ = 1, 4 do
            if S.accGen ~= gen or S.accId ~= id then return end
            local ok, res = pcall(accLoad, id)
            if S.accGen ~= gen or S.accId ~= id then return end
            if ok and res then
                S.accTpl = res
                S.accState = "ready"
                pcall(mountAcc)
                return
            end
            task.wait(0.4)
        end
        S.accState = "failed"
    end)
end

local function handleOf(tpl)
    if tpl:IsA("Accessory") or tpl:IsA("Hat") then
        return tpl:FindFirstChild("Handle") or tpl:FindFirstChildWhichIsA("BasePart", true)
    end
    if tpl:IsA("BasePart") then return tpl end
    return tpl:FindFirstChildWhichIsA("BasePart", true)
end

local function accPartsOf(inst)
    local out = {}
    if inst:IsA("BasePart") then table.insert(out, inst) end
    for _, d in ipairs(inst:GetDescendants()) do
        if d:IsA("BasePart") or d:IsA("Decal") or d:IsA("Texture") then table.insert(out, d) end
    end
    return out
end

local function accAlphaApply()
    local n = S.accNode
    if not n then return end
    for _, p in ipairs(accPartsOf(n)) do
        local o = p:GetAttribute("SleepAccT")
        if o == nil then o = 0 end
        pcall(function() p.Transparency = math.max(o, S.accAlpha) end)
    end
end

local function headAttOf(head)
    for _, n in ipairs({ "HatAttachment", "AccessoryAttachment", "HatAttachment2" }) do
        local a = head:FindFirstChild(n)
        if a and a:IsA("Attachment") then return a end
    end
    return nil
end

local function handleAttOf(h)
    for _, n in ipairs({ "HatAttachment", "AccessoryAttachment", "HatAttachment2" }) do
        local a = h:FindFirstChild(n)
        if a and a:IsA("Attachment") then return a end
    end
    return nil
end

local function accOffsetFor(head, handle, att)
    local lift = CFrame.new(0, S.accOffsetY, 0)
    local ha = headAttOf(head)
    if ha then
        local base = ha.CFrame * lift
        if att then return base * att.CFrame:Inverse() end
        return base * CFrame.new(0, handle.Size.Y / 2, 0)
    end
    local top = CFrame.new(0, head.Size.Y / 2 - 0.05, 0) * lift
    if att then return top * att.CFrame:Inverse() end
    return top * CFrame.new(0, handle.Size.Y / 2, 0)
end

local function placeSubs()
    local h = S.accHandle
    if not h then return end
    for i = 1, #S.accSubs do
        local p = S.accSubs[i]
        local rel = p:GetAttribute("SleepRel")
        if rel and p.Parent then pcall(function() p.CFrame = h.CFrame * rel end) end
    end
end

local function headPartOf(char)
    if not char then return nil end
    local h = char:FindFirstChild("Head")
    if h then
        if h:IsA("BasePart") then return h end
        local inner = h:FindFirstChildWhichIsA("BasePart", true)
        if inner then return inner end
    end
    local hum = char:FindFirstChildOfClass("Humanoid")
    return hum and hum.RootPart
end

local function clearAcc()
    if S.accNode then pcall(function() S.accNode:Destroy() end) end
    S.accNode, S.accHandle, S.accHead, S.accAtt, S.accOffset = nil, nil, nil, nil, nil
    table.clear(S.accSubs)
end

function mountAcc()
    if S.accState ~= "ready" or not S.accTpl or S.accNode then return end
    local char = LP.Character or myChar()
    local head = headPartOf(char)
    if not char or not head then return end
    local src = handleOf(S.accTpl)
    if not src then S.accState = "failed" return end

    local node = Instance.new("Model")
    node.Name = "SleepHat"

    local handle = src:Clone()
    handle.Name = "Handle"
    handle:SetAttribute("SleepAccT", handle.Transparency)
    prep(handle)
    handle.Parent = node

    table.clear(S.accSubs)
    for _, d in ipairs(S.accTpl:GetDescendants()) do
        if d:IsA("BasePart") and d ~= src then
            local c = d:Clone()
            c:SetAttribute("SleepAccT", c.Transparency)
            prep(c)
            c:SetAttribute("SleepRel", handle.CFrame:Inverse() * c.CFrame)
            c.Parent = node
            table.insert(S.accSubs, c)
        end
    end

    for _, d in ipairs(node:GetDescendants()) do
        if d:IsA("JointInstance") or d:IsA("WeldConstraint") then pcall(function() d:Destroy() end) end
    end
    for _, c in ipairs(S.accSubs) do
        local w = Instance.new("WeldConstraint")
        w.Part0 = handle
        w.Part1 = c
        w.Parent = c
    end

    if #S.accSubs == 0 and (handle:GetAttribute("SleepAccT") or 0) >= 0.99 then
        handle:SetAttribute("SleepAccT", 0)
    end

    local att = handleAttOf(handle)
    S.accHead = head
    S.accHandle = handle
    S.accAtt = att
    S.accOffset = accOffsetFor(head, handle, att)
    handle.CFrame = head.CFrame * S.accOffset
    placeSubs()

    node.Parent = char
    S.accNode = node
    weldTo(head, handle, S.accOffset, "SleepAccWeld")
    pcall(accAlphaApply)
end

local function syncAcc()
    if not S.accNode or not S.accHandle then return end
    local head = headPartOf(LP.Character or myChar())
    if not head then return end
    if head ~= S.accHead or not S.accOffset then
        S.accHead = head
        S.accOffset = accOffsetFor(head, S.accHandle, S.accAtt)
        weldTo(head, S.accHandle, S.accOffset, "SleepAccWeld")
        S.accHandle.CFrame = head.CFrame * S.accOffset
        placeSubs()
        return
    end
    local w = S.accHandle:FindFirstChild("SleepAccWeld")
    if not w or w.Part0 ~= head then
        weldTo(head, S.accHandle, S.accOffset, "SleepAccWeld")
    end
    local want = head.CFrame * S.accOffset
    if (S.accHandle.CFrame.Position - want.Position).Magnitude > 0.01 then
        S.accHandle.CFrame = want
    end
    placeSubs()
end

local function setAcc(id)
    S.accGen = S.accGen + 1
    S.accId = id
    pcall(clearAcc)
    S.accTpl = nil
    S.accState = "idle"
    if id == 0 then return end
    S.accAlpha = 0
    if S.setters.accAlpha then pcall(S.setters.accAlpha, 0) end
    accLoadAsync(id)
end

local function reAcc()
    pcall(clearAcc)
    if S.accId == 0 then return end
    if S.accTpl then
        S.accState = "ready"
        pcall(mountAcc)
    else
        accLoadAsync(S.accId)
    end
end

-- ============================== КОРОБОКС ==============================

local LEG_LEFT = 139607673
local LEG_LEFT_MESH = "rbxassetid://139607673"
local LEG_R_MESH = "rbxassetid://101851696"
local LEG_R_TEX = "rbxassetid://101851254"
local LEG_MESH = { Right = 101851696 }
local LEG_TEX = { Right = 101851254 }
local LEG_RES = { done = false }

-- пропорции меша на 1 студень (фолбэк)
local function unitScale(mesh, tex, sm, handle)
    local per = Vector3.new(1, 0.5, 1)
    if sm and handle and handle:IsA("BasePart") then
        local sz = handle.Size
        local sc = sm.Scale
        per = Vector3.new(
            sc.X / math.max(sz.X, 0.01),
            sc.Y / math.max(sz.Y, 0.01),
            sc.Z / math.max(sz.Z, 0.01))
        if per.Y < 0.05 then per = Vector3.new(1, 0.5, 1) end
    end
    return per
end

-- тянем сам Handle шляпы со всеми размерами, Scale и Offset
local function resolveLeft()
    if LEG_RES.done then return LEG_RES end
    LEG_RES.done = true
    local ok, objs = pcall(function() return game:GetObjects("rbxassetid://" .. LEG_LEFT) end)
    if not ok or not objs then return LEG_RES end
    local h = nil
    for _, o in ipairs(objs) do
        if o:IsA("Accessory") or o:IsA("Hat") then
            h = o:FindFirstChild("Handle") or o:FindFirstChildWhichIsA("BasePart", true)
        elseif o:IsA("BasePart") then
            h = o
        else
            h = o:FindFirstChildWhichIsA("BasePart", true)
        end
        if h then break end
    end
    if not h then return LEG_RES end
    LEG_RES.handle = h
    local sm = h:FindFirstChildWhichIsA("SpecialMesh")
    if sm then
        LEG_RES.mesh = sm.MeshId
        LEG_RES.tex = sm.TextureId
    end
    return LEG_RES
end

local function legName(side)
    if side == "Left" then return "SleepKorbloxLegL" end
    return "SleepKorbloxLegR"
end

local function legMeshName(side)
    if side == "Left" then return "SleepKorbloxL" end
    return "SleepKorbloxR"
end

local function bodyPart(side)
    if side == "Left" then return Enum.BodyPart.LeftLeg end
    return Enum.BodyPart.RightLeg
end

local function legOn(side)
    if side == "Left" then return CONFIG.korbloxLeft end
    return CONFIG.korbloxRight
end

local function legParts(char, side)
    local upper = char:FindFirstChild(side .. "UpperLeg") or char:FindFirstChild(side .. " Leg")
        or char:FindFirstChild(side .. "Leg")
    local lower = char:FindFirstChild(side .. "LowerLeg") or char:FindFirstChild(side .. " Lower Leg")
    local foot = char:FindFirstChild(side .. "Foot") or char:FindFirstChild(side .. " Foot")
    return upper, lower, foot
end

local function findLeg(char, side)
    if not S.folder or not S.folder.Parent then return nil end
    for _, p in ipairs(S.folder:GetChildren()) do
        if p.Name == legName(side) and p:GetAttribute("SleepLeg") then
            local w = p:FindFirstChild("SleepKorbloxWeld")
            if w and w.Part0 and w.Part0:IsDescendantOf(char) then return p end
        end
    end
    return nil
end

local function legOk(char, side)
    if side == "Right" and char:FindFirstChild(legMeshName(side)) then return true end
    return findLeg(char, side) ~= nil
end

local function clearLeg(char, side)
    local cm = char:FindFirstChild(legMeshName(side))
    if cm then pcall(function() cm:Destroy() end) end
    local p = findLeg(char, side)
    if p then pcall(function() p:Destroy() end) end
    local upper, lower, foot = legParts(char, side)
    setHidden(upper, false)
    setHidden(lower, false)
    setHidden(foot, false)
    local saved = S.savedMesh[char]
    if saved and saved[side] then
        local d = saved[side]
        saved[side] = nil
        local m = Instance.new("CharacterMesh")
        m.BodyPart = bodyPart(side)
        m.MeshId = d.mesh
        m.OverlayTextureId = d.tex
        m.Parent = char
    end
end

local function buildLeg(char, side, upper, lower, foot)
    local torso = torsoOf(char)
    if not torso then return end

    local lift = side == "Left" and 0.6 or 0.3
    local top = upper.CFrame * CFrame.new(0, upper.Size.Y / 2 + lift, 0)
    local bottom
    if foot then
        bottom = foot.CFrame * CFrame.new(0, -foot.Size.Y / 2, 0)
    elseif lower then
        bottom = lower.CFrame * CFrame.new(0, -lower.Size.Y / 2, 0)
    else
        bottom = upper.CFrame * CFrame.new(0, -upper.Size.Y / 2, 0)
    end
    local delta = top.Position - bottom.Position
    local len = math.clamp(delta.Magnitude, 0.4, 40)
    local up = delta.Magnitude > 1e-3 and delta.Unit or Vector3.new(0, 1, 0)
    local mid = (top.Position + bottom.Position) / 2
    local w = math.clamp(math.max(upper.Size.X, upper.Size.Z) * 1.1, 0.2, 8)

    local mesh, tex, per, flip
    if side == "Left" then
        local r = resolveLeft()
        if r.mesh then
            mesh, tex, flip = r.mesh, r.tex, false
            per = r.per or Vector3.new(1, 0.5, 1)
        else
            mesh, tex, flip = LEG_R_MESH, LEG_R_TEX, true
            per = Vector3.new(1, 0.5, 1)
        end
    else
        mesh, tex, flip = LEG_R_MESH, LEG_R_TEX, false
        per = Vector3.new(1, 0.5, 1)
    end

    local part = Instance.new("Part")
    part.Name = legName(side)
    local sm = Instance.new("SpecialMesh", part)
    sm.MeshType = Enum.MeshType.FileMesh
    sm.MeshId = mesh
    if tex and tex ~= "" then sm.TextureId = tex end
    sm.Offset = Vector3.zero
    part.Size = Vector3.new(w, len, w)
    sm.Scale = Vector3.new(per.X * w, per.Y * len, per.Z * w)

    local dir = upper.CFrame.RightVector
    if flip then dir = -dir end
    part.CFrame = CFrame.lookAt(mid, mid + dir, up)

    prep(part)
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part:SetAttribute("SleepLeg", true)
    part:SetAttribute("SleepRel", torso.CFrame:Inverse() * part.CFrame)
    part.Parent = folder()

    weldTo(torso, part, part:GetAttribute("SleepRel"), "SleepKorbloxWeld")

    setHidden(upper, true)
    setHidden(lower, true)
    setHidden(foot, true)
end

-- левая нога: клон Handle шляпы как есть, посадка по креплению на голове
local function buildLeft(char, upper, lower, foot)
    local torso = torsoOf(char)
    local head = headPartOf(char)
    if not torso or not head then return end

    local r = resolveLeft()
    local part, rel

    if r.handle then
        part = r.handle:Clone()
        part.Name = legName("Left")
        for _, d in ipairs(part:GetDescendants()) do
            if d:IsA("JointInstance") or d:IsA("WeldConstraint") then pcall(function() d:Destroy() end) end
        end
        local hatt = handleAttOf(part)
        local ha = headAttOf(head)
        local base
        if ha then
            base = ha.CFrame
        else
            base = head.CFrame * CFrame.new(0, head.Size.Y / 2 - 0.05, 0)
        end
        local world = hatt and (base * hatt.CFrame:Inverse()) or base
        rel = torso.CFrame:Inverse() * world
        part.CFrame = world
    else
        local base = Vector3.new(0.42, 2, 0.42)
        local top = upper.CFrame * CFrame.new(0, upper.Size.Y / 2 + 0.55, 0)
        local bottom
        if foot then
            bottom = foot.CFrame * CFrame.new(0, -foot.Size.Y / 2, 0)
        elseif lower then
            bottom = lower.CFrame * CFrame.new(0, -lower.Size.Y / 2, 0)
        else
            bottom = upper.CFrame * CFrame.new(0, -upper.Size.Y / 2, 0)
        end
        local full = math.clamp((bottom.Position - top.Position).Magnitude, 0.5, 40)
        local len = math.clamp(full * 0.66, 0.4, 30)
        local down = (bottom.Position - top.Position)
        down = down.Magnitude > 1e-3 and down.Unit or Vector3.new(0, -1, 0)
        local axis = (down + (-torso.CFrame.RightVector) * 0.22)
        axis = axis.Magnitude > 1e-3 and axis.Unit or Vector3.new(0, -1, 0)
        local mid = top.Position + axis * (len / 2)

        part = Instance.new("Part")
        part.Name = legName("Left")
        local sm = Instance.new("SpecialMesh", part)
        sm.MeshType = Enum.MeshType.FileMesh
        sm.MeshId = r.mesh or LEG_LEFT_MESH
        local tex = r.tex or LEG_R_TEX
        if tex and tex ~= "" then sm.TextureId = tex end
        sm.Offset = Vector3.zero
        part.Size = base
        sm.Scale = Vector3.new(1, len / base.Y, 1)
        part.CFrame = CFrame.lookAt(mid, mid + torso.CFrame.LookVector, -axis)
        rel = torso.CFrame:Inverse() * part.CFrame
    end

    prep(part)
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part:SetAttribute("SleepLeg", true)
    part:SetAttribute("SleepRel", rel)
    part.Parent = folder()

    weldTo(torso, part, rel, "SleepKorbloxWeld")

    setHidden(upper, true)
    setHidden(lower, true)
    setHidden(foot, true)
end

local function applyLeg(char, side, on)
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hum then return end

    if not on then
        clearLeg(char, side)
        if S.charMode[char] then S.charMode[char][side] = nil end
        if S.cmTries[char] then S.cmTries[char][side] = nil end
        return
    end
    if legOk(char, side) then return end

    if side == "Left" then
        local upper, lower, foot = legParts(char, side)
        if not upper then return end
        buildLeft(char, upper, lower, foot)
        return
    end

    S.charMode[char] = S.charMode[char] or {}
    S.cmTries[char] = S.cmTries[char] or {}
    local mode = S.charMode[char][side]

    if hum.RigType == Enum.HumanoidRigType.R6 and mode ~= "weld" then
        S.cmTries[char][side] = (S.cmTries[char][side] or 0) + 1
        if S.cmTries[char][side] > 5 then
            S.charMode[char][side] = "weld"
        else
            for _, d in ipairs(char:GetChildren()) do
                if d:IsA("CharacterMesh") and d.BodyPart == bodyPart(side) and not d.Name:match("^SleepKorblox") then
                    S.savedMesh[char] = S.savedMesh[char] or {}
                    S.savedMesh[char][side] = { mesh = d.MeshId, tex = d.OverlayTextureId }
                    pcall(function() d:Destroy() end)
                    break
                end
            end
            local m = Instance.new("CharacterMesh")
            m.Name = legMeshName(side)
            m.BodyPart = bodyPart(side)
            m.MeshId = LEG_MESH[side]
            m.OverlayTextureId = LEG_TEX[side]
            m.Parent = char
            return
        end
    end

    local upper, lower, foot = legParts(char, side)
    if not upper then return end
    buildLeg(char, side, upper, lower, foot)
end

local function syncLegs()
    if not S.folder or not S.folder.Parent then return end
    local kids = S.folder:GetChildren()
    if #kids == 0 then return end
    local char = LP.Character or myChar()
    if not char then return end
    local torso = torsoOf(char)
    if not torso then return end
    for _, p in ipairs(kids) do
        local rel = p:GetAttribute("SleepRel")
        if rel and p:GetAttribute("SleepLeg") then
            local w = p:FindFirstChild("SleepKorbloxWeld")
            if not w or w.Part0 ~= torso then weldTo(torso, p, rel, "SleepKorbloxWeld") end
            local want = torso.CFrame * rel
            if (p.CFrame.Position - want.Position).Magnitude > 0.01 then
                pcall(function() p.CFrame = want end)
            end
        end
    end
end

local function cleanParts(list)
    if not S.folder or not S.folder.Parent then return end
    for _, p in ipairs(S.folder:GetChildren()) do
        local alive = false
        local w = p:FindFirstChild("SleepKorbloxWeld")
        if w and w.Part0 then
            for _, c in ipairs(list) do
                if w.Part0:IsDescendantOf(c) then alive = true break end
            end
        end
        if not alive then pcall(function() p:Destroy() end) end
    end
end

-- ============================== НОКЛИП / ЗАЩИТА ==============================

local function unstick(char)
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = hum and hum.RootPart
    if not root then return end
    local rp = RaycastParams.new()
    rp.FilterType = Enum.RaycastFilterType.Exclude
    rp.FilterDescendantsInstances = { char }
    local hit = WS:Raycast(root.Position + Vector3.new(0, 300, 0), Vector3.new(0, -700, 0), rp)
    if hit and hit.Position.Y > root.Position.Y + 1.5 then
        char:PivotTo(char:GetPivot() + Vector3.new(0, math.min(hit.Position.Y - root.Position.Y + 3, 400), 0))
    end
end

local function setNoClip(char, on)
    if on then
        if char then
            for _, d in ipairs(char:GetDescendants()) do
                if d:IsA("BasePart") then
                    if S.noclipSaved[d] == nil then S.noclipSaved[d] = d.CanCollide end
                    pcall(function() d.CanCollide = false end)
                end
            end
        end
        return
    end
    for d, o in pairs(S.noclipSaved) do
        if d.Parent then pcall(function() d.CanCollide = o end) end
    end
    table.clear(S.noclipSaved)
    local mine = LP.Character or myChar()
    if mine then pcall(unstick, mine) end
end

local HAZ = { "kill", "damage", "dmg", "hurt", "lava", "spike", "saw", "trap", "hazard",
    "death", "die", "void", "poison", "acid", "burn", "crush", "checkpoint", "reset", "teleport" }

local function isHaz(name)
    local n = name:lower()
    for _, h in ipairs(HAZ) do
        if n:find(h, 1, true) then return true end
    end
    return false
end

local function protect(d, on)
    if not d:IsA("BasePart") then return end
    local char = LP.Character
    if char and d:IsDescendantOf(char) then return end
    if on then
        if not isHaz(d.Name) then return end
        if d:GetAttribute("SleepTouch") == nil then
            pcall(function() d:SetAttribute("SleepTouch", d.CanTouch) end)
        end
        pcall(function() d.CanTouch = false end)
    else
        local o = d:GetAttribute("SleepTouch")
        if o ~= nil then
            pcall(function() d.CanTouch = o end)
            pcall(function() d:SetAttribute("SleepTouch", nil) end)
        end
    end
end

local function scanHaz()
    local n = 0
    for _, d in ipairs(WS:GetDescendants()) do
        if d:IsA("BasePart") and isHaz(d.Name) then
            protect(d, true)
            n = n + 1
            if n > 8000 then break end
        end
    end
end

local function clearHaz()
    for _, d in ipairs(WS:GetDescendants()) do
        if d:IsA("BasePart") and d:GetAttribute("SleepTouch") ~= nil then protect(d, false) end
    end
end

-- ============================== АУРА ==============================

local function hue(h) return Color3.fromHSV(h % 1, 1, 1) end
local function seq(p)
    return ColorSequence.new({
        ColorSequenceKeypoint.new(0, hue(p)),
        ColorSequenceKeypoint.new(0.5, hue(p + 0.33)),
        ColorSequenceKeypoint.new(1, hue(p + 0.66)),
    })
end
local function auraColor(off)
    if S.auraMode == "rainbow" then return hue(S.hue + (off or 0)) end
    return S.auraTint
end
local function auraSeq()
    if S.auraMode == "rainbow" then return seq(S.hue) end
    return ColorSequence.new(S.auraTint)
end

local function clearAura()
    if S.auraParts then
        for _, o in ipairs(S.auraParts) do pcall(function() o:Destroy() end) end
    end
    S.auraChar, S.auraParts, S.auraSpins = nil, nil, nil
end

local function applyAura(char, on)
    if not on then clearAura() return end
    if not char or S.auraChar == char then return end
    clearAura()
    local hum = char:FindFirstChildOfClass("Humanoid")
    local root = (hum and hum.RootPart) or char.PrimaryPart
    if not root then return end

    local spec
    for _, st in ipairs(STYLES) do
        if st[1] == S.auraStyle then spec = st[2] break end
    end
    spec = spec or STYLES[1][2]
    local sz = S.auraSize
    local made = {}

    local att = Instance.new("Attachment")
    att.Name = "SleepAuraAtt"
    att.Orientation = Vector3.new(-90, 0, 0)
    att.Parent = root
    table.insert(made, att)

    local function emitter(parent)
        local e = Instance.new("ParticleEmitter")
        e.Texture = spec.tex or SPARK
        e.LightEmission = 1
        e.LightInfluence = 0
        e.Color = auraSeq()
        e.Rate = spec.rate * sz
        e.Lifetime = NumberRange.new(spec.life[1], spec.life[2])
        e.Speed = NumberRange.new(spec.speed[1], spec.speed[2])
        e.Drag = spec.drag or 0
        e.Acceleration = spec.accel or Vector3.new()
        if spec.sphere then
            e.Shape = Enum.ParticleEmitterShape.Sphere
            e.ShapeStyle = spec.vol and Enum.ParticleEmitterShapeStyle.Volume or Enum.ParticleEmitterShapeStyle.Surface
            e.ShapeRadius = spec.radius or 2
        else
            e.Shape = Enum.ParticleEmitterShape.Disc
            e.ShapeStyle = Enum.ParticleEmitterShapeStyle.Surface
            e.ShapePartial = 1
        end
        local kp = {}
        table.insert(kp, NumberSequenceKeypoint.new(0, spec.size[1] * sz))
        if spec.size[2] and spec.size[2] > 0 then table.insert(kp, NumberSequenceKeypoint.new(0.5, spec.size[2] * sz)) end
        table.insert(kp, NumberSequenceKeypoint.new(1, 0))
        e.Size = NumberSequence.new(kp)
        local tp = {}
        table.insert(tp, NumberSequenceKeypoint.new(0, spec.transp[1]))
        if spec.transp[2] then table.insert(tp, NumberSequenceKeypoint.new(0.5, spec.transp[2])) end
        table.insert(tp, NumberSequenceKeypoint.new(1, 1))
        e.Transparency = NumberSequence.new(tp)
        if spec.rot then e.RotSpeed = NumberRange.new(spec.rot[1], spec.rot[2]) end
        if spec.pulse then e:SetAttribute("SleepPulse", true) end
        e:SetAttribute("SleepRate", e.Rate)
        e.Parent = parent
        table.insert(made, e)
        return e
    end

    local spins = {}
    local function spin(radius, y, phase)
        local a = Instance.new("Attachment")
        a:SetAttribute("R", radius)
        a:SetAttribute("Y", y)
        a:SetAttribute("Ph", phase)
        a.CFrame = CFrame.new(0, y, 0) * CFrame.Angles(0, phase, 0) * CFrame.new(radius, 0, 0)
        a.Parent = root
        table.insert(made, a)
        table.insert(spins, a)
        return a
    end

    if spec.three then
        for i = 1, 3 do
            local s = spin(1.9 + i * 0.15, 0.4 * (i - 2), (i - 1) * 2.1)
            emitter(s)
        end
    elseif spec.spin then
        emitter(spin(spec.spin, 0, 0))
    elseif spec.disc then
        local d = Instance.new("Attachment")
        d.Orientation = Vector3.new(-90, 0, 0)
        d.Position = Vector3.new(0, spec.disc, 0)
        d.Parent = root
        table.insert(made, d)
        emitter(d)
    else
        emitter(att)
    end

    local light = Instance.new("PointLight")
    light.Brightness = 2
    light.Range = 12
    light.Color = auraColor()
    light.Parent = att
    table.insert(made, light)

    local hl = Instance.new("Highlight")
    hl.Adornee = char
    hl.FillTransparency = 0.72
    hl.OutlineTransparency = 0.25
    hl.DepthMode = Enum.HighlightDepthMode.Occluded
    hl.FillColor = auraColor()
    hl.OutlineColor = auraColor(0.5)
    hl.Parent = char
    table.insert(made, hl)

    S.auraChar = char
    S.auraParts = made
    S.auraSpins = spins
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
        if S.auraOn and S.auraParts and S.auraChar then
            if S.auraMode == "rainbow" then
                S.hue = (S.hue + dt * 0.22 * S.auraSpeed) % 1
                local c = auraColor()
                local s = seq(S.hue)
                for _, o in ipairs(S.auraParts) do
                    if o:IsA("Highlight") then
                        o.FillColor = c
                        o.OutlineColor = hue(S.hue + 0.5)
                    elseif o:IsA("PointLight") then
                        o.Color = c
                    elseif o:IsA("ParticleEmitter") then
                        o.Color = s
                    end
                end
            end
            if S.auraSpins then
                local ph = t * S.auraSpeed * 1.6
                for _, a in ipairs(S.auraSpins) do
                    if a.Parent then
                        a.CFrame = CFrame.new(0, a:GetAttribute("Y"), 0)
                            * CFrame.Angles(0, ph + a:GetAttribute("Ph"), 0)
                            * CFrame.new(a:GetAttribute("R"), 0, 0)
                    end
                end
            end
            local mod = 0.55 + 0.45 * math.sin(t * 5 * S.auraSpeed)
            for _, o in ipairs(S.auraParts) do
                if o:IsA("ParticleEmitter") and o:GetAttribute("SleepPulse") then
                    o.Rate = (o:GetAttribute("SleepRate") or 20) * mod
                end
            end
        end
    end
end)

-- ============================== FOV ==============================

local function applyFov()
    local cam = WS.CurrentCamera
    if not cam then return end
    if math.abs(cam.FieldOfView - S.fov) > 0.2 then
        S.fovW = true
        pcall(function() cam.FieldOfView = S.fov end)
        S.fovW = false
    end
end

local function bindCam(cam)
    if not cam then return end
    track(cam:GetPropertyChangedSignal("FieldOfView"):Connect(function()
        if S.fovW then return end
        if math.abs(cam.FieldOfView - S.fov) > 0.2 then
            S.fovW = true
            pcall(function() cam.FieldOfView = S.fov end)
            S.fovW = false
        end
    end))
end

bindCam(WS.CurrentCamera)
track(WS:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
    bindCam(WS.CurrentCamera)
    applyFov()
end))

-- ============================== ПРЫЖОК ==============================

local function jumpNow(auto)
    if not CONFIG.infJump then return end
    local now = os.clock()
    if now - S.lastJump < (auto and 0.15 or 0.04) then return end
    local char = LP.Character or myChar()
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not hum or hum.Health <= 0 then return end
    local root = hum.RootPart
    if not root then return end
    if hum.FloorMaterial ~= Enum.Material.Air then
        S.airJumps = 0
    else
        if CONFIG.jumpLimit >= 0 and S.airJumps >= CONFIG.jumpLimit then return end
        S.airJumps = S.airJumps + 1
    end
    S.lastJump = now
    pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end)
    local jp = hum.JumpPower
    if not hum.UseJumpPower then jp = math.sqrt(2 * WS.Gravity * hum.JumpHeight) end
    if jp and jp > 0 and root.AssemblyLinearVelocity.Y < jp * 0.95 then
        root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, jp, root.AssemblyLinearVelocity.Z)
    end
end

track(UIS.JumpRequest:Connect(function() pcall(jumpNow) end))

-- ============================== НЕБО ==============================

local function saveSky()
    if S.skySaved then return end
    S.skySaved = {
        sky = Lighting:FindFirstChildOfClass("Sky"),
        ambient = Lighting.Ambient, outdoor = Lighting.OutdoorAmbient,
        brightness = Lighting.Brightness, fog = Lighting.FogColor,
        fogStart = Lighting.FogStart, fogEnd = Lighting.FogEnd, clock = Lighting.ClockTime,
    }
end

local function restoreSky()
    if S.ourSky then pcall(function() S.ourSky:Destroy() end) S.ourSky = nil end
    local s = S.skySaved
    if not s then return end
    S.skySaved = nil
    if s.sky and not s.sky.Parent then pcall(function() s.sky.Parent = Lighting end) end
    pcall(function()
        Lighting.Ambient = s.ambient
        Lighting.OutdoorAmbient = s.outdoor
        Lighting.Brightness = s.brightness
        Lighting.FogColor = s.fog
        Lighting.FogStart = s.fogStart
        Lighting.FogEnd = s.fogEnd
        Lighting.ClockTime = s.clock
    end)
end

local function applySky(key)
    local preset
    for _, p in ipairs(SKIES) do
        if p[2] == key then preset = p break end
    end
    S.skyMode = key
    if not preset then restoreSky() return end
    saveSky()
    if S.ourSky then pcall(function() S.ourSky:Destroy() end) S.ourSky = nil end
    local gameSky = Lighting:FindFirstChildOfClass("Sky")
    if gameSky and gameSky ~= S.skySaved.sky then pcall(function() gameSky.Parent = nil end) end
    if S.skySaved.sky then pcall(function() S.skySaved.sky.Parent = nil end) end

    S.skyFog = preset[6]
    S.skyStars = preset[5]
    S.skyTint = preset[7]

    if preset[3] then
        S.ourSky = Instance.new("Sky")
        S.ourSky.SkyboxBk = preset[3].Bk
        S.ourSky.SkyboxDn = preset[3].Dn
        S.ourSky.SkyboxFt = preset[3].Ft
        S.ourSky.SkyboxLf = preset[3].Lf
        S.ourSky.SkyboxRt = preset[3].Rt
        S.ourSky.SkyboxUp = preset[3].Up
        S.ourSky.StarCount = S.skyStars
        S.ourSky.Parent = Lighting
    end
    Lighting.ClockTime = preset[4]
    Lighting.FogColor = S.skyTint
    Lighting.FogStart = 0
    Lighting.FogEnd = S.skyFog
end

track(Lighting.ChildAdded:Connect(function(d)
    if S.skyMode == "off" then return end
    if d:IsA("Sky") and d ~= S.ourSky then
        task.defer(function()
            if S.skyMode ~= "off" and d.Parent then pcall(function() d.Parent = nil end) end
        end)
    end
end))

-- ============================== FPS / ЦВЕТ ==============================

local function isFx(d)
    return d:IsA("ParticleEmitter") or d:IsA("Beam") or d:IsA("Trail")
        or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles")
end

local function ours(d)
    local p = d.Parent
    local n = 0
    while p and n < 4 do
        if p:GetAttribute("SleepAura") or p.Name == "SleepHat" then return true end
        p = p.Parent
        n = n + 1
    end
    return false
end

local function killFx(d)
    if ours(d) or not d.Enabled then return end
    d.Enabled = false
    table.insert(S.killedFx, d)
end

local function syncFps()
    if CONFIG.boost then
        if not S.orig.done then
            S.orig.done = true
            pcall(function() S.orig.q = settings().Rendering.QualityLevel end)
            S.orig.shadow = Lighting.GlobalShadows
        end
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        if CONFIG.shadowsOff then
            Lighting.GlobalShadows = false
            Lighting.EnvironmentDiffuseScale = 0
            Lighting.EnvironmentSpecularScale = 0
        end
        if CONFIG.fxOff then
            for _, d in ipairs(Lighting:GetChildren()) do
                if d:IsA("PostEffect") then killFx(d) end
            end
        end
        if CONFIG.partsOff then
            local n = 0
            for _, d in ipairs(WS:GetDescendants()) do
                if isFx(d) and d.Enabled and not ours(d) then
                    d.Enabled = false
                    table.insert(S.killedParts, d)
                    n = n + 1
                    if n > 6000 then break end
                end
            end
        end
    else
        pcall(function() settings().Rendering.QualityLevel = S.orig.q or Enum.QualityLevel.Automatic end)
        Lighting.GlobalShadows = S.orig.shadow ~= false
        Lighting.EnvironmentDiffuseScale = 1
        Lighting.EnvironmentSpecularScale = 1
        for _, d in ipairs(S.killedFx) do
            if d.Parent then pcall(function() d.Enabled = true end) end
        end
        table.clear(S.killedFx)
        for _, d in ipairs(S.killedParts) do
            if d.Parent then pcall(function() d.Enabled = true end) end
        end
        table.clear(S.killedParts)
    end
    if setfpscap then pcall(setfpscap, CONFIG.boost and CONFIG.cap or 9999) end
end

local function gradeApply()
    local cc = S.grade
    if not cc or not cc.Parent then return end
    pcall(function()
        cc.Brightness = math.clamp(S.bright + (S.gamma - 1) * 0.3, -1, 1)
        cc.Contrast = math.clamp(S.contrast - (S.gamma - 1) * 0.2, -1, 1)
    end)
end

local function ensureGrade()
    if S.grade and S.grade.Parent then return end
    local cc = Instance.new("ColorCorrectionEffect")
    cc.Name = "SleepGrade"
    cc.Parent = Lighting
    S.grade = cc
    gradeApply()
end

-- ============================== ФИКСАЦИЯ ==============================

local function enforce()
    if not S.folder or not S.folder.Parent then pcall(folder) end
    local list = targets()
    for _, char in ipairs(list) do
        if CONFIG.headless then pcall(applyHeadless, char, true) end
        if CONFIG.korbloxRight then pcall(applyLeg, char, "Right", true) end
        if CONFIG.korbloxLeft then pcall(applyLeg, char, "Left", true) end
    end
    if #list > 0 then pcall(cleanParts, list) end
    if S.auraOn then
        local mine = LP.Character or myChar()
        if mine then pcall(applyAura, mine, true) end
    end
    if S.accId ~= 0 then
        if S.accState == "ready" then
            if S.accNode then
                pcall(syncAcc)
            else
                pcall(mountAcc)
            end
        elseif S.accState == "idle" then
            accLoadAsync(S.accId)
        elseif S.accState == "failed" then
            S.accTry = S.accTry + 1
            if S.accTry > 60 then
                S.accTry = 0
                accLoadAsync(S.accId)
            end
        end
    end
    pcall(applyFov)
end

track(RunS.RenderStepped:Connect(function(dt)
    if S.accNode then pcall(syncAcc) end
    pcall(syncLegs)
    if CONFIG.force then
        pcall(enforce)
    else
        S.enfAcc = S.enfAcc + dt
        if S.enfAcc >= 0.1 then
            S.enfAcc = 0
            pcall(enforce)
        end
    end
end))

-- ============================== ПЕРСОНАЖ ==============================

local function watchChar(char)
    if not char or S.watched[char] then return end
    S.watched[char] = true
    S.cmTries[char] = nil
    S.charMode[char] = nil
    S.airJumps = 0
    S.accState = S.accTpl and "ready" or "idle"

    enforce()
    for _, d in ipairs({ 0.2, 0.6, 1.2, 2.4 }) do task.delay(d, enforce) end

    track(char.DescendantAdded:Connect(function(d)
        if d:IsA("BasePart") then
            hookPart(d)
            if CONFIG.noclip then pcall(setNoClip, char, true) end
        end
        task.defer(enforce)
    end))

    track(char.AncestryChanged:Connect(function() task.defer(enforce) end))

    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        track(hum:GetPropertyChangedSignal("Health"):Connect(function()
            if CONFIG.god and hum.Health > 0 and hum.Health < hum.MaxHealth then
                pcall(function() hum.Health = hum.MaxHealth end)
            end
        end))
        track(hum.Died:Connect(function()
            for _, d in ipairs({ 0.3, 1 }) do task.delay(d, enforce) end
        end))
    end
end

if LP.Character then watchChar(LP.Character) end
track(LP.CharacterAdded:Connect(watchChar))
track(LP.CharacterAppearanceLoaded:Connect(enforce))

task.spawn(function()
    while true do
        task.wait(0.4)
        local c = myChar()
        if c and not S.watched[c] then watchChar(c) end
        if LP.Character and LP.Character ~= S.lastChar then
            S.lastChar = LP.Character
            watchChar(LP.Character)
        end
    end
end)

track(WS.ChildAdded:Connect(function(m)
    if m:IsA("Model") and (m.Name == LP.Name or m.Name == LP.DisplayName) then
        task.defer(function() watchChar(m) end)
    end
end))

-- ============================== МЕНЮ ==============================

local function ripple(parent)
    local r = Instance.new("Frame")
    r.Size = UDim2.fromOffset(6, 6)
    r.Position = UDim2.new(0.5, -3, 0.5, -3)
    r.BackgroundColor3 = ACCENT
    r.BackgroundTransparency = 0.65
    r.BorderSizePixel = 0
    r.ZIndex = 6
    r.Parent = parent
    Instance.new("UICorner", r).CornerRadius = UDim.new(1, 0)
    TweenS:Create(r, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        Size = UDim2.fromOffset(240, 240),
        Position = UDim2.new(0.5, -120, 0.5, -120),
        BackgroundTransparency = 1,
    }):Play()
    task.delay(0.55, function() pcall(function() r:Destroy() end) end)
end

local function status(text, color)
    if not S.statusLabel then return end
    S.statusToken = S.statusToken + 1
    local token = S.statusToken
    S.statusLabel.Text = text
    S.statusLabel.TextColor3 = color or ACCENT
    S.statusLabel.Position = UDim2.fromOffset(6, 2)
    tw(S.statusLabel, 0.12, { TextTransparency = 0 })
    twe(S.statusLabel, 0.22, { Position = UDim2.fromOffset(6, 0) })
    task.delay(2, function()
        if S.statusToken == token then tw(S.statusLabel, 0.5, { TextTransparency = 1 }) end
    end)
end

local function head(text)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -8, 0, 16)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.GothamBold
    l.TextSize = 9
    l.TextColor3 = SUB
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Text = text
    l.Parent = S.panel
end

local function row(text, def, cb)
    local r = Instance.new("Frame")
    r.Size = UDim2.new(1, -8, 0, 28)
    r.BackgroundColor3 = ROW
    r.BorderSizePixel = 0
    r.ClipsDescendants = true
    r.Parent = S.panel
    Instance.new("UICorner", r).CornerRadius = UDim.new(0, 8)
    local sc = Instance.new("UIScale", r)

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -56, 1, 0)
    l.Position = UDim2.fromOffset(10, 0)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.GothamSemibold
    l.TextSize = 11
    l.TextColor3 = TEXT
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Text = text
    l.Parent = r

    local sw = Instance.new("Frame")
    sw.Size = UDim2.fromOffset(30, 15)
    sw.Position = UDim2.new(1, -40, 0.5, -7)
    sw.BackgroundColor3 = def and ACCENT or OFF
    sw.BorderSizePixel = 0
    sw.Parent = r
    Instance.new("UICorner", sw).CornerRadius = UDim.new(1, 0)

    local kn = Instance.new("Frame")
    kn.Size = UDim2.fromOffset(9, 9)
    kn.Position = def and UDim2.fromOffset(18, 3) or UDim2.fromOffset(3, 3)
    kn.BackgroundColor3 = Color3.new(1, 1, 1)
    kn.BorderSizePixel = 0
    kn.Parent = sw
    Instance.new("UICorner", kn).CornerRadius = UDim.new(1, 0)

    local b = Instance.new("TextButton")
    b.Size = UDim2.fromScale(1, 1)
    b.BackgroundTransparency = 1
    b.Text = ""
    b.Parent = r

    local state = def
    local function paint(v)
        tw(sw, 0.16, { BackgroundColor3 = v and ACCENT or OFF })
        twe(kn, 0.2, { Position = v and UDim2.fromOffset(18, 3) or UDim2.fromOffset(3, 3) }, Enum.EasingStyle.Back)
    end

    b.MouseButton1Click:Connect(function()
        state = not state
        paint(state)
        task.spawn(function() pcall(cb, state) end)
    end)
    b.MouseButton1Down:Connect(function()
        ripple(r)
        twe(sc, 0.09, { Scale = 0.985 })
    end)
    b.MouseButton1Up:Connect(function() twe(sc, 0.16, { Scale = 1.015 }) end)
    b.MouseEnter:Connect(function()
        tw(r, 0.14, { BackgroundColor3 = ROW:Lerp(Color3.new(1, 1, 1), 0.08) })
        twe(sc, 0.16, { Scale = 1.015 })
    end)
    b.MouseLeave:Connect(function()
        tw(r, 0.16, { BackgroundColor3 = ROW })
        twe(sc, 0.16, { Scale = 1 })
    end)

    return function(v)
        state = v
        paint(v)
        task.spawn(function() pcall(cb, v) end)
    end
end

local function btn(text, cb, accent)
    local r = Instance.new("Frame")
    r.Size = UDim2.new(1, -8, 0, 26)
    r.BackgroundColor3 = ROW
    r.BorderSizePixel = 0
    r.ClipsDescendants = true
    r.Parent = S.panel
    Instance.new("UICorner", r).CornerRadius = UDim.new(0, 8)
    local sc = Instance.new("UIScale", r)

    local l = Instance.new("TextLabel")
    l.Size = UDim2.fromScale(1, 1)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.GothamSemibold
    l.TextSize = 10
    l.TextColor3 = accent and ACCENT or TEXT
    l.Text = text
    l.Parent = r

    local b = Instance.new("TextButton")
    b.Size = UDim2.fromScale(1, 1)
    b.BackgroundTransparency = 1
    b.Text = ""
    b.Parent = r
    b.MouseButton1Click:Connect(function()
        tw(l, 0.1, { TextColor3 = OKC })
        task.delay(0.25, function() tw(l, 0.2, { TextColor3 = accent and ACCENT or TEXT }) end)
        task.spawn(function() pcall(cb) end)
    end)
    b.MouseButton1Down:Connect(function()
        ripple(r)
        twe(sc, 0.09, { Scale = 0.985 })
    end)
    b.MouseButton1Up:Connect(function() twe(sc, 0.16, { Scale = 1.015 }) end)
    b.MouseEnter:Connect(function()
        tw(r, 0.14, { BackgroundColor3 = ROW:Lerp(Color3.new(1, 1, 1), 0.08) })
        twe(sc, 0.16, { Scale = 1.015 })
    end)
    b.MouseLeave:Connect(function()
        tw(r, 0.16, { BackgroundColor3 = ROW })
        twe(sc, 0.16, { Scale = 1 })
    end)
end

local function chip(parent, text, cb, color)
    local b = Instance.new("TextButton")
    b.BackgroundColor3 = ROW
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.ClipsDescendants = true
    b.Font = Enum.Font.GothamBold
    b.TextSize = 9
    b.TextColor3 = TEXT
    b.Text = text
    b.Parent = parent
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    local sc = Instance.new("UIScale", b)
    if typeof(color) == "Color3" then
        local dot = Instance.new("Frame")
        dot.Size = UDim2.fromOffset(7, 7)
        dot.Position = UDim2.new(0, 4, 0.5, -3)
        dot.BackgroundColor3 = color
        dot.BorderSizePixel = 0
        dot.ZIndex = 2
        dot.Parent = b
        Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
        b.Text = "   " .. text
    end
    b.MouseButton1Click:Connect(function()
        tw(b, 0.1, { BackgroundColor3 = ACCENT, TextColor3 = BG })
        task.delay(0.22, function() tw(b, 0.24, { BackgroundColor3 = ROW, TextColor3 = TEXT }) end)
        task.spawn(function() pcall(cb) end)
    end)
    b.MouseButton1Down:Connect(function() twe(sc, 0.09, { Scale = 0.94 }) end)
    b.MouseButton1Up:Connect(function() twe(sc, 0.16, { Scale = 1.04 }) end)
    b.MouseEnter:Connect(function()
        tw(b, 0.14, { BackgroundColor3 = ROW:Lerp(Color3.new(1, 1, 1), 0.1) })
        twe(sc, 0.16, { Scale = 1.04 })
    end)
    b.MouseLeave:Connect(function()
        tw(b, 0.16, { BackgroundColor3 = ROW })
        twe(sc, 0.16, { Scale = 1 })
    end)
end

local function grid(rows, cols)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, -8, 0, rows * 28)
    f.BackgroundTransparency = 1
    f.Parent = S.panel
    local g = Instance.new("UIGridLayout", f)
    g.CellSize = UDim2.new(1 / cols, -3, 0, 24)
    g.CellPadding = UDim2.fromOffset(3, 3)
    return f
end

local function slider(text, min, max, def, cb, fmt)
    local r = Instance.new("Frame")
    r.Size = UDim2.new(1, -8, 0, 38)
    r.BackgroundColor3 = ROW
    r.BorderSizePixel = 0
    r.Parent = S.panel
    Instance.new("UICorner", r).CornerRadius = UDim.new(0, 8)

    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(1, -52, 0, 14)
    l.Position = UDim2.fromOffset(10, 5)
    l.BackgroundTransparency = 1
    l.Font = Enum.Font.GothamSemibold
    l.TextSize = 10
    l.TextColor3 = TEXT
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Text = text
    l.Parent = r

    local v = Instance.new("TextLabel")
    v.Size = UDim2.fromOffset(44, 14)
    v.Position = UDim2.new(1, -52, 0, 5)
    v.BackgroundTransparency = 1
    v.Font = Enum.Font.GothamBold
    v.TextSize = 10
    v.TextColor3 = ACCENT
    v.TextXAlignment = Enum.TextXAlignment.Right
    v.Text = fmt and fmt(def) or tostring(def)
    v.Parent = r

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -20, 0, 4)
    bar.Position = UDim2.fromOffset(10, 26)
    bar.BackgroundColor3 = OFF
    bar.BorderSizePixel = 0
    bar.Parent = r
    Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.fromScale((def - min) / (max - min), 1)
    fill.BackgroundColor3 = ACCENT
    fill.BorderSizePixel = 0
    fill.Parent = bar
    Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

    local drag = false
    local function setX(x)
        local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
        local val = min + (max - min) * rel
        v.Text = fmt and fmt(val) or tostring(val)
        fill.Size = UDim2.fromScale(rel, 1)
        pcall(cb, val)
    end

    track(bar.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag = true
            setX(i.Position.X)
        end
    end))
    track(UIS.InputChanged:Connect(function(i)
        if drag and i.UserInputType ~= Enum.UserInputType.Keyboard then setX(i.Position.X) end
    end))
    track(UIS.InputEnded:Connect(function() drag = false end))

    return function(val)
        local rel = math.clamp((val - min) / (max - min), 0, 1)
        v.Text = fmt and fmt(val) or tostring(val)
        fill.Size = UDim2.fromScale(rel, 1)
    end
end

local function setOpen(force)
    if not S.shell then return end
    if force == nil then
        S.open = not S.open
    else
        S.open = force
    end
    if S.open then
        S.shell.Visible = true
        S.shell.Size = UDim2.fromOffset(462, 330)
        S.shell.BackgroundTransparency = 1
        TweenS:Create(S.shell, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
            BackgroundTransparency = 0.05,
            Size = UDim2.fromOffset(500, 360),
        }):Play()
    else
        TweenS:Create(S.shell, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(474, 340),
        }):Play()
        task.delay(0.17, function()
            if not S.open and S.shell then S.shell.Visible = false end
        end)
    end
end

local function setTab(id)
    S.active = id
    for k, p in pairs(S.pages) do
        if k == id then
            p.Visible = true
            p.Position = UDim2.fromOffset(4, 66)
            twe(p, 0.16, { Position = UDim2.fromOffset(4, 62) })
        else
            p.Visible = false
        end
    end
    for k, b in pairs(S.tabs) do
        if k == id then
            tw(b, 0.16, { BackgroundColor3 = ACCENT, TextColor3 = BG })
        else
            tw(b, 0.16, { BackgroundColor3 = ROW, TextColor3 = SUB })
        end
    end
end

local function buildHud()
    local cam = WS.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local f = Instance.new("Frame")
    f.Size = UDim2.fromOffset(130, 56)
    f.Position = UDim2.fromOffset(vp.X - 150, 70)
    f.BackgroundColor3 = BG
    f.BackgroundTransparency = 0.15
    f.BorderSizePixel = 0
    f.Visible = false
    f.Parent = S.gui
    Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
    S.hudFrame = f

    local function line(y, label)
        local a = Instance.new("TextLabel")
        a.Size = UDim2.fromOffset(46, 16)
        a.Position = UDim2.fromOffset(9, y)
        a.BackgroundTransparency = 1
        a.Font = Enum.Font.GothamBold
        a.TextSize = 9
        a.TextColor3 = SUB
        a.TextXAlignment = Enum.TextXAlignment.Left
        a.Text = label
        a.Parent = f

        local b = Instance.new("TextLabel")
        b.Size = UDim2.fromOffset(56, 16)
        b.Position = UDim2.new(1, -66, 0, y)
        b.BackgroundTransparency = 1
        b.Font = Enum.Font.GothamBlack
        b.TextSize = 12
        b.TextColor3 = TEXT
        b.TextXAlignment = Enum.TextXAlignment.Right
        b.Text = "--"
        b.Parent = f
        return b
    end

    S.hudFps = line(14, "FPS")
    S.hudPing = line(32, "PING")

    local drag, start, pos
    f.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag, start, pos = true, i.Position, f.Position
        end
    end)
    track(UIS.InputChanged:Connect(function(i)
        if drag and i.UserInputType ~= Enum.UserInputType.Keyboard then
            local d = i.Position - start
            f.Position = UDim2.fromOffset(pos.X.Offset + d.X, pos.Y.Offset + d.Y)
        end
    end))
    track(UIS.InputEnded:Connect(function() drag = false end))
end

task.spawn(function()
    local frames, last = 0, os.clock()
    track(RunS.RenderStepped:Connect(function() frames = frames + 1 end))
    while true do
        task.wait(0.5)
        local now = os.clock()
        local span = now - last
        last = now
        if S.hudOn and S.hudFps then
            local fps = span > 0 and math.floor(frames / span + 0.5) or 0
            frames = 0
            S.hudFps.Text = tostring(fps)
            S.hudFps.TextColor3 = fps >= 50 and OKC or (fps >= 28 and WARN or BAD)
            local ok, ping = pcall(function()
                return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
            end)
            if ok and type(ping) == "number" then
                S.hudPing.Text = tostring(math.floor(ping))
                S.hudPing.TextColor3 = ping <= 80 and OKC or (ping <= 160 and WARN or BAD)
            else
                S.hudPing.Text = "--"
            end
        else
            frames = 0
        end
    end
end)

local function build()
    S.gui = Instance.new("ScreenGui")
    S.gui.Name = "Sleepscript"
    S.gui.ResetOnSpawn = false
    S.gui.IgnoreGuiInset = true
    S.gui.DisplayOrder = 1000000
    genv().Sleepscript = S.gui
    if not stealth(S.gui) then S.gui.Parent = LP:WaitForChild("PlayerGui") end

    pcall(ensureGrade)

    local shell = Instance.new("Frame")
    shell.Position = UDim2.fromOffset(20, 70)
    shell.Size = UDim2.fromOffset(500, 360)
    shell.BackgroundColor3 = BG
    shell.BackgroundTransparency = 0.05
    shell.BorderSizePixel = 0
    shell.Visible = false
    shell.Parent = S.gui
    S.shell = shell
    Instance.new("UICorner", shell).CornerRadius = UDim.new(0, 14)

    local bg = Instance.new("UIGradient")
    bg.Color = ColorSequence.new(Color3.fromRGB(22, 20, 32), Color3.fromRGB(9, 9, 12))
    bg.Rotation = 90
    bg.Parent = shell

    local st = Instance.new("UIStroke", shell)
    st.Transparency = 0.3
    local stg = Instance.new("UIGradient")
    stg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, ACCENT),
        ColorSequenceKeypoint.new(0.5, STROKE),
        ColorSequenceKeypoint.new(1, ACCENT2),
    })
    stg.Parent = st

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -80, 0, 16)
    title.Position = UDim2.fromOffset(14, 10)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBlack
    title.TextSize = 13
    title.TextColor3 = TEXT
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = "SLEEPSCRIPT"
    title.Parent = shell

    local close = Instance.new("TextButton")
    close.Size = UDim2.fromOffset(22, 22)
    close.Position = UDim2.new(1, -30, 0, 10)
    close.BackgroundColor3 = ROW
    close.BorderSizePixel = 0
    close.AutoButtonColor = false
    close.Font = Enum.Font.GothamBold
    close.TextSize = 12
    close.TextColor3 = SUB
    close.Text = "x"
    close.Parent = shell
    Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)
    close.MouseButton1Click:Connect(function() setOpen(false) end)
    close.MouseEnter:Connect(function() tw(close, 0.14, { BackgroundColor3 = ACCENT, TextColor3 = BG }) end)
    close.MouseLeave:Connect(function() tw(close, 0.14, { BackgroundColor3 = ROW, TextColor3 = SUB }) end)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -8, 0, 22)
    bar.Position = UDim2.fromOffset(4, 34)
    bar.BackgroundTransparency = 1
    bar.Parent = shell
    local lay = Instance.new("UIListLayout", bar)
    lay.FillDirection = Enum.FillDirection.Horizontal
    lay.Padding = UDim.new(0, 3)

    for _, t in ipairs(TABS) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(56, 20)
        b.BackgroundColor3 = ROW
        b.BorderSizePixel = 0
        b.AutoButtonColor = false
        b.Font = Enum.Font.GothamBold
        b.TextSize = 9
        b.TextColor3 = SUB
        b.Text = t[2]
        b.Parent = bar
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        local bsc = Instance.new("UIScale", b)
        S.tabs[t[1]] = b
        b.MouseButton1Click:Connect(function() setTab(t[1]) end)
        b.MouseEnter:Connect(function()
            twe(bsc, 0.16, { Scale = 1.07 })
            if S.active ~= t[1] then tw(b, 0.14, { TextColor3 = TEXT }) end
        end)
        b.MouseLeave:Connect(function()
            twe(bsc, 0.16, { Scale = 1 })
            if S.active ~= t[1] then tw(b, 0.14, { TextColor3 = SUB }) end
        end)

        local p = Instance.new("ScrollingFrame")
        p.Size = UDim2.new(1, -8, 1, -84)
        p.Position = UDim2.fromOffset(4, 62)
        p.BackgroundTransparency = 1
        p.BorderSizePixel = 0
        p.ScrollBarThickness = 2
        p.ScrollBarImageColor3 = ACCENT
        p.ScrollBarImageTransparency = 0.35
        p.CanvasSize = UDim2.new()
        p.AutomaticCanvasSize = Enum.AutomaticSize.Y
        p.Visible = false
        p.Parent = shell
        local pl = Instance.new("UIListLayout", p)
        pl.Padding = UDim.new(0, 4)
        S.pages[t[1]] = p
    end

    S.statusLabel = Instance.new("TextLabel")
    S.statusLabel.Size = UDim2.new(1, -70, 0, 12)
    S.statusLabel.Position = UDim2.new(0, 6, 1, -16)
    S.statusLabel.BackgroundTransparency = 1
    S.statusLabel.Font = Enum.Font.GothamBold
    S.statusLabel.TextSize = 9
    S.statusLabel.TextColor3 = ACCENT
    S.statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    S.statusLabel.TextTransparency = 1
    S.statusLabel.Text = ""
    S.statusLabel.Parent = shell

    S.panel = S.pages.look
    head("ВНЕШКА")
    S.setters.headless = row("Headless", CONFIG.headless, function(v)
        CONFIG.headless = v
        for _, c in ipairs(targets()) do pcall(applyHeadless, c, v) end
        status(v and "headless вкл" or "headless выкл")
    end)
    S.setters.korR = row("Korblox правая нога", CONFIG.korbloxRight, function(v)
        CONFIG.korbloxRight = v
        for _, c in ipairs(targets()) do pcall(applyLeg, c, "Right", v) end
        status(v and "правая нога: korblox" or "правая нога: обычная")
    end)
    S.setters.korL = row("Korblox левая нога", CONFIG.korbloxLeft, function(v)
        CONFIG.korbloxLeft = v
        for _, c in ipairs(targets()) do pcall(applyLeg, c, "Left", v) end
        status(v and "левая нога: korblox" or "левая нога: обычная")
    end)
    S.setters.force = row("Жёсткая фиксация", CONFIG.force, function(v)
        CONFIG.force = v
        enforce()
        status(v and "фиксация: жёсткая" or "фиксация: мягкая")
    end)

    S.panel = S.pages.aura
    head("ЦВЕТ")
    local cg = grid(4, 4)
    for _, c in ipairs(COLORS) do
        local tint = typeof(c[2]) == "Color3" and c[2] or nil
        chip(cg, c[1], function()
            if tint then
                S.auraMode = "solid"
                S.auraTint = tint
            else
                S.auraMode = "rainbow"
            end
            if S.auraOn then refreshAura() end
            status("цвет: " .. c[1])
        end, tint)
    end
    head("СТИЛЬ")
    local sg = grid(4, 3)
    for _, stl in ipairs(STYLES) do
        chip(sg, stl[1], function()
            S.auraStyle = stl[1]
            if S.auraOn then refreshAura() end
            status("стиль: " .. stl[1])
        end)
    end
    head("ПАРАМЕТРЫ")
    S.setters.aura = row("Аура вкл", S.auraOn, function(v)
        S.auraOn = v
        if v then
            local c = myChar()
            if c then pcall(applyAura, c, true) end
        else
            clearAura()
        end
        status(v and "аура вкл" or "аура выкл")
    end)
    slider("Размер", 0.3, 2.5, S.auraSize, function(v)
        S.auraSize = v
        if S.auraOn then refreshAura() end
    end, function(v) return string.format("%.1f", v) end)
    slider("Скорость цвета", 0.1, 3, S.auraSpeed, function(v) S.auraSpeed = v end,
        function(v) return string.format("%.1f", v) end)

    S.panel = S.pages.head
    head("АКСЕССУАРЫ")
    local ag = grid(5, 2)
    for _, a in ipairs(ACCS) do
        chip(ag, a.name, function()
            setAcc(a.id)
            status("аксессуар: " .. a.name)
        end)
    end
    chip(ag, "Снять", function()
        setAcc(0)
        status("аксессуар снят")
    end)
    slider("Смещение", -0.6, 1.2, S.accOffsetY, function(v)
        S.accOffsetY = v
        if S.accId ~= 0 then reAcc() end
    end, function(v) return string.format("%.2f", v) end)
    S.setters.accAlpha = slider("Прозрачность", 0, 1, S.accAlpha, function(v)
        S.accAlpha = v
        pcall(accAlphaApply)
    end, function(v) return tostring(math.floor(v * 100 + 0.5)) .. "%" end)

    S.panel = S.pages.move
    head("ПРЫЖОК")
    S.setters.inf = row("Бесконечный прыжок", CONFIG.infJump, function(v)
        CONFIG.infJump = v
        S.airJumps = 0
        status(v and "прыжок: бесконечный" or "прыжок: обычный")
    end)
    slider("Прыжков в воздухе", -1, 10, CONFIG.jumpLimit, function(v)
        CONFIG.jumpLimit = v
        S.airJumps = 0
    end, function(v)
        if v < 0 then return "inf" end
        if v < 1 then return "bhop" end
        return tostring(math.floor(v))
    end)

    S.panel = S.pages.cam
    head("КАМЕРА")
    slider("FOV", 40, 120, S.fov, function(v)
        S.fov = v
        applyFov()
    end, function(v) return tostring(math.floor(v)) end)
    head("ЦВЕТ")
    slider("Яркость", -0.4, 0.4, S.bright, function(v)
        S.bright = v
        gradeApply()
    end, function(v) return string.format("%.2f", v) end)
    slider("Контрастность", -0.4, 0.4, S.contrast, function(v)
        S.contrast = v
        gradeApply()
    end, function(v) return string.format("%.2f", v) end)
    slider("Гамма", 0.6, 1.8, S.gamma, function(v)
        S.gamma = v
        gradeApply()
    end, function(v) return string.format("%.2f", v) end)
    btn("Сбросить цвет", function()
        S.bright, S.contrast, S.gamma = 0, 0, 1
        gradeApply()
        status("цвет сброшен")
    end)

    S.panel = S.pages.sky
    local skyGrid = Instance.new("UIGridLayout", S.panel)
    skyGrid.CellSize = UDim2.new(0.333, -4, 0, 24)
    skyGrid.CellPadding = UDim2.fromOffset(4, 4)
    btn("Выкл", function() applySky("off") status("небо: выкл") end)
    for _, p in ipairs(SKIES) do
        btn(p[1], function()
            applySky(p[2])
            status("небо: " .. p[1])
        end)
    end

    S.panel = S.pages.fps
    head("FPS")
    S.setters.boost = row("FPS Boost", CONFIG.boost, function(v)
        CONFIG.boost = v
        if v then CONFIG.shadowsOff, CONFIG.fxOff, CONFIG.partsOff = true, true, true end
        syncFps()
        status(v and "boost вкл" or "boost выкл")
    end)
    row("Тени off", CONFIG.shadowsOff, function(v)
        CONFIG.shadowsOff = v
        syncFps()
    end)
    row("Эффекты off", CONFIG.fxOff, function(v)
        CONFIG.fxOff = v
        syncFps()
    end)
    row("Частицы off", CONFIG.partsOff, function(v)
        CONFIG.partsOff = v
        syncFps()
    end)
    slider("Лимит FPS", 30, 360, CONFIG.cap, function(v)
        CONFIG.cap = v
        if setfpscap then pcall(setfpscap, v) end
    end, function(v) return tostring(math.floor(v)) end)

    S.panel = S.pages.misc
    head("HUD")
    S.setters.hud = row("Счётчик FPS и пинга", S.hudOn, function(v)
        S.hudOn = v
        if S.hudFrame then S.hudFrame.Visible = v end
        status(v and "HUD вкл" or "HUD выкл")
    end)
    head("ЗВУК")
    S.setters.snd = row("Звук при нажатии Z", S.sndOn, function(v)
        S.sndOn = v
        if v then bindSound() end
    end)
    slider("Громкость", 0, 1, S.sndVol, function(v) S.sndVol = v end,
        function(v) return tostring(math.floor(v * 100 + 0.5)) .. "%" end)
    head("КОЛЛИЗИИ")
    S.setters.noclip = row("Ноклип", CONFIG.noclip, function(v)
        CONFIG.noclip = v
        local mine = LP.Character or myChar()
        pcall(setNoClip, v and mine or nil, v)
        status(v and "ноклип вкл" or "ноклип выкл")
    end)
    head("ЗАЩИТА")
    S.setters.protect = row("Иммунитет к урону", CONFIG.protect, function(v)
        CONFIG.protect = v
        if v then scanHaz() else clearHaz() end
        status(v and "иммунитет вкл" or "иммунитет выкл")
    end)
    S.setters.god = row("Держать здоровье", CONFIG.god, function(v)
        CONFIG.god = v
        local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
        if v and hum then pcall(function() hum.Health = hum.MaxHealth end) end
        status(v and "здоровье зафиксировано" or "здоровье свободно")
    end)
    head("ПРОЧЕЕ")
    btn("Переприменить", function()
        CONFIG.headless, CONFIG.korbloxRight, CONFIG.korbloxLeft = true, true, true
        if S.setters.headless then S.setters.headless(true) end
        if S.setters.korR then S.setters.korR(true) end
        if S.setters.korL then S.setters.korL(true) end
        if S.setters.force then S.setters.force(true) end
        if S.accId ~= 0 then reAcc() end
        rescan()
        for _ = 1, 5 do
            task.wait(0.15)
            enforce()
        end
        status("всё переприменено", OKC)
    end, true)
    btn("Убрать всё", function()
        CONFIG.headless, CONFIG.korbloxRight, CONFIG.korbloxLeft, CONFIG.force = false, false, false, false
        CONFIG.infJump, CONFIG.noclip, CONFIG.protect, CONFIG.god, CONFIG.boost = false, false, false, false, false
        S.auraOn = false
        S.accId = 0
        S.accTpl = nil
        for _, k in ipairs({ "headless", "korR", "korL", "force", "inf", "aura", "noclip", "protect", "god", "boost", "hud" }) do
            if S.setters[k] then pcall(S.setters[k], false) end
        end
        pcall(setNoClip, nil, false)
        pcall(clearHaz)
        pcall(syncFps)
        S.bright, S.contrast, S.gamma = 0, 0, 1
        pcall(gradeApply)
        for _, c in ipairs(targets()) do
            pcall(applyHeadless, c, false)
            pcall(clearLeg, c, "Right")
            pcall(clearLeg, c, "Left")
        end
        pcall(clearAura)
        pcall(clearAcc)
        pcall(applySky, "off")
        S.fov = 70
        pcall(applyFov)
        status("всё выключено", OKC)
    end)
    btn("Диагностика", function()
        local list = targets()
        print("[Sleep] целей:", #list)
        local c = list[1]
        local hum = c and c:FindFirstChildOfClass("Humanoid")
        print("[Sleep] риг:", hum and hum.RigType.Name or "нет")
        print("[Sleep] левый ассет:", LEG_RES.handle and "handle получен" or "фолбэк",
            "| меш:", tostring(LEG_RES.mesh))
        print("[Sleep] ноги: правая", tostring(c and legOk(c, "Right")), "левая", tostring(c and legOk(c, "Left")))
        print("[Sleep] аксессуар:", S.accId, S.accState, "| сварка:",
            tostring(S.accHandle ~= nil and S.accHandle:FindFirstChild("SleepAccWeld") ~= nil))
        print("[Sleep] частей в папке:", S.folder and #S.folder:GetChildren() or 0)
        status("диагностика в консоли")
    end)

    buildHud()
    setTab("look")

    local drag, start, pos
    title.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            drag, start, pos = true, i.Position, shell.Position
        end
    end)
    track(UIS.InputChanged:Connect(function(i)
        if drag and i.UserInputType ~= Enum.UserInputType.Keyboard then
            local d = i.Position - start
            shell.Position = UDim2.fromOffset(pos.X.Offset + d.X, pos.Y.Offset + d.Y)
        end
    end))
    track(UIS.InputEnded:Connect(function() drag = false end))

    print("[Sleep] меню собрано")
end

local okBuild, buildErr = pcall(build)
if not okBuild then
    print("[Sleep] ОШИБКА СБОРКИ:", tostring(buildErr))
    showFatal("сборка меню:\n" .. tostring(buildErr))
end

pcall(function()
    CAS:BindActionAtPriority("SleepMenu", function(_, state, input)
        if state ~= Enum.UserInputState.Begin then return Enum.ContextActionResult.Pass end
        if UIS:GetFocusedTextBox() then return Enum.ContextActionResult.Pass end
        if input.KeyCode == Enum.KeyCode.Z then
            bindSound()
            setOpen()
            return Enum.ContextActionResult.Sink
        end
        return Enum.ContextActionResult.Pass
    end, false, Enum.ContextActionPriority.High.Value, Enum.KeyCode.Z)
end)

track(UIS.InputBegan:Connect(function(input, gp)
    if gp or UIS:GetFocusedTextBox() then return end
    if input.KeyCode == Enum.KeyCode.Z then
        bindSound()
        setOpen()
    end
end))

pcall(folder)
task.wait(1)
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
