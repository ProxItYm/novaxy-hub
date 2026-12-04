-- NovaxyHub debug bootstrap: shows any load error on screen.
local function showError(msg)
    local Players = game:GetService("Players")
    local parent = (gethui and gethui()) or Players.LocalPlayer:WaitForChild("PlayerGui")
    local gui = Instance.new("ScreenGui")
    gui.Name = "NovaxyErrorPanel"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 2000
    gui.Parent = parent
    local box = Instance.new("Frame")
    box.Size = UDim2.fromOffset(660, 250)
    box.Position = UDim2.fromScale(0.5, 0.5)
    box.AnchorPoint = Vector2.new(0.5, 0.5)
    box.BackgroundColor3 = Color3.fromRGB(24, 12, 18)
    box.BorderSizePixel = 0
    box.Parent = gui
    local c1 = Instance.new("UICorner"); c1.CornerRadius = UDim.new(0, 12); c1.Parent = box
    local s1 = Instance.new("UIStroke"); s1.Color = Color3.fromRGB(255, 90, 90); s1.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s1.Parent = box
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -32, 0, 26); title.Position = UDim2.fromOffset(16, 14)
    title.BackgroundTransparency = 1; title.Font = Enum.Font.GothamBold; title.TextSize = 15
    title.TextColor3 = Color3.fromRGB(255, 120, 120); title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = "NovaxyHub failed"; title.Parent = box
    local body = Instance.new("TextLabel")
    body.Size = UDim2.new(1, -32, 1, -80); body.Position = UDim2.fromOffset(16, 46)
    body.BackgroundTransparency = 1; body.Font = Enum.Font.Code; body.TextSize = 12
    body.TextColor3 = Color3.fromRGB(240, 220, 225); body.TextXAlignment = Enum.TextXAlignment.Left
    body.TextYAlignment = Enum.TextYAlignment.Top; body.TextWrapped = true
    body.Text = tostring(msg); body.Parent = box
    local close = Instance.new("TextButton")
    close.Size = UDim2.fromOffset(96, 28); close.Position = UDim2.new(1, -112, 1, -40)
    close.BackgroundColor3 = Color3.fromRGB(120, 40, 55); close.Font = Enum.Font.GothamBold
    close.TextSize = 11; close.TextColor3 = Color3.fromRGB(255, 240, 242); close.Text = "Close"
    close.AutoButtonColor = false; close.Parent = box
    local c2 = Instance.new("UICorner"); c2.CornerRadius = UDim.new(0, 7); c2.Parent = close
    close.MouseButton1Click:Connect(function() gui:Destroy() end)
    warn("[NovaxyHub] " .. tostring(msg))
end

print("[NovaxyHub debug] loadstring:", tostring(loadstring ~= nil))
print("[NovaxyHub debug] HttpGet:", tostring(pcall(function() return game.HttpGet end)))

local ok, err = xpcall(function()
--[[
    NovaxyHub — custom script hub interface
    Built from scratch with Instance.new. No UI libraries.
    RightShift toggles the window. Slap Battles feature set.

    Hierarchy:
      ScreenGui
        Window (Frame, UIScale)
          Header (Frame)      -> logo, title, minimize, close
          Body (Frame)
            Sidebar (Frame)   -> profile, nav items, active indicator
            Content (Frame)
              PageTitle / PageSubtitle
              PageHost (Frame) -> Home / Scripts / Settings pages
        Pill (TextButton)     -> reopen button when closed

    Every motion runs through TweenService. State lives in one table and
    each widget owns its own render function.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G

local WINDOW_W, WINDOW_H = 780, 500
local STAGE_SCALE = 1

if env.NovaxyHub and env.NovaxyHub.Unload then
    pcall(env.NovaxyHub.Unload)
end

print("[NovaxyHub] boot")

--============================================================================
-- Theme
--============================================================================

local Theme = {
    bg       = Color3.fromRGB(12, 10, 18),
    bg2      = Color3.fromRGB(16, 13, 24),
    panel    = Color3.fromRGB(22, 19, 31),
    panel2   = Color3.fromRGB(29, 25, 42),
    track    = Color3.fromRGB(48, 42, 64),
    stroke   = Color3.fromRGB(46, 40, 62),
    accent   = Color3.fromRGB(166, 108, 255),
    deep     = Color3.fromRGB(112, 60, 234),
    cyan     = Color3.fromRGB(94, 224, 255),
    text     = Color3.fromRGB(245, 242, 251),
    sub      = Color3.fromRGB(152, 145, 174),
    dim      = Color3.fromRGB(98, 91, 116),
    good     = Color3.fromRGB(86, 226, 150),
    danger   = Color3.fromRGB(255, 107, 129),
}

local function new(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then
            obj[k] = v
        end
    end
    if parent then
        obj.Parent = parent
    end
    return obj
end

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 8)
    c.Parent = obj
    return c
end

local function stroke(obj, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or Theme.stroke
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = obj
    return s
end

local function gradientStroke(obj, colorA, colorB, rotation, thickness, transparency)
    local s = stroke(obj, Color3.new(1, 1, 1), thickness or 1, transparency or 0)
    new("UIGradient", {
        Color = ColorSequence.new(colorA, colorB),
        Rotation = rotation or 0,
    }, s)
    return s
end

local function play(obj, time, props, style, dir)
    local tween = TweenService:Create(
        obj,
        TweenInfo.new(time or 0.2, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
        props
    )
    tween:Play()
    return tween
end

local function ripple(parent, input, color)
    local px = parent.AbsoluteSize.X / 2
    local py = parent.AbsoluteSize.Y / 2
    if input then
        px = input.Position.X - parent.AbsolutePosition.X
        py = input.Position.Y - parent.AbsolutePosition.Y
    end
    local diameter = math.max(parent.AbsoluteSize.X, parent.AbsoluteSize.Y) * 1.2
    local dot = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(px, py),
        Size = UDim2.fromOffset(0, 0),
        BackgroundColor3 = color or Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.8,
        BorderSizePixel = 0,
        ZIndex = 50,
    }, parent)
    corner(dot, 999)
    local tween = play(dot, 0.5, {
        Size = UDim2.fromOffset(diameter, diameter),
        BackgroundTransparency = 1,
    }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    tween.Completed:Connect(function()
        dot:Destroy()
    end)
end

--============================================================================
-- State
--============================================================================

local State = {
    walkSpeed = 16,
    jumpPower = 50,
    flySpeed = 50,
    fly = false,
    infiniteJump = false,
    esp = false,
    noclip = false,
    antiVoid = false,
    slapAura = false,
    auraRange = 20,
    autoSlap = false,
    hitbox = false,
    hitRange = 25,
    uiScale = 1,
    uiScalePercent = 100,
}

local Keybind = Enum.KeyCode.RightShift
local capturing = false
local Connections = {}
local unloaded = false

local BadgeSolver = {}

local function addConn(conn)
    table.insert(Connections, conn)
    return conn
end

--============================================================================
-- Shell
--============================================================================

local function killGui(obj)
    if obj and obj.Parent then
        pcall(function() obj.Enabled = false end)
        pcall(function() obj:Destroy() end)
    end
end

local function clearOldInterfaces()
    if env.NovaxyHub and env.NovaxyHub.Gui then
        killGui(env.NovaxyHub.Gui)
        env.NovaxyHub.Gui = nil
    end
    local roots = {}
    local okHui, hui = pcall(function() return gethui and gethui() end)
    if okHui and hui then table.insert(roots, hui) end
    local okPg, pg = pcall(function() return LocalPlayer:FindFirstChildOfClass("PlayerGui") end)
    if okPg and pg then table.insert(roots, pg) end
    local okCore, core = pcall(function() return game:GetService("CoreGui") end)
    if okCore and core then table.insert(roots, core) end
    for _, root in ipairs(roots) do
        local ok, list = pcall(function() return root:GetDescendants() end)
        if ok and list then
            for _, obj in ipairs(list) do
                if obj:IsA("ScreenGui") and string.find(obj.Name, "Novaxy", 1, true) then
                    killGui(obj)
                end
            end
        end
    end
end

clearOldInterfaces()

local GuiParent = (gethui and gethui()) or LocalPlayer:WaitForChild("PlayerGui")

local ScreenGui = new("ScreenGui", {
    Name = "NovaxyHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    DisplayOrder = 999,
}, GuiParent)

local ModalBackdrop = new("Frame", {
    Name = "NovaxyModalBackdrop",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 0,
}, ScreenGui)

local Window = new("Frame", {
    Size = UDim2.fromOffset(WINDOW_W, WINDOW_H),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Theme.bg,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Visible = false,
}, ScreenGui)
corner(Window, 16)
local WindowStroke = gradientStroke(Window, Theme.accent, Color3.fromRGB(52, 40, 78), 45, 1, 0.15)

local WinScale = new("UIScale", { Scale = 1 }, Window)

local Stage = new("Frame", {
    Size = UDim2.fromOffset(780, 500),
    Position = UDim2.new(0.5, 0, 0, 0),
    AnchorPoint = Vector2.new(0.5, 0),
    BackgroundTransparency = 1,
}, Window)
local StageScale = new("UIScale", { Scale = STAGE_SCALE }, Stage)

local Backdrop = new("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Theme.bg2,
    BorderSizePixel = 0,
    ZIndex = 0,
}, Stage)
corner(Backdrop, 16)
new("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 20, 58)),
        ColorSequenceKeypoint.new(0.45, Color3.fromRGB(14, 12, 22)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 8, 14)),
    }),
    Rotation = 90,
}, Backdrop)

local GlowOne = new("Frame", {
    Size = UDim2.fromOffset(420, 240),
    Position = UDim2.fromOffset(-110, -120),
    BackgroundColor3 = Theme.deep,
    BackgroundTransparency = 0.9,
    BorderSizePixel = 0,
    ZIndex = 0,
}, Stage)
corner(GlowOne, 120)

local GlowTwo = new("Frame", {
    Size = UDim2.fromOffset(320, 320),
    Position = UDim2.fromOffset(560, 300),
    BackgroundColor3 = Theme.cyan,
    BackgroundTransparency = 0.97,
    BorderSizePixel = 0,
    ZIndex = 0,
}, Stage)
corner(GlowTwo, 160)

--============================================================================
-- Header
--============================================================================

local Header = new("Frame", {
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundTransparency = 1,
    ZIndex = 3,
}, Stage)
new("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = Theme.stroke,
    BackgroundTransparency = 0.3,
    BorderSizePixel = 0,
}, Header)

local Logo = new("Frame", {
    Size = UDim2.fromOffset(30, 30),
    Position = UDim2.fromOffset(18, 14),
    BackgroundColor3 = Theme.deep,
    BorderSizePixel = 0,
}, Header)
corner(Logo, 9)
new("UIGradient", {
    Color = ColorSequence.new(Theme.accent, Theme.deep),
    Rotation = 45,
}, Logo)
new("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextColor3 = Theme.text,
    Text = "N",
}, Logo)
local LogoStroke = stroke(Logo, Theme.accent, 1, 0.7)

local TitleText = new("TextLabel", {
    Size = UDim2.fromOffset(220, 30),
    Position = UDim2.fromOffset(58, 13),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack,
    TextSize = 18,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "NovaxyHub",
}, Header)
new("UIGradient", {
    Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Theme.accent),
    Rotation = 0,
}, TitleText)

local Version = new("Frame", {
    Size = UDim2.fromOffset(48, 18),
    Position = UDim2.fromOffset(168, 21),
    BackgroundColor3 = Theme.deep,
    BackgroundTransparency = 0.8,
    BorderSizePixel = 0,
}, Header)
corner(Version, 5)
new("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    TextSize = 9,
    TextColor3 = Theme.accent,
    Text = "v4.0.0",
}, Version)

local Minimize = new("TextButton", {
    Size = UDim2.fromOffset(28, 28),
    Position = UDim2.new(1, -74, 0, 15),
    BackgroundColor3 = Theme.panel,
    AutoButtonColor = false,
    Text = "",
    ClipsDescendants = true,
}, Header)
corner(Minimize, 8)
new("Frame", {
    Size = UDim2.fromOffset(10, 2),
    Position = UDim2.new(0.5, -5, 0.5, -1),
    BackgroundColor3 = Theme.sub,
    BorderSizePixel = 0,
}, Minimize)

local Close = new("TextButton", {
    Size = UDim2.fromOffset(28, 28),
    Position = UDim2.new(1, -40, 0, 15),
    BackgroundColor3 = Theme.panel,
    AutoButtonColor = false,
    Text = "",
    ClipsDescendants = true,
}, Header)
corner(Close, 8)
local closeA = new("Frame", {
    Size = UDim2.fromOffset(11, 2),
    Position = UDim2.new(0.5, -5.5, 0.5, -1),
    BackgroundColor3 = Theme.sub,
    BorderSizePixel = 0,
    Rotation = 45,
}, Close)
local closeB = new("Frame", {
    Size = UDim2.fromOffset(11, 2),
    Position = UDim2.new(0.5, -5.5, 0.5, -1),
    BackgroundColor3 = Theme.sub,
    BorderSizePixel = 0,
    Rotation = -45,
}, Close)

--============================================================================
-- Sidebar
--============================================================================

local Body = new("Frame", {
    Size = UDim2.new(1, 0, 1, -58),
    Position = UDim2.fromOffset(0, 58),
    BackgroundTransparency = 1,
    ZIndex = 1,
}, Stage)

local Sidebar = new("Frame", {
    Size = UDim2.new(0, 190, 1, 0),
    BackgroundColor3 = Theme.bg2,
    BackgroundTransparency = 0.3,
    BorderSizePixel = 0,
}, Body)
new("Frame", {
    Size = UDim2.new(0, 1, 1, 0),
    Position = UDim2.new(1, -1, 0, 0),
    BackgroundColor3 = Theme.stroke,
    BackgroundTransparency = 0.45,
    BorderSizePixel = 0,
}, Sidebar)

local Profile = new("Frame", {
    Size = UDim2.new(1, -24, 0, 54),
    Position = UDim2.fromOffset(12, 12),
    BackgroundColor3 = Theme.panel,
    BackgroundTransparency = 0.2,
    BorderSizePixel = 0,
}, Sidebar)
corner(Profile, 10)
stroke(Profile, Theme.stroke, 1, 0.3)

local Avatar = new("ImageLabel", {
    Size = UDim2.fromOffset(34, 34),
    Position = UDim2.fromOffset(10, 10),
    BackgroundColor3 = Theme.panel2,
    BorderSizePixel = 0,
    Image = "",
}, Profile)
corner(Avatar, 9)
pcall(function()
    Avatar.Image = Players:GetUserThumbnailAsync(
        LocalPlayer.UserId,
        Enum.ThumbnailType.HeadShot,
        Enum.ThumbnailSize.Size150x150
    )
end)

new("TextLabel", {
    Size = UDim2.new(1, -60, 0, 14),
    Position = UDim2.fromOffset(52, 10),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextColor3 = Theme.text,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Text = LocalPlayer.DisplayName,
}, Profile)
new("Frame", {
    Size = UDim2.fromOffset(5, 5),
    Position = UDim2.fromOffset(52, 31),
    BackgroundColor3 = Theme.good,
    BorderSizePixel = 0,
}, Profile)
corner(Profile:FindFirstChildOfClass("Frame"), 3)
new("TextLabel", {
    Size = UDim2.new(1, -76, 0, 12),
    Position = UDim2.fromOffset(62, 27),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextColor3 = Theme.dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Online",
}, Profile)

local Pages = {}
local Nav = {}
local PageOrder = { "Home", "Scripts", "Settings" }
local currentPage = nil
local currentIndex = 0
local currentGameId = nil
local openPicker

local function tintIcon(parts, color)
    for _, part in ipairs(parts) do
        if part.ClassName == "TextLabel" then
            part.TextColor3 = color
        else
            part.BackgroundColor3 = color
        end
    end
end

local function iconHome(parent)
    local box = new("Frame", {
        Size = UDim2.fromOffset(20, 20),
        Position = UDim2.new(0.5, -10, 0.5, -10),
        BackgroundTransparency = 1,
    }, parent)
    local clip = new("Frame", {
        Size = UDim2.fromOffset(16, 8),
        Position = UDim2.fromOffset(2, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, box)
    local roof = new("Frame", {
        Size = UDim2.fromOffset(12, 12),
        Position = UDim2.fromOffset(2, 2.5),
        BackgroundColor3 = Theme.dim,
        BorderSizePixel = 0,
        Rotation = 45,
    }, clip)
    corner(roof, 1.5)
    local base = new("Frame", {
        Size = UDim2.fromOffset(12, 8),
        Position = UDim2.fromOffset(4, 8),
        BackgroundColor3 = Theme.dim,
        BorderSizePixel = 0,
    }, box)
    corner(base, 2)
    return { roof, base }
end

local function iconScripts(parent)
    local box = new("Frame", {
        Size = UDim2.fromOffset(20, 20),
        Position = UDim2.new(0.5, -10, 0.5, -10),
        BackgroundTransparency = 1,
    }, parent)
    local label = new("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Font = Enum.Font.Code,
        TextSize = 15,
        TextColor3 = Theme.dim,
        Text = "</>",
    }, box)
    return { label }
end

local function iconSettings(parent)
    local box = new("Frame", {
        Size = UDim2.fromOffset(20, 20),
        Position = UDim2.new(0.5, -10, 0.5, -10),
        BackgroundTransparency = 1,
    }, parent)
    local parts = {}
    local knobX = { 5, 10, 7 }
    for i = 1, 3 do
        local y = 3 + (i - 1) * 6
        local line = new("Frame", {
            Size = UDim2.fromOffset(14, 2),
            Position = UDim2.fromOffset(3, y),
            BackgroundColor3 = Theme.dim,
            BorderSizePixel = 0,
        }, box)
        corner(line, 1)
        table.insert(parts, line)
        local knob = new("Frame", {
            Size = UDim2.fromOffset(4, 4),
            Position = UDim2.fromOffset(knobX[i], y - 1),
            BackgroundColor3 = Theme.dim,
            BorderSizePixel = 0,
        }, box)
        corner(knob, 2)
        table.insert(parts, knob)
    end
    return parts
end

local NavIndicator = new("Frame", {
    Size = UDim2.new(1, -20, 0, 44),
    Position = UDim2.fromOffset(10, 80),
    BackgroundColor3 = Theme.deep,
    BackgroundTransparency = 0.76,
    BorderSizePixel = 0,
    ZIndex = 1,
}, Sidebar)
corner(NavIndicator, 9)
gradientStroke(NavIndicator, Theme.accent, Color3.fromRGB(70, 35, 140), 45, 1, 0.55)
new("UIGradient", {
    Color = ColorSequence.new(Color3.fromRGB(120, 65, 235), Color3.fromRGB(58, 30, 110)),
    Rotation = 30,
}, NavIndicator)
local NavBar = new("Frame", {
    Size = UDim2.new(0, 3, 0, 18),
    Position = UDim2.new(0, 8, 0.5, -9),
    BackgroundColor3 = Theme.accent,
    BorderSizePixel = 0,
    ZIndex = 2,
}, NavIndicator)
corner(NavBar, 2)

local Content = new("Frame", {
    Size = UDim2.new(1, -190, 1, 0),
    Position = UDim2.fromOffset(190, 0),
    BackgroundTransparency = 1,
}, Body)

local PageTitle = new("TextLabel", {
    Size = UDim2.fromOffset(320, 22),
    Position = UDim2.fromOffset(20, 14),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack,
    TextSize = 18,
    TextColor3 = Theme.text,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Home",
}, Content)

local PageSubtitle = new("TextLabel", {
    Size = UDim2.fromOffset(340, 14),
    Position = UDim2.fromOffset(20, 36),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextColor3 = Theme.dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Welcome to NovaxyHub",
}, Content)

local gameChip = new("TextButton", {
    Name = "GameChip",
    Size = UDim2.fromOffset(170, 24),
    Position = UDim2.new(1, -190, 0, 12),
    BackgroundColor3 = Theme.panel,
    AutoButtonColor = false,
    Font = Enum.Font.GothamMedium,
    TextSize = 10,
    TextColor3 = Theme.sub,
    Text = "Game: none",
    ZIndex = 4,
}, Content)
corner(gameChip, 7)
stroke(gameChip, Theme.stroke, 1, 0.3)
gameChip.MouseEnter:Connect(function()
    play(gameChip, 0.15, { BackgroundColor3 = Theme.panel2, TextColor3 = Theme.text })
    play(gameChip:FindFirstChildOfClass("UIStroke"), 0.15, { Color = Theme.accent, Transparency = 0.4 })
end)
gameChip.MouseLeave:Connect(function()
    play(gameChip, 0.2, { BackgroundColor3 = Theme.panel, TextColor3 = Theme.sub })
    play(gameChip:FindFirstChildOfClass("UIStroke"), 0.2, { Color = Theme.stroke, Transparency = 0.3 })
end)
gameChip.MouseButton1Down:Connect(function(input) ripple(gameChip, input) end)
gameChip.MouseButton1Click:Connect(function()
    if openPicker then openPicker() end
end)

local PageHost = new("Frame", {
    Size = UDim2.new(1, -40, 1, -74),
    Position = UDim2.fromOffset(20, 58),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
}, Content)

local function makePage(name)
    local page = new("Frame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Visible = false,
    }, PageHost)
    Pages[name] = page
    return page
end

local function switchPage(name)
    if currentPage == name then return end
    local target = Pages[name]
    if not target then return end
    local index = 1
    for i, n in ipairs(PageOrder) do
        if n == name then index = i end
    end
    local dir = 1
    if index < currentIndex then dir = -1 end
    currentIndex = index
    currentPage = name
    for key, page in pairs(Pages) do
        if key ~= name then page.Visible = false end
    end
    target.Visible = true
    target.Position = UDim2.fromOffset(20 * dir, 0)
    play(target, 0.3, { Position = UDim2.fromOffset(0, 0) }, Enum.EasingStyle.Quint)
    local item = Nav[name]
    if item then
        play(NavIndicator, 0.3, { Position = UDim2.fromOffset(10, item.y) }, Enum.EasingStyle.Quint)
    end
    for key, nav in pairs(Nav) do
        local active = key == name
        play(nav.button, 0.18, { BackgroundTransparency = 1 })
        play(nav.label, 0.18, { TextColor3 = active and Theme.text or Theme.sub })
        play(nav.badge, 0.18, {
            BackgroundColor3 = active and Theme.deep or Theme.panel2,
            BackgroundTransparency = active and 0 or 0.4,
        })
        tintIcon(nav.icon, active and Theme.text or Theme.dim)
        play(nav.iconStroke, 0.18, {
            Color = active and Theme.accent or Theme.stroke,
            Transparency = active and 0.4 or 1,
        })
    end
    PageTitle.Text = name
    PageSubtitle.Text = ({
        Home = "Welcome to NovaxyHub",
        Scripts = (currentGameId == "universal" and "Universal feature set") or "Slap Battles scripts",
        Settings = "Interface and session controls",
    })[name] or ""
end

for index, name in ipairs(PageOrder) do
    local y = 80 + (index - 1) * 48
    local button = new("TextButton", {
        Size = UDim2.new(1, -20, 0, 44),
        Position = UDim2.fromOffset(10, y),
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 2,
    }, Sidebar)
    corner(button, 9)

    local badge = new("Frame", {
        Size = UDim2.fromOffset(28, 28),
        Position = UDim2.fromOffset(12, 8),
        BackgroundColor3 = Theme.panel2,
        BackgroundTransparency = 0.4,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, button)
    corner(badge, 8)
    local badgeStroke = stroke(badge, Theme.stroke, 1, 1)

    local icon
    if name == "Home" then
        icon = iconHome(badge)
    elseif name == "Scripts" then
        icon = iconScripts(badge)
    else
        icon = iconSettings(badge)
    end

    local label = new("TextLabel", {
        Size = UDim2.new(1, -50, 1, 0),
        Position = UDim2.fromOffset(48, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = Theme.sub,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = name,
        ZIndex = 2,
    }, button)

    button.MouseEnter:Connect(function()
        if currentPage ~= name then
            play(button, 0.16, { BackgroundColor3 = Theme.panel, BackgroundTransparency = 0.55 })
            play(label, 0.16, { TextColor3 = Theme.text })
            tintIcon(icon, Theme.text)
            play(badge, 0.16, { BackgroundColor3 = Theme.deep, BackgroundTransparency = 0.55 })
            play(badgeStroke, 0.16, { Color = Theme.accent, Transparency = 0.5 })
        end
    end)
    button.MouseLeave:Connect(function()
        if currentPage ~= name then
            play(button, 0.2, { BackgroundTransparency = 1 })
            play(label, 0.2, { TextColor3 = Theme.sub })
            tintIcon(icon, Theme.dim)
            play(badge, 0.2, { BackgroundColor3 = Theme.panel2, BackgroundTransparency = 0.4 })
            play(badgeStroke, 0.2, { Color = Theme.stroke, Transparency = 1 })
        end
    end)
    button.MouseButton1Down:Connect(function(input) ripple(button, input) end)
    button.MouseButton1Click:Connect(function() switchPage(name) end)

    Nav[name] = { button = button, label = label, badge = badge, icon = icon, iconStroke = badgeStroke, y = y }
end

local StatusLine = new("TextLabel", {
    Size = UDim2.new(1, -46, 0, 14),
    Position = UDim2.new(0, 12, 1, -26),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextColor3 = Theme.dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Text = "No game selected",
}, Sidebar)
new("Frame", {
    Size = UDim2.fromOffset(5, 5),
    Position = UDim2.new(1, -22, 1, -22),
    BackgroundColor3 = Theme.good,
    BorderSizePixel = 0,
}, Sidebar)
corner(Sidebar:GetChildren()[#Sidebar:GetChildren()], 3)

--============================================================================
-- Components
--============================================================================

local Handlers = {}

local function textRow(parent, y, height)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, height),
        Position = UDim2.fromOffset(0, y),
        BackgroundTransparency = 1,
    }, parent)
    local hover = new("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Theme.panel2,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 0,
    }, row)
    row.MouseEnter:Connect(function()
        play(hover, 0.18, { BackgroundTransparency = 0.55 })
    end)
    row.MouseLeave:Connect(function()
        play(hover, 0.22, { BackgroundTransparency = 1 })
    end)
    new("Frame", {
        Size = UDim2.new(1, -28, 0, 1),
        Position = UDim2.new(0, 14, 1, -1),
        BackgroundColor3 = Theme.stroke,
        BackgroundTransparency = 0.5,
        BorderSizePixel = 0,
    }, row)
    return row
end

local function addToggle(card, y, label, desc, key, onChange)
    local row = textRow(card, y, 46)
    new("TextLabel", {
        Size = UDim2.new(1, -90, 0, 16),
        Position = UDim2.fromOffset(14, 7),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = Theme.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = label,
        ZIndex = 2,
    }, row)
    new("TextLabel", {
        Size = UDim2.new(1, -90, 0, 14),
        Position = UDim2.fromOffset(14, 24),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextColor3 = Theme.sub,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = desc or "",
        ZIndex = 2,
    }, row)

    local track = new("Frame", {
        Size = UDim2.fromOffset(40, 22),
        Position = UDim2.new(1, -54, 0.5, -11),
        BackgroundColor3 = State[key] and Theme.accent or Theme.track,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, row)
    corner(track, 11)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(16, 16),
        Position = State[key] and UDim2.new(0, 21, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
        BackgroundColor3 = Theme.text,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, track)
    corner(knob, 8)
    local hit = new("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 5,
    }, track)

    hit.MouseButton1Click:Connect(function()
        State[key] = not State[key]
        local on = State[key]
        play(track, 0.22, { BackgroundColor3 = on and Theme.accent or Theme.track })
        play(knob, 0.3, {
            Position = on and UDim2.new(0, 21, 0.5, -8) or UDim2.new(0, 3, 0.5, -8),
        }, Enum.EasingStyle.Back)
        local ring = new("Frame", {
            Size = UDim2.fromOffset(16, 16),
            Position = knob.Position,
            BackgroundTransparency = 1,
            ZIndex = 3,
        }, track)
        corner(ring, 8)
        local ringStroke = stroke(ring, Theme.accent, 2, 0)
        play(ring, 0.45, { Size = UDim2.fromOffset(46, 46) })
        play(ringStroke, 0.45, { Transparency = 1 })
        task.delay(0.45, function() ring:Destroy() end)
        if onChange then pcall(onChange, on) end
    end)
    return row
end

local function addSlider(card, y, label, key, min, max, onChange)
    local row = textRow(card, y, 56)
    new("TextLabel", {
        Size = UDim2.new(1, -140, 0, 16),
        Position = UDim2.fromOffset(14, 8),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = Theme.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = label,
        ZIndex = 2,
    }, row)
    local valueLabel = new("TextLabel", {
        Size = UDim2.fromOffset(60, 16),
        Position = UDim2.new(1, -14, 0, 8),
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Theme.accent,
        TextXAlignment = Enum.TextXAlignment.Right,
        Text = tostring(State[key]),
        ZIndex = 2,
    }, row)
    local track = new("Frame", {
        Size = UDim2.new(1, -28, 0, 6),
        Position = UDim2.fromOffset(14, 34),
        BackgroundColor3 = Theme.track,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, row)
    corner(track, 3)
    local fill = new("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Theme.accent,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, track)
    corner(fill, 3)
    new("UIGradient", {
        Color = ColorSequence.new(Theme.accent, Theme.deep),
    }, fill)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(14, 14),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = Theme.text,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, track)
    corner(knob, 7)
    local knobScale = new("UIScale", { Scale = 1 }, knob)
    local knobStroke = stroke(knob, Theme.accent, 2, 0.2)

    local function apply(value, fire)
        value = math.clamp(value, min, max)
        State[key] = math.floor(value + 0.5)
        local alpha = (State[key] - min) / (max - min)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, 0.5, 0)
        valueLabel.Text = tostring(State[key])
        if fire and onChange then pcall(onChange, State[key]) end
    end
    apply(State[key], false)

    local dragging = false
    local function update(input)
        if not track.Parent then return end
        local alpha = math.clamp(
            (input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1),
            0, 1
        )
        apply(min + alpha * (max - min), true)
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.MouseButton1
            and input.UserInputType ~= Enum.UserInputType.Touch then
            return
        end
        dragging = true
        play(knobScale, 0.18, { Scale = 1.45 }, Enum.EasingStyle.Back)
        play(knobStroke, 0.18, { Transparency = 0 })
        update(input)
    end)
    addConn(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            update(input)
        end
    end))
    addConn(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
            play(knobScale, 0.24, { Scale = 1 }, Enum.EasingStyle.Back)
            play(knobStroke, 0.24, { Transparency = 0.2 })
        end
    end))
    return row
end

local function addButton(card, y, label, color, onClick)
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, 52),
        Position = UDim2.fromOffset(0, y),
        BackgroundTransparency = 1,
    }, card)
    local button = new("TextButton", {
        Size = UDim2.new(1, -28, 0, 34),
        Position = UDim2.fromOffset(14, 9),
        BackgroundColor3 = color or Theme.deep,
        AutoButtonColor = false,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Theme.text,
        Text = label,
        ClipsDescendants = true,
        ZIndex = 2,
    }, row)
    corner(button, 8)
    button.MouseEnter:Connect(function()
        play(button, 0.15, { BackgroundColor3 = Theme.accent })
    end)
    button.MouseLeave:Connect(function()
        play(button, 0.2, { BackgroundColor3 = color or Theme.deep })
    end)
    button.MouseButton1Down:Connect(function(input) ripple(button, input) end)
    button.MouseButton1Click:Connect(function()
        if onClick then pcall(onClick) end
    end)
    return button
end

local function makeSwitchCard(card, x, y, title, desc, key)
    local tile = new("Frame", {
        Size = UDim2.fromOffset(166, 74),
        Position = UDim2.fromOffset(x, y),
        BackgroundColor3 = Theme.panel,
        BorderSizePixel = 0,
    }, card)
    corner(tile, 10)
    local tileStroke = stroke(tile, Theme.stroke, 1)
    new("TextLabel", {
        Size = UDim2.new(1, -60, 0, 16),
        Position = UDim2.fromOffset(12, 10),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Theme.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = title,
    }, tile)
    new("TextLabel", {
        Size = UDim2.new(1, -24, 0, 14),
        Position = UDim2.fromOffset(12, 28),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextColor3 = Theme.dim,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = desc,
    }, tile)

    local track = new("Frame", {
        Size = UDim2.fromOffset(38, 20),
        Position = UDim2.new(1, -50, 0, 10),
        BackgroundColor3 = State[key] and Theme.accent or Theme.track,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, tile)
    corner(track, 10)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(14, 14),
        Position = State[key] and UDim2.new(0, 21, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
        BackgroundColor3 = Theme.text,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, track)
    corner(knob, 7)
    local hit = new("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 4,
    }, track)
    hit.MouseButton1Click:Connect(function()
        State[key] = not State[key]
        local on = State[key]
        play(track, 0.22, { BackgroundColor3 = on and Theme.accent or Theme.track })
        play(knob, 0.3, {
            Position = on and UDim2.new(0, 21, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
        }, Enum.EasingStyle.Back)
        if Handlers[key] then pcall(Handlers[key], on) end
    end)

    tile.MouseEnter:Connect(function()
        play(tileStroke, 0.18, { Color = Theme.accent, Transparency = 0.4 })
    end)
    tile.MouseLeave:Connect(function()
        play(tileStroke, 0.22, { Color = Theme.stroke, Transparency = 0 })
    end)
    return tile
end

--============================================================================
-- Home page
--============================================================================

local Home = makePage("Home")

local Banner = new("Frame", {
    Size = UDim2.fromOffset(550, 142),
    BackgroundColor3 = Theme.deep,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, Home)
corner(Banner, 14)
stroke(Banner, Theme.accent, 1, 0.75)
local BannerGradient = new("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 62, 235)),
        ColorSequenceKeypoint.new(0.6, Color3.fromRGB(46, 20, 88)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 11, 30)),
    }),
    Rotation = 20,
}, Banner)
local BannerOrb = new("Frame", {
    Size = UDim2.fromOffset(220, 220),
    Position = UDim2.fromOffset(400, -70),
    BackgroundColor3 = Theme.accent,
    BackgroundTransparency = 0.78,
    BorderSizePixel = 0,
}, Banner)
corner(BannerOrb, 110)

new("TextLabel", {
    Size = UDim2.new(1, -40, 0, 40),
    Position = UDim2.fromOffset(22, 16),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack,
    TextSize = 30,
    TextColor3 = Theme.text,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "NovaxyHub",
}, Banner)
new("UIGradient", {
    Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Color3.fromRGB(203, 166, 255)),
    Rotation = 0,
}, Banner:GetChildren()[#Banner:GetChildren()])
new("TextLabel", {
    Size = UDim2.new(1, -200, 0, 16),
    Position = UDim2.fromOffset(22, 56),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextColor3 = Color3.fromRGB(228, 216, 246),
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Your all-in-one script hub for Roblox.",
}, Banner)

local function heroChip(x, label, color)
    local chip = new("Frame", {
        Size = UDim2.fromOffset(84, 30),
        Position = UDim2.fromOffset(x, 88),
        BackgroundColor3 = Color3.fromRGB(10, 8, 16),
        BackgroundTransparency = 0.5,
        BorderSizePixel = 0,
    }, Banner)
    corner(chip, 7)
    stroke(chip, color, 1, 0.6)
    new("TextLabel", {
        Size = UDim2.new(1, -12, 0, 11),
        Position = UDim2.fromOffset(8, 3),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 8,
        TextColor3 = Color3.fromRGB(200, 190, 216),
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = label,
    }, chip)
    local value = new("TextLabel", {
        Size = UDim2.new(1, -12, 0, 14),
        Position = UDim2.fromOffset(8, 13),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = color,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "--",
    }, chip)
    return value
end

local statPlayers = heroChip(22, "PLAYERS", Theme.text)
local statFps = heroChip(114, "FPS", Theme.cyan)
local statPing = heroChip(206, "PING", Theme.accent)

local OpenScripts = new("TextButton", {
    Size = UDim2.fromOffset(136, 32),
    Position = UDim2.new(1, -158, 0, 96),
    BackgroundColor3 = Theme.text,
    AutoButtonColor = false,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextColor3 = Theme.deep,
    Text = "Open Scripts",
    ClipsDescendants = true,
}, Banner)
corner(OpenScripts, 8)
OpenScripts.MouseEnter:Connect(function()
    play(OpenScripts, 0.15, { BackgroundColor3 = Color3.fromRGB(235, 228, 250) })
end)
OpenScripts.MouseLeave:Connect(function()
    play(OpenScripts, 0.2, { BackgroundColor3 = Theme.text })
end)
OpenScripts.MouseButton1Down:Connect(function(input) ripple(OpenScripts, input) end)
OpenScripts.MouseButton1Click:Connect(function() switchPage("Scripts") end)

new("TextLabel", {
    Size = UDim2.fromOffset(300, 16),
    Position = UDim2.fromOffset(0, 158),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextColor3 = Theme.text,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Featured Scripts",
}, Home)

local ViewAll = new("TextButton", {
    Size = UDim2.fromOffset(70, 16),
    Position = UDim2.fromOffset(480, 158),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    TextSize = 10,
    TextColor3 = Theme.accent,
    TextXAlignment = Enum.TextXAlignment.Right,
    Text = "View All",
}, Home)
ViewAll.MouseButton1Click:Connect(function() switchPage("Scripts") end)

local function featured(x, title, tagA, tagB, color, mark)
    local baseY = 182
    local card = new("Frame", {
        Size = UDim2.fromOffset(175, 160),
        Position = UDim2.fromOffset(x, baseY),
        BackgroundColor3 = Theme.panel,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, Home)
    corner(card, 11)
    local cardStroke = stroke(card, Theme.stroke, 1)

    card.MouseEnter:Connect(function()
        play(card, 0.2, { Position = UDim2.fromOffset(x, baseY - 4) })
        play(cardStroke, 0.2, { Color = color, Transparency = 0.35 })
    end)
    card.MouseLeave:Connect(function()
        play(card, 0.24, { Position = UDim2.fromOffset(x, baseY) })
        play(cardStroke, 0.24, { Color = Theme.stroke, Transparency = 0 })
    end)

    local head = new("Frame", {
        Size = UDim2.new(1, -16, 0, 66),
        Position = UDim2.fromOffset(8, 8),
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, card)
    corner(head, 8)
    new("UIGradient", {
        Color = ColorSequence.new(color, Color3.fromRGB(28, 16, 44)),
        Rotation = 30,
    }, head)
    new("TextLabel", {
        Size = UDim2.new(1, -16, 1, 0),
        Position = UDim2.fromOffset(12, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 20,
        TextColor3 = Theme.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = mark,
    }, head)

    new("TextLabel", {
        Size = UDim2.new(1, -16, 0, 16),
        Position = UDim2.fromOffset(10, 80),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        TextColor3 = Theme.text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = title,
    }, card)

    local function pill(px, text, pillColor)
        local p = new("Frame", {
            Size = UDim2.fromOffset(48, 13),
            Position = UDim2.fromOffset(px, 100),
            BackgroundColor3 = pillColor,
            BackgroundTransparency = 0.84,
            BorderSizePixel = 0,
        }, card)
        corner(p, 4)
        new("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium,
            TextSize = 9,
            TextColor3 = pillColor,
            Text = text,
        }, p)
    end
    pill(10, tagA, color)
    pill(62, tagB, Theme.good)

    local run = new("TextButton", {
        Size = UDim2.new(1, -20, 0, 30),
        Position = UDim2.fromOffset(10, 120),
        BackgroundColor3 = Theme.deep,
        AutoButtonColor = false,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = Theme.text,
        Text = "Run",
        ClipsDescendants = true,
    }, card)
    corner(run, 7)
    run.MouseEnter:Connect(function() play(run, 0.15, { BackgroundColor3 = color }) end)
    run.MouseLeave:Connect(function() play(run, 0.2, { BackgroundColor3 = Theme.deep }) end)
    run.MouseButton1Down:Connect(function(input) ripple(run, input) end)
    run.MouseButton1Click:Connect(function() switchPage("Scripts") end)
end

featured(0, "Slap Aura", "COMBAT", "NEW", Color3.fromRGB(150, 66, 235), "SA")
featured(187, "Fly & Speed", "MOVE", "TOP", Color3.fromRGB(58, 96, 225), "FS")
featured(374, "Teleports", "MAP", "TOP", Color3.fromRGB(214, 72, 164), "TP")

--============================================================================
-- Scripts page
--============================================================================

local Scripts = makePage("Scripts")
local ScriptScroll = new("ScrollingFrame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.accent,
    ScrollBarImageTransparency = 0.4,
    ClipsDescendants = true,
}, Scripts)
local ScriptInner = new("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    BackgroundTransparency = 1,
}, ScriptScroll)

local scriptY = 0

local function group(title)
    local label = new("TextLabel", {
        Name = title .. "Label",
        Size = UDim2.new(1, 0, 0, 18),
        Position = UDim2.fromOffset(0, scriptY),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = Theme.dim,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = string.upper(title),
    }, ScriptInner)
    local card = new("Frame", {
        Name = title .. "Card",
        Size = UDim2.new(1, 0, 0, 0),
        Position = UDim2.fromOffset(0, scriptY + 22),
        BackgroundColor3 = Theme.panel,
        BorderSizePixel = 0,
    }, ScriptInner)
    corner(card, 12)
    stroke(card, Theme.stroke, 1)
    return card, label
end

local function finishGroup(card)
    card.Size = UDim2.new(1, 0, 0, card:GetAttribute("height") or 0)
    scriptY = card.Position.Y.Offset + card.Size.Y.Offset + 12
end

local function groupAt(title, y, nameKey)
    local key = nameKey or title
    local label = new("TextLabel", {
        Name = key .. "Label",
        Size = UDim2.new(1, 0, 0, 18),
        Position = UDim2.fromOffset(0, y),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = Theme.dim,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = string.upper(title),
    }, ScriptInner)
    local card = new("Frame", {
        Name = key .. "Card",
        Size = UDim2.new(1, 0, 0, 0),
        Position = UDim2.fromOffset(0, y + 22),
        BackgroundColor3 = Theme.panel,
        BorderSizePixel = 0,
    }, ScriptInner)
    corner(card, 12)
    stroke(card, Theme.stroke, 1)
    return card, label
end

local movementCard, movementLabel = group("Movement")
local movementY = 0
addSlider(movementCard, movementY, "Walk Speed", "walkSpeed", 16, 250, function(v)
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = v end
end)
movementY += 56
addSlider(movementCard, movementY, "Jump Power", "jumpPower", 50, 300, function(v)
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.UseJumpPower = true; hum.JumpPower = v end
end)
movementY += 56
addToggle(movementCard, movementY, "Infinite Jump", "Jumps mid-air without landing.", "infiniteJump")
movementY += 46
addToggle(movementCard, movementY, "Fly", "WASD to move, Space up, Ctrl down.", "fly", function(on)
    if Handlers.fly then Handlers.fly(on) end
end)
movementY += 46
addSlider(movementCard, movementY, "Fly Speed", "flySpeed", 20, 200)
movementY += 56
movementCard:SetAttribute("height", movementY)
finishGroup(movementCard)

local combatCard, combatLabel = group("Combat")
local combatY = 0
addToggle(combatCard, combatY, "Slap Aura", "Pings the slap remote at players in range.", "slapAura")
combatY += 46
addSlider(combatCard, combatY, "Aura Range", "auraRange", 5, 60)
combatY += 56
combatCard:SetAttribute("height", combatY)
finishGroup(combatCard)

local visualCard, visualLabel = group("Visuals")
local visualY = 0
addToggle(visualCard, visualY, "Player ESP", "Highlights players through walls.", "esp", function(on)
    if Handlers.esp then Handlers.esp(on) end
end)
visualY += 46
visualCard:SetAttribute("height", visualY)
finishGroup(visualCard)

local utilityCard, utilityLabel = group("Utility")
local utilityY = 0
addToggle(utilityCard, utilityY, "Noclip", "Passes through walls.", "noclip", function(on)
    if Handlers.noclip then Handlers.noclip(on) end
end)
utilityY += 46
addToggle(utilityCard, utilityY, "Anti-Void", "Teleports you back when you fall.", "antiVoid")
utilityY += 46

local teleports = {
    { label = "Slapple Island", keyword = "slapple" },
    { label = "Cannon Island", keyword = "cannon" },
    { label = "The Plate", keyword = "plate" },
    { label = "Brazil", keyword = "brazil" },
}

local tpTitle = new("TextLabel", {
    Size = UDim2.new(1, -28, 0, 14),
    Position = UDim2.fromOffset(14, utilityY + 6),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextColor3 = Theme.dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "TELEPORTS",
}, utilityCard)
local teleportItems = { tpTitle }
utilityY += 26

for index, spot in ipairs(teleports) do
    local col = (index - 1) % 2
    local row = math.floor((index - 1) / 2)
    local button = new("TextButton", {
        Size = UDim2.fromOffset(248, 32),
        Position = UDim2.fromOffset(14 + col * 260, utilityY + row * 40),
        BackgroundColor3 = Theme.panel2,
        AutoButtonColor = false,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = Theme.text,
        Text = spot.label,
        ClipsDescendants = true,
    }, utilityCard)
    corner(button, 8)
    table.insert(teleportItems, button)
    button.MouseEnter:Connect(function()
        play(button, 0.15, { BackgroundColor3 = Theme.deep })
    end)
    button.MouseLeave:Connect(function()
        play(button, 0.2, { BackgroundColor3 = Theme.panel2 })
    end)
    button.MouseButton1Down:Connect(function(input) ripple(button, input) end)
    button.MouseButton1Click:Connect(function()
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        for _, inst in ipairs(Workspace:GetDescendants()) do
            if inst:IsA("BasePart") and string.find(string.lower(inst.Name), spot.keyword, 1, true) then
                hrp.CFrame = inst.CFrame + Vector3.new(0, 8, 0)
                return
            end
        end
    end)
end
utilityY += math.ceil(#teleports / 2) * 40 + 2

local rejoinButton = addButton(utilityCard, utilityY, "Rejoin Server", Theme.panel2, function()
    TeleportService:Teleport(game.PlaceId, LocalPlayer)
end)
utilityY += 52
local rejoinRow = rejoinButton.Parent
local utilityFullHeight = utilityY
utilityCard:SetAttribute("height", utilityY)
finishGroup(utilityCard)

ScriptInner.Size = UDim2.new(1, 0, 0, scriptY)
ScriptScroll.CanvasSize = UDim2.new(0, 0, 0, scriptY)

local origVisualLabelY = visualLabel.Position.Y.Offset
local origVisualCardY = visualCard.Position.Y.Offset
local origUtilityLabelY = utilityLabel.Position.Y.Offset
local origUtilityCardY = utilityCard.Position.Y.Offset
local combatShift = origVisualLabelY - combatLabel.Position.Y.Offset
local slapCanvas = scriptY

local EmptyState = new("Frame", {
    Name = "EmptyState",
    Size = UDim2.new(1, 0, 0, 170),
    Position = UDim2.fromOffset(0, 18),
    BackgroundColor3 = Theme.panel,
    BorderSizePixel = 0,
    Visible = false,
}, ScriptInner)
corner(EmptyState, 12)
stroke(EmptyState, Theme.stroke, 1)
new("TextLabel", {
    Size = UDim2.new(1, -40, 0, 24),
    Position = UDim2.fromOffset(20, 46),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextColor3 = Theme.text,
    TextXAlignment = Enum.TextXAlignment.Center,
    Text = "No scripts yet",
}, EmptyState)
new("TextLabel", {
    Size = UDim2.new(1, -60, 0, 40),
    Position = UDim2.fromOffset(30, 78),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextColor3 = Theme.sub,
    TextXAlignment = Enum.TextXAlignment.Center,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true,
    Text = "The Slap Battles set is empty. Tell mariel which scripts to add.",
}, EmptyState)

-- Slap Battles feature set

local slapMovementCard, slapMovementLabel = groupAt("Movement", 0, "SlapMovement")
local slapMoveY = 0
addSlider(slapMovementCard, slapMoveY, "Walk Speed", "walkSpeed", 16, 250, function(v)
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.WalkSpeed = v end
end)
slapMoveY += 56
addSlider(slapMovementCard, slapMoveY, "Jump Power", "jumpPower", 50, 300, function(v)
    local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if hum then hum.UseJumpPower = true; hum.JumpPower = v end
end)
slapMoveY += 56
addToggle(slapMovementCard, slapMoveY, "Fly", "WASD to move, Space up, Ctrl down.", "fly", function(on)
    if Handlers.fly then Handlers.fly(on) end
end)
slapMoveY += 46
addSlider(slapMovementCard, slapMoveY, "Fly Speed", "flySpeed", 20, 200)
slapMoveY += 56
slapMovementCard:SetAttribute("height", slapMoveY)
slapMovementCard.Size = UDim2.new(1, 0, 0, slapMoveY)

local slapCombatTop = 22 + slapMoveY + 12
local slapCombatCard, slapCombatLabel = groupAt("Combat", slapCombatTop, "SlapCombat")
local slapCombatY = 0
addToggle(slapCombatCard, slapCombatY, "Auto Slap", "Walks to players and slaps them while AFK.", "autoSlap", function(on)
    if not on then
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hum and hrp then
            hum:MoveTo(hrp.Position)
        end
    end
end)
slapCombatY += 46
addToggle(slapCombatCard, slapCombatY, "Hitbox", "Expands your hitbox and lets slaps land from range.", "hitbox", function(on)
    if Handlers.hitbox then Handlers.hitbox(on) end
end)
slapCombatY += 46
addSlider(slapCombatCard, slapCombatY, "Hit Range", "hitRange", 5, 100)
slapCombatY += 56
slapCombatCard:SetAttribute("height", slapCombatY)
slapCombatCard.Size = UDim2.new(1, 0, 0, slapCombatY)
local slapCanvasHeight = slapCombatTop + 22 + slapCombatY + 12

local badgeTop = slapCanvasHeight
local slapBadgeCard, slapBadgeLabel = groupAt("Badges", badgeTop, "SlapBadges")
BadgeSolver.runButton = addButton(slapBadgeCard, 0, "Run Badge Solver", Theme.deep, function()
    if BadgeSolver.run then BadgeSolver.run() end
end)
BadgeSolver.stopButton = addButton(slapBadgeCard, 52, "Stop Solver", Theme.panel2, function()
    if BadgeSolver.stop then BadgeSolver.stop() end
end)
local badgeStatusLabel = new("TextLabel", {
    Name = "BadgeStatus",
    Size = UDim2.new(1, -28, 0, 40),
    Position = UDim2.fromOffset(14, 106),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextColor3 = Theme.sub,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true,
    Text = "Idle. Run the solver to attempt every badge.",
}, slapBadgeCard)
BadgeSolver.statusLabel = badgeStatusLabel
slapBadgeCard.Size = UDim2.new(1, 0, 0, 156)
slapBadgeCard:SetAttribute("height", 156)
slapCanvasHeight = badgeTop + 22 + 156 + 12

movementLabel.Visible = false
movementCard.Visible = false
combatLabel.Visible = false
combatCard.Visible = false
visualLabel.Visible = false
visualCard.Visible = false
utilityLabel.Visible = false
utilityCard.Visible = false
slapMovementLabel.Visible = false
slapMovementCard.Visible = false
slapCombatLabel.Visible = false
slapCombatCard.Visible = false
slapBadgeLabel.Visible = false
slapBadgeCard.Visible = false
EmptyState.Visible = false
ScriptInner.Size = UDim2.new(1, 0, 0, 200)
ScriptScroll.CanvasSize = UDim2.new(0, 0, 0, 200)

--============================================================================
-- Settings page
--============================================================================

local Settings = makePage("Settings")
local SettingsScroll = new("ScrollingFrame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.accent,
    ScrollBarImageTransparency = 0.4,
}, Settings)
local SettingsInner = new("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    BackgroundTransparency = 1,
}, SettingsScroll)

local settingsY = 0
local function settingsGroup(title)
    new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18),
        Position = UDim2.fromOffset(0, settingsY),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = Theme.dim,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = string.upper(title),
    }, SettingsInner)
    local card = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        Position = UDim2.fromOffset(0, settingsY + 22),
        BackgroundColor3 = Theme.panel,
        BorderSizePixel = 0,
    }, SettingsInner)
    corner(card, 12)
    stroke(card, Theme.stroke, 1)
    return card
end

local function settingsDone(card)
    card.Size = UDim2.new(1, 0, 0, card:GetAttribute("height") or 0)
    settingsY = card.Position.Y.Offset + card.Size.Y.Offset + 12
end

local interfaceCard = settingsGroup("Interface")
local interfaceY = 0

local keybindButton = addButton(interfaceCard, interfaceY, "Toggle Keybind  ·  RightShift", Theme.deep, function()
    capturing = true
    keybindButton.Text = "Press any key..."
end)
interfaceY += 52

addSlider(interfaceCard, interfaceY, "Interface Scale", "uiScalePercent", 85, 120, function(v)
    local scale = v / 100
    State.uiScale = scale
    if Window.Visible then
        play(WinScale, 0.15, { Scale = scale })
    end
end)
interfaceY += 56
interfaceCard:SetAttribute("height", interfaceY)
settingsDone(interfaceCard)

local sessionCard = settingsGroup("Session")
local sessionY = 0
addButton(sessionCard, sessionY, "Rejoin Server", Theme.panel2, function()
    TeleportService:Teleport(game.PlaceId, LocalPlayer)
end)
sessionY += 52
addButton(sessionCard, sessionY, "Unload Hub", Color3.fromRGB(118, 44, 62), function()
    if env.NovaxyHub and env.NovaxyHub.Unload then
        env.NovaxyHub.Unload()
    end
end)
sessionY += 52
sessionCard:SetAttribute("height", sessionY)
settingsDone(sessionCard)

local aboutCard = settingsGroup("About")
local aboutY = 0
local aboutRow = new("Frame", {
    Size = UDim2.new(1, 0, 0, 58),
    Position = UDim2.fromOffset(0, aboutY),
    BackgroundTransparency = 1,
}, aboutCard)
new("TextLabel", {
    Size = UDim2.new(1, -28, 0, 16),
    Position = UDim2.fromOffset(14, 9),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextColor3 = Theme.text,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "NovaxyHub v4.0.0",
}, aboutRow)
new("TextLabel", {
    Size = UDim2.new(1, -28, 0, 14),
    Position = UDim2.fromOffset(14, 28),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextColor3 = Theme.sub,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Custom interface, TweenService motion, no libraries.",
}, aboutRow)
aboutY += 58
aboutCard:SetAttribute("height", aboutY)
settingsDone(aboutCard)

SettingsInner.Size = UDim2.new(1, 0, 0, settingsY)
SettingsScroll.CanvasSize = UDim2.new(0, 0, 0, settingsY)

--============================================================================
-- Game picker
--============================================================================

local GAMES = {
    { id = "slap", name = "Slap Battles", sub = "6 features", mark = "SB", color = Color3.fromRGB(150, 66, 235), available = true, artId = 2380077519 },
    { id = "universal", name = "Universal", sub = "8 features", mark = "U", color = Color3.fromRGB(58, 96, 225), available = true },
}

local Picker = new("Frame", {
    Name = "GamePicker",
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(0, 0, 0),
    BackgroundTransparency = 0.08,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 60,
}, Stage)

new("TextButton", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = "",
    ZIndex = 61,
}, Picker)

local PickerPanel = new("Frame", {
    Name = "GamePickerPanel",
    Size = UDim2.fromOffset(744, 476),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Color3.fromRGB(13, 11, 19),
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 62,
}, Picker)
corner(PickerPanel, 18)
gradientStroke(PickerPanel, Color3.fromRGB(140, 90, 240), Color3.fromRGB(50, 36, 80), 45, 1, 0.1)
local PickerScale = new("UIScale", { Scale = 1 }, PickerPanel)

local HeaderBar = new("Frame", {
    Size = UDim2.new(1, 0, 0, 92),
    BackgroundTransparency = 1,
    ZIndex = 63,
}, PickerPanel)
new("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = Color3.fromRGB(46, 38, 66),
    BorderSizePixel = 0,
    ZIndex = 63,
}, HeaderBar)

local pad = new("Frame", {
    Size = UDim2.fromOffset(40, 26),
    Position = UDim2.fromOffset(24, 32),
    BackgroundTransparency = 1,
    ZIndex = 64,
}, HeaderBar)
local padBody = new("Frame", {
    Size = UDim2.fromOffset(40, 26),
    BackgroundColor3 = Color3.fromRGB(24, 18, 38),
    BorderSizePixel = 0,
    ZIndex = 64,
}, pad)
corner(padBody, 7)
stroke(padBody, Theme.accent, 2, 0)
new("Frame", { Size = UDim2.fromOffset(10, 2), Position = UDim2.fromOffset(9, 12), BackgroundColor3 = Theme.accent, BorderSizePixel = 0, ZIndex = 65 }, padBody)
new("Frame", { Size = UDim2.fromOffset(2, 10), Position = UDim2.fromOffset(13, 8), BackgroundColor3 = Theme.accent, BorderSizePixel = 0, ZIndex = 65 }, padBody)
local dotA = new("Frame", { Size = UDim2.fromOffset(3, 3), Position = UDim2.fromOffset(27, 10), BackgroundColor3 = Theme.accent, BorderSizePixel = 0, ZIndex = 65 }, padBody)
corner(dotA, 2)
local dotB = new("Frame", { Size = UDim2.fromOffset(3, 3), Position = UDim2.fromOffset(23, 15), BackgroundColor3 = Theme.accent, BorderSizePixel = 0, ZIndex = 65 }, padBody)
corner(dotB, 2)

local PickerTitle = new("TextLabel", {
    Size = UDim2.fromOffset(320, 30),
    Position = UDim2.fromOffset(80, 16),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBlack,
    TextSize = 26,
    TextColor3 = Color3.fromRGB(255, 255, 255),
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Select Game",
    ZIndex = 64,
}, HeaderBar)
new("UIGradient", {
    Color = ColorSequence.new(Color3.fromRGB(255, 255, 255), Theme.accent),
    Rotation = 0,
}, PickerTitle)
new("TextLabel", {
    Size = UDim2.fromOffset(420, 16),
    Position = UDim2.fromOffset(80, 52),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextColor3 = Theme.sub,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Choose a game to load scripts for.",
    ZIndex = 64,
}, HeaderBar)

local SearchWrap = new("Frame", {
    Name = "GameSearch",
    Size = UDim2.fromOffset(240, 36),
    Position = UDim2.new(1, -330, 0, 28),
    BackgroundColor3 = Color3.fromRGB(23, 20, 32),
    BorderSizePixel = 0,
    ZIndex = 64,
}, HeaderBar)
corner(SearchWrap, 10)
local searchStroke = stroke(SearchWrap, Color3.fromRGB(52, 46, 70), 1, 0.2)
local SearchIcon = new("Frame", {
    Size = UDim2.fromOffset(10, 10),
    Position = UDim2.fromOffset(12, 12),
    BackgroundTransparency = 1,
    ZIndex = 65,
}, SearchWrap)
corner(SearchIcon, 5)
stroke(SearchIcon, Theme.dim, 1.5, 0)
new("Frame", { Size = UDim2.fromOffset(5, 1.5), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = Theme.dim, BorderSizePixel = 0, Rotation = 45, ZIndex = 65 }, SearchIcon)

local SearchBox = new("TextBox", {
    Size = UDim2.new(1, -40, 1, 0),
    Position = UDim2.fromOffset(30, 0),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextColor3 = Theme.text,
    PlaceholderText = "Search games...",
    PlaceholderColor3 = Theme.dim,
    Text = "",
    ClearTextOnFocus = false,
    TextXAlignment = Enum.TextXAlignment.Left,
    ZIndex = 65,
}, SearchWrap)

local ClosePick = new("TextButton", {
    Name = "GamePickerClose",
    Size = UDim2.fromOffset(32, 32),
    Position = UDim2.new(1, -48, 0, 30),
    BackgroundColor3 = Color3.fromRGB(30, 25, 42),
    AutoButtonColor = false,
    Text = "",
    Visible = false,
    ZIndex = 64,
}, HeaderBar)
corner(ClosePick, 9)
local cx1 = new("Frame", { Size = UDim2.fromOffset(12, 2), Position = UDim2.new(0.5, -6, 0.5, -1), BackgroundColor3 = Theme.sub, BorderSizePixel = 0, Rotation = 45, ZIndex = 65 }, ClosePick)
local cx2 = new("Frame", { Size = UDim2.fromOffset(12, 2), Position = UDim2.new(0.5, -6, 0.5, -1), BackgroundColor3 = Theme.sub, BorderSizePixel = 0, Rotation = -45, ZIndex = 65 }, ClosePick)
ClosePick.MouseEnter:Connect(function()
    play(ClosePick, 0.15, { BackgroundColor3 = Color3.fromRGB(160, 48, 70) })
    play(cx1, 0.15, { BackgroundColor3 = Theme.text })
    play(cx2, 0.15, { BackgroundColor3 = Theme.text })
end)
ClosePick.MouseLeave:Connect(function()
    play(ClosePick, 0.2, { BackgroundColor3 = Color3.fromRGB(30, 25, 42) })
    play(cx1, 0.2, { BackgroundColor3 = Theme.sub })
    play(cx2, 0.2, { BackgroundColor3 = Theme.sub })
end)
ClosePick.MouseButton1Click:Connect(function()
    if not currentGameId then
        notify("Select a game", "Pick a game before leaving this menu.", "warn")
        play(PickerPanel, 0.06, { Position = UDim2.new(0.5, -10, 0.5, 0) })
        task.delay(0.07, function()
            play(PickerPanel, 0.06, { Position = UDim2.new(0.5, 10, 0.5, 0) })
        end)
        task.delay(0.14, function()
            play(PickerPanel, 0.12, { Position = UDim2.new(0.5, 0, 0.5, 0) }, Enum.EasingStyle.Back)
        end)
        return
    end
    Picker.Visible = false
    ModalBackdrop.Visible = false
end)

local GridScroll = new("ScrollingFrame", {
    Name = "GameGrid",
    Size = UDim2.new(1, -36, 1, -118),
    Position = UDim2.fromOffset(18, 104),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    ScrollBarThickness = 4,
    ScrollBarImageColor3 = Theme.accent,
    ScrollBarImageTransparency = 0.25,
    ClipsDescendants = true,
    ZIndex = 63,
}, PickerPanel)
local GridInner = new("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    BackgroundTransparency = 1,
    ZIndex = 63,
}, GridScroll)

local cards = {}

local function layoutCards()
    local shown = {}
    for _, entry in ipairs(cards) do
        if entry.card.Visible then
            table.insert(shown, entry)
        end
    end
    local rows = math.ceil(#shown / 3)
    local height = math.max(rows * 116 - 12, 0)
    local baseY = math.max((358 - height) / 2, 0)
    for row = 0, rows - 1 do
        local count = math.min(3, #shown - row * 3)
        local total = count * 224 + (count - 1) * 12
        local startX = (708 - total) / 2
        for i = 1, count do
            local entry = shown[row * 3 + i]
            entry.card.Position = UDim2.fromOffset(startX + (i - 1) * 236, baseY + row * 116)
        end
    end
    GridInner.Size = UDim2.new(1, 0, 0, math.max(358, height))
    GridScroll.CanvasSize = UDim2.new(0, 0, 0, math.max(358, height))
end

local function applyGame()
    local chosen
    for _, entry in ipairs(GAMES) do
        if entry.id == currentGameId then chosen = entry end
    end
    if not chosen then return end
    local slap = chosen.id == "slap"
    if slap then
        movementLabel.Visible = false
        movementCard.Visible = false
        combatLabel.Visible = false
        combatCard.Visible = false
        visualLabel.Visible = false
        visualCard.Visible = false
        utilityLabel.Visible = false
        utilityCard.Visible = false
        EmptyState.Visible = false
        slapMovementLabel.Visible = true
        slapMovementCard.Visible = true
        slapCombatLabel.Visible = true
        slapCombatCard.Visible = true
        slapBadgeLabel.Visible = true
        slapBadgeCard.Visible = true
        for _, obj in ipairs(teleportItems) do obj.Visible = true end
        rejoinRow.Position = UDim2.fromOffset(0, 200)
        utilityCard.Size = UDim2.new(1, 0, 0, utilityFullHeight)
        ScriptInner.Size = UDim2.new(1, 0, 0, slapCanvasHeight)
        ScriptScroll.CanvasSize = UDim2.new(0, 0, 0, slapCanvasHeight)
    else
        slapMovementLabel.Visible = false
        slapMovementCard.Visible = false
        slapCombatLabel.Visible = false
        slapCombatCard.Visible = false
        slapBadgeLabel.Visible = false
        slapBadgeCard.Visible = false
        movementLabel.Visible = true
        movementCard.Visible = true
        combatLabel.Visible = false
        combatCard.Visible = false
        visualLabel.Visible = true
        visualCard.Visible = true
        utilityLabel.Visible = true
        utilityCard.Visible = true
        EmptyState.Visible = false
        for _, obj in ipairs(teleportItems) do obj.Visible = false end
        rejoinRow.Position = UDim2.fromOffset(0, 92)
        utilityCard.Size = UDim2.new(1, 0, 0, 144)
        visualLabel.Position = UDim2.fromOffset(0, origVisualLabelY - combatShift)
        visualCard.Position = UDim2.fromOffset(0, origVisualCardY - combatShift)
        utilityLabel.Position = UDim2.fromOffset(0, origUtilityLabelY - combatShift)
        utilityCard.Position = UDim2.fromOffset(0, origUtilityCardY - combatShift)
        local canvas = (origUtilityCardY - combatShift) + 144 + 12
        ScriptInner.Size = UDim2.new(1, 0, 0, canvas)
        ScriptScroll.CanvasSize = UDim2.new(0, 0, 0, canvas)
    end
    gameChip.Text = "Game: " .. chosen.name
    StatusLine.Text = "Connected · " .. chosen.name
end

local function chooseGame(id)
    currentGameId = id
    applyGame()
    Picker.Visible = false
    ModalBackdrop.Visible = false
    switchPage("Scripts")
end

local function selectCard(entry)
    if entry.available then
        chooseGame(entry.id)
    else
        notify("Not available", entry.name .. " isn't supported yet.", "warn")
    end
end

for index, entry in ipairs(GAMES) do
    local card = new("TextButton", {
        Name = "GameCard_" .. (entry.id or ("soon" .. index)),
        Size = UDim2.fromOffset(224, 104),
        Position = UDim2.fromOffset(0, 0),
        BackgroundColor3 = entry.color,
        BackgroundTransparency = entry.available and 0 or 0.25,
        AutoButtonColor = false,
        Text = "",
        ClipsDescendants = true,
        Visible = true,
        ZIndex = 63,
    }, GridInner)
    corner(card, 12)
    local cardStroke = stroke(card, Color3.fromRGB(52, 46, 70), 1, entry.available and 0.15 or 0.6)
    new("UIGradient", { Color = ColorSequence.new(entry.color, Color3.fromRGB(12, 10, 18)), Rotation = 25 }, card)

    if entry.artId then
        local art = new("ImageLabel", {
            Name = "GameArt",
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Image = string.format("rbxthumb://type=GameIcon&id=%d&w=256&h=256", entry.artId),
            ScaleType = Enum.ScaleType.Crop,
            ZIndex = 62,
        }, card)
        new("UIGradient", {
            Transparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.05),
                NumberSequenceKeypoint.new(0.55, 0.2),
                NumberSequenceKeypoint.new(1, 0.9),
            }),
            Rotation = 90,
        }, art)
    else
        local orb = new("Frame", {
            Size = UDim2.fromOffset(150, 150),
            Position = UDim2.fromOffset(110, -40),
            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
            BackgroundTransparency = 0.94,
            BorderSizePixel = 0,
            ZIndex = 63,
        }, card)
        corner(orb, 75)

        new("TextLabel", {
            Size = UDim2.fromOffset(90, 60),
            Position = UDim2.new(1, -100, 0, 18),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBlack,
            TextSize = 40,
            TextColor3 = Color3.fromRGB(255, 255, 255),
            TextTransparency = 0.82,
            TextXAlignment = Enum.TextXAlignment.Right,
            Text = entry.mark or "?",
            ZIndex = 63,
        }, card)
    end

    local shade = new("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BorderSizePixel = 0,
        ZIndex = 63,
    }, card)
    new("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.45, 0.85),
            NumberSequenceKeypoint.new(1, 0.3),
        }),
        Rotation = 90,
    }, shade)

    local sheen = new("Frame", {
        Size = UDim2.fromOffset(46, 240),
        Position = UDim2.fromOffset(-20, -70),
        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.93,
        BorderSizePixel = 0,
        Rotation = 24,
        ZIndex = 63,
    }, card)

    new("TextLabel", {
        Size = UDim2.new(1, -70, 0, 18),
        Position = UDim2.fromOffset(14, 54),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = Theme.text,
        TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
        TextStrokeTransparency = 0.6,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = entry.name,
        ZIndex = 64,
    }, card)
    new("TextLabel", {
        Size = UDim2.new(1, -70, 0, 14),
        Position = UDim2.fromOffset(14, 76),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = entry.available and Color3.fromRGB(215, 206, 235) or Theme.dim,
        TextStrokeColor3 = Color3.fromRGB(0, 0, 0),
        TextStrokeTransparency = 0.7,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = entry.sub or "",
        ZIndex = 64,
    }, card)

    local chevron
    if entry.available then
        chevron = new("Frame", {
            Size = UDim2.fromOffset(26, 26),
            Position = UDim2.new(1, -40, 0.5, -13),
            BackgroundColor3 = Color3.fromRGB(12, 10, 18),
            BackgroundTransparency = 0.35,
            BorderSizePixel = 0,
            ZIndex = 64,
        }, card)
        corner(chevron, 13)
        stroke(chevron, Color3.fromRGB(255, 255, 255), 1, 0.7)
        new("Frame", { Size = UDim2.fromOffset(2, 7), Position = UDim2.fromOffset(9, 6), BackgroundColor3 = Theme.text, BorderSizePixel = 0, Rotation = 45, ZIndex = 65 }, chevron)
        new("Frame", { Size = UDim2.fromOffset(2, 7), Position = UDim2.fromOffset(9, 13), BackgroundColor3 = Theme.text, BorderSizePixel = 0, Rotation = -45, ZIndex = 65 }, chevron)
    end

    card.MouseEnter:Connect(function()
        if entry.available then
            play(cardStroke, 0.15, { Color = Theme.accent, Transparency = 0 })
            if chevron then
                play(chevron, 0.15, { BackgroundColor3 = Theme.accent, BackgroundTransparency = 0.1 })
            end
        end
    end)
    card.MouseLeave:Connect(function()
        if entry.available then
            play(cardStroke, 0.2, { Color = Color3.fromRGB(52, 46, 70), Transparency = 0.15 })
            if chevron then
                play(chevron, 0.2, { BackgroundColor3 = Color3.fromRGB(12, 10, 18), BackgroundTransparency = 0.35 })
            end
        end
    end)
    card.MouseButton1Down:Connect(function(input)
        if entry.available then ripple(card, input) end
    end)
    card.MouseButton1Click:Connect(function() selectCard(entry) end)

    table.insert(cards, { card = card, name = string.lower(entry.name), available = entry.available, id = entry.id })
end

layoutCards()

local function filterCards()
    local query = string.lower(SearchBox.Text)
    for _, entry in ipairs(cards) do
        entry.card.Visible = query == "" or string.find(entry.name, query, 1, true) ~= nil
    end
    layoutCards()
end

SearchBox:GetPropertyChangedSignal("Text"):Connect(filterCards)

SearchBox.Focused:Connect(function()
    play(searchStroke, 0.15, { Color = Theme.accent, Transparency = 0 })
end)
SearchBox.FocusLost:Connect(function()
    play(searchStroke, 0.2, { Color = Color3.fromRGB(52, 46, 70), Transparency = 0.2 })
end)

openPicker = function()
    SearchBox.Text = ""
    ClosePick.Visible = currentGameId ~= nil
    Picker.Visible = true
    ModalBackdrop.Visible = true
    ModalBackdrop.BackgroundTransparency = 1
    play(ModalBackdrop, 0.22, { BackgroundTransparency = 0 })
    PickerScale.Scale = 0.96
    play(PickerScale, 0.24, { Scale = 1 }, Enum.EasingStyle.Back)
    layoutCards()
end


--============================================================================
-- Features
--============================================================================

local function getHum()
    local char = LocalPlayer.Character
    return char and char:FindFirstChildOfClass("Humanoid")
end

local function getHRP()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function getSpawn()
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("SpawnLocation") then
            return inst.CFrame + Vector3.new(0, 6, 0)
        end
    end
    return CFrame.new(0, 60, 0)
end

local flyVelocity, flyGyro

local function stopFly()
    if flyVelocity and flyVelocity.Parent then flyVelocity:Destroy() end
    if flyGyro and flyGyro.Parent then flyGyro:Destroy() end
    flyVelocity, flyGyro = nil, nil
    local hum = getHum()
    if hum then hum.PlatformStand = false end
end

local function createFly(hrp)
    if not hrp then return end
    flyVelocity = new("BodyVelocity", {
        Name = "NovaxyFly",
        MaxForce = Vector3.new(1e5, 1e5, 1e5),
        P = 1250,
    }, hrp)
    flyGyro = new("BodyGyro", {
        Name = "NovaxyFlyGyro",
        MaxTorque = Vector3.new(1e5, 1e5, 1e5),
        P = 2000,
        D = 50,
    }, hrp)
    local hum = getHum()
    if hum then hum.PlatformStand = true end
end

Handlers.fly = function(on)
    if on then
        local hrp = getHRP()
        if not hrp then return end
        stopFly()
        createFly(hrp)
    else
        stopFly()
    end
end

local EspTags = {}

local function clearEspTag(tag)
    if tag.highlight then tag.highlight:Destroy() end
    if tag.billboard then tag.billboard:Destroy() end
end

Handlers.esp = function(on)
    if not on then
        for _, tag in pairs(EspTags) do
            clearEspTag(tag)
        end
        EspTags = {}
        return
    end
    local seen = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local char = player.Character
            local tag = EspTags[player]
            local stale = not tag
                or tag.char ~= char
                or (tag.highlight and not tag.highlight.Parent)
                or (tag.highlight and tag.highlight.Adornee ~= char)
            if stale then
                if tag then clearEspTag(tag) end
                local highlight = new("Highlight", {
                    Name = "NovaxyESP",
                    Adornee = char,
                    FillColor = Theme.accent,
                    FillTransparency = 0.72,
                    OutlineColor = Theme.accent,
                    OutlineTransparency = 0.1,
                    DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
                }, char)
                local billboard
                local head = char:FindFirstChild("Head")
                if head then
                    billboard = new("BillboardGui", {
                        Name = "NovaxyName",
                        Adornee = head,
                        Size = UDim2.fromOffset(120, 18),
                        StudsOffset = Vector3.new(0, 2.5, 0),
                        AlwaysOnTop = true,
                        MaxDistance = 500,
                    }, head)
                    new("TextLabel", {
                        Size = UDim2.fromScale(1, 1),
                        BackgroundTransparency = 1,
                        Font = Enum.Font.GothamBold,
                        TextSize = 12,
                        TextColor3 = Theme.accent,
                        TextStrokeColor3 = Color3.new(0, 0, 0),
                        TextStrokeTransparency = 0.4,
                        Text = player.Name,
                    }, billboard)
                end
                EspTags[player] = { char = char, highlight = highlight, billboard = billboard }
            end
            seen[player] = true
        end
    end
    for player, tag in pairs(EspTags) do
        if not seen[player] then
            clearEspTag(tag)
            EspTags[player] = nil
        end
    end
end

local savedCollisions = {}

Handlers.noclip = function(on)
    if on then return end
    for part, value in pairs(savedCollisions) do
        if part.Parent then part.CanCollide = value end
    end
    savedCollisions = {}
end

local hitboxSizes = {}

Handlers.hitbox = function(on)
    local char = LocalPlayer.Character
    if not char then return end
    if on then
        for _, name in ipairs({ "HumanoidRootPart", "Head", "UpperTorso", "LowerTorso", "Torso" }) do
            local part = char:FindFirstChild(name)
            if part and part:IsA("BasePart") then
                if hitboxSizes[part] == nil then
                    hitboxSizes[part] = part.Size
                end
                part.Size = part.Size * 2.4
            end
        end
    else
        for part, size in pairs(hitboxSizes) do
            if part.Parent then part.Size = size end
        end
        hitboxSizes = {}
    end
end

LocalPlayer.CharacterAdded:Connect(function(char)
    char:WaitForChild("Humanoid", 5)
    task.wait(0.4)
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.WalkSpeed = State.walkSpeed
        hum.UseJumpPower = true
        hum.JumpPower = State.jumpPower
    end
    if State.hitbox then
        pcall(Handlers.hitbox, true)
    end
end)

local slapRemote

local function resolveSlap()
    if slapRemote and slapRemote.Parent then return slapRemote end
    slapRemote = nil
    for _, inst in ipairs(ReplicatedStorage:GetDescendants()) do
        if inst:IsA("RemoteEvent") and string.find(string.lower(inst.Name), "slap", 1, true) then
            slapRemote = inst
            break
        end
    end
    return slapRemote
end

local function playersInRange(range)
    local hrp = getHRP()
    if not hrp then return {} end
    local list = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local other = player.Character:FindFirstChild("HumanoidRootPart")
            local hum = player.Character:FindFirstChildOfClass("Humanoid")
            if other and hum and hum.Health > 0 then
                local distance = (other.Position - hrp.Position).Magnitude
                if distance <= range then
                    table.insert(list, other)
                end
            end
        end
    end
    return list
end

local badges = nil
local badgeRunning = false

local function setBadgeStatus(text)
    if BadgeSolver.statusLabel then
        BadgeSolver.statusLabel.Text = text
    end
end

local function httpGet(url)
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" and #body > 0 then
        return body
    end
    local req = (syn and syn.request) or http_request or (http and http.request) or request
    if req then
        local ok2, res = pcall(function() return req({ Url = url, Method = "GET" }) end)
        if ok2 and type(res) == "table" and type(res.Body) == "string" then
            return res.Body
        end
    end
    return nil
end

local function fetchBadges()
    if badges then return badges end
    local universe = game.GameId
    if not universe or universe == 0 then
        universe = 2380077519
    end
    local result = {}
    local cursor = ""
    for _ = 1, 8 do
        local url = string.format(
            "https://badges.roblox.com/v1/universes/%s/badges?limit=100&sortOrder=Asc",
            tostring(universe)
        )
        if cursor ~= "" then
            url = url .. "&cursor=" .. HttpService:UrlEncode(cursor)
        end
        local body = httpGet(url)
        if not body then break end
        local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
        if not ok or type(data) ~= "table" or type(data.data) ~= "table" then break end
        for _, badge in ipairs(data.data) do
            table.insert(result, badge)
        end
        cursor = data.nextPageCursor
        if not cursor or cursor == "" then break end
    end
    badges = result
    return result
end

local function attemptBadge(badge)
    local id = badge.id
    local name = string.lower(badge.name or "")
    local slug = string.gsub(name, "[^%w]", "")
    for _, inst in ipairs(ReplicatedStorage:GetDescendants()) do
        if inst:IsA("RemoteEvent") or inst:IsA("RemoteFunction") then
            local n = string.lower(inst.Name)
            local flat = string.gsub(n, "[^%w]", "")
            if string.find(n, "badge", 1, true)
                or (slug ~= "" and string.find(flat, slug, 1, true)) then
                pcall(function()
                    if inst:IsA("RemoteEvent") then
                        inst:FireServer(id)
                        inst:FireServer()
                        inst:FireServer(LocalPlayer)
                    else
                        inst:InvokeServer(id)
                    end
                end)
            end
        end
    end
    local keywords = {}
    for word in string.gmatch(name, "%a+") do
        if #word >= 4 and word ~= "badge" then
            table.insert(keywords, word)
        end
    end
    if #keywords == 0 then return end
    local scanned = 0
    for _, inst in ipairs(Workspace:GetDescendants()) do
        scanned += 1
        if scanned > 6000 then break end
        local hay = string.lower(inst.Name)
        local parentHay = inst.Parent and string.lower(inst.Parent.Name) or ""
        local matched = false
        for _, kw in ipairs(keywords) do
            if string.find(hay, kw, 1, true) or string.find(parentHay, kw, 1, true) then
                matched = true
                break
            end
        end
        if matched then
            local part = inst:IsA("BasePart") and inst
                or (inst.Parent and inst.Parent:IsA("BasePart") and inst.Parent)
            local hrp = getHRP()
            if part and hrp then
                pcall(function() hrp.CFrame = part.CFrame + Vector3.new(0, 5, 0) end)
            end
            if inst:IsA("ProximityPrompt") then
                pcall(function()
                    inst:InputHoldBegin()
                    task.wait(0.15)
                    inst:InputHoldEnd()
                end)
            elseif inst:IsA("ClickDetector") then
                pcall(function() fireclickdetector(inst) end)
            elseif inst:IsA("BasePart") and firetouchinterest then
                local hrp2 = getHRP()
                if hrp2 then
                    pcall(function()
                        firetouchinterest(hrp2, inst, 0)
                        firetouchinterest(hrp2, inst, 1)
                    end)
                end
            end
        end
    end
end

BadgeSolver.stop = function()
    badgeRunning = false
    setBadgeStatus("Stopped. " .. tostring(BadgeSolver.attempted or 0) .. " badges attempted.")
end

BadgeSolver.run = function()
    if badgeRunning then return end
    badgeRunning = true
    task.spawn(function()
        setBadgeStatus("Fetching badge list...")
        local list = fetchBadges()
        if not list or #list == 0 then
            badgeRunning = false
            setBadgeStatus("Could not fetch the badge list. The solver needs HttpGet enabled in your executor.")
            notify("Badges", "Badge list blocked — HttpGet unavailable.", "warn")
            return
        end
        BadgeSolver.attempted = 0
        for index, badge in ipairs(list) do
            if not badgeRunning or not ScreenGui.Parent then break end
            setBadgeStatus(string.format("Solving %d/%d: %s", index, #list, badge.name or "Badge"))
            pcall(attemptBadge, badge)
            BadgeSolver.attempted = index
            task.wait(index % 5 == 0 and 0.25 or 0.1)
        end
        if badgeRunning then
            setBadgeStatus(string.format("Done. %d badges attempted.", BadgeSolver.attempted or 0))
            notify("Badges", "Solver finished " .. tostring(BadgeSolver.attempted or 0) .. " badges.", "ok")
        end
        badgeRunning = false
    end)
end

--============================================================================
-- Window control, drag, keybind
--============================================================================

local collapsed = false
local open = false
local Pill, PillScale

local function setOpen(value)
    if open == value then return end
    open = value
    if value then
        local scale = State.uiScale
        collapsed = false
        Body.Visible = true
        Window.AnchorPoint = Vector2.new(0.5, 0.5)
        Window.Size = UDim2.fromOffset(WINDOW_W, WINDOW_H)
        Window.Visible = true
        WinScale.Scale = scale * 0.92
        Window.Position = UDim2.new(0.5, 0, 0.5, 16)
        play(WinScale, 0.38, { Scale = scale }, Enum.EasingStyle.Back)
        play(Window, 0.38, { Position = UDim2.new(0.5, 0, 0.5, 0) }, Enum.EasingStyle.Back)
        play(WindowStroke, 0.3, { Transparency = 0 })
        Pill.Visible = false
        if Picker.Visible then
            ModalBackdrop.Visible = true
            ModalBackdrop.BackgroundTransparency = 0
        end
    else
        local scale = State.uiScale
        play(WinScale, 0.22, { Scale = scale * 0.94 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
        ModalBackdrop.Visible = false
        task.delay(0.22, function()
            if not open then Window.Visible = false end
        end)
        Pill.Visible = true
        PillScale.Scale = 0.85
        play(PillScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back)
    end
end

local function minimize()
    collapsed = not collapsed
    if collapsed then
        play(Window, 0.28, { Size = UDim2.fromOffset(WINDOW_W, 58) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
        task.delay(0.18, function()
            if collapsed then Body.Visible = false end
        end)
    else
        Body.Visible = true
        play(Window, 0.32, { Size = UDim2.fromOffset(WINDOW_W, WINDOW_H) }, Enum.EasingStyle.Back)
    end
end

Close.MouseEnter:Connect(function()
    play(Close, 0.14, { BackgroundColor3 = Color3.fromRGB(160, 48, 70) })
    play(closeA, 0.14, { BackgroundColor3 = Color3.fromRGB(255, 236, 240) })
    play(closeB, 0.14, { BackgroundColor3 = Color3.fromRGB(255, 236, 240) })
end)
Close.MouseLeave:Connect(function()
    play(Close, 0.18, { BackgroundColor3 = Theme.panel })
    play(closeA, 0.18, { BackgroundColor3 = Theme.sub })
    play(closeB, 0.18, { BackgroundColor3 = Theme.sub })
end)
Close.MouseButton1Down:Connect(function(input) ripple(Close, input) end)
Close.MouseButton1Click:Connect(function() setOpen(false) end)

Minimize.MouseEnter:Connect(function()
    play(Minimize, 0.14, { BackgroundColor3 = Theme.panel2 })
end)
Minimize.MouseLeave:Connect(function()
    play(Minimize, 0.18, { BackgroundColor3 = Theme.panel })
end)
Minimize.MouseButton1Down:Connect(function(input) ripple(Minimize, input) end)
Minimize.MouseButton1Click:Connect(function() minimize() end)

Pill = new("TextButton", {
    Size = UDim2.fromOffset(56, 56),
    Position = UDim2.new(1, -80, 1, -84),
    BackgroundColor3 = Theme.deep,
    AutoButtonColor = false,
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    TextColor3 = Theme.text,
    Text = "N",
    Visible = false,
    ClipsDescendants = true,
    ZIndex = 20,
}, ScreenGui)
corner(Pill, 28)
local PillStroke = stroke(Pill, Theme.accent, 1.5, 0.25)
PillScale = new("UIScale", { Scale = 1 }, Pill)

Pill.MouseEnter:Connect(function()
    play(Pill, 0.16, { BackgroundColor3 = Theme.accent })
    play(PillStroke, 0.16, { Transparency = 0.1 })
    play(PillScale, 0.18, { Scale = 1.08 }, Enum.EasingStyle.Back)
end)
Pill.MouseLeave:Connect(function()
    play(Pill, 0.2, { BackgroundColor3 = Theme.deep })
    play(PillStroke, 0.2, { Transparency = 0.25 })
    play(PillScale, 0.22, { Scale = 1 }, Enum.EasingStyle.Back)
end)
Pill.MouseButton1Down:Connect(function(input) ripple(Pill, input) end)
Pill.MouseButton1Click:Connect(function() setOpen(true) end)

local dragging = false
local dragStart
local dragOrigin

local function pointOver(pos, obj)
    local p = obj.AbsolutePosition
    local s = obj.AbsoluteSize
    return pos.X >= p.X and pos.X <= p.X + s.X and pos.Y >= p.Y and pos.Y <= p.Y + s.Y
end

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        if pointOver(input.Position, Close) or pointOver(input.Position, Minimize) then
            return
        end
        dragging = true
        dragStart = input.Position
        dragOrigin = Window.AbsolutePosition
        Window.AnchorPoint = Vector2.new(0, 0)
        Window.Position = UDim2.fromOffset(dragOrigin.X, dragOrigin.Y)
    end
end)

addConn(UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType ~= Enum.UserInputType.MouseMovement
        and input.UserInputType ~= Enum.UserInputType.Touch then return end
    local delta = input.Position - dragStart
    local camera = Workspace.CurrentCamera
    local viewport = camera and camera.ViewportSize or Vector2.new(1920, 1080)
    local width = WINDOW_W * WinScale.Scale
    local height = WINDOW_H * WinScale.Scale
    local x = math.clamp(dragOrigin.X + delta.X, 0, math.max(viewport.X - width, 0))
    local y = math.clamp(dragOrigin.Y + delta.Y, 0, math.max(viewport.Y - height, 0))
    Window.Position = UDim2.fromOffset(x, y)
end))

addConn(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end))

addConn(UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    if UserInputService:GetFocusedTextBox() then return end
    if capturing then
        capturing = false
        Keybind = input.KeyCode
        keybindButton.Text = "Toggle Keybind  ·  " .. input.KeyCode.Name
        return
    end
    if input.KeyCode == Keybind then
        setOpen(not open)
    end
end))

--============================================================================
-- Loops
--============================================================================

local function alive()
    return not unloaded and ScreenGui.Parent ~= nil
end

task.spawn(function()
    local frames = 0
    addConn(RunService.RenderStepped:Connect(function()
        frames += 1
    end))
    while alive() do
        task.wait(1)
        statPlayers.Text = tostring(#Players:GetPlayers())
        statFps.Text = tostring(frames)
        frames = 0
        local ping = "--"
        pcall(function()
            ping = tostring(math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()))
        end)
        statPing.Text = ping
    end
end)

task.spawn(function()
    local safe
    while alive() do
        if State.infiniteJump then
            local hum = getHum()
            if hum and hum:GetState() == Enum.HumanoidStateType.Freefall then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
        if State.noclip then
            local char = LocalPlayer.Character
            if char then
                for _, part in ipairs(char:GetDescendants()) do
                    if part:IsA("BasePart") then
                        if savedCollisions[part] == nil then
                            savedCollisions[part] = part.CanCollide
                        end
                        part.CanCollide = false
                    end
                end
            end
        end
        if State.antiVoid then
            local hrp = getHRP()
            local hum = getHum()
            if hrp and hum then
                if hum.FloorMaterial ~= Enum.Material.Air and hrp.Position.Y > -40 then
                    safe = hrp.CFrame
                end
                if hrp.Position.Y < -120 then
                    hrp.CFrame = safe or getSpawn()
                    hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                end
            end
        end
        task.wait(0.12)
    end
end)

task.spawn(function()
    while alive() do
        if State.fly then
            local hrp = getHRP()
            local camera = Workspace.CurrentCamera
            if hrp and not (flyVelocity and flyVelocity.Parent and flyGyro and flyGyro.Parent) then
                stopFly()
                createFly(hrp)
            end
            if hrp and camera and flyVelocity and flyVelocity.Parent and flyGyro and flyGyro.Parent then
                local dir = Vector3.new(0, 0, 0)
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += camera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= camera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += camera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= camera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
                if dir.Magnitude > 0 then
                    flyVelocity.Velocity = dir.Unit * State.flySpeed
                else
                    flyVelocity.Velocity = Vector3.new(0, 0, 0)
                end
                flyGyro.CFrame = camera.CFrame
            end
        end
        task.wait(0.03)
    end
end)

task.spawn(function()
    local lastSlap = 0
    while alive() do
        if State.slapAura then
            local remote = resolveSlap()
            if remote and tick() - lastSlap > 0.1 then
                lastSlap = tick()
                local hrp = getHRP()
                if hrp then
                    for _, other in ipairs(playersInRange(State.auraRange)) do
                        pcall(function() remote:FireServer(other) end)
                    end
                end
            end
        end
        task.wait(0.1)
    end
end)

task.spawn(function()
    local lastRefresh = 0
    while alive() do
        if State.esp and tick() - lastRefresh > 1 then
            lastRefresh = tick()
            Handlers.esp(true)
        end
        task.wait(0.25)
    end
end)

task.spawn(function()
    local lastSlap = 0
    while alive() do
        if State.autoSlap then
            local hrp = getHRP()
            local hum = getHum()
            local remote = resolveSlap()
            if hrp and hum and remote then
                local bestHrp, bestDist
                for _, player in ipairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer and player.Character then
                        local other = player.Character:FindFirstChild("HumanoidRootPart")
                        local otherHum = player.Character:FindFirstChildOfClass("Humanoid")
                        if other and otherHum and otherHum.Health > 0 then
                            local d = (other.Position - hrp.Position).Magnitude
                            if not bestDist or d < bestDist then
                                bestDist = d
                                bestHrp = other
                            end
                        end
                    end
                end
                if bestHrp then
                    if bestDist <= State.hitRange then
                        hum:MoveTo(hrp.Position)
                        if tick() - lastSlap > 0.15 then
                            lastSlap = tick()
                            pcall(function() remote:FireServer(bestHrp) end)
                        end
                    else
                        hum:MoveTo(bestHrp.Position)
                    end
                end
            end
        end
        task.wait(0.1)
    end
end)

task.spawn(function()
    while alive() do
        local t = tick()
        BannerGradient.Offset = Vector2.new(math.sin(t * 0.4) * 0.04, 0)
        GlowOne.Position = UDim2.fromOffset(-110 + math.sin(t * 0.3) * 18, -120 + math.cos(t * 0.25) * 14)
        GlowTwo.Position = UDim2.fromOffset(560 + math.sin(t * 0.2) * 24, 300 + math.cos(t * 0.22) * 20)
        task.wait(0.05)
    end
end)

task.spawn(function()
    while alive() do
        play(LogoStroke, 1.1, { Transparency = 0.35 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
        play(LogoStroke, 1.1, { Transparency = 0.85 }, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut).Completed:Wait()
    end
end)

--============================================================================
-- Unload + init
--============================================================================

local function unload()
    if unloaded then return end
    unloaded = true
    pcall(stopFly)
    pcall(Handlers.esp, false)
    pcall(Handlers.noclip, false)
    for _, conn in ipairs(Connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(Connections)
    ScreenGui:Destroy()
    if env.NovaxyHub then env.NovaxyHub = nil end
end

env.NovaxyHub = { Unload = unload, Gui = ScreenGui }

switchPage("Home")
setOpen(true)
openPicker()

print("[NovaxyHub] ready")

end, debug.traceback)

if not ok then
    showError(err)
else
    print("[NovaxyHub debug] finished without errors")
end