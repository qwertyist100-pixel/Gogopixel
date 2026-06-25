-- ГЛУБОКИЙ СКАНЕР v2
local Players = game:GetService("Players")

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = game:GetService("CoreGui")

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0.92, 0, 0.75, 0)
Frame.Position = UDim2.new(0.04, 0, 0.12, 0)
Frame.BackgroundColor3 = Color3.fromRGB(10, 10, 20)
Frame.BackgroundTransparency = 0.05
Frame.Parent = ScreenGui
Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 36)
Title.BackgroundColor3 = Color3.fromRGB(25, 25, 45)
Title.Text = "🔍 Глубокий сканер"
Title.TextColor3 = Color3.fromRGB(200, 200, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14
Title.Parent = Frame
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 12)

local Scroll = Instance.new("ScrollingFrame")
Scroll.Size = UDim2.new(1, -12, 1, -48)
Scroll.Position = UDim2.new(0, 6, 0, 42)
Scroll.BackgroundTransparency = 1
Scroll.ScrollBarThickness = 4
Scroll.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 200)
Scroll.Parent = Frame

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 1)
Layout.Parent = Scroll

local function addLine(txt, col)
    local L = Instance.new("TextLabel")
    L.Size = UDim2.new(1, -8, 0, 20)
    L.BackgroundTransparency = 1
    L.Text = txt
    L.TextColor3 = col or Color3.fromRGB(200, 200, 200)
    L.Font = Enum.Font.Gotham
    L.TextSize = 10
    L.TextXAlignment = Enum.TextXAlignment.Left
    L.TextTruncate = Enum.TextTruncate.AtEnd
    L.Parent = Scroll
    Scroll.CanvasSize = UDim2.new(0,0,0, Layout.AbsoluteContentSize.Y + 10)
end

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 28)
CloseBtn.Position = UDim2.new(1, -34, 0, 4)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255,255,255)
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.AutoButtonColor = false
CloseBtn.ZIndex = 10
CloseBtn.Parent = Frame
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(1, 0)
CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

-- Ключевые слова одежды
local clothWords = {
    "shirt","pant","tshirt","jacket","hoodie","dress",
    "shoe","boot","hat","cap","cloth","wear","outfit",
    "top","bottom","coat","vest","skirt","sweater",
    "rarity","item","drop","spawn","collect","pick"
}

local function hasClothWord(name)
    local n = name:lower()
    for _, w in ipairs(clothWords) do
        if n:find(w) then return true, w end
    end
    return false, nil
end

addLine("=== ReplicatedStorage ===", Color3.fromRGB(255,200,50))
local RS = game:GetService("ReplicatedStorage")
for _, obj in ipairs(RS:GetDescendants()) do
    local found, word = hasClothWord(obj.Name)
    if found then
        addLine("  ✅ RS/" .. obj.Name .. " [" .. obj.ClassName .. "] keyword:" .. word, Color3.fromRGB(80,255,120))
    end
end

addLine("=== ServerStorage (если видно) ===", Color3.fromRGB(255,200,50))
pcall(function()
    local SS = game:GetService("ServerStorage")
    for _, obj in ipairs(SS:GetDescendants()) do
        local found, word = hasClothWord(obj.Name)
        if found then
            addLine("  ✅ SS/" .. obj.Name .. " [" .. obj.ClassName .. "] keyword:" .. word, Color3.fromRGB(80,255,120))
        end
    end
end)

addLine("=== Workspace (все потомки с ключ. словами) ===", Color3.fromRGB(255,200,50))
local count = 0
for _, obj in ipairs(workspace:GetDescendants()) do
    local found, word = hasClothWord(obj.Name)
    if found and (obj:IsA("Model") or obj:IsA("BasePart") or obj:IsA("Folder")) then
        -- Проверяем не игрок ли
        local isPlayer = false
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character and obj:IsDescendantOf(p.Character) then
                isPlayer = true break
            end
        end
        if not isPlayer then
            local parent = obj.Parent and obj.Parent.Name or "?"
            addLine("  📦 [" .. parent .. "] " .. obj.Name .. " [" .. obj.ClassName .. "] (" .. word .. ")", Color3.fromRGB(120,200,255))
            count += 1
            if count >= 60 then
                addLine("  ...обрезано (слишком много)", Color3.fromRGB(150,150,150))
                break
            end
        end
    end
end

addLine("=== Атрибуты у объектов workspace ===", Color3.fromRGB(255,200,50))
local attrCount = 0
for _, obj in ipairs(workspace:GetDescendants()) do
    local attrs = obj:GetAttributes()
    local attrStr = ""
    for k, v in pairs(attrs) do
        attrStr = attrStr .. k .. "=" .. tostring(v) .. " "
    end
    if attrStr ~= "" then
        local isPlayer = false
        for _, p in ipairs(Players:GetPlayers()) do
            if p.Character and obj:IsDescendantOf(p.Character) then
                isPlayer = true break
            end
        end
        if not isPlayer then
            addLine("  🏷 " .. obj.Name .. ": " .. attrStr, Color3.fromRGB(255,180,80))
            attrCount += 1
            if attrCount >= 40 then
                addLine("  ...обрезано", Color3.fromRGB(150,150,150))
                break
            end
        end
    end
end

addLine("✅ Сканирование завершено!", Color3.fromRGB(80,255,120))
