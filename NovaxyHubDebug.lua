-- NovaxyHub debug bootstrap: runs the hub inside xpcall and paints any error on screen.
local function showError(msg)
    local Players = game:GetService("Players")
    local parent = (gethui and gethui()) or Players.LocalPlayer:WaitForChild("PlayerGui")
    local gui = Instance.new("ScreenGui")
    gui.Name = "NovaxyErrorPanel"
    gui.IgnoreGuiInset = true
    gui.ResetOnSpawn = false
    gui.Parent = parent
    local box = Instance.new("Frame")
    box.Size = UDim2.fromOffset(660, 250)
    box.Position = UDim2.fromScale(0.5, 0.5)
    box.AnchorPoint = Vector2.new(0.5, 0.5)
    box.BackgroundColor3 = Color3.fromRGB(24, 12, 18)
    box.BorderSizePixel = 0
    box.Parent = gui
    local c1 = Instance.new("UICorner")
    c1.CornerRadius = UDim.new(0, 12)
    c1.Parent = box
    local s1 = Instance.new("UIStroke")
    s1.Color = Color3.fromRGB(255, 90, 90)
    s1.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s1.Parent = box
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -32, 0, 26)
    title.Position = UDim2.fromOffset(16, 14)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBold
    title.TextSize = 15
    title.TextColor3 = Color3.fromRGB(255, 120, 120)
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Text = "NovaxyHub error"
    title.Parent = box
    local body = Instance.new("TextLabel")
    body.Size = UDim2.new(1, -32, 1, -80)
    body.Position = UDim2.fromOffset(16, 46)
    body.BackgroundTransparency = 1
    body.Font = Enum.Font.Code
    body.TextSize = 12
    body.TextColor3 = Color3.fromRGB(240, 220, 225)
    body.TextXAlignment = Enum.TextXAlignment.Left
    body.TextYAlignment = Enum.TextYAlignment.Top
    body.TextWrapped = true
    body.Text = tostring(msg)
    body.Parent = box
    local close = Instance.new("TextButton")
    close.Size = UDim2.fromOffset(96, 28)
    close.Position = UDim2.new(1, -112, 1, -40)
    close.BackgroundColor3 = Color3.fromRGB(120, 40, 55)
    close.Font = Enum.Font.GothamBold
    close.TextSize = 11
    close.TextColor3 = Color3.fromRGB(255, 240, 242)
    close.Text = "Close"
    close.AutoButtonColor = false
    close.Parent = box
    local c2 = Instance.new("UICorner")
    c2.CornerRadius = UDim.new(0, 7)
    c2.Parent = close
    close.MouseButton1Click:Connect(function() gui:Destroy() end)
    warn("[NovaxyHub] " .. tostring(msg))
end

print("[NovaxyHub debug] loadstring:", tostring(loadstring ~= nil))
print("[NovaxyHub debug] HttpGet:", tostring(game.HttpGet ~= nil))
print("[NovaxyHub debug] gethui:", tostring(gethui ~= nil))
print("[NovaxyHub debug] getgenv:", tostring(getgenv ~= nil))

local ok, err = xpcall(function()
--[[
    NovaxyHub v3 â€” Slap Battles edition
    Executor required. RightShift opens and closes the hub.

    Slap Battles validates hits server-side; combat features ping the game's
    slap RemoteEvent with the target's HumanoidRootPart. If the game renames
    that remote or changes its argument shape, adjust SLAP_TARGET_MODE.
]]

local Players           = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local TweenService      = game:GetService("TweenService")
local TeleportService   = game:GetService("TeleportService")
local Lighting          = game:GetService("Lighting")
local HttpService       = game:GetService("HttpService")
local Workspace         = game:GetService("Workspace")
local Stats             = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer
local env = (getgenv and getgenv()) or _G

local VERSION          = "v3.1.1"
local CONFIG_FILE      = "NovaxyHub/slapbattles.json"
local SLAP_PLACE_ID    = 6403373529
local SLAP_TARGET_MODE = "HumanoidRootPart" -- "HumanoidRootPart" | "Head" | "Character"

if env.NovaxyHub and env.NovaxyHub.Unload then
    pcall(env.NovaxyHub.Unload)
end

print("[NovaxyHub] boot " .. VERSION)

local Theme = {
    Bg      = Color3.fromRGB(10, 9, 16),
    BgTop   = Color3.fromRGB(17, 14, 27),
    Panel   = Color3.fromRGB(20, 18, 31),
    Panel2  = Color3.fromRGB(27, 24, 41),
    Track   = Color3.fromRGB(44, 39, 60),
    Stroke  = Color3.fromRGB(44, 40, 61),
    Accent  = Color3.fromRGB(166, 108, 255),
    Deep    = Color3.fromRGB(108, 64, 236),
    Cyan    = Color3.fromRGB(94, 225, 255),
    Pink    = Color3.fromRGB(255, 120, 200),
    Text    = Color3.fromRGB(246, 244, 252),
    Sub     = Color3.fromRGB(148, 142, 170),
    Dim     = Color3.fromRGB(96, 90, 112),
    Good    = Color3.fromRGB(86, 226, 150),
    Warn    = Color3.fromRGB(255, 124, 124),
}

local function new(class, props, parent)
    local obj = Instance.new(class)
    for k, v in next, props do
        if k ~= "Parent" then obj[k] = v end
    end
    if parent then obj.Parent = parent end
    return obj
end

local function corner(parent, radius)
    return new("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, parent)
end

local function stroke(parent, color, thickness, transparency)
    return new("UIStroke", {
        Color = color or Theme.Stroke,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
end

local function tw(obj, time, props, style, dir)
    return TweenService:Create(obj, TweenInfo.new(
        time or 0.2,
        style or Enum.EasingStyle.Quad,
        dir or Enum.EasingDirection.Out
    ), props)
end

local function play(obj, time, props, style, dir)
    local t = tw(obj, time, props, style, dir)
    t:Play()
    return t
end

local Connections = {}
local function addConn(conn)
    table.insert(Connections, conn)
    return conn
end
local unloaded = false

local function fmtNum(n)
    return tostring(math.floor(n + 0.5))
end

local function ripple(parent, input, color)
    local px, py = parent.AbsoluteSize.X / 2, parent.AbsoluteSize.Y / 2
    if input then
        px = input.Position.X - parent.AbsolutePosition.X
        py = input.Position.Y - parent.AbsolutePosition.Y
    end
    local diameter = math.max(parent.AbsoluteSize.X, parent.AbsoluteSize.Y) * 1.2
    local circle = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(px, py),
        Size = UDim2.fromOffset(0, 0),
        BackgroundColor3 = color or Color3.fromRGB(255, 255, 255),
        BackgroundTransparency = 0.8,
        BorderSizePixel = 0,
        ZIndex = 70,
    }, parent)
    corner(circle, 999)
    local t = play(circle, 0.55, {
        Size = UDim2.fromOffset(diameter, diameter),
        BackgroundTransparency = 1,
    }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    t.Completed:Connect(function() circle:Destroy() end)
end

--============================================================================
-- State
--============================================================================

local State = {
    walkSpeed    = 16,
    jumpPower    = 50,
    infiniteJump = false,
    fly          = false,
    flySpeed     = 50,
    slapAura     = false,
    auraRange    = 20,
    autoSlap     = false,
    esp          = false,
    antiVoid     = false,
    noclip       = false,
    fullbright   = false,
    antiAfk      = false,
    blur         = true,
    uiScale      = 1,
}

local KeybindName = "RightShift"
local KEYBIND = Enum.KeyCode.RightShift

local function readConfig()
    if not (isfile and readfile) then return end
    if isfile and not isfile(CONFIG_FILE) then return end
    local ok, raw = pcall(readfile, CONFIG_FILE)
    if not ok or type(raw) ~= "string" or raw == "" then return end
    local okJson, data = pcall(function() return HttpService:JSONDecode(raw) end)
    if not okJson or type(data) ~= "table" then return end
    for key, value in pairs(data) do
        if State[key] ~= nil and type(value) == type(State[key]) then
            State[key] = value
        end
    end
    if type(data.keybind) == "string" then
        KeybindName = data.keybind
        local okKey = pcall(function() KEYBIND = Enum.KeyCode[KeybindName] end)
        if not okKey then
            KEYBIND = Enum.KeyCode.RightShift
            KeybindName = "RightShift"
        end
    end
end

readConfig()

--============================================================================
-- Shell
--============================================================================

local GuiParent = (gethui and gethui()) or LocalPlayer:WaitForChild("PlayerGui")
local old = GuiParent:FindFirstChild("NovaxyHub")
if old then old:Destroy() end

local ScreenGui = new("ScreenGui", {
    Name = "NovaxyHub",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, GuiParent)

local uiOpen = false
local collapsed = false
local openUI, closeUI, minimizeUI
local unload

local Window = new("Frame", {
    Size = UDim2.fromOffset(780, 520),
    Position = UDim2.new(0.5, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    BackgroundColor3 = Theme.Bg,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    Visible = false,
}, ScreenGui)
corner(Window, 18)
local WindowStroke = stroke(Window, Theme.Stroke, 1)
local WinScale = new("UIScale", { Scale = 1 }, Window)

local Backdrop = new("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Theme.Accent,
    BorderSizePixel = 0,
    ZIndex = 0,
}, Window)
corner(Backdrop, 18)
new("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(38, 22, 70)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(13, 11, 21)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 8, 15)),
    }),
    Rotation = 90,
}, Backdrop)

local GlowTop = new("Frame", {
    Size = UDim2.fromOffset(520, 260),
    Position = UDim2.fromOffset(-120, -130),
    BackgroundColor3 = Theme.Deep,
    BackgroundTransparency = 0.9,
    BorderSizePixel = 0,
    ZIndex = 0,
}, Window)
corner(GlowTop, 130)
local GlowMid = new("Frame", {
    Size = UDim2.fromOffset(420, 220),
    Position = UDim2.fromOffset(-90, -110),
    BackgroundColor3 = Theme.Accent,
    BackgroundTransparency = 0.94,
    BorderSizePixel = 0,
    ZIndex = 0,
}, Window)
corner(GlowMid, 110)
local GlowCyan = new("Frame", {
    Size = UDim2.fromOffset(380, 380),
    Position = UDim2.fromOffset(520, 260),
    BackgroundColor3 = Theme.Cyan,
    BackgroundTransparency = 0.97,
    BorderSizePixel = 0,
    ZIndex = 0,
}, Window)
corner(GlowCyan, 190)

local Sheen = new("Frame", {
    Size = UDim2.fromOffset(180, 900),
    Position = UDim2.fromOffset(-300, -200),
    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
    BackgroundTransparency = 0.9,
    Rotation = 18,
    BorderSizePixel = 0,
    ZIndex = 60,
}, Window)
new("UIGradient", {
    Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(0.5, 0.75),
        NumberSequenceKeypoint.new(1, 1),
    }),
}, Sheen)

--============================================================================
-- Header
--============================================================================

local Header = new("Frame", {
    Size = UDim2.new(1, 0, 0, 58),
    BackgroundTransparency = 1,
    ZIndex = 3,
}, Window)
new("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = Theme.Stroke,
    BackgroundTransparency = 0.35,
    BorderSizePixel = 0,
}, Header)

local Logo = new("Frame", {
    Size = UDim2.fromOffset(32, 32),
    Position = UDim2.fromOffset(18, 13),
    BackgroundColor3 = Theme.Deep,
    BorderSizePixel = 0,
}, Header)
corner(Logo, 10)
new("UIGradient", {
    Color = ColorSequence.new(Theme.Accent, Theme.Deep),
    Rotation = 45,
}, Logo)
new("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextColor3 = Theme.Text,
    Text = "N",
}, Logo)
local LogoRing = new("Frame", {
    Size = UDim2.fromOffset(32, 32),
    Position = UDim2.fromOffset(18, 13),
    BackgroundTransparency = 1,
    ZIndex = 4,
}, Header)
corner(LogoRing, 10)
stroke(LogoRing, Theme.Accent, 1, 0.55)

new("TextLabel", {
    Size = UDim2.fromOffset(180, 32),
    Position = UDim2.fromOffset(60, 13),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextColor3 = Theme.Text,
    TextXAlignment = Enum.TextXAlignment.Left,
    RichText = true,
    Text = 'Novaxy<font color="#a66cff">Hub</font>',
}, Header)

local VersionChip = new("Frame", {
    Size = UDim2.fromOffset(48, 18),
    Position = UDim2.fromOffset(168, 20),
    BackgroundColor3 = Theme.Deep,
    BackgroundTransparency = 0.8,
    BorderSizePixel = 0,
}, Header)
corner(VersionChip, 5)
new("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    TextSize = 9,
    TextColor3 = Theme.Accent,
    Text = VERSION,
}, VersionChip)

local SearchWrap = new("Frame", {
    Size = UDim2.fromOffset(260, 32),
    Position = UDim2.new(1, -346, 0, 13),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
}, Header)
corner(SearchWrap, 9)
local SearchStroke = stroke(SearchWrap, Theme.Stroke, 1)
new("TextLabel", {
    Size = UDim2.fromOffset(16, 16),
    Position = UDim2.fromOffset(10, 8),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextColor3 = Theme.Dim,
    Text = "/",
}, SearchWrap)
local SearchBox = new("TextBox", {
    Size = UDim2.new(1, -60, 1, 0),
    Position = UDim2.fromOffset(26, 0),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextColor3 = Theme.Text,
    PlaceholderText = "Search scripts...",
    PlaceholderColor3 = Theme.Dim,
    Text = "",
    ClearTextOnFocus = false,
    TextXAlignment = Enum.TextXAlignment.Left,
}, SearchWrap)
local SearchHint = new("TextLabel", {
    Size = UDim2.fromOffset(40, 16),
    Position = UDim2.new(1, -46, 0, 8),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    TextSize = 9,
    TextColor3 = Theme.Dim,
    Text = "CTRL K",
}, SearchWrap)

local MinimizeButton = new("TextButton", {
    Size = UDim2.fromOffset(28, 28),
    Position = UDim2.new(1, -74, 0, 15),
    BackgroundColor3 = Theme.Panel,
    AutoButtonColor = false,
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    TextColor3 = Theme.Sub,
    Text = "â€“",
    ClipsDescendants = true,
}, Header)
corner(MinimizeButton, 8)
local MinimizeScale = new("UIScale", { Scale = 1 }, MinimizeButton)

local CloseButton = new("TextButton", {
    Size = UDim2.fromOffset(28, 28),
    Position = UDim2.new(1, -40, 0, 15),
    BackgroundColor3 = Theme.Panel,
    AutoButtonColor = false,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    TextColor3 = Theme.Sub,
    Text = "Ã—",
    ClipsDescendants = true,
}, Header)
corner(CloseButton, 8)
local CloseScale = new("UIScale", { Scale = 1 }, CloseButton)

--============================================================================
-- Body + Sidebar
--============================================================================

local Body = new("Frame", {
    Size = UDim2.new(1, 0, 1, -58),
    Position = UDim2.fromOffset(0, 58),
    BackgroundTransparency = 1,
    ZIndex = 1,
}, Window)

local Sidebar = new("Frame", {
    Size = UDim2.new(0, 182, 1, 0),
    BackgroundColor3 = Theme.BgTop,
    BackgroundTransparency = 0.35,
    BorderSizePixel = 0,
}, Body)
new("Frame", {
    Size = UDim2.new(0, 1, 1, 0),
    Position = UDim2.new(1, -1, 0, 0),
    BackgroundColor3 = Theme.Stroke,
    BackgroundTransparency = 0.4,
    BorderSizePixel = 0,
}, Sidebar)

local Profile = new("Frame", {
    Size = UDim2.new(1, -24, 0, 56),
    Position = UDim2.fromOffset(12, 12),
    BackgroundColor3 = Theme.Panel,
    BackgroundTransparency = 0.15,
    BorderSizePixel = 0,
}, Sidebar)
corner(Profile, 11)
stroke(Profile, Theme.Stroke, 1, 0.2)
local Avatar = new("ImageLabel", {
    Size = UDim2.fromOffset(36, 36),
    Position = UDim2.fromOffset(10, 10),
    BackgroundColor3 = Theme.Panel2,
    BorderSizePixel = 0,
    Image = "",
}, Profile)
corner(Avatar, 10)
pcall(function()
    Avatar.Image = Players:GetUserThumbnailAsync(
        LocalPlayer.UserId,
        Enum.ThumbnailType.HeadShot,
        Enum.ThumbnailSize.Size150x150
    )
end)
new("TextLabel", {
    Size = UDim2.new(1, -60, 0, 16),
    Position = UDim2.fromOffset(54, 11),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextColor3 = Theme.Text,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    Text = LocalPlayer.DisplayName,
}, Profile)
new("Frame", {
    Size = UDim2.fromOffset(5, 5),
    Position = UDim2.fromOffset(54, 33),
    BackgroundColor3 = Theme.Good,
    BorderSizePixel = 0,
}, Profile)
corner(Profile:FindFirstChildOfClass("Frame"), 3)
new("TextLabel", {
    Size = UDim2.new(1, -80, 0, 12),
    Position = UDim2.fromOffset(64, 29),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextColor3 = Theme.Dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Online",
}, Profile)

local Pages = {}
local NavItems = {}
local NavOrder = { "Home", "Scripts", "Games", "Premium", "Settings" }
local NavLetters = { Home = "H", Scripts = "S", Games = "G", Premium = "P", Settings = "C" }
local currentPage, currentIndex = nil, 0
local PageTitle, PageSubtitle, PageHost

local function makePage(name)
    local page = new("Frame", {
        Name = name,
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Visible = false,
    }, PageHost)
    Pages[name] = page
    return page
end

local NavIndicator = new("Frame", {
    Size = UDim2.new(1, -24, 0, 44),
    Position = UDim2.fromOffset(12, 82),
    BackgroundColor3 = Theme.Deep,
    BackgroundTransparency = 0.78,
    BorderSizePixel = 0,
    ZIndex = 1,
}, Sidebar)
corner(NavIndicator, 10)
stroke(NavIndicator, Theme.Accent, 1, 0.7)
local NavBar = new("Frame", {
    Size = UDim2.new(0, 3, 0, 20),
    Position = UDim2.new(0, 8, 0.5, -10),
    BackgroundColor3 = Theme.Accent,
    BorderSizePixel = 0,
    ZIndex = 2,
}, NavIndicator)
corner(NavBar, 2)

local function switchPage(name)
    if currentPage == name then return end
    local target = Pages[name]
    if not target then return end
    local index = 1
    for i, n in ipairs(NavOrder) do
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
    target.Position = UDim2.fromOffset(18 * dir, 0)
    play(target, 0.3, {
        Position = UDim2.fromOffset(0, 0),
    }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local item = NavItems[name]
    if item then
        play(NavIndicator, 0.34, { Position = UDim2.fromOffset(12, item.y) }, Enum.EasingStyle.Quint)
    end
    for key, nav in pairs(NavItems) do
        local active = (key == name)
        play(nav.text, 0.2, { TextColor3 = active and Theme.Text or Theme.Sub })
        play(nav.badge, 0.2, {
            BackgroundColor3 = active and Theme.Accent or Theme.Panel2,
            BackgroundTransparency = active and 0 or 0.35,
        })
        play(nav.letter, 0.2, { TextColor3 = active and Theme.Text or Theme.Dim })
    end
    PageTitle.Text = name
    PageSubtitle.Text = ({
        Home = "Welcome to NovaxyHub",
        Scripts = "Slap Battles module",
        Games = "Supported games",
        Premium = "Membership perks",
        Settings = "Configuration and keybinds",
    })[name] or ""
end

for index, name in ipairs(NavOrder) do
    local y = 82 + (index - 1) * 48
    local button = new("TextButton", {
        Size = UDim2.new(1, -24, 0, 44),
        Position = UDim2.fromOffset(12, y),
        BackgroundTransparency = 1,
        AutoButtonColor = false,
        Text = "",
        ZIndex = 2,
    }, Sidebar)
    corner(button, 10)
    local badge = new("Frame", {
        Size = UDim2.fromOffset(24, 24),
        Position = UDim2.fromOffset(14, 10),
        BackgroundColor3 = Theme.Panel2,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, button)
    corner(badge, 7)
    local letter = new("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = Theme.Dim,
        Text = NavLetters[name],
        ZIndex = 3,
    }, badge)
    local text = new("TextLabel", {
        Size = UDim2.new(1, -50, 1, 0),
        Position = UDim2.fromOffset(48, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = Theme.Sub,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = name,
        ZIndex = 2,
    }, button)
    button.MouseEnter:Connect(function()
        if currentPage ~= name then
            play(button, 0.18, { BackgroundColor3 = Theme.Panel, BackgroundTransparency = 0.6 })
            play(text, 0.18, { TextColor3 = Theme.Text })
        end
    end)
    button.MouseLeave:Connect(function()
        if currentPage ~= name then
            play(button, 0.2, { BackgroundTransparency = 1 })
            play(text, 0.2, { TextColor3 = Theme.Sub })
        end
    end)
    button.MouseButton1Down:Connect(function(input) ripple(button, input) end)
    button.MouseButton1Click:Connect(function() switchPage(name) end)
    NavItems[name] = { button = button, text = text, badge = badge, letter = letter, y = y }
end

local TipCard = new("Frame", {
    Size = UDim2.new(1, -24, 0, 54),
    Position = UDim2.new(0, 12, 1, -66),
    BackgroundColor3 = Theme.Panel,
    BackgroundTransparency = 0.5,
    BorderSizePixel = 0,
}, Sidebar)
corner(TipCard, 10)
stroke(TipCard, Theme.Stroke, 1, 0.4)
new("TextLabel", {
    Size = UDim2.new(1, -20, 0, 14),
    Position = UDim2.fromOffset(10, 9),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextColor3 = Theme.Dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "SHORTCUT",
}, TipCard)
new("TextLabel", {
    Size = UDim2.new(1, -20, 0, 14),
    Position = UDim2.fromOffset(10, 26),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextColor3 = Theme.Sub,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "RightShift toggles the hub",
}, TipCard)

--============================================================================
-- Content
--============================================================================

local Content = new("Frame", {
    Size = UDim2.new(1, -182, 1, 0),
    Position = UDim2.fromOffset(182, 0),
    BackgroundTransparency = 1,
}, Body)

PageTitle = new("TextLabel", {
    Size = UDim2.new(0, 300, 0, 22),
    Position = UDim2.fromOffset(18, 10),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    TextColor3 = Theme.Text,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Home",
}, Content)

PageSubtitle = new("TextLabel", {
    Size = UDim2.new(0, 320, 0, 14),
    Position = UDim2.fromOffset(18, 32),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextColor3 = Theme.Dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Welcome to NovaxyHub",
}, Content)

PageHost = new("Frame", {
    Size = UDim2.new(1, -36, 1, -94),
    Position = UDim2.fromOffset(18, 54),
    BackgroundTransparency = 1,
    ClipsDescendants = true,
}, Content)

local Footer = new("Frame", {
    Size = UDim2.new(1, -36, 0, 20),
    Position = UDim2.new(0, 18, 1, -30),
    BackgroundTransparency = 1,
}, Content)
new("Frame", {
    Size = UDim2.fromOffset(5, 5),
    Position = UDim2.fromOffset(0, 8),
    BackgroundColor3 = Theme.Good,
    BorderSizePixel = 0,
}, Footer)
corner(Footer:FindFirstChildOfClass("Frame"), 3)
new("TextLabel", {
    Size = UDim2.fromOffset(160, 20),
    Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextColor3 = Theme.Dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Connected Â· Slap Battles",
}, Footer)
new("TextLabel", {
    Size = UDim2.fromOffset(120, 20),
    Position = UDim2.new(1, -240, 0, 0),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    TextSize = 10,
    TextColor3 = Theme.Dim,
    TextXAlignment = Enum.TextXAlignment.Right,
    Text = VERSION,
}, Footer)
new("TextLabel", {
    Size = UDim2.fromOffset(120, 20),
    Position = UDim2.new(1, -120, 0, 0),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    TextSize = 10,
    TextColor3 = Theme.Accent,
    TextXAlignment = Enum.TextXAlignment.Right,
    Text = "RightShift",
}, Footer)

--============================================================================
-- Cursor glow + particles
--============================================================================

local CursorGlow = new("Frame", {
    Size = UDim2.fromOffset(90, 90),
    BackgroundColor3 = Theme.Accent,
    BackgroundTransparency = 0.92,
    BorderSizePixel = 0,
    ZIndex = 100,
    Visible = false,
}, ScreenGui)
corner(CursorGlow, 45)
local CursorCore = new("Frame", {
    Size = UDim2.fromOffset(30, 30),
    Position = UDim2.fromOffset(30, 30),
    BackgroundColor3 = Theme.Accent,
    BackgroundTransparency = 0.55,
    BorderSizePixel = 0,
    ZIndex = 101,
}, CursorGlow)
corner(CursorCore, 15)

local function burst(x, y, color)
    for i = 1, 7 do
        local angle = (i / 7) * math.pi * 2
        local dot = new("Frame", {
            Size = UDim2.fromOffset(5, 5),
            Position = UDim2.fromOffset(x - 2, y - 2),
            BackgroundColor3 = color or Theme.Accent,
            BackgroundTransparency = 0.15,
            BorderSizePixel = 0,
            ZIndex = 99,
        }, ScreenGui)
        corner(dot, 3)
        local dist = 26 + math.random(0, 18)
        play(dot, 0.5, {
            Position = UDim2.fromOffset(
                x - 2 + math.cos(angle) * dist,
                y - 2 + math.sin(angle) * dist
            ),
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(1, 1),
        }, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        task.delay(0.5, function() dot:Destroy() end)
    end
end

addConn(RunService.RenderStepped:Connect(function()
    if unloaded then return end
    if not uiOpen then
        CursorGlow.Visible = false
        return
    end
    local m = UserInputService:GetMouseLocation()
    CursorGlow.Visible = true
    CursorGlow.Position = UDim2.fromOffset(m.X - 45, m.Y - 45)
end))

addConn(UserInputService.InputBegan:Connect(function(input)
    if unloaded or not uiOpen then return end
    if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
    local p = Window.AbsolutePosition
    local s = Window.AbsoluteSize
    if input.Position.X >= p.X and input.Position.X <= p.X + s.X
        and input.Position.Y >= p.Y and input.Position.Y <= p.Y + s.Y then
        burst(input.Position.X, input.Position.Y)
    end
end))

--============================================================================
-- Notifications
--============================================================================

local ToastHost = new("Frame", {
    Size = UDim2.new(0, 302, 1, -26),
    Position = UDim2.new(1, -322, 0, 13),
    BackgroundTransparency = 1,
    ZIndex = 40,
}, ScreenGui)
new("UIListLayout", {
    Padding = UDim.new(0, 8),
    VerticalAlignment = Enum.VerticalAlignment.Bottom,
    SortOrder = Enum.SortOrder.LayoutOrder,
}, ToastHost)

local toastOrder = 0

local function notify(title, text, kind)
    toastOrder += 1
    local color = Theme.Accent
    if kind == "ok" then color = Theme.Good elseif kind == "warn" then color = Theme.Warn end
    local holder = new("Frame", {
        Size = UDim2.new(1, 0, 0, 62),
        BackgroundTransparency = 1,
        LayoutOrder = toastOrder,
    }, ToastHost)
    local card = new("Frame", {
        Size = UDim2.fromScale(1, 1),
        Position = UDim2.fromOffset(54, 0),
        BackgroundColor3 = Theme.Panel,
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, holder)
    corner(card, 10)
    stroke(card, Theme.Stroke, 1)
    new("Frame", {
        Size = UDim2.new(0, 3, 1, -20),
        Position = UDim2.new(0, 9, 0, 10),
        BackgroundColor3 = color,
        BorderSizePixel = 0,
    }, card)
    new("TextLabel", {
        Size = UDim2.new(1, -36, 0, 16),
        Position = UDim2.fromOffset(20, 9),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = title,
    }, card)
    new("TextLabel", {
        Size = UDim2.new(1, -36, 0, 30),
        Position = UDim2.fromOffset(20, 26),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = Theme.Sub,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        Text = text,
    }, card)
    local bar = new("Frame", {
        Size = UDim2.new(1, -20, 0, 2),
        Position = UDim2.fromOffset(10, 58),
        BackgroundColor3 = color,
        BackgroundTransparency = 0.3,
        BorderSizePixel = 0,
    }, card)
    corner(bar, 1)
    play(card, 0.3, {
        BackgroundTransparency = 0,
        Position = UDim2.fromOffset(0, 0),
    }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    play(bar, 3.1, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)
    task.delay(3.3, function()
        if holder.Parent then
            local t = play(card, 0.26, {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(40, 0),
            }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            t.Completed:Wait()
            holder:Destroy()
        end
    end)
end

--============================================================================
-- Feature logic
--============================================================================

local function getChar() return LocalPlayer.Character end
local function getHum()
    local char = getChar()
    return char and char:FindFirstChildOfClass("Humanoid")
end
local function getHRP()
    local char = getChar()
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function getSpawnCFrame()
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("SpawnLocation") then
            return inst.CFrame + Vector3.new(0, 6, 0)
        end
    end
    return CFrame.new(0, 60, 0)
end

local Handlers = {}

function Handlers.walkSpeed(value)
    local hum = getHum()
    if hum then hum.WalkSpeed = value end
end

function Handlers.jumpPower(value)
    local hum = getHum()
    if hum then
        hum.UseJumpPower = true
        hum.JumpPower = value
    end
end

local flyVel, flyGyro, flyConn

local function stopFly()
    if flyConn then flyConn:Disconnect(); flyConn = nil end
    if flyVel then flyVel:Destroy(); flyVel = nil end
    if flyGyro then flyGyro:Destroy(); flyGyro = nil end
    local hum = getHum()
    if hum then hum.PlatformStand = false end
end

local function startFly()
    stopFly()
    local hum = getHum()
    local hrp = getHRP()
    if not hum or not hrp then
        notify("Fly", "No character loaded yet.", "warn")
        return
    end
    hum.PlatformStand = true
    flyVel = new("BodyVelocity", {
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
    flyConn = RunService.RenderStepped:Connect(function()
        if not hrp.Parent then
            stopFly()
            return
        end
        if not flyVel or not flyGyro then return end
        local camera = Workspace.CurrentCamera
        if not camera then return end
        local dir = Vector3.new(0, 0, 0)
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
        if dir.Magnitude > 0 then
            flyVel.Velocity = dir.Unit * State.flySpeed
        else
            flyVel.Velocity = Vector3.new(0, 0, 0)
        end
        flyGyro.CFrame = camera.CFrame
    end)
end

function Handlers.fly(value)
    if value then startFly() else stopFly() end
end

function Handlers.flySpeed() end
function Handlers.blur() end
function Handlers.uiScale() end
function Handlers.antiVoid() end
function Handlers.slapAura() end
function Handlers.auraRange() end
function Handlers.autoSlap() end
function Handlers.infiniteJump() end
function Handlers.antiAfk() end

local EspTags = {}

local function clearEsp()
    for _, tag in pairs(EspTags) do
        if tag.highlight then tag.highlight:Destroy() end
        if tag.billboard then tag.billboard:Destroy() end
    end
    EspTags = {}
end

local function refreshEsp()
    local seen = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local char = player.Character
            if char then
                local tag = EspTags[player]
                local stale = not tag or tag.char ~= char
                    or (tag.highlight and not tag.highlight.Parent)
                    or (tag.billboard and not tag.billboard.Parent)
                if stale then
                    if tag then
                        if tag.highlight then tag.highlight:Destroy() end
                        if tag.billboard then tag.billboard:Destroy() end
                    end
                    local highlight = new("Highlight", {
                        Name = "NovaxyESP",
                        Adornee = char,
                        FillColor = Theme.Accent,
                        FillTransparency = 0.7,
                        OutlineColor = Theme.Accent,
                        OutlineTransparency = 0.1,
                        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
                    }, char)
                    local billboard
                    local head = char:FindFirstChild("Head")
                    if head then
                        billboard = new("BillboardGui", {
                            Name = "NovaxyESPName",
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
                            TextColor3 = Theme.Accent,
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
    end
    for player, tag in pairs(EspTags) do
        if not seen[player] then
            if tag.highlight then tag.highlight:Destroy() end
            if tag.billboard then tag.billboard:Destroy() end
            EspTags[player] = nil
        end
    end
end

function Handlers.esp(value)
    if not value then clearEsp() else refreshEsp() end
end

local slapRemoteCache

local function resolveSlapRemote()
    if slapRemoteCache and slapRemoteCache.Parent then
        return slapRemoteCache
    end
    slapRemoteCache = nil
    local fuzzy
    for _, inst in ipairs(ReplicatedStorage:GetDescendants()) do
        if inst:IsA("RemoteEvent") then
            local name = string.lower(inst.Name)
            if name == "slap" then
                slapRemoteCache = inst
                return inst
            end
            if not fuzzy and string.find(name, "slap", 1, true) then
                fuzzy = inst
            end
        end
    end
    slapRemoteCache = fuzzy
    return slapRemoteCache
end

local function fireSlap(target)
    local remote = resolveSlapRemote()
    if not remote then return false end
    local arg
    if SLAP_TARGET_MODE == "Character" then
        arg = target.player.Character
    elseif SLAP_TARGET_MODE == "Head" then
        arg = target.hrp.Parent:FindFirstChild("Head") or target.hrp
    else
        arg = target.hrp
    end
    if not arg then return false end
    return pcall(function() remote:FireServer(arg) end)
end

local function playersInRange(range)
    local myHrp = getHRP()
    if not myHrp then return {} end
    local list = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local char = player.Character
            local hrp = char and char:FindFirstChild("HumanoidRootPart")
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hrp and hum and hum.Health > 0 then
                local distance = (hrp.Position - myHrp.Position).Magnitude
                if distance <= range then
                    table.insert(list, { player = player, hrp = hrp, hum = hum, distance = distance })
                end
            end
        end
    end
    table.sort(list, function(a, b) return a.distance < b.distance end)
    return list
end

local savedCollisions = {}

local function restoreCollisions()
    for part, value in pairs(savedCollisions) do
        if part.Parent then part.CanCollide = value end
    end
    savedCollisions = {}
end

function Handlers.noclip(value)
    if not value then restoreCollisions() end
end

local savedLighting

local function applyFullbright(value)
    if value then
        if not savedLighting then
            savedLighting = {
                Ambient = Lighting.Ambient,
                OutdoorAmbient = Lighting.OutdoorAmbient,
                Brightness = Lighting.Brightness,
                FogEnd = Lighting.FogEnd,
                GlobalShadows = Lighting.GlobalShadows,
            }
        end
        Lighting.Ambient = Color3.new(1, 1, 1)
        Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
        Lighting.Brightness = 2
        Lighting.FogEnd = 1e6
        Lighting.GlobalShadows = false
    elseif savedLighting then
        Lighting.Ambient = savedLighting.Ambient
        Lighting.OutdoorAmbient = savedLighting.OutdoorAmbient
        Lighting.Brightness = savedLighting.Brightness
        Lighting.FogEnd = savedLighting.FogEnd
        Lighting.GlobalShadows = savedLighting.GlobalShadows
        savedLighting = nil
    end
end

function Handlers.fullbright(value)
    applyFullbright(value)
end

local BlurEffect = new("BlurEffect", { Size = 0, Enabled = false }, Lighting)

local function setBlur(on)
    if on and State.blur then
        BlurEffect.Enabled = true
        play(BlurEffect, 0.35, { Size = 16 })
    else
        local t = play(BlurEffect, 0.25, { Size = 0 })
        t.Completed:Connect(function()
            if BlurEffect.Parent and BlurEffect.Size < 0.2 then
                BlurEffect.Enabled = false
            end
        end)
    end
end

function Handlers.blur(value)
    if uiOpen then setBlur(value) end
end

addConn(LocalPlayer.CharacterAdded:Connect(function(char)
    char:WaitForChild("Humanoid", 5)
    task.wait(0.4)
    pcall(Handlers.walkSpeed, State.walkSpeed)
    pcall(Handlers.jumpPower, State.jumpPower)
    if State.fly then
        task.wait(0.3)
        pcall(startFly)
    end
end))

--============================================================================
-- Components
--============================================================================

local StateWatchers = {}

local function watchState(key, fn)
    StateWatchers[key] = StateWatchers[key] or {}
    table.insert(StateWatchers[key], fn)
end

local function setState(key, value, fireHandler)
    State[key] = value
    for _, fn in ipairs(StateWatchers[key] or {}) do
        pcall(fn, value)
    end
    if fireHandler and Handlers[key] then
        pcall(Handlers[key], value)
    end
end

local SearchEntries = {}
local SearchGroups = {}
local groupOrder = 0
local rowOrder = 0
local capturing = false

local function pressable(button, scale)
    local uiScale = new("UIScale", { Scale = 1 }, button)
    button.MouseButton1Down:Connect(function(input)
        play(uiScale, 0.12, { Scale = scale or 0.95 })
        ripple(button, input)
    end)
    local function release()
        play(uiScale, 0.3, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    end
    button.MouseButton1Up:Connect(release)
    button.MouseLeave:Connect(release)
end

local function addSearchRow(row, label, group)
    if group then
        table.insert(group.entries, { row = row, label = label })
    end
    new("Frame", {
        Size = UDim2.new(1, -28, 0, 1),
        Position = UDim2.new(0, 14, 1, -1),
        BackgroundColor3 = Theme.Stroke,
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
    }, row)
end

local function beginGroup(page, title, category)
    groupOrder += 1
    local group = { entries = {}, category = category or "All" }
    local wrap = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = groupOrder,
    }, page)
    new("UIListLayout", {
        Padding = UDim.new(0, 7),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, wrap)
    new("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = Theme.Dim,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = string.upper(title),
        LayoutOrder = 1,
    }, wrap)
    local card = new("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        LayoutOrder = 2,
    }, wrap)
    corner(card, 12)
    stroke(card, Theme.Stroke, 1)
    new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, card)
    group.wrap = wrap
    group.card = card
    table.insert(SearchGroups, group)
    return group
end

local function addRow(card, height)
    rowOrder += 1
    local row = new("Frame", {
        Size = UDim2.new(1, 0, 0, height),
        BackgroundTransparency = 1,
        LayoutOrder = rowOrder,
        ClipsDescendants = true,
    }, card)
    local hover = new("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = Theme.Panel2,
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
    return row
end

local function makeSwitch(key, parent, position)
    local switch = new("Frame", {
        Size = UDim2.fromOffset(42, 24),
        Position = position or UDim2.new(1, -56, 0.5, -12),
        BackgroundColor3 = State[key] and Theme.Accent or Theme.Track,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, parent)
    corner(switch, 12)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(18, 18),
        Position = State[key] and UDim2.new(0, 21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
        BackgroundColor3 = Theme.Text,
        BorderSizePixel = 0,
        ZIndex = 4,
    }, switch)
    corner(knob, 9)
    local hit = new("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        ZIndex = 5,
    }, switch)

    local function render(value)
        play(switch, 0.25, { BackgroundColor3 = value and Theme.Accent or Theme.Track })
        play(knob, 0.32, {
            Position = value and UDim2.new(0, 21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9),
        }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    end
    watchState(key, render)

    hit.MouseButton1Click:Connect(function()
        local value = not State[key]
        setState(key, value, true)
        local ring = new("Frame", {
            Size = UDim2.fromOffset(18, 18),
            Position = knob.Position,
            BackgroundTransparency = 1,
            ZIndex = 3,
        }, switch)
        corner(ring, 9)
        local rs = stroke(ring, Theme.Accent, 2, 0)
        play(ring, 0.5, { Size = UDim2.fromOffset(48, 48) })
        play(rs, 0.5, { Transparency = 1 })
        task.delay(0.5, function() ring:Destroy() end)
    end)
    return switch
end

local function addToggle(card, group, opts)
    local row = addRow(card, 48)
    new("TextLabel", {
        Size = UDim2.new(1, -96, 0, 16),
        Position = UDim2.fromOffset(14, 8),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = opts.label,
        ZIndex = 2,
    }, row)
    new("TextLabel", {
        Size = UDim2.new(1, -96, 0, 14),
        Position = UDim2.fromOffset(14, 25),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextColor3 = Theme.Sub,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = opts.desc or "",
        ZIndex = 2,
    }, row)
    makeSwitch(opts.key, row)
    addSearchRow(row, opts.label, group)
    return row
end

local function addSlider(card, group, opts)
    local row = addRow(card, 56)
    new("TextLabel", {
        Size = UDim2.new(1, -140, 0, 16),
        Position = UDim2.fromOffset(14, 8),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = opts.label,
        ZIndex = 2,
    }, row)
    local valueLabel = new("TextLabel", {
        Size = UDim2.fromOffset(64, 16),
        Position = UDim2.new(1, -14, 0, 8),
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Theme.Accent,
        TextXAlignment = Enum.TextXAlignment.Right,
        Text = (opts.format and opts.format(State[opts.key])) or fmtNum(State[opts.key]),
        ZIndex = 2,
    }, row)
    local track = new("Frame", {
        Size = UDim2.new(1, -28, 0, 6),
        Position = UDim2.fromOffset(14, 34),
        BackgroundColor3 = Theme.Track,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, row)
    corner(track, 3)
    local fill = new("Frame", {
        Size = UDim2.new(0, 0, 1, 0),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, track)
    corner(fill, 3)
    new("UIGradient", {
        Color = ColorSequence.new(Theme.Accent, Theme.Deep),
    }, fill)
    local knob = new("Frame", {
        Size = UDim2.fromOffset(14, 14),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, 0, 0.5, 0),
        BackgroundColor3 = Theme.Text,
        BorderSizePixel = 0,
        ZIndex = 3,
    }, track)
    corner(knob, 7)
    local knobScale = new("UIScale", { Scale = 1 }, knob)
    local knobStroke = stroke(knob, Theme.Accent, 2, 0.2)

    local function apply(value, fire)
        value = math.clamp(value, opts.min, opts.max)
        if opts.step then
            value = math.floor(value / opts.step + 0.5) * opts.step
        end
        setState(opts.key, value, false)
        local alpha = (value - opts.min) / (opts.max - opts.min)
        fill.Size = UDim2.new(alpha, 0, 1, 0)
        knob.Position = UDim2.new(alpha, 0, 0.5, 0)
        valueLabel.Text = (opts.format and opts.format(value)) or fmtNum(value)
        if fire and opts.onChanged then pcall(opts.onChanged, value) end
    end

    apply(State[opts.key], false)

    local dragging = false
    local function update(input)
        if not track.Parent then return end
        local relative = math.clamp(
            (input.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1),
            0, 1
        )
        apply(opts.min + relative * (opts.max - opts.min), true)
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            play(knobScale, 0.18, { Scale = 1.45 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            play(knobStroke, 0.18, { Transparency = 0 })
            update(input)
        end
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
            play(knobScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
            play(knobStroke, 0.25, { Transparency = 0.2 })
        end
    end))

    addSearchRow(row, opts.label, group)
    return row
end

local function addButton(card, group, opts)
    local row = addRow(card, 52)
    local button = new("TextButton", {
        Size = UDim2.new(1, -28, 0, 34),
        Position = UDim2.fromOffset(14, 9),
        BackgroundColor3 = opts.color or Theme.Deep,
        AutoButtonColor = false,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Theme.Text,
        Text = opts.label,
        ZIndex = 2,
        ClipsDescendants = true,
    }, row)
    corner(button, 9)
    local base = button.BackgroundColor3
    button.MouseEnter:Connect(function()
        play(button, 0.16, { BackgroundColor3 = opts.hover or Theme.Accent })
    end)
    button.MouseLeave:Connect(function()
        play(button, 0.2, { BackgroundColor3 = base })
    end)
    button.MouseButton1Down:Connect(function(input) ripple(button, input) end)
    button.MouseButton1Click:Connect(function()
        if opts.onClick then pcall(opts.onClick) end
    end)
    addSearchRow(row, opts.label, group)
    return button
end

--============================================================================
-- Page: Home
--============================================================================

local HomePage = makePage("Home")

local Hero = new("Frame", {
    Size = UDim2.fromOffset(562, 132),
    BackgroundColor3 = Theme.Deep,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, HomePage)
corner(Hero, 14)
local HeroGradient = new("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(122, 62, 235)),
        ColorSequenceKeypoint.new(0.55, Color3.fromRGB(52, 22, 96)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 12, 34)),
    }),
    Rotation = 22,
}, Hero)
local HeroOrb = new("Frame", {
    Size = UDim2.fromOffset(240, 240),
    Position = UDim2.fromOffset(420, -70),
    BackgroundColor3 = Theme.Accent,
    BackgroundTransparency = 0.76,
    BorderSizePixel = 0,
}, Hero)
corner(HeroOrb, 120)

new("TextLabel", {
    Size = UDim2.new(1, -40, 0, 40),
    Position = UDim2.fromOffset(22, 16),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 30,
    TextColor3 = Theme.Text,
    TextXAlignment = Enum.TextXAlignment.Left,
    RichText = true,
    Text = 'Novaxy<font color="#c9a2ff">Hub</font>',
}, Hero)
new("TextLabel", {
    Size = UDim2.new(0, 340, 0, 16),
    Position = UDim2.fromOffset(22, 54),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextColor3 = Color3.fromRGB(228, 216, 246),
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "One hub, every script, zero friction.",
}, Hero)

local function heroChip(x, label, accent)
    local chip = new("Frame", {
        Size = UDim2.fromOffset(84, 30),
        Position = UDim2.fromOffset(x, 80),
        BackgroundColor3 = Color3.fromRGB(10, 8, 18),
        BackgroundTransparency = 0.55,
        BorderSizePixel = 0,
    }, Hero)
    corner(chip, 7)
    stroke(chip, accent, 1, 0.65)
    new("TextLabel", {
        Size = UDim2.new(1, -12, 0, 11),
        Position = UDim2.fromOffset(8, 4),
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
        TextColor3 = accent,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = "--",
    }, chip)
    return value
end

local statValues = {
    players = heroChip(22, "PLAYERS", Theme.Text),
    fps = heroChip(114, "FPS", Theme.Cyan),
    ping = heroChip(206, "PING", Theme.Pink),
}

local HeroButton = new("TextButton", {
    Size = UDim2.fromOffset(130, 32),
    Position = UDim2.new(1, -152, 0, 84),
    BackgroundColor3 = Theme.Text,
    AutoButtonColor = false,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextColor3 = Theme.Deep,
    Text = "Open Scripts",
    ClipsDescendants = true,
}, Hero)
corner(HeroButton, 8)
HeroButton.MouseEnter:Connect(function() play(HeroButton, 0.16, { BackgroundColor3 = Color3.fromRGB(235, 228, 250) }) end)
HeroButton.MouseLeave:Connect(function() play(HeroButton, 0.2, { BackgroundColor3 = Theme.Text }) end)
pressable(HeroButton, 0.94)
HeroButton.MouseButton1Click:Connect(function() switchPage("Scripts") end)

local QuickRow = new("Frame", {
    Size = UDim2.fromOffset(562, 84),
    Position = UDim2.fromOffset(0, 144),
    BackgroundTransparency = 1,
}, HomePage)

local quickActions = {
    { key = "fly", title = "Fly", desc = "WASD movement", accent = Theme.Accent },
    { key = "esp", title = "Player ESP", desc = "See through walls", accent = Theme.Cyan },
    { key = "antiVoid", title = "Anti-Void", desc = "No more falling", accent = Theme.Pink },
}

for index, action in ipairs(quickActions) do
    local x = (index - 1) * 191
    local card = new("Frame", {
        Size = UDim2.fromOffset(180, 84),
        Position = UDim2.fromOffset(x, 0),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, QuickRow)
    corner(card, 11)
    local cardStroke = stroke(card, Theme.Stroke, 1)
    new("Frame", {
        Size = UDim2.fromOffset(3, 20),
        Position = UDim2.fromOffset(12, 12),
        BackgroundColor3 = action.accent,
        BorderSizePixel = 0,
    }, card)
    corner(card:FindFirstChildOfClass("Frame"), 2)
    new("TextLabel", {
        Size = UDim2.new(1, -70, 0, 16),
        Position = UDim2.fromOffset(22, 11),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = action.title,
    }, card)
    new("TextLabel", {
        Size = UDim2.new(1, -24, 0, 14),
        Position = UDim2.fromOffset(12, 32),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextColor3 = Theme.Dim,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = action.desc,
    }, card)
    makeSwitch(action.key, card, UDim2.new(1, -56, 0, 12))
    card.MouseEnter:Connect(function()
        play(cardStroke, 0.18, { Color = action.accent, Transparency = 0.45 })
        play(card, 0.18, { BackgroundColor3 = Theme.Panel2 })
    end)
    card.MouseLeave:Connect(function()
        play(cardStroke, 0.22, { Color = Theme.Stroke, Transparency = 0 })
        play(card, 0.22, { BackgroundColor3 = Theme.Panel })
    end)
end

new("TextLabel", {
    Size = UDim2.fromOffset(300, 16),
    Position = UDim2.fromOffset(0, 238),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextColor3 = Theme.Text,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Featured Scripts",
}, HomePage)

local ViewAll = new("TextButton", {
    Size = UDim2.fromOffset(72, 16),
    Position = UDim2.fromOffset(490, 238),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamMedium,
    TextSize = 10,
    TextColor3 = Theme.Accent,
    TextXAlignment = Enum.TextXAlignment.Right,
    Text = "View All",
}, HomePage)
ViewAll.MouseButton1Click:Connect(function() switchPage("Scripts") end)

local function buildFeatured(x, title, tagA, tagB, accent, monogram)
    local baseY = 262
    local card = new("Frame", {
        Size = UDim2.fromOffset(180, 96),
        Position = UDim2.fromOffset(x, baseY),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, HomePage)
    corner(card, 11)
    local cardStroke = stroke(card, Theme.Stroke, 1)
    card.MouseEnter:Connect(function()
        play(card, 0.2, { Position = UDim2.fromOffset(x, baseY - 3) })
        play(cardStroke, 0.2, { Color = accent, Transparency = 0.4 })
    end)
    card.MouseLeave:Connect(function()
        play(card, 0.24, { Position = UDim2.fromOffset(x, baseY) })
        play(cardStroke, 0.24, { Color = Theme.Stroke, Transparency = 0 })
    end)

    local icon = new("Frame", {
        Size = UDim2.fromOffset(38, 38),
        Position = UDim2.fromOffset(10, 10),
        BackgroundColor3 = accent,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, card)
    corner(icon, 9)
    new("UIGradient", {
        Color = ColorSequence.new(accent, Color3.fromRGB(26, 16, 44)),
        Rotation = 35,
    }, icon)
    new("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = Theme.Text,
        Text = monogram,
    }, icon)

    new("TextLabel", {
        Size = UDim2.new(1, -60, 0, 16),
        Position = UDim2.fromOffset(56, 9),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Text = title,
    }, card)

    local function pill(px, text, color)
        local p = new("Frame", {
            Size = UDim2.fromOffset(46, 12),
            Position = UDim2.fromOffset(px, 28),
            BackgroundColor3 = color,
            BackgroundTransparency = 0.84,
            BorderSizePixel = 0,
        }, card)
        corner(p, 4)
        new("TextLabel", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium,
            TextSize = 7,
            TextColor3 = color,
            Text = text,
        }, p)
    end
    pill(56, tagA, accent)
    pill(106, tagB, Theme.Good)

    local run = new("TextButton", {
        Size = UDim2.new(1, -20, 0, 24),
        Position = UDim2.fromOffset(10, 62),
        BackgroundColor3 = Theme.Deep,
        AutoButtonColor = false,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextColor3 = Theme.Text,
        Text = "Run",
        ClipsDescendants = true,
    }, card)
    corner(run, 6)
    run.MouseEnter:Connect(function() play(run, 0.16, { BackgroundColor3 = accent }) end)
    run.MouseLeave:Connect(function() play(run, 0.2, { BackgroundColor3 = Theme.Deep }) end)
    run.MouseButton1Down:Connect(function(input) ripple(run, input) end)
    run.MouseButton1Click:Connect(function() switchPage("Scripts") end)
end

buildFeatured(0, "Slap Aura", "COMBAT", "NEW", Color3.fromRGB(150, 66, 235), "SA")
buildFeatured(191, "Fly & Speed", "MOVE", "TOP", Color3.fromRGB(58, 96, 225), "FS")
buildFeatured(382, "Teleports", "MAP", "TOP", Color3.fromRGB(220, 72, 168), "TP")

--============================================================================
-- Page: Scripts
--============================================================================

local ScriptsPage = makePage("Scripts")

local ChipRow = new("Frame", {
    Size = UDim2.new(1, 0, 0, 28),
    BackgroundTransparency = 1,
}, ScriptsPage)
new("UIListLayout", {
    FillDirection = Enum.FillDirection.Horizontal,
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, ChipRow)

local Chips = {}
local currentChip = "All"
local ChipOrder = { "All", "Movement", "Combat", "Visuals", "Utility", "Teleports" }
local ScriptsInner

local function applyFilters()
    local query = string.lower(SearchBox.Text)
    for _, group in ipairs(SearchGroups) do
        if group.wrap.Parent == ScriptsInner then
            local chipMatch = (currentChip == "All") or (group.category == currentChip)
            if #group.entries == 0 then
                local catMatch = query == ""
                    or string.find(string.lower(group.category), query, 1, true) ~= nil
                group.wrap.Visible = chipMatch and catMatch
            else
                local any = false
                for _, entry in ipairs(group.entries) do
                    local textMatch = query == ""
                        or string.find(string.lower(entry.label), query, 1, true) ~= nil
                    local show = chipMatch and textMatch
                    entry.row.Visible = show
                    if show then any = true end
                end
                group.wrap.Visible = any
            end
        end
    end
end

for index, chipName in ipairs(ChipOrder) do
    local chip = new("TextButton", {
        Size = UDim2.fromOffset(0, 28),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = chipName == "All" and Theme.Deep or Theme.Panel,
        BackgroundTransparency = chipName == "All" and 0.35 or 0.15,
        AutoButtonColor = false,
        Font = Enum.Font.GothamMedium,
        TextSize = 10,
        TextColor3 = chipName == "All" and Theme.Text or Theme.Sub,
        Text = "  " .. chipName .. "  ",
        LayoutOrder = index,
        ClipsDescendants = true,
    }, ChipRow)
    corner(chip, 8)
    local chipStroke = stroke(chip, chipName == "All" and Theme.Accent or Theme.Stroke, 1, chipName == "All" and 0.5 or 0.3)
    chip.MouseButton1Click:Connect(function()
        currentChip = chipName
        for name, entry in pairs(Chips) do
            local active = (name == chipName)
            play(entry.button, 0.18, {
                BackgroundColor3 = active and Theme.Deep or Theme.Panel,
                BackgroundTransparency = active and 0.35 or 0.15,
                TextColor3 = active and Theme.Text or Theme.Sub,
            })
            play(entry.stroke, 0.18, {
                Color = active and Theme.Accent or Theme.Stroke,
                Transparency = active and 0.5 or 0.3,
            })
        end
        applyFilters()
    end)
    Chips[chipName] = { button = chip, stroke = chipStroke }
end

local ScriptsScroll = new("ScrollingFrame", {
    Size = UDim2.new(1, 0, 1, -36),
    Position = UDim2.fromOffset(0, 36),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Accent,
    ScrollBarImageTransparency = 0.4,
    ClipsDescendants = true,
}, ScriptsPage)
ScriptsInner = new("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
}, ScriptsScroll)
new("UIListLayout", {
    Padding = UDim.new(0, 10),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, ScriptsInner)

local movementGroup = beginGroup(ScriptsInner, "Movement", "Movement")
addSlider(movementGroup.card, movementGroup, {
    label = "Walk Speed", key = "walkSpeed", min = 16, max = 250, step = 1,
    onChanged = Handlers.walkSpeed,
})
addSlider(movementGroup.card, movementGroup, {
    label = "Jump Power", key = "jumpPower", min = 50, max = 300, step = 1,
    onChanged = Handlers.jumpPower,
})
addToggle(movementGroup.card, movementGroup, {
    label = "Infinite Jump", key = "infiniteJump",
    desc = "Jumps mid-air without touching the ground.",
})
addToggle(movementGroup.card, movementGroup, {
    label = "Fly", key = "fly", desc = "WASD to move, Space up, Ctrl down.",
})
addSlider(movementGroup.card, movementGroup, {
    label = "Fly Speed", key = "flySpeed", min = 20, max = 200, step = 1,
})

local combatGroup = beginGroup(ScriptsInner, "Combat", "Combat")
addToggle(combatGroup.card, combatGroup, {
    label = "Slap Aura", key = "slapAura",
    desc = "Pings the slap remote at everyone in range.",
})
addSlider(combatGroup.card, combatGroup, {
    label = "Aura Range", key = "auraRange", min = 5, max = 60, step = 1,
})
addToggle(combatGroup.card, combatGroup, {
    label = "Auto Slap", key = "autoSlap",
    desc = "Hits the nearest player in range.",
})
addButton(combatGroup.card, combatGroup, {
    label = "Slap Everyone",
    onClick = function()
        local targets = playersInRange(500)
        if #targets == 0 then
            notify("Combat", "No players in range.", "warn")
            return
        end
        for _, target in ipairs(targets) do
            fireSlap(target)
        end
        notify("Combat", "Slapped " .. #targets .. " player(s).", "ok")
    end,
})

local visualGroup = beginGroup(ScriptsInner, "Visuals", "Visuals")
addToggle(visualGroup.card, visualGroup, {
    label = "Player ESP", key = "esp",
    desc = "Highlights players with names through walls.",
})
addToggle(visualGroup.card, visualGroup, {
    label = "Fullbright", key = "fullbright",
    desc = "Removes fog and lifts ambient light.",
})

local utilityGroup = beginGroup(ScriptsInner, "Utility", "Utility")
addToggle(utilityGroup.card, utilityGroup, {
    label = "Anti-Void", key = "antiVoid",
    desc = "Pulls you back when you fall off the map.",
})
addToggle(utilityGroup.card, utilityGroup, {
    label = "Noclip", key = "noclip", desc = "Passes through walls.",
})
addToggle(utilityGroup.card, utilityGroup, {
    label = "Anti-AFK", key = "antiAfk", desc = "Blocks the idle kick.",
})
addButton(utilityGroup.card, utilityGroup, {
    label = "Rejoin",
    onClick = function()
        TeleportService:Teleport(game.PlaceId, LocalPlayer)
    end,
})
addButton(utilityGroup.card, utilityGroup, {
    label = "Server Hop",
    onClick = function()
        local requestFn = (syn and syn.request) or http_request or (http and http.request) or request
        if not requestFn then
            notify("Server Hop", "Executor has no HTTP request support.", "warn")
            return
        end
        local url = string.format(
            "https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100",
            game.PlaceId
        )
        local ok, response = pcall(function()
            return requestFn({ Url = url, Method = "GET" })
        end)
        if not ok or not response or not response.Body then
            notify("Server Hop", "Server list request failed.", "warn")
            return
        end
        local okJson, data = pcall(function() return HttpService:JSONDecode(response.Body) end)
        if not okJson or not data or not data.data or #data.data == 0 then
            notify("Server Hop", "No public servers found.", "warn")
            return
        end
        local pick = data.data[math.random(1, #data.data)]
        if not pick.id or pick.id == game.JobId then
            notify("Server Hop", "Try again in a moment.", "warn")
            return
        end
        TeleportService:TeleportToPlaceInstance(game.PlaceId, pick.id, LocalPlayer)
    end,
})

local function findAnchor(keyword)
    for _, inst in ipairs(Workspace:GetDescendants()) do
        if inst:IsA("BasePart") and string.find(string.lower(inst.Name), keyword, 1, true) then
            return inst
        end
    end
    return nil
end

local function teleportTo(keyword)
    local part = findAnchor(string.lower(keyword))
    local hrp = getHRP()
    if not hrp then
        notify("Teleport", "No character loaded.", "warn")
        return
    end
    if not part then
        notify("Teleport", keyword .. " not found on this map.", "warn")
        return
    end
    hrp.CFrame = part.CFrame + Vector3.new(0, 8, 0)
    hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
    notify("Teleport", "Moved to " .. keyword .. ".", "ok")
end

local TeleportSpots = {
    { label = "Slapple Island", keyword = "slapple" },
    { label = "Cannon Island", keyword = "cannon" },
    { label = "The Plate", keyword = "plate" },
    { label = "Brazil", keyword = "brazil" },
    { label = "Spawn", keyword = "spawn" },
    { label = "Random Spot", keyword = "" },
}

local teleportRows = math.ceil(#TeleportSpots / 2)
local gridHeight = teleportRows * 36 + (teleportRows - 1) * 8
local teleportGroupHeight = 20 + 7 + gridHeight + 22

local TeleportWrap = new("Frame", {
    Size = UDim2.new(1, 0, 0, teleportGroupHeight),
    BackgroundTransparency = 1,
    LayoutOrder = 99,
}, ScriptsInner)
new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 18),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    TextColor3 = Theme.Dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "TELEPORTS",
}, TeleportWrap)
local TeleportCard = new("Frame", {
    Size = UDim2.new(1, 0, 0, gridHeight + 20),
    Position = UDim2.fromOffset(0, 27),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
}, TeleportWrap)
corner(TeleportCard, 12)
stroke(TeleportCard, Theme.Stroke, 1)
new("UIPadding", {
    PaddingTop = UDim.new(0, 10),
    PaddingBottom = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 10),
    PaddingRight = UDim.new(0, 10),
}, TeleportCard)
local TeleportGrid = new("Frame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
}, TeleportCard)
new("UIGridLayout", {
    CellSize = UDim2.new(0.5, -4, 0, 36),
    CellPadding = UDim2.new(0, 8, 0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, TeleportGrid)

for index, spot in ipairs(TeleportSpots) do
    local button = new("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Theme.Panel2,
        AutoButtonColor = false,
        Font = Enum.Font.GothamMedium,
        TextSize = 11,
        TextColor3 = Theme.Text,
        Text = spot.label,
        LayoutOrder = index,
        ClipsDescendants = true,
    }, TeleportGrid)
    corner(button, 8)
    button.MouseEnter:Connect(function()
        play(button, 0.16, { BackgroundColor3 = Theme.Deep })
    end)
    button.MouseLeave:Connect(function()
        play(button, 0.2, { BackgroundColor3 = Theme.Panel2 })
    end)
    button.MouseButton1Down:Connect(function(input) ripple(button, input) end)
    button.MouseButton1Click:Connect(function()
        if spot.keyword == "" then
            local candidates = {}
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    table.insert(candidates, player)
                end
            end
            if #candidates == 0 then
                notify("Teleport", "No other players to anchor on.", "warn")
                return
            end
            local pick = candidates[math.random(1, #candidates)]
            local hrp = getHRP()
            local targetHrp = pick.Character and pick.Character:FindFirstChild("HumanoidRootPart")
            if hrp and targetHrp then
                hrp.CFrame = targetHrp.CFrame + Vector3.new(0, 3, 0) * -2
                hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                notify("Teleport", "Moved near " .. pick.Name .. ".", "ok")
            end
        else
            teleportTo(spot.keyword)
        end
    end)
end

local teleportGroup = { entries = {}, category = "Teleports", wrap = TeleportWrap }
table.insert(SearchGroups, teleportGroup)

SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
    local text = SearchBox.Text
    if text ~= "" and currentPage ~= "Scripts" then
        switchPage("Scripts")
    end
    applyFilters()
end)

SearchBox.Focused:Connect(function()
    play(SearchStroke, 0.18, { Color = Theme.Accent, Transparency = 0 })
    play(SearchWrap, 0.18, { BackgroundColor3 = Theme.Panel2 })
    SearchHint.Visible = false
end)
SearchBox.FocusLost:Connect(function()
    play(SearchStroke, 0.2, { Color = Theme.Stroke, Transparency = 0 })
    play(SearchWrap, 0.2, { BackgroundColor3 = Theme.Panel })
    SearchHint.Visible = true
end)

--============================================================================
-- Page: Games
--============================================================================

local GamesPage = makePage("Games")

local GameCard = new("Frame", {
    Size = UDim2.new(1, 0, 0, 148),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, GamesPage)
corner(GameCard, 13)
local GameStroke = stroke(GameCard, Theme.Stroke, 1)
GameCard.MouseEnter:Connect(function()
    play(GameStroke, 0.2, { Color = Theme.Accent, Transparency = 0.4 })
end)
GameCard.MouseLeave:Connect(function()
    play(GameStroke, 0.24, { Color = Theme.Stroke, Transparency = 0 })
end)

local GameHead = new("Frame", {
    Size = UDim2.fromOffset(112, 112),
    Position = UDim2.fromOffset(16, 16),
    BackgroundColor3 = Theme.Deep,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, GameCard)
corner(GameHead, 12)
new("UIGradient", {
    Color = ColorSequence.new(Theme.Accent, Color3.fromRGB(38, 12, 72)),
    Rotation = 30,
}, GameHead)
new("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 28,
    TextColor3 = Theme.Text,
    Text = "SB",
}, GameHead)

new("TextLabel", {
    Size = UDim2.new(1, -180, 0, 20),
    Position = UDim2.fromOffset(146, 18),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 17,
    TextColor3 = Theme.Text,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Slap Battles",
}, GameCard)
new("TextLabel", {
    Size = UDim2.new(1, -180, 0, 32),
    Position = UDim2.fromOffset(146, 42),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextColor3 = Theme.Sub,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true,
    Text = "Fifteen features: movement, combat, visuals, utility and island teleports.",
}, GameCard)

local GameTag = new("Frame", {
    Size = UDim2.fromOffset(92, 18),
    Position = UDim2.fromOffset(146, 80),
    BackgroundColor3 = Theme.Good,
    BackgroundTransparency = 0.84,
    BorderSizePixel = 0,
}, GameCard)
corner(GameTag, 5)
new("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextColor3 = Theme.Good,
    Text = "SUPPORTED",
}, GameTag)

local PlayButton = new("TextButton", {
    Size = UDim2.fromOffset(104, 32),
    Position = UDim2.fromOffset(146, 106),
    BackgroundColor3 = Theme.Deep,
    AutoButtonColor = false,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextColor3 = Theme.Text,
    Text = "Play",
    ClipsDescendants = true,
}, GameCard)
corner(PlayButton, 8)
PlayButton.MouseEnter:Connect(function() play(PlayButton, 0.16, { BackgroundColor3 = Theme.Accent }) end)
PlayButton.MouseLeave:Connect(function() play(PlayButton, 0.2, { BackgroundColor3 = Theme.Deep }) end)
PlayButton.MouseButton1Down:Connect(function(input) ripple(PlayButton, input) end)
PlayButton.MouseButton1Click:Connect(function()
    pcall(function() TeleportService:Teleport(SLAP_PLACE_ID, LocalPlayer) end)
end)

local OpenScriptsButton = new("TextButton", {
    Size = UDim2.fromOffset(120, 32),
    Position = UDim2.fromOffset(260, 106),
    BackgroundColor3 = Theme.Panel2,
    AutoButtonColor = false,
    Font = Enum.Font.GothamMedium,
    TextSize = 11,
    TextColor3 = Theme.Text,
    Text = "Open Scripts",
    ClipsDescendants = true,
}, GameCard)
corner(OpenScriptsButton, 8)
OpenScriptsButton.MouseEnter:Connect(function()
    play(OpenScriptsButton, 0.16, { BackgroundColor3 = Theme.Deep })
end)
OpenScriptsButton.MouseLeave:Connect(function()
    play(OpenScriptsButton, 0.2, { BackgroundColor3 = Theme.Panel2 })
end)
OpenScriptsButton.MouseButton1Down:Connect(function(input) ripple(OpenScriptsButton, input) end)
OpenScriptsButton.MouseButton1Click:Connect(function() switchPage("Scripts") end)

new("TextLabel", {
    Size = UDim2.new(1, 0, 0, 14),
    Position = UDim2.fromOffset(0, 162),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 10,
    TextColor3 = Theme.Dim,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "1 GAME SUPPORTED",
}, GamesPage)

--============================================================================
-- Page: Premium
--============================================================================

local PremiumPage = makePage("Premium")

local PremiumHero = new("Frame", {
    Size = UDim2.new(1, 0, 0, 148),
    BackgroundColor3 = Theme.Deep,
    BorderSizePixel = 0,
    ClipsDescendants = true,
}, PremiumPage)
corner(PremiumHero, 13)
new("UIGradient", {
    Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(112, 56, 222)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 10, 46)),
    }),
    Rotation = 25,
}, PremiumHero)
local HeroBubble = new("Frame", {
    Size = UDim2.fromOffset(190, 190),
    Position = UDim2.fromOffset(392, -52),
    BackgroundColor3 = Theme.Accent,
    BackgroundTransparency = 0.75,
    BorderSizePixel = 0,
}, PremiumHero)
corner(HeroBubble, 95)

new("TextLabel", {
    Size = UDim2.new(1, -32, 0, 28),
    Position = UDim2.fromOffset(20, 18),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 20,
    TextColor3 = Theme.Text,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "Novaxy Premium",
}, PremiumHero)
new("TextLabel", {
    Size = UDim2.new(1, -220, 0, 40),
    Position = UDim2.fromOffset(20, 52),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 12,
    TextColor3 = Color3.fromRGB(226, 214, 244),
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true,
    Text = "Early access to new game modules, priority updates and synced configs across sessions.",
}, PremiumHero)

local PremiumBadge = new("Frame", {
    Size = UDim2.fromOffset(112, 26),
    Position = UDim2.new(1, -132, 0, 18),
    BackgroundColor3 = Theme.Text,
    BackgroundTransparency = 0.12,
    BorderSizePixel = 0,
}, PremiumHero)
corner(PremiumBadge, 7)
new("TextLabel", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 11,
    TextColor3 = Theme.Deep,
    Text = "Coming soon",
}, PremiumBadge)

local perks = {
    { title = "New modules first", desc = "Games land in Premium before public release.", color = Theme.Accent },
    { title = "Cloud config sync", desc = "Settings follow you across sessions.", color = Theme.Cyan },
    { title = "Custom themes", desc = "Swap accents and window layouts.", color = Theme.Pink },
}

for index, perk in ipairs(perks) do
    local card = new("Frame", {
        Size = UDim2.new(1, 0, 0, 58),
        Position = UDim2.fromOffset(0, 162 + (index - 1) * 66),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
    }, PremiumPage)
    corner(card, 10)
    stroke(card, Theme.Stroke, 1)
    local dot = new("Frame", {
        Size = UDim2.fromOffset(8, 8),
        Position = UDim2.fromOffset(18, 25),
        BackgroundColor3 = perk.color,
        BorderSizePixel = 0,
    }, card)
    corner(dot, 4)
    new("TextLabel", {
        Size = UDim2.new(1, -64, 0, 16),
        Position = UDim2.fromOffset(36, 12),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = perk.title,
    }, card)
    new("TextLabel", {
        Size = UDim2.new(1, -64, 0, 14),
        Position = UDim2.fromOffset(36, 30),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextColor3 = Theme.Sub,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = perk.desc,
    }, card)
end

--============================================================================
-- Page: Settings
--============================================================================

local SettingsPage = makePage("Settings")

local SettingsScroll = new("ScrollingFrame", {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 3,
    ScrollBarImageColor3 = Theme.Accent,
    ScrollBarImageTransparency = 0.4,
}, SettingsPage)
local SettingsInner = new("Frame", {
    Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundTransparency = 1,
}, SettingsScroll)
new("UIListLayout", {
    Padding = UDim.new(0, 10),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, SettingsInner)

local interfaceGroup = beginGroup(SettingsInner, "Interface", "Interface")
local keybindButton = addButton(interfaceGroup.card, interfaceGroup, {
    label = "Toggle Keybind - " .. KeybindName,
    onClick = function()
        notify("Keybind", "Press any key to rebind the toggle.", "info")
        capturing = true
    end,
})
addToggle(interfaceGroup.card, interfaceGroup, {
    label = "Background Blur", key = "blur",
    desc = "Softens the game behind the hub.",
})
addSlider(interfaceGroup.card, interfaceGroup, {
    label = "Interface Scale", key = "uiScale", min = 0.85, max = 1.2, step = 0.05,
    format = function(value) return string.format("%.2f", value) end,
    onChanged = function(value)
        if uiOpen then
            WinScale.Scale = value
        end
    end,
})
addButton(interfaceGroup.card, interfaceGroup, {
    label = "Save Settings",
    onClick = function()
        if not (writefile and isfolder) then
            notify("Config", "Executor has no file API.", "warn")
            return
        end
        local ok = pcall(function()
            if makefolder and not isfolder("NovaxyHub") then
                makefolder("NovaxyHub")
            end
            local data = {}
            for key, value in pairs(State) do
                data[key] = value
            end
            data.keybind = KeybindName
            writefile(CONFIG_FILE, HttpService:JSONEncode(data))
        end)
        if ok then
            notify("Config", "Settings saved.", "ok")
        else
            notify("Config", "Save failed.", "warn")
        end
    end,
})

local sessionGroup = beginGroup(SettingsInner, "Session", "Session")
addButton(sessionGroup.card, sessionGroup, {
    label = "Unload Hub",
    color = Color3.fromRGB(120, 42, 60),
    hover = Color3.fromRGB(165, 52, 76),
    onClick = function() unload() end,
})

local infoGroup = beginGroup(SettingsInner, "About", "About")
local infoRow = addRow(infoGroup.card, 58)
new("TextLabel", {
    Size = UDim2.new(1, -28, 0, 16),
    Position = UDim2.fromOffset(14, 9),
    BackgroundTransparency = 1,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextColor3 = Theme.Text,
    TextXAlignment = Enum.TextXAlignment.Left,
    Text = "NovaxyHub " .. VERSION,
}, infoRow)
new("TextLabel", {
    Size = UDim2.new(1, -28, 0, 28),
    Position = UDim2.fromOffset(14, 28),
    BackgroundTransparency = 1,
    Font = Enum.Font.Gotham,
    TextSize = 11,
    TextColor3 = Theme.Sub,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true,
    Text = "1 game loaded: Slap Battles. Executor required.",
}, infoRow)
addSearchRow(infoRow, "About", infoGroup)

--============================================================================
-- Open / close / pill
--============================================================================

local Pill = new("TextButton", {
    Size = UDim2.fromOffset(160, 44),
    Position = UDim2.new(1, -182, 1, -66),
    BackgroundColor3 = Theme.Panel,
    AutoButtonColor = false,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextColor3 = Theme.Text,
    Text = "NovaxyHub",
    Visible = false,
    ClipsDescendants = true,
    ZIndex = 20,
}, ScreenGui)
corner(Pill, 22)
new("UIPadding", { PaddingLeft = UDim.new(0, 22) }, Pill)
local PillStroke = stroke(Pill, Theme.Accent, 1, 0.5)
local PillScale = new("UIScale", { Scale = 1 }, Pill)
local PillDot = new("Frame", {
    Size = UDim2.fromOffset(8, 8),
    Position = UDim2.fromOffset(18, 18),
    BackgroundColor3 = Theme.Good,
    BorderSizePixel = 0,
}, Pill)
corner(PillDot, 4)

Pill.MouseEnter:Connect(function()
    play(Pill, 0.18, { BackgroundColor3 = Theme.Panel2 })
    play(PillStroke, 0.18, { Transparency = 0.15 })
end)
Pill.MouseLeave:Connect(function()
    play(Pill, 0.22, { BackgroundColor3 = Theme.Panel })
    play(PillStroke, 0.22, { Transparency = 0.5 })
end)
Pill.MouseButton1Down:Connect(function(input) ripple(Pill, input) end)
Pill.MouseButton1Click:Connect(function() openUI() end)

local function baseScale()
    return State.uiScale or 1
end

openUI = function()
    if uiOpen then return end
    uiOpen = true
    collapsed = false
    Body.Visible = true
    Window.Size = UDim2.fromOffset(780, 520)
    Window.Visible = true
    WinScale.Scale = baseScale() * 0.92
    Window.Position = UDim2.new(0.5, 0, 0.5, 18)
    play(WinScale, 0.42, { Scale = baseScale() }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    play(Window, 0.42, { Position = UDim2.new(0.5, 0, 0.5, 0) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    play(WindowStroke, 0.3, { Transparency = 0 })
    setBlur(true)
    Pill.Visible = false
    if currentPage == nil then switchPage("Home") end
end

closeUI = function()
    if not uiOpen then return end
    uiOpen = false
    play(WinScale, 0.22, { Scale = baseScale() * 0.94 }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    play(Window, 0.22, { Position = UDim2.new(0.5, 0, 0.5, 14) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
    setBlur(false)
    task.delay(0.22, function()
        if not uiOpen then Window.Visible = false end
    end)
    Pill.Visible = true
    PillScale.Scale = 0.85
    play(PillScale, 0.32, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

minimizeUI = function()
    collapsed = not collapsed
    if collapsed then
        play(Window, 0.3, { Size = UDim2.fromOffset(780, 58) }, Enum.EasingStyle.Quint, Enum.EasingDirection.InOut)
        task.delay(0.2, function()
            if collapsed then Body.Visible = false end
        end)
    else
        Body.Visible = true
        play(Window, 0.34, { Size = UDim2.fromOffset(780, 520) }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
    end
end

MinimizeButton.MouseEnter:Connect(function()
    play(MinimizeButton, 0.15, { BackgroundColor3 = Theme.Panel2, TextColor3 = Theme.Text })
end)
MinimizeButton.MouseLeave:Connect(function()
    play(MinimizeButton, 0.2, { BackgroundColor3 = Theme.Panel, TextColor3 = Theme.Sub })
end)
MinimizeButton.MouseButton1Down:Connect(function(input)
    play(MinimizeScale, 0.1, { Scale = 0.88 })
    ripple(MinimizeButton, input)
end)
MinimizeButton.MouseButton1Up:Connect(function()
    play(MinimizeScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end)
MinimizeButton.MouseButton1Click:Connect(function() minimizeUI() end)

CloseButton.MouseEnter:Connect(function()
    play(CloseButton, 0.15, { BackgroundColor3 = Color3.fromRGB(160, 48, 70), TextColor3 = Color3.fromRGB(255, 235, 240) })
end)
CloseButton.MouseLeave:Connect(function()
    play(CloseButton, 0.2, { BackgroundColor3 = Theme.Panel, TextColor3 = Theme.Sub })
end)
CloseButton.MouseButton1Down:Connect(function(input)
    play(CloseScale, 0.1, { Scale = 0.88 })
    ripple(CloseButton, input)
end)
CloseButton.MouseButton1Up:Connect(function()
    play(CloseScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end)
CloseButton.MouseButton1Click:Connect(function() closeUI() end)

-- Drag

local draggingWindow = false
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
        if pointOver(input.Position, CloseButton)
            or pointOver(input.Position, MinimizeButton)
            or pointOver(input.Position, SearchWrap) then
            return
        end
        draggingWindow = true
        dragStart = input.Position
        dragOrigin = Window.Position
    end
end)
addConn(UserInputService.InputChanged:Connect(function(input)
    if draggingWindow and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        Window.Position = UDim2.new(
            dragOrigin.X.Scale, dragOrigin.X.Offset + delta.X,
            dragOrigin.Y.Scale, dragOrigin.Y.Offset + delta.Y
        )
    end
end))
addConn(UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        draggingWindow = false
    end
end))

-- Keybind

addConn(UserInputService.InputBegan:Connect(function(input)
    if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
    local focused = UserInputService:GetFocusedTextBox()
    if focused then
        if input.KeyCode == Enum.KeyCode.K and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            SearchBox:ReleaseFocus()
        end
        return
    end
    if capturing then
        capturing = false
        KEYBIND = input.KeyCode
        KeybindName = input.KeyCode.Name
        if keybindButton then
            keybindButton.Text = "Toggle Keybind - " .. KeybindName
        end
        notify("Keybind", "Toggle key set to " .. KeybindName .. ".", "ok")
        return
    end
    if input.KeyCode == Enum.KeyCode.K and UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
        if not uiOpen then openUI() end
        SearchBox:CaptureFocus()
        return
    end
    if input.KeyCode == KEYBIND then
        if uiOpen then closeUI() else openUI() end
    end
end))

--============================================================================
-- Unload
--============================================================================

local function alive()
    return not unloaded and ScreenGui.Parent ~= nil
end

unload = function()
    if unloaded then return end
    unloaded = true
    pcall(stopFly)
    pcall(clearEsp)
    pcall(restoreCollisions)
    pcall(applyFullbright, false)
    State.slapAura = false
    State.autoSlap = false
    State.esp = false
    for _, conn in ipairs(Connections) do
        pcall(function() conn:Disconnect() end)
    end
    table.clear(Connections)
    if BlurEffect and BlurEffect.Parent then BlurEffect:Destroy() end
    ScreenGui:Destroy()
    if env.NovaxyHub then env.NovaxyHub = nil end
end

--============================================================================
-- Loops
--============================================================================

do
    local lastSlap = 0
    task.spawn(function()
        while alive() do
            if State.slapAura or State.autoSlap then
                local targets = playersInRange(State.auraRange)
                if #targets > 0 and tick() - lastSlap >= 0.1 then
                    lastSlap = tick()
                    if State.slapAura then
                        for _, target in ipairs(targets) do
                            fireSlap(target)
                        end
                    elseif State.autoSlap then
                        fireSlap(targets[1])
                    end
                end
            end
            task.wait(0.05)
        end
    end)
end

do
    local safeCFrame
    task.spawn(function()
        while alive() do
            if State.antiVoid then
                local hrp = getHRP()
                local hum = getHum()
                if hrp and hum then
                    if hum.FloorMaterial ~= Enum.Material.Air and hrp.Position.Y > -50 then
                        safeCFrame = hrp.CFrame
                    end
                    if hrp.Position.Y < -120 then
                        hrp.CFrame = safeCFrame or getSpawnCFrame()
                        hrp.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
                    end
                end
            end
            task.wait(0.25)
        end
    end)
end

do
    task.spawn(function()
        while alive() do
            if State.esp then pcall(refreshEsp) end
            task.wait(0.75)
        end
    end)
end

do
    task.spawn(function()
        while alive() do
            if State.antiAfk then
                pcall(function()
                    local vu = game:GetService("VirtualUser")
                    vu:CaptureController()
                    vu:ClickButton2(Vector2.new())
                end)
            end
            task.wait(45)
        end
    end)
end

do
    task.spawn(function()
        while alive() do
            if State.noclip then
                local char = getChar()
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
            task.wait(0.1)
        end
    end)
end

do
    task.spawn(function()
        while alive() do
            if State.infiniteJump then
                local hum = getHum()
                if hum and hum:GetState() == Enum.HumanoidStateType.Freefall then
                    hum:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end
            task.wait(0.1)
        end
    end)
end

-- Ambient movement

do
    task.spawn(function()
        while alive() do
            local t = tick()
            HeroGradient.Offset = Vector2.new(math.sin(t * 0.4) * 0.05, 0)
            GlowTop.Position = UDim2.fromOffset(-120 + math.sin(t * 0.35) * 20, -130 + math.cos(t * 0.3) * 16)
            GlowCyan.Position = UDim2.fromOffset(520 + math.sin(t * 0.22) * 30, 260 + math.cos(t * 0.27) * 24)
            task.wait(0.05)
        end
    end)
end

do
    task.spawn(function()
        while alive() do
            task.wait(7)
            Sheen.Position = UDim2.fromOffset(-360, -200)
            local t = play(Sheen, 2.2, { Position = UDim2.fromOffset(900, -200) }, Enum.EasingStyle.Linear)
            t.Completed:Wait()
        end
    end)
end

-- Live stats

do
    local frameCount = 0
    addConn(RunService.RenderStepped:Connect(function()
        frameCount += 1
    end))
    task.spawn(function()
        while alive() do
            task.wait(1)
            statValues.players.Text = tostring(#Players:GetPlayers())
            statValues.fps.Text = tostring(frameCount)
            frameCount = 0
            local ping = "--"
            pcall(function()
                ping = tostring(math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()))
            end)
            statValues.ping.Text = ping
        end
    end)
end

--============================================================================
-- Init
--============================================================================

for key, handler in pairs(Handlers) do
    if State[key] ~= nil then
        pcall(handler, State[key])
    end
end

applyFilters()
switchPage("Home")
env.NovaxyHub = { Unload = unload }

openUI()
notify("NovaxyHub", "Slap Battles module loaded. RightShift toggles the hub.", "ok")
print("[NovaxyHub] ready " .. VERSION)

end, debug.traceback)

if not ok then
    showError(err)
else
    print("[NovaxyHub debug] finished without errors")
end