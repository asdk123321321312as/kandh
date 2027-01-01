--=============================================================--
-- REAL — universal hub
-- Korblox / Headless / FOV / Movement / Visuals / Misc / Dog
-- Открыть-закрыть: RightShift
--=============================================================--

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")

local player = Players.LocalPlayer

--============================ PARENT ============================--
local function pickParent()
    local cg = game:GetService("CoreGui")
    local probe = Instance.new("Folder")
    local ok = pcall(function() probe.Parent = cg end)
    probe:Destroy()
    if ok then return cg end
    return player:WaitForChild("PlayerGui")
end

pcall(function()
    local old = game:GetService("CoreGui"):FindFirstChild("RealHub")
    if old then old:Destroy() end
end)
local pg = player:FindFirstChild("PlayerGui")
if pg then
    local old = pg:FindFirstChild("RealHub")
    if old then old:Destroy() end
end

--============================ STYLE ============================--
local ACCENT   = Color3.fromRGB(150, 108, 255)
local BG       = Color3.fromRGB(13, 13, 17)
local SIDE     = Color3.fromRGB(19, 19, 24)
local CARD     = Color3.fromRGB(27, 27, 35)
local TEXT     = Color3.fromRGB(236, 236, 242)
local MUTED    = Color3.fromRGB(138, 138, 154)
local OFF      = Color3.fromRGB(44, 44, 55)
local STROKE   = Color3.fromRGB(58, 58, 78)

local function new(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props) do inst[k] = v end
    inst.Parent = parent
    return inst
end

local function round(inst, r)
    new("UICorner", { CornerRadius = UDim.new(0, r) }, inst)
end

local function stroke(inst, color, t)
    new("UIStroke", { Color = color, Thickness = t or 1, Transparency = 0.45 }, inst)
end

--============================ STATE ============================--
local state = {
    infJump = false,
    pixelSlide = false,
    fov = 70,
    thirdPerson = false,
    thirdDistance = 12,
    korblox = false,
    headless = false,
    dog = false,
    noclip = false,
    antiAfk = false,
}

--============================ GUI ============================--
local gui = new("ScreenGui", {
    Name = "RealHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    DisplayOrder = 999,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, pickParent())

local main = new("Frame", {
    Size = UDim2.fromOffset(580, 380),
    Position = UDim2.fromScale(0.5, 0.5),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = BG,
    BorderSizePixel = 0,
}, gui)
round(main, 12)
stroke(main, STROKE, 1)

--============================ TOPBAR ============================--
local top = new("Frame", {
    Size = UDim2.new(1, 0, 0, 34),
    BackgroundColor3 = SIDE,
    BorderSizePixel = 0,
}, main)
round(top, 12)
new("Frame", {
    Size = UDim2.new(1, 0, 0, 12),
    Position = UDim2.new(0, 0, 1, -12),
    BackgroundColor3 = SIDE,
    BorderSizePixel = 0,
}, top)

new("Frame", {
    Size = UDim2.fromOffset(6, 6),
    Position = UDim2.fromOffset(13, 14),
    BackgroundColor3 = ACCENT,
    BorderSizePixel = 0,
}, top):Clone()
local dot = new("Frame", {
    Size = UDim2.fromOffset(6, 6),
    Position = UDim2.fromOffset(13, 14),
    BackgroundColor3 = ACCENT,
    BorderSizePixel = 0,
}, top)
round(dot, 3)

new("TextLabel", {
    Text = "real",
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    TextColor3 = TEXT,
    BackgroundTransparency = 1,
    Position = UDim2.fromOffset(25, 0),
    Size = UDim2.fromOffset(120, 34),
    TextXAlignment = Enum.TextXAlignment.Left,
}, top)

new("TextLabel", {
    Text = "RSHIFT",
    Font = Enum.Font.GothamMedium,
    TextSize = 10,
    TextColor3 = MUTED,
    BackgroundTransparency = 1,
    Position = UDim2.new(1, -110, 0, 0),
    Size = UDim2.fromOffset(60, 34),
    TextXAlignment = Enum.TextXAlignment.Right,
}, top)

local closeBtn = new("TextButton", {
    Text = "×",
    Font = Enum.Font.GothamBold,
    TextSize = 17,
    TextColor3 = MUTED,
    BackgroundTransparency = 1,
    Position = UDim2.new(1, -32, 0, 0),
    Size = UDim2.fromOffset(26, 34),
    AutoButtonColor = false,
}, top)
closeBtn.MouseEnter:Connect(function() closeBtn.TextColor3 = TEXT end)
closeBtn.MouseLeave:Connect(function() closeBtn.TextColor3 = MUTED end)
closeBtn.MouseButton1Click:Connect(function() main.Visible = false end)

--============================ DRAG ============================--
local dragging, dragStart, startPos
top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

--============================ LAYOUT ============================--
local side = new("Frame", {
    Size = UDim2.new(0, 148, 1, -34),
    Position = UDim2.fromOffset(0, 34),
    BackgroundColor3 = SIDE,
    BorderSizePixel = 0,
}, main)
new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 8) }, side)
new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }, side)

local content = new("Frame", {
    Size = UDim2.new(1, -148, 1, -34),
    Position = UDim2.fromOffset(148, 34),
    BackgroundColor3 = BG,
    BorderSizePixel = 0,
}, main)

--============================ COMPONENTS ============================--
local function toggle(parent, label, default, onChange, flat, height)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, height or 38),
        BackgroundColor3 = CARD,
        BackgroundTransparency = flat and 1 or 0,
        BorderSizePixel = 0,
    }, parent)
    if not flat then round(row, 8) end

    new("TextLabel", {
        Text = label,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = TEXT,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 0),
        Size = UDim2.new(1, -64, 1, 0),
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    local switch = new("Frame", {
        Size = UDim2.fromOffset(34, 19),
        Position = UDim2.new(1, -46, 0.5, -9.5),
        BackgroundColor3 = OFF,
        BorderSizePixel = 0,
    }, row)
    round(switch, 10)

    local knob = new("Frame", {
        Size = UDim2.fromOffset(13, 13),
        Position = UDim2.fromOffset(3, 3),
        BackgroundColor3 = Color3.fromRGB(225, 225, 232),
        BorderSizePixel = 0,
    }, switch)
    round(knob, 7)

    local on = false
    local function set(v, silent)
        on = v
        TweenService:Create(switch, TweenInfo.new(0.15), { BackgroundColor3 = on and ACCENT or OFF }):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = on and UDim2.fromOffset(18, 3) or UDim2.fromOffset(3, 3)
        }):Play()
        if not silent then onChange(on) end
    end

    local click = new("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
    }, row)
    click.MouseButton1Click:Connect(function() set(not on) end)

    set(default, true)
    return set
end

local function slider(parent, label, min, max, default, onChange, flat, height)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, height or 42),
        BackgroundColor3 = CARD,
        BackgroundTransparency = flat and 1 or 0,
        BorderSizePixel = 0,
    }, parent)
    if not flat then round(row, 8) end

    local name = new("TextLabel", {
        Text = label,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = TEXT,
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 5),
        Size = UDim2.new(1, -70, 0, 16),
        TextXAlignment = Enum.TextXAlignment.Left,
    }, row)

    local valueLabel = new("TextLabel", {
        Text = tostring(math.floor(default)),
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = ACCENT,
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -56, 0, 5),
        Size = UDim2.fromOffset(44, 16),
        TextXAlignment = Enum.TextXAlignment.Right,
    }, row)

    local bar = new("Frame", {
        Size = UDim2.new(1, -24, 0, 4),
        Position = UDim2.fromOffset(12, 29),
        BackgroundColor3 = OFF,
        BorderSizePixel = 0,
    }, row)
    round(bar, 2)

    local fill = new("Frame", {
        Size = UDim2.fromScale(0, 1),
        BackgroundColor3 = ACCENT,
        BorderSizePixel = 0,
    }, bar)
    round(fill, 2)

    local value = default
    local function apply(v, silent)
        value = math.clamp(v, min, max)
        fill.Size = UDim2.fromScale((value - min) / (max - min), 1)
        valueLabel.Text = tostring(math.floor(value + 0.5))
        if not silent then onChange(value) end
    end

    local holding = false
    local function fromX(x)
        local rel = (x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1)
        apply(min + rel * (max - min))
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            holding = true
            fromX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if holding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            fromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            holding = false
        end
    end)

    apply(default, true)
    return apply
end

--============================ TABS ============================--
local panels = {}
local tabData = {}

local function createTab(name, build)
    local btn = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 32),
        BackgroundColor3 = SIDE,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = name,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = MUTED,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
    }, side)
    new("UIPadding", { PaddingLeft = UDim.new(0, 12) }, btn)

    local ind = new("Frame", {
        Size = UDim2.fromOffset(3, 14),
        Position = UDim2.fromOffset(-8, 9),
        BackgroundColor3 = ACCENT,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    }, btn)
    round(ind, 2)

    local panel = new("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Color3.fromRGB(70, 70, 92),
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        Visible = false,
    }, content)
    new("UIPadding", { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12) }, panel)
    new("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, panel)

    table.insert(panels, panel)
    table.insert(tabData, { btn = btn, ind = ind, panel = panel })

    btn.MouseButton1Click:Connect(function()
        for _, d in ipairs(tabData) do
            d.btn.TextColor3 = MUTED
            d.ind.BackgroundTransparency = 1
            d.panel.Visible = false
        end
        btn.TextColor3 = TEXT
        ind.BackgroundTransparency = 0
        panel.Visible = true
    end)

    btn.MouseEnter:Connect(function()
        if btn.TextColor3 ~= TEXT then btn.TextColor3 = Color3.fromRGB(200, 200, 215) end
    end)
    btn.MouseLeave:Connect(function()
        if btn.TextColor3 ~= TEXT then btn.TextColor3 = MUTED end
    end)

    build(panel)
    return btn
end

--============================ FEATURES ============================--
local savedHip = nil
local headSaved = {}
local korbloxSaved = {}

local function getHum()
    local char = player.Character
    return char, char and char:FindFirstChildOfClass("Humanoid")
end

-- FOV
local function setFov(v)
    state.fov = v
    local cam = workspace.CurrentCamera
    if cam then cam.FieldOfView = v end
end

-- THIRD PERSON
local function applyThird()
    if not state.thirdPerson then return end
    player.CameraMode = Enum.CameraMode.Classic
    player.CameraMinZoomDistance = state.thirdDistance
    player.CameraMaxZoomDistance = math.max(state.thirdDistance + 0.5, 40)
end

local function clearThird()
    player.CameraMinZoomDistance = 0.5
    player.CameraMaxZoomDistance = 40
end

-- PIXEL SLIDE
local function applySlide(on)
    local char, hum = getHum()
    if not hum then return end
    if on then
        savedHip = hum.HipHeight
        hum.HipHeight = 0.1
    else
        hum.HipHeight = savedHip or 2
        savedHip = nil
    end
end

-- KORBLOX
local KORBLOX = {
    RightUpperLeg = "rbxassetid://139607718",
    RightLowerLeg = "rbxassetid://139607750",
    RightFoot     = "rbxassetid://139607787",
}

local function setKorblox(on, target)
    local char = target or player.Character
    if not char then return end
    for name, mesh in pairs(KORBLOX) do
        local part = char:FindFirstChild(name)
        if part and part:IsA("BasePart") then
            if on then
                korbloxSaved[part] = part.MeshId
                part.MeshId = mesh
                part.TextureID = ""
            else
                part.MeshId = korbloxSaved[part] or ""
                part.TextureID = ""
                korbloxSaved[part] = nil
            end
        end
    end
end

-- HEADLESS
local function setHeadless(on, target)
    local char = target or player.Character
    if not char then return end

    local head = char:FindFirstChild("Head")
    if head and head:IsA("BasePart") then
        if on then
            headSaved[head] = head.Transparency
            head.Transparency = 1
        else
            head.Transparency = headSaved[head] or 0
        end
    end

    for _, acc in ipairs(char:GetChildren()) do
        if acc:IsA("Accessory") then
            local handle = acc:FindFirstChild("Handle")
            local attach = handle and handle:FindFirstChildOfClass("Attachment")
            local n = attach and attach.Name or ""
            if handle and (n == "HatAttachment" or n == "HairAttachment" or n == "FaceFrontAttachment") then
                if on then
                    headSaved[handle] = handle.Transparency
                    handle.Transparency = 1
                else
                    handle.Transparency = headSaved[handle] or 0
                end
            end
        end
    end
end

-- NOCLIP
local function restoreCollide()
    local char = player.Character
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") and not p:FindFirstAncestorOfClass("Accessory") then
            p.CanCollide = true
        end
    end
end

--============================ DOG ============================--
local dogSystem = (function()
    local AFK_TIME = 20
    local FOLLOW_DISTANCE = 3
    local FOLLOW_HEIGHT = 0.3
    local ORBIT_RADIUS = 4
    local ORBIT_SPEED = 1.8
    local MOVE_SPEED = 5

    local GRAY = Color3.fromRGB(125, 125, 125)
    local LIGHT_GRAY = Color3.fromRGB(190, 190, 190)
    local DARK = Color3.fromRGB(75, 75, 75)
    local RED = Color3.fromRGB(180, 35, 35)
    local BLACK = Color3.fromRGB(25, 25, 25)
    local WHITE = Color3.fromRGB(235, 235, 235)

    local dog, parts = nil, {}
    local lastActivity = os.clock()
    local isAFK = false
    local angle = 0
    local animTime = 0
    local active = false
    local loopConn, spawnConn
    local inputConns = {}

    local function cube(name, size, color, parent)
        local p = Instance.new("Part")
        p.Name = name
        p.Size = size
        p.Color = color
        p.Material = Enum.Material.SmoothPlastic
        p.Anchored = true
        p.CanCollide = false
        p.CanTouch = false
        p.CanQuery = false
        p.CastShadow = true
        p.Parent = parent
        return p
    end

    local function createDog()
        if dog then dog:Destroy() end
        parts = {}
        dog = Instance.new("Model")
        dog.Name = "MinecraftDog"
        dog.Parent = workspace

        parts.Body   = cube("Body", Vector3.new(1.3, 1.1, 2), GRAY, dog)
        parts.Head   = cube("Head", Vector3.new(1.15, 1.15, 1.15), LIGHT_GRAY, dog)
        parts.Muzzle = cube("Muzzle", Vector3.new(0.65, 0.45, 0.55), WHITE, dog)
        parts.Nose   = cube("Nose", Vector3.new(0.25, 0.2, 0.2), BLACK, dog)
        parts.Eye1   = cube("Eye1", Vector3.new(0.12, 0.14, 0.08), BLACK, dog)
        parts.Eye2   = cube("Eye2", Vector3.new(0.12, 0.14, 0.08), BLACK, dog)
        parts.Ear1   = cube("Ear1", Vector3.new(0.3, 0.45, 0.3), DARK, dog)
        parts.Ear2   = cube("Ear2", Vector3.new(0.3, 0.45, 0.3), DARK, dog)
        parts.Collar = cube("Collar", Vector3.new(0.95, 0.2, 0.95), RED, dog)
        for i = 1, 4 do
            parts["Leg" .. i] = cube("Leg" .. i, Vector3.new(0.35, 0.65, 0.4), LIGHT_GRAY, dog)
        end
        parts.Tail = cube("Tail", Vector3.new(0.3, 0.9, 0.3), GRAY, dog)

        dog.PrimaryPart = parts.Body
    end

    local function place(part, base, offset, rotation)
        part.CFrame = base * CFrame.new(offset) * CFrame.Angles(
            math.rad(rotation.X), math.rad(rotation.Y), math.rad(rotation.Z)
        )
    end

    local function updateDog(character, dt)
        local hrp = character:FindFirstChild("HumanoidRootPart")
        if not hrp or not dog then return end

        animTime = animTime + dt

        if not isAFK and os.clock() - lastActivity >= AFK_TIME then
            isAFK = true
        end

        local target
        if isAFK then
            angle = angle + dt * ORBIT_SPEED
            target = hrp.Position + Vector3.new(
                math.cos(angle) * ORBIT_RADIUS,
                FOLLOW_HEIGHT + math.sin(animTime * 3) * 0.15,
                math.sin(angle) * ORBIT_RADIUS
            )
        else
            local humanoid = character:FindFirstChildOfClass("Humanoid")
            local moving = humanoid and humanoid.MoveDirection.Magnitude > 0.1
            target = (hrp.CFrame * CFrame.new(FOLLOW_DISTANCE, FOLLOW_HEIGHT, 0)).Position
            if not moving then
                target = target + Vector3.new(0, math.sin(animTime * 2) * 0.08, 0)
            end
        end

        local current = dog:GetPivot().Position
        local alpha = math.clamp(dt * MOVE_SPEED, 0, 1)
        local position = current:Lerp(target, alpha)

        local look = hrp.Position - position
        if isAFK then
            look = target - position
            if look.Magnitude < 0.1 then look = hrp.Position - position end
        end

        local base
        if look.Magnitude > 0.01 then
            base = CFrame.lookAt(position, position + look.Unit)
        else
            base = CFrame.new(position)
        end

        local humanoid = character:FindFirstChildOfClass("Humanoid")
        local walking = humanoid and humanoid.MoveDirection.Magnitude > 0.1
        local animating = walking or isAFK

        local legSwing = animating and math.sin(animTime * 10) * 25 or 0
        local tailSwing = math.sin(animTime * 5) * 20

        place(parts.Body, base, Vector3.new(0, 0.95, 0), Vector3.zero)
        place(parts.Head, base, Vector3.new(0, 1.8, -1.05), Vector3.zero)
        place(parts.Muzzle, base, Vector3.new(0, 1.55, -1.68), Vector3.zero)
        place(parts.Nose, base, Vector3.new(0, 1.6, -1.98), Vector3.zero)
        place(parts.Eye1, base, Vector3.new(-0.3, 1.95, -1.64), Vector3.zero)
        place(parts.Eye2, base, Vector3.new(0.3, 1.95, -1.64), Vector3.zero)
        place(parts.Ear1, base, Vector3.new(-0.38, 2.55, -0.95), Vector3.zero)
        place(parts.Ear2, base, Vector3.new(0.38, 2.55, -0.95), Vector3.zero)
        place(parts.Collar, base, Vector3.new(0, 1.45, -0.55), Vector3.zero)

        local legs = {
            { -0.42, 0.35, -0.65 },
            { 0.42, 0.35, -0.65 },
            { -0.42, 0.35, 0.65 },
            { 0.42, 0.35, 0.65 },
        }
        for i = 1, 4 do
            local swing = animating and (((i == 1 or i == 4) and legSwing) or -legSwing) or 0
            local l = legs[i]
            place(parts["Leg" .. i], base, Vector3.new(l[1], l[2], l[3]), Vector3.new(swing, 0, 0))
        end

        place(parts.Tail, base, Vector3.new(0, 1.55, 1.05), Vector3.new(-20, 0, tailSwing))

        dog:PivotTo(base)
    end

    local function activity()
        lastActivity = os.clock()
        isAFK = false
    end

    local function setup(character)
        if not active then return end
        createDog()
        local hrp = character:WaitForChild("HumanoidRootPart", 5)
        if hrp and dog then dog:PivotTo(hrp.CFrame * CFrame.new(3, 0, 0)) end

        if loopConn then loopConn:Disconnect() end
        loopConn = RunService.RenderStepped:Connect(function(dt)
            if not active or not dog or not dog.Parent or not character.Parent then
                if loopConn then loopConn:Disconnect(); loopConn = nil end
                return
            end
            updateDog(character, dt)
        end)
    end

    local function start()
        if active then return end
        active = true
        lastActivity = os.clock()
        isAFK = false
        angle = 0
        animTime = 0

        table.insert(inputConns, UserInputService.InputBegan:Connect(activity))
        table.insert(inputConns, UserInputService.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                activity()
            end
        end))

        spawnConn = player.CharacterAdded:Connect(function(char)
            task.wait(0.25)
            setup(char)
        end)

        if player.Character then setup(player.Character) end
    end

    local function stop()
        active = false
        if loopConn then loopConn:Disconnect(); loopConn = nil end
        if spawnConn then spawnConn:Disconnect(); spawnConn = nil end
        for _, c in ipairs(inputConns) do c:Disconnect() end
        inputConns = {}
        if dog then dog:Destroy(); dog = nil end
        parts = {}
    end

    return { start = start, stop = stop }
end)()

--============================ TABS BUILD ============================--
createTab("Движение", function(p)
    toggle(p, "Бесконечный прыжок", false, function(v) state.infJump = v end)
    toggle(p, "Pixel Slide", false, function(v)
        state.pixelSlide = v
        applySlide(v)
    end)
end)

createTab("Камера", function(p)
    slider(p, "FOV", 40, 120, 70, function(v) setFov(v) end)

    local card = new("Frame", {
        Size = UDim2.new(1, 0, 0, 92),
        BackgroundColor3 = CARD,
        BorderSizePixel = 0,
    }, p)
    round(card, 8)

    local tp = toggle(card, "Третье лицо", false, function(v)
        state.thirdPerson = v
        if v then applyThird() else clearThird() end
    end, true, 38)
    tp(false, true)

    local dist = slider(card, "Дистанция", 3, 30, 12, function(v)
        state.thirdDistance = v
        applyThird()
    end, true, 42)
    dist(state.thirdDistance, true)

    local tpRow = card:FindFirstChildOfClass("Frame")
    if tpRow then tpRow.Position = UDim2.fromOffset(0, 2) end
    local sliders = card:GetChildren()
    for _, c in ipairs(sliders) do
        if c:IsA("Frame") and c ~= tpRow then c.Position = UDim2.fromOffset(0, 44) end
    end
end)

createTab("Визуалы", function(p)
    toggle(p, "Korblox", false, function(v)
        state.korblox = v
        setKorblox(v)
    end)
    toggle(p, "Headless", false, function(v)
        state.headless = v
        setHeadless(v)
    end)
    toggle(p, "Собака", false, function(v)
        state.dog = v
        if v then dogSystem.start() else dogSystem.stop() end
    end)
end)

createTab("Прочее", function(p)
    toggle(p, "Ноклип", false, function(v)
        state.noclip = v
        if not v then restoreCollide() end
    end)
    toggle(p, "Anti-AFK", false, function(v) state.antiAfk = v end)
end)

-- открыть первый таб
if tabData[1] then tabData[1].btn:GetPropertyChangedSignal("Text"):Wait() end
for _, d in ipairs(tabData) do
    d.btn.TextColor3 = MUTED
    d.panel.Visible = false
end
if tabData[1] then
    tabData[1].btn.TextColor3 = TEXT
    tabData[1].ind.BackgroundTransparency = 0
    tabData[1].panel.Visible = true
end

--============================ LOOPS ============================--
UserInputService.JumpRequest:Connect(function()
    if not state.infJump then return end
    local _, hum = getHum()
    if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end)

RunService.RenderStepped:Connect(function()
    if state.thirdPerson then applyThird() end

    if state.pixelSlide then
        local char, hum = getHum()
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hum and hrp and hum.FloorMaterial ~= Enum.Material.Air then
            local dir = hum.MoveDirection
            if dir.Magnitude > 0.1 then
                local v = hrp.AssemblyLinearVelocity
                hrp.AssemblyLinearVelocity = Vector3.new(dir.X * 34, v.Y, dir.Z * 34)
            end
        end
    end
end)

RunService.Stepped:Connect(function()
    if not state.noclip then return end
    local char = player.Character
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = false end
    end
end)

player.Idled:Connect(function()
    if not state.antiAfk then return end
    pcall(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
    end)
end)

--============================ RESPAWN ============================--
player.CharacterAdded:Connect(function(char)
    task.wait(0.6)
    if state.korblox then setKorblox(true, char) end
    if state.headless then setHeadless(true, char) end
end)

--============================ KEYBIND ============================--
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.RightShift then
        main.Visible = not main.Visible
    end
end)

-- стартовый FOV
setFov(state.fov)
