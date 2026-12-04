-- NovaxyHub Lite — Slap Battles
-- Paste directly into the executor. RightShift toggles.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local TeleportService = game:GetService("TeleportService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LP = Players.LocalPlayer

local Theme = {
    bg = Color3.fromRGB(14, 12, 20),
    panel = Color3.fromRGB(24, 21, 34),
    panel2 = Color3.fromRGB(31, 27, 44),
    text = Color3.fromRGB(244, 242, 250),
    sub = Color3.fromRGB(150, 143, 172),
    dim = Color3.fromRGB(96, 90, 112),
    accent = Color3.fromRGB(168, 96, 255),
    deep = Color3.fromRGB(116, 60, 230),
    good = Color3.fromRGB(86, 226, 150),
    bad = Color3.fromRGB(255, 122, 122),
}

local function new(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then o[k] = v end
    end
    if parent then o.Parent = parent end
    return o
end

local function corner(o, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 8)
    c.Parent = o
    return c
end

local function stroke(o, color, t)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(48, 43, 64)
    s.Thickness = t or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = o
    return s
end

local function play(o, time, props, style, dir)
    local t = TweenService:Create(o, TweenInfo.new(time or 0.2, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
    t:Play()
    return t
end

local State = {
    speed = 16,
    jump = 50,
    fly = false,
    esp = false,
    infJump = false,
    noclip = false,
    antiVoid = false,
    slapAura = false,
}

local GuiParent = (gethui and gethui()) or LP:WaitForChild("PlayerGui")

local ScreenGui = new("ScreenGui", {
    Name = "NovaxyHubLite",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, GuiParent)

local Window = new("Frame", {
    Size = UDim2.fromOffset(620, 400),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Theme.bg,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, ScreenGui)
corner(Window, 14)
stroke(Window, Color3.fromRGB(52, 46, 70), 1)

local Header = new("Frame", {
    Size = UDim2.new(1, 0, 0, 50),
    BackgroundTransparency = 1,
}, Window)
new("TextLabel", {
    Size = UDim2.new(1, -100, 1, 0),
    Position = UDim2.fromOffset(18, 0),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextColor3 = Theme.text,
    TextXAlignment = Enum.TextXAlignment.Left,
    RichText = true,
    Text = 'Novaxy<font color="#a860ff">Hub</font> <font size="11" color="#968fa8">Lite</font>',
}, Header)

local Close = new("TextButton", {
    Size = UDim2.fromOffset(26, 26),
    Position = UDim2.new(1, -38, 0, 12),
    BackgroundColor3 = Theme.panel,
    AutoButtonColor = false,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextColor3 = Theme.sub,
    Text = "x",
}, Header)
corner(Close, 7)

local Body = new("Frame", {
    Size = UDim2.new(1, 0, 1, -50),
    Position = UDim2.fromOffset(0, 50),
    BackgroundTransparency = 1,
}, Window)

local Sidebar = new("Frame", {
    Size = UDim2.new(0, 150, 1, 0),
    BackgroundColor3 = Color3.fromRGB(17, 15, 25),
    BorderSizePixel = 0,
}, Body)

local Content = new("Frame", {
    Size = UDim2.new(1, -150, 1, 0),
    Position = UDim2.fromOffset(150, 0),
    BackgroundTransparency = 1,
}, Body)

local Pages = {}
local NavButtons = {}
local function makePage(name)
    local page = new("Frame", {
        Size = UDim2.new(1, -28, 1, -24),
        Position = UDim2.fromOffset(14, 12),
        BackgroundTransparency = 1,
        Visible = false,
    }, Content)
    Pages[name] = page
    return page
end

local currentPage
local function switchPage(name)
    if currentPage == name then return end
    currentPage = name
    for key, page in pairs(Pages) do
        page.Visible = (key == name)
    end
    for key, btn in pairs(NavButtons) do
        play(btn, 0.15, {
            BackgroundColor3 = key == name and Theme.deep or Theme.panel,
            BackgroundTransparency = key == name and 0.25 or 1,
        })
    end
end

local names = { "Home", "Scripts", "Settings" }
for i, name in ipairs(names) do
    local b = new("TextButton", {
        Size = UDim2.new(1, -20, 0, 38),
        Position = UDim2.fromOffset(10, 12 + (i - 1) * 44),
        BackgroundColor3 = Theme.deep,
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Theme.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "   " .. name,
    }, Sidebar)
    corner(b, 8)
    b.MouseButton1Click:Connect(function() switchPage(name) end)
    NavButtons[name] = b
end

local UnloadButton = new("TextButton", {
    Size = UDim2.new(1, -20, 0, 32),
    Position = UDim2.new(0, 10, 1, -44),
    BackgroundColor3 = Color3.fromRGB(70, 30, 40),
    AutoButtonColor = false,
    Font = Enum.Font.GothamMedium,
    TextSize = 11,
    TextColor3 = Theme.text,
    Text = "Unload",
}, Sidebar)
corner(UnloadButton, 8)

-- Home

local Home = makePage("Home")
new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 26),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    TextColor3 = Theme.text,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Welcome back",
}, Home)
new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 16),
    Position = UDim2.fromOffset(0, 28),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextColor3 = Theme.sub,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Slap Battles module loaded. RightShift toggles the hub.",
}, Home)

local function statCard(x, title, key)
    local c = new("Frame", {
        Size = UDim2.fromOffset(136, 64),
        Position = UDim2.fromOffset(x, 64),
        BackgroundColor3 = Theme.panel,
        BorderSizePixel = 0,
    }, Home)
    corner(c, 10)
    stroke(c)
    new("TextLabel", {
        Size = UDim2.new(1, -20, 0, 14),
        Position = UDim2.fromOffset(12, 10),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextColor3 = Theme.dim,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = title,
    }, c)
    return new("TextLabel", {
        Size = UDim2.new(1, -20, 0, 20),
        Position = UDim2.fromOffset(12, 28),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 16,
        TextColor3 = Theme.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "--",
    }, c)
end

local playerStat = statCard(0, "Players", "players")
local fpsStat = statCard(146, "FPS", "fps")
local pingStat = statCard(292, "Ping", "ping")

local function bigButton(text, y, color, fn)
    local b = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 36),
        Position = UDim2.fromOffset(0, y),
        BackgroundColor3 = color or Theme.deep,
        AutoButtonColor = false,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Theme.text,
        Text = text,
    }, Home)
    corner(b, 8)
    b.MouseButton1Click:Connect(fn)
    return b
end

bigButton("Open Scripts", 150, Theme.deep, function() switchPage("Scripts") end)
bigButton("Rejoin Server", 194, Theme.panel2, function()
    TeleportService:Teleport(game.PlaceId, LP)
end)

-- Scripts

local Scripts = new("ScrollingFrame", {
    Size = UDim2.new(1, -28, 1, -24),
    Position = UDim2.fromOffset(14, 12),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.accent,
    ScrollBarImageTransparency = 0.4,
    Visible = false,
}, Content)
Pages.Scripts = Scripts
local function sectionLabel(text, y)
    new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16),
        Position = UDim2.fromOffset(0, y),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = Theme.dim,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = text,
    }, Scripts)
end

local rowsY = 0
local function toggleRow(label, key, handler)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 40),
        Position = UDim2.fromOffset(0, rowsY),
        BackgroundColor3 = Theme.panel,
        BorderSizePixel = 0,
    }, Scripts)
    corner(row, 8)
    new("TextLabel", {
        Size = UDim2.new(1, -70, 1, 0),
        Position = UDim2.fromOffset(12, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Theme.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = label,
    }, row)
    local sw = new("Frame", {
        Size = UDim2.fromOffset(38, 22),
        Position = UDim2.new(1, -50, 0.5, -11),
        BackgroundColor3 = State[key] and Theme.accent or Color3.fromRGB(50, 44, 64),
        BorderSizePixel = 0,
    }, row)
    corner(sw, 11)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(16, 16),
        Position = State[key] and UDim2.new(0, 19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
        BackgroundColor3 = Theme.text,
        BorderSizePixel = 0,
    }, sw)
    corner(knob, 8)
    local hit = new("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
    }, sw)
    hit.MouseButton1Click:Connect(function()
        State[key] = not State[key]
        local on = State[key]
        play(sw, 0.2, { BackgroundColor3 = on and Theme.accent or Color3.fromRGB(50, 44, 64) })
        play(knob, 0.25, { Position = on and UDim2.new(0, 19, 0.5, -8) or UDim2.new(0, 3, 0.5, -8) }, Enum.EasingStyle.Back)
        if handler then pcall(handler, on) end
    end)
    rowsY += 44
    return row
end

local function sliderRow(label, key, min, max, handler)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 48),
        Position = UDim2.fromOffset(0, rowsY),
        BackgroundColor3 = Theme.panel,
        BorderSizePixel = 0,
    }, Scripts)
    corner(row, 8)
    new("TextLabel", {
        Size = UDim2.new(1, -70, 0, 16),
        Position = UDim2.fromOffset(12, 6),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Theme.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = label,
    }, row)
    local value = new("TextLabel", {
        Size = UDim2.fromOffset(50, 16),
        Position = UDim2.new(1, -12, 0, 6),
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = Theme.accent,
        TextXAlignment = Enum.TextXAlignment.Right,
        Text = tostring(State[key]),
    }, row)
    local track = new("Frame", {
        Size = UDim2.new(1, -24, 0, 5),
        Position = UDim2.fromOffset(12, 30),
        BackgroundColor3 = Color3.fromRGB(50, 44, 64),
        BorderSizePixel = 0,
    }, row)
    corner(track, 3)
    local fill = new("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Theme.accent,
        BorderSizePixel = 0,
    }, track)
    corner(fill, 3)
    local function apply(v, fire)
        v = math.clamp(v, min, max)
        State[key] = math.floor(v + 0.5)
        local a = (State[key] - min) / (max - min)
        fill.Size = UDim2.new(a, 0, 1, 0)
        value.Text = tostring(State[key])
        if fire and handler then pcall(handler, State[key]) end
    end
    apply(State[key], false)
    local dragging = false
    local function update(input)
        local rel = math.clamp((input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
        apply(min + rel * (max - min), true)
    end
    track.InputBegan:Connect(function(input)
        dragging = true
        update(input)
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            update(input)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    rowsY += 52
end

sectionLabel("MOVEMENT", rowsY)
rowsY += 20
sliderRow("Walk Speed", "speed", 16, 250, function(v)
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = v end
end)
sliderRow("Jump Power", "jump", 50, 300, function(v)
    local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.UseJumpPower = true; hum.JumpPower = v end
end)
toggleRow("Infinite Jump", "infJump")
toggleRow("Fly", "fly")

rowsY += 6
sectionLabel("COMBAT", rowsY)
rowsY += 20
toggleRow("Slap Aura", "slapAura")
toggleRow("Player ESP", "esp", function(on)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LP and plr.Character then
            local old = plr.Character:FindFirstChild("NovaxyESP")
            if old then old:Destroy() end
            if on then
                local h = Instance.new("Highlight")
                h.Name = "NovaxyESP"
                h.Adornee = plr.Character
                h.FillColor = Theme.accent
                h.FillTransparency = 0.7
                h.OutlineColor = Theme.accent
                h.Parent = plr.Character
            end
        end
    end
end)

rowsY += 6
sectionLabel("UTILITY", rowsY)
rowsY += 20
toggleRow("Noclip", "noclip", function(on)
    local char = LP.Character
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then
            p.CanCollide = (not on) and p.Name ~= "HumanoidRootPart"
        end
    end
end)
toggleRow("Anti-Void", "antiVoid")
local tpLabels = { "Slapple Island", "Cannon Island", "The Plate", "Brazil" }
local tpKeys = { "slapple", "cannon", "plate", "brazil" }
for i = 1, #tpLabels do
    local b = new("TextButton", {
        Size = UDim2.fromOffset(148, 32),
        Position = UDim2.fromOffset(((i - 1) % 2) * 156, rowsY + math.floor((i - 1) / 2) * 40),
        BackgroundColor3 = Theme.panel2,
        AutoButtonColor = false,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = Theme.text,
        Text = tpLabels[i],
    }, Scripts)
    corner(b, 8)
    b.MouseButton1Click:Connect(function()
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        for _, inst in ipairs(Workspace:GetDescendants()) do
            if inst:IsA("BasePart") and string.find(string.lower(inst.Name), tpKeys[i], 1, true) then
                hrp.CFrame = inst.CFrame + Vector3.new(0, 8, 0)
                return
            end
        end
    end)
end

Scripts.CanvasSize = UDim2.new(0, 0, 0, rowsY + math.ceil(#tpLabels / 2) * 40 + 16)

-- Settings

local Settings = makePage("Settings")
new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 26),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 18,
    TextColor3 = Theme.text,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Settings",
}, Settings)
new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 18),
    Position = UDim2.fromOffset(0, 32),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextColor3 = Theme.sub,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextWrapped = true,
    Text = "RightShift toggles the hub. Fly uses WASD, Space up, Ctrl down.",
}, Settings)

local function settingsButton(text, y, fn)
    local b = new("TextButton", {
        Size = UDim2.new(1, 0, 0, 36),
        Position = UDim2.fromOffset(0, y),
        BackgroundColor3 = Theme.panel,
        AutoButtonColor = false,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextColor3 = Theme.text,
        Text = text,
    }, Settings)
    corner(b, 8)
    b.MouseButton1Click:Connect(fn)
end

settingsButton("Rejoin", 64, function() TeleportService:Teleport(game.PlaceId, LP) end)
settingsButton("Server Hop", 108, function()
    local req = (syn and syn.request) or http_request or (http and http.request) or request
    if not req then return end
    local ok, res = pcall(function()
        return req({ Url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?limit=100", Method = "GET" })
    end)
    if not ok or not res or not res.Body then return end
    local okj, data = pcall(function() return game:GetService("HttpService"):JSONDecode(res.Body) end)
    if not okj or not data or not data.data or #data.data == 0 then return end
    local pick = data.data[math.random(1, #data.data)]
    if pick.id and pick.id ~= game.JobId then
        TeleportService:TeleportToPlaceInstance(game.PlaceId, pick.id, LP)
    end
end)

-- Open/close, loops

local open = true
local function setOpen(v)
    if not ScreenGui.Parent then return end
    open = v
    if v then
        Window.Visible = true
        play(Window, 0.3, { Size = UDim2.fromOffset(620, 400) }, Enum.EasingStyle.Back)
    else
        play(Window, 0.2, { Size = UDim2.fromOffset(560, 360) })
        task.delay(0.2, function()
            if not open then Window.Visible = false end
        end)
    end
end

Close.MouseButton1Click:Connect(function() setOpen(false) end)
UnloadButton.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
end)
UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Keyboard
        and input.KeyCode == Enum.KeyCode.RightShift
        and not UserInputService:GetFocusedTextBox() then
        setOpen(not open)
    end
end)

local function getHum()
    return LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
end

LP.CharacterAdded:Connect(function()
    task.wait(0.5)
    local hum = getHum()
    if hum then
        hum.WalkSpeed = State.speed
        hum.UseJumpPower = true
        hum.JumpPower = State.jump
    end
end)

task.spawn(function()
    local frames = 0
    RunService.RenderStepped:Connect(function() frames += 1 end)
    while ScreenGui.Parent do
        task.wait(1)
        playerStat.Text = tostring(#Players:GetPlayers())
        fpsStat.Text = tostring(frames)
        frames = 0
        local ping = "--"
        pcall(function()
            ping = tostring(math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()))
        end)
        pingStat.Text = ping
    end
end)

task.spawn(function()
    while ScreenGui.Parent do
        if State.infJump then
            local hum = getHum()
            if hum and hum:GetState() == Enum.HumanoidStateType.Freefall then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
        task.wait(0.1)
    end
end)

task.spawn(function()
    local flyVel, flyGyro
    while ScreenGui.Parent do
        local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
        local hum = getHum()
        if State.fly and hrp then
            if not flyVel or not flyVel.Parent then
                flyVel = Instance.new("BodyVelocity")
                flyVel.Name = "NovaxyFly"
                flyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
                flyVel.P = 1250
                flyVel.Parent = hrp
                flyGyro = Instance.new("BodyGyro")
                flyGyro.Name = "NovaxyFlyGyro"
                flyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
                flyGyro.P = 2000
                flyGyro.D = 50
                flyGyro.Parent = hrp
                if hum then hum.PlatformStand = true end
            end
            local cam = Workspace.CurrentCamera
            if cam and flyVel.Parent and flyGyro.Parent then
                local dir = Vector3.new(0, 0, 0)
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += cam.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= cam.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += cam.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= cam.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
                flyVel.Velocity = dir.Magnitude > 0 and dir.Unit * 50 or Vector3.new(0, 0, 0)
                flyGyro.CFrame = cam.CFrame
            end
        else
            if flyVel and flyVel.Parent then flyVel:Destroy() end
            if flyGyro and flyGyro.Parent then flyGyro:Destroy() end
            flyVel, flyGyro = nil, nil
            if hum and hum.PlatformStand then hum.PlatformStand = false end
        end
        task.wait(0.03)
    end
end)

task.spawn(function()
    local lastHit = 0
    local slapRemote
    while ScreenGui.Parent do
        if State.slapAura then
            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if hrp and tick() - lastHit > 0.12 then
                lastHit = tick()
                if not slapRemote or not slapRemote.Parent then
                    slapRemote = nil
                    for _, inst in ipairs(ReplicatedStorage:GetDescendants()) do
                        if inst:IsA("RemoteEvent") and string.find(string.lower(inst.Name), "slap", 1, true) then
                            slapRemote = inst
                            break
                        end
                    end
                end
                if slapRemote then
                    for _, plr in ipairs(Players:GetPlayers()) do
                        if plr ~= LP and plr.Character then
                            local t = plr.Character:FindFirstChild("HumanoidRootPart")
                            if t and (t.Position - hrp.Position).Magnitude < 25 then
                                pcall(function() slapRemote:FireServer(t) end)
                            end
                        end
                    end
                end
            end
        end
        task.wait(0.1)
    end
end)

task.spawn(function()
    local safe
    while ScreenGui.Parent do
        if State.antiVoid then
            local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                if hrp.Position.Y > -40 then safe = hrp.CFrame end
                if hrp.Position.Y < -120 then
                    hrp.CFrame = safe or CFrame.new(0, 60, 0)
                end
            end
        end
        task.wait(0.3)
    end
end)

-- boot

switchPage("Home")
ScreenGui.Enabled = true
Window.Size = UDim2.fromOffset(560, 360)
Window.Visible = true
play(Window, 0.35, { Size = UDim2.fromOffset(620, 400) }, Enum.EasingStyle.Back)
print("[NovaxyHub Lite] ready")
