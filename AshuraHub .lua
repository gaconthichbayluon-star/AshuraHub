-- ShiriusHub V27 - SUPER UPDATE (May 2025)
-- NEW FEATURES: Auto Buy Fruit • Auto Quest • Teleport • Auto Eat • Anti-AFK
-- Author: Shirius | Safe for V27 | Uses Official Remotes Only

if getgenv().ShiriusHub_V27_Updated then
    warn("❗ ShiriusHub đã được tải rồi!")
    return
end
getgenv().ShiriusHub_V27_Updated = true

-- === SERVICES ===
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

-- Wait for game to load
ReplicatedStorage:WaitForChild("Remotes", 15)
Workspace:WaitForChild("Map", 10)

-- === REMOTES (V27 CONFIRMED) ===
local Remote_Skill = ReplicatedStorage.Remotes.Skill
local Remote_UseItem = ReplicatedStorage.Remotes.UseItem
local Remote_RequestQuest = ReplicatedStorage.Remotes.RequestQuest
local Remote_BuyFruit = ReplicatedStorage.Remotes.BuyFruit

-- === CONFIG ===
local Hub = {
    Enabled = true,
    AutoFarm = true,
    AutoSkill = true,
    AutoQuest = true,
    AutoBuyFruit = true,
    AutoEatFruit = true,
    Teleport = false,
    AntiAFK = true,
    FixLag = true,
    ShowInfo = true,
    FarmMode = "All",
    MaxRange = 35,
    Delay = 0.75,
    MobLevelTolerance = 200
}

-- === TELEPORT POSITIONS (by level) ===
local FarmZones = {
    [0] = CFrame.new(100, 50, 100), -- Starter Town
    [100] = CFrame.new(1050, 150, 1480), -- Jungle
    [300] = CFrame.new(-1800, 150, -1000), -- Snow Mountain
    [600] = CFrame.new(3500, 300, 4000), -- Hot & Cold
    [1000] = CFrame.new(-4000, 400, -3000), -- Ice Raid
    [1500] = CFrame.new(5000, 500, 6000) -- Flame Raid
}

-- === UI ===
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ShiriusHub_V27_UI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = game:GetService("CoreGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 340, 0, 380)
MainFrame.Position = UDim2.new(0, 20, 0, 20)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundTransparency = 1
Title.Text = "ShiriusHub • V27 SUPER UPDATE"
Title.TextColor3 = Color3.fromRGB(100, 220, 255)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.Parent = MainFrame

local InfoLabel = Instance.new("TextLabel")
InfoLabel.Size = UDim2.new(1, -10, 0, 100)
InfoLabel.Position = UDim2.new(0, 5, 0, 40)
InfoLabel.BackgroundTransparency = 1
InfoLabel.Text = "Đang khởi tạo..."
InfoLabel.TextColor3 = Color3.fromRGB(230, 230, 255)
InfoLabel.Font = Enum.Font.Gotham
InfoLabel.TextSize = 14
InfoLabel.TextYAlignment = Enum.TextYAlignment.Top
InfoLabel.Parent = MainFrame

-- Toggle Creator
local function CreateToggle(name, y, default, callback)
    local state = default
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 24)
    btn.Position = UDim2.new(0, 5, 0, y)
    btn.Text = name .. ": " .. (state and "BẬT" or "TẮT")
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 13
    btn.Parent = MainFrame
    btn.MouseButton1Click:Connect(function()
        state = not state
        btn.Text = name .. ": " .. (state and "BẬT" or "TẮT")
        callback(state)
    end)
    return btn
end

-- Toggles
CreateToggle("✅ Auto Farm", 150, Hub.AutoFarm, function(v) Hub.AutoFarm = v end)
CreateToggle("🌀 Auto Skill", 175, Hub.AutoSkill, function(v) Hub.AutoSkill = v end)
CreateToggle("📜 Auto Quest", 200, Hub.AutoQuest, function(v) Hub.AutoQuest = v end)
CreateToggle("🍎 Auto Buy Fruit", 225, Hub.AutoBuyFruit, function(v) Hub.AutoBuyFruit = v end)
CreateToggle("🍽️ Auto Eat Fruit", 250, Hub.AutoEatFruit, function(v) Hub.AutoEatFruit = v end)
CreateToggle("🛡️ Anti-AFK", 275, Hub.AntiAFK, function(v) Hub.AntiAFK = v end)
CreateToggle("⚡ Fix Lag", 300, Hub.FixLag, function(v)
    Hub.FixLag = v
    if v then
        pcall(function()
            game.Lighting.FogEnd = 1e5
            game.Lighting.GlobalShadows = false
            setfpscap(144)
        end)
    end
end)

-- Teleport Button
local TPBtn = Instance.new("TextButton")
TPBtn.Size = UDim2.new(1, -10, 0, 25)
TPBtn.Position = UDim2.new(0, 5, 0, 330)
TPBtn.Text = "📍 Teleport to Farm Zone"
TPBtn.BackgroundColor3 = Color3.fromRGB(60, 80, 120)
TPBtn.TextColor3 = Color3.fromRGB(255, 255, 200)
TPBtn.Font = Enum.Font.GothamBold
TPBtn.TextSize = 13
TPBtn.Parent = MainFrame
TPBtn.MouseButton1Click:Connect(function()
    local level = LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data.Level.Value or 0
    local targetCF = FarmZones[0]
    for lvl, cf in pairs(FarmZones) do
        if level >= lvl then targetCF = cf end
    end
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        LocalPlayer.Character.HumanoidRootPart.CFrame = targetCF
        warn("✅ Đã teleport đến khu farm phù hợp!")
    end
end)

-- === UTILS ===
local function formatNumber(n)
    if n >= 1e9 then return string.format("%.1fB", n/1e9)
    elseif n >= 1e6 then return string.format("%.1fM", n/1e6)
    elseif n >= 1e3 then return string.format("%.1fK", n/1e3)
    else return tostring(n) end
end

local function getPlayerLevel()
    return LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Level") and LocalPlayer.Data.Level.Value or 0
end

local function getEquippedTool()
    local char = LocalPlayer.Character
    if not char then return nil, "Melee" end
    for _, v in pairs(char:GetChildren()) do
        if v:IsA("Tool") and v:FindFirstChild("Item") then
            local name = v.Item.Value
            if name:find("Fruit") then return v, "Fruit"
            elseif name:find("Gun") then return v, "Gun"
            elseif name:find("Sword") then return v, "Sword"
            else return v, "Melee" end
        end
    end
    return nil, "Melee"
end

local function getClosestMob()
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return nil end
    local root = char.HumanoidRootPart
    local playerLevel = getPlayerLevel()
    local closest, dist = nil, math.huge
    for _, mob in pairs(Workspace.Enemies:GetChildren()) do
        if mob:FindFirstChild("Humanoid") and mob.Humanoid.Health > 0 and mob:FindFirstChild("HumanoidRootPart") then
            local d = (root.Position - mob.HumanoidRootPart.Position).Magnitude
            if d <= Hub.MaxRange and d < dist then
                local mobLevel = tonumber(mob.Name:match("%d+")) or 0
                if math.abs(mobLevel - playerLevel) <= Hub.MobLevelTolerance then
                    dist = d
                    closest = mob
                end
            end
        end
    end
    return closest
end

-- === AUTO QUEST ===
spawn(function()
    while wait(10) do
        if not Hub.AutoQuest then continue end
        pcall(function()
            Remote_RequestQuest:FireServer()
        end)
    end
end)

-- === AUTO BUY FRUIT ===
spawn(function()
    while wait(15) do
        if not Hub.AutoBuyFruit then continue end
        local level = getPlayerLevel()
        if level >= 250 then -- Only buy if high enough level
            pcall(function()
                Remote_BuyFruit:FireServer()
            end)
        end
    end
end)

-- === AUTO EAT FRUIT ===
spawn(function()
    while wait(3) do
        if not Hub.AutoEatFruit then continue end
        local char = LocalPlayer.Character
        if not char then continue end
        for _, child in pairs(char:GetChildren()) do
            if child:IsA("Tool") and child:FindFirstChild("Item") and child.Item.Value:find("Fruit") then
                if not child:FindFirstChild("IsActivated") or not child.IsActivated.Value then
                    pcall(function()
                        Remote_UseItem:FireServer(child.Item.Value)
                    end)
                    wait(1)
                end
            end
        end
    end
end)

-- === ANTI-AFK ===
spawn(function()
    while wait(60) do
        if not Hub.AntiAFK then continue end
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            -- Tiny movement to prevent AFK kick
            local root = char.HumanoidRootPart
            root.Velocity = Vector3.new(0, 0, 0)
            root.CFrame = root.CFrame * CFrame.new(0.1, 0, 0)
            wait(0.1)
            root.CFrame = root.CFrame * CFrame.new(-0.1, 0, 0)
        end
    end
end)

-- === AUTO FARM & SKILL ===
spawn(function()
    while wait(Hub.Delay) do
        if not (Hub.AutoFarm or Hub.AutoSkill) then continue end
        local char = LocalPlayer.Character
        if not char or char.Humanoid.Health <= 0 then continue end
        local mob = getClosestMob()
        if not mob then continue end
        local _, weaponType = getEquippedTool()
        if Hub.FarmMode ~= "All" and Hub.FarmMode ~= weaponType then continue end
        local root = char.HumanoidRootPart
        if root then
            root.CFrame = CFrame.lookAt(root.Position, mob.HumanoidRootPart.Position + Vector3.new(0, 2, 0))
        end
        if Hub.AutoSkill then
            pcall(function()
                Remote_Skill:FireServer("Basic", mob.HumanoidRootPart.Position)
            end)
        end
    end
end)

-- === PLAYER INFO ===
spawn(function()
    while wait(1) do
        local level = getPlayerLevel()
        local _, weapon = getEquippedTool()
        local bounty = LocalPlayer:FindFirstChild("Data") and LocalPlayer.Data:FindFirstChild("Bounty") and LocalPlayer.Data.Bounty.Value or 0
        local mastery = 0
        local masteryFolder = LocalPlayer:FindFirstChild("Mastery") or LocalPlayer:FindFirstChild("Stats")
        if masteryFolder then
            local m = masteryFolder:FindFirstChild(weapon .. "Mastery") or masteryFolder:FindFirstChild(weapon)
            mastery = m and math.floor(m.Value) or 0
        end
        InfoLabel.Text = string.format(
            "👤 %s\n📊 Level: %d\n💰 Bounty: %s\n⚔️ Vũ khí: %s\n📈 Mastery: %s\n🛠️ Chế độ: %s",
            LocalPlayer.Name, level, "$" .. formatNumber(bounty), weapon, formatNumber(mastery), Hub.FarmMode
        )
    end
end)

-- === FINAL INIT ===
if Hub.FixLag then
    pcall(function()
        game.Lighting.FogEnd = 1e5
        game.Lighting.GlobalShadows = false
        setfpscap(144)
    end)
end

warn("✅ ShiriusHub V27 – ĐÃ CẬP NHẬT TÍNH NĂNG MỚI!")
warn("✨ Mới: Auto Quest, Auto Buy Fruit, Teleport, Auto Eat, Anti-AFK")