--[[
    SOVEREIGN REMOTE AUDITOR V11 - ULTIMATE MOBILE EDITION
    OPTIMIZED FOR: DELTA EXECUTOR
    LOCATION: CORE GUI (ANTI-DELETE)
]]--

local game = game
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local LogService = game:GetService("LogService")

-- منع التكرار
if CoreGui:FindFirstChild("SovereignRemoteV11") then
    CoreGui.SovereignRemoteV11:Destroy()
end

local isLogging = false
local loggedData = {}

-- ==================== بناء الواجهة (UI) ====================
local sg = Instance.new("ScreenGui")
sg.Name = "SovereignRemoteV11"
sg.Parent = CoreGui
sg.ResetOnSpawn = false

local main = Instance.new("Frame")
main.Name = "MainFrame"
main.Size = UDim2.new(0, 320, 0, 380)
main.Position = UDim2.new(0.5, -160, 0.3, 0)
main.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true -- يعمل على دلتا
main.Parent = sg
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

local title = Instance.new("TextLabel")
title.Text = "📡 REMOTE AUDITOR V11"
title.Size = UDim2.new(1, 0, 0, 35)
title.TextColor3 = Color3.fromRGB(0, 255, 150)
title.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
title.Font = Enum.Font.Code
title.TextSize = 14
title.Parent = main
Instance.new("UICorner", title)

local container = Instance.new("ScrollingFrame")
container.Size = UDim2.new(0.92, 0, 0.45, 0)
container.Position = UDim2.new(0.04, 0, 0.12, 0)
container.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
container.CanvasSize = UDim2.new(0, 0, 0, 0)
container.ScrollBarThickness = 2
container.Parent = main
local layout = Instance.new("UIListLayout", container)
layout.Padding = UDim.new(0, 3)

-- دالة إضافة السجلات
local function addLog(text)
    local box = Instance.new("TextBox")
    box.Text = text
    box.Size = UDim2.new(1, 0, 0, 25)
    box.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    box.TextColor3 = Color3.fromRGB(255, 255, 255)
    box.TextSize = 10
    box.Font = Enum.Font.Code
    box.ClearTextOnFocus = false
    box.ReadOnly = true
    box.TextXAlignment = Enum.TextXAlignment.Left
    box.Parent = container
    
    table.insert(loggedData, text)
    container.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y)
    container.CanvasPosition = Vector2.new(0, layout.AbsoluteContentSize.Y)
end

-- ==================== الأزرار ====================

local function createBtn(text, pos, color)
    local btn = Instance.new("TextButton")
    btn.Text = text
    btn.Size = UDim2.new(0.44, 0, 0.1, 0)
    btn.Position = pos
    btn.BackgroundColor3 = color
    btn.TextColor3 = Color3.white
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 12
    btn.Parent = main
    Instance.new("UICorner", btn)
    return btn
end

local startBtn = createBtn("START", UDim2.new(0.04, 0, 0.6, 0), Color3.fromRGB(0, 150, 0))
local stopBtn = createBtn("STOP", UDim2.new(0.52, 0, 0.6, 0), Color3.fromRGB(150, 0, 0))
local copyBtn = createBtn("COPY ALL", UDim2.new(0.04, 0, 0.72, 0), Color3.fromRGB(0, 100, 200))
local clearBtn = createBtn("CLEAR", UDim2.new(0.52, 0, 0.72, 0), Color3.fromRGB(40, 40, 40))

local status = Instance.new("TextLabel")
status.Text = "STATUS: IDLE"
status.Size = UDim2.new(1, 0, 0.1, 0)
status.Position = UDim2.new(0, 0, 0.85, 0)
status.TextColor3 = Color3.fromRGB(150, 150, 150)
status.BackgroundTransparency = 1
status.TextSize = 12
status.Parent = main

-- ==================== المحرك (Logging Logic) ====================

local function formatArg(v)
    if typeof(v) == "string" then return '"'..v..'"' end
    if typeof(v) == "Instance" then return v:GetFullName() end
    if typeof(v) == "Vector3" then return "Vector3.new("..math.floor(v.X)..","..math.floor(v.Y)..","..math.floor(v.Z)..")" end
    if typeof(v) == "table" then return "table/data" end
    return tostring(v)
end

-- Hooking using hookmetamethod (Stronger & Faster)
local oldNamecall
oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    local args = {...}
    
    if isLogging and (method == "FireServer" or method == "InvokeServer") then
        local argTable = {}
        for i, v in pairs(args) do table.insert(argTable, formatArg(v)) end
        
        local logString = string.format("game.%s:%s(%s)", self:GetFullName(), method, table.concat(argTable, ", "))
        
        -- تجاهل بعض الريموتات المزعجة (اختياري)
        if not string.find(logString, "Sound") and not string.find(logString, "Chat") then
            task.spawn(function() addLog(logString) end)
        end
    end
    return oldNamecall(self, ...)
end)

-- ==================== برمجة الأزرار ====================

startBtn.MouseButton1Click:Connect(function()
    isLogging = true
    status.Text = "STATUS: LOGGING..."
    status.TextColor3 = Color3.fromRGB(0, 255, 0)
end)

stopBtn.MouseButton1Click:Connect(function()
    isLogging = false
    status.Text = "STATUS: STOPPED"
    status.TextColor3 = Color3.fromRGB(255, 0, 0)
end)

clearBtn.MouseButton1Click:Connect(function()
    for _, v in pairs(container:GetChildren()) do
        if v:IsA("TextBox") then v:Destroy() end
    end
    loggedData = {}
    container.CanvasSize = UDim2.new(0, 0, 0, 0)
end)

copyBtn.MouseButton1Click:Connect(function()
    if setclipboard then
        setclipboard(table.concat(loggedData, "\n"))
        copyBtn.Text = "COPIED!"
        task.wait(1)
        copyBtn.Text = "COPY ALL"
    end
end)

print("Sovereign V11 Loaded Successfully")
