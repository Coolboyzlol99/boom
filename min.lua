--[===[
Executor-ready Roblox Lua script. Paste into a Roblox executor.
It creates a UI, safe toggles, and simple auto movement features.
]===]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer or Players:GetPlayers()[1]
if not player then
    repeat
        player = Players:GetPlayers()[1]
        task.wait(0.1)
    until player
end

local playerGui = player:FindFirstChild("PlayerGui") or game:GetService("CoreGui")
if not playerGui then
    return
end

for _, gui in ipairs(playerGui:GetChildren()) do
    if gui.Name == "ReplicaAutoGui" then
        gui:Destroy()
    end
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ReplicaAutoGui"
if syn and syn.protect_gui then
    syn.protect_gui(screenGui)
end
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

local mainFrame = Instance.new("Frame")
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
mainFrame.Size = UDim2.new(0, 360, 0, 540)
mainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 28)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 52)
title.BackgroundTransparency = 1
title.Text = "Replica Executor UI"
title.TextColor3 = Color3.fromRGB(245, 245, 250)
title.Font = Enum.Font.GothamBold
title.TextSize = 20
title.Parent = mainFrame

local separator = Instance.new("Frame")
separator.Size = UDim2.new(1, 0, 0, 2)
separator.Position = UDim2.new(0, 0, 0, 54)
separator.BackgroundColor3 = Color3.fromRGB(70, 70, 90)
separator.BorderSizePixel = 0
separator.Parent = mainFrame

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -18, 1, -72)
scroll.Position = UDim2.new(0, 9, 0, 62)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 10
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.Parent = mainFrame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

local function createButton(text)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(44, 44, 60)
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(235, 235, 245)
    btn.Font = Enum.Font.Gotham
    btn.TextSize = 16
    btn.AutoButtonColor = true
    btn.Parent = scroll
    return btn
end

local function createToggle(text)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 42)
    container.BackgroundTransparency = 1
    container.Parent = scroll

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.7, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(225, 225, 235)
    label.Font = Enum.Font.Gotham
    label.TextSize = 16
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = container

    local toggle = Instance.new("TextButton")
    toggle.Size = UDim2.new(0.28, 0, 0.7, 0)
    toggle.Position = UDim2.new(0.72, 0, 0.15, 0)
    toggle.BackgroundColor3 = Color3.fromRGB(76, 76, 100)
    toggle.BorderSizePixel = 0
    toggle.TextColor3 = Color3.fromRGB(230, 230, 245)
    toggle.Font = Enum.Font.Gotham
    toggle.TextSize = 14
    toggle.Text = "Off"
    toggle.Parent = container

    return container, toggle
end

local function createMaterialSelector()
    local selectorFrame = Instance.new("Frame")
    selectorFrame.Size = UDim2.new(1, 0, 0, 140)
    selectorFrame.BackgroundTransparency = 1
    selectorFrame.Parent = scroll

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 24)
    label.BackgroundTransparency = 1
    label.Text = "Material Target"
    label.TextColor3 = Color3.fromRGB(225, 225, 235)
    label.Font = Enum.Font.Gotham
    label.TextSize = 17
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = selectorFrame

    local selectedLabel = Instance.new("TextLabel")
    selectedLabel.Size = UDim2.new(1, 0, 0, 24)
    selectedLabel.Position = UDim2.new(0, 0, 0, 26)
    selectedLabel.BackgroundTransparency = 1
    selectedLabel.Text = "Selected: Wood"
    selectedLabel.TextColor3 = Color3.fromRGB(200, 200, 220)
    selectedLabel.Font = Enum.Font.Gotham
    selectedLabel.TextSize = 15
    selectedLabel.TextXAlignment = Enum.TextXAlignment.Left
    selectedLabel.Parent = selectorFrame

    local buttonContainer = Instance.new("Frame")
    buttonContainer.Size = UDim2.new(1, 0, 0, 90)
    buttonContainer.Position = UDim2.new(0, 0, 0, 54)
    buttonContainer.BackgroundTransparency = 1
    buttonContainer.Parent = selectorFrame

    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.new(0.48, 0, 0, 32)
    grid.CellPadding = UDim2.new(0, 6, 0, 6)
    grid.Parent = buttonContainer

    local options = {"Wood", "Stone", "Iron", "Diamond", "Gold", "Obsidian"}
    local current = "Wood"

    for _, name in ipairs(options) do
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 32)
        b.BackgroundColor3 = Color3.fromRGB(40, 40, 56)
        b.BorderSizePixel = 0
        b.TextColor3 = Color3.fromRGB(230, 230, 245)
        b.Font = Enum.Font.Gotham
        b.TextSize = 14
        b.Text = name
        b.Parent = buttonContainer

        b.MouseButton1Click:Connect(function()
            current = name
            selectedLabel.Text = "Selected: " .. name
        end)
    end

    return selectorFrame, function()
        return current
    end
end

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(1, 0, 0, 24)
statusLabel.Position = UDim2.new(0, 0, 1, -26)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Status: ready"
statusLabel.TextColor3 = Color3.fromRGB(180, 180, 200)
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize = 14
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = mainFrame

local function updateCanvas()
    scroll.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 12)
end
layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvas)

local function getTargetPart(obj)
    if not obj then
        return nil
    end
    if obj:IsA("BasePart") then
        return obj
    end
    if obj:IsA("Model") then
        if obj.PrimaryPart then
            return obj.PrimaryPart
        end
        local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        if not hrp then
            return nil
        end
        local bestPart
        local bestDist = math.huge
        for _, part in ipairs(obj:GetDescendants()) do
            if part:IsA("BasePart") then
                local dist = (part.Position - hrp.Position).Magnitude
                if dist < bestDist then
                    bestDist = dist
                    bestPart = part
                end
            end
        end
        return bestPart
    end
    if obj:IsA("Accessory") or obj:IsA("Hat") then
        return obj:FindFirstChildWhichIsA("BasePart")
    end
    return nil
end

local function safeChar()
    local char = player.Character
    if not char then
        return nil
    end
    return char:FindFirstChild("HumanoidRootPart")
end

local function distanceBetween(obj)
    local hrp = safeChar()
    if not hrp then
        return math.huge
    end
    local target = getTargetPart(obj)
    if not target then
        return math.huge
    end
    return (target.Position - hrp.Position).Magnitude
end

local function matchesFilter(instance, lowerFilter)
    if not instance or not instance.Name then
        return false
    end
    local name = instance.Name:lower()
    if name:find(lowerFilter) then
        return true
    end
    if instance.Parent and instance.Parent.Name:lower():find(lowerFilter) then
        return true
    end
    if instance.Parent and instance.Parent.Parent and instance.Parent.Parent.Name:lower():find(lowerFilter) then
        return true
    end
    return false
end

local function findNearest(filter)
    local lowerFilter = filter:lower()
    local best
    local bestDist = math.huge
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if matchesFilter(obj, lowerFilter) then
            local target = getTargetPart(obj)
            if target then
                local dist = distanceBetween(target)
                if dist < bestDist then
                    bestDist = dist
                    best = obj
                end
            end
        end
    end
    return best
end

local function findNearestMaterial(materialName)
    local lowerMaterial = materialName:lower()
    local best
    local bestDist = math.huge
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") then
            local name = obj.Name:lower()
            local matName = obj.Material.Name:lower()
            if name:find(lowerMaterial) or matName == lowerMaterial then
                local dist = distanceBetween(obj)
                if dist < bestDist then
                    bestDist = dist
                    best = obj
                end
            end
        elseif obj:IsA("Model") and obj.Name:lower():find(lowerMaterial) then
            local target = getTargetPart(obj)
            if target then
                local dist = distanceBetween(target)
                if dist < bestDist then
                    bestDist = dist
                    best = obj
                end
            end
        end
    end
    return best
end

local function findNearestPlayer()
    local hrp = safeChar()
    if not hrp then
        return nil
    end
    local best
    local bestDist = math.huge
    for _, other in ipairs(Players:GetPlayers()) do
        if other ~= player and other.Character then
            local otherHrp = other.Character:FindFirstChild("HumanoidRootPart")
            if otherHrp then
                local dist = (otherHrp.Position - hrp.Position).Magnitude
                if dist < bestDist then
                    bestDist = dist
                    best = otherHrp
                end
            end
        end
    end
    return best
end

local function teleportTo(target)
    local hrp = safeChar()
    local part = getTargetPart(target)
    if not hrp or not part then
        return false
    end
    hrp.CFrame = part.CFrame + Vector3.new(0, 5, 0)
    return true
end

local state = {
    AutoRaid = false,
    AutoSea = false,
    AutoFarm = false,
    AutoTPFruit = false,
    AutoPvP = false,
    AutoBoss = false,
    AutoChest = false,
    AutoMaterial = false,
}

local function addToggle(name, labelText)
    local _, toggle = createToggle(labelText)
    local enabled = false
    toggle.MouseButton1Click:Connect(function()
        enabled = not enabled
        state[name] = enabled
        toggle.Text = enabled and "On" or "Off"
        toggle.BackgroundColor3 = enabled and Color3.fromRGB(95, 160, 95) or Color3.fromRGB(75, 75, 98)
        statusLabel.Text = "Status: " .. labelText .. " " .. (enabled and "enabled" or "disabled")
    end)
end

addToggle("AutoRaid", "Auto Raid")
addToggle("AutoSea", "Auto Sea Events")
addToggle("AutoFarm", "Auto Farm Fruits")
addToggle("AutoTPFruit", "Auto TP to Fruits")
addToggle("AutoPvP", "Auto PvP")
addToggle("AutoBoss", "Auto Boss Farm")
addToggle("AutoChest", "Auto Chest Collect")
addToggle("AutoMaterial", "Auto Farm Material")

local materialSelector, getMaterial = createMaterialSelector()

local function setStatus(text)
    statusLabel.Text = "Status: " .. text
end

local function runFeature()
    if not safeChar() then
        return
    end

    if state.AutoRaid then
        local raidTarget = findNearest("raid") or findNearest("boss") or findNearest("skull") or findNearest("raidboss") or findNearest("naval")
        if raidTarget then
            local part = getTargetPart(raidTarget)
            if part then
                local hrp = safeChar()
                if hrp then
                    -- teleport slightly above the boss to avoid clipping
                    hrp.CFrame = part.CFrame + Vector3.new(0, 5, 0)
                end

                -- try to equip any available tool and activate it
                local tool = (player.Character and player.Character:FindFirstChildOfClass("Tool")) or player.Backpack:FindFirstChildOfClass("Tool")
                if tool then
                    pcall(function()
                        if tool.Parent ~= player.Character then
                            tool.Parent = player.Character
                        end
                        if typeof(tool.Activate) == "function" then
                            tool:Activate()
                        end
                    end)
                end

                setStatus("AutoRaid: engaging " .. raidTarget.Name)
                return
            end
        end
    end

    if state.AutoSea then
        local seaTarget = findNearest("sea") or findNearest("event") or findNearest("wave") or findNearest("ship") or findNearest("naval")
        if seaTarget then
            teleportTo(seaTarget)
            setStatus("AutoSea: moving to " .. seaTarget.Name)
            return
        end
    end

    if state.AutoFarm then
        local fruit = findNearest("fruit") or findNearest("mysteryfruit") or findNearest("fruitspawn")
        if fruit then
            teleportTo(fruit)
            setStatus("AutoFarm: farming " .. fruit.Name)
            return
        end
    end

    if state.AutoTPFruit then
        local fruit = findNearest("fruit") or findNearest("mysteryfruit") or findNearest("fruitspawn")
        if fruit then
            teleportTo(fruit)
            setStatus("AutoTPFruit: to " .. fruit.Name)
            return
        end
    end

    if state.AutoBoss then
        local bossPart = findNearest("boss") or findNearest("dragon") or findNearest("raid") or findNearest("giant") or findNearest("snake")
        if bossPart then
            teleportTo(bossPart)
            setStatus("AutoBoss: to " .. bossPart.Name)
            return
        end
    end

    if state.AutoChest then
        local chest = findNearest("chest")
        if chest then
            teleportTo(chest)
            setStatus("AutoChest: to " .. chest.Name)
            return
        end
    end

    if state.AutoMaterial then
        local mat = getMaterial()
        local part = findNearestMaterial(mat)
        if part then
            teleportTo(part)
            setStatus("AutoMaterial: to " .. mat)
            return
        end
    end

    if state.AutoPvP then
        local target = findNearestPlayer()
        if target then
            teleportTo(target)
            setStatus("AutoPvP: chasing player")
            return
        end
    end
end

local lastTick = 0
RunService.Heartbeat:Connect(function(step)
    lastTick = lastTick + step
    if lastTick < 0.3 then
        return
    end
    lastTick = 0
    if player and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
        pcall(runFeature)
    end
end)

createButton("Teleport to Nearest Fruit").MouseButton1Click:Connect(function()
    local fruit = findNearest("fruit")
    if fruit then
        teleportTo(fruit)
        setStatus("Teleported to " .. fruit.Name)
    else
        setStatus("No fruit found")
    end
end)

createButton("Teleport to Nearest Chest").MouseButton1Click:Connect(function()
    local chest = findNearest("chest")
    if chest then
        teleportTo(chest)
        setStatus("Teleported to " .. chest.Name)
    else
        setStatus("No chest found")
    end
end)

createButton("Teleport to Nearest Boss").MouseButton1Click:Connect(function()
    local boss = findNearest("boss") or findNearest("dragon")
    if boss then
        teleportTo(boss)
        setStatus("Teleported to " .. boss.Name)
    else
        setStatus("No boss found")
    end
end)

createButton("Teleport to Nearest Player").MouseButton1Click:Connect(function()
    local target = findNearestPlayer()
    if target then
        teleportTo(target)
        setStatus("Teleported to nearest player")
    else
        setStatus("No player found")
    end
end)

createButton("Refresh UI").MouseButton1Click:Connect(function()
    updateCanvas()
    setStatus("UI refreshed")
end)

updateCanvas()
setStatus("Ready")
