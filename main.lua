-- LocalScript — Cristopher Hub | Eggs Rarity Farm (TP Rápido Instantáneo + Anti-Gameplay Paused)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Lighting = game:GetService("Lighting")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- ── ANTI-GAMEPLAY PAUSED (SIN FRENAR EL TP) ──────────────
local function clearPauseOverlay()
pcall(function()
if player.GameplayPaused then
player.GameplayPaused = false
end
end)
pcall(function()
local robloxGui = CoreGui:FindFirstChild("RobloxGui")
if robloxGui then
for _, obj in ipairs(robloxGui:GetDescendants()) do
if obj:IsA("GuiObject") then
local n = obj.Name:lower()
if n:find("pause") or n:find("streaming") then
obj.Visible = false
end
end
end
end
end)
pcall(function()
for _, fx in ipairs(Lighting:GetChildren()) do
if fx:IsA("BlurEffect") and fx.Name:lower():find("pause") then
fx.Enabled = false
end
end
end)
end

pcall(function()
player:GetPropertyChangedSignal("GameplayPaused"):Connect(clearPauseOverlay)
end)

RunService.Heartbeat:Connect(function()
if player.GameplayPaused then
clearPauseOverlay()
end
end)

-- ── RAREZAS EN WORKSPACE.SPAWNEDEGGS ──────────────────────
local RARITIES = {
{ Id = "Admin", Label = "Admin", Path = { "SpawnedEggs", "Admin" } },
{ Id = "Common", Label = "Common", Path = { "SpawnedEggs", "Common" } },
{ Id = "Dragon", Label = "Dragon", Path = { "SpawnedEggs", "Dragon" } },
{ Id = "Epic", Label = "Epic", Path = { "SpawnedEggs", "Epic" } },
{ Id = "Legendary", Label = "Legendary", Path = { "SpawnedEggs", "Legendary" } },
{ Id = "LegendaryPlatformEggs", Label = "Legendary Platform", Path = { "SpawnedEggs", "LegendaryPlatformEggs" } },
{ Id = "Mythic", Label = "Mythic", Path = { "SpawnedEggs", "Mythic" } },
{ Id = "MythicPlatformEggs", Label = "Mythic Platform", Path = { "SpawnedEggs", "MythicPlatformEggs" } },
{ Id = "Rainbow", Label = "Rainbow", Path = { "SpawnedEggs", "Rainbow" } },
{ Id = "Rare", Label = "Rare", Path = { "SpawnedEggs", "Rare" } },
{ Id = "Secret", Label = "Secret", Path = { "SpawnedEggs", "Secret" } },
{ Id = "Volcanic", Label = "Volcanic", Path = { "SpawnedEggs", "Rare", "Volcanic" } },
}

-- Tiempos ultrarrápidos
local GRAB_DELAY = 0.08
local LOOP_DELAY = 0.12

-- ── TELETRANSPORTE RÁPIDO INSTANTÁNEO ────────────────────
local function getRoot()
local char = player.Character
if not char then return nil, nil end
return char, char:FindFirstChild("HumanoidRootPart")
end

local function getInstanceCFrame(inst)
if not inst then return nil end
if inst:IsA("BasePart") then
return inst.CFrame + Vector3.new(0, (inst.Size.Y * 0.5) + 3, 0)
elseif inst:IsA("Model") then
local piv = inst.PrimaryPart and inst.PrimaryPart.CFrame or inst:GetPivot()
return piv + Vector3.new(0, 3, 0)
else
local part = inst:FindFirstChildWhichIsA("BasePart", true)
if part then
return part.CFrame + Vector3.new(0, (part.Size.Y * 0.5) + 3, 0)
end
end
return nil
end

local function findByPath(pathList)
local cur = workspace
for _, seg in ipairs(pathList) do
if not cur then return nil end
cur = cur:FindFirstChild(seg)
end
return cur
end

local function teleportToCFrame(cf)
local char, root = getRoot()
if not char or not root or not cf then return false end

local hum = char:FindFirstChildOfClass("Humanoid")
if hum then
hum.PlatformStand = false
if hum:GetState() == Enum.HumanoidStateType.Seated then
hum.Sit = false
end
end

root.Anchored = false
root.AssemblyLinearVelocity = Vector3.zero
root.AssemblyAngularVelocity = Vector3.zero

-- TP directo instantáneo (sin pasos ni frenos)
char:PivotTo(cf)
clearPauseOverlay()

-- Pre-carga asíncrona en segundo plano sin bloquear el hilo
task.spawn(function()
pcall(function()
if player.RequestStreamAroundAsync then
player:RequestStreamAroundAsync(cf.Position)
end
end)
clearPauseOverlay()
end)

return true
end

local function returnToSpawnLocation()
local spawnLoc = findByPath({ "Spawn", "SpawnLocation" })
local cf = getInstanceCFrame(spawnLoc)
if cf then
return teleportToCFrame(cf)
end
return false
end

-- ── BÚSQUEDA Y RECOLECCIÓN RÁPIDA DE EGGS ────────────────
local function getEggsInRarity(rarityEntry)
local list = {}
local folder = findByPath(rarityEntry.Path)
if not folder then return list end

local seen = {}
for _, child in ipairs(folder:GetChildren()) do
if (child:IsA("Model") or child:IsA("BasePart")) and not seen[child] then
if getInstanceCFrame(child) then
seen[child] = true
table.insert(list, {
Name = child.Name,
RarityLabel = rarityEntry.Label,
Target = child,
})
end
end
end

for _, desc in ipairs(folder:GetDescendants()) do
if desc:IsA("ProximityPrompt") then
local holder = desc:FindFirstAncestorOfClass("Model")
if not holder or holder == folder then
holder = desc.Parent
end
if holder and holder ~= folder and not seen[holder] and getInstanceCFrame(holder) then
seen[holder] = true
table.insert(list, {
Name = holder.Name,
RarityLabel = rarityEntry.Label,
Target = holder,
})
end
end
end

return list
end

local function grabEggAndReturn(obj)
if not obj or not obj.Parent then return false end
local cf = getInstanceCFrame(obj)
if not cf then return false end

-- 1. TP instantáneo al Egg
teleportToCFrame(cf)

-- 2. Disparo inmediato de Prompt / Click / contacto físico
for _, desc in ipairs(obj:GetDescendants()) do
if desc:IsA("ProximityPrompt") then
pcall(function()
if fireproximityprompt then
fireproximityprompt(desc)
else
desc:InputHoldBegin()
task.wait(0.03)
desc:InputHoldEnd()
end
end)
elseif desc:IsA("ClickDetector") then
pcall(function()
if fireclickdetector then
fireclickdetector(desc)
end
end)
end
end

local char = getRoot()
local targetPart = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
if char and targetPart then
char:PivotTo(targetPart.CFrame)
end

task.wait(GRAB_DELAY)

-- 3. TP instantáneo de vuelta a workspace.Spawn.SpawnLocation
returnToSpawnLocation()
return true
end

-- ── ESTADO DE RAREZAS SELECCIONADAS Y AUTOFARM ───────────
local selectedRarities = {
Common = true,
Rare = true,
Epic = true,
Legendary = true,
Mythic = true,
Secret = true,
Admin = true,
}

local autoFarmEnabled = false
local autoFarmThread = nil

local function getSelectedRarityEntries()
local out = {}
for _, r in ipairs(RARITIES) do
if selectedRarities[r.Id] then
table.insert(out, r)
end
end
return out
end

local function getSelectedSummary()
local chosen = getSelectedRarityEntries()
if #chosen == 0 then
return "Ninguna rareza"
elseif #chosen == #RARITIES then
return "Todas las rarezas"
elseif #chosen <= 2 then
local names = {}
for _, r in ipairs(chosen) do
table.insert(names, r.Label)
end
return table.concat(names, ", ")
else
return string.format("%d rarezas elegidas", #chosen)
end
end

local function ensureAutoFarmLoop()
if autoFarmThread then return end
autoFarmThread = task.spawn(function()
while autoFarmEnabled do
clearPauseOverlay()
local chosen = getSelectedRarityEntries()
for _, r in ipairs(chosen) do
if not autoFarmEnabled then break end
if selectedRarities[r.Id] then
local eggs = getEggsInRarity(r)
for _, item in ipairs(eggs) do
if not autoFarmEnabled or not selectedRarities[r.Id] then break end
if item.Target and item.Target.Parent then
pcall(grabEggAndReturn, item.Target)
task.wait(0.05)
end
end
end
end
task.wait(LOOP_DELAY)
end
autoFarmThread = nil
end)
end

local function setAutoFarmEnabled(state)
autoFarmEnabled = state
if state then
clearPauseOverlay()
ensureAutoFarmLoop()
else
if autoFarmThread then
pcall(task.cancel, autoFarmThread)
autoFarmThread = nil
end
end
end

-- ── INTERFAZ (DARK / RED + BARRA DE RAREZAS) ─────────────
pcall(function()
if playerGui:FindFirstChild("CristopherEggsRarity_Gui") then
playerGui.CristopherEggsRarity_Gui:Destroy()
end
end)

local gui = Instance.new("ScreenGui")
gui.Name = "CristopherEggsRarity_Gui"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local PANEL_W, PANEL_H = 290, 365
local HEADER_H = 38

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(PANEL_W, PANEL_H)
main.Position = UDim2.new(0.5, -PANEL_W / 2, 0.22, 0)
main.BackgroundColor3 = Color3.fromRGB(13, 10, 12)
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 13)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 42, 42)
stroke.Thickness = 2
stroke.Parent = main

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, HEADER_H)
header.BackgroundColor3 = Color3.fromRGB(26, 12, 15)
header.BorderSizePixel = 0
header.Parent = main
Instance.new("UICorner", header).CornerRadius = UDim.new(0, 13)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -76, 1, 0)
title.Position = UDim2.fromOffset(14, 0)
title.BackgroundTransparency = 1
title.Text = "EGGS RARITY FARM"
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.TextColor3 = Color3.fromRGB(255, 85, 85)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local function makeTopBtn(txt, offsetX, hoverCol)
local b = Instance.new("TextButton")
b.Size = UDim2.fromOffset(24, 22)
b.Position = UDim2.new(1, offsetX, 0.5, -11)
b.BackgroundColor3 = Color3.fromRGB(45, 20, 24)
b.BorderSizePixel = 0
b.Text = txt
b.Font = Enum.Font.GothamBold
b.TextSize = 13
b.TextColor3 = Color3.fromRGB(245, 225, 225)
b.AutoButtonColor = false
b.Parent = header
Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
b.MouseEnter:Connect(function()
TweenService:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = hoverCol }):Play()
end)
b.MouseLeave:Connect(function()
TweenService:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(45, 20, 24) }):Play()
end)
return b
end

local minBtn = makeTopBtn("–", -56, Color3.fromRGB(115, 38, 45))
local closeBtn = makeTopBtn("✕", -28, Color3.fromRGB(215, 38, 38))

local body = Instance.new("Frame")
body.Size = UDim2.new(1, 0, 1, -HEADER_H)
body.Position = UDim2.fromOffset(0, HEADER_H)
body.BackgroundTransparency = 1
body.Parent = main

-- ── 1) BARRA SELECTORA DE RAREZA ─────────────────────────
local rarityBar = Instance.new("TextButton")
rarityBar.Size = UDim2.new(1, -16, 0, 34)
rarityBar.Position = UDim2.fromOffset(8, 8)
rarityBar.BackgroundColor3 = Color3.fromRGB(26, 17, 20)
rarityBar.BorderSizePixel = 0
rarityBar.Text = ""
rarityBar.AutoButtonColor = false
rarityBar.Parent = body
Instance.new("UICorner", rarityBar).CornerRadius = UDim.new(0, 8)

local barStroke = Instance.new("UIStroke")
barStroke.Color = Color3.fromRGB(255, 55, 55)
barStroke.Thickness = 1.2
barStroke.Transparency = 0.15
barStroke.Parent = rarityBar

local barText = Instance.new("TextLabel")
barText.Size = UDim2.new(1, -34, 1, 0)
barText.Position = UDim2.fromOffset(10, 0)
barText.BackgroundTransparency = 1
barText.Text = "Rareza: " .. getSelectedSummary()
barText.Font = Enum.Font.GothamSemibold
barText.TextSize = 12
barText.TextColor3 = Color3.fromRGB(245, 225, 225)
barText.TextXAlignment = Enum.TextXAlignment.Left
barText.TextTruncate = Enum.TextTruncate.AtEnd
barText.Parent = rarityBar

local barArrow = Instance.new("TextLabel")
barArrow.Size = UDim2.fromOffset(24, 34)
barArrow.Position = UDim2.new(1, -26, 0, 0)
barArrow.BackgroundTransparency = 1
barArrow.Text = "▼"
barArrow.Font = Enum.Font.GothamBold
barArrow.TextSize = 11
barArrow.TextColor3 = Color3.fromRGB(255, 85, 85)
barArrow.Parent = rarityBar

-- ── 2) BOTÓN AUTOFARM (SOLO TEXTO VERDE / ROJO) ──────────
local autoFarmBtn = Instance.new("TextButton")
autoFarmBtn.Size = UDim2.new(1, -16, 0, 34)
autoFarmBtn.Position = UDim2.fromOffset(8, 48)
autoFarmBtn.BackgroundColor3 = Color3.fromRGB(26, 17, 20)
autoFarmBtn.BorderSizePixel = 0
autoFarmBtn.Text = "AUTOFARM"
autoFarmBtn.Font = Enum.Font.GothamBold
autoFarmBtn.TextSize = 13
autoFarmBtn.TextColor3 = Color3.fromRGB(255, 65, 65)
autoFarmBtn.AutoButtonColor = false
autoFarmBtn.Parent = body
Instance.new("UICorner", autoFarmBtn).CornerRadius = UDim.new(0, 8)

local afStroke = Instance.new("UIStroke")
afStroke.Color = Color3.fromRGB(115, 32, 35)
afStroke.Thickness = 1.1
afStroke.Transparency = 0.25
afStroke.Parent = autoFarmBtn

autoFarmBtn.MouseEnter:Connect(function()
TweenService:Create(autoFarmBtn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(45, 20, 24) }):Play()
end)
autoFarmBtn.MouseLeave:Connect(function()
TweenService:Create(autoFarmBtn, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(26, 17, 20) }):Play()
end)

autoFarmBtn.MouseButton1Click:Connect(function()
setAutoFarmEnabled(not autoFarmEnabled)
autoFarmBtn.TextColor3 = autoFarmEnabled and Color3.fromRGB(70, 240, 110) or Color3.fromRGB(255, 65, 65)
end)

-- ── 3) LISTA DE EGGS DE LAS RAREZAS ELEGIDAS ─────────────
local eggsScroll = Instance.new("ScrollingFrame")
eggsScroll.Size = UDim2.new(1, -16, 1, -94)
eggsScroll.Position = UDim2.fromOffset(8, 88)
eggsScroll.BackgroundTransparency = 1
eggsScroll.BorderSizePixel = 0
eggsScroll.ScrollBarThickness = 4
eggsScroll.ScrollBarImageColor3 = Color3.fromRGB(255, 60, 60)
eggsScroll.Parent = body

local eggsLayout = Instance.new("UIListLayout")
eggsLayout.Padding = UDim.new(0, 5)
eggsLayout.Parent = eggsScroll

local function refreshEggsList()
for _, ch in ipairs(eggsScroll:GetChildren()) do
if ch:IsA("TextButton") or ch:IsA("TextLabel") then
ch:Destroy()
end
end

local chosen = getSelectedRarityEntries()
local allEggs = {}
for _, r in ipairs(chosen) do
for _, item in ipairs(getEggsInRarity(r)) do
table.insert(allEggs, item)
end
end

if #allEggs == 0 then
local emptyLbl = Instance.new("TextLabel")
emptyLbl.Size = UDim2.new(1, -6, 0, 34)
emptyLbl.BackgroundTransparency = 1
emptyLbl.Text = "Sin Eggs en las rarezas elegidas"
emptyLbl.Font = Enum.Font.GothamSemibold
emptyLbl.TextSize = 11
emptyLbl.TextColor3 = Color3.fromRGB(210, 145, 145)
emptyLbl.Parent = eggsScroll
eggsScroll.CanvasSize = UDim2.fromOffset(0, 40)
return
end

for idx, item in ipairs(allEggs) do
local b = Instance.new("TextButton")
b.Size = UDim2.new(1, -6, 0, 30)
b.BackgroundColor3 = Color3.fromRGB(26, 18, 21)
b.BorderSizePixel = 0
b.Text = string.format("%d. [%s] %s", idx, item.RarityLabel, item.Name)
b.Font = Enum.Font.GothamSemibold
b.TextSize = 11
b.TextColor3 = Color3.fromRGB(240, 225, 225)
b.AutoButtonColor = false
b.Parent = eggsScroll
Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)

local s = Instance.new("UIStroke")
s.Color = Color3.fromRGB(115, 32, 35)
s.Thickness = 1
s.Transparency = 0.35
s.Parent = b

b.MouseEnter:Connect(function()
TweenService:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(175, 28, 32) }):Play()
end)
b.MouseLeave:Connect(function()
TweenService:Create(b, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(26, 18, 21) }):Play()
end)
b.MouseButton1Click:Connect(function()
task.spawn(function()
pcall(grabEggAndReturn, item.Target)
end)
end)
end

eggsScroll.CanvasSize = UDim2.fromOffset(0, #allEggs * 35 + 8)
end

-- ── 4) MENÚ DESPLEGABLE DE RAREZAS ───────────────────────
local dropdownOpen = false
local dropdownFrame = Instance.new("Frame")
dropdownFrame.Size = UDim2.new(1, -16, 0, 225)
dropdownFrame.Position = UDim2.fromOffset(8, 45)
dropdownFrame.BackgroundColor3 = Color3.fromRGB(20, 13, 16)
dropdownFrame.BorderSizePixel = 0
dropdownFrame.Visible = false
dropdownFrame.ZIndex = 20
dropdownFrame.Parent = body
Instance.new("UICorner", dropdownFrame).CornerRadius = UDim.new(0, 9)

local dropStroke = Instance.new("UIStroke")
dropStroke.Color = Color3.fromRGB(255, 50, 50)
dropStroke.Thickness = 1.4
dropStroke.Parent = dropdownFrame

local dropScroll = Instance.new("ScrollingFrame")
dropScroll.Size = UDim2.new(1, -10, 1, -10)
dropScroll.Position = UDim2.fromOffset(5, 5)
dropScroll.BackgroundTransparency = 1
dropScroll.BorderSizePixel = 0
dropScroll.ScrollBarThickness = 4
dropScroll.ScrollBarImageColor3 = Color3.fromRGB(255, 60, 60)
dropScroll.CanvasSize = UDim2.fromOffset(0, #RARITIES * 32 + 6)
dropScroll.ZIndex = 21
dropScroll.Parent = dropdownFrame

local dropLayout = Instance.new("UIListLayout")
dropLayout.Padding = UDim.new(0, 4)
dropLayout.Parent = dropScroll

for _, r in ipairs(RARITIES) do
local optBtn = Instance.new("TextButton")
optBtn.Size = UDim2.new(1, -4, 0, 28)
optBtn.BackgroundColor3 = Color3.fromRGB(32, 20, 24)
optBtn.BorderSizePixel = 0
optBtn.Text = ""
optBtn.AutoButtonColor = false
optBtn.ZIndex = 22
optBtn.Parent = dropScroll
Instance.new("UICorner", optBtn).CornerRadius = UDim.new(0, 6)

local checkLbl = Instance.new("TextLabel")
checkLbl.Size = UDim2.fromOffset(22, 28)
checkLbl.Position = UDim2.fromOffset(6, 0)
checkLbl.BackgroundTransparency = 1
checkLbl.Font = Enum.Font.GothamBold
checkLbl.TextSize = 12
checkLbl.ZIndex = 23
checkLbl.Parent = optBtn

local nameLbl = Instance.new("TextLabel")
nameLbl.Size = UDim2.new(1, -34, 1, 0)
nameLbl.Position = UDim2.fromOffset(28, 0)
nameLbl.BackgroundTransparency = 1
nameLbl.Text = r.Label
nameLbl.Font = Enum.Font.GothamSemibold
nameLbl.TextSize = 12
nameLbl.TextXAlignment = Enum.TextXAlignment.Left
nameLbl.ZIndex = 23
nameLbl.Parent = optBtn

local function paintOption()
local isSel = selectedRarities[r.Id] == true
checkLbl.Text = isSel and "✔" or "○"
checkLbl.TextColor3 = isSel and Color3.fromRGB(70, 240, 110) or Color3.fromRGB(160, 110, 115)
nameLbl.TextColor3 = isSel and Color3.fromRGB(70, 240, 110) or Color3.fromRGB(235, 215, 215)
end

paintOption()

optBtn.MouseButton1Click:Connect(function()
selectedRarities[r.Id] = not selectedRarities[r.Id]
paintOption()
barText.Text = "Rareza: " .. getSelectedSummary()
refreshEggsList()
end)
end

rarityBar.MouseButton1Click:Connect(function()
dropdownOpen = not dropdownOpen
dropdownFrame.Visible = dropdownOpen
barArrow.Text = dropdownOpen and "▲" or "▼"
end)

refreshEggsList()

-- Minimizar / Cerrar panel
local isMin = false
minBtn.MouseButton1Click:Connect(function()
isMin = not isMin
body.Visible = not isMin
TweenService:Create(main, TweenInfo.new(0.2, Enum.EasingStyle.Quad), {
Size = UDim2.fromOffset(PANEL_W, isMin and HEADER_H or PANEL_H)
}):Play()
minBtn.Text = isMin and "+" or "–"
end)

closeBtn.MouseButton1Click:Connect(function()
setAutoFarmEnabled(false)
gui:Destroy()
end)

-- Arrastrar desde el header (Mouse y Touch)
local dragging, dragStart, startPos, dragConn

header.InputBegan:Connect(function(input)
if input.UserInputType ~= Enum.UserInputType.MouseButton1
and input.UserInputType ~= Enum.UserInputType.Touch then return end
dragging = true
dragStart = input.Position
startPos = main.Position
if dragConn then dragConn:Disconnect() end
dragConn = input.Changed:Connect(function()
if input.UserInputState == Enum.UserInputState.End then
dragging = false
if dragConn then dragConn:Disconnect(); dragConn = nil end
end
end)
end)

UserInputService.InputChanged:Connect(function(input)
if not dragging then return end
if input.UserInputType ~= Enum.UserInputType.MouseMovement
and input.UserInputType ~= Enum.UserInputType.Touch then return end
local delta = input.Position - dragStart
main.Position = UDim2.new(
startPos.X.Scale, startPos.X.Offset + delta.X,
startPos.Y.Scale, startPos.Y.Offset + delta.Y
)
end)
