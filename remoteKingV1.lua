--[[
    SOVEREIGN REMOTE AUDITOR V10 - MOBILE EDITION (DELTA)
    [+] START Button (Green)
    [+] STOP Button (Red)
    [+] COPY ALL Button (Blue)
    [+] CLEAR Button (Dark)
]]--

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local isLogging = false
local loggedData = {}

-- إزالة أي نسخة قديمة من الواجهة لتجنب التكرار
if player:WaitForChild("PlayerGui"):FindFirstChild("SovereignLoggerV10") then
    player.PlayerGui.SovereignLoggerV10:Destroy()
end

-- ==================== بناء الواجهة (UI) ====================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SovereignLoggerV10"
screenGui.Parent = player:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 350, 0, 400) -- حجم مناسب للهاتف
mainFrame.Position = UDim2.new(0.5, -175, 0.2, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
mainFrame.Active = true
mainFrame.Draggable = true -- للسحب باللمس
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame)

local title = Instance.new("TextLabel")
title.Text = "📡 REMOTE AUDITOR (MOBILE)"
title.Size = UDim2.new(1, 0, 0, 35)
title.TextColor3 = Color3.fromRGB(0, 255, 150)
title.BackgroundTransparency = 1
title.Font = Enum.Font.Code
title.TextSize = 14
title.Parent = mainFrame

local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(0.9, 0, 0, 200)
scrollFrame.Position = UDim2.new(0.05, 0, 0.1, 0)
scrollFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollFrame.ScrollBarThickness = 3
scrollFrame.Parent = mainFrame
local layout = Instance.new("UIListLayout", scrollFrame)
layout.Padding = UDim.new(0, 5)

-- ==================== الأزرار المنفصلة ====================

-- 1. زر التشغيل (START)
local startBtn = Instance.new("TextButton")
startBtn.Text = "START LOGGING"
startBtn.Size = UDim2.new(0.43, 0, 0, 35)
startBtn.Position = UDim2.new(0.05, 0, 0.62, 0)
startBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 0)
startBtn.TextColor3 = Color3.white
startBtn.Font = Enum.Font.GothamBold
startBtn.TextSize = 12
startBtn.Parent = mainFrame
Instance.new("UICorner", startBtn)

-- 2. زر الإيقاف (STOP)
local stopBtn = Instance.new("TextButton")
stopBtn.Text = "STOP LOGGING"
stopBtn.Size = UDim2.new(0.43, 0, 0, 35)
stopBtn.Position = UDim2.new(0.52, 0, 0.62, 0)
stopBtn.BackgroundColor3 = Color3.fromRGB(120, 0, 0)
stopBtn.TextColor3 = Color3.white
stopBtn.Font = Enum.Font.GothamBold
stopBtn.TextSize = 12
stopBtn.Parent = mainFrame
Instance.new("UICorner", stopBtn)

-- 3. زر نسخ الكل (COPY ALL)
local copyAllBtn = Instance.new("TextButton")
copyAllBtn.Text = "COPY ALL LOGS"
copyAllBtn.Size = UDim2.new(0.9, 0, 0, 35)
copyAllBtn.Position = UDim2.new(0.05, 0, 0.72, 0)
copyAllBtn.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
copyAllBtn.TextColor3 = Color3.white
copyAllBtn.Font = Enum.Font.GothamBold
copyAllBtn.TextSize = 12
copyAllBtn.Parent = mainFrame
Instance.new("UICorner", copyAllBtn)

-- 4. زر المسح (CLEAR ALL)
local clearBtn = Instance.new("TextButton")
clearBtn.Text = "CLEAR ALL"
clearBtn.Size = UDim2.new(0.9, 0, 0, 35)
clearBtn.Position = UDim2.new(0.05, 0, 0.82, 0)
clearBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
clearBtn.TextColor3 = Color3.white
clearBtn.Font = Enum.Font.GothamBold
clearBtn.TextSize = 12
clearBtn.Parent = mainFrame
Instance.new("UICorner", clearBtn)

local statusLabel = Instance.new("TextLabel")
statusLabel.Text = "STATUS: IDLE"
statusLabel.Size = UDim2.new(1, 0, 0, 20)
statusLabel.Position = UDim2.new(0, 0, 0.92, 0)
statusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
statusLabel.BackgroundTransparency = 1
statusLabel.Font = Enum.Font.Code
statusLabel.TextSize = 10
statusLabel.Parent = mainFrame

-- ==================== المنطق البرمجي ====================

local function serialize(val)
    if typeof(val) == "string" then return '"' .. val .. '"' end
    if typeof(val) == "Instance" then return 'game.' .. val:GetFullName() end
    if typeof(val) == "table" then
        local str = "{"
        for k, v in pairs(val) do str = str .. tostring(k) .. "=" .. serialize(v) .. "," end
        return str .. "}"
    end
    return tostring(val)
end

local function addLog(method, remote, args)
    local argStr = ""
    for i, v in pairs(args) do 
        argStr = argStr .. serialize(v) .. (i < #args and ", " or "") 
    end
    
    local codeSnippet = string.format("game.%s:%s(%s)", remote:GetFullName(), method, argStr)
    table.insert(loggedData, codeSnippet)

    local logEntry = Instance.new("TextBox")
    logEntry.Text = codeSnippet
    logEntry.Size = UDim2.new(1, 0, 0, 30)
    logEntry.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    logEntry.TextColor3 = Color3.fromRGB(0, 255, 100)
    logEntry.ClearTextOnFocus = false
    logEntry.ReadOnly = true
    logEntry.TextSize = 9
    logEntry.Font = Enum.Font.Code
    logEntry.Parent = scrollFrame
    
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y)
end

-- Hooking (الاعتراض)
local rawmetatable = getrawmetatable(game)
local oldNamecall = rawmetatable.__namecall
setreadonly(rawmetatable, false)

rawmetatable.__namecall = newcclosure(function(self, ...)
    local method = getnamecallmethod()
    local args = {...}
    
    if isLogging and (method == "FireServer" or method == "InvokeServer") then
        task.spawn(function()
            addLog(method, self, args)
        end)
    end
    
    return oldNamecall(self, ...)
end)
setreadonly(rawmetatable, true)

-- ==================== تفعيل وظائف الأزرار ====================

startBtn.MouseButton1Click:Connect(function()
    isLogging = true
    statusLabel.Text = "STATUS: LOGGING ACTIVE"
    statusLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
end)

stopBtn.MouseButton1Click:Connect(function()
    isLogging = false
    statusLabel.Text = "STATUS: STOPPED"
    statusLabel.TextColor3 = Color3.fromRGB(255, 0, 0)
end)

copyAllBtn.MouseButton1Click:Connect(function()
    local allLogs = table.concat(loggedData, "\n")
    if setclipboard then
        setclipboard(allLogs)
        copyAllBtn.Text = "COPIED!"
        task.wait(1)
        copyAllBtn.Text = "COPY ALL LOGS"
    end
end)

clearBtn.MouseButton1Click:Connect(function()
    for _, child in pairs(scrollFrame:GetChildren()) do
        if child:IsA("TextBox") then child:Destroy() end
    end
    loggedData = {}
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    statusLabel.Text = "STATUS: CLEARED"
end)
