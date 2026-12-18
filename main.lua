
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- // 1. INTERFAZ DE KEY (DISEÑO PERSONALIZADO)
local KeyGui = Instance.new("ScreenGui", CoreGui)
KeyGui.Name = "KeySystem"

local KeyFrame = Instance.new("Frame", KeyGui)
KeyFrame.Size = UDim2.new(0, 350, 0, 260)
KeyFrame.Position = UDim2.new(0.5, -175, 0.5, -130)
KeyFrame.BackgroundColor3 = Color3.fromRGB(11, 16, 28)
Instance.new("UICorner", KeyFrame).CornerRadius = UDim.new(0, 10)
local FrameStroke = Instance.new("UIStroke", KeyFrame)
FrameStroke.Color = Color3.fromRGB(0, 212, 255)
FrameStroke.Thickness = 2

local TitleKey = Instance.new("TextLabel", KeyFrame)
TitleKey.Size = UDim2.new(1, 0, 0, 50)
TitleKey.Text = "👑 CRISTOPHER HUB"
TitleKey.TextColor3 = Color3.fromRGB(0, 212, 255)
TitleKey.Font = Enum.Font.GothamBold
TitleKey.TextSize = 20
TitleKey.BackgroundTransparency = 1

local TextBox = Instance.new("TextBox", KeyFrame)
TextBox.Size = UDim2.new(0, 300, 0, 45)
TextBox.Position = UDim2.new(0, 25, 0, 60)
TextBox.PlaceholderText = "Introduce tu Key aquí..."
TextBox.BackgroundColor3 = Color3.fromRGB(18, 24, 38)
TextBox.TextColor3 = Color3.fromRGB(240, 245, 255)
TextBox.Font = Enum.Font.Gotham
Instance.new("UICorner", TextBox)
local BoxStroke = Instance.new("UIStroke", TextBox)
BoxStroke.Color = Color3.fromRGB(0, 212, 255)

local SubmitBtn = Instance.new("TextButton", KeyFrame)
SubmitBtn.Size = UDim2.new(0, 300, 0, 45)
SubmitBtn.Position = UDim2.new(0, 25, 0, 120)
SubmitBtn.Text = "✅ VALIDAR"
SubmitBtn.BackgroundColor3 = Color3.fromRGB(0, 212, 255)
SubmitBtn.TextColor3 = Color3.fromRGB(11, 16, 28)
SubmitBtn.Font = Enum.Font.GothamBold
Instance.new("UICorner", SubmitBtn)

local DiscordBtn = Instance.new("TextButton", KeyFrame)
DiscordBtn.Size = UDim2.new(0, 300, 0, 45)
DiscordBtn.Position = UDim2.new(0, 25, 0, 180)
DiscordBtn.Text = "💬 OBTENER KEY (DISCORD)"
DiscordBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
DiscordBtn.TextColor3 = Color3.fromRGB(200, 200, 200)
DiscordBtn.Font = Enum.Font.GothamMedium
Instance.new("UICorner", DiscordBtn)

-- // 2. LÓGICA DE VALIDACIÓN
SubmitBtn.MouseButton1Click:Connect(function()
if TextBox.Text == "FREE4U-QZYDH-HL697-B02EX" then
SubmitBtn.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
SubmitBtn.Text = "🎉 ¡ACCESO CONCEDIDO!"
task.wait(1)
KeyGui:Destroy()
LaunchHub()
else
TextBox.Text = ""
TextBox.PlaceholderText = "❌ ¡Key Incorrecta!"
SubmitBtn.BackgroundColor3 = Color3.fromRGB(231, 76, 60)
task.wait(0.5)
SubmitBtn.BackgroundColor3 = Color3.fromRGB(0, 212, 255)
SubmitBtn.Text = "✅ VALIDAR"
end
end)

DiscordBtn.MouseButton1Click:Connect(function()
if setclipboard then
setclipboard("https://discord.gg/vteYKJJeZ")
DiscordBtn.Text = "📋 ¡LINK COPIADO!"
task.wait(1.5)
DiscordBtn.Text = "💬 OBTENER KEY (DISCORD)"
end
end)

-- // 3. MOTOR COMPLETO DEL CRISTOPHER HUB
function LaunchHub()
local SavedPositionMain = UDim2.new(0.5, -220, 0.5, -160)
local SavedPositionMin = UDim2.new(0.5, -110, 0.05, 0)

if _G.CristopherHubInstance then
if _G.CristopherHubInstance:FindFirstChild("MainMenu") then
SavedPositionMain = _G.CristopherHubInstance.MainMenu.Position
end
if _G.CristopherHubInstance:FindFirstChild("MinimizedFrame") then
SavedPositionMin = _G.CristopherHubInstance.MinimizedFrame.Position
end
_G.CristopherHubInstance:Destroy()
end

local ScreenGui = Instance.new("ScreenGui", CoreGui)
ScreenGui.Name = "CristopherHub"
ScreenGui.ResetOnSpawn = false
_G.CristopherHubInstance = ScreenGui

local SaveData = {
TracerESP = false, HealthESP = false, ItemESP = false, XRay = false,
AutoRecon = false
}

pcall(function()
if readfile and isfile("CristopherHub_Config.json") then
local decoded = HttpService:JSONDecode(readfile("CristopherHub_Config.json"))
for k, v in pairs(decoded) do SaveData[k] = v end
end
end)

local Theme = {
Background = Color3.fromRGB(11, 16, 28),
Sidebar = Color3.fromRGB(7, 10, 18),
Card = Color3.fromRGB(18, 24, 38),
Accent = Color3.fromRGB(0, 212, 255),
AccentGlow = Color3.fromRGB(0, 110, 200),
TextLight = Color3.fromRGB(240, 245, 255),
TextDark = Color3.fromRGB(110, 125, 145),
CloseBtn = Color3.fromRGB(255, 90, 90),
MinimizeBtn = Color3.fromRGB(150, 160, 175)
}

local ToggleResetRegistry = {}
local SliderResetRegistry = {}
local SavedWaypoint = nil

local function ShowNotification(message)
local notif = Instance.new("Frame", ScreenGui)
notif.Size = UDim2.new(0, 260, 0, 40)
notif.Position = UDim2.new(0.5, -130, 1, 10)
notif.BackgroundColor3 = Theme.Card
Instance.new("UICorner", notif).CornerRadius = UDim.new(0, 6)
local stroke = Instance.new("UIStroke", notif)
stroke.Color = Theme.Accent

local label = Instance.new("TextLabel", notif)
label.Size = UDim2.new(1, -10, 1, 0)
label.Position = UDim2.new(0, 5, 0, 0)
label.BackgroundTransparency = 1
label.Text = message
label.TextColor3 = Theme.TextLight
label.Font = Enum.Font.GothamMedium
label.TextSize = 11
label.TextWrapped = true

notif:TweenPosition(UDim2.new(0.5, -130, 0.82, 0), "Out", "Quad", 0.25, true)
task.wait(3.5)
notif:TweenPosition(UDim2.new(0.5, -130, 1, 10), "In", "Quad", 0.25, true, function()
notif:Destroy()
end)
end

local function SaveScriptForAutoExecute()
pcall(function()
if writefile then
writefile("CristopherHub_AutoExec.lua", [[loadstring(game:HttpGet("https://raw.githubusercontent.com/CristopherYT/Hub/main/script.lua"))()]])
end
end)
end

local function AutoServerHop()
SaveScriptForAutoExecute()
ShowNotification("🔍 Buscando un nuevo servidor...")
task.wait(0.5)

local x = pcall(function()
local servers = {}
local req = game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100")
local data = HttpService:JSONDecode(req)
if data and data.data then
for _, v in pairs(data.data) do
if v.playing and v.playing < v.maxPlayers and v.id ~= game.JobId then
table.insert(servers, v.id)
end
end
end
if #servers > 0 then
TeleportService:TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)], LocalPlayer)
else
TeleportService:Teleport(game.PlaceId, LocalPlayer)
end
end)
if not x then
TeleportService:Teleport(game.PlaceId, LocalPlayer)
end
end

_G.AutoRejoinLoop = false
task.spawn(function()
SaveScriptForAutoExecute()
while true do
task.wait(1)
if _G.AutoRejoinLoop then
for i = 10, 1, -1 do
if not _G.AutoRejoinLoop then break end
task.wait(1)
end
if _G.AutoRejoinLoop then
AutoServerHop()
break
end
end
end
end)

game:GetService("GuiService").ErrorMessageChanged:Connect(function()
if SaveData.AutoRecon then
task.wait(2)
TeleportService:Teleport(game.PlaceId, LocalPlayer)
end
end)

----------------------------------------------------------------
-- ESP MOTOR
----------------------------------------------------------------
local tracerLines = {}

local function ToggleXRay(state)
for _, part in pairs(workspace:GetDescendants()) do
if part:IsA("BasePart") and not part.Parent:FindFirstChildOfClass("Humanoid") then
if state then
if not part:FindFirstChild("XRayOriginal") then
local val = Instance.new("NumberValue", part) val.Name = "XRayOriginal" val.Value = part.Transparency
part.Transparency = 0.65
end
else
if part:FindFirstChild("XRayOriginal") then
part.Transparency = part.XRayOriginal.Value
part.XRayOriginal:Destroy()
end
end
end
end
end

RunService.RenderStepped:Connect(function()
if not ScreenGui.Parent then return end

for _, p in pairs(Players:GetPlayers()) do
if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
local hrp = p.Character.HumanoidRootPart
local hum = p.Character.Humanoid
local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)

if SaveData.TracerESP and onScreen then
if not tracerLines[p.Name] then
local l = Drawing.new("Line") l.Thickness = 1.5 l.Color = Theme.Accent
tracerLines[p.Name] = l
end
tracerLines[p.Name].From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
tracerLines[p.Name].To = Vector2.new(pos.X, pos.Y)
tracerLines[p.Name].Visible = true
else
if tracerLines[p.Name] then tracerLines[p.Name].Visible = false end
end

if SaveData.HealthESP then
local tag = p.Character:FindFirstChild("HealthBarTag")
if not tag then
tag = Instance.new("BillboardGui", p.Character) tag.Name = "HealthBarTag"
tag.Size = UDim2.new(0, 90, 0, 11) tag.AlwaysOnTop = true tag.ExtentsOffset = Vector3.new(0, 3.8, 0)
local bg = Instance.new("Frame", tag) bg.Size = UDim2.new(1, 0, 1, 0) bg.BackgroundColor3 = Color3.fromRGB(30,30,30)
local bar = Instance.new("Frame", bg) bar.Name = "Bar" bar.Size = UDim2.new(1, 0, 1, 0) bar.BackgroundColor3 = Color3.fromRGB(46, 204, 113)
else
local bar = tag:FindFirstChild("Frame") and tag.Frame:FindFirstChild("Bar")
if bar then bar.Size = UDim2.new(math.clamp(hum.Health / hum.MaxHealth, 0, 1), 0, 1, 0) end
end
else
if p.Character:FindFirstChild("HealthBarTag") then p.Character.HealthBarTag:Destroy() end
end
else
if tracerLines[p.Name] then tracerLines[p.Name].Visible = false end
end
end

if SaveData.ItemESP then
for _, obj in pairs(workspace:GetDescendants()) do
if obj:IsA("BasePart") and not obj.Parent:FindFirstChildOfClass("Humanoid") then
local n = string.lower(obj.Name)
if (string.find(n, "item") or string.find(n, "key") or string.find(n, "chest") or string.find(n, "box") or string.find(n, "tool")) and not obj:FindFirstChild("ItemTag") then
local bgui = Instance.new("BillboardGui", obj) bgui.Name = "ItemTag"
bgui.Size = UDim2.new(0, 80, 0, 20) bgui.AlwaysOnTop = true
local tl = Instance.new("TextLabel", bgui) tl.Size = UDim2.new(1,0,1,0) tl.Text = obj.Name
tl.TextColor3 = Color3.fromRGB(241, 196, 15) tl.Font = Enum.Font.GothamBold tl.TextSize = 10 tl.BackgroundTransparency = 1
end
end
end
else
for _, obj in pairs(workspace:GetDescendants()) do
if obj:IsA("BillboardGui") and obj.Name == "ItemTag" then obj:Destroy() end
end
end
end)

----------------------------------------------------------------
-- ASISTENCIA JUEGO
----------------------------------------------------------------
_G.InfJump = false
UserInputService.JumpRequest:Connect(function()
if _G.InfJump and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
end
end)

_G.PlayerESP = false
_G.PlayerChams = false
_G.NamesESP = false

local function CreateESP(plr)
task.spawn(function()
while task.wait(0.4) do
if not _G.PlayerESP and not _G.PlayerChams and not _G.NamesESP then
if plr.Character then
if plr.Character:FindFirstChild("ESPHighlight") then plr.Character.ESPHighlight:Destroy() end
if plr.Character:FindFirstChild("ESPBox") then plr.Character.ESPBox:Destroy() end
if plr.Character:FindFirstChild("ESPNameTag") then plr.Character.ESPNameTag:Destroy() end
end
continue
end

if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") and plr.Character:FindFirstChild("Humanoid") and plr.Character.Humanoid.Health > 0 then
local char = plr.Character
local hrp = char.HumanoidRootPart

if _G.PlayerChams then
local highlight = char:FindFirstChild("ESPHighlight")
if not highlight then
highlight = Instance.new("Highlight")
highlight.Name = "ESPHighlight"
highlight.Parent = char
end
highlight.FillColor = Theme.Accent
highlight.OutlineColor = Theme.TextLight
highlight.FillTransparency = 0.4
highlight.OutlineTransparency = 0
else
if char:FindFirstChild("ESPHighlight") then char.ESPHighlight:Destroy() end
end

if _G.PlayerESP then
local box = char:FindFirstChild("ESPBox")
if not box then
box = Instance.new("BoxHandleAdornment")
box.Name = "ESPBox"
box.Size = Vector3.new(4, 5.5, 4)
box.Color3 = Color3.fromRGB(255, 0, 85)
box.AlwaysOnTop = true
box.ZIndex = 5
box.Transparency = 0.6
box.Adornee = hrp
box.Parent = char
end
else
if char:FindFirstChild("ESPBox") then char.ESPBox:Destroy() end
end

if _G.NamesESP then
local tag = char:FindFirstChild("ESPNameTag")
local label
if not tag then
tag = Instance.new("BillboardGui")
tag.Name = "ESPNameTag"
tag.Size = UDim2.new(0, 220, 0, 40)
tag.AlwaysOnTop = true
tag.ExtentsOffset = Vector3.new(0, 3.5, 0)

label = Instance.new("TextLabel")
label.Name = "TagLabel"
label.Size = UDim2.new(1, 0, 1, 0)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.fromRGB(0, 212, 255)
label.Font = Enum.Font.GothamBold
label.TextSize = 13
label.TextStrokeTransparency = 0
label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
label.Parent = tag
tag.Parent = char
else
label = tag:FindFirstChild("TagLabel")
end

if label and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
local myHrp = LocalPlayer.Character.HumanoidRootPart
local distance = math.floor((myHrp.Position - hrp.Position).Magnitude)
label.Text = plr.Name .. " [" .. tostring(distance) .. "m]"
end
else
if char:FindFirstChild("ESPNameTag") then char.ESPNameTag:Destroy() end
end
end
end
end)
end

for _, p in pairs(Players:GetPlayers()) do CreateESP(p) end
Players.PlayerAdded:Connect(CreateESP)

local function GetClosestPlayer3D()
local target = nil
local minDist = math.huge
if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
local myHrp = LocalPlayer.Character.HumanoidRootPart
for _, p in pairs(Players:GetPlayers()) do
if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
local enemyHrp = p.Character.HumanoidRootPart
local dist = (myHrp.Position - enemyHrp.Position).Magnitude
if dist < minDist then
minDist = dist
target = p
end
end
end
end
return target
end

RunService.RenderStepped:Connect(function()
if _G.Aimbot and LocalPlayer.Character then
local target = GetClosestPlayer3D()
if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") then
local camera = workspace.CurrentCamera
local targetPos = target.Character.HumanoidRootPart.Position
camera.CFrame = CFrame.new(camera.CFrame.Position, targetPos)
end
end
if _G.FullBright then
Lighting.Ambient = Color3.fromRGB(255, 255, 255)
Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
end
end)

pcall(function()
LocalPlayer.Idled:Connect(function()
if _G.AntiAFK then
local virtualUser = game:GetService("VirtualUser")
virtualUser:CaptureController()
virtualUser:ClickButton2(Vector2.new(0,0))
end
end)
end)

----------------------------------------------------------------
-- CONTROL DE VUELO
----------------------------------------------------------------
_G.FlySpeed = 50
local flyConnection

local function ToggleFly(state)
_G.Flying = state
if state then
local char = LocalPlayer.Character
local hrp = char:WaitForChild("HumanoidRootPart")
local hum = char:WaitForChild("Humanoid")

local bg = Instance.new("BodyGyro", hrp)
bg.P = 9e4
bg.maxTorque = Vector3.new(9e9, 9e9, 9e9)

local bv = Instance.new("BodyVelocity", hrp)
bv.maxForce = Vector3.new(9e9, 9e9, 9e9)

hum.PlatformStand = true
local camera = workspace.CurrentCamera

flyConnection = RunService.RenderStepped:Connect(function()
if not char or not hrp or not _G.Flying then return end
bg.cframe = camera.CFrame

if hum.MoveDirection.Magnitude > 0 then
local rawDirection = camera.CFrame:VectorToWorldSpace(Vector3.new(hum.MoveDirection.X, 0, hum.MoveDirection.Z))
bv.velocity = rawDirection.Unit * _G.FlySpeed
else
bv.velocity = Vector3.new(0, 0, 0)
end
end)
else
if flyConnection then flyConnection:Disconnect() end
if LocalPlayer.Character then
local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
local hum = LocalPlayer.Character:FindFirstChild("Humanoid")
if hrp then
if hrp:FindFirstChild("BodyGyro") then hrp.BodyGyro:Destroy() end
if hrp:FindFirstChild("BodyVelocity") then hrp.BodyVelocity:Destroy() end
end
if hum then hum.PlatformStand = false end
end
end
end

RunService.Stepped:Connect(function()
if _G.Noclip and LocalPlayer.Character then
for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
if part:IsA("BasePart") then part.CanCollide = false end
end
end
if _G.HitboxExpander then
for _, p in pairs(Players:GetPlayers()) do
if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
p.Character.HumanoidRootPart.Size = Vector3.new(_G.HitboxSize or 15, _G.HitboxSize or 15, _G.HitboxSize or 15)
p.Character.HumanoidRootPart.Transparency = 0.7
p.Character.HumanoidRootPart.CanCollide = false
end
end
end
end)

----------------------------------------------------------------
-- INTERFAZ GRÁFICA BASE
----------------------------------------------------------------
local ToggleButton = Instance.new("ImageButton", ScreenGui)
ToggleButton.Size = UDim2.new(0, 60, 0, 60)
ToggleButton.Position = UDim2.new(0.05, 0, 0.2, 0)
ToggleButton.Image = "rbxassetid://17251781256"
ToggleButton.ScaleType = Enum.ScaleType.Crop
ToggleButton.Draggable = true
ToggleButton.BackgroundColor3 = Theme.Card
Instance.new("UICorner", ToggleButton).CornerRadius = UDim.new(1, 0)
Instance.new("UIStroke", ToggleButton).Color = Theme.Accent

local MinimizedFrame = Instance.new("Frame", ScreenGui)
MinimizedFrame.Name = "MinimizedFrame"
MinimizedFrame.Size = UDim2.new(0, 220, 0, 45)
MinimizedFrame.Position = SavedPositionMin
MinimizedFrame.BackgroundColor3 = Theme.Background
MinimizedFrame.Visible = false
Instance.new("UICorner", MinimizedFrame).CornerRadius = UDim.new(0, 10)
Instance.new("UIStroke", MinimizedFrame).Color = Theme.AccentGlow

local MinimizedText = Instance.new("TextLabel", MinimizedFrame)
MinimizedText.Size = UDim2.new(1, -60, 1, 0)
MinimizedText.Position = UDim2.new(0, 15, 0, 0)
MinimizedText.BackgroundTransparency = 1
MinimizedText.Text = "👑 CRISTOPHER HUB"
MinimizedText.TextColor3 = Theme.TextLight
MinimizedText.Font = Enum.Font.GothamBold
MinimizedText.TextSize = 13
MinimizedText.TextXAlignment = Enum.TextXAlignment.Left

local OpenCButton = Instance.new("TextButton", MinimizedFrame)
OpenCButton.Size = UDim2.new(0, 30, 0, 30)
OpenCButton.Position = UDim2.new(1, -40, 0, 7.5)
OpenCButton.BackgroundColor3 = Theme.Card
OpenCButton.Text = "👁️"
OpenCButton.TextColor3 = Theme.Accent
OpenCButton.Font = Enum.Font.GothamBold
OpenCButton.TextSize = 13
Instance.new("UICorner", OpenCButton).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", OpenCButton).Color = Theme.Accent

local MainMenu = Instance.new("Frame", ScreenGui)
MainMenu.Name = "MainMenu"
MainMenu.Size = UDim2.new(0, 520, 0, 320)
MainMenu.Position = SavedPositionMain
MainMenu.BackgroundColor3 = Theme.Background
MainMenu.ClipsDescendants = true
MainMenu.Visible = true
Instance.new("UICorner", MainMenu).CornerRadius = UDim.new(0, 12)
Instance.new("UIStroke", MainMenu).Color = Theme.AccentGlow

local AnimeBackground = Instance.new("ImageLabel", MainMenu)
AnimeBackground.Name = "AnimeBackground"
AnimeBackground.Size = UDim2.new(1, 0, 1, 0)
AnimeBackground.Position = UDim2.new(0, 0, 0, 0)
AnimeBackground.Image = "rbxassetid://13589252063"
AnimeBackground.ScaleType = Enum.ScaleType.Crop
AnimeBackground.ZIndex = 0
Instance.new("UICorner", AnimeBackground).CornerRadius = UDim.new(0, 12)

local DarkOverlay = Instance.new("Frame", AnimeBackground)
DarkOverlay.Size = UDim2.new(1, 0, 1, 0)
DarkOverlay.BackgroundColor3 = Color3.fromRGB(11, 16, 28)
DarkOverlay.BackgroundTransparency = 0.35
DarkOverlay.BorderSizePixel = 0
DarkOverlay.ZIndex = 0
Instance.new("UICorner", DarkOverlay).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel", MainMenu)
Title.Size = UDim2.new(1, -100, 0, 50)
Title.Position = UDim2.new(0, 20, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "👑 CRISTOPHER HUB"
Title.TextColor3 = Theme.Accent
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 22
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.ZIndex = 2

local function AnimateMenuTransition(frame, open)
if open then
frame.Size = UDim2.new(0, 10, 0, 10)
frame.Visible = true
local sizeTween = TweenService:Create(frame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = UDim2.new(0, 520, 0, 320)})
sizeTween:Play()
else
local sizeTween = TweenService:Create(frame, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Size = UDim2.new(0, 10, 0, 10)})
sizeTween:Play()
sizeTween.Completed:Connect(function()
frame.Visible = false
frame.Size = UDim2.new(0, 520, 0, 320)
end)
end
end

local function CreateCtrlBtn(text, posOffset, baseColor, callback)
local btn = Instance.new("TextButton", MainMenu)
btn.Size = UDim2.new(0, 30, 0, 30)
btn.Position = UDim2.new(1, posOffset, 0, 10)
btn.BackgroundColor3 = Theme.Card
btn.Text = text
btn.TextColor3 = baseColor
btn.Font = Enum.Font.GothamBold
btn.TextSize = 12
btn.ZIndex = 2
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", btn).Color = baseColor
btn.MouseButton1Click:Connect(callback)
end

CreateCtrlBtn("✕", -40, Theme.CloseBtn, function() _G.CristopherHubInstance = nil ScreenGui:Destroy() end)
CreateCtrlBtn("—", -75, Theme.MinimizeBtn, function()
AnimateMenuTransition(MainMenu, false)
task.wait(0.25)
MinimizedFrame.Visible = true
end)

local Sidebar = Instance.new("ScrollingFrame", MainMenu)
Sidebar.Size = UDim2.new(0, 115, 1, -65)
Sidebar.Position = UDim2.new(0, 10, 0, 55)
Sidebar.BackgroundColor3 = Theme.Sidebar
Sidebar.BackgroundTransparency = 0.1
Sidebar.ScrollBarThickness = 0
Sidebar.CanvasSize = UDim2.new(0, 0, 0, 0)
Sidebar.ZIndex = 2
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 8)

local SideList = Instance.new("UIListLayout", Sidebar)
SideList.Padding = UDim.new(0, 8)
SideList.HorizontalAlignment = Enum.HorizontalAlignment.Center
SideList.SortOrder = Enum.SortOrder.LayoutOrder
SideList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
Sidebar.CanvasSize = UDim2.new(0, 0, 0, SideList.AbsoluteContentSize.Y + 10)
end)

local PageContainer = Instance.new("Frame", MainMenu)
PageContainer.Size = UDim2.new(1, -145, 1, -65)
PageContainer.Position = UDim2.new(0, 135, 0, 55)
PageContainer.BackgroundTransparency = 1
PageContainer.ZIndex = 2

local tabs = {}
local activeTab = nil
local tabOrderCounter = 0

local function CreateTab(name)
tabOrderCounter = tabOrderCounter + 1
local page = Instance.new("ScrollingFrame", PageContainer)
page.Size = UDim2.new(1, 0, 1, 0)
page.BackgroundTransparency = 1
page.Visible = false
page.ScrollBarThickness = 4
page.ScrollBarImageColor3 = Theme.Accent
page.ZIndex = 2

local list = Instance.new("UIListLayout", page)
list.Padding = UDim.new(0, 6)
list.SortOrder = Enum.SortOrder.LayoutOrder
list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
page.CanvasSize = UDim2.new(0, 0, 0, list.AbsoluteContentSize.Y + 10)
end)

local tabBtn = Instance.new("TextButton", Sidebar)
tabBtn.Size = UDim2.new(0, 100, 0, 36)
tabBtn.BackgroundColor3 = Theme.Background
tabBtn.Text = name
tabBtn.TextColor3 = Theme.TextDark
tabBtn.Font = Enum.Font.GothamBold
tabBtn.TextSize = 12
tabBtn.LayoutOrder = tabOrderCounter
tabBtn.ZIndex = 3
Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 6)
local tabStroke = Instance.new("UIStroke", tabBtn)
tabStroke.Color = Theme.Card

tabBtn.MouseButton1Click:Connect(function()
for _, t in pairs(tabs) do
t.Page.Visible = false
t.Btn.TextColor3 = Theme.TextDark
t.Stroke.Color = Theme.Card
end
page.Visible = true
tabBtn.TextColor3 = Theme.Accent
tabStroke.Color = Theme.AccentGlow
end)

tabs[name] = {Page = page, Btn = tabBtn, Stroke = tabStroke}
if not activeTab then
page.Visible = true
tabBtn.TextColor3 = Theme.Accent
tabStroke.Color = Theme.AccentGlow
activeTab = name
end
return page
end

----------------------------------------------------------------
-- ARQUITECTURA DE OBJETOS DINÁMICOS
----------------------------------------------------------------
local function AddToggle(parent, text, default, callback)
local card = Instance.new("Frame", parent)
card.Size = UDim2.new(1, -5, 0, 55)
card.BackgroundColor3 = Theme.Card
card.BackgroundTransparency = 0.15
card.ZIndex = 2
Instance.new("UICorner", card).CornerRadius = UDim.new(0, 6)

local label = Instance.new("TextLabel", card)
label.Size = UDim2.new(1, -24, 0, 22)
label.Position = UDim2.new(0, 12, 0, 4)
label.BackgroundTransparency = 1
label.Text = text
label.TextColor3 = Theme.TextLight
label.Font = Enum.Font.GothamMedium
label.TextSize = 13
label.TextXAlignment = Enum.TextXAlignment.Left
label.ZIndex = 3

local switch = Instance.new("TextButton", card)
switch.Size = UDim2.new(0, 45, 0, 20)
switch.Position = UDim2.new(0, 12, 0, 28)
switch.BackgroundColor3 = default and Theme.Accent or Theme.Background
switch.Text = ""
switch.ZIndex = 3
Instance.new("UICorner", switch).CornerRadius = UDim.new(1, 0)

local circle = Instance.new("Frame", switch)
circle.Size = UDim2.new(0, 14, 0, 14)
circle.Position = default and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
circle.BackgroundColor3 = Theme.TextLight
circle.ZIndex = 4
Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)

local state = default
local function updateVisuals(newState)
state = newState
local targetPos = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
local targetColor = state and Theme.Accent or Theme.Background
TweenService:Create(circle, TweenInfo.new(0.12), {Position = targetPos}):Play()
TweenService:Create(switch, TweenInfo.new(0.12), {BackgroundColor3 = targetColor}):Play()
end

switch.MouseButton1Click:Connect(function()
updateVisuals(not state)
callback(state)
end)

table.insert(ToggleResetRegistry, function()
if state then updateVisuals(false) callback(false) end
end)
end

local function AddHubDataToggle(parent, text, saveKey, callback)
local card = Instance.new("Frame", parent) card.Size = UDim2.new(1, -5, 0, 55) card.BackgroundColor3 = Theme.Card
card.BackgroundTransparency = 0.15 card.ZIndex = 2
Instance.new("UICorner", card).CornerRadius = UDim.new(0, 6)
local label = Instance.new("TextLabel", card) label.Size = UDim2.new(1, -24, 0, 22) label.Position = UDim2.new(0, 12, 0, 4)
label.Text = text label.TextColor3 = Theme.TextLight label.Font = Enum.Font.GothamMedium label.TextSize = 13 label.TextXAlignment = Enum.TextXAlignment.Left label.BackgroundTransparency = 1 label.ZIndex = 3
local switch = Instance.new("TextButton", card) switch.Size = UDim2.new(0, 45, 0, 20) switch.Position = UDim2.new(0, 12, 0, 28)
switch.BackgroundColor3 = SaveData[saveKey] and Theme.Accent or Theme.Background switch.Text = "" switch.ZIndex = 3
Instance.new("UICorner", switch).CornerRadius = UDim.new(1, 0)
local circle = Instance.new("Frame", switch) circle.Size = UDim2.new(0, 14, 0, 14) circle.Position = SaveData[saveKey] and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
circle.BackgroundColor3 = Theme.TextLight circle.ZIndex = 4 Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)
switch.MouseButton1Click:Connect(function()
SaveData[saveKey] = not SaveData[saveKey]
local targetPos = SaveData[saveKey] and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
TweenService:Create(circle, TweenInfo.new(0.12), {Position = targetPos}):Play()
TweenService:Create(switch, TweenInfo.new(0.12), {BackgroundColor3 = SaveData[saveKey] and Theme.Accent or Theme.Background}):Play()
callback(SaveData[saveKey])
end)
callback(SaveData[saveKey])
end

-- // REPARACIÓN CRÍTICA DEL SLIDER (SISTEMA DE SUBIR/BAJAR FLUIDO Y SIN TRABAS)
local function AddSlider(parent, text, min, max, default, callback)
local card = Instance.new("Frame", parent)
card.Size = UDim2.new(1, -5, 0, 55)
card.BackgroundColor3 = Theme.Card
card.BackgroundTransparency = 0.15
card.ZIndex = 2
Instance.new("UICorner", card).CornerRadius = UDim.new(0, 6)

local label = Instance.new("TextLabel", card)
label.Size = UDim2.new(1, -24, 0, 22)
label.Position = UDim2.new(0, 12, 0, 4)
label.BackgroundTransparency = 1
label.Text = text .. ": " .. tostring(default)
label.TextColor3 = Theme.TextLight
label.Font = Enum.Font.GothamMedium
label.TextSize = 13
label.TextXAlignment = Enum.TextXAlignment.Left
label.ZIndex = 3

local track = Instance.new("Frame", card) -- Corregido parent de track a card
track.Size = UDim2.new(1, -24, 0, 5)
track.Position = UDim2.new(0, 12, 0, 36)
track.BackgroundColor3 = Theme.Background
track.BorderSizePixel = 0
track.ZIndex = 3

local fill = Instance.new("Frame", track)
fill.Size = UDim2.new((default - min)/(max - min), 0, 1, 0)
fill.BackgroundColor3 = Theme.Accent
fill.BorderSizePixel = 0
fill.ZIndex = 3

local knob = Instance.new("Frame", track)
knob.Size = UDim2.new(0, 14, 0, 14)
knob.Position = UDim2.new((default - min)/(max - min), -7, 0.5, -7)
knob.BackgroundColor3 = Theme.TextLight
knob.ZIndex = 4
Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

local function update(input)
local inputPos = input.Position.X
local trackPos = track.AbsolutePosition.X
local trackSize = track.AbsoluteSize.X

if trackSize > 0 then
local pos = math.clamp((inputPos - trackPos) / trackSize, 0, 1)
knob.Position = UDim2.new(pos, -7, 0.5, -7)
fill.Size = UDim2.new(pos, 0, 1, 0)

local value = math.floor(min + (max - min) * pos)
label.Text = text .. ": " .. tostring(value)
callback(value)
end
end

local dragging = false

-- Evento inicial que detecta el click en la tarjeta entera para mayor comodidad móvil
card.InputBegan:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging = true
update(input)
end
end)

-- Escucha global para evitar que el slider se quede pegado al arrastrar rápido en móvil
UserInputService.InputChanged:Connect(function(input)
if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
update(input)
end
end)

UserInputService.InputEnded:Connect(function(input)
if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
dragging = false
end
end)

table.insert(SliderResetRegistry, function(resetValue)
local pos = math.clamp((resetValue - min) / (max - min), 0, 1)
knob.Position = UDim2.new(pos, -7, 0.5, -7)
fill.Size = UDim2.new(pos, 0, 1, 0)
label.Text = text .. ": " .. tostring(resetValue)
callback(resetValue)
end)
end

local function AddButton(parent, text, callback)
local card = Instance.new("Frame", parent)
card.Size = UDim2.new(1, -5, 0, 50)
card.BackgroundColor3 = Theme.Card
card.BackgroundTransparency = 0.15
card.ZIndex = 2
Instance.new("UICorner", card).CornerRadius = UDim.new(0, 6)

local btn = Instance.new("TextButton", card)
btn.Size = UDim2.new(1, -24, 0, 32)
btn.Position = UDim2.new(0, 12, 0.5, -16)
btn.BackgroundColor3 = Theme.Background
btn.Text = text
btn.TextColor3 = Theme.TextLight
btn.Font = Enum.Font.GothamBold
btn.TextSize = 13
btn.ZIndex = 3
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
Instance.new("UIStroke", btn).Color = Theme.AccentGlow

btn.MouseButton1Click:Connect(callback)
return btn
end

local function AddSocialButton(parent, text, url, color)
local btn = Instance.new("TextButton", parent)
btn.Size = UDim2.new(1, -5, 0, 42)
btn.BackgroundColor3 = Theme.Card
btn.BackgroundTransparency = 0.15
btn.Text = "Ir a mi " .. text
btn.TextColor3 = Theme.TextLight
btn.Font = Enum.Font.GothamBold
btn.TextSize = 14
btn.ZIndex = 2
Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
local stroke = Instance.new("UIStroke", btn)
stroke.Color = color
stroke.Thickness = 1.5

btn.MouseButton1Click:Connect(function()
if setclipboard then setclipboard(url) ShowNotification("📋 ¡Link copiado!") end
end)
end

-- // 👥 DISEÑO ULTRA-ESTÉTICO MEJORADO PARA LA SECCIÓN DE CRÉDITOS
local function AddPremiumCreditLabel(parent, role, name)
local card = Instance.new("Frame", parent)
card.Size = UDim2.new(1, -5, 0, 85)
card.BackgroundColor3 = Color3.fromRGB(15, 23, 42) -- Color slate oscuro premium
card.BackgroundTransparency = 0.1
card.ZIndex = 2
Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)

-- Borde con brillo degradado de color cyan brillante
local premiumStroke = Instance.new("UIStroke", card)
premiumStroke.Color = Color3.fromRGB(0, 212, 255)
premiumStroke.Thickness = 1.5

-- Corona de creador gigante decorativa al fondo
local crownBg = Instance.new("TextLabel", card)
crownBg.Size = UDim2.new(0, 50, 0, 50)
crownBg.Position = UDim2.new(1, -65, 0.5, -25)
crownBg.BackgroundTransparency = 1
crownBg.Text = "👑"
crownBg.TextSize = 40
crownBg.TextTransparency = 0.7
crownBg.ZIndex = 2

-- Etiqueta del Rol
local labelRole = Instance.new("TextLabel", card)
labelRole.Size = UDim2.new(1, -20, 0, 25)
labelRole.Position = UDim2.new(0, 16, 0, 12)
labelRole.BackgroundTransparency = 1
labelRole.Text = string.upper(role)
labelRole.TextColor3 = Theme.Accent
labelRole.Font = Enum.Font.GothamBlack
labelRole.TextSize = 11
labelRole.TextXAlignment = Enum.TextXAlignment.Left
labelRole.ZIndex = 3

-- Nombre del Creador Destacado
local labelName = Instance.new("TextLabel", card)
labelName.Size = UDim2.new(1, -80, 0, 30)
labelName.Position = UDim2.new(0, 16, 0, 35)
labelName.BackgroundTransparency = 1
labelName.Text = name
labelName.TextColor3 = Color3.fromRGB(255, 255, 255)
labelName.Font = Enum.Font.GothamBlack
labelName.TextSize = 22
labelName.TextXAlignment = Enum.TextXAlignment.Left
labelName.ZIndex = 3

-- Pequeño subtítulo inferior
local labelSub = Instance.new("TextLabel", card)
labelSub.Size = UDim2.new(1, -20, 0, 15)
labelSub.Position = UDim2.new(0, 16, 0, 62)
labelSub.BackgroundTransparency = 1
labelSub.Text = "Desarrollador Principal de la Infraestructura"
labelSub.TextColor3 = Color3.fromRGB(130, 145, 170)
labelSub.Font = Enum.Font.GothamMedium
labelSub.TextSize = 10
labelSub.TextXAlignment = Enum.TextXAlignment.Left
labelSub.ZIndex = 3
end

----------------------------------------------------------------
-- CREACIÓN DINÁMICA DE PESTAÑAS (CON EMOJIS)
----------------------------------------------------------------
local RedesTab = CreateTab("🌐 Redes")
local MainTab = CreateTab("⚡ Main")
local TeleTab = CreateTab("📍 Teleports")
local VisTab = CreateTab("👁️ Visuals")
 local MiscTab = CreateTab("📦 Misc")

local VisualPageMejorado = CreateTab("🔥 ESP Upgrade")
local PerfPage = CreateTab("⚙️ Performance")
local UiPage = CreateTab("🛠️ Interfaz")
local CreditsTab = CreateTab("👥 Créditos")

-- PESTAÑA REDES
AddSocialButton(RedesTab, "YouTube 🎥", "https://youtube.com/@cris___295?si=FR7aw3jYimnI36i_", Color3.fromRGB(255, 0, 0))
AddSocialButton(RedesTab, "TikTok 📱", "https://www.tiktok.com/@cris___296", Color3.fromRGB(0, 242, 234))
AddSocialButton(RedesTab, "Instagram 📸", "https://www.instagram.com/cris___296?igsh=MXkxOHNsbnJvNDc0Ng==", Color3.fromRGB(225, 48, 108))

-- PESTAÑA MAIN
AddToggle(MainTab, "🦘 Infinite Jump", false, function(state) _G.InfJump = state end)
AddToggle(MainTab, "👻 Noclip (Atravesar Paredes)", false, function(state) _G.Noclip = state end)
AddToggle(MainTab, "🦅 Fly (Volar de Frente)", false, function(state) ToggleFly(state) end)
AddSlider(MainTab, "🚀 Velocidad de Vuelo", 10, 200, 50, function(value) _G.FlySpeed = value end)
AddToggle(MainTab, "🎯 Aimbot (Fijador Magnético 3D)", false, function(state) _G.Aimbot = state end)

AddSlider(MainTab, "🦘 Jump Power (Súper Salto)", 50, 400, 50, function(value)
if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
LocalPlayer.Character.Humanoid.UseJumpPower = true
LocalPlayer.Character.Humanoid.JumpPower = value
end
end)
AddSlider(MainTab, "👟 Walkspeed (Caminar)", 16, 200, 16, function(value)
if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
LocalPlayer.Character.Humanoid.WalkSpeed = value
end
end)

AddToggle(MainTab, "🧍 Hitbox Expander (Enemigos Gigantes)", false, function(state)
_G.HitboxExpander = state
if not state then
for _, p in pairs(Players:GetPlayers()) do
if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
p.Character.HumanoidRootPart.Size = Vector3.new(2, 2, 1)
p.Character.HumanoidRootPart.Transparency = 0
end
end
end
end)
AddSlider(MainTab, "📐 Tamaño de la Hitbox", 2, 40, 15, function(value) _G.HitboxSize = value end)

-- PESTAÑA TELEPORTS
AddButton(TeleTab, "🏃 TP al Jugador más cercano", function()
if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
local target, minDist = nil, math.huge
for _, p in pairs(Players:GetPlayers()) do
if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
local dist = (LocalPlayer.Character.HumanoidRootPart.Position - p.Character.HumanoidRootPart.Position).Magnitude
if dist < minDist then minDist = dist target = p end
end
end
if target then LocalPlayer.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.new(0, 2, 0) end
end
end)
AddButton(TeleTab, "🎲 TP a Jugador Aleatorio", function()
local plrs = {}
for _, p in pairs(Players:GetPlayers()) do if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then table.insert(plrs, p) end end
if #plrs > 0 then
local rand = plrs[math.random(1, #plrs)]
LocalPlayer.Character.HumanoidRootPart.CFrame = rand.Character.HumanoidRootPart.CFrame * CFrame.new(0, 2, 0)
ShowNotification("🙌 Teletransportado a: " .. rand.Name)
end
end)
AddButton(TeleTab, "💾 Guardar Posición Actual (Waypoint)", function()
if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
SavedWaypoint = LocalPlayer.Character.HumanoidRootPart.CFrame
ShowNotification("💾 ¡Posición guardada exitosamente!")
end
end)
AddButton(TeleTab, "🌀 TP a Posición Guardada", function()
if SavedWaypoint and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
LocalPlayer.Character.HumanoidRootPart.CFrame = SavedWaypoint
else
ShowNotification("⚠️ No tienes ninguna posición guardada.")
end
end)

-- PESTAÑA VISUALS
AddToggle(VisTab, "📦 Player Box ESP", false, function(state) _G.PlayerESP = state end)
AddToggle(VisTab, "🎨 Player Chams (Paredes de Color)", false, function(state) _G.PlayerChams = state end)
AddToggle(VisTab, "🏷️ Nombres a Distancia (ESP Names)", false, function(state) _G.NamesESP = state end)
AddToggle(VisTab, "☀️ FullBright (Visión Nocturna)", false, function(state)
_G.FullBright = state
if not state then
Lighting.Ambient = Color3.fromRGB(0,0,0)
Lighting.OutdoorAmbient = Color3.fromRGB(0,0,0)
end
end)

-- PESTAÑA MISC
AddToggle(MiscTab, "🔄 Auto-Rejoin (10s Loop)", false, function(state)
_G.AutoRejoinLoop = state
if state then ShowNotification("🔄 Bucle de Rejoin activado") else ShowNotification("❌ Bucle de Rejoin cancelado.") end
end)
AddButton(MiscTab, "🚀 Server Hop Manual (Cambiar Servidor)", function() AutoServerHop() end)
AddSlider(MiscTab, "🌍 Gravedad del Mundo", 0, 500, 196, function(value) workspace.Gravity = value end)
AddToggle(MiscTab, "⏳ Anti-AFK (Modo Infinito)", false, function(state) if state then ShowNotification("⏳ ¡Anti-AFK Activado con éxito!") end end)
AddButton(MiscTab, "💥 FPS Boost / Optimizar Mapa", function()
for _, obj in pairs(workspace:GetDescendants()) do
if obj:IsA("Decal") or obj:IsA("Texture") then obj:Destroy()
elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") then obj.Enabled = false end
end
ShowNotification("💥 ¡Servidor Optimizado!")
end)
AddButton(MiscTab, "🗑️ Reset / Limpiar Todo", function()
for _, r in pairs(ToggleResetRegistry) do r() end
for _, s in pairs(SliderResetRegistry) do s(16) end
_G.InfJump, _G.Noclip, _G.Aimbot, _G.HitboxExpander, _G.AntiAFK
