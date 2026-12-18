local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer

-- ── REMOTES (COBALT) ────────────────────────────────────
local NetFolder = ReplicatedStorage:WaitForChild("Packages", 10)
	and ReplicatedStorage.Packages:WaitForChild("Net", 10)

local ShopRemote = NetFolder and NetFolder:FindFirstChild("RF/BrainrotShopAction")

-- ── VISOR 3D ACTIVO ─────────────────────────────────────
local ActiveViewerConn = nil
local ActiveViewerGui = nil

-- ── CONFIGURACIÓN V2.0 ──────────────────────────────────
local DefaultHubConfig = {
	Animations = true,
	Notifications = true,
	ThemeIndex = 1
}

local HubConfig = {
	Animations = DefaultHubConfig.Animations,
	Notifications = DefaultHubConfig.Notifications,
	ThemeIndex = DefaultHubConfig.ThemeIndex
}

local HubThemes = {
	{
		Name = "Morado Neón",
		Bg = Color3.fromRGB(10, 11, 24),
		Panel = Color3.fromRGB(18, 17, 36),
		StrokeA = Color3.fromRGB(165, 65, 255),
		StrokeB = Color3.fromRGB(220, 90, 255),
		Accent = Color3.fromRGB(130, 65, 255)
	},
	{
		Name = "Cian Eléctrico",
		Bg = Color3.fromRGB(8, 15, 28),
		Panel = Color3.fromRGB(14, 24, 44),
		StrokeA = Color3.fromRGB(0, 225, 255),
		StrokeB = Color3.fromRGB(140, 80, 255),
		Accent = Color3.fromRGB(0, 185, 255)
	},
	{
		Name = "Magenta Synth",
		Bg = Color3.fromRGB(16, 9, 26),
		Panel = Color3.fromRGB(28, 14, 42),
		StrokeA = Color3.fromRGB(255, 65, 195),
		StrokeB = Color3.fromRGB(160, 70, 255),
		Accent = Color3.fromRGB(225, 55, 175)
	},
	{
		Name = "Esmeralda Neón",
		Bg = Color3.fromRGB(8, 18, 22),
		Panel = Color3.fromRGB(14, 28, 34),
		StrokeA = Color3.fromRGB(55, 255, 175),
		StrokeB = Color3.fromRGB(140, 85, 255),
		Accent = Color3.fromRGB(35, 205, 145)
	}
}

local HubVersionInfo = {
	Name = "CRISTOPHER YT",
	Version = "V2.0",
	Developer = "Cristopher",
	Status = "Activo y estable",
	Description = "HUB móvil para inspeccionar Brainrots en 3D, filtrar por generación, TP manual a SpawnLocation y vender rápido.",
	UpdatedAt = "17/12/2026",
	Changelog = {
		"• Secciones: Inicio, Créditos, Mis Redes, Novedades, Configuración e Información.",
		"• Visor 3D con efectos y generación en tiempo real.",
		"• Sell corregido con RF/BrainrotShopAction (2) y filtro Mín/Máx.",
		"• Adaptación móvil con animaciones y temas configurables."
	}
}

local SocialProfiles = {
	Instagram = {
		Handle = "@fs.cris11",
		Url = "https://www.instagram.com/fs.cris11/"
	},
	TikTok = {
		Handle = "@cris__x71",
		Url = "https://www.tiktok.com/@cris__x71"
	}
}

-- ── UTILIDADES DE PERSONAJE ─────────────────────────────
local function getRig()
	local char = LocalPlayer.Character
	if not char then return nil, nil, nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	if not hum or hum.Health <= 0 or not root then return nil, nil, nil end
	return char, hum, root
end

local function getPartCFrame(inst, yOff)
	if not inst or not inst.Parent then return nil end
	local off = yOff or 3
	if inst:IsA("BasePart") then
		return inst.CFrame + Vector3.new(0, off, 0)
	elseif inst:IsA("Model") then
		return (inst.PrimaryPart and inst.PrimaryPart.CFrame or inst:GetPivot()) + Vector3.new(0, off, 0)
	end
	local p = inst:FindFirstChildWhichIsA("BasePart", true)
	return p and (p.CFrame + Vector3.new(0, off, 0)) or nil
end

local function tpTo(cf)
	local char, hum, root = getRig()
	if not char or not hum or not root or not cf then return false end
	hum.Sit = false
	root.Anchored = false
	root.AssemblyLinearVelocity = Vector3.zero
	char:PivotTo(cf)
	RunService.Heartbeat:Wait()
	return true
end

local function goSpawnLocation()
	local sp = Workspace:FindFirstChild("SpawnLocation")
	if not sp then return end
	local cf = getPartCFrame(sp, 3.5)
	if cf then tpTo(cf) end
end

local function grabBrainrotManual(mob)
	if not mob or not mob.Parent then return end
	local cf = getPartCFrame(mob, 2.5)
	if not cf then return end
	tpTo(cf)

	for _, d in ipairs(mob:GetDescendants()) do
		if d:IsA("ProximityPrompt") then
			pcall(function()
				if fireproximityprompt then
					fireproximityprompt(d)
				else
					d.RequiresLineOfSight = false
					d.MaxActivationDistance = math.max(d.MaxActivationDistance, 30)
					d:InputHoldBegin()
					task.wait(0.08)
					d:InputHoldEnd()
				end
			end)
		elseif d:IsA("ClickDetector") then
			pcall(function()
				if fireclickdetector then fireclickdetector(d, 0) end
			end)
		end
	end

	local _, _, root = getRig()
	local part = mob:IsA("BasePart") and mob or mob:FindFirstChildWhichIsA("BasePart", true)
	if root and part and part.Parent and firetouchinterest then
		pcall(function()
			firetouchinterest(root, part, 0)
			task.wait(0.05)
			firetouchinterest(root, part, 1)
		end)
	end

	task.wait(0.15)
	goSpawnLocation()
end

-- ── PARSEO DE CANTIDADES (1M, 10M, 2.5B, ETC.) ──────────
local SUFFIX_MULT = {
	K = 1e3, M = 1e6, B = 1e9, T = 1e12,
	QA = 1e15, QI = 1e18, SX = 1e21, SP = 1e24,
	OC = 1e27, NO = 1e30, DC = 1e33
}

local function parseCompactNumber(raw)
	if type(raw) == "number" then return raw end
	if type(raw) ~= "string" then return nil end
	local s = raw:upper():gsub(",", "."):gsub("%$", ""):gsub("/S", ""):gsub("%s+", "")
	local numStr, suf = s:match("^([%-]?%d+%.?%d*)([A-Z]*)$")
	if not numStr then
		numStr, suf = s:match("([%-]?%d+%.?%d*)([KMBT]|QA|QI|SX|SP|OC|NO|DC)")
	end
	local base = tonumber(numStr)
	if not base then return nil end
	local mult = (suf and suf ~= "" and SUFFIX_MULT[suf]) or 1
	return base * mult
end

local function extractGenerationInfo(mob)
	if not mob or not mob.Parent then return nil, "Sin dato" end

	local bestNum, bestText = nil, nil
	local function checkValue(val)
		if val == nil then return end
		local s = tostring(val)
		local low = s:lower()
		local hasMoneyHint = low:find("/s", 1, true) or low:find("sec", 1, true) or low:find("gen", 1, true)
			or low:find("income", 1, true) or low:find("rate", 1, true) or low:find("money", 1, true)
			or low:find("cash", 1, true) or s:find("$", 1, true) or s:match("%d+%s*[KkMmBbTtQqOoDd]")
		if not hasMoneyHint then return end
		local parsed = parseCompactNumber(s)
		if parsed and parsed > 0 and (not bestNum or parsed > bestNum) then
			bestNum = parsed
			bestText = s
		end
	end

	pcall(function()
		for k, v in pairs(mob:GetAttributes()) do
			checkValue(tostring(k) .. " " .. tostring(v))
		end
	end)

	local checked = 0
	for _, d in ipairs(mob:GetDescendants()) do
		checked += 1
		if checked > 70 then break end
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			checkValue(d.Text)
		elseif d:IsA("NumberValue") or d:IsA("IntValue") then
			local n = d.Name:lower()
			if n:find("gen", 1, true) or n:find("rate", 1, true) or n:find("income", 1, true) or n:find("money", 1, true) then
				checkValue(d.Value)
			end
		elseif d:IsA("StringValue") then
			checkValue(d.Value)
		end
	end

	return bestNum, bestText or "Sin dato"
end

-- ── SELL CORREGIDO (RF/BrainrotShopAction -> 2) ──────────
local function sellBrainrots(statusCallback)
	local remote = ShopRemote or (NetFolder and NetFolder:FindFirstChild("RF/BrainrotShopAction"))
		or ReplicatedStorage:FindFirstChild("RF/BrainrotShopAction", true)

	if not remote then
		if statusCallback then statusCallback("⚠️ No se encontró RF/BrainrotShopAction") end
		return
	end

	local argCandidates = { 2, 1 }
	local okAny = false

	for _, arg in ipairs(argCandidates) do
		local ok = pcall(function()
			if remote:IsA("RemoteFunction") then
				remote:InvokeServer(arg)
			elseif remote:IsA("RemoteEvent") then
				remote:FireServer(arg)
			end
		end)
		if ok then
			okAny = true
			break
		end
	end

	if statusCallback then
		statusCallback(okAny and "💰 Sell (2) enviado" or "⚠️ Error al vender")
	end
end

-- ── DECORACIÓN CRISTAL NEÓN (ADAPTABLE A CONFIGURACIÓN) ─
local StyledTargets = {}

local function applyThemeToAll()
	local theme = HubThemes[HubConfig.ThemeIndex] or HubThemes[1]
	for _, entry in ipairs(StyledTargets) do
		local target = entry.Target
		if target and target.Parent then
			target.BackgroundColor3 = entry.IsSurface and theme.Bg or theme.Panel
			if entry.Stroke then
				entry.Stroke.Color = theme.StrokeA
			end
			if entry.Grad then
				entry.Grad.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, theme.StrokeA),
					ColorSequenceKeypoint.new(0.5, theme.StrokeB),
					ColorSequenceKeypoint.new(1, theme.StrokeA)
				})
			end
			if entry.Halo then
				entry.Halo.BackgroundColor3 = theme.Accent
			end
		end
	end
end

local function attachGlassNeon(target, thickness, radius, bgAlpha, speed, isSurface)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = radius or UDim.new(0, 16)
	corner.Parent = target

	target.BackgroundTransparency = bgAlpha or 0.14

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = thickness or 2.4
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = target

	local grad = Instance.new("UIGradient")
	grad.Parent = stroke

	local entry = {
		Target = target,
		Stroke = stroke,
		Grad = grad,
		Halo = nil,
		IsSurface = isSurface == true
	}
	table.insert(StyledTargets, entry)
	applyThemeToAll()

	task.spawn(function()
		local rot = 0
		while stroke and stroke.Parent do
			if HubConfig.Animations then
				rot = (rot + 3) % 360
				grad.Rotation = rot
				task.wait(speed or 0.04)
			else
				grad.Rotation = 0
				task.wait(0.25)
			end
		end
	end)

	return stroke, grad, entry
end

local function attachHalo(frame, radius, entryRef)
	local halo = Instance.new("Frame")
	halo.Name = "GlassHalo"
	halo.Size = UDim2.new(1, 18, 1, 18)
	halo.Position = UDim2.fromOffset(-9, -9)
	halo.BackgroundTransparency = 0.90
	halo.BorderSizePixel = 0
	halo.ZIndex = math.max(0, frame.ZIndex - 1)
	halo.Parent = frame
	Instance.new("UICorner", halo).CornerRadius = radius or UDim.new(0, 24)

	if entryRef then
		entryRef.Halo = halo
	end
	applyThemeToAll()

	task.spawn(function()
		while halo and halo.Parent do
			if HubConfig.Animations then
				TweenService:Create(halo, TweenInfo.new(1.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					BackgroundTransparency = 0.80
				}):Play()
				task.wait(1.35)
				TweenService:Create(halo, TweenInfo.new(1.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
					BackgroundTransparency = 0.92
				}):Play()
				task.wait(1.35)
			else
				halo.BackgroundTransparency = 0.90
				task.wait(0.3)
			end
		end
	end)
end

-- ── VISOR 3D CON EFECTOS + GENERACIÓN ───────────────────
local function openBrainrot3DViewer(mob, genText)
	if not mob or not mob.Parent then return end

	local hui = (gethui and gethui()) or CoreGui
	if ActiveViewerConn then
		ActiveViewerConn:Disconnect()
		ActiveViewerConn = nil
	end
	if ActiveViewerGui and ActiveViewerGui.Parent then
		ActiveViewerGui:Destroy()
	end

	local gui = Instance.new("ScreenGui")
	gui.Name = "CristopherYT_3DViewer"
	gui.ResetOnSpawn = false
	gui.Parent = hui
	ActiveViewerGui = gui

	local panel = Instance.new("Frame")
	panel.Size = UDim2.new(0, 304, 0, 326)
	panel.Position = UDim2.new(0.5, 168, 0.5, -163)
	panel.BorderSizePixel = 0
	panel.Active = true
	panel.Draggable = true
	panel.Parent = gui
	local _, _, pEntry = attachGlassNeon(panel, 2.5, UDim.new(0, 18), 0.16, 0.035, true)
	attachHalo(panel, UDim.new(0, 24), pEntry)

	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, -48, 0, 34)
	header.Position = UDim2.new(0, 12, 0, 4)
	header.BackgroundTransparency = 1
	header.Text = "✨ " .. mob.Name
	header.TextColor3 = Color3.fromRGB(255, 255, 255)
	header.Font = Enum.Font.GothamBlack
	header.TextSize = 13
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.TextTruncate = Enum.TextTruncate.AtEnd
	header.Parent = panel

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(0, 30, 0, 30)
	closeBtn.Position = UDim2.new(1, -36, 0, 5)
	closeBtn.BackgroundColor3 = Color3.fromRGB(210, 35, 75)
	closeBtn.BackgroundTransparency = 0.15
	closeBtn.Text = "✕"
	closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 14
	closeBtn.Parent = panel
	Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 8)

	local genLbl = Instance.new("TextLabel")
	genLbl.Size = UDim2.new(1, -20, 0, 30)
	genLbl.Position = UDim2.new(0, 10, 0, 42)
	genLbl.BackgroundColor3 = Color3.fromRGB(24, 18, 48)
	genLbl.BackgroundTransparency = 0.35
	genLbl.Text = "⚡ Genera: " .. tostring(genText or "Sin dato")
	genLbl.TextColor3 = Color3.fromRGB(145, 255, 215)
	genLbl.Font = Enum.Font.GothamBold
	genLbl.TextSize = 11
	genLbl.TextTruncate = Enum.TextTruncate.AtEnd
	genLbl.Parent = panel
	Instance.new("UICorner", genLbl).CornerRadius = UDim.new(0, 9)

	local vp = Instance.new("ViewportFrame")
	vp.Size = UDim2.new(1, -20, 1, -110)
	vp.Position = UDim2.new(0, 10, 0, 78)
	vp.BackgroundColor3 = Color3.fromRGB(18, 15, 36)
	vp.BackgroundTransparency = 0.25
	vp.BorderSizePixel = 0
	vp.Ambient = Color3.fromRGB(235, 235, 255)
	vp.LightColor = Color3.fromRGB(255, 255, 255)
	vp.LightDirection = Vector3.new(-1, -1, -1)
	vp.Parent = panel
	Instance.new("UICorner", vp).CornerRadius = UDim.new(0, 12)

	local world = Instance.new("WorldModel")
	world.Parent = vp

	local cam = Instance.new("Camera")
	cam.FieldOfView = 55
	vp.CurrentCamera = cam
	cam.Parent = vp

	local cloneObj = nil
	local function rebuildClone()
		if cloneObj and cloneObj.Parent then cloneObj:Destroy() end
		if not mob or not mob.Parent then return end
		mob.Archivable = true
		local ok, c = pcall(function() return mob:Clone() end)
		if ok and c then
			for _, d in ipairs(c:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Anchored = true
					d.CanCollide = false
				elseif d:IsA("ParticleEmitter") then
					d.Enabled = true
					pcall(function() d:Emit(8) end)
				elseif d:IsA("Beam") or d:IsA("Trail") or d:IsA("Highlight") or d:IsA("PointLight") or d:IsA("SpotLight") or d:IsA("SurfaceLight") then
					d.Enabled = true
				elseif d:IsA("Script") or d:IsA("LocalScript") then
					d:Destroy()
				end
			end
			c.Parent = world
			cloneObj = c
		end
	end

	rebuildClone()

	local yaw, pitch, dist = 0.65, 0.25, 11
	local dragging = false
	local lastInput = nil

	vp.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			lastInput = inp.Position
		end
	end)
	vp.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
	UserInputService.InputChanged:Connect(function(inp)
		if dragging and lastInput and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local delta = inp.Position - lastInput
			lastInput = inp.Position
			yaw -= delta.X * 0.012
			pitch = math.clamp(pitch - delta.Y * 0.012, -1.1, 1.1)
		end
	end)

	local hint = Instance.new("TextLabel")
	hint.Size = UDim2.new(1, -20, 0, 22)
	hint.Position = UDim2.new(0, 10, 1, -28)
	hint.BackgroundTransparency = 1
	hint.Text = "Efectos activos • Arrastra para girar"
	hint.TextColor3 = Color3.fromRGB(200, 185, 255)
	hint.Font = Enum.Font.GothamMedium
	hint.TextSize = 11
	hint.Parent = panel

	local lastSync = 0
	ActiveViewerConn = RunService.RenderStepped:Connect(function(dt)
		if not gui.Parent then return end
		if not mob or not mob.Parent then
			hint.Text = "Brainrot retirado del mapa"
			return
		end
		if not dragging and HubConfig.Animations then yaw += dt * 0.55 end
		if os.clock() - lastSync > 0.5 then
			lastSync = os.clock()
			local _, txt = extractGenerationInfo(mob)
			genLbl.Text = "⚡ Genera: " .. txt
			rebuildClone()
		end
		local center = Vector3.zero
		if cloneObj then
			if cloneObj:IsA("BasePart") then
				center = cloneObj.Position
				dist = math.clamp(cloneObj.Size.Magnitude * 1.4, 5, 28)
			elseif cloneObj:IsA("Model") then
				center = cloneObj:GetPivot().Position
				local _, size = cloneObj:GetBoundingBox()
				dist = math.clamp(size.Magnitude * 1.25, 6, 36)
			end
		end
		local offset = Vector3.new(
			math.cos(pitch) * math.sin(yaw) * dist,
			math.sin(pitch) * dist,
			math.cos(pitch) * math.cos(yaw) * dist
		)
		cam.CFrame = CFrame.lookAt(center + offset, center)
	end)

	closeBtn.MouseButton1Click:Connect(function()
		if ActiveViewerConn then
			ActiveViewerConn:Disconnect()
			ActiveViewerConn = nil
		end
		if gui and gui.Parent then gui:Destroy() end
		ActiveViewerGui = nil
	end)
end

-- ── HUB CRISTOPHER YT V2.0 (SECCIONES INTEGRADAS) ──────
local function createCristopherHubV2()
	local hui = (gethui and gethui()) or CoreGui
	local old = hui:FindFirstChild("CristopherYT_V2Gui")
	if old then old:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = "CristopherYT_V2Gui"
	gui.ResetOnSpawn = false
	gui.Parent = hui

	-- Toast de notificación (respetando Mostrar/Ocultar notificaciones)
	local toast = Instance.new("TextLabel")
	toast.Size = UDim2.new(0, 270, 0, 34)
	toast.Position = UDim2.new(0.5, -135, 0, 18)
	toast.BackgroundColor3 = Color3.fromRGB(16, 15, 34)
	toast.BackgroundTransparency = 0.15
	toast.Text = ""
	toast.TextColor3 = Color3.fromRGB(220, 255, 245)
	toast.Font = Enum.Font.GothamBold
	toast.TextSize = 12
	toast.Visible = false
	toast.ZIndex = 20
	toast.Parent = gui
	Instance.new("UICorner", toast).CornerRadius = UDim.new(0, 10)
	local toastStroke = Instance.new("UIStroke")
	toastStroke.Thickness = 1.6
	toastStroke.Color = Color3.fromRGB(175, 75, 255)
	toastStroke.Parent = toast

	local toastToken = 0
	local function notify(msg)
		if not HubConfig.Notifications then return end
		toastToken += 1
		local myToken = toastToken
		toast.Text = tostring(msg)
		toast.Visible = true
		task.delay(2.2, function()
			if toastToken == myToken and toast and toast.Parent then
				toast.Visible = false
			end
		end)
	end

	-- Botón flotante circular original ("CRISTOPHER")
	local circleBtn = Instance.new("TextButton")
	circleBtn.Size = UDim2.new(0, 86, 0, 86)
	circleBtn.Position = UDim2.new(0.84, -43, 0.72, -43)
	circleBtn.Text = "✦\nCRISTOPHER"
	circleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	circleBtn.Font = Enum.Font.GothamBlack
	circleBtn.TextSize = 11
	circleBtn.Active = true
	circleBtn.Draggable = true
	circleBtn.Parent = gui
	local _, _, cEntry = attachGlassNeon(circleBtn, 3.2, UDim.new(1, 0), 0.14, 0.03, true)
	attachHalo(circleBtn, UDim.new(1, 0), cEntry)

	-- Ventana principal (mismo tamaño y estética negro azulado + morado neón)
	local menu = Instance.new("Frame")
	menu.Size = UDim2.new(0, 316, 0, 444)
	menu.Position = UDim2.new(0.5, -158, 0.5, -222)
	menu.BorderSizePixel = 0
	menu.Visible = false
	menu.Active = true
	menu.Draggable = true
	menu.Parent = gui
	local _, _, mEntry = attachGlassNeon(menu, 2.6, UDim.new(0, 22), 0.16, 0.035, true)
	attachHalo(menu, UDim.new(0, 28), mEntry)

	-- Cabecera V2.0
	local topBar = Instance.new("Frame")
	topBar.Size = UDim2.new(1, -18, 0, 44)
	topBar.Position = UDim2.new(0, 9, 0, 9)
	topBar.BackgroundTransparency = 0.25
	topBar.BorderSizePixel = 0
	topBar.Parent = menu
	Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 14)

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, -112, 1, 0)
	title.Position = UDim2.new(0, 10, 0, 0)
	title.BackgroundTransparency = 1
	title.Text = "👑 ✦ CRISTOPHER YT"
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.Font = Enum.Font.GothamBlack
	title.TextSize = 14
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.Parent = topBar

	local verBadge = Instance.new("TextLabel")
	verBadge.Size = UDim2.new(0, 44, 0, 24)
	verBadge.Position = UDim2.new(1, -84, 0.5, -12)
	verBadge.BackgroundColor3 = Color3.fromRGB(115, 55, 225)
	verBadge.Text = "V2.0"
	verBadge.TextColor3 = Color3.fromRGB(255, 255, 255)
	verBadge.Font = Enum.Font.GothamBlack
	verBadge.TextSize = 11
	verBadge.Parent = topBar
	Instance.new("UICorner", verBadge).CornerRadius = UDim.new(0, 8)

	local closeBtn = Instance.new("TextButton")
	closeBtn.Size = UDim2.new(0, 30, 0, 30)
	closeBtn.Position = UDim2.new(1, -35, 0.5, -15)
	closeBtn.BackgroundColor3 = Color3.fromRGB(215, 35, 70)
	closeBtn.Text = "✕"
	closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeBtn.Font = Enum.Font.GothamBold
	closeBtn.TextSize = 14
	closeBtn.Parent = topBar
	Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 9)

	local subTitle = Instance.new("TextLabel")
	subTitle.Size = UDim2.new(1, -18, 0, 20)
	subTitle.Position = UDim2.new(0, 9, 0, 56)
	subTitle.BackgroundTransparency = 1
	subTitle.Text = "Bienvenido al HUB"
	subTitle.TextColor3 = Color3.fromRGB(210, 215, 255)
	subTitle.Font = Enum.Font.GothamMedium
	subTitle.TextSize = 12
	subTitle.Parent = menu

	local footer = Instance.new("TextLabel")
	footer.Size = UDim2.new(1, -18, 0, 22)
	footer.Position = UDim2.new(0, 9, 1, -30)
	footer.BackgroundTransparency = 1
	footer.Text = "Hecho por Cristopher 👑"
	footer.TextColor3 = Color3.fromRGB(220, 205, 255)
	footer.Font = Enum.Font.GothamBold
	footer.TextSize = 11
	footer.Parent = menu

	-- Contenedor de páginas
	local pages = {}
	local function createPage(name)
		local p = Instance.new("Frame")
		p.Name = name
		p.Size = UDim2.new(1, -18, 1, -114)
		p.Position = UDim2.new(0, 9, 0, 80)
		p.BackgroundTransparency = 1
		p.Visible = false
		p.Parent = menu
		pages[name] = p
		return p
	end

	local function showPage(name)
		for k, p in pairs(pages) do
			p.Visible = (k == name)
		end
		if name == "HubMenu" then
			subTitle.Text = "Bienvenido al HUB"
		elseif name == "Inicio" then
			subTitle.Text = "🏠 Inicio"
		elseif name == "Creditos" then
			subTitle.Text = "👑 Créditos"
		elseif name == "Redes" then
			subTitle.Text = "🌐 Mis Redes"
		elseif name == "Novedades" then
			subTitle.Text = "📢 Novedades"
		elseif name == "Config" then
			subTitle.Text = "⚙️ Configuración"
		elseif name == "Info" then
			subTitle.Text = "ℹ️ Información"
		end
	end

	local function makeBackButton(parent, yPos)
		local back = Instance.new("TextButton")
		back.Size = UDim2.new(1, 0, 0, 38)
		back.Position = UDim2.new(0, 0, 0, yPos)
		back.BackgroundColor3 = Color3.fromRGB(34, 24, 68)
		back.Text = "← Regresar al menú"
		back.TextColor3 = Color3.fromRGB(235, 225, 255)
		back.Font = Enum.Font.GothamBold
		back.TextSize = 13
		back.Parent = parent
		Instance.new("UICorner", back).CornerRadius = UDim.new(0, 12)
		local s = Instance.new("UIStroke")
		s.Thickness = 1.4
		s.Color = Color3.fromRGB(165, 85, 255)
		s.Parent = back
		back.MouseButton1Click:Connect(function()
			showPage("HubMenu")
		end)
		return back
	end

	-- ── PÁGINA PRINCIPAL (SECCIONES COMO EN LA CAPTURA) ──
	local menuPage = createPage("HubMenu")
	local menuList = Instance.new("UIListLayout")
	menuList.Padding = UDim.new(0, 9)
	menuList.Parent = menuPage

	local navDefs = {
		{ Key = "Inicio", Icon = "🏠", Label = "Inicio" },
		{ Key = "Creditos", Icon = "⭐", Label = "Créditos" },
		{ Key = "Redes", Icon = "👥", Label = "Mis Redes" },
		{ Key = "Novedades", Icon = "📣", Label = "Novedades" },
		{ Key = "Config", Icon = "⚙", Label = "Configuración" },
		{ Key = "Info", Icon = "ⓘ", Label = "Información" }
	}

	for _, item in ipairs(navDefs) do
		local row = Instance.new("TextButton")
		row.Size = UDim2.new(1, 0, 0, 44)
		row.BackgroundColor3 = Color3.fromRGB(22, 21, 44)
		row.BackgroundTransparency = 0.22
		row.Text = ""
		row.Parent = menuPage
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 14)

		local st = Instance.new("UIStroke")
		st.Thickness = 1.3
		st.Color = Color3.fromRGB(120, 75, 210)
		st.Transparency = 0.35
		st.Parent = row

		local iconLbl = Instance.new("TextLabel")
		iconLbl.Size = UDim2.new(0, 34, 1, 0)
		iconLbl.Position = UDim2.new(0, 10, 0, 0)
		iconLbl.BackgroundTransparency = 1
		iconLbl.Text = item.Icon
		iconLbl.TextColor3 = Color3.fromRGB(185, 95, 255)
		iconLbl.Font = Enum.Font.GothamBlack
		iconLbl.TextSize = 18
		iconLbl.Parent = row

		local txtLbl = Instance.new("TextLabel")
		txtLbl.Size = UDim2.new(1, -90, 1, 0)
		txtLbl.Position = UDim2.new(0, 48, 0, 0)
		txtLbl.BackgroundTransparency = 1
		txtLbl.Text = item.Label
		txtLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		txtLbl.Font = Enum.Font.GothamBold
		txtLbl.TextSize = 14
		txtLbl.TextXAlignment = Enum.TextXAlignment.Left
		txtLbl.Parent = row

		local arrowLbl = Instance.new("TextLabel")
		arrowLbl.Size = UDim2.new(0, 28, 1, 0)
		arrowLbl.Position = UDim2.new(1, -34, 0, 0)
		arrowLbl.BackgroundTransparency = 1
		arrowLbl.Text = "›"
		arrowLbl.TextColor3 = Color3.fromRGB(210, 165, 255)
		arrowLbl.Font = Enum.Font.GothamBlack
		arrowLbl.TextSize = 22
		arrowLbl.Parent = row

		row.MouseButton1Click:Connect(function()
			showPage(item.Key)
		end)
	end

	-- ── 6. 🏠 INICIO (FUNCIÓN ORIGINAL INTACTA) ─────────
	local inicioPage = createPage("Inicio")

	local inicioTop = Instance.new("Frame")
	inicioTop.Size = UDim2.new(1, 0, 0, 34)
	inicioTop.BackgroundTransparency = 1
	inicioTop.Parent = inicioPage

	local backInicio = Instance.new("TextButton")
	backInicio.Size = UDim2.new(0, 66, 1, 0)
	backInicio.BackgroundColor3 = Color3.fromRGB(36, 25, 72)
	backInicio.Text = "← Menú"
	backInicio.TextColor3 = Color3.fromRGB(255, 255, 255)
	backInicio.Font = Enum.Font.GothamBold
	backInicio.TextSize = 12
	backInicio.Parent = inicioTop
	Instance.new("UICorner", backInicio).CornerRadius = UDim.new(0, 9)
	backInicio.MouseButton1Click:Connect(function() showPage("HubMenu") end)

	local sellBtn = Instance.new("TextButton")
	sellBtn.Size = UDim2.new(0, 74, 1, 0)
	sellBtn.Position = UDim2.new(1, -74, 0, 0)
	sellBtn.BackgroundColor3 = Color3.fromRGB(25, 195, 110)
	sellBtn.Text = "💰 Sell"
	sellBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	sellBtn.Font = Enum.Font.GothamBlack
	sellBtn.TextSize = 12
	sellBtn.Parent = inicioTop
	Instance.new("UICorner", sellBtn).CornerRadius = UDim.new(0, 9)

	local minBox = Instance.new("TextBox")
	minBox.Size = UDim2.new(0.5, -4, 0, 32)
	minBox.Position = UDim2.new(0, 0, 0, 40)
	minBox.BackgroundColor3 = Color3.fromRGB(22, 20, 42)
	minBox.BackgroundTransparency = 0.25
	minBox.PlaceholderText = "Mín (ej: 1M)"
	minBox.PlaceholderColor3 = Color3.fromRGB(175, 180, 215)
	minBox.Text = ""
	minBox.TextColor3 = Color3.fromRGB(115, 255, 215)
	minBox.Font = Enum.Font.GothamBold
	minBox.TextSize = 12
	minBox.ClearTextOnFocus = false
	minBox.Parent = inicioPage
	Instance.new("UICorner", minBox).CornerRadius = UDim.new(0, 9)

	local maxBox = Instance.new("TextBox")
	maxBox.Size = UDim2.new(0.5, -4, 0, 32)
	maxBox.Position = UDim2.new(0.5, 4, 0, 40)
	maxBox.BackgroundColor3 = Color3.fromRGB(22, 20, 42)
	maxBox.BackgroundTransparency = 0.25
	maxBox.PlaceholderText = "Máx (ej: 10M)"
	maxBox.PlaceholderColor3 = Color3.fromRGB(175, 180, 215)
	maxBox.Text = ""
	maxBox.TextColor3 = Color3.fromRGB(255, 155, 235)
	maxBox.Font = Enum.Font.GothamBold
	maxBox.TextSize = 12
	maxBox.ClearTextOnFocus = false
	maxBox.Parent = inicioPage
	Instance.new("UICorner", maxBox).CornerRadius = UDim.new(0, 9)

	local searchBox = Instance.new("TextBox")
	searchBox.Size = UDim2.new(1, 0, 0, 32)
	searchBox.Position = UDim2.new(0, 0, 0, 78)
	searchBox.BackgroundColor3 = Color3.fromRGB(22, 20, 42)
	searchBox.BackgroundTransparency = 0.25
	searchBox.PlaceholderText = "🔎 Buscar nombre..."
	searchBox.PlaceholderColor3 = Color3.fromRGB(175, 180, 215)
	searchBox.Text = ""
	searchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
	searchBox.Font = Enum.Font.GothamBold
	searchBox.TextSize = 12
	searchBox.ClearTextOnFocus = false
	searchBox.Parent = inicioPage
	Instance.new("UICorner", searchBox).CornerRadius = UDim.new(0, 9)

	local infoBar = Instance.new("TextLabel")
	infoBar.Size = UDim2.new(1, 0, 0, 18)
	infoBar.Position = UDim2.new(0, 0, 0, 113)
	infoBar.BackgroundTransparency = 1
	infoBar.Text = "Intervalo: Todos"
	infoBar.TextColor3 = Color3.fromRGB(185, 220, 255)
	infoBar.Font = Enum.Font.GothamMedium
	infoBar.TextSize = 11
	infoBar.TextXAlignment = Enum.TextXAlignment.Left
	infoBar.Parent = inicioPage

	local scroll = Instance.new("ScrollingFrame")
	scroll.Size = UDim2.new(1, 0, 1, -135)
	scroll.Position = UDim2.new(0, 0, 0, 134)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollBarThickness = 4
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.Parent = inicioPage

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 7)
	layout.Parent = scroll

	sellBtn.MouseButton1Click:Connect(function()
		task.spawn(function()
			sellBrainrots(function(msg)
				infoBar.Text = msg
				notify(msg)
			end)
		end)
	end)

	local function refreshList()
		for _, ch in ipairs(scroll:GetChildren()) do
			if ch:IsA("Frame") or ch:IsA("TextLabel") then ch:Destroy() end
		end

		local minVal = parseCompactNumber(minBox.Text)
		local maxVal = parseCompactNumber(maxBox.Text)
		local nameQuery = searchBox.Text:lower():gsub("^%s+", ""):gsub("%s+$", "")

		if minVal or maxVal then
			infoBar.Text = string.format("Rango: %s → %s",
				minBox.Text ~= "" and minBox.Text or "0",
				maxBox.Text ~= "" and maxBox.Text or "∞")
		else
			infoBar.Text = "Intervalo: Todos"
		end

		local folder = Workspace:FindFirstChild("Mobs")
		local items = {}
		if folder then
			for _, m in ipairs(folder:GetChildren()) do
				if (m:IsA("Model") or m:IsA("BasePart")) and getPartCFrame(m, 2.5) then
					local genNum, genText = extractGenerationInfo(m)
					local okName = (nameQuery == "") or m.Name:lower():find(nameQuery, 1, true)
					local okRange = true
					if minVal or maxVal then
						if not genNum then
							okRange = false
						else
							if minVal and genNum < minVal then okRange = false end
							if maxVal and genNum > maxVal then okRange = false end
						end
					end
					if okName and okRange then
						table.insert(items, { Mob = m, GenText = genText })
					end
				end
			end
		end

		if #items == 0 then
			local emptyLbl = Instance.new("TextLabel")
			emptyLbl.Size = UDim2.new(1, -6, 0, 44)
			emptyLbl.BackgroundTransparency = 1
			emptyLbl.Text = "🚫 Sin Brainrots en ese rango"
			emptyLbl.TextColor3 = Color3.fromRGB(185, 190, 225)
			emptyLbl.Font = Enum.Font.GothamMedium
			emptyLbl.TextSize = 12
			emptyLbl.Parent = scroll
			return
		end

		for _, entry in ipairs(items) do
			local mob, genText = entry.Mob, entry.GenText

			local card = Instance.new("Frame")
			card.Size = UDim2.new(1, -6, 0, 70)
			card.BackgroundColor3 = Color3.fromRGB(24, 20, 44)
			card.BackgroundTransparency = 0.28
			card.BorderSizePixel = 0
			card.Parent = scroll
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)

			local cardStroke = Instance.new("UIStroke")
			cardStroke.Thickness = 1.3
			cardStroke.Color = Color3.fromRGB(155, 95, 255)
			cardStroke.Transparency = 0.35
			cardStroke.Parent = card

			local tpBtn = Instance.new("TextButton")
			tpBtn.Size = UDim2.new(1, -12, 0, 34)
			tpBtn.Position = UDim2.new(0, 6, 0, 6)
			tpBtn.BackgroundColor3 = Color3.fromRGB(58, 36, 118)
			tpBtn.BackgroundTransparency = 0.20
			tpBtn.Text = string.format("🧠 %s • %s", mob.Name, genText)
			tpBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			tpBtn.Font = Enum.Font.GothamBold
			tpBtn.TextSize = 12
			tpBtn.TextTruncate = Enum.TextTruncate.AtEnd
			tpBtn.Parent = card
			Instance.new("UICorner", tpBtn).CornerRadius = UDim.new(0, 9)

			tpBtn.MouseButton1Click:Connect(function()
				task.spawn(grabBrainrotManual, mob)
			end)

			local viewBtn = Instance.new("TextButton")
			viewBtn.Size = UDim2.new(1, -12, 0, 22)
			viewBtn.Position = UDim2.new(0, 6, 0, 43)
			viewBtn.BackgroundColor3 = Color3.fromRGB(16, 66, 92)
			viewBtn.BackgroundTransparency = 0.22
			viewBtn.Text = "Ver"
			viewBtn.TextColor3 = Color3.fromRGB(120, 252, 255)
			viewBtn.Font = Enum.Font.GothamBold
			viewBtn.TextSize = 12
			viewBtn.Parent = card
			Instance.new("UICorner", viewBtn).CornerRadius = UDim.new(0, 7)

			viewBtn.MouseButton1Click:Connect(function()
				openBrainrot3DViewer(mob, genText)
			end)
		end
	end

	minBox:GetPropertyChangedSignal("Text"):Connect(refreshList)
	maxBox:GetPropertyChangedSignal("Text"):Connect(refreshList)
	searchBox:GetPropertyChangedSignal("Text"):Connect(refreshList)

	-- ── 1. 👑 CRÉDITOS ─────────────────────────────────────
	local credPage = createPage("Creditos")
	local credCard = Instance.new("Frame")
	credCard.Size = UDim2.new(1, 0, 0, 255)
	credCard.BackgroundColor3 = Color3.fromRGB(20, 18, 42)
	credCard.BackgroundTransparency = 0.25
	credCard.Parent = credPage
	Instance.new("UICorner", credCard).CornerRadius = UDim.new(0, 14)

	local credLbl = Instance.new("TextLabel")
	credLbl.Size = UDim2.new(1, -24, 1, -24)
	credLbl.Position = UDim2.new(0, 12, 0, 12)
	credLbl.BackgroundTransparency = 1
	credLbl.TextWrapped = true
	credLbl.Text = "👑 CRÉDITOS\n\n• Creador: CRISTOPHER\n• Programador: CRISTOPHER\n• Diseño: CRISTOPHER\n\nGracias por utilizar mi HUB"
	credLbl.TextColor3 = Color3.fromRGB(240, 235, 255)
	credLbl.Font = Enum.Font.GothamBold
	credLbl.TextSize = 14
	credLbl.Parent = credCard
	makeBackButton(credPage, 276)

	-- ── 2. 🌐 MIS REDES ────────────────────────────────────
	local redesPage = createPage("Redes")

	local function makeSocialButton(label, handle, url, yPos, badgeColor)
		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 64)
		btn.Position = UDim2.new(0, 0, 0, yPos)
		btn.BackgroundColor3 = Color3.fromRGB(24, 20, 48)
		btn.Text = string.format("%s  %s — %s", label, handle, "Copiar / Abrir")
		btn.TextColor3 = Color3.fromRGB(255, 255, 255)
		btn.Font = Enum.Font.GothamBold
		btn.TextSize = 13
		btn.TextWrapped = true
		btn.Parent = redesPage
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 14)

		local st = Instance.new("UIStroke")
		st.Thickness = 1.6
		st.Color = badgeColor
		st.Parent = btn

		btn.MouseButton1Click:Connect(function()
			if setclipboard then
				pcall(setclipboard, url)
			end
			notify("🌐 " .. handle .. " copiado (" .. url .. ")")
		end)
	end

	makeSocialButton("📷 Instagram", SocialProfiles.Instagram.Handle, SocialProfiles.Instagram.Url, 12, Color3.fromRGB(225, 75, 165))
	makeSocialButton("🎵 TikTok", SocialProfiles.TikTok.Handle, SocialProfiles.TikTok.Url, 90, Color3.fromRGB(0, 235, 235))
	makeBackButton(redesPage, 276)

	-- ── 3. 📢 NOVEDADES ────────────────────────────────────
	local novPage = createPage("Novedades")
	local novCard = Instance.new("Frame")
	novCard.Size = UDim2.new(1, 0, 0, 255)
	novCard.BackgroundColor3 = Color3.fromRGB(20, 18, 42)
	novCard.BackgroundTransparency = 0.25
	novCard.Parent = novPage
	Instance.new("UICorner", novCard).CornerRadius = UDim.new(0, 14)

	local novLbl = Instance.new("TextLabel")
	novLbl.Size = UDim2.new(1, -24, 1, -24)
	novLbl.Position = UDim2.new(0, 12, 0, 12)
	novLbl.BackgroundTransparency = 1
	novLbl.TextWrapped = true
	novLbl.TextXAlignment = Enum.TextXAlignment.Left
	novLbl.TextYAlignment = Enum.TextYAlignment.Top
	novLbl.Text = table.concat({
		"📢 NOVEDADES — " .. HubVersionInfo.Version,
		"Fecha: " .. HubVersionInfo.UpdatedAt,
		"",
		table.concat(HubVersionInfo.Changelog, "\n")
	}, "\n")
	novLbl.TextColor3 = Color3.fromRGB(235, 235, 255)
	novLbl.Font = Enum.Font.GothamMedium
	novLbl.TextSize = 12
	novLbl.Parent = novCard
	makeBackButton(novPage, 276)

	-- ── 4. ⚙️ CONFIGURACIÓN ────────────────────────────────
	local cfgPage = createPage("Config")

	local animBtn = Instance.new("TextButton")
	animBtn.Size = UDim2.new(1, 0, 0, 44)
	animBtn.Position = UDim2.new(0, 0, 0, 6)
	animBtn.Font = Enum.Font.GothamBold
	animBtn.TextSize = 13
	animBtn.Parent = cfgPage
	Instance.new("UICorner", animBtn).CornerRadius = UDim.new(0, 12)

	local themeBtn = Instance.new("TextButton")
	themeBtn.Size = UDim2.new(1, 0, 0, 44)
	themeBtn.Position = UDim2.new(0, 0, 0, 58)
	themeBtn.BackgroundColor3 = Color3.fromRGB(36, 26, 72)
	themeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	themeBtn.Font = Enum.Font.GothamBold
	themeBtn.TextSize = 13
	themeBtn.Parent = cfgPage
	Instance.new("UICorner", themeBtn).CornerRadius = UDim.new(0, 12)

	local notifBtn = Instance.new("TextButton")
	notifBtn.Size = UDim2.new(1, 0, 0, 44)
	notifBtn.Position = UDim2.new(0, 0, 0, 110)
	notifBtn.Font = Enum.Font.GothamBold
	notifBtn.TextSize = 13
	notifBtn.Parent = cfgPage
	Instance.new("UICorner", notifBtn).CornerRadius = UDim.new(0, 12)

	local resetBtn = Instance.new("TextButton")
	resetBtn.Size = UDim2.new(1, 0, 0, 44)
	resetBtn.Position = UDim2.new(0, 0, 0, 162)
	resetBtn.BackgroundColor3 = Color3.fromRGB(145, 35, 65)
	resetBtn.Text = "🔄 Restaurar ajustes"
	resetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	resetBtn.Font = Enum.Font.GothamBold
	resetBtn.TextSize = 13
	resetBtn.Parent = cfgPage
	Instance.new("UICorner", resetBtn).CornerRadius = UDim.new(0, 12)

	local function syncConfigButtons()
		animBtn.BackgroundColor3 = HubConfig.Animations and Color3.fromRGB(28, 120, 82) or Color3.fromRGB(70, 35, 55)
		animBtn.Text = "✨ Animaciones: " .. (HubConfig.Animations and "ON" or "OFF")

		local t = HubThemes[HubConfig.ThemeIndex] or HubThemes[1]
		themeBtn.Text = "🎨 Color del menú: " .. t.Name

		notifBtn.BackgroundColor3 = HubConfig.Notifications and Color3.fromRGB(28, 105, 145) or Color3.fromRGB(70, 35, 55)
		notifBtn.Text = "🔔 Notificaciones: " .. (HubConfig.Notifications and "ON" or "OFF")
		applyThemeToAll()
	end

	animBtn.MouseButton1Click:Connect(function()
		HubConfig.Animations = not HubConfig.Animations
		syncConfigButtons()
		notify("Animaciones " .. (HubConfig.Animations and "activadas" or "desactivadas"))
	end)

	themeBtn.MouseButton1Click:Connect(function()
		HubConfig.ThemeIndex = (HubConfig.ThemeIndex % #HubThemes) + 1
		syncConfigButtons()
		notify("Tema: " .. HubThemes[HubConfig.ThemeIndex].Name)
	end)

	notifBtn.MouseButton1Click:Connect(function()
		HubConfig.Notifications = not HubConfig.Notifications
		syncConfigButtons()
	end)

	resetBtn.MouseButton1Click:Connect(function()
		HubConfig.Animations = DefaultHubConfig.Animations
		HubConfig.Notifications = DefaultHubConfig.Notifications
		HubConfig.ThemeIndex = DefaultHubConfig.ThemeIndex
		syncConfigButtons()
		notify("Ajustes restaurados")
	end)

	syncConfigButtons()
	makeBackButton(cfgPage, 276)

	-- ── 5. ℹ️ INFORMACIÓN ──────────────────────────────────
	local infoPage = createPage("Info")
	local infoCard = Instance.new("Frame")
	infoCard.Size = UDim2.new(1, 0, 0, 255)
	infoCard.BackgroundColor3 = Color3.fromRGB(20, 18, 42)
	infoCard.BackgroundTransparency = 0.25
	infoCard.Parent = infoPage
	Instance.new("UICorner", infoCard).CornerRadius = UDim.new(0, 14)

	local infoLbl = Instance.new("TextLabel")
	infoLbl.Size = UDim2.new(1, -24, 1, -24)
	infoLbl.Position = UDim2.new(0, 12, 0, 12)
	infoLbl.BackgroundTransparency = 1
	infoLbl.TextWrapped = true
	infoLbl.TextXAlignment = Enum.TextXAlignment.Left
	infoLbl.TextYAlignment = Enum.TextYAlignment.Top
	infoLbl.Text = table.concat({
		"ℹ️ INFORMACIÓN",
		"",
		"• Nombre: " .. HubVersionInfo.Name,
		"• Versión: " .. HubVersionInfo.Version,
		"• Desarrollador: " .. HubVersionInfo.Developer,
		"• Estado: " .. HubVersionInfo.Status,
		"",
		"• Descripción: " .. HubVersionInfo.Description
	}, "\n")
	infoLbl.TextColor3 = Color3.fromRGB(235, 240, 255)
	infoLbl.Font = Enum.Font.GothamMedium
	infoLbl.TextSize = 13
	infoLbl.Parent = infoCard
	makeBackButton(infoPage, 276)

	-- Abrir / Cerrar
	circleBtn.MouseButton1Click:Connect(function()
		menu.Visible = not menu.Visible
		if menu.Visible then
			showPage("HubMenu")
		end
	end)
	closeBtn.MouseButton1Click:Connect(function()
		menu.Visible = false
	end)

	-- Loop de actualización de Inicio
	task.spawn(function()
		while gui and gui.Parent do
			if menu.Visible and inicioPage.Visible then
				pcall(refreshList)
			end
			task.wait(0.85)
		end
	end)
end

createCristopherHubV2()
