local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local TeleportService = game:GetService("TeleportService")
local CoreGui = game:GetService("CoreGui")
local Teams = game:GetService("Teams")
local VirtualUser = game:GetService("VirtualUser")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local Character, Humanoid, HumanoidRootPart
local Camera = Workspace.CurrentCamera
local OldPos = nil
local FPDH = Workspace.FallenPartsDestroyHeight
local CharacterParts = {}

local States = {
Fly = false,
Noclip = false,
InfiniteJump = false,
VehicleFly = false,
ESP = false,
NameESP = false,
BoxESP = false,
HighlightESP = false,
HealthESP = false,
Fullbright = false,
AntiAFK = false,
ClickTP = false,
AntiVoid = false,
InstantRespawn = false,
WalkSpeedEnabled = false,
JumpPowerEnabled = false,
GravityEnabled = false,
Spectating = false
}

local Values = {
WalkSpeed = 16,
JumpPower = 50,
Gravity = 196.2,
FlySpeed = 50,
VehicleBoost = 1,
VehicleFlySpeed = 50,
TimeOfDay = 14
}

local ESPColors = {
NameColor = Color3.fromRGB(255, 255, 255),
HealthColor = Color3.fromRGB(0, 255, 0),
BoxColor = Color3.fromRGB(255, 0, 0),
HighlightFillColor = Color3.fromRGB(255, 0, 0),
HighlightOutlineColor = Color3.fromRGB(255, 255, 255)
}

local ESPSettings = {
BlackListEnabled = false,
WhiteListEnabled = false,
BlackListTeams = {},
WhiteListTeams = {}
}

local BoxESPDrawings = {}
local FlingTargets = {}
local FlingActive = false
local AutoFlingProtection = true
local FlingAutoSelect = false
local NoclipConnection = nil
local FlyBodyGyro, FlyBodyVelocity, FlyConnection
local VehicleFlyBodyGyro, VehicleFlyBodyVelocity, VehicleFlyConnection
local SpectatingPlayer, OriginalCameraSubject
local SpectateDropdown, PlayerInfoDropdown, TeleportDropdown, FlingDropdown, WhiteListDropdown, BlackListDropdown

-- ── ESTADO DE AUTO-FARM (MULTI-ZONA + TP MAP[93]) ────────
local FARM_ZONES = {
{ Id = 1, Label = "Zona 1", Paths = { { "Zones", "1" }, { "Zones", "2", "1" } } },
{ Id = 2, Label = "Zona 2", Paths = { { "Zones", "2" } } },
{ Id = 3, Label = "Zona 3", Paths = { { "Zones", "3" } } },
{ Id = 4, Label = "Zona 4", Paths = { { "Zones", "4" } } },
{ Id = 5, Label = "Zona 5", Paths = { { "Zones", "5" } } },
{ Id = 6, Label = "Zona 6", Paths = { { "Zones", "6" } } },
{ Id = 7, Label = "Zona 7", Paths = { { "Zones", "7" } } },
{ Id = 8, Label = "Zona 8", Paths = { { "Zones", "8" } } },
}

local FARM_COLLECT_WAIT = 0.25
local FARM_LOOP_WAIT = 0.35
local FARM_KEYWORDS = { "lucky", "suerte", "block", "bloque", "recoger", "collect", "claim", "drop" }

local SelectedFarmZones = { [1] = true }
local AutoFarmRunning = false
local AutoFarmThread = nil
local ScannedFarmItems = {}
local SelectedFarmTargetIndex = 1
local FarmStatusLabel = nil
local FarmZonesLabel = nil
local FarmTargetsLabel = nil

local function getFarmInstanceCFrame(inst)
if not inst then return nil end
if inst:IsA("BasePart") then
return inst.CFrame + Vector3.new(0, (inst.Size.Y * 0.5) + 3.2, 0)
elseif inst:IsA("Model") then
local piv = inst.PrimaryPart and inst.PrimaryPart.CFrame or inst:GetPivot()
return piv + Vector3.new(0, 3.2, 0)
else
local part = inst:FindFirstChildWhichIsA("BasePart", true)
if part then
return part.CFrame + Vector3.new(0, (part.Size.Y * 0.5) + 3.2, 0)
end
end
return nil
end

local function findWorkspacePath(pathList)
local cur = Workspace
for _, seg in ipairs(pathList) do
if not cur then return nil end
cur = cur:FindFirstChild(seg)
end
return cur
end

local function resolveFarmZoneInstance(zoneEntry)
for _, pathList in ipairs(zoneEntry.Paths) do
local inst = findWorkspacePath(pathList)
if inst then return inst end
end
return nil
end

local function teleportFarmCFrame(cf)
local char = LocalPlayer.Character
local root = char and char:FindFirstChild("HumanoidRootPart")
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
char:PivotTo(cf)
return true
end

local function teleportToMap93()
local map = Workspace:FindFirstChild("Map")
if not map then return false end
local children = map:GetChildren()
local target = children[93]
local cf = getFarmInstanceCFrame(target)
if cf then
return teleportFarmCFrame(cf)
end
return false
end

local function matchesFarmKeyword(str)
if type(str) ~= "string" then return false end
local low = str:lower()
for _, kw in ipairs(FARM_KEYWORDS) do
if low:find(kw, 1, true) then
return true
end
end
return false
end

local function getTargetsInFarmZone(zoneInst, zoneLabel)
local found = {}
if not zoneInst then return found end

for _, desc in ipairs(zoneInst:GetDescendants()) do
if desc:IsA("BasePart") or desc:IsA("Model") then
local matched = matchesFarmKeyword(desc.Name)
if not matched then
for _, sub in ipairs(desc:GetDescendants()) do
if sub:IsA("ProximityPrompt") and (matchesFarmKeyword(sub.ActionText) or matchesFarmKeyword(sub.ObjectText) or matchesFarmKeyword(sub.Name)) then
matched = true
break
elseif (sub:IsA("TextLabel") or sub:IsA("TextButton")) and matchesFarmKeyword(sub.Text) then
matched = true
break
end
end
end

if matched and getFarmInstanceCFrame(desc) then
local parentIsModel = desc.Parent and desc.Parent:IsA("Model") and matchesFarmKeyword(desc.Parent.Name)
if not parentIsModel then
table.insert(found, {
Name = desc.Name,
ZoneLabel = zoneLabel,
Target = desc,
})
end
end
end
end

return found
end

local function getSelectedFarmZoneList()
local list = {}
for _, z in ipairs(FARM_ZONES) do
if SelectedFarmZones[z.Id] then
table.insert(list, z)
end
end
return list
end

local function getSelectedFarmSummary()
local chosen = getSelectedFarmZoneList()
if #chosen == 0 then
return "Ninguna"
elseif #chosen == #FARM_ZONES then
return "Todas (1 - 8)"
elseif #chosen <= 3 then
local names = {}
for _, z in ipairs(chosen) do
table.insert(names, z.Label)
end
return table.concat(names, ", ")
else
return string.format("%d zonas", #chosen)
end
end

local function updateFarmLabels()
pcall(function()
if FarmZonesLabel then
FarmZonesLabel:Set("Zonas elegidas: " .. getSelectedFarmSummary())
end
if FarmTargetsLabel then
if #ScannedFarmItems == 0 then
FarmTargetsLabel:Set("Objetos detectados: 0")
else
local curItem = ScannedFarmItems[SelectedFarmTargetIndex] or ScannedFarmItems[1]
FarmTargetsLabel:Set(string.format("Detectados: %d | Actual: [%s] %s", #ScannedFarmItems, curItem.ZoneLabel, curItem.Name))
end
end
end)
end

local function setFarmStatus(msg)
pcall(function()
if FarmStatusLabel then
FarmStatusLabel:Set("Estado: " .. tostring(msg))
end
end)
end

local function scanSelectedFarmZones()
ScannedFarmItems = {}
SelectedFarmTargetIndex = 1
local chosen = getSelectedFarmZoneList()
for _, z in ipairs(chosen) do
local zInst = resolveFarmZoneInstance(z)
for _, item in ipairs(getTargetsInFarmZone(zInst, z.Label)) do
table.insert(ScannedFarmItems, item)
end
end
updateFarmLabels()
return ScannedFarmItems
end

local function grabFarmItemAndReturn(obj)
if not obj or not obj.Parent then return false end
local cf = getFarmInstanceCFrame(obj)
if not cf then return false end

teleportFarmCFrame(cf)
task.wait(0.1)

for _, desc in ipairs(obj:GetDescendants()) do
if desc:IsA("ProximityPrompt") then
pcall(function()
if fireproximityprompt then
fireproximityprompt(desc)
else
desc:InputHoldBegin()
task.wait(0.06)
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

local char = LocalPlayer.Character
local targetPart = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart", true)
if char and targetPart then
char:PivotTo(targetPart.CFrame)
end

task.wait(FARM_COLLECT_WAIT)
teleportToMap93()
return true
end

local function ensureAutoFarmLoop()
if AutoFarmThread then return end
AutoFarmThread = task.spawn(function()
while AutoFarmRunning do
local chosen = getSelectedFarmZoneList()
if #chosen == 0 then
setFarmStatus("Selecciona al menos 1 zona")
task.wait(0.5)
continue
end

for _, z in ipairs(chosen) do
if not AutoFarmRunning then break end
if SelectedFarmZones[z.Id] then
setFarmStatus("Farm en " .. z.Label)
local zoneInst = resolveFarmZoneInstance(z)
local blocks = getTargetsInFarmZone(zoneInst, z.Label)
for _, item in ipairs(blocks) do
if not AutoFarmRunning or not SelectedFarmZones[z.Id] then break end
if item.Target and item.Target.Parent then
setFarmStatus("Recogiendo en " .. z.Label .. ": " .. item.Name)
pcall(grabFarmItemAndReturn, item.Target)
task.wait(0.15)
end
end
end
end
task.wait(FARM_LOOP_WAIT)
end
AutoFarmThread = nil
end)
end

local function setAutoFarmState(state)
AutoFarmRunning = state
if state then
setFarmStatus("Activo")
ensureAutoFarmLoop()
else
if AutoFarmThread then
pcall(task.cancel, AutoFarmThread)
AutoFarmThread = nil
end
setFarmStatus("Detenido")
end
end

local HasDrawing = false
pcall(function()
local env = (getgenv and getgenv()) or _G
local d = env.Drawing or Drawing
if d and d.new then
local test = d.new("Line")
if test then
test:Remove()
HasDrawing = true
end
end
end)

local ESPFolder = Instance.new("Folder")
ESPFolder.Name = "CristopherESPFolder"
pcall(function()
local hui = (gethui and gethui()) or CoreGui
ESPFolder.Parent = hui
end)

local function CacheCharacterParts(char)
CharacterParts = {}
if not char then
return
end
for _, part in ipairs(char:GetDescendants()) do
if part:IsA("BasePart") then
table.insert(CharacterParts, part)
end
end
end

local function UpdateCharacter()
Character = LocalPlayer.Character
if Character then
Humanoid = Character:FindFirstChildOfClass("Humanoid")
HumanoidRootPart = Character:FindFirstChild("HumanoidRootPart")
CacheCharacterParts(Character)
else
Humanoid = nil
HumanoidRootPart = nil
CharacterParts = {}
end
end

UpdateCharacter()

LocalPlayer.CharacterAdded:Connect(function(char)
Character = char
Humanoid = char:WaitForChild("Humanoid", 5)
HumanoidRootPart = char:WaitForChild("HumanoidRootPart", 5)
CacheCharacterParts(char)

if Humanoid then
Humanoid.Died:Connect(function()
if States.InstantRespawn then
task.wait(0.1)
LocalPlayer:LoadCharacter()
end
end)
end

task.wait(0.1)
if States.WalkSpeedEnabled and Humanoid then
Humanoid.WalkSpeed = Values.WalkSpeed
end
if States.JumpPowerEnabled and Humanoid then
Humanoid.JumpPower = Values.JumpPower
Humanoid.UseJumpPower = true
end
end)

LocalPlayer.CharacterRemoving:Connect(function()
Character = nil
Humanoid = nil
HumanoidRootPart = nil
CharacterParts = {}
end)

local function GetTeamList()
local list = {}
for _, team in ipairs(Teams:GetTeams()) do
table.insert(list, team.Name)
end
if #list == 0 then
table.insert(list, "No Teams")
end
return list
end

local function StartNoclip()
if NoclipConnection then
return
end
NoclipConnection = RunService.Stepped:Connect(function()
if not States.Noclip then
return
end
for _, part in ipairs(CharacterParts) do
if part and part.Parent then
part.CanCollide = false
end
end
end)
end

local function StopNoclip()
if NoclipConnection then
NoclipConnection:Disconnect()
NoclipConnection = nil
end
for _, part in ipairs(CharacterParts) do
if part and part.Parent then
part.CanCollide = true
end
end
end

local function IsPlayerESPVisible(player)
if player == LocalPlayer then
return false
end
local teamName = player.Team and player.Team.Name or "None"
if ESPSettings.WhiteListEnabled and not ESPSettings.WhiteListTeams[teamName] then
return false
end
if ESPSettings.BlackListEnabled and ESPSettings.BlackListTeams[teamName] then
return false
end
return true
end

local function CreateBoxESP(player)
if not HasDrawing then
return nil
end
local env = (getgenv and getgenv()) or _G
local d = env.Drawing or Drawing
local drawings = nil
local ok = pcall(function()
drawings = {
TopLine = d.new("Line"),
BottomLine = d.new("Line"),
LeftLine = d.new("Line"),
RightLine = d.new("Line"),
HealthBarBg = d.new("Line"),
HealthBarFg = d.new("Line")
}
for _, line in pairs(drawings) do
line.Visible = false
line.Color = ESPColors.BoxColor
line.Thickness = 1.5
line.Transparency = 1
end
drawings.HealthBarBg.Color = Color3.fromRGB(30, 30, 30)
drawings.HealthBarBg.Thickness = 3
drawings.HealthBarFg.Thickness = 2
end)
return ok and drawings or nil
end

local function HideAllLines(drawings)
if not drawings then
return
end
for _, line in pairs(drawings) do
pcall(function()
line.Visible = false
end)
end
end

local function UpdateBoxESPDrawings()
if not HasDrawing then
return
end
if not States.ESP or not States.BoxESP then
for _, drawings in pairs(BoxESPDrawings) do
HideAllLines(drawings)
end
return
end

for player, drawings in pairs(BoxESPDrawings) do
if not drawings then
continue
end
local char = player.Character
local hrp = char and char:FindFirstChild("HumanoidRootPart")
local hum = char and char:FindFirstChildOfClass("Humanoid")

if not (char and hrp and hum and hum.Health > 0 and IsPlayerESPVisible(player)) then
HideAllLines(drawings)
continue
end

local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
if not onScreen then
HideAllLines(drawings)
continue
end

local scale = 1000 / (Camera.CFrame.Position - hrp.Position).Magnitude
local w = math.clamp(scale * 1.8, 10, 300)
local h = math.clamp(scale * 2.8, 15, 450)
local x = pos.X - w / 2
local y = pos.Y - h / 2

pcall(function()
drawings.TopLine.From = Vector2.new(x, y)
drawings.TopLine.To = Vector2.new(x + w, y)
drawings.TopLine.Color = ESPColors.BoxColor
drawings.TopLine.Visible = true

drawings.BottomLine.From = Vector2.new(x, y + h)
drawings.BottomLine.To = Vector2.new(x + w, y + h)
drawings.BottomLine.Color = ESPColors.BoxColor
drawings.BottomLine.Visible = true

drawings.LeftLine.From = Vector2.new(x, y)
drawings.LeftLine.To = Vector2.new(x, y + h)
drawings.LeftLine.Color = ESPColors.BoxColor
drawings.LeftLine.Visible = true

drawings.RightLine.From = Vector2.new(x + w, y)
drawings.RightLine.To = Vector2.new(x + w, y + h)
drawings.RightLine.Color = ESPColors.BoxColor
drawings.RightLine.Visible = true

if States.HealthESP then
local barX = x - 5
local healthPercent = math.clamp(hum.Health / hum.MaxHealth, 0, 1)
local barHeight = h * healthPercent

drawings.HealthBarBg.From = Vector2.new(barX, y)
drawings.HealthBarBg.To = Vector2.new(barX, y + h)
drawings.HealthBarBg.Visible = true

drawings.HealthBarFg.From = Vector2.new(barX, y + h)
drawings.HealthBarFg.To = Vector2.new(barX, y + h - barHeight)
drawings.HealthBarFg.Color = ESPColors.HealthColor
drawings.HealthBarFg.Visible = true
else
drawings.HealthBarBg.Visible = false
drawings.HealthBarFg.Visible = false
end
end)
end
end

local function CleanupBoxESP(player)
if not HasDrawing then
return
end
local drawings = BoxESPDrawings[player]
if drawings then
for _, line in pairs(drawings) do
pcall(function()
line:Remove()
end)
end
BoxESPDrawings[player] = nil
end
end

local function InitializeBoxESP()
if not HasDrawing then
return
end
for _, player in ipairs(Players:GetPlayers()) do
if player ~= LocalPlayer and not BoxESPDrawings[player] then
BoxESPDrawings[player] = CreateBoxESP(player)
end
end
end

local function UpdateESP()
ESPFolder:ClearAllChildren()

if not States.ESP then
return
end

for _, player in ipairs(Players:GetPlayers()) do
if not IsPlayerESPVisible(player) then
continue
end
local char = player.Character
if not char then
continue
end
local head = char:FindFirstChild("Head")
local hum = char:FindFirstChildOfClass("Humanoid")
if not (head and hum and hum.Health > 0) then
continue
end

if States.HighlightESP then
local highlight = Instance.new("Highlight")
highlight.Name = player.Name .. "_Highlight"
highlight.Adornee = char
highlight.FillColor = ESPColors.HighlightFillColor
highlight.OutlineColor = ESPColors.HighlightOutlineColor
highlight.FillTransparency = 0.5
highlight.OutlineTransparency = 0
highlight.Parent = ESPFolder
end

if States.NameESP or States.HealthESP then
local bbg = Instance.new("BillboardGui")
bbg.Name = player.Name .. "_Billboard"
bbg.Adornee = head
bbg.Size = UDim2.new(0, 200, 0, 50)
bbg.StudsOffset = Vector3.new(0, 2.5, 0)
bbg.AlwaysOnTop = true

local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.Parent = bbg

if States.NameESP then
local nameLabel = Instance.new("TextLabel")
nameLabel.Text = player.DisplayName .. " (@" .. player.Name .. ")"
nameLabel.TextColor3 = ESPColors.NameColor
nameLabel.TextSize = 14
nameLabel.Font = Enum.Font.SourceSansBold
nameLabel.BackgroundTransparency = 1
nameLabel.Size = UDim2.new(1, 0, 0, 20)
nameLabel.TextStrokeTransparency = 0.5
nameLabel.LayoutOrder = 1
nameLabel.Parent = bbg
end

if States.HealthESP and not States.BoxESP then
local healthLabel = Instance.new("TextLabel")
healthLabel.Text = math.floor(hum.Health) .. " / " .. math.floor(hum.MaxHealth)
healthLabel.TextColor3 = ESPColors.HealthColor
healthLabel.TextSize = 12
healthLabel.Font = Enum.Font.SourceSans
healthLabel.BackgroundTransparency = 1
healthLabel.Size = UDim2.new(1, 0, 0, 16)
healthLabel.TextStrokeTransparency = 0.5
healthLabel.LayoutOrder = 2
healthLabel.Parent = bbg
end

bbg.Parent = ESPFolder
end
end
end

local function GetVehicle()
if not Character then
return nil
end
local hum = Character:FindFirstChildOfClass("Humanoid")
if hum and hum.SeatPart then
local seat = hum.SeatPart
return seat:FindFirstAncestorWhichIsA("Model") or seat
end
return nil
end

local function ApplyVehicleBoost(multiplier)
local vehicle = GetVehicle()
if not vehicle then
return
end
for _, descendant in ipairs(vehicle:GetDescendants()) do
if descendant:IsA("VehicleSeat") then
descendant.MaxSpeed = 25 * multiplier
descendant.Torque = 1 * multiplier
end
end
end

local function InstantRespawn()
if not Character then
return
end
local hrp = Character:FindFirstChild("HumanoidRootPart")
if hrp then
OldPos = hrp.CFrame
end
local hum = Character:FindFirstChildOfClass("Humanoid")
if hum then
hum:ChangeState(Enum.HumanoidStateType.Dead)
end
Character:ClearAllChildren()
LocalPlayer:LoadCharacter()

task.spawn(function()
local newChar = LocalPlayer.CharacterAdded:Wait()
local newHrp = newChar:WaitForChild("HumanoidRootPart", 5)
if newHrp and OldPos then
task.wait(0.2)
newHrp.CFrame = OldPos
end
end)
end

local function FEInvisible()
if not Character then
return
end
local hrp = Character:FindFirstChild("HumanoidRootPart")
if not hrp then
return
end

local clone = Character:Clone()
clone.Parent = Workspace
Character:MoveTo(Vector3.new(0, 100000, 0))
task.wait(0.1)

for _, part in ipairs(Character:GetDescendants()) do
if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
part.Transparency = 1
end
end
end

local function FlingTarget(targetPlayer)
if not targetPlayer or not targetPlayer.Character then
return
end
local targetHrp = targetPlayer.Character:FindFirstChild("HumanoidRootPart")
if not targetHrp or not HumanoidRootPart then
return
end

local oldCFrame = HumanoidRootPart.CFrame
local bV = Instance.new("BodyVelocity")
bV.Velocity = Vector3.new(9e9, 9e9, 9e9)
bV.MaxForce = Vector3.new(9e9, 9e9, 9e9)
bV.Parent = HumanoidRootPart

local bAV = Instance.new("BodyAngularVelocity")
bAV.AngularVelocity = Vector3.new(9e9, 9e9, 9e9)
bAV.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
bAV.Parent = HumanoidRootPart

for _ = 1, 30 do
if not targetHrp or not targetHrp.Parent then
break
end
HumanoidRootPart.CFrame = targetHrp.CFrame
task.wait(0.01)
end

bV:Destroy()
bAV:Destroy()
HumanoidRootPart.CFrame = oldCFrame
end

local function RunFlingAll()
FlingActive = true
task.spawn(function()
while FlingActive do
for _, target in pairs(FlingTargets) do
if not FlingActive then
break
end
if target and target.Parent and target.Character then
FlingTarget(target)
task.wait(0.1)
end
end
task.wait(0.5)
end
end)
end

local function StopSpectating()
if SpectatingPlayer then
SpectatingPlayer = nil
States.Spectating = false
Camera.CameraSubject = OriginalCameraSubject or (Character and Character:FindFirstChildOfClass("Humanoid"))
end
end

local function SpectatePlayer(targetPlayer)
if not targetPlayer or not targetPlayer.Character then
return
end
local hum = targetPlayer.Character:FindFirstChildOfClass("Humanoid")
if hum then
if not SpectatingPlayer then
OriginalCameraSubject = Camera.CameraSubject
end
SpectatingPlayer = targetPlayer
States.Spectating = true
Camera.CameraSubject = hum
end
end

local function StartFly()
if not HumanoidRootPart then
return
end
if FlyBodyGyro then
FlyBodyGyro:Destroy()
end
if FlyBodyVelocity then
FlyBodyVelocity:Destroy()
end

FlyBodyGyro = Instance.new("BodyGyro")
FlyBodyGyro.P = 9e4
FlyBodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
FlyBodyGyro.CFrame = HumanoidRootPart.CFrame
FlyBodyGyro.Parent = HumanoidRootPart

FlyBodyVelocity = Instance.new("BodyVelocity")
FlyBodyVelocity.Velocity = Vector3.zero
FlyBodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
FlyBodyVelocity.Parent = HumanoidRootPart

if Humanoid then
Humanoid.PlatformStand = true
end

FlyConnection = RunService.RenderStepped:Connect(function()
if not States.Fly or not HumanoidRootPart or not FlyBodyVelocity or not FlyBodyGyro then
return
end
local direction = Vector3.zero
local camCF = Camera.CFrame

if UserInputService:IsKeyDown(Enum.KeyCode.W) then
direction = direction + camCF.LookVector
end
if UserInputService:IsKeyDown(Enum.KeyCode.S) then
direction = direction - camCF.LookVector
end
if UserInputService:IsKeyDown(Enum.KeyCode.A) then
direction = direction - camCF.RightVector
end
if UserInputService:IsKeyDown(Enum.KeyCode.D) then
direction = direction + camCF.RightVector
end
if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
direction = direction + Vector3.new(0, 1, 0)
end
if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
direction = direction - Vector3.new(0, 1, 0)
end

FlyBodyVelocity.Velocity = (direction.Magnitude > 0) and (direction.Unit * Values.FlySpeed) or Vector3.zero
FlyBodyGyro.CFrame = camCF
end)
end

local function StopFly()
if FlyConnection then
FlyConnection:Disconnect()
FlyConnection = nil
end
if FlyBodyGyro then
FlyBodyGyro:Destroy()
FlyBodyGyro = nil
end
if FlyBodyVelocity then
FlyBodyVelocity:Destroy()
FlyBodyVelocity = nil
end
if Humanoid then
Humanoid.PlatformStand = false
end
end

local function StartVehicleFly()
local vehicle = GetVehicle()
if not vehicle then
States.VehicleFly = false
return
end
local primaryPart = vehicle.PrimaryPart or vehicle:FindFirstChildWhichIsA("BasePart")
if not primaryPart then
return
end

if VehicleFlyBodyGyro then
VehicleFlyBodyGyro:Destroy()
end
if VehicleFlyBodyVelocity then
VehicleFlyBodyVelocity:Destroy()
end

VehicleFlyBodyGyro = Instance.new("BodyGyro")
VehicleFlyBodyGyro.P = 9e4
VehicleFlyBodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
VehicleFlyBodyGyro.CFrame = primaryPart.CFrame
VehicleFlyBodyGyro.Parent = primaryPart

VehicleFlyBodyVelocity = Instance.new("BodyVelocity")
VehicleFlyBodyVelocity.Velocity = Vector3.zero
VehicleFlyBodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
VehicleFlyBodyVelocity.Parent = primaryPart

VehicleFlyConnection = RunService.RenderStepped:Connect(function()
if not States.VehicleFly then
return
end
local currentVehicle = GetVehicle()
if not currentVehicle then
States.VehicleFly = false
return
end
local direction = Vector3.zero
local camCF = Camera.CFrame
if UserInputService:IsKeyDown(Enum.KeyCode.W) then
direction = direction + camCF.LookVector
end
if UserInputService:IsKeyDown(Enum.KeyCode.S) then
direction = direction - camCF.LookVector
end
if UserInputService:IsKeyDown(Enum.KeyCode.A) then
direction = direction - camCF.RightVector
end
if UserInputService:IsKeyDown(Enum.KeyCode.D) then
direction = direction + camCF.RightVector
end
if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
direction = direction + Vector3.new(0, 1, 0)
end
if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
direction = direction - Vector3.new(0, 1, 0)
end

if VehicleFlyBodyVelocity and VehicleFlyBodyVelocity.Parent then
VehicleFlyBodyVelocity.Velocity = (direction.Magnitude > 0) and (direction.Unit * Values.VehicleFlySpeed) or Vector3.zero
end
if VehicleFlyBodyGyro and VehicleFlyBodyGyro.Parent then
VehicleFlyBodyGyro.CFrame = camCF
end
end)
end

local function StopVehicleFly()
if VehicleFlyConnection then
VehicleFlyConnection:Disconnect()
VehicleFlyConnection = nil
end
if VehicleFlyBodyGyro then
VehicleFlyBodyGyro:Destroy()
VehicleFlyBodyGyro = nil
end
if VehicleFlyBodyVelocity then
VehicleFlyBodyVelocity:Destroy()
VehicleFlyBodyVelocity = nil
end
end

-- ── BOTÓN FLOTANTE CH (DRAGGABLE EN TÁCTIL Y MOUSE) ────────
local FloatingGui = nil
local FloatingButton = nil
local MenuHiddenByFloating = false

local function setHubVisibility(visible)
pcall(function()
local hui = (gethui and gethui()) or CoreGui
for _, child in ipairs(hui:GetChildren()) do
if child:IsA("ScreenGui") and child ~= FloatingGui then
local n = child.Name:lower()
if n:find("rayfield") or n:find("cristopher") then
child.Enabled = visible
end
end
end
end)
pcall(function()
local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
if pg then
for _, child in ipairs(pg:GetChildren()) do
if child:IsA("ScreenGui") and child ~= FloatingGui then
local n = child.Name:lower()
if n:find("rayfield") or n:find("cristopher") then
child.Enabled = visible
end
end
end
end
end)
end

local function createFloatingCHButton()
local parentGui = nil
pcall(function()
parentGui = (gethui and gethui()) or CoreGui
if parentGui:FindFirstChild("CristopherCH_FloatGui") then
parentGui.CristopherCH_FloatGui:Destroy()
end
end)
if not parentGui then
parentGui = LocalPlayer:WaitForChild("PlayerGui")
if parentGui:FindFirstChild("CristopherCH_FloatGui") then
parentGui.CristopherCH_FloatGui:Destroy()
end
end

local sg = Instance.new("ScreenGui")
sg.Name = "CristopherCH_FloatGui"
sg.ResetOnSpawn = false
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.Parent = parentGui
FloatingGui = sg

local btn = Instance.new("TextButton")
btn.Name = "CH_Button"
btn.Size = UDim2.fromOffset(52, 52)
btn.Position = UDim2.new(0.04, 0, 0.45, 0)
btn.BackgroundColor3 = Color3.fromRGB(22, 14, 42)
btn.BorderSizePixel = 0
btn.Text = "CH"
btn.Font = Enum.Font.GothamBlack
btn.TextSize = 18
btn.TextColor3 = Color3.fromRGB(0, 250, 255)
btn.AutoButtonColor = false
btn.Parent = sg
FloatingButton = btn

Instance.new("UICorner", btn).CornerRadius = UDim.new(1, 0)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(255, 65, 195)
stroke.Thickness = 2.2
stroke.Parent = btn

local textStroke = Instance.new("UIStroke")
textStroke.Color = Color3.fromRGB(255, 220, 55)
textStroke.Thickness = 1
textStroke.Transparency = 0.2
textStroke.Parent = btn

local dragging = false
local moved = false
local dragStart = Vector2.zero
local startPos = btn.Position
local dragConn = nil

btn.InputBegan:Connect(function(input)
if input.UserInputType ~= Enum.UserInputType.MouseButton1
and input.UserInputType ~= Enum.UserInputType.Touch then
return
end
dragging = true
moved = false
dragStart = input.Position
startPos = btn.Position
if dragConn then
dragConn:Disconnect()
dragConn = nil
end
dragConn = input.Changed:Connect(function()
if input.UserInputState == Enum.UserInputState.End then
dragging = false
if dragConn then
dragConn:Disconnect()
dragConn = nil
end
end
end)
end)

UserInputService.InputChanged:Connect(function(input)
if not dragging then return end
if input.UserInputType ~= Enum.UserInputType.MouseMovement
and input.UserInputType ~= Enum.UserInputType.Touch then
return
end
local delta = input.Position - dragStart
if delta.Magnitude > 6 then
moved = true
end
btn.Position = UDim2.new(
startPos.X.Scale, startPos.X.Offset + delta.X,
startPos.Y.Scale, startPos.Y.Offset + delta.Y
)
end)

btn.MouseButton1Click:Connect(function()
if moved then return end
MenuHiddenByFloating = not MenuHiddenByFloating
setHubVisibility(not MenuHiddenByFloating)
TweenService:Create(btn, TweenInfo.new(0.14), {
BackgroundColor3 = MenuHiddenByFloating and Color3.fromRGB(58, 18, 44) or Color3.fromRGB(22, 14, 42)
}):Play()
btn.TextColor3 = MenuHiddenByFloating and Color3.fromRGB(255, 220, 55) or Color3.fromRGB(0, 250, 255)
end)
end

createFloatingCHButton()

local Rayfield = loadstring(game:HttpGet("https://raw.githubusercontent.com/UnknownDeveloper-sqd/UnknownSquad-RayField-Lib/refs/heads/main/Rayfield/CustomRayfield.luau"))()

local Window = Rayfield:CreateWindow({
Name = "CRISTOPHER HUB",
LoadingTitle = "CRISTOPHER HUB",
LoadingSubtitle = "By CRISTOPHER YT",
Theme = "Amethyst",
Width = 600,
Height = 500,
Font = "Code",
ConfigurationSaving = {
Enabled = true,
FolderName = "CristopherHubConfigs",
FileName = "CristopherHub_Config"
},
KeySystem = false
})

local function GetPlayerList()
local list = {}
for _, player in ipairs(Players:GetPlayers()) do
if player ~= LocalPlayer then
table.insert(list, player.Name)
end
end
if #list == 0 then
table.insert(list, "No Players")
end
return list
end

local function RefreshAllDropdowns()
local pList = GetPlayerList()
pcall(function()
SpectateDropdown:Refresh(pList)
end)
pcall(function()
PlayerInfoDropdown:Refresh(pList)
end)
pcall(function()
TeleportDropdown:Refresh(pList)
end)
pcall(function()
FlingDropdown:Refresh(pList)
end)
end

-- ── PESTAÑA AUTO-FARM (PRIMERA PESTAÑA) ───────────────────
local AutoFarmTab = Window:CreateTab("AUTO-FARM", 4483362458)
local MainTab = Window:CreateTab("Main", 4483362458)
local MovementTab = Window:CreateTab("Movement", 4483362458)
local VisualsTab = Window:CreateTab("Visuals", 4483362458)
local CombatTab = Window:CreateTab("Combat", 4483362458)
local PlayerTab = Window:CreateTab("Player", 4483362458)
local WorldTab = Window:CreateTab("World", 4483362458)
local ServerTab = Window:CreateTab("Server", 4483362458)

AutoFarmTab:CreateSection("Auto-Farm & Zonas (1 - 8)")

FarmStatusLabel = AutoFarmTab:CreateLabel("Estado: Detenido")
FarmZonesLabel = AutoFarmTab:CreateLabel("Zonas elegidas: " .. getSelectedFarmSummary())
FarmTargetsLabel = AutoFarmTab:CreateLabel("Objetos detectados: 0")

AutoFarmTab:CreateToggle({
Name = "Auto-Farm Zonas Elegidas",
CurrentValue = false,
Flag = "CristopherAutoFarmToggle",
Callback = function(Value)
setAutoFarmState(Value)
end
})

AutoFarmTab:CreateDropdown({
Name = "Seleccionar Zonas (Multi-Zona)",
Options = { "Zona 1", "Zona 2", "Zona 3", "Zona 4", "Zona 5", "Zona 6", "Zona 7", "Zona 8" },
CurrentOption = { "Zona 1" },
MultiSelection = true,
Flag = "CristopherFarmZonesDropdown",
Callback = function(Options)
SelectedFarmZones = {}
if type(Options) == "table" then
for _, opt in ipairs(Options) do
local num = tonumber(tostring(opt):match("%d+"))
if num then
SelectedFarmZones[num] = true
end
end
end
updateFarmLabels()
scanSelectedFarmZones()
end
})

AutoFarmTab:CreateSection("Objetivos & Regreso Map[93]")

AutoFarmTab:CreateButton({
Name = "Escanear Objetos en Zonas Elegidas",
Callback = function()
local list = scanSelectedFarmZones()
setFarmStatus("Escaneados: " .. tostring(#list))
end
})

AutoFarmTab:CreateButton({
Name = "Recoger Siguiente Objetivo + TP Map[93]",
Callback = function()
if #ScannedFarmItems == 0 then
scanSelectedFarmZones()
end
if #ScannedFarmItems == 0 then
setFarmStatus("Sin objetos en zonas")
return
end
if SelectedFarmTargetIndex > #ScannedFarmItems then
SelectedFarmTargetIndex = 1
end
local item = ScannedFarmItems[SelectedFarmTargetIndex]
SelectedFarmTargetIndex = (SelectedFarmTargetIndex % #ScannedFarmItems) + 1
updateFarmLabels()
if item and item.Target and item.Target.Parent then
setFarmStatus("Recogiendo: " .. item.Name)
task.spawn(function()
pcall(grabFarmItemAndReturn, item.Target)
end)
else
scanSelectedFarmZones()
end
end
})

AutoFarmTab:CreateButton({
Name = "TP a Map[93]",
Callback = function()
if teleportToMap93() then
setFarmStatus("TP a Map[93] listo")
else
setFarmStatus("Map[93] no encontrado")
end
end
})

MainTab:CreateSection("Local Player Stats")

local PlayerStatsLabel = MainTab:CreateLabel("Account Age: Loading...")
local HealthStatsLabel = MainTab:CreateLabel("Health: Loading...")
local PositionStatsLabel = MainTab:CreateLabel("Position: Loading...")

local function UpdatePlayerInfo()
pcall(function()
PlayerStatsLabel:Set("Account Age: " .. LocalPlayer.AccountAge .. " days")
if Humanoid then
HealthStatsLabel:Set("Health: " .. math.floor(Humanoid.Health) .. " / " .. math.floor(Humanoid.MaxHealth))
end
if HumanoidRootPart then
local pos = HumanoidRootPart.Position
PositionStatsLabel:Set(string.format("Position: X: %.1f, Y: %.1f, Z: %.1f", pos.X, pos.Y, pos.Z))
end
end)
end

MainTab:CreateSection("Quick Actions")

MainTab:CreateButton({
Name = "Reset Character",
Callback = function()
if Humanoid then
Humanoid.Health = 0
end
end
})

MainTab:CreateButton({
Name = "Instant Respawn",
Callback = function()
InstantRespawn()
end
})

MainTab:CreateToggle({
Name = "Instant Respawn On Death",
CurrentValue = false,
Flag = "InstantRespawnToggle",
Callback = function(Value)
States.InstantRespawn = Value
end
})

MainTab:CreateToggle({
Name = "Anti-AFK",
CurrentValue = false,
Flag = "AntiAFKToggle",
Callback = function(Value)
States.AntiAFK = Value
end
})

MainTab:CreateToggle({
Name = "Anti-Void",
CurrentValue = false,
Flag = "AntiVoidToggle",
Callback = function(Value)
States.AntiVoid = Value
end
})

MovementTab:CreateSection("Walk & Jump")

MovementTab:CreateToggle({
Name = "Enable WalkSpeed",
CurrentValue = false,
Flag = "WalkSpeedToggle",
Callback = function(Value)
States.WalkSpeedEnabled = Value
if Humanoid then
Humanoid.WalkSpeed = Value and Values.WalkSpeed or 16
end
end
})

MovementTab:CreateSlider({
Name = "WalkSpeed",
Range = {16, 500},
Increment = 1,
Suffix = " studs/s",
CurrentValue = 16,
Flag = "WalkSpeedSlider",
Callback = function(Value)
Values.WalkSpeed = Value
if States.WalkSpeedEnabled and Humanoid then
Humanoid.WalkSpeed = Value
end
end
})

MovementTab:CreateToggle({
Name = "Enable JumpPower",
CurrentValue = false,
Flag = "JumpPowerToggle",
Callback = function(Value)
States.JumpPowerEnabled = Value
if Humanoid then
Humanoid.JumpPower = Value and Values.JumpPower or 50
Humanoid.UseJumpPower = true
end
end
})

MovementTab:CreateSlider({
Name = "JumpPower",
Range = {50, 1000},
Increment = 1,
Suffix = " power",
CurrentValue = 50,
Flag = "JumpPowerSlider",
Callback = function(Value)
Values.JumpPower = Value
if States.JumpPowerEnabled and Humanoid then
Humanoid.JumpPower = Value
Humanoid.UseJumpPower = true
end
end
})

MovementTab:CreateToggle({
Name = "Infinite Jump",
CurrentValue = false,
Flag = "InfiniteJumpToggle",
Callback = function(Value)
States.InfiniteJump = Value
end
})

MovementTab:CreateToggle({
Name = "Noclip",
CurrentValue = false,
Flag = "NoclipToggle",
Callback = function(Value)
States.Noclip = Value
if Value then
StartNoclip()
else
StopNoclip()
end
end
})

MovementTab:CreateSection("Flight")

MovementTab:CreateToggle({
Name = "Fly",
CurrentValue = false,
Flag = "FlyToggle",
Callback = function(Value)
States.Fly = Value
if Value then
StartFly()
else
StopFly()
end
end
})

MovementTab:CreateSlider({
Name = "Fly Speed",
Range = {10, 500},
Increment = 5,
Suffix = " speed",
CurrentValue = 50,
Flag = "FlySpeedSlider",
Callback = function(Value)
Values.FlySpeed = Value
end
})

MovementTab:CreateKeybind({
Name = "Fly Toggle Keybind",
CurrentKeybind = "F",
HoldToInteract = false,
Flag = "FlyKeybind",
Callback = function()
States.Fly = not States.Fly
if States.Fly then
StartFly()
else
StopFly()
end
end
})

MovementTab:CreateSection("Vehicle Exploits")

MovementTab:CreateToggle({
Name = "Vehicle Fly",
CurrentValue = false,
Flag = "VehicleFlyToggle",
Callback = function(Value)
States.VehicleFly = Value
if Value then
StartVehicleFly()
else
StopVehicleFly()
end
end
})

MovementTab:CreateSlider({
Name = "Vehicle Fly Speed",
Range = {10, 500},
Increment = 5,
Suffix = " speed",
CurrentValue = 50,
Flag = "VehicleFlySpeedSlider",
Callback = function(Value)
Values.VehicleFlySpeed = Value
end
})

MovementTab:CreateSlider({
Name = "Vehicle Speed Multiplier",
Range = {1, 20},
Increment = 0.5,
Suffix = "x",
CurrentValue = 1,
Flag = "VehicleSpeedMultiplierSlider",
Callback = function(Value)
Values.VehicleBoost = Value
ApplyVehicleBoost(Value)
end
})

MovementTab:CreateSection("Teleportation")

MovementTab:CreateToggle({
Name = "Click TP (Ctrl + Click)",
CurrentValue = false,
Flag = "ClickTPToggle",
Callback = function(Value)
States.ClickTP = Value
end
})

VisualsTab:CreateSection("ESP Master")

VisualsTab:CreateToggle({
Name = "Master ESP",
CurrentValue = false,
Flag = "MasterESPToggle",
Callback = function(Value)
States.ESP = Value
if Value then
InitializeBoxESP()
end
UpdateESP()
end
})

VisualsTab:CreateToggle({
Name = "Name ESP",
CurrentValue = false,
Flag = "NameESPToggle",
Callback = function(Value)
States.NameESP = Value
UpdateESP()
end
})

VisualsTab:CreateToggle({
Name = "Box ESP (2D)",
CurrentValue = false,
Flag = "BoxESPToggle",
Callback = function(Value)
States.BoxESP = Value
if Value then
InitializeBoxESP()
else
UpdateBoxESPDrawings()
end
end
})

VisualsTab:CreateToggle({
Name = "Highlight ESP (Chams)",
CurrentValue = false,
Flag = "HighlightESPToggle",
Callback = function(Value)
States.HighlightESP = Value
UpdateESP()
end
})

VisualsTab:CreateToggle({
Name = "Health ESP",
CurrentValue = false,
Flag = "HealthESPToggle",
Callback = function(Value)
States.HealthESP = Value
UpdateESP()
end
})

VisualsTab:CreateSection("ESP Colors")

VisualsTab:CreateColorPicker({
Name = "Name Color",
Color = ESPColors.NameColor,
Flag = "NameColorPicker",
Callback = function(Value)
ESPColors.NameColor = Value
UpdateESP()
end
})

VisualsTab:CreateColorPicker({
Name = "Box Color",
Color = ESPColors.BoxColor,
Flag = "BoxColorPicker",
Callback = function(Value)
ESPColors.BoxColor = Value
end
})

VisualsTab:CreateColorPicker({
Name = "Highlight Fill Color",
Color = ESPColors.HighlightFillColor,
Flag = "HighlightFillColorPicker",
Callback = function(Value)
ESPColors.HighlightFillColor = Value
UpdateESP()
end
})

VisualsTab:CreateColorPicker({
Name = "Highlight Outline Color",
Color = ESPColors.HighlightOutlineColor,
Flag = "HighlightOutlineColorPicker",
Callback = function(Value)
ESPColors.HighlightOutlineColor = Value
UpdateESP()
end
})

VisualsTab:CreateColorPicker({
Name = "Health Color",
Color = ESPColors.HealthColor,
Flag = "HealthColorPicker",
Callback = function(Value)
ESPColors.HealthColor = Value
UpdateESP()
end
})

VisualsTab:CreateSection("Team Filters")

VisualsTab:CreateToggle({
Name = "Enable Team Whitelist",
CurrentValue = false,
Flag = "TeamWhitelistToggle",
Callback = function(Value)
ESPSettings.WhiteListEnabled = Value
UpdateESP()
end
})

WhiteListDropdown = VisualsTab:CreateDropdown({
Name = "Whitelist Team",
Options = GetTeamList(),
CurrentOption = {GetTeamList()[1]},
MultiSelection = true,
Flag = "WhitelistTeamDropdown",
Callback = function(Options)
ESPSettings.WhiteListTeams = {}
for _, team in ipairs(Options) do
ESPSettings.WhiteListTeams[team] = true
end
UpdateESP()
end
})

VisualsTab:CreateToggle({
Name = "Enable Team Blacklist",
CurrentValue = false,
Flag = "TeamBlacklistToggle",
Callback = function(Value)
ESPSettings.BlackListEnabled = Value
UpdateESP()
end
})

BlackListDropdown = VisualsTab:CreateDropdown({
Name = "Blacklist Team",
Options = GetTeamList(),
CurrentOption = {GetTeamList()[1]},
MultiSelection = true,
Flag = "BlacklistTeamDropdown",
Callback = function(Options)
ESPSettings.BlackListTeams = {}
for _, team in ipairs(Options) do
ESPSettings.BlackListTeams[team] = true
end
UpdateESP()
end
})

CombatTab:CreateSection("Target Elimination")

local SelectedFlingTarget = nil

FlingDropdown = CombatTab:CreateDropdown({
Name = "Selec
