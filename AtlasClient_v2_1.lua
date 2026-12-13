--[[
  ATLAS CLIENT v2.1
  Roblox Studio / Luau
  LocalScript for YOUR OWN experience / private test place.

  Setup:
  1. Put this LocalScript in StarterPlayer > StarterPlayerScripts.
  2. Tag your training NPC models with CollectionService tag "VironTarget".
     Each NPC should have a Humanoid and HumanoidRootPart.
  3. Run the experience. RightShift hides/shows the menu.

  This intentionally works only with tagged training NPCs in your own game.
  It does not inject into other games, bypass anti-cheat, or target real players.
]]

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local TAG = "VironTarget"
local ACCENT = Color3.fromRGB(45, 145, 255)
local ACCENT2 = Color3.fromRGB(0, 225, 255)
local BG = Color3.fromRGB(12, 13, 19)
local PANEL = Color3.fromRGB(20, 21, 31)
local PANEL2 = Color3.fromRGB(27, 28, 41)
local TEXT = Color3.fromRGB(238, 239, 248)
local MUTED = Color3.fromRGB(139, 143, 163)
local LINE = Color3.fromRGB(53, 55, 75)

local state = {
    menu = true,
    box2d = false,
    box3d = false,
    skeleton = false,
    names = true,
    health = true,
    distance = true,
    aimAssist = false,
    aimFov = 120,
    smoothness = 0.18,
    accent = ACCENT,
}

local gui = Instance.new("ScreenGui")
gui.Name = "VironClient"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = player:WaitForChild("PlayerGui")

local root = Instance.new("Frame")
root.Name = "Main"
root.Size = UDim2.fromOffset(690, 455)
root.Position = UDim2.new(0.5, -345, 0.5, -227)
root.BackgroundColor3 = BG
root.BorderSizePixel = 0
root.Parent = gui
Instance.new("UICorner", root).CornerRadius = UDim.new(0, 14)

local rootStroke = Instance.new("UIStroke")
rootStroke.Color = ACCENT
rootStroke.Transparency = 0.28
rootStroke.Thickness = 1.3
rootStroke.Parent = root

local gradient = Instance.new("UIGradient")
gradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(10, 28, 52)),
    ColorSequenceKeypoint.new(0.55, BG),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(7, 24, 42)),
})
gradient.Rotation = 25

gradient.Parent = root

-- Decorative diagonal tech pattern (subtle, non-interactive)
local pattern = Instance.new("Frame")
pattern.Name = "AtlasPattern"
pattern.BackgroundTransparency = 1
pattern.ClipsDescendants = true
pattern.Size = UDim2.fromScale(1, 1)
pattern.ZIndex = 0
pattern.Parent = root
Instance.new("UICorner", pattern).CornerRadius = UDim.new(0, 14)

for i = 1, 13 do
    local stripe = Instance.new("Frame")
    stripe.Name = "PatternLine"
    stripe.BorderSizePixel = 0
    stripe.BackgroundColor3 = Color3.fromRGB(35, 115, 190)
    stripe.BackgroundTransparency = 0.91
    stripe.Size = UDim2.new(0, 1, 1.5, 0)
    stripe.Position = UDim2.new(0, i * 62 - 100, -0.2, 0)
    stripe.Rotation = 28
    stripe.ZIndex = 0
    stripe.Parent = pattern
end

local cornerMark = Instance.new("TextLabel")
cornerMark.Name = "AtlasSigil"
cornerMark.BackgroundTransparency = 1
cornerMark.AnchorPoint = Vector2.new(1, 1)
cornerMark.Position = UDim2.new(1, -22, 1, -12)
cornerMark.Size = UDim2.fromOffset(130, 70)
cornerMark.Font = Enum.Font.GothamBlack
cornerMark.Text = "A  /  01"
cornerMark.TextColor3 = Color3.fromRGB(30, 100, 160)
cornerMark.TextTransparency = 0.82
cornerMark.TextSize = 25
cornerMark.Rotation = -8
cornerMark.ZIndex = 0
cornerMark.Parent = root

-- Keep the main UI above the decorative texture.

local topGlow = Instance.new("Frame")
topGlow.Size = UDim2.new(1, -28, 0, 2)
topGlow.Position = UDim2.fromOffset(14, 0)
topGlow.BackgroundColor3 = ACCENT
topGlow.BorderSizePixel = 0
topGlow.Parent = root
local glowGradient = Instance.new("UIGradient")
glowGradient.Color = ColorSequence.new(ACCENT, ACCENT2)
glowGradient.Parent = topGlow

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 174, 1, -20)
sidebar.Position = UDim2.fromOffset(10, 10)
sidebar.BackgroundColor3 = Color3.fromRGB(16, 17, 26)
sidebar.BackgroundTransparency = 0.08
sidebar.BorderSizePixel = 0
sidebar.Parent = root
Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 11)

local brand = Instance.new("TextLabel")
brand.BackgroundTransparency = 1
brand.Position = UDim2.fromOffset(17, 17)
brand.Size = UDim2.new(1, -30, 0, 32)
brand.Font = Enum.Font.GothamBlack
brand.Text = "ATLAS"
brand.TextColor3 = TEXT
brand.TextSize = 25
brand.TextXAlignment = Enum.TextXAlignment.Left
brand.Parent = sidebar

local subBrand = Instance.new("TextLabel")
subBrand.BackgroundTransparency = 1
subBrand.Position = UDim2.fromOffset(18, 48)
subBrand.Size = UDim2.new(1, -30, 0, 17)
subBrand.Font = Enum.Font.GothamMedium
subBrand.Text = "CLIENT  /  v2.1"
subBrand.TextColor3 = ACCENT
subBrand.TextSize = 10
subBrand.TextXAlignment = Enum.TextXAlignment.Left
subBrand.Parent = sidebar

local divider = Instance.new("Frame")
divider.Position = UDim2.fromOffset(16, 76)
divider.Size = UDim2.new(1, -32, 0, 1)
divider.BackgroundColor3 = LINE
divider.BorderSizePixel = 0
divider.Parent = sidebar

local navHolder = Instance.new("Frame")
navHolder.BackgroundTransparency = 1
navHolder.Position = UDim2.fromOffset(10, 91)
navHolder.Size = UDim2.new(1, -20, 0, 220)
navHolder.Parent = sidebar
local navLayout = Instance.new("UIListLayout")
navLayout.Padding = UDim.new(0, 7)
navLayout.SortOrder = Enum.SortOrder.LayoutOrder
navLayout.Parent = navHolder

local footer = Instance.new("TextLabel")
footer.BackgroundTransparency = 1
footer.Position = UDim2.new(0, 16, 1, -47)
footer.Size = UDim2.new(1, -28, 0, 32)
footer.Font = Enum.Font.Gotham
footer.Text = "PRIVATE TRAINING BUILD\nRightShift  •  Toggle UI"
footer.TextColor3 = MUTED
footer.TextSize = 9
footer.TextXAlignment = Enum.TextXAlignment.Left
footer.TextYAlignment = Enum.TextYAlignment.Bottom
footer.Parent = sidebar

local content = Instance.new("Frame")
content.BackgroundTransparency = 1
content.Position = UDim2.fromOffset(198, 18)
content.Size = UDim2.new(1, -216, 1, -36)
content.Parent = root

local pageTitle = Instance.new("TextLabel")
pageTitle.BackgroundTransparency = 1
pageTitle.Size = UDim2.new(1, -50, 0, 34)
pageTitle.Font = Enum.Font.GothamBold
pageTitle.Text = "VISUALS"
pageTitle.TextColor3 = TEXT
pageTitle.TextSize = 20
pageTitle.TextXAlignment = Enum.TextXAlignment.Left
pageTitle.Parent = content

local pageHint = Instance.new("TextLabel")
pageHint.BackgroundTransparency = 1
pageHint.Position = UDim2.fromOffset(0, 32)
pageHint.Size = UDim2.new(1, 0, 0, 20)
pageHint.Font = Enum.Font.Gotham
pageHint.Text = "Training NPC overlay controls"
pageHint.TextColor3 = MUTED
pageHint.TextSize = 11
pageHint.TextXAlignment = Enum.TextXAlignment.Left
pageHint.Parent = content

local pages = {}
local navButtons = {}
local currentPage = "Visuals"

local function makePage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.Position = UDim2.fromOffset(0, 64)
    page.Size = UDim2.new(1, 0, 1, -64)
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = ACCENT
    page.CanvasSize = UDim2.new()
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = content
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 9)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = page
    pages[name] = page
    return page
end

local function section(parent, title, detail)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -6, 0, 52)
    card.BackgroundColor3 = PANEL
    card.BorderSizePixel = 0
    card.Parent = parent
    Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
    local stroke = Instance.new("UIStroke")
    stroke.Color = LINE
    stroke.Transparency = 0.45
    stroke.Parent = card
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Position = UDim2.fromOffset(13, 6)
    t.Size = UDim2.new(1, -24, 0, 20)
    t.Font = Enum.Font.GothamSemibold
    t.Text = title
    t.TextColor3 = TEXT
    t.TextSize = 12
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = card
    local d = Instance.new("TextLabel")
    d.BackgroundTransparency = 1
    d.Position = UDim2.fromOffset(13, 27)
    d.Size = UDim2.new(1, -24, 0, 16)
    d.Font = Enum.Font.Gotham
    d.Text = detail or ""
    d.TextColor3 = MUTED
    d.TextSize = 10
    d.TextXAlignment = Enum.TextXAlignment.Left
    d.Parent = card
    return card
end

local function toggle(parent, title, detail, key, default)
    state[key] = default
    local card = section(parent, title, detail)
    card.Size = UDim2.new(1, -6, 0, 58)
    local button = Instance.new("TextButton")
    button.AutoButtonColor = false
    button.AnchorPoint = Vector2.new(1, 0.5)
    button.Position = UDim2.new(1, -14, 0.5, 0)
    button.Size = UDim2.fromOffset(42, 23)
    button.BackgroundColor3 = default and ACCENT or PANEL2
    button.Text = ""
    button.Parent = card
    Instance.new("UICorner", button).CornerRadius = UDim.new(1, 0)
    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(17, 17)
    knob.Position = default and UDim2.new(1, -20, 0.5, -8) or UDim2.fromOffset(3, 3)
    knob.BackgroundColor3 = TEXT
    knob.BorderSizePixel = 0
    knob.Parent = button
    Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
    local function refresh()
        local on = state[key]
        TweenService:Create(button, TweenInfo.new(0.16), {
            BackgroundColor3 = on and ACCENT or PANEL2
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.16), {
            Position = on and UDim2.new(1, -20, 0.5, -8) or UDim2.fromOffset(3, 3)
        }):Play()
    end
    button.MouseButton1Click:Connect(function()
        state[key] = not state[key]
        refresh()
    end)
    return card
end

local visualPage = makePage("Visuals")
section(visualPage, "PLAYER OVERLAYS", "Only models tagged VironTarget are displayed")
toggle(visualPage, "2D BOX ESP", "Screen-space outline around training NPCs", "box2d", false)
toggle(visualPage, "3D BOX ESP", "World-space bounding box", "box3d", false)
toggle(visualPage, "SKELETON ESP", "Rig bone lines for training dummies", "skeleton", false)
toggle(visualPage, "NAME ESP", "Show training target names", "names", true)
toggle(visualPage, "HEALTH ESP", "Show target health", "health", true)
toggle(visualPage, "DISTANCE ESP", "Show distance in studs", "distance", true)

local combatPage = makePage("Combat")
section(combatPage, "TRAINING ASSIST", "Camera assistance is limited to tagged training NPCs")
toggle(combatPage, "AIM ASSIST", "Smooth camera practice lock on tagged NPCs", "aimAssist", false)
local fovCard = section(combatPage, "AIM FOV", "Field of view radius: 120 px")
local fovMinus = Instance.new("TextButton")
fovMinus.Size = UDim2.fromOffset(30, 25)
fovMinus.Position = UDim2.new(1, -82, 0.5, -12)
fovMinus.Text = "−"
fovMinus.Font = Enum.Font.GothamBold
fovMinus.TextSize = 16
fovMinus.TextColor3 = TEXT
fovMinus.BackgroundColor3 = PANEL2
fovMinus.Parent = fovCard
Instance.new("UICorner", fovMinus).CornerRadius = UDim.new(0, 6)
local fovPlus = fovMinus:Clone()
fovPlus.Position = UDim2.new(1, -43, 0.5, -12)
fovPlus.Text = "+"
fovPlus.Parent = fovCard
local function updateFovText()
    fovCard:FindFirstChildWhichIsA("TextLabel").Text = "Field of view radius: " .. state.aimFov .. " px"
end
fovMinus.MouseButton1Click:Connect(function()
    state.aimFov = math.max(40, state.aimFov - 10)
    updateFovText()
end)
fovPlus.MouseButton1Click:Connect(function()
    state.aimFov = math.min(300, state.aimFov + 10)
    updateFovText()
end)

local playersPage = makePage("Players")
section(playersPage, "TARGET FILTER", "VironTarget CollectionService tag")
section(playersPage, "SUPPORTED RIGS", "NPC model with Humanoid + HumanoidRootPart")
section(playersPage, "SAFETY", "No real-player tracking or game injection")

local settingsPage = makePage("Settings")
section(settingsPage, "INTERFACE", "RightShift toggles the menu")
section(settingsPage, "THEME", "Violet / cyan neon • animated accents")
section(settingsPage, "BUILD", "ATLAS CLIENT v2.1 • Studio edition")

local aboutPage = makePage("About")
section(aboutPage, "ATLAS CLIENT", "A clean training overlay for your own Roblox experience")
section(aboutPage, "HOW TO USE", "Tag your NPC models with VironTarget")
section(aboutPage, "NOTICE", "Designed for Roblox Studio test environments")

local function showPage(name)
    currentPage = name
    pageTitle.Text = string.upper(name)
    pageHint.Text = ({
        Visuals = "Training NPC overlay controls",
        Combat = "Practice camera assistance",
        Players = "Target setup and supported rigs",
        Settings = "Interface preferences",
        About = "Project information",
    })[name] or ""
    for pageName, page in pairs(pages) do
        page.Visible = pageName == name
    end
    for navName, button in pairs(navButtons) do
        local active = navName == name
        button.BackgroundColor3 = active and Color3.fromRGB(19, 53, 88) or Color3.fromRGB(16, 17, 26)
        button.TextColor3 = active and TEXT or MUTED
    end
end

for _, name in ipairs({"Combat", "Visuals", "Players", "Settings", "About"}) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, 0, 0, 36)
    button.BackgroundColor3 = Color3.fromRGB(16, 17, 26)
    button.BorderSizePixel = 0
    button.AutoButtonColor = false
    button.Font = Enum.Font.GothamSemibold
    button.Text = "   " .. name
    button.TextColor3 = MUTED
    button.TextSize = 12
    button.TextXAlignment = Enum.TextXAlignment.Left
    button.Parent = navHolder
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)
    button.MouseButton1Click:Connect(function()
        showPage(name)
    end)
    navButtons[name] = button
end
showPage("Visuals")

-- Entrance animation
local finalSize = root.Size
root.Size = UDim2.fromOffset(650, 420)
root.BackgroundTransparency = 0.18
TweenService:Create(root, TweenInfo.new(0.38, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
    Size = finalSize,
    BackgroundTransparency = 0
}):Play()

-- Slow animated blue accent glow
task.spawn(function()
    while gui.Parent do
        TweenService:Create(rootStroke, TweenInfo.new(1.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            Transparency = 0.08,
            Color = ACCENT2
        }):Play()
        task.wait(1.35)
        TweenService:Create(rootStroke, TweenInfo.new(1.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
            Transparency = 0.32,
            Color = ACCENT
        }):Play()
        task.wait(1.35)
    end
end)

-- Draggable window
local dragging, dragStart, startPos
root.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = root.Position
    end
end)
root.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - dragStart
        root.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.RightShift then
        state.menu = not state.menu
        root.Visible = state.menu
    end
end)

-- ESP objects are created only for tagged NPC models.
local overlays = {}

local function makeOverlay(model)
    if overlays[model] then return end
    local humanoid = model:FindFirstChildOfClass("Humanoid")
    local hrp = model:FindFirstChild("HumanoidRootPart")
    if not humanoid or not hrp then return end

    local highlight = Instance.new("Highlight")
    highlight.Name = "VironHighlight"
    highlight.Adornee = model
    highlight.FillColor = ACCENT
    highlight.OutlineColor = ACCENT2
    highlight.FillTransparency = 0.82
    highlight.OutlineTransparency = 0.12
    highlight.Enabled = false
    highlight.Parent = gui

    local box = Instance.new("BoxHandleAdornment")
    box.Name = "Viron3DBox"
    box.Adornee = hrp
    box.Size = Vector3.new(4, 6, 2)
    box.Color3 = ACCENT2
    box.Transparency = 0.72
    box.AlwaysOnTop = true
    box.ZIndex = 5
    box.Visible = false
    box.Parent = gui

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "VironInfo"
    billboard.Adornee = hrp
    billboard.Size = UDim2.fromOffset(180, 42)
    billboard.StudsOffset = Vector3.new(0, 3.6, 0)
    billboard.AlwaysOnTop = true
    billboard.Enabled = false
    billboard.Parent = gui

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBold
    label.TextSize = 11
    label.TextColor3 = TEXT
    label.TextStrokeTransparency = 0.35
    label.Parent = billboard

    overlays[model] = {
        highlight = highlight,
        box = box,
        billboard = billboard,
        label = label,
        humanoid = humanoid,
        hrp = hrp,
        lines = {},
        box2d = nil,
    }
end

local function removeOverlay(model)
    local data = overlays[model]
    if not data then return end
    data.highlight:Destroy()
    data.box:Destroy()
    data.billboard:Destroy()
    if data.box2d then data.box2d:Destroy() end
    for _, line in ipairs(data.lines) do line:Destroy() end
    overlays[model] = nil
end

local function makeLine(parent)
    local line = Instance.new("Frame")
    line.AnchorPoint = Vector2.new(0.5, 0.5)
    line.BorderSizePixel = 0
    line.BackgroundColor3 = ACCENT2
    line.Visible = false
    line.Parent = parent
    return line
end

local function drawLine(line, a, b)
    local delta = b - a
    line.Position = UDim2.fromOffset((a.X + b.X) / 2, (a.Y + b.Y) / 2)
    line.Size = UDim2.fromOffset(delta.Magnitude, 2)
    line.Rotation = math.deg(math.atan2(delta.Y, delta.X))
    line.Visible = true
end

local skeletonPairs = {
    {"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"},
    {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"LeftLowerArm", "LeftHand"},
    {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}, {"RightLowerArm", "RightHand"},
    {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LeftLowerLeg", "LeftFoot"},
    {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"RightLowerLeg", "RightFoot"},
}

local function getScreenBounds(model)
    local cf, size = model:GetBoundingBox()
    local corners = {}
    for x = -1, 1, 2 do
        for y = -1, 1, 2 do
            for z = -1, 1, 2 do
                local world = cf:PointToWorldSpace(Vector3.new(size.X*x/2, size.Y*y/2, size.Z*z/2))
                local point, visible = camera:WorldToViewportPoint(world)
                if visible then table.insert(corners, Vector2.new(point.X, point.Y)) end
            end
        end
    end
    if #corners < 2 then return nil end
    local minX, minY = math.huge, math.huge
    local maxX, maxY = -math.huge, -math.huge
    for _, p in ipairs(corners) do
        minX, minY = math.min(minX, p.X), math.min(minY, p.Y)
        maxX, maxY = math.max(maxX, p.X), math.max(maxY, p.Y)
    end
    return minX, minY, maxX-minX, maxY-minY
end

local function updateOverlay(model, data)
    if not model.Parent or not data.hrp.Parent then
        removeOverlay(model)
        return
    end

    data.highlight.Enabled = state.box3d
    data.box.Visible = state.box3d
    data.billboard.Enabled = state.names or state.health or state.distance

    local bits = {}
    if state.names then table.insert(bits, model.Name) end
    if state.health then
        table.insert(bits, ("HP %d"):format(math.max(0, math.floor(data.humanoid.Health))))
    end
    if state.distance then
        local char = player.Character
        local myRoot = char and char:FindFirstChild("HumanoidRootPart")
        if myRoot then
            table.insert(bits, ("%d studs"):format((myRoot.Position-data.hrp.Position).Magnitude))
        end
    end
    data.label.Text = table.concat(bits, "  •  ")

    if state.box2d then
        if not data.box2d then
            local frame = Instance.new("Frame")
            frame.BackgroundTransparency = 1
            frame.BorderSizePixel = 0
            frame.Parent = gui
            local stroke = Instance.new("UIStroke")
            stroke.Color = ACCENT2
            stroke.Thickness = 1.5
            stroke.Parent = frame
            data.box2d = frame
        end
        local x, y, w, h = getScreenBounds(model)
        if x then
            data.box2d.Position = UDim2.fromOffset(x, y)
            data.box2d.Size = UDim2.fromOffset(w, h)
            data.box2d.Visible = true
        else
            data.box2d.Visible = false
        end
    elseif data.box2d then
        data.box2d.Visible = false
    end

    if state.skeleton then
        local index = 0
        for _, pair in ipairs(skeletonPairs) do
            local partA = model:FindFirstChild(pair[1])
            local partB = model:FindFirstChild(pair[2])
            if partA and partB and partA:IsA("BasePart") and partB:IsA("BasePart") then
                index += 1
                local line = data.lines[index]
                if not line then
                    line = makeLine(gui)
                    data.lines[index] = line
                end
                local a, va = camera:WorldToViewportPoint(partA.Position)
                local b, vb = camera:WorldToViewportPoint(partB.Position)
                if va and vb then
                    drawLine(line, Vector2.new(a.X, a.Y), Vector2.new(b.X, b.Y))
                else
                    line.Visible = false
                end
            end
        end
        for i = index + 1, #data.lines do data.lines[i].Visible = false end
    else
        for _, line in ipairs(data.lines) do line.Visible = false end
    end
end

for _, model in ipairs(CollectionService:GetTagged(TAG)) do makeOverlay(model) end
CollectionService:GetInstanceAddedSignal(TAG):Connect(makeOverlay)
CollectionService:GetInstanceRemovedSignal(TAG):Connect(removeOverlay)

-- Simple camera practice assist, restricted to tagged training NPCs.
local fovCircle = Instance.new("Frame")
fovCircle.Name = "VironFOV"
fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
fovCircle.Position = UDim2.fromScale(0.5, 0.5)
fovCircle.Size = UDim2.fromOffset(state.aimFov*2, state.aimFov*2)
fovCircle.BackgroundTransparency = 1
fovCircle.Visible = false
fovCircle.Parent = gui
local fovStroke = Instance.new("UIStroke")
fovStroke.Color = ACCENT
fovStroke.Transparency = 0.25
fovStroke.Thickness = 1
fovStroke.Parent = fovCircle
Instance.new("UICorner", fovCircle).CornerRadius = UDim.new(1, 0)

RunService.RenderStepped:Connect(function()
    camera = workspace.CurrentCamera
    for model, data in pairs(overlays) do
        updateOverlay(model, data)
    end

    fovCircle.Visible = state.aimAssist
    fovCircle.Size = UDim2.fromOffset(state.aimFov*2, state.aimFov*2)

    if state.aimAssist then
        local center = camera.ViewportSize / 2
        local bestPart, bestDistance = nil, state.aimFov
        for model in pairs(overlays) do
            local humanoid = model:FindFirstChildOfClass("Humanoid")
            local head = model:FindFirstChild("Head") or model:FindFirstChild("HumanoidRootPart")
            if humanoid and humanoid.Health > 0 and head then
                local point, visible = camera:WorldToViewportPoint(head.Position)
                if visible then
                    local distance = (Vector2.new(point.X, point.Y) - center).Magnitude
                    if distance < bestDistance then
                        bestDistance = distance
                        bestPart = head
                    end
                end
            end
        end
        if bestPart then
            local target = CFrame.new(camera.CFrame.Position, bestPart.Position)
            camera.CFrame = camera.CFrame:Lerp(target, state.smoothness)
        end
    end
end)

print("ATLAS CLIENT v2.1 loaded. Tag training NPCs with: " .. TAG)
