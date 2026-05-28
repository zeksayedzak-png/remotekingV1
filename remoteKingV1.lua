-- ===================================================
-- 🛠 MOZER DEVELOPER DEBUGGER (MAP DEV VER)
-- 🎯 مخصص لتطوير وتصحيح ريموتات الماب الخاص بك
-- ===================================================

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService") -- لتحويل الجداول لنصوص
local plr = Players.LocalPlayer

-- تنظيف النسخ القديمة
if plr.PlayerGui:FindFirstChild("MozerDevDebug") then
    plr.PlayerGui.MozerDevDebug:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MozerDevDebug"
ScreenGui.Parent = plr:WaitForChild("PlayerGui")
ScreenGui.ResetOnSpawn = false

-- ===================================================
-- وظائف مساعدة (تحويل البيانات لنصوص قابلة للقراءة)
-- ===================================================
local function ParseArgs(...)
    local args = {...}
    local str = ""
    for i, v in pairs(args) do
        local val = tostring(v)
        if type(v) == "table" then
            pcall(function() val = HttpService:JSONEncode(v) end)
        end
        str = str .. "[" .. i .. "]: " .. val .. "  "
    end
    return str ~= "" and str or "No Arguments"
end

-- ===================================================
-- نظام السحب (جوال/كمبيوتر)
-- ===================================================
local function MakeDraggable(frame)
    local dragStart, startPos, dragging
    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true; dragStart = input.Position; startPos = frame.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- ===================================================
-- الواجهة (تصميم احترافي للمطورين)
-- ===================================================
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 380, 0, 300)
MainFrame.Position = UDim2.new(0.5, -190, 0.2, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 15)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame)

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0, 35)
TitleBar.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
TitleBar.Parent = MainFrame
Instance.new("UICorner", TitleBar)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -100, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "MOZER DEV-DEBUGGER 🛠"
Title.TextColor3 = Color3.fromRGB(0, 180, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleBar

local ClearBtn = Instance.new("TextButton")
ClearBtn.Size = UDim2.new(0, 60, 0, 25)
ClearBtn.Position = UDim2.new(1, -105, 0, 5)
ClearBtn.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
ClearBtn.Text = "Clear Log"
ClearBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ClearBtn.Font = Enum.Font.GothamBold
ClearBtn.TextSize = 10
ClearBtn.Parent = TitleBar
Instance.new("UICorner", ClearBtn)

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -10, 1, -45)
Scroll.Position = UDim2.new(0, 5, 0, 40)
Scroll.BackgroundTransparency = 1
Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
Scroll.ScrollBarThickness = 4
Scroll.Parent = MainFrame

local List = Instance.new("UIListLayout")
List.Padding = UDim.new(0, 6)
List.Parent = Scroll

-- ===================================================
-- وظيفة تسجيل الأحداث (Logging)
-- ===================================================
local function LogEvent(remote, argsText)
    local Item = Instance.new("Frame")
    Item.Size = UDim2.new(1, -8, 0, 80)
    Item.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
    Item.Parent = Scroll
    Instance.new("UICorner", Item)

    local PathLabel = Instance.new("TextLabel")
    PathLabel.Size = UDim2.new(1, -10, 0, 20)
    PathLabel.Position = UDim2.new(0, 5, 0, 5)
    PathLabel.BackgroundTransparency = 1
    PathLabel.Text = "📡 Remote: " .. remote.Name
    PathLabel.TextColor3 = Color3.fromRGB(0, 255, 150)
    PathLabel.Font = Enum.Font.GothamBold
    PathLabel.TextSize = 11
    PathLabel.TextXAlignment = Enum.TextXAlignment.Left
    PathLabel.Parent = Item

    local ArgsLabel = Instance.new("TextLabel")
    ArgsLabel.Size = UDim2.new(1, -10, 0, 45)
    ArgsLabel.Position = UDim2.new(0, 5, 0, 25)
    ArgsLabel.BackgroundTransparency = 1
    ArgsLabel.Text = "📝 Data: " .. argsText
    ArgsLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    ArgsLabel.TextSize = 10
    ArgsLabel.TextWrapped = true
    ArgsLabel.TextXAlignment = Enum.TextXAlignment.Left
    ArgsLabel.TextYAlignment = Enum.TextYAlignment.Top
    ArgsLabel.Parent = Item

    local CopyBtn = Instance.new("TextButton")
    CopyBtn.Size = UDim2.new(0, 60, 0, 20)
    CopyBtn.Position = UDim2.new(1, -65, 1, -25)
    CopyBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    CopyBtn.Text = "Copy Path"
    CopyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    CopyBtn.TextSize = 9
    CopyBtn.Parent = Item
    Instance.new("UICorner", CopyBtn)

    CopyBtn.MouseButton1Click:Connect(function()
        setclipboard(remote:GetFullName())
        CopyBtn.Text = "Saved!"
        task.wait(1)
        CopyBtn.Text = "Copy Path"
    end)

    Scroll.CanvasSize = UDim2.new(0, 0, 0, List.AbsoluteContentSize.Y + 10)
    Scroll.CanvasPosition = Vector2.new(0, List.AbsoluteContentSize.Y) -- سحب تلقائي للأسفل
end

-- ===================================================
-- مراقبة السيرفر (The Hook)
-- ===================================================
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    local args = {...}
    
    if method == "FireServer" or method == "InvokeServer" then
        LogEvent(self, ParseArgs(...))
    end
    
    return oldNamecall(self, ...)
end)

-- ===================================================
-- أزرار التحكم
-- ===================================================
ClearBtn.MouseButton1Click:Connect(function()
    for _, v in pairs(Scroll:GetChildren()) do
        if v:IsA("Frame") then v:Destroy() end
    end
    Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
end)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 30, 0, 30)
CloseBtn.Position = UDim2.new(1, -35, 0, 2)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Parent = TitleBar

local Mini = Instance.new("TextButton")
Mini.Size = UDim2.new(0, 50, 0, 50)
Mini.Position = UDim2.new(0, 10, 0.4, 0)
Mini.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
Mini.Text = "🛠"
Mini.TextSize = 25
Mini.Visible = false
Mini.Parent = ScreenGui
Instance.new("UICorner", Mini).CornerRadius = UDim.new(0, 25)

CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false; Mini.Visible = true
end)
Mini.MouseButton1Click:Connect(function()
    MainFrame.Visible = true; Mini.Visible = false
end)

MakeDraggable(MainFrame)
MakeDraggable(Mini)

print("🛠 Mozer Developer Monitor Active - Ready for debugging map remotes!")
