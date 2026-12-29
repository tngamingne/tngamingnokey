-- =========================================================================
-- TN GAMING HUB - SCRIPT LUAU FULL (NO-KEY EDITION)
-- (AURORA GLASS + SPLASH TẾT + AUTO-EXEC)
-- =========================================================================

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local ContentProvider = game:GetService("ContentProvider")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if PlayerGui:FindFirstChild("GaGamingCustomHub") then
    PlayerGui.GaGamingCustomHub:Destroy()
end

local function Notify(title, text, duration)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = title or "TN Gaming Hub",
            Text = text or "",
            Duration = duration or 3
        })
    end)
end

local function CopyLink(text, title)
    if setclipboard then setclipboard(text)
    elseif toclipboard then toclipboard(text) end
    Notify(title or "Thông báo", "Đã sao chép vào bộ nhớ tạm!", 3)
end

-- =========================================================================
-- MODULE AUTO-EXEC SCRIPT (TỰ SINH ID, KHÔNG CẦN GÕ ScriptId)
-- =========================================================================
local AutoExec = {}

AutoExec.Config = {
    ScriptFile     = "TNGaming_AutoScript.json",
    EnabledFile    = "TNGaming_AutoEnabled.json",
    DefaultEnabled = true,
    AutoRunDelay   = 1.8,
    Registry       = {}
}

local function ReadFileSafe(path)
    if readfile and isfile and isfile(path) then
        local ok, data = pcall(function() return readfile(path) end)
        if ok then return tostring(data or "") end
    end
    return ""
end

local function WriteFileSafe(path, content)
    if writefile then
        pcall(function() writefile(path, tostring(content or "")) end)
    end
end

local function DeleteFileSafe(path)
    if delfile and isfile then
        pcall(function()
            if isfile(path) then delfile(path) end
        end)
    end
end

function AutoExec.MakeId(groupName, scriptName)
    local cleanGroup = tostring(groupName or "hub"):lower():gsub("[^%w]+", "_")
    local cleanName = tostring(scriptName or "script"):lower():gsub("[^%w]+", "_")
    return cleanGroup .. "_" .. cleanName
end

function AutoExec.Register(id, name, callback)
    AutoExec.Config.Registry[id] = { Name = name, Callback = callback }
end

function AutoExec.IsEnabled()
    local raw = ReadFileSafe(AutoExec.Config.EnabledFile):gsub("%s+", ""):lower()
    if raw == "" then return AutoExec.Config.DefaultEnabled end
    if raw == "false" or raw == "0" or raw == "off" then return false end
    return true
end

function AutoExec.SetEnabled(enabled)
    WriteFileSafe(AutoExec.Config.EnabledFile, enabled and "true" or "false")
end

function AutoExec.Toggle()
    local nextState = not AutoExec.IsEnabled()
    AutoExec.SetEnabled(nextState)
    return nextState
end

function AutoExec.SaveScript(id)
    WriteFileSafe(AutoExec.Config.ScriptFile, tostring(id or ""))
end

function AutoExec.GetSavedScript()
    return ReadFileSafe(AutoExec.Config.ScriptFile):gsub("%s+", "")
end

function AutoExec.ClearScript()
    DeleteFileSafe(AutoExec.Config.ScriptFile)
end

function AutoExec.GetSavedName()
    local id = AutoExec.GetSavedScript()
    local entry = id ~= "" and AutoExec.Config.Registry[id] or nil
    return entry and entry.Name or "Chưa chọn"
end

function AutoExec.Run(id, isAutoRun, onNotify)
    local entry = AutoExec.Config.Registry[id]
    if not entry or not entry.Callback then return false end

    if not isAutoRun and AutoExec.IsEnabled() then
        AutoExec.SaveScript(id)
    end

    if isAutoRun and onNotify then
        onNotify("Auto-Exec", "Đang tự chạy: " .. entry.Name, 3)
    end

    pcall(entry.Callback)
    return true
end

function AutoExec.RunSavedOnStartup(onNotify)
    if not AutoExec.IsEnabled() then return end
    local savedId = AutoExec.GetSavedScript()
    if savedId == "" or not AutoExec.Config.Registry[savedId] then return end

    task.delay(AutoExec.Config.AutoRunDelay, function()
        if AutoExec.IsEnabled() and AutoExec.GetSavedScript() == savedId then
            AutoExec.Run(savedId, true, onNotify)
        end
    end)
end

-- =========================================================================
-- HELPER GIAO DIỆN
-- =========================================================================
local function Corner(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 12)
    c.Parent = obj
    return c
end

local function Stroke(obj, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color or Color3.fromRGB(56, 189, 248)
    s.Thickness = thickness or 1.5
    s.Transparency = transparency or 0
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = obj
    return s
end

local function AuroraGradient(obj, rotation)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(56, 189, 248)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(168, 85, 247)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(52, 211, 153))
    })
    g.Rotation = rotation or 35
    g.Parent = obj
    return g
end

local HubGui = Instance.new("ScreenGui")
HubGui.Name = "GaGamingCustomHub"
HubGui.ResetOnSpawn = false
HubGui.IgnoreGuiInset = true
HubGui.Parent = PlayerGui

-- =========================================================================
-- 0. MÀN HÌNH CHÀO TẾT
-- =========================================================================
local SplashBackdrop = Instance.new("Frame", HubGui)
SplashBackdrop.Name = "TetSplashBackdrop"
SplashBackdrop.Size = UDim2.new(1, 0, 1, 0)
SplashBackdrop.BackgroundColor3 = Color3.fromRGB(4, 7, 15)
SplashBackdrop.BackgroundTransparency = 0.35
SplashBackdrop.BorderSizePixel = 0
SplashBackdrop.Visible = false
SplashBackdrop.ZIndex = 60

local SplashCard = Instance.new("TextButton", SplashBackdrop)
SplashCard.Name = "TetSplashCard"
SplashCard.Size = UDim2.new(0, 446, 0, 204)
SplashCard.Position = UDim2.new(0.5, -223, 0.5, -102)
SplashCard.BackgroundColor3 = Color3.fromRGB(12, 16, 34)
SplashCard.BorderSizePixel = 0
SplashCard.AutoButtonColor = false
SplashCard.Text = ""
SplashCard.ZIndex = 61
Corner(SplashCard, 26)
local splashStroke = Stroke(SplashCard, Color3.fromRGB(255, 255, 255), 2.4, 0.08)
AuroraGradient(splashStroke, 25)

local SplashTag = Instance.new("TextLabel", SplashCard)
SplashTag.Size = UDim2.new(1, -36, 0, 22)
SplashTag.Position = UDim2.new(0, 18, 0, 18)
SplashTag.BackgroundTransparency = 1
SplashTag.Font = Enum.Font.GothamBlack
SplashTag.Text = "✦  TN GAMING HUB  ·  NO-KEY EDITION  ✦"
SplashTag.TextColor3 = Color3.fromRGB(253, 224, 71)
SplashTag.TextSize = 12
SplashTag.ZIndex = 62
Stroke(SplashTag, Color3.fromRGB(120, 53, 15), 1.2, 0.2)

local SplashWishShadow = Instance.new("TextLabel", SplashCard)
SplashWishShadow.Size = UDim2.new(1, -24, 0, 74)
SplashWishShadow.Position = UDim2.new(0, 14, 0, 49)
SplashWishShadow.BackgroundTransparency = 1
SplashWishShadow.Font = Enum.Font.GothamBlack
SplashWishShadow.Text = "Chúc các bạn ăn Tết vui vẻ"
SplashWishShadow.TextColor3 = Color3.fromRGB(0, 0, 0)
SplashWishShadow.TextTransparency = 0.45
SplashWishShadow.TextSize = 27
SplashWishShadow.TextWrapped = true
SplashWishShadow.ZIndex = 62

local SplashWish = Instance.new("TextLabel", SplashCard)
SplashWish.Size = UDim2.new(1, -24, 0, 74)
SplashWish.Position = UDim2.new(0, 12, 0, 46)
SplashWish.BackgroundTransparency = 1
SplashWish.Font = Enum.Font.GothamBlack
SplashWish.Text = "Chúc các bạn ăn Tết vui vẻ"
SplashWish.TextColor3 = Color3.fromRGB(255, 255, 255)
SplashWish.TextSize = 27
SplashWish.TextWrapped = true
SplashWish.ZIndex = 63

Stroke(SplashWish, Color3.fromRGB(124, 45, 18), 2.2, 0.15)
local wishGrad = Instance.new("UIGradient", SplashWish)
wishGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(254, 240, 138)),
    ColorSequenceKeypoint.new(0.45, Color3.fromRGB(251, 146, 60)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(251, 113, 133))
})

local SplashSub = Instance.new("TextLabel", SplashCard)
SplashSub.Size = UDim2.new(1, -36, 0, 22)
SplashSub.Position = UDim2.new(0, 18, 0, 128)
SplashSub.BackgroundTransparency = 1
SplashSub.Font = Enum.Font.GothamMedium
SplashSub.Text = "Đang khởi động menu · chạm để bỏ qua"
SplashSub.TextColor3 = Color3.fromRGB(203, 213, 225)
SplashSub.TextSize = 12
SplashSub.ZIndex = 63

local SplashTrack = Instance.new("Frame", SplashCard)
SplashTrack.Size = UDim2.new(1, -48, 0, 6)
SplashTrack.Position = UDim2.new(0, 24, 1, -28)
SplashTrack.BackgroundColor3 = Color3.fromRGB(30, 41, 59)
SplashTrack.BorderSizePixel = 0
SplashTrack.ZIndex = 62
Corner(SplashTrack, 999)

local SplashFill = Instance.new("Frame", SplashTrack)
SplashFill.Size = UDim2.new(0, 0, 1, 0)
SplashFill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
SplashFill.BorderSizePixel = 0
SplashFill.ZIndex = 63
Corner(SplashFill, 999)
AuroraGradient(SplashFill, 0)

-- =========================================================================
-- 1. NÚT BẬT/TẮT AURORA FLOATING BADGE
-- =========================================================================
local ToggleOuter = Instance.new("Frame", HubGui)
ToggleOuter.Name = "ToggleOuter"
ToggleOuter.Size = UDim2.new(0, 78, 0, 78)
ToggleOuter.Position = UDim2.new(0, 18, 0.34, 0)
ToggleOuter.BackgroundColor3 = Color3.fromRGB(15, 23, 42)
ToggleOuter.BackgroundTransparency = 0.25
ToggleOuter.Active = true
ToggleOuter.Draggable = true
ToggleOuter.Visible = false
ToggleOuter.ZIndex = 30
Corner(ToggleOuter, 26)
local outerStroke = Stroke(ToggleOuter, Color3.fromRGB(255, 255, 255), 2.2, 0.15)
AuroraGradient(outerStroke, 45)

local ToggleBtn = Instance.new("TextButton", ToggleOuter)
ToggleBtn.Name = "ToggleHubBtn"
ToggleBtn.Size = UDim2.new(1, -8, 1, -8)
ToggleBtn.Position = UDim2.new(0, 4, 0, 4)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(7, 11, 24)
ToggleBtn.Text = ""
ToggleBtn.AutoButtonColor = false
ToggleBtn.ZIndex = 31
Corner(ToggleBtn, 22)

local ToggleGrad = Instance.new("UIGradient", ToggleBtn)
ToggleGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 34, 68)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(9, 13, 27))
})
ToggleGrad.Rotation = 135

local ToggleIcon = Instance.new("ImageLabel", ToggleBtn)
ToggleIcon.Size = UDim2.new(1, 0, 1, 0)
ToggleIcon.BackgroundTransparency = 1
ToggleIcon.ScaleType = Enum.ScaleType.Crop
ToggleIcon.Image = ""
ToggleIcon.ZIndex = 32
Corner(ToggleIcon, 22)

local ToggleRingDot = Instance.new("Frame", ToggleBtn)
ToggleRingDot.Size = UDim2.new(0, 11, 0, 11)
ToggleRingDot.Position = UDim2.new(1, -17, 0, 6)
ToggleRingDot.BackgroundColor3 = Color3.fromRGB(52, 211, 153)
ToggleRingDot.ZIndex = 35
Corner(ToggleRingDot, 999)
Stroke(ToggleRingDot, Color3.fromRGB(7, 11, 24), 2)

local ToggleLogo = Instance.new("TextLabel", ToggleBtn)
ToggleLogo.Size = UDim2.new(1, 0, 0.56, 0)
ToggleLogo.Position = UDim2.new(0, 0, 0.12, 0)
ToggleLogo.BackgroundTransparency = 1
ToggleLogo.Font = Enum.Font.GothamBlack
ToggleLogo.Text = "TN"
ToggleLogo.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleLogo.TextSize = 26
ToggleLogo.ZIndex = 34

local ToggleTag = Instance.new("TextLabel", ToggleBtn)
ToggleTag.Size = UDim2.new(1, 0, 0.25, 0)
ToggleTag.Position = UDim2.new(0, 0, 0.66, 0)
ToggleTag.BackgroundTransparency = 1
ToggleTag.Font = Enum.Font.GothamBold
ToggleTag.Text = "HUB"
ToggleTag.TextColor3 = Color3.fromRGB(103, 232, 249)
ToggleTag.TextSize = 10
ToggleTag.ZIndex = 34

task.spawn(function()
    local assetId = "97058668662257"
    local candidates = {
        "rbxthumb://type=Asset&id=" .. assetId .. "&w=150&h=150",
        "rbxassetid://" .. assetId
    }
    for _, img in ipairs(candidates) do
        ToggleIcon.Image = img
        local ok = pcall(function()
            ContentProvider:PreloadAsync({ ToggleIcon })
        end)
        task.wait(0.7)
        if ok and ToggleIcon.IsLoaded then
            ToggleLogo.Text = ""
            ToggleTag.Text = ""
            break
        else
            ToggleIcon.Image = ""
        end
    end
end)

-- =========================================================================
-- 2. MENU CHÍNH
-- =========================================================================
local MainWindow = Instance.new("Frame", HubGui)
MainWindow.Size = UDim2.new(0, 560, 0, 360)
MainWindow.Position = UDim2.new(0.5, -280, 0.5, -180)
MainWindow.BackgroundColor3 = Color3.fromRGB(8, 12, 24)
MainWindow.BorderSizePixel = 0
MainWindow.Active = true
MainWindow.Draggable = true
MainWindow.Visible = false
Corner(MainWindow, 22)
local winStroke = Stroke(MainWindow, Color3.fromRGB(255, 255, 255), 2, 0.15)
AuroraGradient(winStroke, 25)

local Sidebar = Instance.new("Frame", MainWindow)
Sidebar.Size = UDim2.new(0, 152, 1, -16)
Sidebar.Position = UDim2.new(0, 8, 0, 8)
Sidebar.BackgroundColor3 = Color3.fromRGB(13, 19, 38)
Sidebar.BorderSizePixel = 0
Corner(Sidebar, 18)
Stroke(Sidebar, Color3.fromRGB(51, 65, 85), 1, 0.4)

local BrandBox = Instance.new("Frame", Sidebar)
BrandBox.Size = UDim2.new(1, -16, 0, 62)
BrandBox.Position = UDim2.new(0, 8, 0, 10)
BrandBox.BackgroundColor3 = Color3.fromRGB(20, 29, 58)
BrandBox.BorderSizePixel = 0
Corner(BrandBox, 14)
Stroke(BrandBox, Color3.fromRGB(56, 189, 248), 1.2, 0.45)

local BrandTitle = Instance.new("TextLabel", BrandBox)
BrandTitle.Size = UDim2.new(1, -12, 0, 24)
BrandTitle.Position = UDim2.new(0, 10, 0, 8)
BrandTitle.BackgroundTransparency = 1
BrandTitle.Font = Enum.Font.GothamBlack
BrandTitle.Text = "TN GAMING"
BrandTitle.TextXAlignment = Enum.TextXAlignment.Left
BrandTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
BrandTitle.TextSize = 14

local BrandStatus = Instance.new("TextLabel", BrandBox)
BrandStatus.Size = UDim2.new(1, -12, 0, 18)
BrandStatus.Position = UDim2.new(0, 10, 0, 32)
BrandStatus.BackgroundTransparency = 1
BrandStatus.Font = Enum.Font.GothamBold
BrandStatus.Text = "● NO-KEY ACTIVE"
BrandStatus.TextXAlignment = Enum.TextXAlignment.Left
BrandStatus.TextColor3 = Color3.fromRGB(52, 211, 153)
BrandStatus.TextSize = 10

local function MakeSideTab(text, yPos, active)
    local btn = Instance.new("TextButton", Sidebar)
    btn.Size = UDim2.new(1, -16, 0, 40)
    btn.Position = UDim2.new(0, 8, 0, yPos)
    btn.BackgroundColor3 = active and Color3.fromRGB(30, 44, 84) or Color3.fromRGB(16, 23, 45)
    btn.BorderSizePixel = 0
    btn.Font = Enum.Font.GothamBold
    btn.Text = "   " .. text
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.TextColor3 = active and Color3.fromRGB(103, 232, 249) or Color3.fromRGB(148, 163, 184)
    btn.TextSize = 11.5
    Corner(btn, 12)

    local bar = Instance.new("Frame", btn)
    bar.Name = "Indicator"
    bar.Size = UDim2.new(0, 4, 0, 20)
    bar.Position = UDim2.new(0, 6, 0.5, -10)
    bar.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
    bar.BackgroundTransparency = active and 0 or 1
    bar.BorderSizePixel = 0
    Corner(bar, 999)

    return btn
end

local Tab3Btn = MakeSideTab("Thông tin", 82, true)
local Tab1Btn = MakeSideTab("Script Farm", 128, false)
local Tab2Btn = MakeSideTab("Kaitun Hub", 174, false)

local AutoSideBtn = Instance.new("TextButton", Sidebar)
AutoSideBtn.Size = UDim2.new(1, -16, 0, 36)
AutoSideBtn.Position = UDim2.new(0, 8, 1, -90)
AutoSideBtn.BorderSizePixel = 0
AutoSideBtn.Font = Enum.Font.GothamBold
AutoSideBtn.TextSize = 10.5
Corner(AutoSideBtn, 11)
local autoSideStroke = Stroke(AutoSideBtn, Color3.fromRGB(52, 211, 153), 1.2, 0.3)

local HideBtn = Instance.new("TextButton", Sidebar)
HideBtn.Size = UDim2.new(1, -16, 0, 36)
HideBtn.Position = UDim2.new(0, 8, 1, -46)
HideBtn.BackgroundColor3 = Color3.fromRGB(69, 10, 31)
HideBtn.BorderSizePixel = 0
HideBtn.Font = Enum.Font.GothamBold
HideBtn.Text = "THU GỌN HUD"
HideBtn.TextColor3 = Color3.fromRGB(253, 164, 175)
HideBtn.TextSize = 11
Corner(HideBtn, 11)
Stroke(HideBtn, Color3.fromRGB(244, 63, 94), 1.2, 0.35)

local ContentPanel = Instance.new("Frame", MainWindow)
ContentPanel.Size = UDim2.new(1, -176, 1, -16)
ContentPanel.Position = UDim2.new(0, 168, 0, 8)
ContentPanel.BackgroundColor3 = Color3.fromRGB(12, 18, 35)
ContentPanel.BorderSizePixel = 0
Corner(ContentPanel, 18)
Stroke(ContentPanel, Color3.fromRGB(51, 65, 85), 1, 0.45)

local PanelHeader = Instance.new("TextLabel", ContentPanel)
PanelHeader.Size = UDim2.new(1, -24, 0, 36)
PanelHeader.Position = UDim2.new(0, 14, 0, 8)
PanelHeader.BackgroundTransparency = 1
PanelHeader.Font = Enum.Font.GothamBlack
PanelHeader.Text = "THÔNG TIN KÊNH"
PanelHeader.TextXAlignment = Enum.TextXAlignment.Left
PanelHeader.TextColor3 = Color3.fromRGB(248, 250, 252)
PanelHeader.TextSize = 15

local Divider = Instance.new("Frame", ContentPanel)
Divider.Size = UDim2.new(1, -28, 0, 1)
Divider.Position = UDim2.new(0, 14, 0, 46)
Divider.BackgroundColor3 = Color3.fromRGB(56, 189, 248)
Divider.BackgroundTransparency = 0.65
Divider.BorderSizePixel = 0

local function MakeGridScroll(name, visible)
    local sf = Instance.new("ScrollingFrame", ContentPanel)
    sf.Name = name
    sf.Size = UDim2.new(1, -24, 1, -60)
    sf.Position = UDim2.new(0, 12, 0, 54)
    sf.BackgroundTransparency = 1
    sf.ScrollBarThickness = 4
    sf.ScrollBarImageColor3 = Color3.fromRGB(168, 85, 247)
    sf.Visible = visible

    local layout = Instance.new("UIGridLayout", sf)
    layout.CellSize = UDim2.new(0.5, -6, 0, 48)
    layout.CellPadding = UDim2.new(0, 10, 0, 10)
    layout.SortOrder = Enum.SortOrder.LayoutOrder

    layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        sf.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
    end)

    return sf
end

local ScrollTab3 = MakeGridScroll("info", true)
local ScrollTab1 = MakeGridScroll("farm", false)
local ScrollTab2 = MakeGridScroll("kaitun", false)

local function SwitchTab(activeBtn, activeScroll, titleText)
    PanelHeader.Text = titleText
    ScrollTab3.Visible = (activeScroll == ScrollTab3)
    ScrollTab1.Visible = (activeScroll == ScrollTab1)
    ScrollTab2.Visible = (activeScroll == ScrollTab2)

    for _, b in ipairs({ Tab3Btn, Tab1Btn, Tab2Btn }) do
        local isAct = (b == activeBtn)
        b.BackgroundColor3 = isAct and Color3.fromRGB(30, 44, 84) or Color3.fromRGB(16, 23, 45)
        b.TextColor3 = isAct and Color3.fromRGB(103, 232, 249) or Color3.fromRGB(148, 163, 184)
        local ind = b:FindFirstChild("Indicator")
        if ind then ind.BackgroundTransparency = isAct and 0 or 1 end
    end
end

Tab3Btn.MouseButton1Click:Connect(function() SwitchTab(Tab3Btn, ScrollTab3, "THÔNG TIN KÊNH") end)
Tab1Btn.MouseButton1Click:Connect(function() SwitchTab(Tab1Btn, ScrollTab1, "SCRIPT FARM HUB") end)
Tab2Btn.MouseButton1Click:Connect(function() SwitchTab(Tab2Btn, ScrollTab2, "KAITUN HUB") end)

local AutoStatusLabel
local function RefreshAutoUI()
    local enabled = AutoExec.IsEnabled()
    if enabled then
        AutoSideBtn.Text = "AUTO-EXEC: BẬT"
        AutoSideBtn.BackgroundColor3 = Color3.fromRGB(6, 78, 59)
        AutoSideBtn.TextColor3 = Color3.fromRGB(110, 231, 183)
        autoSideStroke.Color = Color3.fromRGB(52, 211, 153)
    else
        AutoSideBtn.Text = "AUTO-EXEC: TẮT"
        AutoSideBtn.BackgroundColor3 = Color3.fromRGB(51, 65, 85)
        AutoSideBtn.TextColor3 = Color3.fromRGB(203, 213, 225)
        autoSideStroke.Color = Color3.fromRGB(148, 163, 184)
    end

    if AutoStatusLabel then
        AutoStatusLabel.Text = string.format(
            "⚙️ Auto-Exec: %s\nScript lưu: %s",
            enabled and "BẬT" or "TẮT",
            AutoExec.GetSavedName()
        )
    end
end

local function AddCardButton(parent, config)
    local card = Instance.new("TextButton", parent)
    card.BackgroundColor3 = config.Color or Color3.fromRGB(20, 30, 56)
    card.BorderSizePixel = 0
    card.Font = Enum.Font.GothamBold
    card.Text = config.Name
    card.TextColor3 = Color3.fromRGB(248, 250, 252)
    card.TextSize = 11.5
    card.TextWrapped = true
    Corner(card, 13)
    Stroke(card, config.Border or Color3.fromRGB(56, 189, 248), 1.1, 0.55)

    if config.AutoSave ~= false and config.Callback then
        local scriptId = config.ScriptId or AutoExec.MakeId(parent.Name, config.Name)
        AutoExec.Register(scriptId, config.Name, config.Callback)
        card.MouseButton1Click:Connect(function()
            AutoExec.Run(scriptId, false, Notify)
            RefreshAutoUI()
        end)
    else
        card.MouseButton1Click:Connect(function()
            pcall(config.Callback)
        end)
    end
    return card
end

local function SetHubVisible(vis)
    MainWindow.Visible = vis
    if vis then
        MainWindow.Size = UDim2.new(0, 520, 0, 320)
        TweenService:Create(MainWindow, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 560, 0, 360)
        }):Play()
    end
end

local autoRunTriggered = false
local function RunSavedAutoScriptOnce()
    if autoRunTriggered then return end
    autoRunTriggered = true
    AutoExec.RunSavedOnStartup(Notify)
end

local splashPlayed = false
local function ShowTetSplashThenMenu()
    if splashPlayed then
        ToggleOuter.Visible = true
        SetHubVisible(true)
        RunSavedAutoScriptOnce()
        return
    end
    splashPlayed = true

    SplashBackdrop.Visible = true
    SplashBackdrop.BackgroundTransparency = 0.85
    SplashCard.Size = UDim2.new(0, 396, 0, 178)
    SplashFill.Size = UDim2.new(0, 0, 1, 0)

    TweenService:Create(SplashBackdrop, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
        BackgroundTransparency = 0.35
    }):Play()
    TweenService:Create(SplashCard, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Size = UDim2.new(0, 446, 0, 204)
    }):Play()

    local fillTween = TweenService:Create(SplashFill, TweenInfo.new(2.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Size = UDim2.new(1, 0, 1, 0)
    })
    fillTween:Play()

    local dismissed = false
    local animConn
    animConn = RunService.RenderStepped:Connect(function(dt)
        if dismissed or not SplashBackdrop.Visible then return end
        wishGrad.Rotation = (wishGrad.Rotation + dt * 45) % 360
        local offsetY = math.sin(os.clock() * 4.2) * 2.5
        SplashWish.Position = UDim2.new(0, 12, 0, 46 + offsetY)
        SplashWishShadow.Position = UDim2.new(0, 14, 0, 49 + offsetY)
    end)

    local function finishSplash()
        if dismissed then return end
        dismissed = true
        if animConn then animConn:Disconnect() end
        fillTween:Cancel()
        local outTween = TweenService:Create(SplashBackdrop, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            BackgroundTransparency = 1
        })
        outTween:Play()
        outTween.Completed:Once(function()
            SplashBackdrop.Visible = false
            ToggleOuter.Visible = true
            SetHubVisible(true)
            RunSavedAutoScriptOnce()
        end)
    end

    SplashCard.MouseButton1Click:Connect(finishSplash)
    task.delay(2.35, finishSplash)
end

ToggleBtn.MouseButton1Click:Connect(function()
    SetHubVisible(not MainWindow.Visible)
end)

HideBtn.MouseButton1Click:Connect(function()
    SetHubVisible(false)
end)

AutoSideBtn.MouseButton1Click:Connect(function()
    local nextState = AutoExec.Toggle()
    RefreshAutoUI()
    Notify("Auto-Exec", nextState and "Đã BẬT tự chạy script lần sau." or "Đã TẮT tự chạy script.", 3)
end)

-- Thông tin & Điều khiển Auto-Exec
AddCardButton(ScrollTab3, { AutoSave = false, Name = "🎵 TikTok\n@idollatao", Color = Color3.fromRGB(76, 11, 38), Border = Color3.fromRGB(244, 63, 94), Callback = function() CopyLink("https://www.tiktok.com/@idollatao?_r=1&_t=ZS-92iL4z3i2%E1%BB%B8", "TikTok") end })
AddCardButton(ScrollTab3, { AutoSave = false, Name = "✈️ Telegram\nt.me/tngaming1", Color = Color3.fromRGB(11, 46, 79), Border = Color3.fromRGB(56, 189, 248), Callback = function() CopyLink("https://t.me/tngaming1", "Telegram") end })

AutoStatusLabel = Instance.new("TextLabel", ScrollTab3)
AutoStatusLabel.BackgroundColor3 = Color3.fromRGB(17, 26, 48)
AutoStatusLabel.BorderSizePixel = 0
AutoStatusLabel.Font = Enum.Font.GothamBold
AutoStatusLabel.TextColor3 = Color3.fromRGB(103, 232, 249)
AutoStatusLabel.TextSize = 11
AutoStatusLabel.TextWrapped = true
Corner(AutoStatusLabel, 13)
Stroke(AutoStatusLabel, Color3.fromRGB(168, 85, 247), 1.1, 0.45)

AddCardButton(ScrollTab3, {
    AutoSave = false,
    Name = "🔁 Bật / Tắt Auto-Exec",
    Color = Color3.fromRGB(24, 38, 66),
    Border = Color3.fromRGB(52, 211, 153),
    Callback = function()
        local nextState = AutoExec.Toggle()
        RefreshAutoUI()
        Notify("Auto-Exec", nextState and "Đã BẬT Auto-Exec." or "Đã TẮT Auto-Exec.", 3)
    end
})

AddCardButton(ScrollTab3, {
    AutoSave = false,
    Name = "🗑️ Xóa script đã lưu",
    Color = Color3.fromRGB(69, 18, 28),
    Border = Color3.fromRGB(244, 63, 94),
    Callback = function()
        AutoExec.ClearScript()
        RefreshAutoUI()
        Notify("Auto-Exec", "Đã xóa script tự chạy đã lưu.", 3)
    end
})

AddCardButton(ScrollTab3, {
    AutoSave = false,
    Name = "⚡ Chạy lại script lưu",
    Color = Color3.fromRGB(30, 27, 75),
    Border = Color3.fromRGB(168, 85, 247),
    Callback = function()
        local savedId = AutoExec.GetSavedScript()
        if savedId ~= "" and AutoExec.Config.Registry[savedId] then
            AutoExec.Run(savedId, true, Notify)
        else
            Notify("Auto-Exec", "Chưa có script nào được lưu.", 3)
        end
    end
})

RefreshAutoUI()

-- Script Farm
AddCardButton(ScrollTab1, { Name = "Sylphin", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/kazzzmo/Bloxfruitsnokey/refs/heads/main/sylphin.lua"))() end })
AddCardButton(ScrollTab1, { Name = "BlackHub", Callback = function() loadstring(game:HttpGet("https://auradt.site/script=blackhub"))() end })
AddCardButton(ScrollTab1, { Name = "APEX HUB", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/apexhub201/bloxfruit-/refs/heads/main/apexhub/bloxfruit"))() end })
AddCardButton(ScrollTab1, { Name = "RealKid Hub", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/sigmavnzzz/sigmavn/refs/heads/main/realkidhub-nokey"))() end })
AddCardButton(ScrollTab1, { Name = "Orca Hub", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/kazzzmo/Bloxfruitsnokey/refs/heads/main/orcahub.lua"))() end })
AddCardButton(ScrollTab1, { Name = "BestScript", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/ProVip247/Bestscritp/refs/heads/main/Lua"))() end })
AddCardButton(ScrollTab1, { Name = "vihieufarm1", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/hieuhieu989/hieuhieu/refs/heads/main/vihieufarm1"))() end })
AddCardButton(ScrollTab1, { Name = "Triden", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/gojosatoru751/scriptdz/refs/heads/main/Tridenblox.lua"))() end })
AddCardButton(ScrollTab1, { Name = "Topi Hub", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/46ggihut-beep/Test/refs/heads/main/Topi_Hub.lua"))() end })
AddCardButton(ScrollTab2, { Name = "RealKid Hub", Callback = function() getgenv().Configs = {
    ["Quest"] = {
        ["Evo Race V1"] = true;
        ["Evo Race V2"] = true;
        ["RGB Haki"] = true;
        ["Pull Lerver"] = true;
    };
    Sword = {
        "Dual-Headed Blade";
        "Smoke Admiral";
        "Wardens Sword";
        "Cutlass";
        "Katana";
        "Dual Katana";
        "Triple Katana";
        "Iron Mace";
        "Saber";
        "Pole (1st Form)";
        "Gravity Blade";
        "Longsword";
        "Rengoku";
        "Midnight Blade";
        "Soul Cane";
        "Bisento";
        "Yama";
        "Tushita";
        "Cursed Dual Katana";
    };
    Gun = {
        "Skull Guitar";
        "Kabucha";
        "Venom Bow";
        "Musket";
        "Flintlock";
        "Refined Slingshot";
        "Magma Blaster";
        "Dual Flintlock";
        "Cannon";
        "Bizarre Revolver";
        "Bazooka";
    };
    ["Bypass TP"] = true;
    ["Auto Active Race V4"] = true;
};
loadstring(game:HttpGet("https://raw.githubusercontent.com/realkidhub/realkid/refs/heads/main/kaitun.lua"))() end })
AddCardButton(ScrollTab1, { Name = "Yeager Hub", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/duczsitink/Vinh-Yeager/refs/heads/main/yeagerv2.lua"))() end })
AddCardButton(ScrollTab2, { Name = "Wukong Hub", Callback = function() getgenv().WukongKaitunConfig = {
    Saber = true,
    Items = {
        GodHuman = true,
        CDK = true,
        Yama = true,
        Tushita = true,
        SkullGuitar = true,
        RaceV3 = true,
        PullLever = true,
        MM = true,
    },
    Fragments = { Enable = true, Max = 5000 },
    Raid = {
        Chip = "Ice",
        Awaken = false,
    },
    Fruit = {
        BuyInShop = false,
        Fruit = { "Dough-Dough", "Buddha-Buddha", "Light-Light" },
    },
    HopLowPing = false,
    PingHop = { Threshold = 200, Samples = 3, Interval = 2, JoinGrace = 30, Cooldown = 120 },
    HopNearr = false,
    Hop = { ["Hop For Dark Beard ( Skull Guitar )"] = false },
    AutoLoad = true,
    Setup = { AttackYOffset = 15 },
    LockCamera = false,
    Fps = { Cap = 15, WatchCap = 30, TravelCap = 30, Render3D = false, Boost = true },
    WhiteScreen = true,
    UI = {
        Enabled = true, Opacity = 0.82, Scale = 1, StartMinimized = false,
        TaskHUD = true, ReduceMotion = false, ToggleKey = "Alt",
    },
    Webhook = { Url = "" },
}
loadstring(game:HttpGet("https://api.luarmor.net/files/v4/loaders/e085f04ef1d40b0dc2d2eb7246afb7fa.lua"))() end })
AddCardButton(ScrollTab2, { Name = "Dynex Hub", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/kazzzmo/bloxfr/refs/heads/main/kautun.lua"))() end })
AddCardButton(ScrollTab1, { Name = "Eclipse Hub", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/bloxfruitsnokey/Arcylic/refs/heads/main/Eclipse/v9.3.luau"))() end })
AddCardButton(ScrollTab1, { Name = "Verdant Hub", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/bloxfruitsnokey/Stellar/refs/heads/main/Verdant/v9.3.luau"))() end })
AddCardButton(ScrollTab1, { Name = "Tày Hub", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/VTDROBLOX/Animehub/refs/heads/main/Tayhubbnana.lua"))() end })

-- Script Kaitun
AddCardButton(ScrollTab1, { Name = "Teddy hub", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/teddyhubdev/diepvy/refs/heads/main/TeddyHub-kaitunBF.lua"))() end })
AddCardButton(ScrollTab2, { Name = "Mos Hub", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/MosHubLoader/MosKaitun/refs/heads/main/BloxFruitKaiGod"))() end })
AddCardButton(ScrollTab2, { Name = "Kaitunboss", Callback = function()
    getgenv().config = { ["Team"] = "Pirates", ["Boss"] = "ripindra" }
    loadstring(game:HttpGet("https://raw.githubusercontent.com/Dev-BaconHub/hack/refs/heads/main/Kaitunboss.lua"))()
end })
AddCardButton(ScrollTab2, { Name = "Vxeze Hub", Callback = function()
    repeat task.wait() until game:IsLoaded() and game.Players.LocalPlayer
    getgenv().Premium = false
    getgenv().FpsBoost = true
    getgenv().Key = ""
    getgenv().Config = {
        ["Blox Fruits"] = {
            ["Hide UI"] = false, ["Select Team"] = "Pirates", ["White Screen"] = false,
            ["Lock Fps"] = { ["Enabled"] = true, ["FPS"] = 30 },
            ["Get Items"] = { ["Saber"] = true, ["Godhuman"] = true, ["Skull Guitar"] = true, ["Mirror Fractal"] = true, ["Cursed Dual Katana"] = true },
            ["Get Rare Items"] = { ["Rengoku"] = false, ["Dragon Trident"] = false, ["Pole (1st Form)"] = false, ["Gravity Blade"] = false },
            ["Get Race"] = { ["Race Quest"] = { ["Enabled"] = false, ["Race"] = { "Ghoul" } }, ["Pull Lever"] = true },
            ["Farm Fragments"] = { ["Enabled"] = false, ["Fragment"] = 50000 },
            ["Summon Rip Indra"] = true, ["Select Hop"] = { ["Hop If Found Near Exploiter"] = false },
            ["Farm Mastery"] = { ["Enabled"] = false, ["Mode"] = "Bone", ["Weapon Farm"] = { "Sword", "Blox Fruit" } },
            ["Sniper Fruit Shop"] = { ["Enabled"] = true, ["Fruit"] = { "Leopard-Leopard", "Kitsune-Kitsune", "Dragon-Dragon", "Yeti-Yeti", "Gas-Gas" } },
            ["Lock Fruit"] = {}, ["Webhook"] = { ["Enabled"] = false, ["Ping Discord"] = "<@here>", ["Url"] = "" },
        }
    }
    loadstring(game:HttpGet("https://raw.githubusercontent.com/Dex-Bear/VxezeHubLoader/refs/heads/main/BF-Kaitun.lua"))()
end })
AddCardButton(ScrollTab2, { Name = "realkid", Callback = function() getgenv().Configs = {
    ["Quest"] = {
        ["Evo Race V1"] = true;
        ["Evo Race V2"] = true;
        ["RGB Haki"] = true;
        ["Pull Lerver"] = true;
    };
    Sword = {
        "Dual-Headed Blade";
        "Smoke Admiral";
        "Wardens Sword";
        "Cutlass";
        "Katana";
        "Dual Katana";
        "Triple Katana";
        "Iron Mace";
        "Saber";
        "Pole (1st Form)";
        "Gravity Blade";
        "Longsword";
        "Rengoku";
        "Midnight Blade";
        "Soul Cane";
        "Bisento";
        "Yama";
        "Tushita";
        "Cursed Dual Katana";
    };
    Gun = {
        "Skull Guitar";
        "Kabucha";
        "Venom Bow";
        "Musket";
        "Flintlock";
        "Refined Slingshot";
        "Magma Blaster";
        "Dual Flintlock";
        "Cannon";
        "Bizarre Revolver";
        "Bazooka";
    };
    ["Bypass TP"] = true;
    ["Auto Active Race V4"] = true;
};
loadstring(game:HttpGet("https://raw.githubusercontent.com/realkidhub/realkid/refs/heads/main/kaitun.lua"))() end })
AddCardButton(ScrollTab1, { Name = "Zen Hub", Callback = function() loadstring(game:HttpGet("https://flowauth.net/v1/loaders/zenhubbloxfruit.lua"))() end })
AddCardButton(ScrollTab1, { Name = "Hoho Hub", Callback = function() loadstring(game:HttpGet("https://raw.githubusercontent.com/acsu123/HOHO_H/main/Loading_UI"))() end })

-- Vào thẳng Hub (No-Key)
ShowTetSplashThenMenu()
