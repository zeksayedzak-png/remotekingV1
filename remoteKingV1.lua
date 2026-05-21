--[[
    SOVEREIGN REMOTE AUDITOR V9
    [+] MONITOR ALL REMOTE EVENTS & FUNCTIONS
    [+] AUTO-GENERATING EXECUTABLE CODE
    [+] FULL PATH & ARGUMENT LOGGING
]]--

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LogService = game:GetService("LogService")
local player = Players.LocalPlayer

local isLogging = false
local loggedData = {} -- مخزن البيانات للنسخ الكل

-- ==================== بناء الواجهة (UI) ====================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SovereignLoggerV9"
screenGui.Parent = player:WaitForChild("PlayerGui")
screenGui.ResetOnSpawn = false

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 400, 0, 450)
mainFrame.Position = UDim2.new(0.6, 0, 0.2, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Parent = screenGui
Instance.new("UICorner", mainFrame)

local title = Instance.new("TextLabel")
title.Text = "📡 REMOTE PACKET AUDITOR V9"
title.Size = UDim2.new(1, 0, 0, 40)
title.TextColor3 = Color3.fromRGB(0, 255, 150)
title.BackgroundTransparency = 1
title.Font = Enum.Font.Code
title.Parent = mainFrame

local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(0.9, 0, 0, 280)
scrollFrame.Position = UDim2.new(0.05, 0, 0.12, 0)
scrollFrame.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
scrollFrame.ScrollBarThickness = 4
scrollFrame.Parent = mainFrame
local layout = Instance.new("UIListLayout", scrollFrame)
layout.Padding = UDim.new(0, 5)

-- الأزرار التحكمية
local toggleBtn = Instance.new("TextButton")
toggleBtn.Text = "START LOGGING"
toggleBtn.Size = UDim2.new(0.43, 0, 0, 40)
toggleBtn.Position = UDim2.new(0.05, 0, 0.78, 0)
toggleBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
toggleBtn.TextColor3 = Color3.white
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.Parent = mainFrame
Instance.new("UICorner", toggleBtn)

local copyAllBtn = Instance.new("TextButton")
copyAllBtn.Text = "COPY ALL LOGS"
copyAllBtn.Size = UDim2.new(0.43, 0, 0, 40)
copyAllBtn.Position = UDim2.new(0.52, 0, 0.78, 0)
copyAllBtn.BackgroundColor3 = Color3.fromRGB(0, 80, 150)
copyAllBtn.TextColor3 = Color3.white
copyAllBtn.Font = Enum.Font.GothamBold
copyAllBtn.Parent = mainFrame
Instance.new("UICorner", copyAllBtn)

local clearBtn = Instance.new("TextButton")
clearBtn.Text = "CLEAR LOGS"
clearBtn.Size = UDim2.new(0.9, 0, 0, 35)
clearBtn.Position = UDim2.new(0.05, 0, 0.88, 0)
clearBtn.BackgroundColor3 = Color3.fromRGB(100, 0, 0)
clearBtn.TextColor3 = Color3.white
clearBtn.Parent = mainFrame
Instance.new("UICorner", clearBtn)

-- ==================== منطق التحليل البرمجي ====================

-- دالة تحويل البيانات لنصوص (Serialization)
local function serialize(val)
    if typeof(val) == "string" then return '"' .. val .. '"' end
    if typeof(val) == "Instance" then return val:GetFullName() end
    if typeof(val) == "table" then
        local str = "{"
        for k, v in pairs(val) do str = str .. tostring(k) .. "=" .. serialize(v) .. "," end
        return str .. "}"
    end
    return tostring(val)
end

-- إضافة لوج للواجهة
local function addLogToUI(method, remote, args)
    local argStr = ""
    for i, v in pairs(args) do argStr = argStr .. serialize(v) .. (i < #args and ", " or "") end
    
    local codeSnippet = string.format("game:%s:FireServer(%s)", remote:GetFullName(), argStr)
    table.insert(loggedData, codeSnippet)

    local logEntry = Instance.new("TextBox")
    logEntry.Text = codeSnippet
    logEntry.Size = UDim2.new(1, 0, 0, 30)
    logEntry.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    logEntry.TextColor3 = Color3.fromRGB(200, 200, 200)
    logEntry.ClearTextOnFocus = false
    logEntry.ReadOnly = true
    logEntry.TextSize = 10
    logEntry.Font = Enum.Font.Code
    logEntry.Parent = scrollFrame
    
    scrollFrame.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y)
end

-- ==================== عملية الاعتراض (The Hook) ====================
local rawmetatable = getrawmetatable(game)
local oldNamecall = rawmetatable.__namecall
setreadonly(rawmetatable, false)

rawmetatable.__namecall = newcclosure(function(self, ...)
    local method = getnamecallmethod()
    local args = {...}
    
    if isLogging and (method == "FireServer" or method == "InvokeServer") then
        task.spawn(function()
            addLogToUI(method, self, args)
        end)
    end
    
    return oldNamecall(self, ...)
end)

setreadonly(rawmetatable, true)

-- ==================== الأزرار والوظائف ====================

toggleBtn.MouseButton1Click:Connect(function()
    isLogging = not isLogging
    toggleBtn.Text = isLogging and "LOGGING: ON" or "LOGGING: OFF"
    toggleBtn.BackgroundColor3 = isLogging and Color3.fromRGB(0, 150, 0) or Color3.fromRGB(40, 40, 40)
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
end)
