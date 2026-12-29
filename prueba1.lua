local ok, err = xpcall(function()

local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace        = game:GetService("Workspace")
local Lighting         = game:GetService("Lighting")
local GuiService       = game:GetService("GuiService")
local TweenService     = game:GetService("TweenService")
local HttpService      = game:GetService("HttpService")
local CollectionService = game:GetService("CollectionService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local VirtualUser      = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer
local IS_MOBILE   = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local HAS_FILE    = (typeof(writefile) == "function") and (typeof(readfile) == "function")
local SAVE_NAME   = "FEKAS0_config.json"

local CALLER_CHECK = typeof(checkcaller) == "function"
local ATAN2 = math.atan2 or math.atan

local INSET = Vector2.new(0, 36)
do
	local o, i = pcall(function() return GuiService:GetGuiInset() end)
	if o and i then INSET = i end
end

local ENV = (typeof(getgenv) == "function" and getgenv()) or _G
if ENV.FEKAS0Unload then pcall(ENV.FEKAS0Unload) end

local CONNS = {}
local F, U, S, T, C, L = {}, {}, {}, {}, {}, {}

local UGS_CACHE = nil
local function getUGS()
	if UGS_CACHE then return UGS_CACHE end
	local o1, s1 = pcall(function() return UserSettings():GetService("UserGameSettings") end)
	if o1 and s1 then UGS_CACHE = s1; return UGS_CACHE end
	local o2, s2 = pcall(function() return game:GetService("UserGameSettings") end)
	if o2 and s2 then UGS_CACHE = s2; return UGS_CACHE end
	return nil
end

function F.bind(sig, fn)
	local c = sig:Connect(fn)
	CONNS[#CONNS + 1] = c
	return c
end

function F.tween(obj, props, time, style, dir)
	local ti = TweenInfo.new(time or 0.15, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out)
	local t = TweenService:Create(obj, ti, props)
	t:Play()
	return t
end

function F.spring(obj, props, time, style, dir)
	local ti = TweenInfo.new(time or 0.45, style or Enum.EasingStyle.Back, dir or Enum.EasingDirection.Out)
	local t = TweenService:Create(obj, ti, props)
	t:Play()
	return t
end

function F.easeOutBack(t, s)
	s = s or 1.9
	local t1 = t - 1
	return 1 + (s + 1) * t1 * t1 * t1 + s * t1 * t1
end

function F.easeInBack(t, s)
	s = s or 1.6
	return t * t * ((s + 1) * t - s)
end

function F.rounded(obj, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = obj
	return c
end

function F.rim(obj, col, trans)
	local s = Instance.new("UIStroke")
	s.Color = col or Color3.fromRGB(255, 255, 255)
	s.Thickness = 1
	s.Transparency = trans or 0.88
	pcall(function() s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border end)
	s.Parent = obj
	return s
end

function F.glassify(frame, radius, col, trans)
	frame.BackgroundColor3 = col or Color3.fromRGB(12, 12, 18)
	frame.BackgroundTransparency = trans or 0.12
	frame.BorderSizePixel = 0
	F.rounded(frame, radius)
	F.rim(frame, Color3.fromRGB(255, 255, 255), 0.85)

	local sheen = Instance.new("Frame")
	sheen.Name = "Sheen"
	sheen.Size = UDim2.new(1, -2, 0, math.max(16, radius))
	sheen.Position = UDim2.new(0, 1, 0, 1)
	sheen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	sheen.BackgroundTransparency = 1
	sheen.BorderSizePixel = 0
	sheen.ZIndex = frame.ZIndex
	sheen.Parent = frame
	F.rounded(sheen, math.max(4, radius - 2))
	local g = Instance.new("UIGradient")
	g.Rotation = 90
	g.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.84),
		NumberSequenceKeypoint.new(1, 1),
	})
	g.Parent = sheen
	return frame
end

function F.pressFx(btn)
	local sc = Instance.new("UIScale")
	sc.Scale = 1
	sc.Parent = btn
	local function down()
		F.tween(sc, { Scale = 0.93 }, 0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
		if btn.BackgroundTransparency < 1 then
			btn:SetAttribute("_bgBase", btn.BackgroundTransparency)
			F.tween(btn, { BackgroundTransparency = math.max(0, btn.BackgroundTransparency - 0.08) }, 0.09)
		end
	end
	local function up()
		F.spring(sc, { Scale = 1 }, 0.5)
		local base = btn:GetAttribute("_bgBase")
		if base then F.tween(btn, { BackgroundTransparency = base }, 0.16) end
	end
	btn.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1
		or i.UserInputType == Enum.UserInputType.Touch then down() end
	end)
	btn.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1
		or i.UserInputType == Enum.UserInputType.Touch then up() end
	end)
	btn.MouseLeave:Connect(up)
end

C.accents = {
	{ Color3.fromRGB(10, 132, 255), Color3.fromRGB(140, 195, 255), Color3.fromRGB(12, 54, 112) },
	{ Color3.fromRGB(176, 46, 255), Color3.fromRGB(222, 170, 255), Color3.fromRGB(66, 14, 110) },
	{ Color3.fromRGB(255, 32, 78),  Color3.fromRGB(255, 158, 178), Color3.fromRGB(110, 12, 34) },
	{ Color3.fromRGB(0, 245, 106),  Color3.fromRGB(148, 255, 190), Color3.fromRGB(8, 96, 44) },
	{ Color3.fromRGB(255, 150, 0),  Color3.fromRGB(255, 205, 130), Color3.fromRGB(110, 62, 0) },
	{ Color3.fromRGB(0, 220, 255),  Color3.fromRGB(150, 240, 255), Color3.fromRGB(0, 92, 110) },
}
C.accentIndex = 1
C.ACCENT   = C.accents[1][1]
C.ACCENT_L = C.accents[1][2]
C.ACCENT_D = C.accents[1][3]

C.BG       = Color3.fromRGB(9, 9, 11)
C.SIDEBAR  = Color3.fromRGB(11, 11, 13)
C.SEL      = Color3.fromRGB(30, 30, 36)
C.TEXT     = Color3.fromRGB(242, 242, 246)
C.SUB      = Color3.fromRGB(150, 150, 162)
C.LINE     = Color3.fromRGB(30, 30, 35)
C.KNOB_OFF = Color3.fromRGB(128, 128, 136)
C.TOG_OFF  = Color3.fromRGB(44, 44, 50)
C.RED_DOT  = Color3.fromRGB(255, 95, 87)
C.YEL_DOT  = Color3.fromRGB(254, 188, 46)
C.GRN_DOT  = Color3.fromRGB(40, 200, 64)
C.BG_L     = Color3.fromRGB(250, 250, 252)
C.SIDEBAR_L= Color3.fromRGB(243, 243, 247)
C.SEL_L    = Color3.fromRGB(230, 230, 236)
C.TEXT_L   = Color3.fromRGB(24, 24, 28)
C.SUB_L    = Color3.fromRGB(112, 112, 124)
C.LINE_L   = Color3.fromRGB(226, 226, 232)
C.BOT_COL  = Color3.fromRGB(200, 120, 255)
C.RED      = Color3.fromRGB(255, 32, 52)
C.WHITE    = Color3.fromRGB(255, 255, 255)
C.VIS      = Color3.fromRGB(0, 255, 90)
C.NOVIS    = Color3.fromRGB(255, 20, 48)
C.CROSS    = Color3.fromRGB(10, 132, 255)
C.ROLE_MURDER = Color3.fromRGB(255, 25, 45)
C.ROLE_SHERIF = Color3.fromRGB(0, 255, 100)
C.palette  = {
	Color3.fromRGB(10, 132, 255),
	Color3.fromRGB(176, 46, 255),
	Color3.fromRGB(255, 32, 78),
	Color3.fromRGB(0, 245, 106),
	Color3.fromRGB(255, 0, 40),
	Color3.fromRGB(0, 255, 60),
	Color3.fromRGB(222, 120, 255),
	Color3.fromRGB(120, 255, 150),
	Color3.fromRGB(255, 255, 255),
}
C.palIndex = 1

local CONFIG = {
	FOV = IS_MOBILE and 250 or 160,
	FOVMin = 0, FOVMax = 360,
	AimSpeed = IS_MOBILE and 90 or 140,
	AimSpeedMax = 300,
	AimPart = "Head",
	Mode = "Vectored",
	AimMode = "Automatic",
	AimEngine = "Camera",
	AimLookFov = 90,
	Prediction = 0.03,
	PingComp = 0.3,
	MaxDistance = 500,
	SoloFOV = true,
	Sticky = true,
	StickyTime = 0.6,
	StickyBias = 1.35,
	AimSmooth = 26,
	AutoFire = false,
	AutoFireDelay = 0.12,
	AutoFireHold = 0.05,
	AutoFireVisible = true,
	AutoFireAlign = 4,
	AutoFireMethod = "Auto",
	CountSize = 24,
	TeamCheck = false,
	TeamAttr = true,
	EspTeamCheck = false,
	EspVisColor = true,
	WallCheck = true,
	AimIgnoreWalls = false,
	AimAtMouse = false,
	Magnet = false,
	MagnetMode = "OnShoot",
	MagnetTipo = "Camera",
	MagnetBots = true,
	MagnetRotate = false,
	MagnetFovMul = 1.0,
	MagnetSoloArma = true,
	Silent = false,
	SilentMode = "All",
	SilentSoloDisparo = false,
	SilentArea = true,
	ShowFov = false,
	Hooks = false,
	HookMode = "Direct",
	Stealth = true,
	HiddenGui = true,
	GuiAttrs = false,
	EspColor = Color3.fromRGB(10, 132, 255),
	EspDistance = 500,
	LineMode = "Top",
	LineThickness = 1,
	HitboxExpand = 1.0,
	HitboxMode = "Root",
	HitboxBots = false,
	HitboxSoloEnemigos = false,
	HitboxSelf = false,
	WalkSpeed = 40,
	FlySpeed = 60,
	SpinSpeed = 180,
	FastFireRate = 0.05,
	ReloadRate = 0.05,
	MaxAmmo = 200,
	ForceStates = false,
	OptFogEnd = 600,
	OptLevel = "Medium",
	OptHideSmall = true,
	NightStars = 3000,
	NightDarken = false,
	Debug = false,
	StreamMode = false,
	StreamShowBtn = false,
	StreamOnlyCheats = false,
	StreamKey = Enum.KeyCode.RightControl,

	CrosshairSpin = true,
	CrosshairSpinSpeed = 90,
	CrosshairSize = 26,
	CrosshairThickness = 2,
	CrosshairGap = 6,
	CrosshairColor = Color3.fromRGB(10, 132, 255),
	CrosshairLockColor = true,
	CrosshairGlow = true,
	CrosshairShiftLock = false,

	IgnoreWallsShots = false,
	IgnoreWallsOnlyShoot = false,
	IgnoreWallsMax = 12,

	Bypass = true,
	BypassLevel = "Soft",
	BypassOrder = true,
	BypassUnhook = true,
	BypassAudit = true,
	HookVerify = true,
	AntiAfk = true,
	SpeedJitter = true,
	SpeedMode = "Safe",
	SpeedAccel = 120,
	FlySafe = true,
	FlyMode = "Safe",
	NoclipRadius = 22,
	TpSafe = true,
	ImmortalMode = "Safe",

	GhostSpeed = 18,
	GhostPull = 90,
	GhostRange = 70,
	GhostReturn = true,
	GhostMarker = true,
	GhostMarkerSkel = true,
	GhostFar = true,
	GhostFarRange = 400,
	GhostFarWalls = true,

	HighFpsCap = 240,
	HighFpsRadius = 120,

	SafeMode = "balanced",
	SafeGuard = true,
	WriteBudget = 90,
}

-- ================= ADAPTADOR DE JUEGO v1.4.0 =================
local screenGui
local State

S.injecting = false

S.adapt = {
	rig = "unknown",
	teams = false,
	teamSrc = nil,
	weapons = "none",
	remotes = 0,
	acSignals = {},
	acLevel = "none",
	risk = 0,
	movement = "humanoid",
	report = {},
	done = false,
}

S.AC_WORDS = {
	"anticheat", "antiexploit", "antihack", "antidup", "check", "verify",
	"sanction", "detect", "honeypot", "sentinel", "shield", "guard",
	"secur", "exploit", "cheat", "flag",
}

S.HINTS = {
	[142823291] = "MM2", [286090429] = "Arsenal", [292439477] = "Phantom Forces",
	[6872265039] = "BedWars", [2788229376] = "Da Hood", [2753915549] = "Blox Fruits",
	[6516141723] = "Doors", [3453541507] = "Combat Warriors",
}

S.MODES = {
	safe = {
		name = "Bajo",
		desc = "Solo lectura. Nada que el servidor pueda revertir",
	},
	balanced = {
		name = "Auto",
		desc = "El plan decide segun lo que detecte",
	},
	aggressive = {
		name = "Alto",
		desc = "Permite escrituras si el juego aguanta",
	},
}
S.MODE_ORDER = { "safe", "balanced", "aggressive" }
S.modeKey = "balanced"

S.INJECT_STEPS = {
	"Analizando rig…", "Leyendo servicios…", "Calibrando viewport…",
	"Detectando equipos…", "Escaneando armas…", "Midiendo remotos…",
	"Buscando anticheat…", "Calculando plan…", "Aplicando plan…",
	"Optimizando GUI…", "Montando hooks…", "Verificando bypass…",
	"Refrescando interfaz…", "Listo",
}

function F.acWord(name)
	local n = F.norm(name)
	for _, w in ipairs(S.AC_WORDS) do
		if n:find(w, 1, true) then return w end
	end
	return nil
end

function F.scanAnticheat()
	local found, count = {}, 0
	local function scan(container, depth)
		if not container or count >= 12 then return end
		local ok, kids = pcall(function() return container:GetChildren() end)
		if not ok or not kids then return end
		for _, c in ipairs(kids) do
			if count >= 12 then return end
			if F.acWord(c.Name) then
				local tag = c.Name
				if #tag > 20 then tag = tag:sub(1, 20) end
				if not found[tag] then found[tag] = true; count += 1 end
			end
			if depth > 0 and (c:IsA("Folder") or c:IsA("Model")) then scan(c, depth - 1) end
		end
	end
	scan(game:GetService("ReplicatedStorage"), 2)
	scan(game:GetService("ReplicatedFirst"), 1)
	scan(Workspace, 1)
	local list = {}
	for k in pairs(found) do list[#list + 1] = k end
	table.sort(list)
	return list
end

function F.countRemotes()
	local n = 0
	local ok, descs = pcall(function() return game:GetService("ReplicatedStorage"):GetDescendants() end)
	if not ok or not descs then return 0 end
	for _, d in ipairs(descs) do
		if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d:IsA("UnreliableRemoteEvent") then
			n += 1
			if n >= 400 then break end
		end
	end
	return n
end

function F.detectRig()
	local char = LocalPlayer.Character
	if not char then return "unknown" end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then
		local ok, rt = pcall(function() return hum.RigType end)
		if ok and rt then
			if rt == Enum.HumanoidRigType.R6 then return "R6" end
			if rt == Enum.HumanoidRigType.R15 then return "R15" end
		end
	end
	if char:FindFirstChild("UpperTorso") then return "R15" end
	if char:FindFirstChild("Torso") then return "R6" end
	local named = 0
	for _, n in ipairs({ "Head", "Torso", "HumanoidRootPart" }) do
		if char:FindFirstChild(n) then named += 1 end
	end
	if named >= 2 then return "R6" end
	return "custom"
end

function F.detectTeams()
	local counts, seen, n = {}, {}, 0
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then
			n += 1
			local m = F.teamSrcMap(p)
			for src, v in pairs(m) do
				local key = src .. "\1" .. v
				if not seen[key] then
					seen[key] = true
					counts[src] = (counts[src] or 0) + 1
				end
			end
		end
	end
	if n < 2 then return false end
	for _, src in ipairs(S.TEAM_SRC_ORDER) do
		if (counts[src] or 0) >= 2 then
			S.adapt.teamSrc = src
			return true
		end
	end
	return false
end

function F.detectWeapons()
	local gun, bow, melee = 0, 0, 0
	local function scan(container)
		if not container then return end
		for _, t in ipairs(container:GetChildren()) do
			if t:IsA("Tool") then
				local k = F.weaponKind(t)
				if k == "gun" then gun += 1
				elseif k == "bow" then bow += 1
				else melee += 1 end
			end
		end
	end
	scan(LocalPlayer.Character)
	scan(LocalPlayer:FindFirstChildOfClass("Backpack"))
	if gun > 0 then return "gun" end
	if bow > 0 then return "bow" end
	if melee > 0 then return "melee" end
	return "none"
end

function F.detectGame()
	local a = S.adapt
	a.acSignals = F.scanAnticheat()
	a.remotes = F.countRemotes()
	a.rig = F.detectRig()
	a.teams = F.detectTeams()
	a.weapons = F.detectWeapons()
	local char = LocalPlayer.Character
	a.movement = (char and char:FindFirstChildOfClass("Humanoid")) and "humanoid" or "custom"

	local risk = 0
	risk += math.min(#a.acSignals * 16, 48)
	if a.rig == "custom" then risk += 14 end
	if a.remotes > 60 then risk += 12 elseif a.remotes > 25 then risk += 6 end
	if a.movement == "custom" then risk += 12 end
	if a.teams then risk += 4 end
	if typeof(hookmetamethod) ~= "function" then risk += 10 end
	if typeof(getrawmetatable) ~= "function" then risk += 8 end
	a.risk = math.clamp(risk, 0, 100)
	a.acLevel = (#a.acSignals >= 3 and "high") or (#a.acSignals >= 1 and "low") or "none"

	local rep = {}
	rep[#rep + 1] = "rig: " .. a.rig .. "  movimiento: " .. a.movement
	rep[#rep + 1] = "equipos: " .. (a.teams and ("si (" .. tostring(a.teamSrc) .. ")") or "no")
	rep[#rep + 1] = "armas: " .. a.weapons
	rep[#rep + 1] = "remotos: " .. tostring(a.remotes)
	rep[#rep + 1] = "anticheat: " .. (#a.acSignals > 0 and table.concat(a.acSignals, ", ") or "sin señales")
	a.report = rep
	a.done = true
	return a
end

-- ================= PLAN ADAPTATIVO =================
-- Nada de presets. Se calcula que se puede tocar segun el juego.
S.plan = nil

function F.buildPlan()
	local a = S.adapt
	local ceiling = S.modeKey

	local p = {
		engine = "Camera",
		hookMode = CONFIG.HookMode,
		hooks = false,
		hitbox = false,
		hitboxExpand = 1.0,
		speed = false,
		speedMode = "Safe",
		walkSpeed = 32,
		fly = false,
		immortal = false,
		espFps = 60,
		writeBudget = 110,
		esp = true,
		aimbot = true,
		autoFire = false,
		notes = {},
	}
	local function note(t) p.notes[#p.notes + 1] = t end

	if ceiling == "safe" then
		p.hooks, p.hitbox, p.speed, p.fly, p.immortal = false, false, false, false, false
		p.espFps = 20
		p.writeBudget = 45
		note("techo bajo")
	elseif ceiling == "aggressive" then
		p.espFps = 60
		p.writeBudget = 260
		note("techo alto")
	else
		p.espFps = 30
		p.writeBudget = 100
	end

	-- el juego manda sobre el techo
	if a.acLevel == "high" then
		p.hooks, p.hitbox, p.speed, p.fly, p.immortal = false, false, false, false, false
		p.espFps = math.min(p.espFps, 20)
		p.writeBudget = math.min(p.writeBudget, 40)
		note("anticheat fuerte: solo lectura")
	elseif a.acLevel == "low" then
		p.hooks, p.hitbox = false, false
		p.espFps = math.min(p.espFps, 30)
		p.writeBudget = math.min(p.writeBudget, 70)
		note("señales de anticheat: sin hooks ni hitbox")
	end

	if a.rig == "custom" then
		p.hitbox = false
		p.hitboxExpand = 1.0
		note("rig custom: sin hitbox")
	end
	if a.movement ~= "humanoid" then
		p.speed, p.fly = false, false
		note("movimiento custom: sin speed/fly")
	end
	if typeof(hookmetamethod) ~= "function" and typeof(getrawmetatable) ~= "function" then
		p.hooks = false
		note("ejecutor sin hooks: motor Camera")
	end
	if a.weapons == "none" then
		p.autoFire = false
	end

	if ceiling == "aggressive" and a.acLevel == "none" and a.rig ~= "custom" then
		p.hitbox = true
		p.hitboxExpand = 1.25
		if a.movement == "humanoid" then
			p.speed = true
			p.walkSpeed = 48
		end
		if typeof(hookmetamethod) == "function" or typeof(getrawmetatable) == "function" then
			p.hooks = true
			note("juego limpio: hooks permitidos")
		end
	end
	if p.speed and p.walkSpeed > 0 then
		p.speedMode = (a.acLevel == "none") and "Normal" or "Safe"
	end
	p.risk = a.risk
	return p
end

function F.planReport()
	local p = S.plan
	if not p then return { "sin plan" } end
	local r = {}
	r[#r + 1] = "motor: " .. (p.engine == "Camera" and "camara (local)" or p.engine)
	r[#r + 1] = "hooks: " .. (p.hooks and "si (" .. p.hookMode .. ")" or "no")
	r[#r + 1] = "hitbox: " .. (p.hitbox and ("si " .. string.format("%.2fx", p.hitboxExpand)) or "no")
	r[#r + 1] = "speed: " .. (p.speed and (p.walkSpeed .. " (" .. p.speedMode .. ")") or "no")
	r[#r + 1] = "escrituras: " .. tostring(p.writeBudget) .. "  esp: " .. p.espFps .. "fps"
	if #p.notes > 0 then r[#r + 1] = "notas: " .. table.concat(p.notes, " · ") end
	return r
end

function F.applyPlan()
	local p = S.plan or F.buildPlan()
	S.plan = p
	CONFIG.SafeMode = S.modeKey
	CONFIG.SpeedMode = p.speedMode
	CONFIG.WalkSpeed = p.walkSpeed
	CONFIG.HitboxExpand = p.hitboxExpand
	CONFIG.HitboxBots = p.hitbox
	CONFIG.WriteBudget = p.writeBudget
	CONFIG.AimEngine = (p.engine == "Camera") and "Camera" or "Auto"
	CONFIG.AutoFire = p.autoFire
	CONFIG.TeamCheck = S.adapt.teams
	CONFIG.EspTeamCheck = S.adapt.teams
	CONFIG.SpeedJitter = p.speed and p.speedMode ~= "Safe"
	if S.adapt.rig == "R6" or S.adapt.rig == "custom" then CONFIG.HitboxMode = "Root" end

	State.Aimbot = p.aimbot
	State.AimbotBots = false
	State.EspMaster = p.esp
	State.EspBox = true
	State.EspName = true
	State.Notifs = true
	State.Speed = p.speed
	State.Hitbox = p.hitbox
	State.Fly = p.fly
	State.Immortal = p.immortal
	State.HighFps = false
	State.FpsUnlock = false
	State.Optimizer = false
	State.NightSky = false
	State.Crosshair = false
	State.Ghost = false
	State.NoClip = false
	State.Spin = false

	pcall(F.setCamMode, "cframe", false)
	pcall(F.refreshUI)
	if State.Speed then pcall(F.applySpeed, true) end
end

function F.applyProfile()
	S.plan = F.buildPlan()
	F.applyPlan()
end

function F.hardExit()
	S.closing = true
	if ENV.FEKAS0Unload then pcall(ENV.FEKAS0Unload)
	else pcall(function() if screenGui then screenGui:Destroy() end end) end
end

function F.runInject()
	if S.injecting then return end
	S.injecting = true
	if not S.adapt.done then pcall(F.detectGame) end
	S.plan = F.buildPlan()
	local plan = S.plan
	if U.loadInject then
		U.loadInject.Text = "INJECTANDO…"
		U.loadInject.BackgroundTransparency = 0.45
	end
	if U.loadExit then U.loadExit.Active = false end
	local total = #S.INJECT_STEPS
	for i = 1, total do
		if not U.loader or not U.loader.Parent then return end
		if U.loadStep then U.loadStep.Text = S.INJECT_STEPS[i] end
		if U.loadBarFill then
			F.tween(U.loadBarFill, { Size = UDim2.new(i / total, 0, 1, 0) }, 0.16)
		end
		if U.loadPct then U.loadPct.Text = tostring(math.floor((i / total) * 100)) .. "%" end
		if i == 5 then pcall(F.applyPlan) end
		if i == 8 then pcall(F.calibrateGui) end
		if i == 10 then pcall(F.applyLayout) end
		if i == 12 then pcall(F.recomputeDisc) end
		task.wait(0.06 + (i % 4) * 0.035)
	end
	task.wait(0.12)
	F.tween(U.loader, { BackgroundTransparency = 1 }, 0.28)
	if U.loadCard then F.tween(U.loadCard, { BackgroundTransparency = 1 }, 0.28) end
	task.wait(0.3)
	if U.loader then U.loader:Destroy() end
	U.loader, U.loadCard, U.loadInject, U.loadExit = nil, nil, nil, nil
	U.loadStep, U.loadBarFill, U.loadPct = nil, nil, nil
	State.MenuOpen = true
	U.main.Visible = true
	S.anim.s = 1
	pcall(F.applyMenuTransform)
	F.notify("Plan " .. (S.MODES[S.modeKey] and S.MODES[S.modeKey].name or "?") .. " · riesgo " .. tostring(S.adapt.risk))
end

function F.buildLoader()
	if U.loader then return end
	if not screenGui or not screenGui.Parent then pcall(F.attachGui, screenGui) end

	pcall(F.detectGame)
	local auto = "balanced"
	if S.adapt.risk >= 45 then auto = "safe" elseif S.adapt.risk < 18 then auto = "aggressive" end
	S.modeKey = auto
	S.plan = F.buildPlan()

	local ov = Instance.new("Frame")
	ov.Name = "Loader"
	ov.Size = UDim2.fromScale(1, 1)
	ov.BackgroundColor3 = Color3.fromRGB(4, 4, 6)
	ov.BackgroundTransparency = 0.06
	ov.BorderSizePixel = 0
	ov.Visible = true
	ov.ZIndex = 400
	ov.Parent = screenGui
	U.loader = ov

	local cardW = IS_MOBILE and 300 or 440
	local cardH = IS_MOBILE and 524 or 544
	local card = Instance.new("Frame")
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.Size = UDim2.fromOffset(cardW, cardH)
	card.ZIndex = 402
	card.Parent = ov
	F.glassify(card, 16, Color3.fromRGB(10, 10, 14), 0.02)
	U.loadCard = card
	local fit = Instance.new("UIScale")
	fit.Scale = 1
	fit.Parent = card

	local t = Instance.new("TextLabel")
	t.Position = UDim2.fromOffset(20, 16)
	t.Size = UDim2.new(1, -40, 0, 30)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBold
	t.TextSize = IS_MOBILE and 24 or 26
	t.TextColor3 = C.WHITE
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.Text = "FEKAS0"
	t.ZIndex = 404
	t.Parent = card

	local v = Instance.new("TextLabel")
	v.Position = UDim2.fromOffset(20, 46)
	v.Size = UDim2.new(1, -110, 0, 14)
	v.BackgroundTransparency = 1
	v.Font = Enum.Font.GothamMedium
	v.TextSize = 11
	v.TextColor3 = C.ACCENT_L
	v.TextXAlignment = Enum.TextXAlignment.Left
	v.Text = "v1.4.0  ·  plan adaptativo, sin preset"
	v.ZIndex = 404
	v.Parent = card

	local reBtn = Instance.new("TextButton")
	reBtn.AnchorPoint = Vector2.new(1, 0)
	reBtn.Position = UDim2.new(1, -16, 0, 42)
	reBtn.Size = UDim2.fromOffset(78, 20)
	reBtn.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
	reBtn.BorderSizePixel = 0
	reBtn.Font = Enum.Font.GothamBold
	reBtn.TextSize = 9
	reBtn.TextColor3 = C.ACCENT_L
	reBtn.Text = "RE-ANALIZAR"
	reBtn.AutoButtonColor = false
	reBtn.ZIndex = 405
	reBtn.Parent = card
	F.rounded(reBtn, 6)
	F.pressFx(reBtn)

	local div = Instance.new("Frame")
	div.Position = UDim2.fromOffset(20, 70)
	div.Size = UDim2.new(1, -40, 0, 1)
	div.BackgroundColor3 = C.LINE
	div.BorderSizePixel = 0
	div.ZIndex = 404
	div.Parent = card

	local hint = S.HINTS[game.PlaceId]

	local rep = Instance.new("Frame")
	rep.Position = UDim2.fromOffset(14, 80)
	rep.Size = UDim2.new(1, -28, 0, 150)
	rep.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
	rep.BackgroundTransparency = 0.04
	rep.BorderSizePixel = 0
	rep.ZIndex = 404
	rep.Parent = card
	F.rounded(rep, 10)

	local rTitle = Instance.new("TextLabel")
	rTitle.Position = UDim2.fromOffset(10, 6)
	rTitle.Size = UDim2.new(1, -20, 0, 12)
	rTitle.BackgroundTransparency = 1
	rTitle.Font = Enum.Font.GothamBold
	rTitle.TextSize = 9
	rTitle.TextColor3 = C.ACCENT_L
	rTitle.TextXAlignment = Enum.TextXAlignment.Left
	rTitle.Text = "ANALISIS" .. (hint and (" · " .. hint) or "")
	rTitle.ZIndex = 405
	rTitle.Parent = rep

	local rText = Instance.new("TextLabel")
	rText.Position = UDim2.fromOffset(10, 20)
	rText.Size = UDim2.new(1, -20, 0, 66)
	rText.BackgroundTransparency = 1
	rText.Font = Enum.Font.Code
	rText.TextSize = 10
	rText.TextColor3 = C.SUB
	rText.TextXAlignment = Enum.TextXAlignment.Left
	rText.TextYAlignment = Enum.TextYAlignment.Top
	rText.TextWrapped = true
	rText.ZIndex = 405
	rText.Parent = rep

	local pTitle = Instance.new("TextLabel")
	pTitle.Position = UDim2.fromOffset(10, 88)
	pTitle.Size = UDim2.new(1, -20, 0, 12)
	pTitle.BackgroundTransparency = 1
	pTitle.Font = Enum.Font.GothamBold
	pTitle.TextSize = 9
	pTitle.TextColor3 = C.GRN_DOT
	pTitle.TextXAlignment = Enum.TextXAlignment.Left
	pTitle.Text = "PLAN"
	pTitle.ZIndex = 405
	pTitle.Parent = rep

	local pText = Instance.new("TextLabel")
	pText.Position = UDim2.fromOffset(10, 102)
	pText.Size = UDim2.new(1, -20, 0, 40)
	pText.BackgroundTransparency = 1
	pText.Font = Enum.Font.Code
	pText.TextSize = 10
	pText.TextColor3 = C.ACCENT_L
	pText.TextXAlignment = Enum.TextXAlignment.Left
	pText.TextYAlignment = Enum.TextYAlignment.Top
	pText.TextWrapped = true
	pText.ZIndex = 405
	pText.Parent = rep

	local riskLbl = Instance.new("TextLabel")
	riskLbl.Position = UDim2.fromOffset(10, 142)
	riskLbl.Size = UDim2.fromOffset(200, 10)
	riskLbl.BackgroundTransparency = 1
	riskLbl.Font = Enum.Font.GothamBold
	riskLbl.TextSize = 9
	riskLbl.TextColor3 = C.SUB
	riskLbl.TextXAlignment = Enum.TextXAlignment.Left
	riskLbl.Text = "riesgo " .. tostring(S.adapt.risk) .. "%"
	riskLbl.ZIndex = 405
	riskLbl.Parent = rep

	local riskTrack = Instance.new("Frame")
	riskTrack.Position = UDim2.fromOffset(120, 146)
	riskTrack.Size = UDim2.new(1, -130, 0, 3)
	riskTrack.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
	riskTrack.BorderSizePixel = 0
	riskTrack.ZIndex = 405
	riskTrack.Parent = rep
	F.rounded(riskTrack, 9999)

	local riskFill = Instance.new("Frame")
	riskFill.Size = UDim2.new(S.adapt.risk / 100, 0, 1, 0)
	riskFill.BackgroundColor3 = S.adapt.risk >= 45 and C.RED
		or (S.adapt.risk >= 18 and C.YEL_DOT or C.GRN_DOT)
	riskFill.BorderSizePixel = 0
	riskFill.ZIndex = 406
	riskFill.Parent = riskTrack
	F.rounded(riskFill, 9999)

	local list = Instance.new("Frame")
	list.Position = UDim2.fromOffset(14, 238)
	list.Size = UDim2.new(1, -28, 0, 3 * 46)
	list.BackgroundTransparency = 1
	list.ZIndex = 403
	list.Parent = card
	local lay = Instance.new("UIListLayout")
	lay.Padding = UDim.new(0, 6)
	lay.SortOrder = Enum.SortOrder.LayoutOrder
	lay.Parent = list

	local btns = {}
	local function renderSel()
		for k, b in pairs(btns) do
			local on = (k == S.modeKey)
			b.BackgroundColor3 = on and C.ACCENT_D or Color3.fromRGB(20, 20, 26)
			b.BackgroundTransparency = on and 0.1 or 0.05
			local s = b:FindFirstChildOfClass("UIStroke")
			if s then
				s.Color = on and C.ACCENT or Color3.fromRGB(255, 255, 255)
				s.Transparency = on and 0.3 or 0.9
			end
			local n = b:FindFirstChild("pn")
			if n then n.TextColor3 = on and C.WHITE or C.TEXT end
		end
	end

	local function renderPlan()
		if S.injecting then return end
		S.plan = F.buildPlan()
		pText.Text = table.concat(F.planReport(), "\n")
		rText.Text = table.concat(S.adapt.report, "\n")
		riskLbl.Text = "riesgo " .. tostring(S.adapt.risk) .. "%"
		riskFill.Size = UDim2.new(S.adapt.risk / 100, 0, 1, 0)
		riskFill.BackgroundColor3 = S.adapt.risk >= 45 and C.RED
			or (S.adapt.risk >= 18 and C.YEL_DOT or C.GRN_DOT)
	end

	for i, key in ipairs(S.MODE_ORDER) do
		local p = S.MODES[key]
		local b = Instance.new("TextButton")
		b.LayoutOrder = i
		b.Size = UDim2.new(1, 0, 0, 44)
		b.BackgroundColor3 = Color3.fromRGB(20, 20, 26)
		b.BackgroundTransparency = 0.05
		b.BorderSizePixel = 0
		b.Text = ""
		b.AutoButtonColor = false
		b.ZIndex = 404
		b.Parent = list
		F.rounded(b, 9)
		local s = Instance.new("UIStroke")
		s.Color = Color3.fromRGB(255, 255, 255)
		s.Thickness = 1
		s.Transparency = 0.9
		s.Parent = b
		F.pressFx(b)

		local n = Instance.new("TextLabel")
		n.Name = "pn"
		n.Position = UDim2.fromOffset(12, 6)
		n.Size = UDim2.new(1, -24, 0, 16)
		n.BackgroundTransparency = 1
		n.Font = Enum.Font.GothamBold
		n.TextSize = 13
		n.TextColor3 = C.TEXT
		n.TextXAlignment = Enum.TextXAlignment.Left
		n.TextTruncate = Enum.TextTruncate.AtEnd
		n.Text = p.name .. (key == auto and "  ·  sugerido" or "")
		n.ZIndex = 405
		n.Parent = b

		local d = Instance.new("TextLabel")
		d.Position = UDim2.fromOffset(12, 23)
		d.Size = UDim2.new(1, -24, 0, 14)
		d.BackgroundTransparency = 1
		d.Font = Enum.Font.GothamMedium
		d.TextSize = 10
		d.TextColor3 = C.SUB
		d.TextXAlignment = Enum.TextXAlignment.Left
		d.TextTruncate = Enum.TextTruncate.AtEnd
		d.Text = p.desc
		d.ZIndex = 405
		d.Parent = b

		btns[key] = b
		b.MouseButton1Click:Connect(function()
			if S.injecting then return end
			S.modeKey = key
			renderSel()
			renderPlan()
		end)
	end
	renderSel()
	renderPlan()

	reBtn.MouseButton1Click:Connect(function()
		if S.injecting then return end
		pcall(F.detectGame)
		renderPlan()
	end)

	local step = Instance.new("TextLabel")
	step.AnchorPoint = Vector2.new(0, 1)
	step.Position = UDim2.new(0, 18, 1, -92)
	step.Size = UDim2.new(1, -90, 0, 14)
	step.BackgroundTransparency = 1
	step.Font = Enum.Font.GothamMedium
	step.TextSize = 11
	step.TextColor3 = C.SUB
	step.TextXAlignment = Enum.TextXAlignment.Left
	step.Text = "Listo para inyectar"
	step.ZIndex = 404
	step.Parent = card
	U.loadStep = step

	local pct = Instance.new("TextLabel")
	pct.AnchorPoint = Vector2.new(1, 1)
	pct.Position = UDim2.new(1, -18, 1, -92)
	pct.Size = UDim2.fromOffset(60, 14)
	pct.BackgroundTransparency = 1
	pct.Font = Enum.Font.GothamBold
	pct.TextSize = 11
	pct.TextColor3 = C.ACCENT_L
	pct.TextXAlignment = Enum.TextXAlignment.Right
	pct.Text = "0%"
	pct.ZIndex = 404
	pct.Parent = card
	U.loadPct = pct

	local bar = Instance.new("Frame")
	bar.AnchorPoint = Vector2.new(0, 1)
	bar.Position = UDim2.new(0, 18, 1, -74)
	bar.Size = UDim2.new(1, -36, 0, 5)
	bar.BackgroundColor3 = Color3.fromRGB(32, 32, 40)
	bar.BorderSizePixel = 0
	bar.ZIndex = 404
	bar.Parent = card
	F.rounded(bar, 9999)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = C.ACCENT
	fill.BorderSizePixel = 0
	fill.ZIndex = 405
	fill.Parent = bar
	F.rounded(fill, 9999)
	U.loadBarFill = fill

	local inj = Instance.new("TextButton")
	inj.AnchorPoint = Vector2.new(0, 1)
	inj.Position = UDim2.new(0, 18, 1, -16)
	inj.Size = UDim2.new(0.6, -27, 0, 44)
	inj.BackgroundColor3 = C.ACCENT
	inj.BorderSizePixel = 0
	inj.Font = Enum.Font.GothamBold
	inj.TextSize = 15
	inj.TextColor3 = C.WHITE
	inj.Text = "INJECT"
	inj.AutoButtonColor = false
	inj.ZIndex = 404
	inj.Parent = card
	F.rounded(inj, 10)
	F.pressFx(inj)
	inj.MouseButton1Click:Connect(function() pcall(F.runInject) end)
	U.loadInject = inj

	local ex = Instance.new("TextButton")
	ex.AnchorPoint = Vector2.new(0, 1)
	ex.Position = UDim2.new(0.6, -9, 1, -16)
	ex.Size = UDim2.new(0.4, -27, 0, 44)
	ex.BackgroundColor3 = Color3.fromRGB(28, 28, 34)
	ex.BorderSizePixel = 0
	ex.Font = Enum.Font.GothamBold
	ex.TextSize = 14
	ex.TextColor3 = C.SUB
	ex.Text = "EXIT"
	ex.AutoButtonColor = false
	ex.ZIndex = 404
	ex.Parent = card
	F.rounded(ex, 10)
	F.pressFx(ex)
	ex.MouseButton1Click:Connect(function() pcall(F.hardExit) end)
	U.loadExit = ex

	local vp = F.getViewport()
	local sc = math.clamp((vp.Y - 40) / cardH, 0.5, 1)
	if vp.X < cardW + 40 then sc = math.min(sc, (vp.X - 30) / cardW) end
	fit.Scale = sc
end
-- ================= /LOADER =================

State = {
	Aimbot = false,
	AimbotBots = false,
	EspMaster = false,
	EspBox = false, EspName = false, EspHealth = false, EspLine = false,
	EspHighlight = false, EspSkeleton = false, EspBots = false, EspCount = false,
	EspRoles = false, RoleNotify = false,
	EspDist = false,
	CountBots = false,
	Speed = false, Fly = false, FastFire = false, NoReload = false,
	NoClip = false, Spin = false, Immortal = false, ShowFps = false, Notifs = false,
	Hitbox = false, Optimizer = false, NightSky = false, FpsUnlock = false,
	HighFps = false,
	MenuOpen = true, TpOpen = false,
	Crosshair = false,
	CrosshairFollow = true,
	CrosshairShiftLock = false,
	Ghost = false, GhostHud = false,
}

S.NECK = { "UpperTorso", "Torso", "Chest", "Spine", "HumanoidRootPart" }
S.SKEL_R15 = {
	{"Head","UpperTorso"},{"UpperTorso","LowerTorso"},
	{"UpperTorso","LeftUpperArm"},{"LeftUpperArm","LeftLowerArm"},{"LeftLowerArm","LeftHand"},
	{"UpperTorso","RightUpperArm"},{"RightUpperArm","RightLowerArm"},{"RightLowerArm","RightHand"},
	{"LowerTorso","LeftUpperLeg"},{"LeftUpperLeg","LeftLowerLeg"},{"LeftLowerLeg","LeftFoot"},
	{"LowerTorso","RightUpperLeg"},{"RightUpperLeg","RightLowerLeg"},{"RightLowerLeg","RightFoot"},
}
S.SKEL_R6 = {
	{"Head","Torso"},{"Torso","Left Arm"},{"Torso","Right Arm"},
	{"Torso","Left Leg"},{"Torso","Right Leg"},
}

S.BOX_KEYS = {
	"Head", "HumanoidRootPart", "UpperTorso", "Torso", "LowerTorso",
	"LeftFoot", "RightFoot", "LeftLowerLeg", "RightLowerLeg",
	"LeftHand", "RightHand", "LeftLowerArm", "RightLowerArm",
}

S.HP_NAMES = {
	"Health", "health", "HEALTH", "HP", "hp", "Hp", "Vida", "vida",
	"CurrentHealth", "currentHealth", "HealthValue", "HitPoints",
}
S.MAXHP_NAMES = {
	"MaxHealth", "maxHealth", "maxhealth", "MaxHP", "maxHp", "maxhp",
	"MaxHealthValue", "HealthMax", "VidaMax", "MaxVida",
}

S.FIRE_REMOTE_WORDS = { "fire", "shoot", "attack", "swing", "trigger", "disparar", "click" }

S.TEAM_ATTRS_STRONG = {
	"Team", "team", "TEAM", "TeamName", "teamName", "TeamID", "teamID", "TeamId", "teamId",
	"Faction", "faction", "Side", "side", "Group", "group", "Squad", "squad",
	"Equipo", "equipo", "Bando", "bando", "TeamIndex", "teamIndex", "TeamNum", "teamNum",
}
S.TEAM_ATTRS_WEAK = { "Role", "role", "ROLE", "roleName", "Class", "class" }
S.TEAM_CHILD_NAMES = {
	"team", "teamname", "teamid", "team_id", "faction", "side", "group", "squad",
	"equipo", "bando",
}
S.TEAM_FOLDERS = {
	"leaderstats", "stats", "playerdata", "data", "values", "info",
	"playerstats", "playerinfo", "profile", "teams", "team",
}
S.TEAM_TAG_WORDS = { "team", "faction", "side", "group", "equipo", "bando", "squad" }
S.TEAM_BAD = {
	player = true, default = true, none = true, user = true, normal = true,
	jugador = true, free = true, guest = true, neutral = true, unknown = true,
	humanoid = true, character = true, model = true, base = true,
	["0"] = true, ["-1"] = true, ["nil"] = true, ["n/a"] = true,
}

S.TEAM_SRC_ORDER = { "team", "strong", "child", "tag", "color", "weak" }
S.TEAM_SRC_LABEL = {
	team = "Team", strong = "attribute", child = "child", tag = "tag", color = "color", weak = "role",
}

S.teamSrcCache = setmetatable({}, { __mode = "k" })
S.teamOverride = setmetatable({}, { __mode = "k" })
S.disc = {}

S.charPartsCache = setmetatable({}, { __mode = "k" })
S.bonesCache     = setmetatable({}, { __mode = "k" })
S.losCache       = setmetatable({}, { __mode = "k" })
S.roleCache      = setmetatable({}, { __mode = "k" })
S.hpCache        = setmetatable({}, { __mode = "k" })

S.hbT = 0
S.fireUntil = 0
S.touchHeld = 0
S.touchKeys = {}
S.toolFireBound = setmetatable({}, { __mode = "k" })

S.aimActive = false
S.aimPos = nil
S.magnetFire = false
S.magnetHoldUntil = 0
S.skipRedirect = false
S.stickyChar, S.stickyUntil = nil, nil
S.dbgTargets, S.dbgInFov = 0, 0
S.dbgEsp = 0
S.flyUp, S.flyDown = false, false
S.dragging, S.dragStart, S.startPos = false, nil, nil
S.obDrag, S.obStart, S.obPos, S.obMoved = false, nil, nil, false
S.namecallHooked = false
S.oldNamecall = nil
S.wrappedNamecall = nil
S.raycastHook = nil
S.directHooksOK = false
S.mouseProxy = nil
S.mouseMetaHooked = false
S.mouseOldIndex = nil
S.stepErrShown = false
S.spinAlign, S.spinGyro, S.spinAtt, S.spinHum, S.spinAngle = nil, nil, nil, nil, 0
S.animBound = nil
S.closing = false
S.espSkip = 0
S.filterT = {}
S.filterCam, S.filterChar = nil, nil

S.crossPos = nil
S.curTarget = nil
S.shiftLockOn = false
S.frameId = 0
S.shiftAimCache = { frame = -1, pos = nil }

S.camMode = "cframe"
S.camFail = 0
S.camCheck = nil
S.camSavedType = nil
S.camAnchorSubj = nil
S.camAnchorOff = nil
S.mouseLocked = false
S.mouseLockedPrev = nil
S.camAimPos = nil
S.camAimChar = nil

S.autoFireNext = 0
S.autoFireHoldUntil = 0
S.autoShots = 0
S.remoteLast = 0

S.pierceDepth = 0
S.losInside = false

S.bypassT, S.jitT, S.jit = 0, 0, 0
S.hookIdle, S.voidT = 0, 0
S.ownT = 0

S.guard = { spd = 0, spdT = 0, hb = 0, hbT = 0, hp = 0, hpT = 0 }
S.tpT = 0

S.ghost = nil
S.ghostCam = nil
S.ghostYaw, S.ghostPitch = 0, 0
S.ghostDragLast = nil

S.hookKeys = {}
S.cands = {}
S.candSort = {}
S.candSortN = 0
S.espAcc = 0
S.hlUsed = 0
S.statusT = 0
S.wpnT = 0
S.reloadT = 0
S.vpConn = nil

S.RANDOM_PARTS = { "Head", "Neck", "Chest", "Foot", "Arm" }
S.randPick, S.randChar, S.randT = nil, nil, 0
S.KEEP_NAMES = { ItemBg = true, ItemIcon = true, ItemLabel = true, Sheen = true }

local botCache = {}

T.cachedPing, T.pingTimer, T.calTimer, T.botTimer, T.roleTimer = 0, 0, 0, 0, 0
T.teamDiscTimer = 0
T.weaponScan = 0
T.hookRetry = 0
T.toolScan = 0
T.optScan = 0
T.optDrain = 0
T.nightScan = 0
T.fpsRe = 0
T.fps, T.fpsFrames, T.fpsAccum = 60, 0, 0
T.lastVp = Vector2.new()
T.heldKind, T.heldToolCache, T.heldKindT = nil, nil, 0
T.dt = 1 / 60

-- ================= BYPASS / STEALTH (HARDENED) =================
function F.bypassOn() return CONFIG.BypassLevel ~= "Off" end

-- gethui primero: invisible para scripts del juego.
-- PlayerGui solo como ultimo recurso.
function F.guiCandidates()
	local t = {}
	local hidden
	if typeof(gethui) == "function" then
		local o, h = pcall(gethui)
		if o and h then hidden = h; t[#t + 1] = h end
	end
	if typeof(get_hidden_gui) == "function" then
		local o, h = pcall(get_hidden_gui)
		if o and h and h ~= hidden then t[#t + 1] = h end
	end
	local o1, cg = pcall(function() return game:GetService("CoreGui") end)
	if o1 and cg then t[#t + 1] = cg end
	if (not CONFIG.HiddenGui) or #t == 0 then
		local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if not pg then
			local o2, p = pcall(function() return LocalPlayer:WaitForChild("PlayerGui", 5) end)
			if o2 and p then pg = p end
		end
		if pg then t[#t + 1] = pg end
	end
	return t
end

function F.attachGui(gui)
	if not gui then return false end
	for _, parent in ipairs(F.guiCandidates()) do
		pcall(function() gui.Parent = parent end)
		if gui.Parent then
			pcall(function() gui.Enabled = true end)
			return true
		end
	end
	return false
end

function F.protectGui(gui)
	local hits = 0
	local function try(fn)
		if type(fn) == "function" and pcall(fn, gui) then hits += 1 end
	end
	if syn then
		try(syn.protect_gui)
		try(syn.protectgui)
	end
	try(protect_gui)
	try(protectgui)
	local env = (typeof(getgenv) == "function" and getgenv()) or nil
	if type(env) == "table" then try(env.protect_gui) end
	return hits > 0
end

local function nuke(list)
	if type(list) ~= "table" then return end
	for _, o in ipairs(list) do
		if o and typeof(o) == "Instance" and o.Parent then pcall(function() o:Destroy() end) end
	end
end

nuke(ENV.FEKAS0Owned)
ENV.FEKAS0Owned = nil
if ENV.FEKAS0Gui and ENV.FEKAS0Gui.Parent then pcall(function() ENV.FEKAS0Gui:Destroy() end) end
ENV.FEKAS0Gui = nil

do
	local seen = {}
	for _, parent in ipairs(F.guiCandidates()) do
		local ok, kids = pcall(function() return parent:GetChildren() end)
		if ok and kids then
			for _, c in ipairs(kids) do
				if c:IsA("ScreenGui") and not seen[c] then
					seen[c] = true
					local o, tag = pcall(function() return c:GetAttribute("FEKAS0") end)
					if o and tag then pcall(function() c:Destroy() end) end
				end
			end
		end
	end
end

local rng = Random.new()
local STEP_NAME  = "rs" .. tostring(rng:NextInteger(1000, 9999))
local GHOST_STEP = "rc" .. tostring(rng:NextInteger(1000, 9999))
local STEALTH_NAMES = {
	"GameGui", "GameUI", "HUD", "Interface", "MainUI", "PlayerUI",
	"UIService", "CoreUI", "ScreenUI", "HUDService", "GameHUD",
}
local guiName = CONFIG.Stealth and STEALTH_NAMES[rng:NextInteger(1, #STEALTH_NAMES)] or "FEKAS0"
local FLY_NAME  = CONFIG.Stealth and "BodyVelocity" or "FEKAS0Fly"
local SPIN_NAME = CONFIG.Stealth and "BodyGyro" or "FEKAS0Spin"

screenGui = Instance.new("ScreenGui")
screenGui.Name = guiName
screenGui.IgnoreGuiInset = true
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = rng:NextInteger(180, 780)
screenGui.Enabled = true
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() screenGui.ClipToDeviceSafeArea = false end)

if CONFIG.GuiAttrs then screenGui:SetAttribute("FEKAS0", true) end
F.protectGui(screenGui)
if not F.attachGui(screenGui) then error("no se pudo parentar el ScreenGui") end
if not screenGui.Parent then error("ScreenGui sin padre tras attach") end
screenGui.Enabled = true
ENV.FEKAS0Gui = screenGui
ENV.FEKAS0Owned = { screenGui }
print("[FEKAS0] gui montada en " .. tostring(screenGui.Parent and screenGui.Parent.Name))

function F.randomGuiName()
	local n = STEALTH_NAMES[rng:NextInteger(1, #STEALTH_NAMES)]
	return n .. (rng:NextInteger(0, 1) == 0 and "" or tostring(rng:NextInteger(1, 99)))
end

function F.rerollOrder()
	if not CONFIG.BypassOrder then return end
	pcall(function() screenGui.DisplayOrder = rng:NextInteger(180, 780) end)
end

function F.stealthScrub()
	if not F.bypassOn() then return end
	local stripAttrs = (not CONFIG.GuiAttrs) or CONFIG.BypassLevel == "Hard"
	local hard = CONFIG.BypassLevel == "Hard"
	pcall(function() screenGui.Name = F.randomGuiName() end)
	pcall(function() screenGui.Archivable = not hard end)
	local all = screenGui:GetDescendants()
	if stripAttrs then
		pcall(function()
			for n in pairs(screenGui:GetAttributes()) do
				if n ~= "_bgBase" then screenGui:SetAttribute(n, nil) end
			end
		end)
	end
	for _, o in ipairs(all) do
		pcall(function()
			if S.KEEP_NAMES[o.Name] then return end
			if o:IsA("Frame") or o:IsA("ScrollingFrame") then
				o.Name = hard and "Frame" or o.ClassName
			elseif o:IsA("TextButton") or o:IsA("TextLabel") or o:IsA("TextBox") then
				o.Name = hard and "TextLabel" or o.ClassName
			elseif o:IsA("ImageLabel") or o:IsA("ImageButton") then
				o.Name = hard and "ImageLabel" or o.ClassName
			elseif o:IsA("UIListLayout") or o:IsA("UIPadding") or o:IsA("UICorner")
				or o:IsA("UIStroke") or o:IsA("UIGradient") or o:IsA("UIScale")
				or o:IsA("UITextSizeConstraint") then
				o.Name = o.ClassName
			end
			if hard then o.Archivable = false end
		end)
	end
end

function F.guiWatchdog()
	if not F.bypassOn() then return end
	if screenGui.Parent then return end
	F.protectGui(screenGui)
	pcall(F.attachGui, screenGui)
end

function F.hookVerify()
	if not (S.namecallHooked or S.directHooksOK) then return end
	local intact = false
	if S.namecallHooked and S.wrappedNamecall and typeof(getrawmetatable) == "function" then
		local ok, mt = pcall(getrawmetatable, game)
		if ok and mt and rawget(mt, "__namecall") == S.wrappedNamecall then intact = true end
	end
	if S.directHooksOK and S.raycastHook and Workspace.Raycast == S.raycastHook then intact = true end
	if intact then return end
	pcall(F.removeSilentHooks)
	pcall(F.installSilentHooks)
end

function F.bypassAudit()
	if not F.bypassOn() then return end
	pcall(F.guiWatchdog)
	pcall(F.protectGui, screenGui)
	if CONFIG.HookVerify then pcall(F.hookVerify) end
	if CONFIG.BypassLevel == "Hard" then
		pcall(F.rerollOrder)
		pcall(function() screenGui.Name = F.randomGuiName() end)
	end
end

function F.antiAfk()
	if not CONFIG.AntiAfk then return end
	pcall(function()
		VirtualUser:CaptureController()
		VirtualUser:ClickButton2(Vector2.new())
	end)
end

F.bind(LocalPlayer.Idled, function() pcall(F.antiAfk) end)

function F.hookHygiene(dt)
	if not CONFIG.BypassUnhook then return end
	local need = CONFIG.Hooks or State.CrosshairShiftLock or CONFIG.IgnoreWallsShots
	if need then
		S.hookIdle = 0
		if not S.namecallHooked and not S.directHooksOK then pcall(F.installSilentHooks) end
		return
	end
	if not (S.namecallHooked or S.directHooksOK) then return end
	S.hookIdle = (S.hookIdle or 0) + (dt or 0)
	if S.hookIdle > 6 then
		S.hookIdle = 0
		pcall(F.removeSilentHooks)
	end
end

function F.antiVoid(dt)
	if not (State.Fly or State.NoClip) then return end
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	S.voidT += dt
	if S.voidT < 0.5 then return end
	S.voidT = 0
	if hrp.Position.Y > -350 then return end
	hrp.CFrame = CFrame.new(hrp.Position.X, 60, hrp.Position.Z)
	pcall(function() hrp.AssemblyLinearVelocity = Vector3.zero end)
end

function F.bypassStep(dt)
	S.bypassT += dt
	local interval = (CONFIG.BypassLevel == "Hard") and 8 or 3
	if S.bypassT > interval then
		S.bypassT = 0
		if CONFIG.BypassAudit then pcall(F.bypassAudit) else pcall(F.guiWatchdog) end
	end
	pcall(F.hookHygiene, dt)
	pcall(F.antiVoid, dt)
	if CONFIG.SpeedJitter and CONFIG.SpeedMode ~= "Safe" then
		S.jitT += dt
		if S.jitT > 0.4 then
			S.jitT = 0
			S.jit = rng:NextNumber(-0.45, 0.45)
		end
	end
end

-- Safe guard: si el servidor revierte lo que escribimos, bajamos solos
function F.guardStep(dt)
	if CONFIG.SafeGuard == false then return end
	local g = S.guard
	if State.Speed then
		local hum = F.getHum()
		if hum then
			local want = F.speedLimit()
			if math.abs(hum.WalkSpeed - want) > 10 then g.spd += 1 end
		end
		g.spdT += dt
		if g.spdT > 3 then
			if g.spd >= 4 then
				CONFIG.SpeedMode = "Safe"
				CONFIG.WalkSpeed = math.max(16, math.floor((S.baseWalk or 16) * 1.6))
				pcall(F.refreshUI)
				F.notify("Velocidad ajustada al servidor", false)
			end
			g.spd, g.spdT = 0, 0
		end
	end
	if State.Hitbox then
		local shrunk, total = 0, 0
		local mul = CONFIG.HitboxExpand or 1.6
		for part, s in pairs(hbSaved) do
			total += 1
			if part.Parent and (part.Size - s.Size * mul).Magnitude > 0.6 then shrunk += 1 end
		end
		if total > 0 and shrunk / total > 0.6 then g.hb += 1 end
		g.hbT += dt
		if g.hbT > 4 then
			if g.hb >= 2 then
				CONFIG.HitboxExpand = math.max(1.1, (CONFIG.HitboxExpand or 1.6) - 0.1)
				pcall(F.refreshUI)
				F.notify("Hitbox reducida (servidor)", false)
			end
			g.hb, g.hbT = 0, 0
		end
	end
	if State.Immortal and CONFIG.ImmortalMode == "Raw" then
		local hum = F.getHum()
		if hum and hum.Health < hum.MaxHealth * 0.5 then g.hp += 1 end
		g.hpT += dt
		if g.hpT > 4 then
			if g.hp >= 3 then
				CONFIG.ImmortalMode = "Safe"
				pcall(F.refreshUI)
				F.notify("Immortal en modo seguro", false)
			end
			g.hp, g.hpT = 0, 0
		end
	end
end

local root = Instance.new("Frame")
root.Name = "Container"
root.Size = UDim2.fromScale(1, 1)
root.Position = UDim2.fromOffset(0, 0)
root.BackgroundTransparency = 1
root.BorderSizePixel = 0
root.ClipsDescendants = false
root.ZIndex = 0
root.Parent = screenGui

local probe = Instance.new("Frame")
probe.Size = UDim2.fromOffset(1, 1)
probe.BackgroundTransparency = 1
probe.ZIndex = 0
probe.Parent = screenGui

local probeSize = Instance.new("Frame")
probeSize.Size = UDim2.fromScale(1, 1)
probeSize.BackgroundTransparency = 1
probeSize.ZIndex = 0
probeSize.Parent = screenGui

function F.getCam() return Workspace.CurrentCamera end

function F.getViewport()
	local c = F.getCam()
	if c then return c.ViewportSize end
	return Vector2.new(1280, 720)
end

local GUI_OFF = Vector2.new(0, 0)
local SCREEN_SIZE = F.getViewport()
if SCREEN_SIZE.X < 10 or SCREEN_SIZE.Y < 10 then SCREEN_SIZE = Vector2.new(1280, 720) end
local TOPBAR = 0

function F.fovScale()
	local y = SCREEN_SIZE.Y
	if y < 10 then y = 720 end
	return math.clamp(y / 720, 0.55, 3)
end

function F.getFovPx() return CONFIG.FOV * F.fovScale() * 1.9 end
function F.getMagnetFov() return CONFIG.FOV * (CONFIG.MagnetFovMul or 1) * F.fovScale() * 1.9 end

function F.calibrateGui()
	local prevY = SCREEN_SIZE.Y
	local o1, ap = pcall(function() return probe.AbsolutePosition end)
	if o1 and ap and ap.Magnitude < 400 then GUI_OFF = ap end
	local o2, asz = pcall(function() return probeSize.AbsoluteSize end)
	if o2 and asz and asz.X > 10 and asz.Y > 10 then
		SCREEN_SIZE = asz
	else
		local vp = F.getViewport()
		SCREEN_SIZE = Vector2.new(vp.X, vp.Y + INSET.Y)
	end
	TOPBAR = math.max(0, INSET.Y - GUI_OFF.Y)
	if math.abs(SCREEN_SIZE.Y - prevY) > 0.5 then pcall(F.refreshFov) end
end

function F.worldToScreen(pos)
	local c = F.getCam()
	if not c then return nil end
	local ok, s = pcall(c.WorldToScreenPoint, c, pos)
	if ok and s.Z > 0 then
		return Vector2.new(s.X - GUI_OFF.X, s.Y - GUI_OFF.Y)
	end
	return nil
end

function F.mouseAbs()
	local o, m = pcall(function() return UserInputService:GetMouseLocation() end)
	if o and m then return m end
	return GUI_OFF + SCREEN_SIZE / 2
end

function F.getAimPoint()
	if CONFIG.AimAtMouse and not IS_MOBILE and S.camMode ~= "mouse" then
		local m = F.mouseAbs()
		return Vector2.new(m.X - GUI_OFF.X, m.Y - GUI_OFF.Y)
	end
	return SCREEN_SIZE / 2
end

function F.isMaxSpeed()
	return (CONFIG.AimSpeed or 0) >= (CONFIG.AimSpeedMax or 300) - 0.001
end

function F.speedAlpha(dt)
	if F.isMaxSpeed() then return 1 end
	local k = math.clamp((CONFIG.AimSpeed or 120) / (CONFIG.AimSpeedMax or 300), 0.01, 1)
	if k >= 0.999 then return 1 end
	return 1 - (1 - k) ^ math.clamp((dt or 1 / 60) * 60, 0.0001, 4)
end

function F.isFiring()
	if not IS_MOBILE then
		local o, v = pcall(function()
			return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
		end)
		if o and v then return true end
	else
		for _, k in pairs(S.touchKeys) do
			if not k.moved and not k.gp then return true end
		end
	end
	if (S.fireUntil or 0) > os.clock() then return true end
	if (S.autoFireHoldUntil or 0) > os.clock() then return true end
	return false
end

function F.bindToolFire(tool)
	if not tool or not tool:IsA("Tool") then return end
	if S.toolFireBound[tool] then return end
	S.toolFireBound[tool] = true
	F.bind(tool.Activated, function()
		S.fireUntil = os.clock() + 0.3
	end)
	local function watch(v)
		if not (v:IsA("NumberValue") or v:IsA("IntValue")) then return end
		if F.kindOf(v.Name) ~= "ammo" then return end
		local last = v.Value
		F.bind(v.Changed, function(nv)
			if typeof(nv) == "number" and nv < last then
				S.fireUntil = os.clock() + 0.25
			end
			last = nv
		end)
	end
	for _, d in ipairs(tool:GetDescendants()) do pcall(watch, d) end
end

function F.scanToolsFire()
	local char = LocalPlayer.Character
	if char then
		for _, t in ipairs(char:GetChildren()) do F.bindToolFire(t) end
	end
	local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
	if bp then
		for _, t in ipairs(bp:GetChildren()) do F.bindToolFire(t) end
	end
end

F.bind(UserInputService.InputBegan, function(input, gameProcessed)
	if input.UserInputType ~= Enum.UserInputType.Touch then return end
	S.touchHeld = (S.touchHeld or 0) + 1
	if IS_MOBILE and input.Position.X > (SCREEN_SIZE.X * 0.35) then
		S.touchKeys[input] = { pos = input.Position, moved = false, gp = gameProcessed }
	end
end)

F.bind(UserInputService.InputChanged, function(input)
	if input.UserInputType ~= Enum.UserInputType.Touch then return end
	local k = S.touchKeys[input]
	if not k then return end
	if (input.Position - k.pos).Magnitude > 14 then k.moved = true end
end)

F.bind(UserInputService.InputEnded, function(input)
	if input.UserInputType ~= Enum.UserInputType.Touch then return end
	S.touchHeld = math.max(0, (S.touchHeld or 0) - 1)
	S.touchKeys[input] = nil
end)

local EXCLUDE = Enum.RaycastFilterType.Exclude or Enum.RaycastFilterType.Blacklist
local USE_NEW_RAY = typeof(Workspace.Raycast) == "function"
local rayParams = RaycastParams.new()
rayParams.FilterType = EXCLUDE
rayParams.IgnoreWater = true

function F.updateFilter()
	local c = F.getCam()
	local ch = LocalPlayer.Character
	if c == S.filterCam and ch == S.filterChar then return end
	S.filterCam, S.filterChar = c, ch
	local l = S.filterT
	l[1] = nil
	l[2] = nil
	local n = 0
	if c then n += 1; l[n] = c end
	if ch then n += 1; l[n] = ch end
	rayParams.FilterDescendantsInstances = l
end
F.updateFilter()

function F.buildIgnore()
	local t = {}
	if LocalPlayer.Character then t[#t + 1] = LocalPlayer.Character end
	local c = F.getCam()
	if c then t[#t + 1] = c end
	return t
end

function F.edgeTop()
	local y = TOPBAR
	if y < 0 or y > SCREEN_SIZE.Y * 0.25 then y = 0 end
	return Vector2.new(math.floor(SCREEN_SIZE.X * 0.5 + 0.5), math.floor(y + 0.5))
end

function F.edgeBottom()
	return Vector2.new(math.floor(SCREEN_SIZE.X * 0.5 + 0.5), math.floor(SCREEN_SIZE.Y + 0.5))
end

function F.setLine(frame, from, to, thickness)
	thickness = math.max(1, math.floor((thickness or 2) + 0.5))
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BorderSizePixel = 0
	local delta = to - from
	local len = delta.Magnitude
	local maxLen = math.max(SCREEN_SIZE.X, SCREEN_SIZE.Y) * 3
	if len > maxLen then
		delta = delta.Unit * maxLen
		len = maxLen
	end
	local mid = from + delta * 0.5
	local mx = math.floor(mid.X + 0.5)
	local my = math.floor(mid.Y + 0.5)
	if len < 1 then
		frame.Size = UDim2.fromOffset(thickness, thickness)
		frame.Position = UDim2.fromOffset(mx, my)
		frame.Rotation = 0
		return
	end
	local angle = math.deg(ATAN2(delta.Y, delta.X))
	angle = math.floor(angle * 10 + 0.5) / 10
	frame.Rotation = angle
	frame.Size = UDim2.fromOffset(math.ceil(len) + 1, thickness)
	frame.Position = UDim2.fromOffset(mx, my)
end

function F.setRect(frame, x, y, w, h)
	frame.AnchorPoint = Vector2.new(0, 0)
	frame.Rotation = 0
	frame.Size = UDim2.fromOffset(math.max(math.floor(w + 0.5), 1), math.max(math.floor(h + 0.5), 1))
	frame.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))
end

function F.healthColor(r)
	r = math.clamp(r, 0, 1)
	return Color3.fromRGB(255, 32, 52):Lerp(Color3.fromRGB(0, 255, 100), r)
end

function F.getRoot(char)
	local hum = char:FindFirstChildOfClass("Humanoid")
	return char:FindFirstChild("HumanoidRootPart") or (hum and hum.RootPart) or char.PrimaryPart
end

function F.findPart(char, names)
	for _, n in ipairs(names) do
		local p = char:FindFirstChild(n)
		if p and p:IsA("BasePart") then return p end
	end
	return nil
end

local function pickNum(container, names)
	if not container then return nil end
	for _, n in ipairs(names) do
		local o, v = pcall(function() return container:GetAttribute(n) end)
		if o and v ~= nil and tonumber(v) then return { obj = container, key = n, attr = true } end
	end
	for _, n in ipairs(names) do
		local c = container:FindFirstChild(n)
		if c and (c:IsA("NumberValue") or c:IsA("IntValue") or c:IsA("StringValue")) then
			if tonumber(c.Value) then return { obj = c, attr = false } end
		end
	end
	return nil
end

local function readPick(p)
	if not p or not p.obj or not p.obj.Parent then return nil end
	if p.attr then
		local o, v = pcall(function() return p.obj:GetAttribute(p.key) end)
		if o then return tonumber(v) end
		return nil
	end
	return tonumber(p.obj.Value)
end

local function hpContainers(char)
	local t = { char }
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum then t[#t + 1] = hum end
	local plr = Players:GetPlayerFromCharacter(char)
	if plr then
		t[#t + 1] = plr
		local ls = plr:FindFirstChild("leaderstats")
		if ls then t[#t + 1] = ls end
	end
	for _, n in ipairs({ "leaderstats", "Stats", "stats", "Values", "values", "Data", "DataValues" }) do
		local f = char:FindFirstChild(n)
		if f then t[#t + 1] = f end
	end
	return t
end

function F.hpRecord(char)
	local rec = { t = os.clock(), srcs = {}, ok = true }
	rec.hum = char:FindFirstChildOfClass("Humanoid")
	for _, cont in ipairs(hpContainers(char)) do
		local hp = pickNum(cont, S.HP_NAMES)
		if hp then
			rec.srcs[#rec.srcs + 1] = { hp = hp, mx = pickNum(cont, S.MAXHP_NAMES) }
		end
	end
	if not rec.hum and #rec.srcs == 0 then rec.ok = false end
	S.hpCache[char] = rec
	return rec
end

function F.getHP(char)
	if not char or not char.Parent then return nil end
	local rec = S.hpCache[char]
	if not rec or os.clock() - rec.t > 1 then rec = F.hpRecord(char) end
	if not rec or not rec.ok then return nil end
	local hum = rec.hum
	if hum and not hum.Parent then hum = nil end
	local bH, bM, bScore = nil, nil, -1
	if hum and hum.MaxHealth > 0 then
		bH, bM, bScore = hum.Health, hum.MaxHealth, (hum.Health < hum.MaxHealth - 0.01) and 3 or 1
	end
	for _, s in ipairs(rec.srcs) do
		local h = readPick(s.hp)
		local m = readPick(s.mx) or (hum and hum.MaxHealth)
		if h and m and m > 0 then
			local score = (h < m - 0.01) and 2 or 0
			if score > bScore then bH, bM, bScore = h, m, score end
		end
	end
	if not bH or not bM or bM <= 0 then return nil end
	return math.clamp(bH, 0, bM), bM
end

function F.autoSkeleton(char)
	local torso = F.findPart(char, {
		"UpperTorso", "Torso", "Chest", "LowerTorso",
		"Trunk", "Body", "Spine", "Spine1", "Spine2", "Hips", "Pelvis",
	})
	if not torso then return nil end
	local out = {}
	local function add(a, b)
		if a and b and a ~= b and a.Parent and b.Parent then out[#out + 1] = { a, b } end
	end
	local head = F.findPart(char, { "Head", "head", "Skull" })
	add(head, torso)
	local function chain(side, other)
		local up = F.findPart(char, {
			side .. "UpperArm", side .. " Arm", side .. "Arm",
			side .. "Shoulder", side .. "UpperArm_" .. side,
		})
		local lo = F.findPart(char, { side .. "LowerArm", side .. "Forearm", side .. "LowerArm_" .. side })
		local hd = F.findPart(char, { side .. "Hand", side .. " Hand", side .. "Hand_" .. side })
		add(torso, up); add(up, lo); add(lo, hd)
		local ul = F.findPart(char, {
			side .. "UpperLeg", side .. " Leg", side .. "Leg",
			side .. "Thigh", side .. "UpperLeg_" .. side,
		})
		local ll = F.findPart(char, { side .. "LowerLeg", side .. "Shin", side .. "LowerLeg_" .. side })
		local ft = F.findPart(char, { side .. "Foot", side .. " Foot", side .. "Foot_" .. side })
		add(torso, ul); add(ul, ll); add(ll, ft)
		if other then
			local oUp = F.findPart(char, { other .. "UpperArm", other .. " Arm", other .. "Arm" })
			add(torso, oUp)
		end
	end
	chain("Left", "Right")
	chain("Right", "Left")
	return out
end

function F.getSkelPairs(char)
	if char:FindFirstChild("UpperTorso") then return S.SKEL_R15 end
	if char:FindFirstChild("Torso") then return S.SKEL_R6 end
	if char:FindFirstChild("LeftUpperArm") then return S.SKEL_R15 end
	return S.SKEL_R15
end

function F.getBones(char)
	local bones = {}
	local seen = {}
	local function add(a, b)
		if not a or not b or a == b then return end
		if not a.Parent or not b.Parent then return end
		if not a:IsA("BasePart") or not b:IsA("BasePart") then return end
		if (a.Position - b.Position).Magnitude > 8 then return end
		local key = a.Name .. "|" .. b.Name
		local key2 = b.Name .. "|" .. a.Name
		if seen[key] or seen[key2] then return end
		seen[key] = true
		bones[#bones + 1] = { a, b }
	end

	local rig = nil
	if char:FindFirstChild("UpperTorso") or char:FindFirstChild("LowerTorso") then
		rig = S.SKEL_R15
	elseif char:FindFirstChild("Torso") then
		rig = S.SKEL_R6
	end
	if rig then
		local hits = 0
		for _, pr in ipairs(rig) do
			local a, b = char:FindFirstChild(pr[1]), char:FindFirstChild(pr[2])
			if a and b then
				add(a, b)
				hits += 1
			end
		end
		if hits >= 3 then
			table.sort(bones, function(x, y)
				return (x[1].Name .. "|" .. x[2].Name) < (y[1].Name .. "|" .. y[2].Name)
			end)
			return bones
		end
		bones, seen = {}, {}
	end

	local function jointPass(strict)
		for _, m in ipairs(char:GetDescendants()) do
			if m:IsA("JointInstance") then
				local p0, p1 = m.Part0, m.Part1
				if p0 and p1 and p0:IsA("BasePart") and p1:IsA("BasePart") then
					if not p0:FindFirstAncestorOfClass("Accessory") and not p1:FindFirstAncestorOfClass("Accessory")
					and not p0:FindFirstAncestorOfClass("Tool") and not p1:FindFirstAncestorOfClass("Tool") then
						if not strict then
							add(p0, p1)
						elseif p0.Name ~= "HumanoidRootPart" and p1.Name ~= "HumanoidRootPart"
							and p0.Transparency < 1 and p1.Transparency < 1 then
							add(p0, p1)
						end
					end
				end
			end
		end
	end
	jointPass(true)
	if #bones < 3 then bones, seen = {}, {}; jointPass(false) end
	if #bones < 3 then
		bones, seen = {}, {}
		local auto = F.autoSkeleton(char)
		if auto then
			for _, pr in ipairs(auto) do add(pr[1], pr[2]) end
		end
	end
	if #bones < 3 then
		bones, seen = {}, {}
		for _, pair in ipairs(F.getSkelPairs(char)) do
			add(char:FindFirstChild(pair[1]), char:FindFirstChild(pair[2]))
		end
	end
	table.sort(bones, function(x, y)
		return (x[1].Name .. "|" .. x[2].Name) < (y[1].Name .. "|" .. y[2].Name)
	end)
	return bones
end

function F.getBonesCached(char)
	local c = S.bonesCache[char]
	local now = os.clock()
	if c and now - c.t < 1.6 then return c.bones end
	local bones = F.getBones(char)
	S.bonesCache[char] = { t = now, bones = bones }
	return bones
end

function F.charParts(char)
	local c = S.charPartsCache[char]
	local now = os.clock()
	if c and now - c.t < 1.0 then return c.list end
	local list = {}
	for _, p in ipairs(char:GetDescendants()) do
		if p:IsA("BasePart") and p.Transparency < 1 and p.Name ~= "HumanoidRootPart" then
			if not p:FindFirstAncestorOfClass("Accessory") and not p:FindFirstAncestorOfClass("Tool") then
				list[#list + 1] = p
			end
		end
	end
	S.charPartsCache[char] = { t = now, list = list }
	return list
end

local function resolvePlayer(p)
	if typeof(p) ~= "Instance" then return nil end
	if p:IsA("Player") then return p end
	local m = p:IsA("Model") and p or p:FindFirstAncestorOfClass("Model")
	if not m then return nil end
	return Players:GetPlayerFromCharacter(m)
end

function F.normTeam(v)
	if v == nil then return nil end
	if typeof(v) == "Color3" then
		v = string.format("%d.%d.%d", math.floor(v.R * 255), math.floor(v.G * 255), math.floor(v.B * 255))
	end
	local s = F.norm(tostring(v))
	if s == "" or S.TEAM_BAD[s] then return nil end
	return s
end

function F.teamFromAttrs(inst, list)
	if not inst then return nil end
	local ok, attrs = pcall(function() return inst:GetAttributes() end)
	if not ok or type(attrs) ~= "table" then return nil end
	for name, val in pairs(attrs) do
		local n = F.norm(name)
		for _, w in ipairs(list) do
			if n == F.norm(w) then
				local k = F.normTeam(val)
				if k then return k end
			end
		end
	end
	for name, val in pairs(attrs) do
		local n = F.norm(name)
		for _, w in ipairs(list) do
			if n:find(F.norm(w), 1, true) then
				local k = F.normTeam(val)
				if k then return k end
			end
		end
	end
end

function F.teamFromChildren(plr)
	local roots = { plr, plr.Character }
	local function valKey(v)
		if v == nil then return nil end
		if typeof(v) == "boolean" then return nil end
		if typeof(v) == "Instance" then return F.normTeam(v.Name) end
		return F.normTeam(v)
	end
	local function scan(container)
		if not container then return nil end
		for _, c in ipairs(container:GetChildren()) do
			if c:IsA("ObjectValue") then
				local k = valKey(c.Value)
				if k then return k end
			end
			if c:IsA("ValueBase") then
				local n = F.norm(c.Name)
				for _, w in ipairs(S.TEAM_CHILD_NAMES) do
					if n == w then
						local k = valKey(c.Value)
						if k then return k end
					end
				end
			end
		end
	end
	for _, r in ipairs(roots) do
		local k = scan(r)
		if k then return k end
	end
	for _, r in ipairs(roots) do
		if r then
			for _, f in ipairs(r:GetChildren()) do
				local fn = F.norm(f.Name)
				for _, w in ipairs(S.TEAM_FOLDERS) do
					if fn == w then
						local k = scan(f)
						if k then return k end
					end
				end
			end
		end
	end
end

function F.teamSrcMapRaw(plr)
	local map = {}
	if not plr then return map end
	local char = plr.Character
	local function set(src, val)
		if val ~= nil and map[src] == nil then map[src] = val end
	end
	if plr.Team then set("team", F.normTeam(plr.Team.Name)) end
	for _, inst in ipairs({ plr, char }) do
		set("strong", F.teamFromAttrs(inst, S.TEAM_ATTRS_STRONG))
	end
	if char then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then set("strong", F.teamFromAttrs(hum, S.TEAM_ATTRS_STRONG)) end
	end
	set("child", F.teamFromChildren(plr))
	local okT, tags = pcall(function() return CollectionService:GetTags(plr) end)
	if okT and tags then
		for _, tag in ipairs(tags) do
			local n = F.norm(tag)
			for _, w in ipairs(S.TEAM_TAG_WORDS) do
				if n:find(w, 1, true) then set("tag", F.normTeam(tag)) break end
			end
		end
	end
	if plr.TeamColor then
		local dflt = BrickColor.new("Medium stone grey")
		if plr.TeamColor ~= dflt then set("color", F.norm(plr.TeamColor.Name)) end
	end
	for _, inst in ipairs({ plr, char }) do
		set("weak", F.teamFromAttrs(inst, S.TEAM_ATTRS_WEAK))
	end
	return map
end

function F.teamSrcMap(plr)
	if not plr then return {} end
	local c = S.teamSrcCache[plr]
	local now = os.clock()
	if c and now - c.t < 1.5 then return c.map end
	local ok, map = pcall(F.teamSrcMapRaw, plr)
	if not ok or type(map) ~= "table" then map = {} end
	S.teamSrcCache[plr] = { map = map, t = now }
	return map
end

function F.recomputeDisc()
	local seen, counts = {}, {}
	for _, p in ipairs(Players:GetPlayers()) do
		local m = F.teamSrcMap(p)
		for src, v in pairs(m) do
			local key = src .. "\1" .. v
			if not seen[key] then
				seen[key] = true
				counts[src] = (counts[src] or 0) + 1
			end
		end
	end
	local d = {}
	for src, n in pairs(counts) do if n >= 2 then d[src] = true end end
	S.disc = d
end

function F.decideTeam(p)
	local plr = resolvePlayer(p)
	if not plr or plr == LocalPlayer then return true, "self", nil, nil end
	local mine = F.teamSrcMap(LocalPlayer)
	local theirs = F.teamSrcMap(plr)
	local disc = S.disc or {}
	for _, src in ipairs(S.TEAM_SRC_ORDER) do
		local a, b = mine[src], theirs[src]
		if a ~= nil and b ~= nil then
			if a ~= b then return false, src, a, b end
			if disc[src] then return true, src, a, b end
		end
	end
	return false, "-", nil, nil
end

function F.sameTeam(p)
	local plr = resolvePlayer(p)
	if not plr or plr == LocalPlayer then return true end
	local ov = S.teamOverride[plr]
	if ov ~= nil then return ov end
	return F.decideTeam(plr)
end

F.bind(Players.PlayerAdded, function(p) S.teamSrcCache[p] = nil end)
F.bind(Players.PlayerRemoving, function(p)
	S.teamSrcCache[p] = nil
	S.teamOverride[p] = nil
	S.roleCache[p] = nil
	local ch = p.Character
	if ch then
		S.charPartsCache[ch] = nil
		S.bonesCache[ch] = nil
		S.hpCache[ch] = nil
	end
end)

-- HITBOX
local hbSaved = {}

local function hbParts(char)
	local t = {}
	if CONFIG.HitboxMode == "Root" then
		local r = char:FindFirstChild("Hitbox")
			or char:FindFirstChild("HumanoidRootPart")
			or char.PrimaryPart
		if r then t[1] = r end
	else
		for _, p in ipairs(char:GetDescendants()) do
			if p:IsA("BasePart")
			and not p:FindFirstAncestorOfClass("Accessory")
			and not p:FindFirstAncestorOfClass("Tool") then
				t[#t + 1] = p
			end
		end
	end
	return t
end

function F.hitboxRestore()
	for part, s in pairs(hbSaved) do
		if part.Parent then
			pcall(function() part.Size = s.Size end)
			pcall(function() part:SetNetworkOwner(s.Owner) end)
		end
	end
	hbSaved = {}
	S.hbT = 0
end

function F.hitboxStep(dt)
	if not State.Hitbox then return end
	local mul = CONFIG.HitboxExpand or 1.0
	if mul <= 1.001 then
		if next(hbSaved) then F.hitboxRestore() end
		return
	end
	S.hbT = (S.hbT or 0) + (dt or 1 / 60)
	if S.hbT < 0.3 then return end
	S.hbT = 0
	for part in pairs(hbSaved) do
		if not part.Parent then hbSaved[part] = nil end
	end
	local live = {}
	local function apply(char)
		if not char or not char.Parent then return end
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health <= 0 then return end
		for _, p in ipairs(hbParts(char)) do live[p] = true end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		local isMe = (plr == LocalPlayer)
		if (not isMe or CONFIG.HitboxSelf)
		and not (CONFIG.HitboxSoloEnemigos and F.sameTeam(plr)) then
			apply(plr.Character)
		end
	end
	if CONFIG.HitboxBots then
		for _, m in ipairs(botCache) do apply(m) end
	end
	for part, s in pairs(hbSaved) do
		if not live[part] then
			if part.Parent then pcall(function() part.Size = s.Size end) end
			hbSaved[part] = nil
		end
	end
	-- presupuesto de escritura por ciclo para no saturar
	local budget = math.max(12, tonumber(CONFIG.WriteBudget) or 90)
	local ownBudget = 6
	local used = 0
	local now = os.clock()
	local ownOK = (now - (S.ownT or 0)) > 0.5
	for part in pairs(live) do
		local s = hbSaved[part]
		if not s then
			local okO, own = pcall(function() return part:GetNetworkOwner() end)
			s = { Size = part.Size, Owner = okO and own or nil }
			hbSaved[part] = s
		end
		if ownOK and ownBudget > 0 and not part.Anchored then
			local okC, cur = pcall(function() return part:GetNetworkOwner() end)
			if okC and cur ~= LocalPlayer then
				pcall(function() part:SetNetworkOwner(LocalPlayer) end)
				ownBudget -= 1
			end
		end
		local goal = s.Size * mul
		if (part.Size - goal).Magnitude > 0.01 and used < budget then
			used += 1
			pcall(function() part.Size = goal end)
		end
	end
	if ownOK then S.ownT = now end
end

-- ROLES
S.MURDER_WORDS = { "knife", "cuchillo", "dagger", "murder" }
S.SHERIF_WORDS = { "gun", "revolver", "pistol", "pistola", "colt", "sherif" }
S.lastMurderName, S.lastSherifName = nil, nil
S.lastMurderT, S.lastSherifT = 0, 0

function F.roleFromName(name)
	local n = (name or ""):lower()
	for _, w in ipairs(S.MURDER_WORDS) do if n:find(w, 1, true) then return "Murderer" end end
	for _, w in ipairs(S.SHERIF_WORDS) do if n:find(w, 1, true) then return "Sheriff" end end
	return nil
end

function F.roleFromAttr(inst)
	if not inst then return nil end
	for _, key in ipairs({ "Role", "role", "ROLE", "Team", "team", "roleName" }) do
		local o, v = pcall(function() return inst:GetAttribute(key) end)
		if o and type(v) == "string" then
			local r = v:lower()
			if r:find("murder") or r:find("asesino") then return "Murderer" end
			if r:find("sherif") or r:find("sheriff") then return "Sheriff" end
		end
	end
	return nil
end

function F.roleFromContainer(container)
	if not container then return nil end
	for _, obj in ipairs(container:GetChildren()) do
		if obj:IsA("Tool") then
			local r = F.roleFromName(obj.Name)
			if r then return r end
		elseif obj:IsA("StringValue") then
			local r = F.roleFromName(obj.Name) or F.roleFromName(obj.Value)
			if r then return r end
		end
	end
	return nil
end

function F.getRole(player)
	if not player then return nil end
	local char = player.Character
	if char then
		local r = F.roleFromAttr(char) or F.roleFromContainer(char)
		if r then return r end
	end
	local bp = player:FindFirstChildOfClass("Backpack")
	local r2 = bp and F.roleFromContainer(bp)
	if r2 then return r2 end
	return F.roleFromAttr(player)
end

function F.getRoleCached(player)
	if not player then return nil end
	local e = S.roleCache[player]
	local now = os.clock()
	if e and now - e.t < 0.6 then return e.r end
	local r = F.getRole(player)
	S.roleCache[player] = { r = r, t = now }
	return r
end

function F.roleTag(role)
	if role == "Murderer" then return "[MURDER]" end
	if role == "Sheriff" then return "[SHERIF]" end
	return nil
end

function F.roleColor(role)
	if role == "Murderer" then return C.ROLE_MURDER end
	if role == "Sheriff" then return C.ROLE_SHERIF end
	return nil
end

function F.roleStep()
	if not State.RoleNotify then return end
	local now = os.clock()
	local murderer, sherif
	for _, p in ipairs(Players:GetPlayers()) do
		local r = F.getRoleCached(p)
		if r == "Murderer" then murderer = p end
		if r == "Sheriff" then sherif = p end
	end
	if murderer and murderer.Name ~= S.lastMurderName and now - S.lastMurderT > 3 then
		F.notify("MURDERER: " .. murderer.Name, false)
		S.lastMurderName, S.lastMurderT = murderer.Name, now
	end
	if sherif and sherif.Name ~= S.lastSherifName and now - S.lastSherifT > 3 then
		F.notify("SHERIF: " .. sherif.Name, true)
		S.lastSherifName, S.lastSherifT = sherif.Name, now
	end
end

-- NOTIFICACIONES
U.notifs = {}

function F.reflowNotifs()
	for i, entry in ipairs(U.notifs) do
		F.tween(entry.holder, { Position = UDim2.new(1, -14, 0, 70 + TOPBAR + (i - 1) * 46) }, 0.28, Enum.EasingStyle.Quint)
	end
end

function F.notify(text, good)
	if not State.Notifs then return end
	local w = IS_MOBILE and 190 or 230
	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.new(1, 0)
	holder.Size = UDim2.fromOffset(w, 38)
	holder.Position = UDim2.new(1, w + 30, 0, 70 + TOPBAR)
	holder.ZIndex = 25
	holder.Parent = root
	F.glassify(holder, 10, good == false and Color3.fromRGB(44, 8, 16) or Color3.fromRGB(20, 20, 24), 0.06)
	local hsc = Instance.new("UIScale")
	hsc.Scale = 0.85
	hsc.Parent = holder
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -24, 1, 0)
	l.Position = UDim2.fromOffset(14, 0)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBold
	l.TextSize = 12
	l.TextColor3 = good == false and Color3.fromRGB(255, 90, 110) or C.ACCENT_L
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Text = text
	l.TextTransparency = 1
	l.ZIndex = 26
	l.Parent = holder
	local entry = { holder = holder }
	U.notifs[#U.notifs + 1] = entry
	F.spring(holder, { Position = UDim2.new(1, -14, 0, 70 + TOPBAR + (#U.notifs - 1) * 46) }, 0.55)
	F.spring(hsc, { Scale = 1 }, 0.55)
	F.tween(l, { TextTransparency = 0 }, 0.22)
	task.delay(2.2, function()
		local idx
		for i, e in ipairs(U.notifs) do
			if e == entry then idx = i; break end
		end
		if idx then table.remove(U.notifs, idx) end
		if holder.Parent then
			F.tween(holder, { Position = UDim2.new(1, w + 30, 0, holder.Position.Y.Offset) }, 0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			F.tween(hsc, { Scale = 0.85 }, 0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
			F.tween(l, { TextTransparency = 1 }, 0.2)
			task.delay(0.3, function() if holder.Parent then holder:Destroy() end end)
		end
		F.reflowNotifs()
	end)
end

function F.scanBots()
	local t = {}
	local function check(obj)
		if obj == LocalPlayer.Character then return end
		if not obj:IsA("Model") then return end
		if Players:GetPlayerFromCharacter(obj) then return end
		local hum = obj:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 and F.getRoot(obj) then
			t[#t + 1] = obj
		end
	end
	local function scanFolder(f, depth)
		for _, o in ipairs(f:GetChildren()) do
			check(o)
			if depth < 2 and o:IsA("Folder") then scanFolder(o, depth + 1) end
		end
	end
	local n = 0
	for _, obj in ipairs(Workspace:GetChildren()) do
		n += 1
		if n > 2500 then break end
		check(obj)
		if obj:IsA("Folder") then scanFolder(obj, 0) end
	end
	botCache = t
end

-- ARMAS
S.GUN_WORDS = {
	"gun","pistol","pistola","revolver","colt","smg","rifle","ak47","ak","m4","shotgun",
	"escopeta","sniper","deagle","magnum","uzi","mp5","glock","beretta","tec9","tommy",
	"luger","webley","musket","mosquete","minigun","bazooka","rpg","flare","lanzallamas",
	"flamethrower","bbgun","cannon","canon","blaster","laser","raygun",
}
S.BOW_WORDS = { "crossbow","ballesta","bow","arco","flecha","arrow" }

function F.heldTool()
	local char = LocalPlayer.Character
	if not char then return nil end
	return char:FindFirstChildOfClass("Tool")
end

function F.weaponKind(tool)
	if not tool or not tool.Parent then return nil end
	local n = F.norm(tool.Name)
	for _, w in ipairs(S.BOW_WORDS) do if n:find(w, 1, true) then return "bow" end end
	for _, w in ipairs(S.GUN_WORDS) do if n:find(w, 1, true) then return "gun" end end
	local hasCharge, hasFire, hasAmmo = false, false, false
	local ok, descs = pcall(function() return tool:GetDescendants() end)
	if ok and descs then
		for _, d in ipairs(descs) do
			local dn = F.norm(d.Name)
			if dn:find("charge", 1, true) or dn:find("draw", 1, true)
			or dn:find("tension", 1, true) or dn:find("pull", 1, true) then
				hasCharge = true
			end
			if d:IsA("NumberValue") or d:IsA("IntValue") then
				local k = F.kindOf(d.Name)
				if k == "ammo" then hasAmmo = true end
				if k == "fire" then hasFire = true end
			end
		end
	end
	if hasCharge and not hasAmmo then return "bow" end
	if hasFire or hasAmmo then return "gun" end
	return nil
end

function F.heldKind()
	local tool = F.heldTool()
	if not tool then
		T.heldKind, T.heldToolCache = nil, nil
		return nil
	end
	if T.heldToolCache == tool and (os.clock() - T.heldKindT) < 0.5 then
		return T.heldKind
	end
	T.heldToolCache, T.heldKindT = tool, os.clock()
	T.heldKind = F.weaponKind(tool)
	return T.heldKind
end

function F.magnetTrigger()
	if not CONFIG.Magnet then return false end
	local kind = F.heldKind()
	if CONFIG.MagnetSoloArma and not kind then return false end
	if CONFIG.MagnetMode == "Always" then return true end
	local now = os.clock()
	if F.isFiring() then
		S.magnetHoldUntil = now + (kind == "bow" and 0.35 or 0.08)
		return true
	end
	return now < S.magnetHoldUntil
end

function F.magnetStep(dt)
	if not CONFIG.Magnet then return end
	if CONFIG.MagnetTipo ~= "Enemies" then return end
	if not S.magnetFire then return end
	local c = F.getCam(); if not c then return end
	local origin, dir = c.CFrame.Position, c.CFrame.LookVector
	if CONFIG.AimAtMouse and not IS_MOBILE then
		local m = F.mouseAbs()
		local r = c:ScreenPointToRay(m.X, m.Y)
		origin, dir = r.Origin, r.Direction.Unit
	end
	local center, rad = F.getAimPoint(), F.getMagnetFov()
	local alpha = F.speedAlpha(dt)
	local function pull(char)
		if not char or not char.Parent then return end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not hrp or (hum and hum.Health <= 0) then return end
		local sp = F.worldToScreen(hrp.Position)
		if not sp or (sp - center).Magnitude > rad then return end
		if CONFIG.WallCheck and not F.hasLOS(hrp) then return end
		local dist = (hrp.Position - origin).Magnitude
		local goal
		if CONFIG.MagnetRotate then
			goal = CFrame.new(origin + dir * dist, origin + dir * dist + dir)
		else
			goal = CFrame.new(origin + dir * dist) * (hrp.CFrame - hrp.CFrame.Position)
		end
		if alpha >= 0.999 then
			hrp.CFrame = goal
		else
			hrp.CFrame = hrp.CFrame:Lerp(goal, alpha)
		end
		pcall(function()
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		end)
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and F.isValidTarget(p) then pull(p.Character) end
	end
	if State.EspBots and CONFIG.MagnetBots then
		for _, m in ipairs(botCache) do pull(m) end
	end
end

-- SILENT
function F.silentAllows()
	if State.CrosshairShiftLock and S.shiftLockOn then return true end
	if CONFIG.Mode ~= "Silent" then return false end
	local mode = CONFIG.SilentMode
	if mode == "All" then return true end
	local k = F.heldKind()
	if not k then return true end
	if mode == "Guns" then return k == "gun" end
	if mode == "Bows" then return k == "bow" end
	return true
end

function F.redirectDir(origin, dir)
	if typeof(dir) ~= "Vector3" then return dir end
	local mag = dir.Magnitude
	if mag < 1e-4 then return dir end
	if S.skipRedirect then return dir end

	if State.CrosshairShiftLock and S.shiftLockOn then
		local p = F.crosshairAimPos()
		if p then
			local d = p - origin
			if d.Magnitude > 0.001 then return d.Unit * mag end
		end
	end

	if CONFIG.Mode ~= "Silent" then return dir end
	if not S.aimActive or not S.aimPos or not CONFIG.Hooks then return dir end
	if CONFIG.SilentSoloDisparo and not F.isFiring() then return dir end
	local d = S.aimPos - origin
	if d.Magnitude < 0.001 then return dir end
	return d.Unit * mag
end

function F.aimRay()
	local c = F.getCam()
	if not c or not S.aimPos then return nil end
	local origin = c.CFrame.Position
	local d = S.aimPos - origin
	if d.Magnitude < 0.001 then return nil end
	return Ray.new(origin, d.Unit * 1000)
end

function F.hasLOS(part, ttl)
	local now = os.clock()
	local e = S.losCache[part]
	if e and now - e.t < (ttl or 0.12) then return e.v end
	local c = F.getCam()
	if not c then return true end
	local origin = c.CFrame.Position
	local dir = part.Position - origin
	S.skipRedirect = true
	S.losInside = true
	local o, res = pcall(function()
		if USE_NEW_RAY then
			local r = Workspace:Raycast(origin, dir, rayParams)
			return r and r.Instance or nil
		end
		return Workspace:FindPartOnRayWithIgnoreList(Ray.new(origin, dir), rayParams.FilterDescendantsInstances, false, true)
	end)
	S.losInside = false
	S.skipRedirect = false
	local hit = o and res or nil
	local v = hit == nil or hit:IsDescendantOf(part.Parent)
	S.losCache[part] = { v = v, t = now }
	return v
end

-- SHIFT LOCK NATIVO
function F.nativeShiftLock()
	local ok, mb = pcall(function() return UserInputService.MouseBehavior end)
	if ok and mb == Enum.MouseBehavior.LockCenter then return true end
	local ugs = getUGS()
	if ugs and Enum.RotationType then
		local ok2, rt = pcall(function() return ugs.RotationType end)
		if ok2 and rt == Enum.RotationType.CameraRelative then return true end
	end
	return false
end

function F.shiftLockStep(dt)
	S.shiftLockOn = State.CrosshairShiftLock and F.nativeShiftLock() or false
end

function F.crosshairAimPos()
	local cache = S.shiftAimCache
	if cache.frame == S.frameId then return cache.pos end
	local c = F.getCam()
	if not c then return nil end
	local sp = S.crossPos or (SCREEN_SIZE / 2)
	local prevSkip = S.skipRedirect
	S.skipRedirect = true
	local ok, ray = pcall(function() return c:ScreenPointToRay(sp.X, sp.Y) end)
	if not ok or not ray then
		S.skipRedirect = prevSkip
		return nil
	end
	local origin = ray.Origin
	local direction = ray.Direction * 1000
	local hitPos
	if USE_NEW_RAY then
		local r = Workspace:Raycast(origin, direction, rayParams)
		hitPos = r and r.Position
	else
		local _, pos = Workspace:FindPartOnRayWithIgnoreList(Ray.new(origin, direction), rayParams.FilterDescendantsInstances, false, true)
		hitPos = pos
	end
	S.skipRedirect = prevSkip
	local res = hitPos or (origin + direction * 0.5)
	cache.frame = S.frameId
	cache.pos = res
	return res
end

-- IGNORE WALLS
function F.charFromPart(p)
	if not p or typeof(p) ~= "Instance" then return nil end
	local m = p:FindFirstAncestorOfClass("Model")
	if not m then return nil end
	if m:FindFirstChildOfClass("Humanoid") then return m end
	if Players:GetPlayerFromCharacter(m) then return m end
	return nil
end

function F.pierceEnter() S.pierceDepth = (S.pierceDepth or 0) + 1 end
function F.pierceExit()  S.pierceDepth = math.max(0, (S.pierceDepth or 1) - 1) end

function F.pierceActive()
	if not CONFIG.IgnoreWallsShots then return false end
	if (S.pierceDepth or 0) > 0 then return false end
	if S.losInside then return false end
	if CONFIG.IgnoreWallsOnlyShoot and not F.isFiring() then return false end
	return true
end

function F.pierceRaycast(origin, direction, params)
	F.pierceEnter()
	local unit = direction.Unit
	local remaining = direction.Magnitude
	local cur = origin
	local last = nil
	for _ = 1, (CONFIG.IgnoreWallsMax or 12) do
		local res = Workspace.Raycast(cur, unit * remaining, params)
		if not res then F.pierceExit(); return last end
		last = res
		if F.charFromPart(res.Instance) then F.pierceExit(); return res end
		local travel = (res.Position - cur).Magnitude
		remaining = remaining - travel - 0.08
		if remaining <= 0.05 then F.pierceExit(); return res end
		cur = res.Position + unit * 0.08
	end
	F.pierceExit()
	return last
end

function F.pierceSphere(origin, radius, direction, params)
	F.pierceEnter()
	local unit = direction.Unit
	local remaining = direction.Magnitude
	local cur = origin
	local last = nil
	for _ = 1, (CONFIG.IgnoreWallsMax or 12) do
		local res = Workspace:Spherecast(cur, radius, unit * remaining, params)
		if not res then F.pierceExit(); return last end
		last = res
		if F.charFromPart(res.Instance) then F.pierceExit(); return res end
		local travel = (res.Position - cur).Magnitude
		remaining = remaining - travel - 0.08
		if remaining <= 0.05 then F.pierceExit(); return res end
		cur = res.Position + unit * 0.08
	end
	F.pierceExit()
	return last
end

function F.pierceBlock(cf, size, direction, params)
	F.pierceEnter()
	local unit = direction.Unit
	local remaining = direction.Magnitude
	local cur = cf.Position
	local rot = cf - cf.Position
	local last = nil
	for _ = 1, (CONFIG.IgnoreWallsMax or 12) do
		local res = Workspace:Blockcast(CFrame.new(cur) * rot, size, unit * remaining, params)
		if not res then F.pierceExit(); return last end
		last = res
		if F.charFromPart(res.Instance) then F.pierceExit(); return res end
		local travel = (res.Position - cur).Magnitude
		remaining = remaining - travel - 0.08
		if remaining <= 0.05 then F.pierceExit(); return res end
		cur = res.Position + unit * 0.08
	end
	F.pierceExit()
	return last
end

function F.pierceRay(ray, list, a, b)
	F.pierceEnter()
	local unit = ray.Direction.Unit
	local remaining = ray.Direction.Magnitude
	local cur = ray.Origin
	local lastPart, lastPos = nil, nil
	local ignore = list or F.buildIgnore()
	for _ = 1, (CONFIG.IgnoreWallsMax or 12) do
		local part, pos = Workspace:FindPartOnRayWithIgnoreList(Ray.new(cur, unit * remaining), ignore, a, b)
		if not part then F.pierceExit(); return lastPart, lastPos end
		lastPart, lastPos = part, pos
		if F.charFromPart(part) then F.pierceExit(); return part, pos end
		local travel = (pos - cur).Magnitude
		remaining = remaining - travel - 0.08
		if remaining <= 0.05 then F.pierceExit(); return part, pos end
		cur = pos + unit * 0.08
	end
	F.pierceExit()
	return lastPart, lastPos
end

-- TARGETING
function F.isEnemy(player)
	if CONFIG.TeamCheck and F.sameTeam(player) then return false end
	return true
end

function F.isEnemyEsp(player)
	if CONFIG.EspTeamCheck and F.sameTeam(player) then return false end
	return true
end

function F.validChar(char)
	if not char or not char.Parent then return false end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if hum and hum.Health <= 0 then return false end
	return F.getRoot(char) ~= nil
end

function F.isValidTarget(player)
	if player == LocalPlayer then return false end
	if not F.validChar(player.Character) then return false end
	if not F.isEnemy(player) then return false end
	return true
end

function F.partOf(char, kind)
	if kind == "Head" then
		local h = char:FindFirstChild("Head")
		if h and h:IsA("BasePart") then return h end
	elseif kind == "Neck" then
		for _, n in ipairs(S.NECK) do
			local p = char:FindFirstChild(n)
			if p and p:IsA("BasePart") then return p end
		end
	elseif kind == "Chest" then
		for _, n in ipairs({ "UpperTorso", "Torso", "Chest", "LowerTorso" }) do
			local p = char:FindFirstChild(n)
			if p and p:IsA("BasePart") then return p end
		end
	elseif kind == "Foot" then
		for _, n in ipairs({ "LeftFoot", "RightFoot", "LeftLowerLeg", "RightLowerLeg", "Left Leg", "Right Leg" }) do
			local p = char:FindFirstChild(n)
			if p and p:IsA("BasePart") then return p end
		end
	elseif kind == "Arm" then
		for _, n in ipairs({ "LeftUpperArm", "RightUpperArm", "LeftLowerArm", "RightLowerArm", "Left Arm", "Right Arm" }) do
			local p = char:FindFirstChild(n)
			if p and p:IsA("BasePart") then return p end
		end
	end
	return nil
end

function F.aimPart(char)
	if CONFIG.AimPart == "Random" then
		local now = os.clock()
		if S.randChar ~= char or now > S.randT then
			S.randChar, S.randT = char, now + 0.35
			S.randPick = S.RANDOM_PARTS[rng:NextInteger(1, #S.RANDOM_PARTS)]
		end
		local rp = F.partOf(char, S.randPick)
		if rp then return rp end
	end
	local p = F.partOf(char, CONFIG.AimPart)
	if p then return p end
	for _, n in ipairs(S.NECK) do
		local q = char:FindFirstChild(n)
		if q and q:IsA("BasePart") then return q end
	end
	local h = char:FindFirstChild("Head")
	if h and h:IsA("BasePart") then return h end
	return F.getRoot(char)
end

function F.findTarget()
	local c = F.getCam()
	if not c then return nil end
	local center = F.getAimPoint()
	local fovPx = F.getFovPx()
	local maxFov = CONFIG.SoloFOV and fovPx or math.huge
	if S.magnetFire then
		local mf = F.getMagnetFov()
		if mf > maxFov then maxFov = mf end
	end
	if CONFIG.AimMode == "OnLook" and CONFIG.Mode == "Vectored" then
		maxFov = math.min(maxFov, CONFIG.AimLookFov * F.fovScale())
	end
	local camPos = c.CFrame.Position
	local now = os.clock()
	local ignoreWalls = CONFIG.AimIgnoreWalls or (S.ghost ~= nil and CONFIG.GhostFar and CONFIG.GhostFarWalls) or false
	local bias = CONFIG.AutoFire and 6 or (CONFIG.StickyBias or 1.35)

	local ghostFar = (S.ghost ~= nil) and CONFIG.GhostFar
	local ghostPos = (S.ghost and S.ghost.hrp and S.ghost.hrp.Parent) and S.ghost.hrp.Position or nil
	local ghostRange = ghostFar and (tonumber(CONFIG.GhostFarRange) or 400) or (tonumber(CONFIG.GhostRange) or 70)
	local maxDist = CONFIG.MaxDistance
	if ghostFar then maxDist = math.max(maxDist, tonumber(CONFIG.GhostFarRange) or 400) end

	local stickyPart, stickyScore, stickyValid = nil, math.huge, false
	if CONFIG.Sticky and S.stickyChar and S.stickyChar.Parent and now < S.stickyUntil then
		local hum = S.stickyChar:FindFirstChildOfClass("Humanoid")
		if not hum or hum.Health > 0 then
			local p = F.aimPart(S.stickyChar)
			if p and p.Parent then
				local sp = F.worldToScreen(p.Position)
				if sp then
					stickyScore = (sp - center).Magnitude
					if stickyScore <= maxFov and (ignoreWalls or F.hasLOS(p, 0.2))
					and (not ghostPos or (p.Position - ghostPos).Magnitude <= ghostRange) then
						stickyPart, stickyValid = p, true
					end
				end
			end
		end
	end

	local cands = S.cands
	local n = 0
	local total, inFov = 0, 0

	local function consider(char)
		local part = F.aimPart(char)
		if not part or not part.Parent then return end
		if ghostPos and (part.Position - ghostPos).Magnitude > ghostRange then return end
		local wd = (part.Position - camPos).Magnitude
		if wd > maxDist then return end
		local sp = F.worldToScreen(part.Position)
		if not sp then return end
		local d = (sp - center).Magnitude
		if d > maxFov then return end
		inFov += 1
		if n >= 24 then return end
		n += 1
		local e = cands[n]
		if not e then e = {}; cands[n] = e end
		e[1], e[2], e[3] = d, part, char
	end

	for _, player in ipairs(Players:GetPlayers()) do
		if F.isValidTarget(player) then
			total += 1
			consider(player.Character)
		end
	end
	if State.AimbotBots then
		for _, m in ipairs(botCache) do
			if F.validChar(m) then
				total += 1
				consider(m)
			end
		end
	end

	S.dbgTargets, S.dbgInFov = total, inFov

	local best, bestChar, bestScore = nil, nil, math.huge
	if n > 0 then
		local buf = S.candSort
		for i = 1, n do buf[i] = cands[i] end
		for i = n + 1, (S.candSortN or 0) do buf[i] = nil end
		S.candSortN = n
		if n > 1 then
			table.sort(buf, function(a, b) return a[1] < b[1] end)
		end
		for i = 1, n do
			local e = buf[i]
			if ignoreWalls or F.hasLOS(e[2], 0.2) then
				best, bestChar, bestScore = e[2], e[3], e[1]
				break
			end
		end
	end

	if stickyValid and (not best or stickyScore <= bestScore * bias) then
		S.stickyUntil = now + CONFIG.StickyTime
		return stickyPart
	end

	if best then S.stickyChar, S.stickyUntil = bestChar, now + CONFIG.StickyTime end
	return best
end

-- ESP
local espFolder = Instance.new("Frame")
espFolder.Name = "Overlay"
espFolder.Size = UDim2.fromScale(1, 1)
espFolder.BackgroundTransparency = 1
espFolder.ZIndex = 1
espFolder.ClipsDescendants = false
espFolder.Parent = root

local espCache = {}

function F.newLine()
	local f = Instance.new("Frame")
	f.BackgroundColor3 = C.WHITE
	f.BorderSizePixel = 0
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.BackgroundTransparency = 0
	f.Visible = false
	f.ZIndex = 3
	f.Parent = espFolder
	return f
end

function F.newRect()
	local f = Instance.new("Frame")
	f.BackgroundColor3 = CONFIG.EspColor
	f.BorderSizePixel = 0
	f.AnchorPoint = Vector2.new(0, 0)
	f.BackgroundTransparency = 0
	f.Visible = false
	f.ZIndex = 2
	f.Parent = espFolder
	return f
end

function F.newBar()
	local f = Instance.new("Frame")
	f.BorderSizePixel = 0
	f.AnchorPoint = Vector2.new(0.5, 1)
	f.BackgroundTransparency = 1
	f.Visible = false
	f.ZIndex = 2
	f.Parent = espFolder
	return f
end

function F.newLabel(w, h, ax, ay, ts)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.fromOffset(w, h)
	l.AnchorPoint = Vector2.new(ax, ay)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBold
	l.TextSize = ts
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextTransparency = 1
	l.TextStrokeTransparency = 1
	l.TextStrokeColor3 = Color3.new(0, 0, 0)
	l.Visible = false
	l.ZIndex = 3
	l.Parent = espFolder
	return l
end

function F.getESP(key)
	local d = espCache[key]
	if not d then
		local hl = Instance.new("Highlight")
		hl.FillColor = CONFIG.EspColor
		hl.OutlineColor = Color3.fromRGB(255, 255, 255)
		hl.FillTransparency = 0.6
		hl.OutlineTransparency = 0.1
		pcall(function() hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop end)
		hl.Enabled = false
		hl.Parent = screenGui
		d = {
			name = F.newLabel(220, 16, 0.5, 1, IS_MOBILE and 14 or 13),
			hpText = F.newLabel(120, 15, 0.5, 0, IS_MOBILE and 13 or 12),
			dist = F.newLabel(90, 14, 0.5, 0, IS_MOBILE and 13 or 12),
			line = F.newLine(), hpBg = F.newBar(), hpFill = F.newBar(),
			box = { F.newRect(), F.newRect(), F.newRect(), F.newRect() },
			skel = {}, hl = hl, shown = false,
		}
		espCache[key] = d
	end
	return d
end

function F.destroyESP(d)
	d.name:Destroy(); d.hpText:Destroy(); d.dist:Destroy(); d.line:Destroy()
	d.hpBg:Destroy(); d.hpFill:Destroy()
	for _, f in ipairs(d.box) do f:Destroy() end
	for _, f in ipairs(d.skel) do f:Destroy() end
	if d.hl then d.hl:Destroy() end
end

function F.hideESP(d)
	d.shown = false
	d.sm = nil
	d.name.Visible = false
	d.hpText.Visible = false
	d.dist.Visible = false
	d.line.Visible = false
	d.hpBg.Visible = false
	d.hpFill.Visible = false
	for _, f in ipairs(d.box) do f.Visible = false end
	for _, f in ipairs(d.skel) do f.Visible = false end
	if d.hl and d.hl.Enabled then d.hl.Enabled = false end
end

function F.fadeIn(d)
	if d.shown then return end
	d.shown = true
	for _, f in ipairs(d.box) do
		f.BackgroundTransparency = 1
		F.tween(f, { BackgroundTransparency = 0 }, 0.18)
	end
	F.tween(d.name, { TextTransparency = 0, TextStrokeTransparency = 0 }, 0.18)
	F.tween(d.hpText, { TextTransparency = 0, TextStrokeTransparency = 0 }, 0.18)
	F.tween(d.dist, { TextTransparency = 0, TextStrokeTransparency = 0 }, 0.18)
	F.tween(d.hpBg, { BackgroundTransparency = 0 }, 0.18)
	F.tween(d.hpFill, { BackgroundTransparency = 0 }, 0.18)
end

-- Caja del ESP: columna central (arriba de la cabeza -> pies) + ancho de hombros.
function F.bodyBox(char)
	local c = F.getCam()
	if not c then return nil end
	local rootPart = F.getRoot(char)
	if not rootPart then return nil end

	local head  = F.findPart(char, { "Head", "head", "Skull" })
	local torso = F.findPart(char, { "UpperTorso", "Torso", "Chest", "LowerTorso", "Trunk", "Body", "Spine" })
	local lf    = F.findPart(char, { "LeftFoot", "LeftLowerLeg", "Left Leg" })
	local rf    = F.findPart(char, { "RightFoot", "RightLowerLeg", "Right Leg" })
	local la    = F.findPart(char, { "LeftUpperArm", "Left Arm", "LeftLowerArm" })
	local ra    = F.findPart(char, { "RightUpperArm", "Right Arm", "RightLowerArm" })

	local center = torso and torso.Position or rootPart.Position
	local topPos = head and (head.Position + Vector3.new(0, head.Size.Y * 0.5 + 0.1, 0))
		or (center + Vector3.new(0, 2.4, 0))
	local botPos
	if lf and rf then
		botPos = (lf.Position + rf.Position) * 0.5 - Vector3.new(0, 0.3, 0)
	elseif lf or rf then
		botPos = (lf or rf).Position - Vector3.new(0, 0.4, 0)
	else
		botPos = center - Vector3.new(0, 2.8, 0)
	end

	local sC = F.worldToScreen(center)
	local sT = F.worldToScreen(topPos)
	local sB = F.worldToScreen(botPos)
	if not sC or not sT or not sB then return nil end

	local h = sB.Y - sT.Y
	if h < 2 then return nil end

	local halfW = nil
	if la and ra then
		local sL = F.worldToScreen(la.Position)
		local sR = F.worldToScreen(ra.Position)
		if sL and sR then halfW = math.abs(sR.X - sL.X) * 0.5 end
	end
	if not halfW then halfW = h * 0.28 end
	halfW = math.clamp(halfW, h * 0.16, h * 0.85)

	local cx = sC.X
	local minX, maxX = cx - halfW, cx + halfW
	local minY, maxY = sT.Y, sB.Y
	if (maxX - minX) < 1 or (maxY - minY) < 1 then return nil end
	if (maxX - minX) > SCREEN_SIZE.X * 3 or (maxY - minY) > SCREEN_SIZE.Y * 3 then return nil end
	return minX, minY, maxX, maxY
end

function F.drawEntry(key, char, label, isBot)
	local d = F.getESP(key)
	local c = F.getCam()
	if not c or not char or not char.Parent then F.hideESP(d); return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local rootPart = F.getRoot(char)
	if not rootPart then F.hideESP(d); return end
	local enemy = true
	if not isBot and typeof(key) == "Instance" and key:IsA("Player") then
		enemy = F.isEnemyEsp(key)
	end
	local show = (not hum or hum.Health > 0) and enemy
	local dist = 0
	if show then
		dist = (rootPart.Position - c.CFrame.Position).Magnitude
		if dist > CONFIG.EspDistance then show = false end
	end
	local minX, minY, maxX, maxY
	if show then
		minX, minY, maxX, maxY = F.bodyBox(char)
		if not minX then show = false end
	end
	if not show then F.hideESP(d); return end

	local rawW, rawH = maxX - minX, maxY - minY
	local pad = rawH > 44 and 3 or 2
	local bw, bh = rawW + pad * 2, rawH + pad * 2
	if bh > 14 then bw = math.clamp(bw, bh * 0.30, bh * 0.95) end
	bw = math.clamp(bw, 3, SCREEN_SIZE.X * 1.15)
	bh = math.clamp(bh, 5, SCREEN_SIZE.Y * 1.15)
	local bcx, bcy = (minX + maxX) * 0.5, (minY + maxY) * 0.5
	bcx = math.clamp(bcx, 2 - bw * 0.5, SCREEN_SIZE.X - 2 + bw * 0.5)
	bcy = math.clamp(bcy, 2 - bh * 0.5, SCREEN_SIZE.Y - 2 + bh * 0.5)
	if not d.sm then
		d.sm = { bcx, bcy, bw, bh }
	else
		local jump = math.abs(bcx - d.sm[1]) + math.abs(bcy - d.sm[2])
			+ math.abs(bw - d.sm[3]) + math.abs(bh - d.sm[4])
		local k = jump > 90 and 1 or math.clamp((T.dt or 1 / 60) * 45, 0, 1)
		d.sm[1] = d.sm[1] + (bcx - d.sm[1]) * k
		d.sm[2] = d.sm[2] + (bcy - d.sm[2]) * k
		d.sm[3] = d.sm[3] + (bw - d.sm[3]) * k
		d.sm[4] = d.sm[4] + (bh - d.sm[4]) * k
	end
	local width = math.max(d.sm[3], 1)
	local height = math.max(d.sm[4], 1)
	local cx = d.sm[1]
	local left, right = d.sm[1] - width * 0.5, d.sm[1] + width * 0.5
	local topY, botY = d.sm[2] - height * 0.5, d.sm[2] + height * 0.5
	local rcx, rTop, rBot = cx, topY, botY

	local role = nil
	if State.EspRoles and not isBot and typeof(key) == "Instance" and key:IsA("Player") then
		role = F.getRoleCached(key)
	end
	local roleCol = role and F.roleColor(role) or nil
	local col = roleCol or (isBot and C.BOT_COL or CONFIG.EspColor)
	local boxCol = col
	if CONFIG.EspVisColor then
		local now = os.clock()
		if not d.visT or now - d.visT > 0.2 then
			d.visT = now
			local losPart = F.aimPart(char)
			d.vis = losPart and F.hasLOS(losPart, 0.2) or false
		end
		boxCol = d.vis and C.VIS or C.NOVIS
	end
	F.setRect(d.box[1], left, topY, width, 1)
	F.setRect(d.box[2], left, botY, width, 1)
	F.setRect(d.box[3], left, topY, 1, height)
	F.setRect(d.box[4], right, topY, 1, height)
	for _, f in ipairs(d.box) do
		f.Visible = State.EspBox
		if f.BackgroundColor3 ~= boxCol then f.BackgroundColor3 = boxCol end
	end
	local showName = State.EspName or role ~= nil
	d.name.Visible = showName
	if showName then
		local tag = role and (F.roleTag(role) .. " ") or ""
		local txt = tag .. label
		if d.name.Text ~= txt then d.name.Text = txt end
		d.name.Position = UDim2.fromOffset(math.floor(cx + 0.5), math.floor(topY - 4))
		local tc = roleCol or C.WHITE
		if d.name.TextColor3 ~= tc then d.name.TextColor3 = tc end
	end

	local hp, maxHp = F.getHP(char)
	local ratio = (hp and maxHp and maxHp > 0) and math.clamp(hp / maxHp, 0, 1) or 0
	local hc = F.healthColor(ratio)
	local barX = left - 6
	local showHp = State.EspHealth and hp ~= nil
	d.hpBg.Visible = showHp
	d.hpFill.Visible = showHp
	if showHp then
		local bgc = Color3.fromRGB(26, 22, 32)
		if d.hpBg.BackgroundColor3 ~= bgc then d.hpBg.BackgroundColor3 = bgc end
		d.hpBg.Size = UDim2.fromOffset(3, height)
		d.hpBg.Position = UDim2.fromOffset(math.floor(barX + 0.5), math.floor(botY + 0.5))
		d.hpFill.BackgroundColor3 = hc
		d.hpFill.Size = UDim2.fromOffset(3, math.max(1, height * ratio))
		d.hpFill.Position = UDim2.fromOffset(math.floor(barX + 0.5), math.floor(botY + 0.5))
	end
	local feetY = botY + 4
	d.hpText.Visible = showHp
	if showHp then
		local txt = math.floor(hp + 0.5) .. " / " .. math.floor(maxHp + 0.5)
		if d.hpText.Text ~= txt then d.hpText.Text = txt end
		d.hpText.TextColor3 = hc
		d.hpText.Position = UDim2.fromOffset(math.floor(cx + 0.5), math.floor(feetY))
		feetY += 15
	end
	d.dist.Visible = State.EspDist
	if State.EspDist then
		d.dist.Text = math.floor(dist + 0.5) .. "m"
		d.dist.TextColor3 = roleCol or C.WHITE
		d.dist.Position = UDim2.fromOffset(math.floor(cx + 0.5), math.floor(feetY))
	end
	d.line.Visible = State.EspLine
	if State.EspLine then
		d.line.BackgroundTransparency = 0
		if d.line.BackgroundColor3 ~= C.WHITE then d.line.BackgroundColor3 = C.WHITE end
		local cxCentro = math.floor(SCREEN_SIZE.X / 2)
		local from, to
		if CONFIG.LineMode == "Bottom" then
			from = F.edgeBottom(); to = Vector2.new(rcx, rBot)
		elseif CONFIG.LineMode == "Vertical" then
			from = Vector2.new(rcx, F.edgeTop().Y); to = Vector2.new(rcx, rTop)
		elseif CONFIG.LineMode == "Short" then
			from = Vector2.new(rcx, rTop - 30); to = Vector2.new(rcx, rTop)
		elseif CONFIG.LineMode == "Center" then
			from = Vector2.new(cxCentro, math.floor(SCREEN_SIZE.Y / 2)); to = Vector2.new(rcx, (rTop + rBot) * 0.5)
		else
			from = F.edgeTop(); to = Vector2.new(rcx, rTop)
		end
		F.setLine(d.line, from, to, CONFIG.LineThickness)
	end
	local used = 0
	if State.EspSkeleton and hum then
		local bones = F.getBonesCached(char)
		local maxBoneLen = math.max(SCREEN_SIZE.X, SCREEN_SIZE.Y) * 0.85
		for _, b in ipairs(bones) do
			local p0, p1 = b[1], b[2]
			if p0.Parent and p1.Parent then
				local sa = F.worldToScreen(p0.Position)
				local sb = F.worldToScreen(p1.Position)
				if sa and sb then
					local seg = (sa - sb).Magnitude
					if seg > 2 and seg < maxBoneLen then
						used += 1
						local l = d.skel[used]
						if not l then l = F.newLine(); d.skel[used] = l end
						l.BackgroundTransparency = 0
						if l.BackgroundColor3 ~= boxCol then l.BackgroundColor3 = boxCol end
						l.ZIndex = 3
						F.setLine(l, sa, sb, 1)
						l.Visible = true
					end
				end
			end
		end
	end
	for i = used + 1, #d.skel do d.skel[i].Visible = false end
	if State.EspHighlight and not CONFIG.StreamMode then
		local already = d.hl.Enabled
		if already or (S.hlUsed or 0) < 22 then
			if d.hl.Adornee ~= char then d.hl.Adornee = char end
			if d.hl.FillColor ~= col then
				d.hl.FillColor = col
				d.hl.OutlineColor = col
			end
			local ft = enemy and 0.42 or 0.75
			local ot = enemy and 0 or 0.55
			if d.hl.FillTransparency ~= ft then d.hl.FillTransparency = ft end
			if d.hl.OutlineTransparency ~= ot then d.hl.OutlineTransparency = ot end
			if not already then
				d.hl.Enabled = true
				S.hlUsed = (S.hlUsed or 0) + 1
			end
		else
			d.hl.Enabled = false
		end
	else
		if d.hl.Enabled then d.hl.Enabled = false end
	end
	if State.EspBox or State.EspName or State.EspHealth or State.EspDist or role then
		F.fadeIn(d)
	else
		d.shown = false
	end
end

function F.updateESP()
	local c = F.getCam()
	if not c then return end
	espFolder.Visible = not CONFIG.StreamMode
	S.hlUsed = 0
	if not State.EspMaster then
		for _, d in pairs(espCache) do F.hideESP(d) end
		S.dbgEsp = 0
		U.enemyLabel.Visible = false
		return
	end
	local drawn = 0
	local seen = {}
	for _, player in ipairs(Players:GetPlayers()) do
		local d = F.getESP(player)
		if player ~= LocalPlayer then
			F.drawEntry(player, player.Character, player.Name, false)
			seen[player] = true
			if d.name.Visible or d.dist.Visible then drawn += 1 end
		else
			F.hideESP(d)
			seen[player] = true
		end
	end
	if State.EspBots then
		for _, m in ipairs(botCache) do
			F.drawEntry(m, m, m.Name .. " [BOT]", true)
			seen[m] = true
			local d = espCache[m]
			if d and (d.name.Visible or d.dist.Visible) then drawn += 1 end
		end
	end
	local rem = {}
	for key in pairs(espCache) do
		if typeof(key) == "Instance" and key:IsA("Model") and not seen[key] then
			rem[#rem + 1] = key
		end
	end
	for _, key in ipairs(rem) do
		F.destroyESP(espCache[key])
		espCache[key] = nil
	end
	S.dbgEsp = drawn
	if State.EspCount then
		local n = 0
		local camPos = c.CFrame.Position
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer and F.isEnemyEsp(p) and F.validChar(p.Character) then
				local rp = F.getRoot(p.Character)
				if rp and (rp.Position - camPos).Magnitude <= CONFIG.EspDistance then
					n += 1
				end
			end
		end
		if State.CountBots then
			for _, m in ipairs(botCache) do
				if F.validChar(m) then
					local rp = F.getRoot(m)
					if rp and (rp.Position - camPos).Magnitude <= CONFIG.EspDistance then
						n += 1
					end
				end
			end
		end
		U.enemyLabel.Text = "Enemies: " .. n
		U.enemyLabel.Visible = not CONFIG.StreamMode
	else
		U.enemyLabel.Visible = false
	end
end

F.bind(Players.PlayerRemoving, function(p)
	local d = espCache[p]
	if d then F.destroyESP(d); espCache[p] = nil end
end)

-- MISC
function F.getHum()
	local char = LocalPlayer.Character
	return char and char:FindFirstChildOfClass("Humanoid")
end

local originalSpeed = 16
S.speedCur = nil
S.baseWalk = 16

function F.captureBaseline()
	local hum = F.getHum()
	if hum and hum.WalkSpeed > 0 then S.baseWalk = hum.WalkSpeed end
end

function F.speedLimit()
	local v = tonumber(CONFIG.WalkSpeed) or 16
	if CONFIG.SpeedMode == "Raw" then return v end
	local cap = S.baseWalk * (CONFIG.SpeedMode == "Safe" and 1.8 or 3.2)
	return math.min(v, cap)
end

function F.applySpeed(on)
	local hum = F.getHum()
	if not hum then return end
	if S.ghost then return end
	if on then
		F.captureBaseline()
		originalSpeed = hum.WalkSpeed
		S.speedCur = hum.WalkSpeed
		hum.WalkSpeed = F.speedLimit()
	else
		S.speedCur = nil
		hum.WalkSpeed = S.baseWalk or originalSpeed
	end
end

function F.speedStep(dt)
	if not State.Speed then S.speedCur = nil; return end
	if S.ghost then return end
	local hum = F.getHum()
	if not hum then return end
	local target = F.speedLimit()
	if CONFIG.SpeedJitter and CONFIG.SpeedMode ~= "Safe" then target += (S.jit or 0) end
	local cur = S.speedCur
	if cur == nil or math.abs(cur - target) > 80 then
		S.speedCur = hum.WalkSpeed
		cur = S.speedCur
	end
	local rate = tonumber(CONFIG.SpeedAccel) or 120
	local stepv = rate * dt
	local d = target - cur
	if math.abs(d) <= stepv then
		S.speedCur = target
	else
		S.speedCur = cur + (d > 0 and stepv or -stepv)
	end
	if math.abs(hum.WalkSpeed - S.speedCur) > 0.01 then hum.WalkSpeed = S.speedCur end
end

function F.flyLand()
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	local params = RaycastParams.new()
	params.FilterType = EXCLUDE
	params.IgnoreWater = true
	params.FilterDescendantsInstances = { char }
	local o, res = pcall(function() return Workspace:Raycast(hrp.Position, Vector3.new(0, -600, 0), params) end)
	if o and res then
		hrp.CFrame = CFrame.new(res.Position + Vector3.new(0, 3, 0))
		pcall(function() hrp.AssemblyLinearVelocity = Vector3.zero end)
	end
end

function F.stopFly(land)
	if S.flyBV then pcall(function() S.flyBV:Destroy() end) end
	S.flyBV, S.flyHum, S.flyHRP = nil, nil, nil
	local hum = F.getHum()
	if hum then pcall(function() hum.PlatformStand = false end) end
	if land and CONFIG.FlySafe and CONFIG.FlyMode == "Safe" then pcall(F.flyLand) end
end

function F.startFly()
	F.stopFly(false)
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp then return end
	hum.PlatformStand = true
	local bv = Instance.new("BodyVelocity")
	bv.Name = FLY_NAME
	bv.MaxForce = Vector3.new(4e4, 4e4, 4e4)
	bv.P = 2400
	bv.Velocity = Vector3.zero
	bv.Parent = hrp
	S.flyBV, S.flyHum, S.flyHRP = bv, hum, hrp
end

function F.enableFly()
	task.spawn(function()
		for _ = 1, 40 do
			if not State.Fly then return end
			local char = LocalPlayer.Character
			if char and char:FindFirstChild("HumanoidRootPart") then F.startFly(); return end
			task.wait(0.25)
		end
	end)
end

-- INMORTAL
S.immortalConns = {}
S.immortalHum = nil
S.immortalOrigBreak = nil
S.immHealT = 0

function F.healFull(hum)
	if not hum or not hum.Parent then return end
	local max = hum.MaxHealth
	if max and max > 0 and hum.Health < max then
		pcall(function() hum.Health = max end)
	end
end

function F.unbindImmortal()
	for _, c in ipairs(S.immortalConns) do pcall(function() c:Disconnect() end) end
	S.immortalConns = {}
	if S.immortalHum and S.immortalOrigBreak ~= nil then
		local h = S.immortalHum
		pcall(function() if h.Parent then h.BreakJointsOnDeath = S.immortalOrigBreak end end)
	end
	S.immortalHum = nil
	S.immortalOrigBreak = nil
end

function F.bindImmortal()
	local char = LocalPlayer.Character
	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then return end
	if S.immortalHum == hum and #S.immortalConns > 0 then return end
	F.unbindImmortal()
	S.immortalHum = hum
	pcall(function()
		S.immortalOrigBreak = hum.BreakJointsOnDeath
		hum.BreakJointsOnDeath = false
	end)
	local c = hum.HealthChanged:Connect(function(h)
		if not State.Immortal then return end
		if CONFIG.ImmortalMode == "Safe" then return end
		if h < hum.MaxHealth then pcall(function() hum.Health = hum.MaxHealth end) end
	end)
	S.immortalConns[#S.immortalConns + 1] = c
	F.healFull(hum)
end

function F.immortalStep()
	if not State.Immortal then return end
	local hum = F.getHum()
	if hum and hum ~= S.immortalHum then F.bindImmortal() end
	if not hum then return end
	S.immHealT = (S.immHealT or 0) + 1
	if S.immHealT < (CONFIG.ImmortalMode == "Safe" and 3 or 1) then return end
	S.immHealT = 0
	F.healFull(hum)
end

-- SPIN
function F.stopSpin()
	if S.spinAlign then pcall(function() S.spinAlign:Destroy() end) end
	if S.spinGyro then pcall(function() S.spinGyro:Destroy() end) end
	if S.spinAtt then pcall(function() S.spinAtt:Destroy() end) end
	if S.spinHum then pcall(function() S.spinHum.AutoRotate = true end) end
	S.spinAlign, S.spinGyro, S.spinAtt, S.spinHum, S.spinAngle = nil, nil, nil, nil, 0
end

function F.startSpin()
	F.stopSpin()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hum or not hrp then return end
	hum.AutoRotate = false
	local att = Instance.new("Attachment")
	att.Name = "FEKAS0SpinAtt"
	att.Parent = hrp
	S.spinAtt = att
	local okAO = pcall(function() return Instance.new("AlignOrientation") end)
	if okAO then
		local ao = Instance.new("AlignOrientation")
		ao.Name = SPIN_NAME
		ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
		ao.Attachment0 = att
		ao.RigidityEnabled = true
		ao.MaxTorque = 1e6
		ao.MaxAngularVelocity = math.huge
		ao.Parent = hrp
		S.spinAlign = ao
	else
		local bg = Instance.new("BodyGyro")
		bg.Name = SPIN_NAME
		bg.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
		bg.P = 30000
		bg.D = 1000
		bg.CFrame = hrp.CFrame
		bg.Parent = hrp
		S.spinGyro = bg
	end
	S.spinHum, S.spinAngle = hum, 0
end

function F.spinStep(dt)
	if not (State.Spin and S.spinHum) then return end
	if S.spinHum.AutoRotate then S.spinHum.AutoRotate = false end
	local spd = tonumber(CONFIG.SpinSpeed) or 180
	S.spinAngle = (S.spinAngle + math.rad(spd) * (dt or 1 / 60)) % (math.pi * 2)
	local goal = CFrame.Angles(0, S.spinAngle, 0)
	if S.spinAlign and S.spinAlign.Parent then
		S.spinAlign.CFrame = goal
	elseif S.spinGyro and S.spinGyro.Parent then
		S.spinGyro.CFrame = goal
	end
end

-- NO CLIP
S.noclipList = {}
S.noclipGround = nil
S.noclipTimer = 0

function F.noclipRestore()
	for part, orig in pairs(S.noclipList) do
		if part and part.Parent then
			pcall(function() part.CanCollide = orig end)
		end
	end
	S.noclipList = {}
	S.noclipGround = nil
end

function F.noclipStep(dt)
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	S.noclipTimer += dt
	local moving = hrp.AssemblyLinearVelocity.Magnitude > 0.8
	local interval = moving and 0.18 or 0.7
	if S.noclipTimer >= interval then
		S.noclipTimer = 0
		local params = S.noclipParams
		if not params then
			params = RaycastParams.new()
			params.FilterType = EXCLUDE
			params.IgnoreWater = true
			S.noclipParams = params
		end
		params.FilterDescendantsInstances = { char }
		local radius = math.clamp(tonumber(CONFIG.NoclipRadius) or 22, 8, 60)
		local near = {}
		local ok, parts = pcall(function()
			return Workspace:GetPartBoundsInRadius(hrp.Position, radius, params)
		end)
		if ok and parts then
			for _, p in ipairs(parts) do
				if p:IsA("BasePart") and p.CanCollide ~= nil then near[p] = true end
			end
		end
		for part, orig in pairs(S.noclipList) do
			if not part.Parent or not near[part] then
				if part.Parent then pcall(function() part.CanCollide = orig end) end
				S.noclipList[part] = nil
			end
		end
		for part in pairs(near) do
			if S.noclipList[part] == nil then S.noclipList[part] = part.CanCollide end
		end
	end
	local params = S.noclipParams
	if not params then return end
	local ground = nil
	local o, res = pcall(function()
		return Workspace:Raycast(hrp.Position, Vector3.new(0, -12, 0), params)
	end)
	if o and res then ground = res.Instance end
	S.noclipGround = ground
	for part in pairs(S.noclipList) do
		if part.Parent then
			local want = (part == ground)
			if part.CanCollide ~= want then pcall(function() part.CanCollide = want end) end
		end
	end
end

-- GHOST
function F.ghostPullNow()
	local g = S.ghost
	if not g or not S.ghostCam then return end
	local char = g.char
	if not char or not char.Parent then return end
	pcall(function()
		char:PivotTo(CFrame.new(S.ghostCam.Position - Vector3.new(0, 3, 0)))
	end)
	local hrp = char:FindFirstChild("HumanoidRootPart")
	if hrp then
		pcall(function()
			hrp.AssemblyLinearVelocity = Vector3.zero
			hrp.AssemblyAngularVelocity = Vector3.zero
		end)
	end
end

function F.ghostControls()
	local ps = LocalPlayer:FindFirstChild("PlayerScripts")
	local pm = ps and ps:FindFirstChild("PlayerModule")
	if not pm then return nil end
	local ok, c = pcall(function() return pm:GetControls() end)
	if ok and c then return c end
	return nil
end

function F.ghostOn()
	if S.ghost then return end
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local c = F.getCam()
	if not char or not hrp or not hum or not c then
		State.Ghost = false
		pcall(F.ghostRender)
		return
	end

	local controls = F.ghostControls()
	if controls then pcall(function() controls:Disable() end) end
	local savedWalk = hum.WalkSpeed
	local savedAutoRotate = hum.AutoRotate
	local savedPlatform = hum.PlatformStand
	pcall(function() hum.WalkSpeed = 0 end)
	pcall(function() hum.AutoRotate = false end)
	pcall(function() hum.PlatformStand = false end)

	local savedCamMode = S.camMode
	local savedMode = CONFIG.Mode
	local savedEngine = CONFIG.AimEngine
	local savedWalls = CONFIG.IgnoreWallsShots
	pcall(F.setCamMode, "silent", false)
	if CONFIG.GhostFar and CONFIG.GhostFarWalls then
		CONFIG.IgnoreWallsShots = true
		pcall(F.installSilentHooks)
	end

	local savedCamType = c.CameraType
	pcall(function() c.CameraType = Enum.CameraType.Scriptable end)

	local look = c.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.01 then flat = Vector3.new(0, 0, -1) end
	flat = flat.Unit
	local aimAt = hrp.Position + Vector3.new(0, 1.4, 0)
	local startPos = aimAt - flat * 7 + Vector3.new(0, 1.6, 0)
	local startCF = CFrame.lookAt(startPos, aimAt)
	S.ghostCam = startCF
	local sl = startCF.LookVector
	S.ghostYaw = math.deg(ATAN2(-sl.X, -sl.Z))
	S.ghostPitch = math.deg(math.asin(math.clamp(sl.Y, -1, 1)))
	S.ghostDragLast = nil
	pcall(function() c.CFrame = startCF end)

	local hl = Instance.new("Highlight")
	hl.FillColor = C.ACCENT
	hl.OutlineColor = C.ACCENT_L
	hl.FillTransparency = 0.5
	hl.OutlineTransparency = 0
	pcall(function() hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop end)
	hl.Adornee = char
	hl.Parent = screenGui

	S.ghost = {
		char = char, hum = hum, hrp = hrp, controls = controls,
		savedWalk = savedWalk, savedAutoRotate = savedAutoRotate, savedPlatform = savedPlatform,
		savedCamType = savedCamType,
		savedCamMode = savedCamMode, savedMode = savedMode, savedEngine = savedEngine,
		savedWalls = savedWalls,
		hl = hl, marker = {}, label = nil, pullT = 0,
	}
	if IS_MOBILE then
		U.flyUpBtn.Visible = true
		U.flyDownBtn.Visible = true
	end
end

function F.ghostOff()
	local g = S.ghost
	if not g then return end
	local camPos = S.ghostCam and S.ghostCam.Position
	S.ghost = nil
	S.ghostCam = nil
	S.ghostDragLast = nil

	if g.hl then pcall(function() g.hl:Destroy() end) end
	if g.label then pcall(function() g.label:Destroy() end) end
	for _, f in ipairs(g.marker) do pcall(function() f:Destroy() end) end

	local char = g.char
	if char and char.Parent then
		if CONFIG.GhostReturn and camPos then
			pcall(function()
				char:PivotTo(CFrame.new(camPos - Vector3.new(0, 3, 0)))
			end)
		end
		if g.hum and g.hum.Parent then
			pcall(function()
				g.hum.WalkSpeed = (State.Speed and F.speedLimit()) or g.savedWalk or S.baseWalk or 16
				g.hum.AutoRotate = g.savedAutoRotate
				g.hum.PlatformStand = g.savedPlatform
			end)
		end
		local hrp = char:FindFirstChild("HumanoidRootPart")
		if hrp then
			pcall(function()
				hrp.AssemblyLinearVelocity = Vector3.zero
				hrp.AssemblyAngularVelocity = Vector3.zero
			end)
		end
	end
	if g.controls then pcall(function() g.controls:Enable() end) end
	if g.savedWalls ~= nil then CONFIG.IgnoreWallsShots = g.savedWalls end

	local c = F.getCam()
	if c and g.savedCamType then
		pcall(function() c.CameraType = g.savedCamType end)
	end
	S.camMode = g.savedCamMode or "cframe"
	CONFIG.Mode = g.savedMode or "Vectored"
	CONFIG.AimEngine = g.savedEngine or "Camera"
	pcall(F.refreshModeUI)
	pcall(F.refreshUI)
	if IS_MOBILE and U.flyUpBtn and U.flyDownBtn then
		U.flyUpBtn.Visible = State.Fly
		U.flyDownBtn.Visible = State.Fly
	end
end

function F.ghostCamStep(dt)
	local g = S.ghost
	if not g or not S.ghostCam then return end
	local c = F.getCam()
	if not c then return end

	local rot = CFrame.fromEulerAnglesYXZ(math.rad(S.ghostPitch), math.rad(S.ghostYaw), 0)
	local pos = S.ghostCam.Position
	local dir = Vector3.zero
	local fwd, right = rot.LookVector, rot.RightVector

	if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += fwd end
	if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= fwd end
	if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += right end
	if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= right end
	if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.yAxis end
	if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.yAxis end
	if IS_MOBILE then
		if S.flyUp then dir += fwd end
		if S.flyDown then dir -= fwd end
	end

	local speed = tonumber(CONFIG.GhostSpeed) or 18
	if dir.Magnitude > 0.001 then
		pos += dir.Unit * speed * dt
	end
	S.ghostCam = CFrame.new(pos) * rot
	pcall(function() c.CFrame = S.ghostCam end)

	local hrp = g.hrp
	if hrp and hrp.Parent then
		local dist = (hrp.Position - pos).Magnitude
		local pull = tonumber(CONFIG.GhostPull) or 90
		g.pullT += dt
		if dist > pull and g.pullT > 0.12 then
			g.pullT = 0
			F.ghostPullNow()
		end
		if U.ghostDist then
			U.ghostDist.Text = string.format("%dm", math.floor(dist + 0.5))
			U.ghostDist.TextColor3 = dist > pull and C.RED or C.ACCENT_L
		end
	end
end

function F.ghostCamApply()
	local g = S.ghost
	if not g or not S.ghostCam then return end
	local c = F.getCam()
	if not c then return end
	if c.CameraType ~= Enum.CameraType.Scriptable then
		pcall(function() c.CameraType = Enum.CameraType.Scriptable end)
	end
	local cur = c.CFrame
	local want = S.ghostCam
	if (cur.Position - want.Position).Magnitude > 0.02
	or cur.LookVector:Dot(want.LookVector) < 0.9999 then
		pcall(function() c.CFrame = want end)
	end
end

pcall(function() RunService:UnbindFromRenderStep("FEKAS0GhostCam") end)
pcall(function() RunService:UnbindFromRenderStep(GHOST_STEP) end)
pcall(function()
	RunService:BindToRenderStep(GHOST_STEP, Enum.RenderPriority.Camera.Value + 2, function()
		if S.ghost then pcall(F.ghostCamApply) end
	end)
end)

function F.drawGhostMarker()
	local g = S.ghost
	if not g then return end
	local d = g.marker
	local idx = 0
	local function hide()
		for _, f in ipairs(d) do f.Visible = false end
		if g.label then g.label.Visible = false end
	end
	local char = g.char
	local c = F.getCam()
	if not CONFIG.GhostMarker or not char or not char.Parent or not c then hide(); return end

	local function seg(a, b)
		idx += 1
		local f = d[idx]
		if not f then f = F.newLine(); d[idx] = f end
		f.BackgroundColor3 = C.ACCENT
		f.BackgroundTransparency = 0
		f.Visible = true
		F.setLine(f, a, b, 1)
	end

	local box = F.bodyBox(char)
	if box then
		local minX, minY, maxX, maxY = box
		seg(Vector2.new(minX, minY), Vector2.new(maxX, minY))
		seg(Vector2.new(minX, maxY), Vector2.new(maxX, maxY))
		seg(Vector2.new(minX, minY), Vector2.new(minX, maxY))
		seg(Vector2.new(maxX, minY), Vector2.new(maxX, maxY))
		if not g.label then
			local l = F.newLabel(90, 14, 0.5, 1, 12)
			l.Parent = espFolder
			g.label = l
		end
		g.label.Visible = true
		g.label.Text = "GHOST"
		g.label.TextColor3 = C.ACCENT_L
		g.label.TextTransparency = 0
		g.label.TextStrokeTransparency = 0.4
		g.label.Position = UDim2.fromOffset(math.floor((minX + maxX) * 0.5 + 0.5), math.floor(minY - 4))
	end

	if CONFIG.GhostMarkerSkel then
		local maxLen = math.max(SCREEN_SIZE.X, SCREEN_SIZE.Y) * 0.85
		for _, b in ipairs(F.getBonesCached(char)) do
			local p0, p1 = b[1], b[2]
			if p0.Parent and p1.Parent then
				local sa = F.worldToScreen(p0.Position)
				local sb = F.worldToScreen(p1.Position)
				if sa and sb and (sa - sb).Magnitude < maxLen then
					seg(sa, sb)
				end
			end
		end
	end

	for i = idx + 1, #d do d[i].Visible = false end
	if not box and g.label then g.label.Visible = false end
end

function F.setGhost(v)
	if State.Ghost == v then
		pcall(F.ghostRender)
		return
	end
	State.Ghost = v
	if v then pcall(F.ghostOn) else pcall(F.ghostOff) end
	pcall(F.ghostRender)
end

-- ================= OPTIMIZER =================
S.OPT_LEVELS = { "Soft", "Medium", "Max" }
S.opt = {
	on = false, light = nil, effects = nil, atm = nil, terrain = nil,
	sky = nil, tech = nil, far = nil,
	parts = setmetatable({}, { __mode = "k" }),
	sweeping = false, queue = {}, conn = nil,
}
S.OPT_SKIP_MAT = { ForceField = true, Glass = true, Neon = true, Water = true }
S.OPT_KEEP_MAT_MAX = { Neon = true }
S.OPT_SMALL = 0.7
S.OPT_GRAY = Color3.fromRGB(165, 165, 165)

function F.optLevel()
	local l = CONFIG.OptLevel
	for _, v in ipairs(S.OPT_LEVELS) do if v == l then return l end end
	return "Medium"
end

function F.optProcess(d)
	if not S.opt.on or not d or S.opt.parts[d] then return end
	local lvl = F.optLevel()
	local mid = (lvl ~= "Soft")
	local maxed = (lvl == "Max")
	local rec = {}
	local function hideTrp()
		if rec.trp == nil then rec.trp = d.Transparency end
		pcall(function() d.Transparency = 1 end)
	end
	if d:IsA("BasePart") then
		if d.CastShadow then
			rec.cs = true
			pcall(function() d.CastShadow = false end)
		end
		if mid then
			if not d:IsA("Terrain") and not S.OPT_SKIP_MAT[d.Material.Name] then
				rec.mat = d.Material
				pcall(function() d.Material = Enum.Material.Plastic end)
			end
			if d:IsA("MeshPart") and d.RenderFidelity ~= Enum.RenderFidelity.Performance then
				rec.rf = d.RenderFidelity
				pcall(function() d.RenderFidelity = Enum.RenderFidelity.Performance end)
			end
			if d.Transparency > 0 and d.Transparency < 1 and d.Transparency >= 0.94 then
				hideTrp()
			end
		end
		if maxed then
			if d:IsA("MeshPart") and d.TextureID ~= "" then
				rec.tex = d.TextureID
				pcall(function() d.TextureID = "" end)
			end
			if d.Reflectance > 0 then
				rec.ref = d.Reflectance
				pcall(function() d.Reflectance = 0 end)
			end
			if d:IsA("MeshPart") and d.DoubleSided then
				rec.ds = true
				pcall(function() d.DoubleSided = false end)
			end
			if not S.OPT_KEEP_MAT_MAX[d.Material.Name] and d.Material ~= Enum.Material.Plastic then
				rec.mat = rec.mat or d.Material
				pcall(function() d.Material = Enum.Material.SmoothPlastic end)
			end
			if (d:IsA("MeshPart") or d:IsA("UnionOperation") or d:IsA("PartOperation"))
			and d.CollisionFidelity ~= Enum.CollisionFidelity.Box then
				rec.colf = d.CollisionFidelity
				pcall(function() d.CollisionFidelity = Enum.CollisionFidelity.Box end)
			end
			local gear = d:FindFirstAncestorOfClass("Accessory") or d:FindFirstAncestorOfClass("Tool")
			if gear then
				if rec.mat == nil then rec.mat = d.Material end
				rec.col = d.Color
				pcall(function()
					d.Material = Enum.Material.SmoothPlastic
					d.Color = S.OPT_GRAY
				end)
			else
				if CONFIG.OptHideSmall and not d:IsA("Terrain") and rec.trp == nil then
					local sz = d.Size
					if math.max(sz.X, math.max(sz.Y, sz.Z)) <= S.OPT_SMALL then hideTrp() end
				end
			end
		end
	else
		if d:IsA("ParticleEmitter") or d:IsA("Trail") or d:IsA("Beam")
			or d:IsA("Smoke") or d:IsA("Fire") or d:IsA("Sparkles") then
			if mid and d.Enabled then
				rec.en = true
				pcall(function() d.Enabled = false end)
			end
		elseif d:IsA("Decal") or d:IsA("Texture") then
			if mid and d.Transparency < 1 then
				rec.trp = d.Transparency
				pcall(function() d.Transparency = 1 end)
			end
		elseif d:IsA("SpecialMesh") then
			if mid and d.TextureId ~= "" then
				rec.smtex = d.TextureId
				pcall(function() d.TextureId = "" end)
			end
		elseif d:IsA("BillboardGui") or d:IsA("SurfaceGui") or d:IsA("Highlight")
			or d:IsA("ViewportFrame") or d:IsA("Light") then
			if maxed and d.Enabled then
				rec.en = true
				pcall(function() d.Enabled = false end)
			end
		end
	end
	S.opt.parts[d] = rec
end

function F.optimizerDrain(budget)
	if not S.opt.on then return end
	local q = S.opt.queue
	if #q == 0 then return end
	local n, lim = 0, (budget or 300)
	while #q > 0 and n < lim do
		local d = q[#q]
		q[#q] = nil
		if d and d.Parent then F.optProcess(d) end
		n += 1
	end
end

function F.optimizerSweep()
	if S.opt.sweeping or not S.opt.on then return end
	S.opt.sweeping = true
	local ok, err = pcall(function()
		local list = Workspace:GetDescendants()
		local n = 0
		for _, d in ipairs(list) do
			if not S.opt.on then break end
			F.optProcess(d)
			n += 1
			if n >= 300 then n = 0; task.wait() end
		end
		F.optimizerDrain(1500)
	end)
	S.opt.sweeping = false
	if not ok then warn("[FEKAS0] optimizer: " .. tostring(err)) end
end

function F.optimizerOn()
	if S.opt.on then return end
	S.opt.on = true
	S.opt.parts = setmetatable({}, { __mode = "k" })
	S.opt.queue = {}
	local lvl = F.optLevel()
	local mid = (lvl ~= "Soft")
	local maxed = (lvl == "Max")
	S.opt.light = {}
	local function setLight(prop, val)
		local o, cur = pcall(function() return Lighting[prop] end)
		if o then
			if S.opt.light[prop] == nil then S.opt.light[prop] = cur end
			pcall(function() Lighting[prop] = val end)
		end
	end
	setLight("GlobalShadows", false)
	setLight("ShadowSoftness", 0)
	setLight("FogEnd", CONFIG.OptFogEnd)
	if mid then
		setLight("EnvironmentDiffuseScale", 0)
		setLight("EnvironmentSpecularScale", 0)
		setLight("FogStart", math.min(90, CONFIG.OptFogEnd * 0.3))
	end
	if maxed then
		setLight("Brightness", 1.25)
		setLight("Ambient", Color3.fromRGB(115, 115, 115))
		setLight("OutdoorAmbient", Color3.fromRGB(115, 115, 115))
		setLight("ColorShift_Top", Color3.new(0, 0, 0))
		setLight("ColorShift_Bottom", Color3.new(0, 0, 0))
		setLight("ExposureCompensation", 0)
		setLight("FogEnd", math.min(CONFIG.OptFogEnd, 380))
	end
	if mid then
		S.opt.effects = {}
		for _, e in ipairs(Lighting:GetChildren()) do
			if e:IsA("PostEffect") and e.Enabled then
				S.opt.effects[e] = true
				pcall(function() e.Enabled = false end)
			end
		end
		local atm = Lighting:FindFirstChildOfClass("Atmosphere")
		if atm then
			S.opt.atm = { obj = atm, Density = atm.Density, Haze = atm.Haze, Glare = atm.Glare }
			pcall(function()
				atm.Density = 0; atm.Haze = 0; atm.Glare = 0
			end)
		end
		local t = Workspace:FindFirstChildOfClass("Terrain")
		if t then
			S.opt.terrain = {
				obj = t, deco = t.Decoration, wave = t.WaterWaveSize,
				refl = t.WaterReflectance, wtr = t.WaterTransparency,
			}
			pcall(function()
				t.Decoration = false
				t.WaterWaveSize = 0
				t.WaterReflectance = 0
				t.WaterTransparency = 1
			end)
		end
	end
	if maxed then
		local sky = Lighting:FindFirstChildOfClass("Sky")
		if sky then
			S.opt.sky = { obj = sky, stars = sky.StarCount, bodies = sky.CelestialBodiesShown }
			pcall(function()
				sky.StarCount = 0
				sky.CelestialBodiesShown = false
			end)
		end
		if typeof(sethiddenproperty) == "function" then
			local o, cur = pcall(function() return Lighting.Technology end)
			if o and cur then
				S.opt.tech = cur
				pcall(sethiddenproperty, Lighting, "Technology", Enum.Technology.Voxel)
			end
			local cam = F.getCam()
			if cam then
				local o2, cur2 = pcall(function() return cam.FarPlaneZ end)
				if o2 and typeof(cur2) == "number" and cur2 > 0 then
					S.opt.far = cur2
					pcall(sethiddenproperty, cam, "FarPlaneZ", math.max(350, math.min(cur2, CONFIG.OptFogEnd * 1.6)))
				end
			end
		end
	end
	if not S.opt.conn then
		S.opt.conn = Workspace.DescendantAdded:Connect(function(d)
			if not S.opt.on then return end
			local q = S.opt.queue
			if #q < 8000 then q[#q + 1] = d end
		end)
	end
	task.spawn(function() pcall(F.optimizerSweep) end)
	F.notify("Optimizer ON (" .. lvl .. ")")
end

function F.optimizerOff()
	local wasOn = S.opt.on
	S.opt.on = false
	S.opt.queue = {}
	if S.opt.conn then
		pcall(function() S.opt.conn:Disconnect() end)
		S.opt.conn = nil
	end
	if S.opt.sky then
		local s = S.opt.sky
		if s.obj and s.obj.Parent then
			pcall(function()
				s.obj.StarCount = s.stars
				s.obj.CelestialBodiesShown = s.bodies
			end)
		end
		S.opt.sky = nil
	end
	if S.opt.tech and typeof(sethiddenproperty) == "function" then
		pcall(sethiddenproperty, Lighting, "Technology", S.opt.tech)
		S.opt.tech = nil
	end
	if S.opt.far and typeof(sethiddenproperty) == "function" then
		local cam = F.getCam()
		if cam then pcall(sethiddenproperty, cam, "FarPlaneZ", S.opt.far) end
		S.opt.far = nil
	end
	if S.opt.terrain then
		local t = S.opt.terrain
		if t.obj and t.obj.Parent then
			pcall(function()
				t.obj.Decoration = t.deco
				t.obj.WaterWaveSize = t.wave
				t.obj.WaterReflectance = t.refl
				t.obj.WaterTransparency = t.wtr
			end)
		end
		S.opt.terrain = nil
	end
	if S.opt.light then
		for prop, val in pairs(S.opt.light) do
			pcall(function() Lighting[prop] = val end)
		end
		S.opt.light = nil
	end
	if S.opt.effects then
		for e, v in pairs(S.opt.effects) do
			if e.Parent then pcall(function() e.Enabled = v end) end
		end
		S.opt.effects = nil
	end
	if S.opt.atm then
		local a = S.opt.atm
		if a.obj.Parent then
			pcall(function()
				a.obj.Density = a.Density
				a.obj.Haze = a.Haze
				a.obj.Glare = a.Glare
			end)
		end
		S.opt.atm = nil
	end
	for obj, s in pairs(S.opt.parts) do
		if obj.Parent then
			if s.cs ~= nil then pcall(function() obj.CastShadow = s.cs end) end
			if s.mat ~= nil then pcall(function() obj.Material = s.mat end) end
			if s.rf ~= nil then pcall(function() obj.RenderFidelity = s.rf end) end
			if s.tex ~= nil then pcall(function() obj.TextureID = s.tex end) end
			if s.smtex ~= nil then pcall(function() obj.TextureId = s.smtex end) end
			if s.ref ~= nil then pcall(function() obj.Reflectance = s.ref end) end
			if s.en ~= nil then pcall(function() obj.Enabled = s.en end) end
			if s.trp ~= nil then pcall(function() obj.Transparency = s.trp end) end
			if s.col ~= nil then pcall(function() obj.Color = s.col end) end
			if s.ds ~= nil then pcall(function() obj.DoubleSided = s.ds end) end
			if s.colf ~= nil then pcall(function() obj.CollisionFidelity = s.colf end) end
		end
	end
	S.opt.parts = setmetatable({}, { __mode = "k" })
	S.opt.sweeping = false
	S.charPartsCache = setmetatable({}, { __mode = "k" })
	if wasOn then F.notify("Optimizer OFF") end
end

-- HIGH FPS
S.hf = { on = false, saved = {}, t = 0, sweepT = 0, conn = nil, light = nil, terrain = nil, quality = nil, cap = nil }
S.HF_HIDE = {
	ParticleEmitter = true, Trail = true, Beam = true, Smoke = true,
	Fire = true, Sparkles = true,
}

function F.hfRadius()
	return math.clamp(tonumber(CONFIG.HighFpsRadius) or 120, 40, 500)
end

function F.hfPos(d)
	if d:IsA("BasePart") then return d.Position end
	local p = d.Parent
	if p and p:IsA("BasePart") then return p.Position end
	return nil
end

function F.hfMark(d)
	if not S.hf.on or not d or S.hf.saved[d] then return end
	if d:IsA("Terrain") then return end
	local rec = {}
	if d:IsA("BasePart") then
		if d.CastShadow then
			rec.shadow = true
			pcall(function() d.CastShadow = false end)
		end
		if d:IsA("MeshPart") and d.RenderFidelity ~= Enum.RenderFidelity.Performance then
			rec.rf = d.RenderFidelity
			pcall(function() d.RenderFidelity = Enum.RenderFidelity.Performance end)
		end
	elseif S.HF_HIDE[d.ClassName] then
		if d.Enabled then
			rec.en = true
			pcall(function() d.Enabled = false end)
		end
	elseif d:IsA("Decal") or d:IsA("Texture") then
		if d.Transparency < 1 then
			rec.trp = d.Transparency
			pcall(function() d.Transparency = 1 end)
		end
	elseif d:IsA("Light") then
		if d.Enabled then
			rec.en = true
			pcall(function() d.Enabled = false end)
		end
	else
		return
	end
	S.hf.saved[d] = rec
end

function F.hfUnmark(d)
	local rec = S.hf.saved[d]
	if not rec then return end
	S.hf.saved[d] = nil
	if not d.Parent then return end
	if rec.shadow then pcall(function() d.CastShadow = true end) end
	if rec.rf then pcall(function() d.RenderFidelity = rec.rf end) end
	if rec.en then pcall(function() d.Enabled = true end) end
	if rec.trp then pcall(function() d.Transparency = rec.trp end) end
end

function F.hfSweep()
	if not S.hf.on then return end
	local cam = F.getCam()
	if not cam then return end
	local origin = cam.CFrame.Position
	local rad = F.hfRadius()
	local ok, list = pcall(function() return Workspace:GetDescendants() end)
	if not ok or not list then return end
	local n = 0
	for _, d in ipairs(list) do
		if not S.hf.on then return end
		if not S.hf.saved[d] then
			local pos = F.hfPos(d)
			if pos and (pos - origin).Magnitude > rad then pcall(F.hfMark, d) end
		end
		n += 1
		if n >= 400 then n = 0; task.wait() end
	end
end

function F.hfStep(dt)
	if not S.hf.on then return end
	local cam = F.getCam()
	if not cam then return end
	S.hf.t += dt
	S.hf.sweepT += dt
	if S.hf.t >= 0.8 then
		S.hf.t = 0
		local origin = cam.CFrame.Position
		local rad = F.hfRadius()
		local n = 0
		for d in pairs(S.hf.saved) do
			if not d.Parent then
				S.hf.saved[d] = nil
			else
				local pos = F.hfPos(d)
				if pos and (pos - origin).Magnitude <= rad then F.hfUnmark(d) end
			end
			n += 1
			if n >= 250 then break end
		end
	end
	if S.hf.sweepT >= 8 then
		S.hf.sweepT = 0
		task.spawn(function() pcall(F.hfSweep) end)
	end
end

function F.highFpsOn()
	if S.hf.on then return end
	S.hf.on = true
	S.hf.saved = {}
	S.hf.t, S.hf.sweepT = 0, 0

	S.hf.cap = F.fpsGet() or 60
	pcall(F.fpsSet, math.clamp(tonumber(CONFIG.HighFpsCap) or 240, 60, 1000))

	local ugs = getUGS()
	if ugs and Enum.SavedQualitySetting then
		local o, cur = pcall(function() return ugs.SavedQualityLevel end)
		if o then
			S.hf.quality = cur
			pcall(function() ugs.SavedQualityLevel = Enum.SavedQualitySetting.QualityLevelMax end)
		end
	end

	S.hf.light = {}
	local function setL(prop, val)
		local o, cur = pcall(function() return Lighting[prop] end)
		if o then
			if S.hf.light[prop] == nil then S.hf.light[prop] = cur end
			pcall(function() Lighting[prop] = val end)
		end
	end
	setL("ShadowSoftness", 0)
	setL("EnvironmentDiffuseScale", 0)
	setL("EnvironmentSpecularScale", 0)

	local t = Workspace:FindFirstChildOfClass("Terrain")
	if t then
		S.hf.terrain = { obj = t, deco = t.Decoration, wave = t.WaterWaveSize }
		pcall(function()
			t.Decoration = false
			t.WaterWaveSize = 0
		end)
	end

	if not S.hf.conn then
		S.hf.conn = Workspace.DescendantAdded:Connect(function(d)
			if not S.hf.on then return end
			local cam = F.getCam()
			if not cam then return end
			local pos = F.hfPos(d)
			if pos and (pos - cam.CFrame.Position).Magnitude > F.hfRadius() then
				task.defer(function() if S.hf.on then pcall(F.hfMark, d) end end)
			end
		end)
	end

	task.spawn(function() pcall(F.hfSweep) end)
	F.notify("High FPS ON")
end

function F.highFpsOff()
	if not S.hf.on then return end
	S.hf.on = false
	if S.hf.conn then
		pcall(function() S.hf.conn:Disconnect() end)
		S.hf.conn = nil
	end
	for d in pairs(S.hf.saved) do
		if d.Parent then F.hfUnmark(d) end
	end
	S.hf.saved = {}
	if S.hf.light then
		for p, v in pairs(S.hf.light) do pcall(function() Lighting[p] = v end) end
		S.hf.light = nil
	end
	if S.hf.terrain then
		local t = S.hf.terrain
		if t.obj and t.obj.Parent then
			pcall(function()
				t.obj.Decoration = t.deco
				t.obj.WaterWaveSize = t.wave
			end)
		end
		S.hf.terrain = nil
	end
	if S.hf.quality then
		local ugs = getUGS()
		if ugs then pcall(function() ugs.SavedQualityLevel = S.hf.quality end) end
		S.hf.quality = nil
	end
	if S.hf.cap then pcall(F.fpsSet, S.hf.cap) end
	S.hf.cap = nil
	F.notify("High FPS OFF")
end

-- NIGHT SKY
S.night = { on = false, sky = nil, skySaved = nil, skyCreated = false, savedLight = nil }
S.NIGHT_TEXTURES = {
	SkyboxBk = "rbxassetid://159454299", SkyboxDn = "rbxassetid://159454296",
	SkyboxFt = "rbxassetid://159454293", SkyboxLf = "rbxassetid://159454286",
	SkyboxRt = "rbxassetid://159454300", SkyboxUp = "rbxassetid://159454288",
}
S.NIGHT_SKY = { StarCount = CONFIG.NightStars, SunAngularSize = 0, MoonAngularSize = 14, CelestialBodiesShown = false }
S.NIGHT_LIGHT = {
	ClockTime = 0, Brightness = 1,
	Ambient = Color3.fromRGB(22, 22, 32), OutdoorAmbient = Color3.fromRGB(22, 22, 32),
	ColorShift_Top = Color3.fromRGB(24, 28, 44), ColorShift_Bottom = Color3.fromRGB(10, 10, 18),
	FogColor = Color3.fromRGB(14, 16, 26),
}

function F.nightLightApply()
	if not S.night.savedLight then return end
	for prop in pairs(S.night.savedLight) do
		local val = CONFIG.NightDarken and S.NIGHT_LIGHT[prop] or S.night.savedLight[prop]
		if val ~= nil then pcall(function() Lighting[prop] = val end) end
	end
end

function F.nightApply()
	if not S.night.on then return end
	local sky = S.night.sky
	if not sky or not sky.Parent then return end
	for prop, val in pairs(S.NIGHT_TEXTURES) do
		pcall(function() if sky[prop] ~= val then sky[prop] = val end end)
	end
	for prop, val in pairs(S.NIGHT_SKY) do
		pcall(function() if sky[prop] ~= val then sky[prop] = val end end)
	end
	if CONFIG.NightDarken then F.nightLightApply() end
end

function F.nightOn()
	if S.night.on then return end
	S.night.on = true
	local sky = Lighting:FindFirstChildOfClass("Sky")
	if sky then
		S.night.sky = sky
		S.night.skyCreated = false
	else
		local s = Instance.new("Sky")
		s.Name = "FEKAS0NightSky"
		s.SkyboxBk = S.NIGHT_TEXTURES.SkyboxBk
		s.SkyboxDn = S.NIGHT_TEXTURES.SkyboxDn
		s.SkyboxFt = S.NIGHT_TEXTURES.SkyboxFt
		s.SkyboxLf = S.NIGHT_TEXTURES.SkyboxLf
		s.SkyboxRt = S.NIGHT_TEXTURES.SkyboxRt
		s.SkyboxUp = S.NIGHT_TEXTURES.SkyboxUp
		s.Parent = Lighting
		S.night.sky = s
		S.night.skyCreated = true
	end
	S.night.skySaved = {
		SkyboxBk = S.night.sky.SkyboxBk, SkyboxDn = S.night.sky.SkyboxDn,
		SkyboxFt = S.night.sky.SkyboxFt, SkyboxLf = S.night.sky.SkyboxLf,
		SkyboxRt = S.night.sky.SkyboxRt, SkyboxUp = S.night.sky.SkyboxUp,
		StarCount = S.night.sky.StarCount, SunAngularSize = S.night.sky.SunAngularSize,
		MoonAngularSize = S.night.sky.MoonAngularSize, CelestialBodiesShown = S.night.sky.CelestialBodiesShown,
	}
	S.night.savedLight = {}
	for prop in pairs(S.NIGHT_LIGHT) do
		local o, cur = pcall(function() return Lighting[prop] end)
		if o then S.night.savedLight[prop] = cur end
	end
	F.nightApply()
	F.notify("Night sky ON")
end

function F.nightOff()
	if not S.night.on then return end
	S.night.on = false
	if S.night.savedLight then
		for prop, val in pairs(S.night.savedLight) do
			if val ~= nil then pcall(function() Lighting[prop] = val end) end
		end
		S.night.savedLight = nil
	end
	local sky = S.night.sky
	if sky then
		if S.night.skyCreated then
			pcall(function() sky:Destroy() end)
		elseif sky.Parent and S.night.skySaved then
			local sv = S.night.skySaved
			pcall(function()
				sky.SkyboxBk = sv.SkyboxBk; sky.SkyboxDn = sv.SkyboxDn
				sky.SkyboxFt = sv.SkyboxFt; sky.SkyboxLf = sv.SkyboxLf
				sky.SkyboxRt = sv.SkyboxRt; sky.SkyboxUp = sv.SkyboxUp
				sky.StarCount = sv.StarCount; sky.SunAngularSize = sv.SunAngularSize
				sky.MoonAngularSize = sv.MoonAngularSize
				sky.CelestialBodiesShown = sv.CelestialBodiesShown
			end)
		end
	end
	S.night.sky, S.night.skySaved, S.night.skyCreated = nil, nil, false
	F.notify("Night sky OFF")
end

-- FPS UNLOCK
S.FPS_TARGET = 120
S.fpsU = { saved = nil, target = nil }

function F.fpsMethods()
	local list = {}
	if typeof(setfpscap) == "function" then list[#list + 1] = "setfpscap" end
	if typeof(syn) == "table" and typeof(syn.set_fps_cap) == "function" then list[#list + 1] = "syn" end
	if typeof(sethiddenproperty) == "function" then list[#list + 1] = "hidden" end
	if typeof(settings) == "function" then list[#list + 1] = "settings" end
	return list
end

function F.fpsTargets()
	local t = { RunService, game, Workspace }
	local ugs = getUGS()
	if ugs then t[#t + 1] = ugs end
	return t
end

function F.fpsSet(n)
	local ok = false
	if typeof(setfpscap) == "function" then
		if pcall(setfpscap, n) then ok = true end
	end
	if typeof(syn) == "table" and typeof(syn.set_fps_cap) == "function" then
		if pcall(syn.set_fps_cap, n) then ok = true end
	end
	if typeof(sethiddenproperty) == "function" then
		for _, t in ipairs(F.fpsTargets()) do
			if pcall(sethiddenproperty, t, "FrameRateCap", n) then ok = true end
			if pcall(sethiddenproperty, t, "FramerateCap", n) then ok = true end
		end
	end
	if typeof(settings) == "function" then
		pcall(function()
			local s = settings()
			if s and s.Rendering and s.Rendering.FramerateCap ~= nil then
				s.Rendering.FramerateCap = n
				ok = true
			end
		end)
	end
	return ok
end

function F.fpsGet()
	if typeof(getfpscap) == "function" then
		local o, v = pcall(getfpscap)
		if o and typeof(v) == "number" and v > 0 then return v end
	end
	if typeof(gethiddenproperty) == "function" then
		for _, t in ipairs(F.fpsTargets()) do
			local o, v = pcall(gethiddenproperty, t, "FrameRateCap")
			if o and typeof(v) == "number" and v > 0 then return v end
			local o2, v2 = pcall(gethiddenproperty, t, "FramerateCap")
			if o2 and typeof(v2) == "number" and v2 > 0 then return v2 end
		end
	end
	return nil
end

function F.fpsVerify()
	task.delay(1.6, function()
		if not State.FpsUnlock then return end
		local real = math.floor(T.fps + 0.5)
		if real < 62 then
			F.notify("Real FPS: " .. real .. " (device limited)", false)
		else
			F.notify("Real FPS: " .. real)
		end
	end)
end

function F.fpsUnlockOn()
	local methods = F.fpsMethods()
	if #methods == 0 then
		F.notify("FPS: no method found", false)
		return
	end
	if S.fpsU.saved == nil then S.fpsU.saved = F.fpsGet() or 60 end
	S.fpsU.target = S.FPS_TARGET
	F.fpsSet(S.FPS_TARGET)
	local back = F.fpsGet()
	F.notify("FPS: 120 unlocked" .. (back and (" [" .. tostring(back) .. "]") or ""))
	F.fpsVerify()
end

function F.fpsUnlockOff(quiet)
	if S.fpsU.saved then F.fpsSet(S.fpsU.saved) end
	S.fpsU.saved = nil
	S.fpsU.target = nil
	if not quiet then F.notify("FPS cap restored") end
end

local weaponMap = {}
local attrMap = {}

function F.eachTool(fn)
	local char = LocalPlayer.Character
	if char then
		for _, t in ipairs(char:GetChildren()) do
			if t:IsA("Tool") then pcall(fn, t) end
		end
	end
	local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
	if bp then
		for _, t in ipairs(bp:GetChildren()) do
			if t:IsA("Tool") then pcall(fn, t) end
		end
	end
end

S.RELOAD_WORDS = { "reload", "rechargetime", "recargar" }
S.FIRE_WORDS = {
	"firerate","rateoffire","firetime","shotdelay","firedelay","fireinterval","firecd",
	"cooldown","cadence","rpm","rate","delay","firingrate","attackrate","attackspeed",
	"firespeed","shotcooldown","firecooldown","firingspeed","cycletime",
}
S.AMMO_WORDS = {
	"currentammo","ammo","clip","magazine","bullets","rounds","mag",
	"ammocount","currentclip","bulletsleft","ammoleft","storedammo","roundsinmag",
}

function F.norm(s)
	return s:lower():gsub("[%s_%-%.]", "")
end

function F.kindOf(name)
	local n = F.norm(name)
	for _, w in ipairs(S.RELOAD_WORDS) do if n:find(w, 1, true) then return "reload" end end
	for _, w in ipairs(S.FIRE_WORDS) do if n:find(w, 1, true) then return "fire" end end
	for _, w in ipairs(S.AMMO_WORDS) do if n:find(w, 1, true) then return "ammo" end end
	return nil
end

function F.kindOfBool(name)
	local n = F.norm(name)
	if n:find("reload", 1, true) then return "reloadbool" end
	if n:find("canfire", 1, true) or n:find("canshoot", 1, true) or n:find("canattack", 1, true) then
		return "canfire"
	end
	return nil
end

function F.scanWeapon()
	local roots = {}
	local char = LocalPlayer.Character
	if char then roots[#roots + 1] = char end
	local bp = LocalPlayer:FindFirstChildOfClass("Backpack")
	if bp then roots[#roots + 1] = bp end
	for _, root in ipairs(roots) do
		local okD, descs = pcall(function() return root:GetDescendants() end)
		if okD and descs then
			for _, d in ipairs(descs) do
				if (d:IsA("NumberValue") or d:IsA("IntValue")) and typeof(d.Value) == "number" then
					local k = F.kindOf(d.Name)
					if k and not weaponMap[d] then
						weaponMap[d] = { orig = d.Value, kind = k }
					end
				elseif d:IsA("BoolValue") then
					local k = F.kindOfBool(d.Name)
					if k and not weaponMap[d] then
						weaponMap[d] = { orig = d.Value, kind = k }
					end
				end
				local okA, attrs = pcall(function() return d:GetAttributes() end)
				if okA and attrs then
					for name, val in pairs(attrs) do
						local key = d:GetFullName() .. "/" .. name
						if not attrMap[key] then
							if typeof(val) == "number" then
								local k = F.kindOf(name)
								if k then
									attrMap[key] = { obj = d, attr = name, orig = val, kind = k }
								end
							elseif typeof(val) == "boolean" then
								local k = F.kindOfBool(name)
								if k then
									attrMap[key] = { obj = d, attr = name, orig = val, kind = k }
								end
							end
						end
					end
				end
			end
		end
	end
end

function F.setVal(v, target)
	if v.Parent and v.Value ~= target then
		pcall(function() v.Value = target end)
	end
end

function F.setAttr(t, target)
	if t.obj.Parent then
		pcall(function()
			if t.obj:GetAttribute(t.attr) ~= target then t.obj:SetAttribute(t.attr, target) end
		end)
	end
end

function F.applyWeapon()
	local force = CONFIG.ForceStates
	for v, t in pairs(weaponMap) do
		if v.Parent then
			if t.kind == "fire" and State.FastFire then
				F.setVal(v, CONFIG.FastFireRate)
			elseif t.kind == "reload" and State.NoReload then
				F.setVal(v, CONFIG.ReloadRate)
			elseif t.kind == "ammo" and State.NoReload and v.Value < CONFIG.MaxAmmo then
				F.setVal(v, CONFIG.MaxAmmo)
			elseif t.kind == "reloadbool" and State.NoReload and force then
				if v.Value then pcall(function() v.Value = false end) end
			elseif t.kind == "canfire" and (State.FastFire or State.NoReload) and force then
				if not v.Value then pcall(function() v.Value = true end) end
			end
		else
			weaponMap[v] = nil
		end
	end
	for key, t in pairs(attrMap) do
		if t.obj.Parent then
			if t.kind == "fire" and State.FastFire then
				F.setAttr(t, CONFIG.FastFireRate)
			elseif t.kind == "reload" and State.NoReload then
				F.setAttr(t, CONFIG.ReloadRate)
			elseif t.kind == "ammo" and State.NoReload then
				local cur = t.obj:GetAttribute(t.attr)
				if typeof(cur) == "number" and cur < CONFIG.MaxAmmo then F.setAttr(t, CONFIG.MaxAmmo) end
			elseif t.kind == "reloadbool" and State.NoReload and force then
				if t.obj:GetAttribute(t.attr) then F.setAttr(t, false) end
			elseif t.kind == "canfire" and (State.FastFire or State.NoReload) and force then
				if not t.obj:GetAttribute(t.attr) then F.setAttr(t, true) end
			end
		else
			attrMap[key] = nil
		end
	end
	if State.FastFire or State.NoReload then
		F.eachTool(function(tool)
			if not tool.Enabled then pcall(function() tool.Enabled = true end) end
		end)
	end
end

function F.restoreWeapon(kind)
	local rem = {}
	for v, t in pairs(weaponMap) do
		if t.kind == kind then
			if v.Parent then pcall(function() v.Value = t.orig end) end
			rem[#rem + 1] = v
		end
	end
	for _, v in ipairs(rem) do weaponMap[v] = nil end
	local remA = {}
	for key, t in pairs(attrMap) do
		if t.kind == kind then
			if t.obj.Parent then pcall(function() t.obj:SetAttribute(t.attr, t.orig) end) end
			remA[#remA + 1] = key
		end
	end
	for _, key in ipairs(remA) do attrMap[key] = nil end
end

function F.bindAnimator()
	local char = LocalPlayer.Character
	if not char then return end
	local animator = char:FindFirstChildOfClass("Animator")
	if not animator then return end
	if S.animBound == animator then return end
	S.animBound = animator
	F.bind(animator.AnimationPlayed, function(track)
		if not State.NoReload then return end
		local okA, anim = pcall(function() return track.Animation end)
		local nm = (okA and anim and anim.Name or ""):lower()
		if nm:find("reload", 1, true) or nm:find("recarga", 1, true)
		or nm:find("charge", 1, true) or nm:find("rechamber", 1, true) then
			pcall(function() track:AdjustSpeed(20) end)
		end
	end)
end

function F.reloadAnimStep()
	local char = LocalPlayer.Character
	if not char then return end
	local animator = char:FindFirstChildOfClass("Animator")
	if not animator then return end
	local okT, tracks = pcall(function() return animator:GetPlayingAnimationTracks() end)
	if not okT or not tracks then return end
	for _, tr in ipairs(tracks) do
		local okA, anim = pcall(function() return tr.Animation end)
		local nm = (okA and anim and anim.Name or ""):lower()
		if nm:find("reload", 1, true) or nm:find("recarga", 1, true) or nm:find("charge", 1, true) then
			pcall(function() if tr.Speed < 15 then tr:AdjustSpeed(20) end end)
		end
	end
end

F.bind(LocalPlayer.CharacterAdded, function(c)
	if S.ghost then pcall(F.ghostOff) end
	task.wait(0.6)
	if c then
		S.charPartsCache[c] = nil
		S.bonesCache[c] = nil
		S.hpCache[c] = nil
	end
	pcall(F.updateFilter)
	pcall(F.bindAnimator)
	pcall(F.scanToolsFire)
	pcall(F.recomputeDisc)
	pcall(F.captureBaseline)
	if State.Speed then F.applySpeed(true) end
	if State.Fly then F.startFly() end
	if State.Spin then F.startSpin() end
	if State.Immortal then pcall(F.bindImmortal) end
	if State.FastFire or State.NoReload then pcall(F.scanWeapon) end
	if State.Ghost then
		task.delay(1, function() if State.Ghost then pcall(F.ghostOn) end end)
	end
	if CONFIG.FlySafe and not State.Fly then
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		if hum then hum.PlatformStand = false end
	end
end)

F.bind(LocalPlayer.ChildAdded, function(c)
	pcall(F.bindToolFire, c)
	if State.FastFire or State.NoReload then
		task.delay(0.3, function() pcall(F.scanWeapon) end)
	end
end)

F.bind(RunService.Heartbeat, function(dt)
	pcall(F.speedStep, dt)
end)

-- ==================== UI ====================
L.BTN_H = IS_MOBILE and 54 or 50
L.SIDEBAR_W = IS_MOBILE and 210 or 300
L.TOPBAR_H = IS_MOBILE and 54 or 50
L.TITLE_H = IS_MOBILE and 70 or 74
L.SEC_H = IS_MOBILE and 34 or 36
L.SLIDER_H = IS_MOBILE and 70 or 66
L.MENU_W = IS_MOBILE and 860 or 1780
L.COL_GAP = 40
L.ROWS = 10
L.contentH = L.ROWS * L.BTN_H
L.menuH = L.TOPBAR_H + L.TITLE_H + L.contentH

S.menuBase = Vector2.new(14, 14 + TOPBAR)
S.anim = { active = false, dir = 1, t = 0, dur = 0.46, s = 0.62, stretch = 0, prev = 0.62, from = 0.62 }

function F.applyMenuTransform()
	local a = S.anim
	local s = a.s or 1
	local st = a.stretch or 0
	local sx = s * (1 - st * 0.7)
	local sy = s * (1 + st)
	local w = math.max(24, L.MENU_W * sx)
	local h = math.max(24, L.menuH * sy)
	U.main.Size = UDim2.fromOffset(math.floor(w + 0.5), math.floor(h + 0.5))
	local ox = (L.MENU_W - w) * 0.5
	local oy = (L.menuH - h) * 0.5
	U.main.Position = UDim2.fromOffset(
		math.floor(S.menuBase.X + ox + 0.5),
		math.floor(S.menuBase.Y + oy + 0.5)
	)
end

function F.animStep(dt)
	local a = S.anim
	if not a.active then return end
	dt = dt or 1 / 60
	a.t = a.t + dt / a.dur
	local t = math.clamp(a.t, 0, 1)
	local s
	if a.dir > 0 then
		s = a.from + (1 - a.from) * F.easeOutBack(t)
	else
		s = a.from + (0.62 - a.from) * F.easeInBack(t)
	end
	local vel = (s - a.prev) / math.max(dt, 1e-4)
	a.prev = s
	a.s = s
	a.stretch = math.clamp(vel * 0.05, -0.15, 0.15)
	F.applyMenuTransform()
	local fade = math.min(1, t * 1.7)
	if a.dir > 0 then
		U.main.BackgroundTransparency = 0.04 + 0.96 * (1 - fade)
	else
		U.main.BackgroundTransparency = 0.04 + 0.96 * fade
	end
	if U.mainCorner then
		U.mainCorner.CornerRadius = UDim.new(0, 18 + 26 * (1 - math.min(1, t * 1.5)))
	end
	if a.t >= 1 then
		a.active = false
		a.stretch = 0
		if a.dir > 0 then
			a.s = 1
			U.main.BackgroundTransparency = 0.04
			if U.mainCorner then U.mainCorner.CornerRadius = UDim.new(0, 18) end
		else
			a.s = 0.62
			U.main.BackgroundTransparency = 1
		end
		F.applyMenuTransform()
	end
end

function F.menuRipple(count)
	if not U.main.Visible then return end
	local center = U.main.AbsolutePosition + U.main.AbsoluteSize * 0.5
	local goal = math.max(U.main.AbsoluteSize.X, U.main.AbsoluteSize.Y)
	for i = 1, (count or 2) do
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.fromOffset(center.X, center.Y)
		f.Size = UDim2.fromOffset(24, 24)
		f.BackgroundColor3 = C.ACCENT
		f.BackgroundTransparency = 0.72
		f.BorderSizePixel = 0
		f.ZIndex = 4
		f.Parent = root
		F.rounded(f, 9999)
		local st = Instance.new("UIStroke")
		st.Color = C.ACCENT_L
		st.Thickness = 1.2
		st.Transparency = 0.35
		st.Parent = f
		local size = goal * (1.25 + i * 0.16)
		task.delay((i - 1) * 0.07, function()
			if not f.Parent then return end
			F.tween(f, { Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1 }, 0.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			F.tween(st, { Transparency = 1 }, 0.6, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			task.delay(0.65, function() if f.Parent then f:Destroy() end end)
		end)
	end
end

function F.staggerIn()
	local page = U.pages[U.currentTab]
	if not page then return end
	local i = 0
	for _, col in ipairs({ page.left, page.right }) do
		if col then
			for _, ch in ipairs(col:GetChildren()) do
				if ch:IsA("GuiObject") then
					i += 1
					local labs = {}
					for _, d in ipairs(ch:GetDescendants()) do
						if d:IsA("TextLabel") then labs[#labs + 1] = d end
					end
					for _, d in ipairs(labs) do d.TextTransparency = 1 end
					task.delay(0.03 + i * 0.014, function()
						for _, d in ipairs(labs) do
							if d.Parent then F.tween(d, { TextTransparency = 0 }, 0.3) end
						end
					end)
				end
			end
		end
	end
end

U.accentText, U.accentLightText, U.accentFill, U.accentStroke, U.accentDarkFill = {}, {}, {}, {}, {}
U.themeBg, U.themeText, U.themeSub, U.themeLine = {}, {}, {}, {}
U.allToggles, U.allSliders = {}, {}
U.toggleRender = {}
function F.regText(o) U.accentText[#U.accentText + 1] = o end
function F.regTextL(o) U.accentLightText[#U.accentLightText + 1] = o end
function F.regFill(o) U.accentFill[#U.accentFill + 1] = o end
function F.regStroke(o) U.accentStroke[#U.accentStroke + 1] = o end
function F.regDark(o) U.accentDarkFill[#U.accentDarkFill + 1] = o end

function F.regBg(o, dark, lightC)
	o:SetAttribute("_d", dark)
	o:SetAttribute("_l", lightC or dark)
	U.themeBg[#U.themeBg + 1] = o
end
function F.regTxt(o, dark, lightC)
	o:SetAttribute("_d", dark)
	o:SetAttribute("_l", lightC or dark)
	U.themeText[#U.themeText + 1] = o
end
function F.regSub(o)
	o:SetAttribute("_d", C.SUB)
	o:SetAttribute("_l", C.SUB_L)
	U.themeSub[#U.themeSub + 1] = o
end
function F.regLine(o)
	o:SetAttribute("_d", C.LINE)
	o:SetAttribute("_l", C.LINE_L)
	U.themeLine[#U.themeLine + 1] = o
end

function F.setTheme(light)
	for _, o in ipairs(U.themeBg) do
		if o.Parent then
			local c = o:GetAttribute(light and "_l" or "_d")
			if c then pcall(function() o.BackgroundColor3 = c end) end
		end
	end
	for _, o in ipairs(U.themeText) do
		if o.Parent then
			local c = o:GetAttribute(light and "_l" or "_d")
			if c then pcall(function() o.TextColor3 = c end) end
		end
	end
	for _, o in ipairs(U.themeSub) do
		if o.Parent then
			local c = o:GetAttribute(light and "_l" or "_d")
			if c then pcall(function() o.TextColor3 = c end) end
		end
	end
	for _, o in ipairs(U.themeLine) do
		if o.Parent then
			local c = o:GetAttribute(light and "_l" or "_d")
			if c then
				pcall(function()
					if o:IsA("UIStroke") then
						o.Color = c
					else
						o.BackgroundColor3 = c
					end
				end)
			end
		end
	end
	C.LIGHT = light
end

U.streamPeek = Instance.new("TextButton")
U.streamPeek.AnchorPoint = Vector2.new(0, 1)
U.streamPeek.Position = UDim2.new(0, 14, 1, -46)
U.streamPeek.Size = UDim2.fromOffset(IS_MOBILE and 44 or 32, IS_MOBILE and 44 or 32)
U.streamPeek.BackgroundColor3 = C.BG
U.streamPeek.BackgroundTransparency = 0.4
U.streamPeek.BorderSizePixel = 0
U.streamPeek.Font = Enum.Font.GothamBold
U.streamPeek.TextSize = IS_MOBILE and 14 or 11
U.streamPeek.TextColor3 = C.ACCENT
U.streamPeek.Text = "FX"
U.streamPeek.AutoButtonColor = false
U.streamPeek.Visible = false
U.streamPeek.ZIndex = 5
U.streamPeek.Parent = screenGui
F.rounded(U.streamPeek, 9999)
F.rim(U.streamPeek, C.ACCENT, 0.5)
F.pressFx(U.streamPeek)
F.regText(U.streamPeek)
U.streamPeek.MouseButton1Click:Connect(function() F.setStreamMode(false) end)

U.fovCircle = Instance.new("Frame")
U.fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
U.fovCircle.Size = UDim2.fromOffset(F.getFovPx() * 2, F.getFovPx() * 2)
U.fovCircle.BackgroundTransparency = 1
U.fovCircle.BorderSizePixel = 0
U.fovCircle.Visible = false
U.fovCircle.ZIndex = 4
U.fovCircle.Parent = root
U.fovStroke = Instance.new("UIStroke")
U.fovStroke.Color = C.WHITE
U.fovStroke.Thickness = IS_MOBILE and 1.5 or 1
U.fovStroke.Transparency = 0.35
U.fovStroke.Parent = U.fovCircle
F.rounded(U.fovCircle, 9999)

U.lockDot = Instance.new("Frame")
U.lockDot.AnchorPoint = Vector2.new(0.5, 0.5)
U.lockDot.Size = UDim2.fromOffset(5, 5)
U.lockDot.BackgroundColor3 = C.WHITE
U.lockDot.BorderSizePixel = 0
U.lockDot.Visible = false
U.lockDot.ZIndex = 4
U.lockDot.Parent = root
F.rounded(U.lockDot, 9999)

U.crosshair = Instance.new("Frame")
U.crosshair.Name = "Crosshair"
U.crosshair.AnchorPoint = Vector2.new(0.5, 0.5)
U.crosshair.Size = UDim2.fromOffset(CONFIG.CrosshairSize, CONFIG.CrosshairSize)
U.crosshair.Position = UDim2.fromOffset(SCREEN_SIZE.X / 2, SCREEN_SIZE.Y / 2)
U.crosshair.BackgroundTransparency = 1
U.crosshair.BorderSizePixel = 0
U.crosshair.Visible = false
U.crosshair.ZIndex = 4
U.crosshair.Parent = root
U.crossBars = {}
U.crossGlow = {}

function F.buildCrosshair()
	if not U.crosshair then return end
	for _, b in ipairs(U.crossBars) do b.obj:Destroy() end
	for _, b in ipairs(U.crossGlow) do b.obj:Destroy() end
	U.crossBars = {}
	U.crossGlow = {}
	local t   = CONFIG.CrosshairThickness
	local len = CONFIG.CrosshairSize * 0.38
	local gap = CONFIG.CrosshairGap
	local col = CONFIG.CrosshairColor
	U.crosshair.Size = UDim2.fromOffset(CONFIG.CrosshairSize, CONFIG.CrosshairSize)
	local function mk(sx, sy, px, py, trp)
		local f = Instance.new("Frame")
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Size = UDim2.fromOffset(sx, sy)
		f.Position = UDim2.new(0.5, px, 0.5, py)
		f.BackgroundColor3 = col
		f.BackgroundTransparency = trp or 0
		f.BorderSizePixel = 0
		f.ZIndex = 4
		f.Parent = U.crosshair
		F.rounded(f, 9999)
		return f
	end
	local function bars(store, ex, trp)
		local l = len + ex
		local tt = t + ex
		store[#store + 1] = { obj = mk(tt, l, 0, -(gap + len / 2), trp), base = trp }
		store[#store + 1] = { obj = mk(tt, l, 0, (gap + len / 2), trp), base = trp }
		store[#store + 1] = { obj = mk(l, tt, -(gap + len / 2), 0, trp), base = trp }
		store[#store + 1] = { obj = mk(l, tt, (gap + len / 2), 0, trp), base = trp }
	end
	if CONFIG.CrosshairGlow then
		bars(U.crossGlow, 6, 0.86)
		bars(U.crossGlow, 3, 0.68)
	end
	bars(U.crossBars, 0, 0)
end
F.buildCrosshair()

function F.crosshairStep(dt)
	if not U.crosshair then return end
	if not State.Crosshair or CONFIG.StreamMode then
		U.crosshair.Visible = false
		S.crossPos = nil
		return
	end
	U.crosshair.Visible = true
	local goal
	if State.CrosshairFollow and S.curTarget and S.curTarget.Parent then
		local sp = F.worldToScreen(S.curTarget.Position)
		if sp then goal = sp end
	end
	if not goal then goal = F.getAimPoint() end
	if not S.crossPos then
		S.crossPos = goal
	else
		local k = math.clamp((dt or 1 / 60) * 16, 0, 1)
		S.crossPos = S.crossPos:Lerp(goal, k)
	end
	U.crosshair.Position = UDim2.fromOffset(
		math.floor(S.crossPos.X + 0.5),
		math.floor(S.crossPos.Y + 0.5)
	)
	if CONFIG.CrosshairSpin then
		local spd = tonumber(CONFIG.CrosshairSpinSpeed) or 90
		U.crosshair.Rotation = (U.crosshair.Rotation + spd * (dt or 1 / 60)) % 360
	end
	local locked = State.CrosshairFollow and S.curTarget and S.curTarget.Parent
	local col
	if locked and CONFIG.CrosshairLockColor then
		col = CONFIG.CrosshairColor:Lerp(Color3.new(1, 1, 1), 0.5)
	else
		col = CONFIG.CrosshairColor
	end
	for _, e in ipairs(U.crossBars) do
		if e.obj.BackgroundColor3 ~= col then e.obj.BackgroundColor3 = col end
	end
	if #U.crossGlow > 0 then
		local pulse = 0.5 + 0.5 * math.sin(os.clock() * 3.6)
		if locked then pulse = 1 end
		for _, e in ipairs(U.crossGlow) do
			local want = e.base - (e.base * 0.25 * pulse)
			if math.abs(e.obj.BackgroundTransparency - want) > 0.01 then
				e.obj.BackgroundTransparency = want
			end
			if e.obj.BackgroundColor3 ~= col then e.obj.BackgroundColor3 = col end
		end
	end
end

-- ====== VENTANA ======
U.main = Instance.new("Frame")
U.main.Name = "Menu"
U.main.Position = UDim2.fromOffset(S.menuBase.X, S.menuBase.Y)
U.main.Size = UDim2.fromOffset(L.MENU_W * S.anim.s, L.menuH * S.anim.s)
U.main.BackgroundColor3 = C.BG
U.main.BackgroundTransparency = 0.04
U.main.BorderSizePixel = 0
U.main.ZIndex = 5
U.main.Visible = true
U.main.ClipsDescendants = true
U.main.Parent = root
F.rounded(U.main, 18)
U.mainCorner = U.main:FindFirstChildOfClass("UICorner")
local mainStroke = F.rim(U.main, C.LINE, 0.15)
F.regLine(mainStroke)
F.regBg(U.main, C.BG, C.BG_L)

U.uiScale = Instance.new("UIScale")
U.uiScale.Scale = 1
U.uiScale.Parent = U.main

-- barra superior
U.header = Instance.new("TextButton")
U.header.Size = UDim2.new(1, 0, 0, L.TOPBAR_H)
U.header.BackgroundColor3 = C.SIDEBAR
U.header.BackgroundTransparency = 0
U.header.BorderSizePixel = 0
U.header.Text = ""
U.header.AutoButtonColor = false
U.header.ZIndex = 7
U.header.Parent = U.main
F.regBg(U.header, C.SIDEBAR, C.SIDEBAR_L)

local topDiv = Instance.new("Frame")
topDiv.Size = UDim2.new(1, 0, 0, 1)
topDiv.Position = UDim2.new(0, 0, 1, -1)
topDiv.BackgroundColor3 = C.LINE
topDiv.BorderSizePixel = 0
topDiv.ZIndex = 8
topDiv.Parent = U.header
F.regLine(topDiv)

local dotSize = IS_MOBILE and 14 or 12
local dotGap = IS_MOBILE and 8 or 8
local function makeDot(col, idx)
	local d = Instance.new("TextButton")
	d.Size = UDim2.fromOffset(dotSize, dotSize)
	d.Position = UDim2.fromOffset(18 + (idx - 1) * (dotSize + dotGap), (L.TOPBAR_H - dotSize) / 2)
	d.BackgroundColor3 = col
	d.BorderSizePixel = 0
	d.Text = ""
	d.AutoButtonColor = false
	d.ZIndex = 9
	d.Parent = U.header
	F.rounded(d, 9999)
	F.pressFx(d)
	return d
end
local redDot = makeDot(C.RED_DOT, 1)
local yellowDot = makeDot(C.YEL_DOT, 2)
local greenDot = makeDot(C.GRN_DOT, 3)

-- título centrado sobre el panel de contenido
local titleBox = Instance.new("Frame")
titleBox.AnchorPoint = Vector2.new(0.5, 0)
titleBox.Position = UDim2.new(0.5, L.SIDEBAR_W / 2, 0, 0)
titleBox.Size = UDim2.fromOffset(0, L.TOPBAR_H)
titleBox.AutomaticSize = Enum.AutomaticSize.X
titleBox.BackgroundTransparency = 1
titleBox.ZIndex = 9
titleBox.Parent = U.header
local titleLay = Instance.new("UIListLayout")
titleLay.FillDirection = Enum.FillDirection.Horizontal
titleLay.VerticalAlignment = Enum.VerticalAlignment.Center
titleLay.Padding = UDim.new(0, 8)
titleLay.SortOrder = Enum.SortOrder.LayoutOrder
titleLay.Parent = titleBox

local brandLbl = Instance.new("TextLabel")
brandLbl.LayoutOrder = 1
brandLbl.AutomaticSize = Enum.AutomaticSize.X
brandLbl.Size = UDim2.fromOffset(0, L.TOPBAR_H)
brandLbl.BackgroundTransparency = 1
brandLbl.Font = Enum.Font.GothamBold
brandLbl.TextSize = IS_MOBILE and 16 or 15
brandLbl.TextColor3 = C.TEXT
brandLbl.Text = "FEKAS0"
brandLbl.ZIndex = 9
brandLbl.Parent = titleBox
F.regTxt(brandLbl, C.TEXT, C.TEXT_L)

local dashLbl = Instance.new("TextLabel")
dashLbl.LayoutOrder = 2
dashLbl.AutomaticSize = Enum.AutomaticSize.X
dashLbl.Size = UDim2.fromOffset(0, L.TOPBAR_H)
dashLbl.BackgroundTransparency = 1
dashLbl.Font = Enum.Font.GothamMedium
dashLbl.TextSize = IS_MOBILE and 16 or 15
dashLbl.TextColor3 = C.SUB
dashLbl.Text = "—"
dashLbl.ZIndex = 9
dashLbl.Parent = titleBox
F.regSub(dashLbl)

U.titleTab = Instance.new("TextLabel")
U.titleTab.LayoutOrder = 3
U.titleTab.AutomaticSize = Enum.AutomaticSize.X
U.titleTab.Size = UDim2.fromOffset(0, L.TOPBAR_H)
U.titleTab.BackgroundTransparency = 1
U.titleTab.Font = Enum.Font.GothamBold
U.titleTab.TextSize = IS_MOBILE and 16 or 15
U.titleTab.TextColor3 = C.SUB
U.titleTab.Text = "ESP"
U.titleTab.ZIndex = 9
U.titleTab.Parent = titleBox
F.regSub(U.titleTab)

-- X de cierre
U.closeBtn = Instance.new("TextButton")
U.closeBtn.AnchorPoint = Vector2.new(1, 0.5)
U.closeBtn.Position = UDim2.new(1, -16, 0.5, 0)
U.closeBtn.Size = UDim2.fromOffset(IS_MOBILE and 30 or 28, IS_MOBILE and 30 or 28)
U.closeBtn.BackgroundColor3 = C.SEL
U.closeBtn.BackgroundTransparency = 1
U.closeBtn.BorderSizePixel = 0
U.closeBtn.Font = Enum.Font.GothamBold
U.closeBtn.TextSize = IS_MOBILE and 16 or 15
U.closeBtn.TextColor3 = C.SUB
U.closeBtn.Text = "✕"
U.closeBtn.AutoButtonColor = false
U.closeBtn.ZIndex = 11
U.closeBtn.Parent = U.header
F.rounded(U.closeBtn, 8)
F.pressFx(U.closeBtn)
F.regSub(U.closeBtn)
U.closeBtn.MouseEnter:Connect(function()
	F.tween(U.closeBtn, { BackgroundTransparency = 0.85, TextColor3 = C.TEXT }, 0.15)
end)
U.closeBtn.MouseLeave:Connect(function()
	F.tween(U.closeBtn, { BackgroundTransparency = 1, TextColor3 = C.SUB }, 0.18)
end)

-- pill de tema
local themePill = Instance.new("Frame")
themePill.AnchorPoint = Vector2.new(1, 0.5)
themePill.Position = UDim2.new(1, -54, 0.5, 0)
themePill.Size = UDim2.fromOffset(IS_MOBILE and 62 or 58, IS_MOBILE and 28 or 26)
themePill.BackgroundColor3 = Color3.fromRGB(26, 26, 31)
themePill.BorderSizePixel = 0
themePill.ZIndex = 10
themePill.Parent = U.header
F.rounded(themePill, 9999)
F.regBg(themePill, Color3.fromRGB(26, 26, 31), Color3.fromRGB(228, 228, 234))

local sunBtn = Instance.new("TextButton")
sunBtn.AnchorPoint = Vector2.new(0.5, 0.5)
sunBtn.Position = UDim2.new(0, 0.28, 0.5, 0)
sunBtn.Size = UDim2.fromOffset(IS_MOBILE and 24 or 22, IS_MOBILE and 24 or 22)
sunBtn.BackgroundColor3 = C.ACCENT
sunBtn.BorderSizePixel = 0
sunBtn.Font = Enum.Font.GothamBold
sunBtn.TextSize = IS_MOBILE and 13 or 12
sunBtn.TextColor3 = C.WHITE
sunBtn.Text = "☀"
sunBtn.AutoButtonColor = false
sunBtn.ZIndex = 11
sunBtn.Parent = themePill
F.rounded(sunBtn, 9999)

local moonBtn = Instance.new("TextButton")
moonBtn.AnchorPoint = Vector2.new(0.5, 0.5)
moonBtn.Position = UDim2.new(0, 0.72, 0.5, 0)
moonBtn.Size = UDim2.fromOffset(IS_MOBILE and 24 or 22, IS_MOBILE and 24 or 22)
moonBtn.BackgroundColor3 = C.ACCENT
moonBtn.BackgroundTransparency = 1
moonBtn.BorderSizePixel = 0
moonBtn.Font = Enum.Font.GothamBold
moonBtn.TextSize = IS_MOBILE and 13 or 12
moonBtn.TextColor3 = C.SUB
moonBtn.Text = "☾"
moonBtn.AutoButtonColor = false
moonBtn.ZIndex = 11
moonBtn.Parent = themePill
F.rounded(moonBtn, 9999)

local function setThemeUI(light)
	F.setTheme(light)
	sunBtn.BackgroundTransparency = light and 1 or 0
	moonBtn.BackgroundTransparency = light and 0 or 1
	sunBtn.TextColor3 = light and C.SUB or C.WHITE
	moonBtn.TextColor3 = light and C.WHITE or C.SUB
end
sunBtn.MouseButton1Click:Connect(function() setThemeUI(false) end)
moonBtn.MouseButton1Click:Connect(function() setThemeUI(true) end)

-- sidebar
U.tabBar = Instance.new("Frame")
U.tabBar.Position = UDim2.fromOffset(0, L.TOPBAR_H)
U.tabBar.Size = UDim2.new(0, L.SIDEBAR_W, 1, -L.TOPBAR_H)
U.tabBar.BackgroundColor3 = C.SIDEBAR
U.tabBar.BackgroundTransparency = 0
U.tabBar.BorderSizePixel = 0
U.tabBar.ZIndex = 7
U.tabBar.Parent = U.main
F.regBg(U.tabBar, C.SIDEBAR, C.SIDEBAR_L)

local sideLay = Instance.new("UIListLayout")
sideLay.Padding = UDim.new(0, 4)
sideLay.SortOrder = Enum.SortOrder.LayoutOrder
sideLay.Parent = U.tabBar

local sidePad = Instance.new("UIPadding")
sidePad.PaddingTop = UDim.new(0, 14)
sidePad.PaddingLeft = UDim.new(0, 12)
sidePad.PaddingRight = UDim.new(0, 12)
sidePad.PaddingBottom = UDim.new(0, 34)
sidePad.Parent = U.tabBar

local sideDiv = Instance.new("Frame")
sideDiv.Position = UDim2.fromOffset(L.SIDEBAR_W, L.TOPBAR_H)
sideDiv.Size = UDim2.new(0, 1, 1, -L.TOPBAR_H)
sideDiv.BackgroundColor3 = C.LINE
sideDiv.BorderSizePixel = 0
sideDiv.ZIndex = 8
sideDiv.Parent = U.main
F.regLine(sideDiv)

local versionLbl = Instance.new("TextLabel")
versionLbl.AnchorPoint = Vector2.new(0, 1)
versionLbl.Position = UDim2.new(0, 12, 1, -12)
versionLbl.Size = UDim2.fromOffset(L.SIDEBAR_W - 24, 14)
versionLbl.BackgroundTransparency = 1
versionLbl.Font = Enum.Font.GothamMedium
versionLbl.TextSize = 10
versionLbl.TextColor3 = C.SUB
versionLbl.TextXAlignment = Enum.TextXAlignment.Center
versionLbl.Text = "FEKAS0 1.4.0"
versionLbl.ZIndex = 9
versionLbl.Parent = U.main
F.regSub(versionLbl)

-- contenido
U.content = Instance.new("Frame")
U.content.Position = UDim2.fromOffset(L.SIDEBAR_W, L.TOPBAR_H)
U.content.Size = UDim2.new(1, -L.SIDEBAR_W, 1, -L.TOPBAR_H)
U.content.BackgroundTransparency = 1
U.content.ZIndex = 7
U.content.Parent = U.main

U.contentScale = Instance.new("UIScale")
U.contentScale.Scale = 1
U.contentScale.Parent = U.content

U.pageTitle = Instance.new("TextLabel")
U.pageTitle.Position = UDim2.fromOffset(0, IS_MOBILE and 14 or 12)
U.pageTitle.Size = UDim2.new(1, 0, 0, 36)
U.pageTitle.BackgroundTransparency = 1
U.pageTitle.Font = Enum.Font.GothamBold
U.pageTitle.TextSize = IS_MOBILE and 23 or 22
U.pageTitle.TextColor3 = C.TEXT
U.pageTitle.TextXAlignment = Enum.TextXAlignment.Center
U.pageTitle.Text = "ESP"
U.pageTitle.ZIndex = 9
U.pageTitle.Parent = U.content
F.regTxt(U.pageTitle, C.TEXT, C.TEXT_L)

U.optCount = Instance.new("TextLabel")
U.optCount.AnchorPoint = Vector2.new(0.5, 0)
U.optCount.Position = UDim2.new(0.5, 0, 0, IS_MOBILE and 46 or 48)
U.optCount.Size = UDim2.fromOffset(200, 16)
U.optCount.BackgroundTransparency = 1
U.optCount.Font = Enum.Font.GothamMedium
U.optCount.TextSize = 11
U.optCount.TextColor3 = C.SUB
U.optCount.TextXAlignment = Enum.TextXAlignment.Center
U.optCount.Text = "0 options"
U.optCount.ZIndex = 9
U.optCount.Parent = U.content
F.regSub(U.optCount)

local titleDiv = Instance.new("Frame")
titleDiv.Position = UDim2.fromOffset(0, L.TITLE_H - 1)
titleDiv.Size = UDim2.new(1, 0, 0, 1)
titleDiv.BackgroundColor3 = C.LINE
titleDiv.BorderSizePixel = 0
titleDiv.ZIndex = 8
titleDiv.Parent = U.content
F.regLine(titleDiv)

U.pages, U.tabButtons = {}, {}
U.holdStops = {}
U.tpRows = {}
U.currentTab = "ESP"

local function colOf(page)
	if type(page) == "table" then return page.cur or page.left end
	return page
end

function F.updateCount()
	local n = 0
	local page = U.pages[U.currentTab]
	if page then
		for _, col in ipairs({ page.left, page.right }) do
			if col then
				for _, ch in ipairs(col:GetChildren()) do
					if ch:IsA("TextButton") and ch.Visible then n += 1 end
				end
			end
		end
	end
	if U.optCount then U.optCount.Text = n .. " option" .. (n == 1 and "" or "s") end
end

function F.movePill(name)
	for k, b in pairs(U.tabButtons) do
		local on = (k == name)
		local bg = b:FindFirstChild("ItemBg")
		local icon = b:FindFirstChild("ItemIcon", true)
		local lbl = b:FindFirstChild("ItemLabel", true)
		if bg then
			if on then bg.BackgroundTransparency = 0
			else bg.BackgroundTransparency = 1 end
		end
		if icon then icon.BackgroundColor3 = on and C.ACCENT or C.SEL end
		if lbl then lbl.TextColor3 = on and C.TEXT or C.SUB end
	end
	U.titleTab.Text = name
	U.pageTitle.Text = name
	F.updateCount()
end

function F.setTab(name)
	local page = U.pages[name]
	if not page then return end
	U.currentTab = name
	for k, p in pairs(U.pages) do p.frame.Visible = (k == name) end
	F.movePill(name)
	page.frame.Position = UDim2.fromOffset(16, 0)
	F.spring(page.frame, { Position = UDim2.fromOffset(0, 0) }, 0.5)
	U.contentScale.Scale = 0.92
	F.spring(U.contentScale, { Scale = 1 }, 0.55)
	if name == "TEAM" and F.refreshTeamPage then pcall(F.refreshTeamPage) end
end

function F.makeTab(name, order, icon, label, single)
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = order
	btn.Size = UDim2.new(1, 0, 0, IS_MOBILE and 42 or 38)
	btn.BackgroundTransparency = 1
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.ZIndex = 8
	btn.Parent = U.tabBar
	F.pressFx(btn)

	local bg = Instance.new("Frame")
	bg.Name = "ItemBg"
	bg.Size = UDim2.fromScale(1, 1)
	bg.BackgroundColor3 = C.SEL
	bg.BackgroundTransparency = 1
	bg.BorderSizePixel = 0
	bg.ZIndex = 8
	bg.Parent = btn
	F.rounded(bg, 9)
	F.regBg(bg, C.SEL, C.SEL_L)

	local holder = Instance.new("Frame")
	holder.AnchorPoint = Vector2.new(0.5, 0.5)
	holder.Position = UDim2.fromScale(0.5, 0.5)
	holder.Size = UDim2.fromOffset(0, 24)
	holder.AutomaticSize = Enum.AutomaticSize.X
	holder.BackgroundTransparency = 1
	holder.ZIndex = 9
	holder.Parent = btn
	local hLay = Instance.new("UIListLayout")
	hLay.FillDirection = Enum.FillDirection.Horizontal
	hLay.VerticalAlignment = Enum.VerticalAlignment.Center
	hLay.Padding = UDim.new(0, 8)
	hLay.SortOrder = Enum.SortOrder.LayoutOrder
	hLay.Parent = holder

	local iconBox = Instance.new("Frame")
	iconBox.Name = "ItemIcon"
	iconBox.LayoutOrder = 1
	iconBox.Size = UDim2.fromOffset(24, 24)
	iconBox.BackgroundColor3 = C.SEL
	iconBox.BorderSizePixel = 0
	iconBox.ZIndex = 9
	iconBox.Parent = holder
	F.rounded(iconBox, 7)

	local iconLbl = Instance.new("TextLabel")
	iconLbl.Size = UDim2.fromScale(1, 1)
	iconLbl.BackgroundTransparency = 1
	iconLbl.Font = Enum.Font.GothamBold
	iconLbl.TextSize = 13
	iconLbl.TextColor3 = C.WHITE
	iconLbl.Text = icon
	iconLbl.ZIndex = 10
	iconLbl.Parent = iconBox

	local lbl = Instance.new("TextLabel")
	lbl.Name = "ItemLabel"
	lbl.LayoutOrder = 2
	lbl.AutomaticSize = Enum.AutomaticSize.X
	lbl.Size = UDim2.fromOffset(0, 38)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = IS_MOBILE and 13 or 12
	lbl.TextColor3 = C.SUB
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.Text = label
	lbl.ZIndex = 9
	lbl.Parent = holder
	F.regSub(lbl)

	local pageHolder = Instance.new("Frame")
	pageHolder.Position = UDim2.fromOffset(0, L.TITLE_H)
	pageHolder.Size = UDim2.new(1, 0, 1, -L.TITLE_H)
	pageHolder.BackgroundTransparency = 1
	pageHolder.Visible = false
	pageHolder.ZIndex = 8
	pageHolder.Parent = U.content

	local page = { name = name, frame = pageHolder, cols = single and 1 or 2 }

	local function mkCol(posX, sizeW)
		local sc = Instance.new("ScrollingFrame")
		sc.Position = posX
		sc.Size = sizeW
		sc.BackgroundTransparency = 1
		sc.BorderSizePixel = 0
		sc.ScrollBarThickness = 3
		sc.ScrollBarImageColor3 = C.ACCENT
		sc.CanvasSize = UDim2.new()
		pcall(function() sc.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
		sc.ZIndex = 8
		sc.Parent = pageHolder
		local lay = Instance.new("UIListLayout")
		lay.Padding = UDim.new(0, 0)
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Parent = sc
		local pad = Instance.new("UIPadding")
		pad.PaddingTop = UDim.new(0, 6)
		pad.PaddingBottom = UDim.new(0, 20)
		pad.Parent = sc
		return sc
	end

	if single then
		page.left = mkCol(UDim2.fromOffset(0, 0), UDim2.new(1, 0, 1, 0))
	else
		local half = (L.MENU_W - L.SIDEBAR_W - L.COL_GAP) / 2
		page.left = mkCol(UDim2.fromOffset(0, 0), UDim2.new(0, half, 1, 0))
		page.right = mkCol(UDim2.new(0.5, L.COL_GAP / 2, 0, 0), UDim2.new(0.5, -(L.COL_GAP / 2), 1, 0))
	end
	page.cur = page.left

	U.tabButtons[name] = btn
	U.pages[name] = page
	btn.MouseButton1Click:Connect(function() F.setTab(name) end)
	return page
end

function F.makeSection(page, order, text, col)
	if col == "R" and page.right then page.cur = page.right end
	if col == "L" then page.cur = page.left end
	local parent = colOf(page)
	local row = Instance.new("Frame")
	row.LayoutOrder = order
	row.Size = UDim2.new(1, 0, 0, L.SEC_H)
	row.BackgroundTransparency = 1
	row.ZIndex = 8
	row.Parent = parent
	local l = Instance.new("TextLabel")
	l.Position = UDim2.fromOffset(0, 10)
	l.Size = UDim2.new(1, 0, 1, -10)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamMedium
	l.TextSize = 11
	l.TextColor3 = C.SUB
	l.TextXAlignment = Enum.TextXAlignment.Center
	l.Text = text
	l.ZIndex = 9
	l.Parent = row
	F.regSub(l)
	return l
end

function F.makeButton(page, text, order, indent)
	local parent = colOf(page)
	local b = Instance.new("TextButton")
	b.LayoutOrder = order
	b.Size = UDim2.new(1, 0, 0, L.BTN_H)
	b.BackgroundColor3 = C.SEL
	b.BackgroundTransparency = 1
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamMedium
	b.TextSize = IS_MOBILE and 14 or 13
	b.TextColor3 = C.TEXT
	b.Text = ""
	b.TextXAlignment = Enum.TextXAlignment.Center
	b.AutoButtonColor = false
	b.ZIndex = 8
	b.Parent = parent
	F.pressFx(b)

	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -96, 1, 0)
	l.Position = UDim2.fromOffset(16 + (indent or 0), 0)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamMedium
	l.TextSize = IS_MOBILE and 14 or 13
	l.TextColor3 = C.TEXT
	l.TextXAlignment = Enum.TextXAlignment.Center
	l.TextTruncate = Enum.TextTruncate.AtEnd
	l.Text = text
	l.ZIndex = 9
	l.Parent = b
	F.regTxt(l, C.TEXT, C.TEXT_L)

	local sep = Instance.new("Frame")
	sep.AnchorPoint = Vector2.new(0, 1)
	sep.Position = UDim2.new(0, 24, 1, 0)
	sep.Size = UDim2.new(1, -46, 0, 1)
	sep.BackgroundColor3 = C.LINE
	sep.BorderSizePixel = 0
	sep.ZIndex = 9
	sep.Parent = b
	F.regLine(sep)

	b.MouseEnter:Connect(function()
		if b.BackgroundTransparency >= 1 then
			F.tween(b, { BackgroundTransparency = 0.93 }, 0.15)
		end
	end)
	b.MouseLeave:Connect(function()
		F.tween(b, { BackgroundTransparency = 1 }, 0.2)
	end)
	return b
end

function F.makeLabelRow(page, order, text)
	local parent = colOf(page)
	local row = Instance.new("Frame")
	row.LayoutOrder = order
	row.Size = UDim2.new(1, 0, 0, L.BTN_H)
	row.BackgroundTransparency = 1
	row.ZIndex = 8
	row.Parent = parent
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -32, 1, 0)
	l.Position = UDim2.fromOffset(16, 0)
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamMedium
	l.TextSize = IS_MOBILE and 13 or 12
	l.TextColor3 = C.SUB
	l.TextXAlignment = Enum.TextXAlignment.Center
	l.TextTruncate = Enum.TextTruncate.AtEnd
	l.Text = text
	l.ZIndex = 9
	l.Parent = row
	F.regSub(l)
	return l
end

function F.makeToggle(page, order, label, get, set)
	local b = F.makeButton(page, label, order)
	local ind = Instance.new("Frame")
	ind.AnchorPoint = Vector2.new(1, 0.5)
	ind.Position = UDim2.new(1, -20, 0.5, 0)
	ind.Size = UDim2.fromOffset(IS_MOBILE and 44 or 42, IS_MOBILE and 25 or 24)
	ind.BackgroundColor3 = C.TOG_OFF
	ind.BorderSizePixel = 0
	ind.ZIndex = 9
	ind.Parent = b
	F.rounded(ind, 9999)
	local knob = Instance.new("Frame")
	knob.AnchorPoint = Vector2.new(0, 0.5)
	knob.Position = UDim2.new(0, 2, 0.5, 0)
	knob.Size = UDim2.fromOffset(IS_MOBILE and 21 or 20, IS_MOBILE and 21 or 20)
	knob.BackgroundColor3 = C.KNOB_OFF
	knob.BorderSizePixel = 0
	knob.ZIndex = 10
	knob.Parent = ind
	F.rounded(knob, 9999)
	local ksc = Instance.new("UIScale")
	ksc.Scale = 1
	ksc.Parent = knob
	local function render(animate)
		local on = get()
		local indCol = on and C.ACCENT or C.TOG_OFF
		local knobCol = on and C.WHITE or C.KNOB_OFF
		local knobPos = on and UDim2.new(1, -(IS_MOBILE and 23 or 22), 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
		if animate then
			F.tween(ind, { BackgroundColor3 = indCol }, 0.16)
			F.spring(knob, { BackgroundColor3 = knobCol, Position = knobPos }, 0.45)
			ksc.Scale = 1.25
			F.spring(ksc, { Scale = 1 }, 0.45)
		else
			ind.BackgroundColor3 = indCol
			knob.BackgroundColor3 = knobCol
			knob.Position = knobPos
		end
	end
	render(false)
	U.allToggles[#U.allToggles + 1] = render
	U.toggleRender[b] = render
	b.MouseButton1Click:Connect(function()
		local nv = not get()
		set(nv)
		render(true)
		F.updateCount()
		F.notify(label .. (nv and "   ON" or "   OFF"), nv)
	end)
	return b
end

function F.makeSlider(page, order, text, get, set, min, max, step, fmt)
	local parent = colOf(page)
	local row = Instance.new("Frame")
	row.LayoutOrder = order
	row.Size = UDim2.new(1, 0, 0, L.SLIDER_H)
	row.BackgroundColor3 = C.SEL
	row.BackgroundTransparency = 1
	row.BorderSizePixel = 0
	row.ZIndex = 8
	row.Parent = parent
	local label = Instance.new("TextLabel")
	label.Position = UDim2.fromOffset(16, IS_MOBILE and 10 or 8)
	label.Size = UDim2.new(1, -140, 0, 16)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamMedium
	label.TextSize = IS_MOBILE and 13 or 12
	label.TextColor3 = C.TEXT
	label.TextXAlignment = Enum.TextXAlignment.Center
	label.TextTruncate = Enum.TextTruncate.AtEnd
	label.Text = text
	label.ZIndex = 9
	label.Parent = row
	F.regTxt(label, C.TEXT, C.TEXT_L)
	local valueLbl = Instance.new("TextLabel")
	valueLbl.AnchorPoint = Vector2.new(1, 0)
	valueLbl.Position = UDim2.new(1, -24, 0, IS_MOBILE and 10 or 8)
	valueLbl.Size = UDim2.fromOffset(92, 16)
	valueLbl.BackgroundTransparency = 1
	valueLbl.Font = Enum.Font.GothamBold
	valueLbl.TextSize = IS_MOBILE and 13 or 12
	valueLbl.TextColor3 = C.SUB
	valueLbl.TextXAlignment = Enum.TextXAlignment.Right
	valueLbl.Text = ""
	valueLbl.ZIndex = 9
	valueLbl.Parent = row
	F.regSub(valueLbl)
	local track = Instance.new("Frame")
	track.AnchorPoint = Vector2.new(0, 1)
	track.Position = UDim2.new(0, 24, 1, -16)
	track.Size = UDim2.new(1, -48, 0, 4)
	track.BackgroundColor3 = C.TOG_OFF
	track.BorderSizePixel = 0
	track.ZIndex = 9
	track.Parent = row
	F.rounded(track, 9999)
	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = C.ACCENT
	fill.BorderSizePixel = 0
	fill.ZIndex = 10
	fill.Parent = track
	F.rounded(fill, 9999)
	F.regFill(fill)
	local knob = Instance.new("Frame")
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.new(0, 0, 0.5, 0)
	knob.Size = UDim2.fromOffset(14, 14)
	knob.BackgroundColor3 = C.WHITE
	knob.BorderSizePixel = 0
	knob.ZIndex = 11
	knob.Parent = track
	F.rounded(knob, 9999)
	local sep = Instance.new("Frame")
	sep.AnchorPoint = Vector2.new(0, 1)
	sep.Position = UDim2.new(0, 24, 1, 0)
	sep.Size = UDim2.new(1, -46, 0, 1)
	sep.BackgroundColor3 = C.LINE
	sep.BorderSizePixel = 0
	sep.ZIndex = 9
	sep.Parent = row
	F.regLine(sep)
	local hit = Instance.new("TextButton")
	hit.Size = UDim2.new(1, 0, 1, 0)
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.AutoButtonColor = false
	hit.ZIndex = 12
	hit.Parent = row
	local dragging = false
	local mode = "none"
	local startX, startY = 0, 0
	local scrollAnc = nil
	local function setScroll(on)
		if scrollAnc and scrollAnc.Parent then
			if scrollAnc.ScrollingEnabled ~= on then scrollAnc.ScrollingEnabled = on end
		end
	end
	local function render()
		local v = get()
		local alpha = (max > min) and (v - min) / (max - min) or 0
		alpha = math.clamp(alpha, 0, 1)
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		knob.Position = UDim2.new(alpha, 0, 0.5, 0)
		valueLbl.Text = fmt and fmt(v) or tostring(v)
	end
	local function setFromX(absX)
		local ta = track.AbsolutePosition
		local tw = track.AbsoluteSize.X
		if tw <= 0 then return end
		local alpha = math.clamp((absX - ta.X) / tw, 0, 1)
		local v = min + (max - min) * alpha
		v = math.floor(v / step + 0.5) * step
		v = math.clamp(v, min, max)
		set(v)
		render()
	end
	hit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1
		or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			mode = "undecided"
			startX, startY = i.Position.X, i.Position.Y
			scrollAnc = row:FindFirstAncestorOfClass("ScrollingFrame")
		end
	end)
	F.bind(UserInputService.InputChanged, function(i)
		if not dragging then return end
		if i.UserInputType ~= Enum.UserInputType.MouseMovement
		and i.UserInputType ~= Enum.UserInputType.Touch then return end
		local dx = i.Position.X - startX
		local dy = i.Position.Y - startY
		if mode == "undecided" then
			if math.max(math.abs(dx), math.abs(dy)) < 6 then return end
			if math.abs(dx) >= math.abs(dy) then
				mode = "slide"
				setScroll(false)
				F.spring(knob, { Size = UDim2.fromOffset(18, 18) }, 0.32)
				setFromX(i.Position.X)
			else
				mode = "scroll"
				setScroll(true)
			end
		elseif mode == "slide" then
			setFromX(i.Position.X)
		end
	end)
	F.bind(UserInputService.InputEnded, function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1
		and i.UserInputType ~= Enum.UserInputType.Touch then return end
		if not dragging then return end
		if mode == "undecided" then
			setFromX(i.Position.X)
		end
		dragging = false
		mode = "none"
		setScroll(true)
		F.spring(knob, { Size = UDim2.fromOffset(14, 14) }, 0.32)
	end)
	render()
	U.allSliders[#U.allSliders + 1] = render
	return { row = row, render = render, label = valueLbl }
end

function F.refreshFov()
	local px = F.getFovPx()
	U.fovCircle.Size = UDim2.fromOffset(px * 2, px * 2)
end

S.ENGINE_LABEL = { cframe = "Camera", mouse = "Mouse", forced = "Forced", silent = "Silent" }
S.ENGINE_ORDER = { "Auto", "Mouse", "Camera", "Forced", "Silent" }

function F.refreshModeUI()
	if not U.modeBtn then return end
	local vect = (CONFIG.Mode == "Vectored")
	U.modeBtn.Text = "Mode: " .. CONFIG.Mode
	U.modeBtn.Visible = true
	if U.aimModeSel then U.aimModeSel.Visible = vect end
	if U.silentSel then U.silentSel.Visible = (not vect) end
	if U.engineBtn then
		U.engineBtn.Visible = vect
		local lbl = (CONFIG.AimEngine == "Auto") and "Auto" or (S.ENGINE_LABEL[S.camMode] or "Auto")
		U.engineBtn.Text = "Engine: " .. lbl
	end
end

-- PAGINAS
U.pageEsp    = F.makeTab("ESP", 2, "◉", "ESP")
U.pageAimbot = F.makeTab("AIMBOT", 3, "✛", "Aimbot")
U.pageMisc   = F.makeTab("MISC", 4, "▣", "Objects")
U.pageTeam   = F.makeTab("TEAM", 5, "☰", "Enemies", true)
U.pageConfig = F.makeTab("CONFIG", 7, "⚙", "Settings")

do
	local fLbl = Instance.new("TextLabel")
	fLbl.LayoutOrder = 1
	fLbl.Size = UDim2.new(1, 0, 0, 26)
	fLbl.BackgroundTransparency = 1
	fLbl.Font = Enum.Font.GothamMedium
	fLbl.TextSize = 10
	fLbl.TextColor3 = C.SUB
	fLbl.TextXAlignment = Enum.TextXAlignment.Center
	fLbl.Text = "Features"
	fLbl.ZIndex = 9
	fLbl.Parent = U.tabBar
	F.regSub(fLbl)
	local aLbl = Instance.new("TextLabel")
	aLbl.LayoutOrder = 6
	aLbl.Size = UDim2.new(1, 0, 0, 26)
	aLbl.BackgroundTransparency = 1
	aLbl.Font = Enum.Font.GothamMedium
	aLbl.TextSize = 10
	aLbl.TextColor3 = C.SUB
	aLbl.TextXAlignment = Enum.TextXAlignment.Center
	aLbl.Text = "App"
	aLbl.ZIndex = 9
	aLbl.Parent = U.tabBar
	F.regSub(aLbl)
end

-- ====== AIMBOT ======
F.makeSection(U.pageAimbot, 0, "Aim", "L")
F.makeToggle(U.pageAimbot, 1, "Master switch", function() return State.Aimbot end, function(v)
	State.Aimbot = v
	if v and CONFIG.Mode == "Silent" and not CONFIG.Hooks then
		CONFIG.Hooks = true
		if U.hooksToggle and U.toggleRender[U.hooksToggle] then U.toggleRender[U.hooksToggle](true) end
		pcall(F.installSilentHooks)
	end
	pcall(F.refreshModeUI)
end)
U.modeBtn = F.makeButton(U.pageAimbot, "Mode: " .. CONFIG.Mode, 2, 14)
U.modeBtn.TextColor3 = C.ACCENT_L
F.regTextL(U.modeBtn)
U.modeBtn.MouseButton1Click:Connect(function()
	CONFIG.Mode = (CONFIG.Mode == "Vectored") and "Silent" or "Vectored"
	if CONFIG.Mode == "Silent" then
		pcall(F.setCamMode, "silent", false)
		if not CONFIG.Hooks then
			CONFIG.Hooks = true
			if U.hooksToggle and U.toggleRender[U.hooksToggle] then U.toggleRender[U.hooksToggle](true) end
			pcall(F.installSilentHooks)
		end
	else
		if S.camMode == "silent" then pcall(F.setCamMode, "cframe", false) end
		CONFIG.Mode = "Vectored"
	end
	F.refreshModeUI()
	F.notify("Mode: " .. CONFIG.Mode)
end)
U.engineBtn = F.makeButton(U.pageAimbot, "Engine: Camera", 3, 14)
U.engineBtn.TextColor3 = C.ACCENT_L
F.regTextL(U.engineBtn)
U.engineBtn.Visible = CONFIG.Mode == "Vectored"
U.engineBtn.MouseButton1Click:Connect(function()
	local idx = 1
	for i, m in ipairs(S.ENGINE_ORDER) do if m == CONFIG.AimEngine then idx = i end end
	idx = idx % #S.ENGINE_ORDER + 1
	CONFIG.AimEngine = S.ENGINE_ORDER[idx]
	if CONFIG.AimEngine == "Auto" then
		F.setCamMode((typeof(mousemoverel) == "function") and "mouse" or "cframe", false)
	elseif CONFIG.AimEngine == "Camera" then
		F.setCamMode("cframe", false)
	elseif CONFIG.AimEngine == "Mouse" then
		F.setCamMode("mouse", false)
	elseif CONFIG.AimEngine == "Forced" then
		F.setCamMode("forced", false)
	elseif CONFIG.AimEngine == "Silent" then
		F.setCamMode("silent", false)
	end
	F.refreshModeUI()
	F.notify("Engine: " .. CONFIG.AimEngine)
end)
U.aimModeSel = F.makeButton(U.pageAimbot, "Aim: " .. CONFIG.AimMode, 4, 14)
U.aimModeSel.TextColor3 = C.ACCENT_L
F.regTextL(U.aimModeSel)
U.aimModeSel.Visible = CONFIG.Mode == "Vectored"
U.aimModeSel.MouseButton1Click:Connect(function()
	local modes = { "Automatic", "OnShoot", "OnLook" }
	local labels = { Automatic = "Automatic", OnShoot = "On shoot", OnLook = "On look" }
	local idx = 1
	for i, m in ipairs(modes) do if m == CONFIG.AimMode then idx = i end end
	idx = idx % #modes + 1
	CONFIG.AimMode = modes[idx]
	U.aimModeSel.Text = "Aim: " .. (labels[CONFIG.AimMode] or CONFIG.AimMode)
	F.notify("Aim mode: " .. (labels[CONFIG.AimMode] or CONFIG.AimMode))
end)
U.silentSel = F.makeButton(U.pageAimbot, "Silent: " .. CONFIG.SilentMode, 5, 14)
U.silentSel.TextColor3 = C.ACCENT_L
F.regTextL(U.silentSel)
U.silentSel.Visible = CONFIG.Mode == "Silent"
U.silentSel.MouseButton1Click:Connect(function()
	local modes = { "All", "Guns", "Bows" }
	local idx = 1
	for i, m in ipairs(modes) do if m == CONFIG.SilentMode then idx = i end end
	idx = idx % #modes + 1
	CONFIG.SilentMode = modes[idx]
	U.silentSel.Text = "Silent: " .. CONFIG.SilentMode
	F.notify("Silent: " .. CONFIG.SilentMode)
end)
F.makeToggle(U.pageAimbot, 6, "Mark bots", function() return State.AimbotBots end, function(v) State.AimbotBots = v end)

F.makeSection(U.pageAimbot, 0, "Range", "R")
U.fovSlider = F.makeSlider(U.pageAimbot, 1, "FOV", function() return CONFIG.FOV end, function(v)
	CONFIG.FOV = v
	F.refreshFov()
end, CONFIG.FOVMin, CONFIG.FOVMax, 5, function(v) return tostring(math.floor(v + 0.5)) end)
U.aimSpeedSlider = F.makeSlider(U.pageAimbot, 2, "Aim speed", function() return CONFIG.AimSpeed end, function(v)
	CONFIG.AimSpeed = v
	if F.isMaxSpeed() then
		U.aimSpeedSlider.label.Text = "MAX (lock)"
	else
		U.aimSpeedSlider.label.Text = tostring(math.floor(v + 0.5))
	end
end, 1, CONFIG.AimSpeedMax, 5, function(v)
	if v >= CONFIG.AimSpeedMax then return "MAX (lock)" end
	return tostring(math.floor(v + 0.5))
end)
U.smoothSlider = F.makeSlider(U.pageAimbot, 3, "Smoothing", function() return CONFIG.AimSmooth end, function(v)
	CONFIG.AimSmooth = v
end, 6, 60, 1, function(v) return tostring(math.floor(v + 0.5)) end)
U.distSlider = F.makeSlider(U.pageAimbot, 4, "Distance", function() return CONFIG.MaxDistance end, function(v)
	CONFIG.MaxDistance = v
end, 50, 500, 10, function(v) return tostring(math.floor(v + 0.5)) end)
U.PART_LABELS = { Head = "Head", Neck = "Neck", Chest = "Chest", Random = "Random" }
U.PART_ORDER = { "Head", "Neck", "Chest", "Random" }
U.partBtn = F.makeButton(U.pageAimbot, "Part: " .. (U.PART_LABELS[CONFIG.AimPart] or "Head"), 5)
U.partBtn.MouseButton1Click:Connect(function()
	local idx = 1
	for i, m in ipairs(U.PART_ORDER) do if m == CONFIG.AimPart then idx = i end end
	idx = idx % #U.PART_ORDER + 1
	CONFIG.AimPart = U.PART_ORDER[idx]
	U.partBtn.Text = "Part: " .. (U.PART_LABELS[CONFIG.AimPart] or "Head")
	F.notify("Part: " .. (U.PART_LABELS[CONFIG.AimPart] or "Head"))
end)

F.makeSection(U.pageAimbot, 6, "Behaviour", "R")
F.makeToggle(U.pageAimbot, 7, "Show FOV", function() return CONFIG.ShowFov end, function(v) CONFIG.ShowFov = v end)
F.makeToggle(U.pageAimbot, 8, "Only in FOV", function() return CONFIG.SoloFOV end, function(v) CONFIG.SoloFOV = v end)
F.makeToggle(U.pageAimbot, 9, "Ignore team", function() return CONFIG.TeamCheck end, function(v) CONFIG.TeamCheck = v end)
F.makeToggle(U.pageAimbot, 10, "Ignore walls (target)", function() return CONFIG.AimIgnoreWalls end, function(v) CONFIG.AimIgnoreWalls = v end)
F.makeToggle(U.pageAimbot, 11, "Aim at cursor", function() return CONFIG.AimAtMouse end, function(v) CONFIG.AimAtMouse = v end)
F.makeToggle(U.pageAimbot, 12, "Sticky target", function() return CONFIG.Sticky end, function(v) CONFIG.Sticky = v end)
F.makeToggle(U.pageAimbot, 13, "Auto fire", function() return CONFIG.AutoFire end, function(v)
	CONFIG.AutoFire = v
	S.autoFireNext = 0
end)
F.makeToggle(U.pageAimbot, 14, "Auto fire: solo visibles", function() return CONFIG.AutoFireVisible end, function(v) CONFIG.AutoFireVisible = v end)
U.autoDelaySlider = F.makeSlider(U.pageAimbot, 15, "Auto fire: cadencia", function() return CONFIG.AutoFireDelay end, function(v)
	CONFIG.AutoFireDelay = v
end, 0.05, 1, 0.01, function(v) return string.format("%.2fs", v) end)
U.autoAlignSlider = F.makeSlider(U.pageAimbot, 16, "Auto fire: margen", function() return CONFIG.AutoFireAlign end, function(v)
	CONFIG.AutoFireAlign = v
end, 1, 20, 1, function(v) return tostring(math.floor(v + 0.5)) .. " deg" end)
U.autoMethodBtn = F.makeButton(U.pageAimbot, "Auto fire: " .. CONFIG.AutoFireMethod, 17)
U.autoMethodBtn.TextColor3 = C.ACCENT_L
F.regTextL(U.autoMethodBtn)
S.FIRE_METHODS = { "Auto", "Click", "Activate", "Remote" }
U.autoMethodBtn.MouseButton1Click:Connect(function()
	local idx = 1
	for i, m in ipairs(S.FIRE_METHODS) do if m == CONFIG.AutoFireMethod then idx = i end end
	idx = idx % #S.FIRE_METHODS + 1
	CONFIG.AutoFireMethod = S.FIRE_METHODS[idx]
	U.autoMethodBtn.Text = "Auto fire: " .. CONFIG.AutoFireMethod
	F.notify("Auto fire: " .. CONFIG.AutoFireMethod)
end)

-- ====== ESP ======
F.makeSection(U.pageEsp, 0, "Draw", "L")
F.makeToggle(U.pageEsp, 1, "ESP master", function() return State.EspMaster end, function(v)
	State.EspMaster = v
	F.updateCount()
end)
U.espBoxToggle = F.makeToggle(U.pageEsp, 2, "ESP box", function() return State.EspBox end, function(v) State.EspBox = v end)
F.makeToggle(U.pageEsp, 3, "ESP line", function() return State.EspLine end, function(v) State.EspLine = v end)
F.makeToggle(U.pageEsp, 4, "Skeleton", function() return State.EspSkeleton end, function(v) State.EspSkeleton = v end)
F.makeToggle(U.pageEsp, 5, "Chams", function() return State.EspHighlight end, function(v) State.EspHighlight = v end)
F.makeSection(U.pageEsp, 6, "Style", "L")
U.colorBtn = F.makeButton(U.pageEsp, "ESP color", 7)
F.regText(U.colorBtn)
U.colorBtn.MouseButton1Click:Connect(function()
	C.palIndex = C.palIndex % #C.palette + 1
	CONFIG.EspColor = C.palette[C.palIndex]
	F.spring(U.colorBtn, { TextColor3 = CONFIG.EspColor }, 0.4)
	F.notify("ESP color changed")
end)
U.lineModeBtn = F.makeButton(U.pageEsp, "Line: " .. CONFIG.LineMode, 8)
U.lineModeBtn.TextColor3 = C.ACCENT_L
F.regTextL(U.lineModeBtn)
U.lineModeBtn.MouseButton1Click:Connect(function()
	local modes = { "Top", "Bottom", "Vertical", "Short", "Center" }
	local idx = 1
	for i, m in ipairs(modes) do if m == CONFIG.LineMode then idx = i end end
	idx = idx % #modes + 1
	CONFIG.LineMode = modes[idx]
	U.lineModeBtn.Text = "Line: " .. CONFIG.LineMode
	F.notify("Line: " .. CONFIG.LineMode)
end)
U.lineThickSlider = F.makeSlider(U.pageEsp, 9, "Line thickness", function() return CONFIG.LineThickness end, function(v)
	CONFIG.LineThickness = v
end, 1, 3, 1, function(v) return tostring(math.floor(v + 0.5)) end)
F.makeToggle(U.pageEsp, 10, "Visible color", function() return CONFIG.EspVisColor end, function(v) CONFIG.EspVisColor = v end)

F.makeSection(U.pageEsp, 0, "Info", "R")
U.espNameToggle = F.makeToggle(U.pageEsp, 1, "Player name", function() return State.EspName end, function(v) State.EspName = v end)
F.makeToggle(U.pageEsp, 2, "Distance", function() return State.EspDist end, function(v) State.EspDist = v end)
F.makeToggle(U.pageEsp, 3, "Health bar", function() return State.EspHealth end, function(v) State.EspHealth = v end)
F.makeToggle(U.pageEsp, 4, "Enemy counter", function() return State.EspCount end, function(v) State.EspCount = v end)
F.makeToggle(U.pageEsp, 5, "Counter: bots", function() return State.CountBots end, function(v) State.CountBots = v end)
U.countSizeSlider = F.makeSlider(U.pageEsp, 6, "Counter: size", function() return CONFIG.CountSize end, function(v)
	CONFIG.CountSize = v
	if U.enemyLabel then U.enemyLabel.TextSize = v end
end, 10, 45, 1, function(v) return tostring(math.floor(v + 0.5)) end)
U.espDistSlider = F.makeSlider(U.pageEsp, 7, "ESP distance", function() return CONFIG.EspDistance end, function(v)
	CONFIG.EspDistance = v
end, 50, 500, 10, function(v) return tostring(math.floor(v + 0.5)) end)
F.makeSection(U.pageEsp, 8, "Filters", "R")
F.makeToggle(U.pageEsp, 9, "Ignore team", function() return CONFIG.EspTeamCheck end, function(v) CONFIG.EspTeamCheck = v end)
F.makeToggle(U.pageEsp, 10, "ESP bots", function() return State.EspBots end, function(v) State.EspBots = v end)
F.makeToggle(U.pageEsp, 11, "Roles (Murder/Sheriff)", function() return State.EspRoles end, function(v) State.EspRoles = v end)
F.makeToggle(U.pageEsp, 12, "Role alert", function() return State.RoleNotify end, function(v) State.RoleNotify = v end)
U.teamAttrBtn = F.makeToggle(U.pageEsp, 13, "Team: use attributes", function() return CONFIG.TeamAttr end, function(v)
	CONFIG.TeamAttr = v
	S.teamSrcCache = setmetatable({}, { __mode = "k" })
	pcall(F.recomputeDisc)
end)

-- ====== TEAM ======
U.teamRows = {}
local OV_NONE, OV_ALLY, OV_ENEMY = 0, 1, 2

function F.ovState(plr)
	local v = S.teamOverride[plr]
	if v == nil then return OV_NONE end
	if v then return OV_ALLY end
	return OV_ENEMY
end

function F.cycleOverride(plr)
	local s = F.ovState(plr)
	if s == OV_NONE then
		S.teamOverride[plr] = true
	elseif s == OV_ALLY then
		S.teamOverride[plr] = false
	else
		S.teamOverride[plr] = nil
	end
	S.teamSrcCache[plr] = nil
	F.refreshTeamPage()
end

function F.refreshTeamPage()
	if not U.pageTeam or type(F.makeButton) ~= "function" then return end
	U.pageTeam.cur = U.pageTeam.left
	if U.teamHdr then
		local parts = {}
		local m = F.teamSrcMap(LocalPlayer)
		for _, src in ipairs(S.TEAM_SRC_ORDER) do
			if m[src] then parts[#parts + 1] = (S.TEAM_SRC_LABEL[src] or src) .. "=" .. m[src] end
		end
		U.teamHdr.Text = "You: " .. (#parts > 0 and table.concat(parts, " ") or "no team") .. "  |  tap to mark"
	end
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then list[#list + 1] = p end
	end
	table.sort(list, function(a, b) return a.Name:lower() < b.Name:lower() end)
	local keep = {}
	local order = 10
	for _, p in ipairs(list) do
		keep[p] = true
		order = order + 1
		local row = U.teamRows[p]
		if not row then
			row = F.makeButton(U.pageTeam, p.Name, 0)
			U.teamRows[p] = row
			row.MouseButton1Click:Connect(function() pcall(F.cycleOverride, p) end)
		end
		row.LayoutOrder = order
		local st = F.ovState(p)
		if st == OV_ALLY then
			row.Text = p.Name .. "   [ALLY]"
			row.TextColor3 = C.VIS
		elseif st == OV_ENEMY then
			row.Text = p.Name .. "   [ENEMY]"
			row.TextColor3 = C.RED
		else
			local ally, src, a, b = F.decideTeam(p)
			if src == "-" then
				row.Text = p.Name .. "   [AUTO: ENEMY] {no source}"
			else
				local lbl = S.TEAM_SRC_LABEL[src] or src
				row.Text = p.Name .. (ally and "  [AUTO: ALLY] " or "  [AUTO: ENEMY] ")
					.. "{" .. lbl .. ": " .. tostring(a) .. (ally and "" or (" vs " .. tostring(b))) .. "}"
			end
			row.TextColor3 = C.SUB
		end
	end
	for p, row in pairs(U.teamRows) do
		if not keep[p] or not p.Parent then
			row:Destroy()
			U.teamRows[p] = nil
		end
	end
	F.updateCount()
end

F.makeSection(U.pageTeam, 0, "Players")
U.teamHdr = F.makeLabelRow(U.pageTeam, 1, "TEAM - tap a player to mark")
U.teamHdr.TextColor3 = C.ACCENT_L
local teamReset = F.makeButton(U.pageTeam, "Reset team marks", 2)
teamReset.MouseButton1Click:Connect(function()
	S.teamOverride = setmetatable({}, { __mode = "k" })
	F.refreshTeamPage()
	F.notify("Team marks reset")
end)

task.spawn(function()
	while task.wait(0.5) do
		if not screenGui.Parent then break end
		if U.pageTeam and U.pageTeam.frame.Visible then pcall(F.refreshTeamPage) end
	end
end)

function F.teleportTo(player)
	local now = os.clock()
	if now - (S.tpT or 0) < 0.35 then return end
	S.tpT = now
	local myChar = LocalPlayer.Character
	local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local theirChar = player.Character
	local theirRoot = theirChar and theirChar:FindFirstChild("HumanoidRootPart")
	if not myRoot or not theirRoot then return end
	local goal = theirRoot.CFrame * CFrame.new(0, 0, 3)
	local dist = (myRoot.Position - theirRoot.Position).Magnitude
	local hum = myChar:FindFirstChildOfClass("Humanoid")
	if hum then pcall(function() hum.Sit = false end) end
	if CONFIG.TpSafe and dist > 250 then
		local mid = myRoot.Position:Lerp(goal.Position, 0.5) + Vector3.new(0, 12, 0)
		myRoot.CFrame = CFrame.new(mid)
		task.wait(0.12)
	end
	myRoot.CFrame = goal
	pcall(function()
		myRoot.AssemblyLinearVelocity = Vector3.zero
		myRoot.AssemblyAngularVelocity = Vector3.zero
	end)
end

local TP_W = IS_MOBILE and 250 or 300
U.tpPanel = Instance.new("Frame")
U.tpPanel.Size = UDim2.fromOffset(TP_W, 240)
U.tpPanel.Position = UDim2.fromOffset(14, 14 + TOPBAR)
U.tpPanel.Visible = false
U.tpPanel.ZIndex = 30
U.tpPanel.Parent = root
F.glassify(U.tpPanel, 14, C.BG, 0.04)
U.tpScale = Instance.new("UIScale")
U.tpScale.Scale = 1
U.tpScale.Parent = U.tpPanel

local tpTitle = Instance.new("TextLabel")
tpTitle.Size = UDim2.new(1, -70, 0, 42)
tpTitle.Position = UDim2.fromOffset(20, 0)
tpTitle.BackgroundTransparency = 1
tpTitle.Font = Enum.Font.GothamBold
tpTitle.TextSize = 15
tpTitle.TextColor3 = C.ACCENT_L
tpTitle.TextXAlignment = Enum.TextXAlignment.Left
tpTitle.Text = "TELEPORT"
tpTitle.ZIndex = 32
tpTitle.Parent = U.tpPanel
F.regTextL(tpTitle)

U.tpClose = Instance.new("TextButton")
U.tpClose.AnchorPoint = Vector2.new(1, 0)
U.tpClose.Position = UDim2.new(1, -10, 0, 9)
U.tpClose.Size = UDim2.fromOffset(28, 28)
U.tpClose.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
U.tpClose.BackgroundTransparency = 0.92
U.tpClose.BorderSizePixel = 0
U.tpClose.Font = Enum.Font.GothamBold
U.tpClose.TextSize = 15
U.tpClose.TextColor3 = C.ACCENT
U.tpClose.Text = "X"
U.tpClose.AutoButtonColor = false
U.tpClose.ZIndex = 33
U.tpClose.Parent = U.tpPanel
F.rounded(U.tpClose, 8)
F.rim(U.tpClose, Color3.fromRGB(255, 255, 255), 0.9)
F.pressFx(U.tpClose)
F.regText(U.tpClose)

U.tpScroll = Instance.new("ScrollingFrame")
U.tpScroll.Position = UDim2.fromOffset(12, 44)
U.tpScroll.Size = UDim2.new(1, -24, 1, -56)
U.tpScroll.BackgroundTransparency = 1
U.tpScroll.BorderSizePixel = 0
U.tpScroll.ScrollBarThickness = 4
U.tpScroll.ScrollBarImageColor3 = C.ACCENT
U.tpScroll.CanvasSize = UDim2.new()
pcall(function() U.tpScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y end)
U.tpScroll.ZIndex = 32
U.tpScroll.Parent = U.tpPanel
local tpLayout = Instance.new("UIListLayout")
tpLayout.Padding = UDim.new(0, 2)
tpLayout.SortOrder = Enum.SortOrder.LayoutOrder
tpLayout.Parent = U.tpScroll

function F.refreshTP()
	for _, r in ipairs(U.tpRows) do r:Destroy() end
	U.tpRows = {}
	local list = Players:GetPlayers()
	table.sort(list, function(a, b) return a.Name < b.Name end)
	local n = 0
	for _, p in ipairs(list) do
		if p ~= LocalPlayer then
			n += 1
			local b = F.makeButton(U.tpScroll, p.Name, n)
			b.ZIndex = 33
			b.MouseButton1Click:Connect(function()
				F.teleportTo(p)
				F.notify("Teleport to " .. p.Name)
			end)
			U.tpRows[#U.tpRows + 1] = b
		end
	end
	if n == 0 then
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(1, 0, 0, 30)
		l.BackgroundTransparency = 1
		l.Font = Enum.Font.GothamBold
		l.TextSize = 12
		l.TextColor3 = C.SUB
		l.Text = "No players"
		l.ZIndex = 33
		l.Parent = U.tpScroll
		U.tpRows[#U.tpRows + 1] = l
	end
end

function F.setTPOpen(v)
	State.TpOpen = v
	if v then
		U.tpPanel.Visible = true
		U.tpScale.Scale = 0.9
		U.tpPanel.Position = UDim2.fromOffset(-TP_W, 14 + TOPBAR)
		F.spring(U.tpScale, { Scale = 1 }, 0.5)
		F.spring(U.tpPanel, { Position = UDim2.fromOffset(14, 14 + TOPBAR) }, 0.5)
		F.refreshTP()
	else
		F.tween(U.tpScale, { Scale = 0.9 }, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		F.tween(U.tpPanel, { Position = UDim2.fromOffset(-TP_W, 14 + TOPBAR) }, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.22, function() if not State.TpOpen then U.tpPanel.Visible = false end end)
	end
end

U.tpClose.MouseButton1Click:Connect(function() F.setTPOpen(false) end)
F.bind(Players.PlayerAdded, function() if State.TpOpen then task.wait(0.5); F.refreshTP() end end)
F.bind(Players.PlayerRemoving, function() if State.TpOpen then task.wait(0.3); F.refreshTP() end end)

-- ====== MISC ======
F.makeSection(U.pageMisc, 0, "Movement", "L")
F.makeToggle(U.pageMisc, 1, "Speed", function() return State.Speed end, function(v)
	State.Speed = v; F.applySpeed(v)
end)
U.speedSlider = F.makeSlider(U.pageMisc, 2, "Speed", function() return CONFIG.WalkSpeed end, function(v)
	CONFIG.WalkSpeed = v
	local hum = F.getHum(); if hum and State.Speed and not S.ghost then hum.WalkSpeed = v end
end, 16, 500, 10, function(v) return tostring(math.floor(v + 0.5)) end)
U.resetBtn = F.makeButton(U.pageMisc, "Reset speed", 3)
U.resetBtn.MouseButton1Click:Connect(function()
	State.Speed = false
	local hum = F.getHum()
	if hum then hum.WalkSpeed = S.baseWalk or originalSpeed end
	F.notify("Speed reset")
end)
F.makeToggle(U.pageMisc, 4, "Fly", function() return State.Fly end, function(v)
	State.Fly = v
	if v then F.enableFly() else F.stopFly(true) end
	U.flyUpBtn.Visible = v
	U.flyDownBtn.Visible = v
end)
U.flySlider = F.makeSlider(U.pageMisc, 5, "Fly speed", function() return CONFIG.FlySpeed end, function(v)
	CONFIG.FlySpeed = v
end, 10, 500, 10, function(v) return tostring(math.floor(v + 0.5)) end)
F.makeToggle(U.pageMisc, 6, "No clip", function() return State.NoClip end, function(v)
	State.NoClip = v
	if not v then pcall(F.noclipRestore) end
end)
F.makeToggle(U.pageMisc, 7, "Spin 360", function() return State.Spin end, function(v)
	State.Spin = v
	if v then F.startSpin() else F.stopSpin() end
	if U.spinSlider then U.spinSlider.row.Visible = v end
end)
U.spinSlider = F.makeSlider(U.pageMisc, 8, "Spin speed", function() return CONFIG.SpinSpeed end, function(v)
	CONFIG.SpinSpeed = v
end, 0, 1440, 5, function(v) return string.format("%d deg/s", math.floor(v + 0.5)) end)
U.spinSlider.row.Visible = State.Spin
U.tpBtn = F.makeButton(U.pageMisc, "Teleport to player", 9)
U.tpBtn.MouseButton1Click:Connect(function() F.setTPOpen(not State.TpOpen) end)

F.makeSection(U.pageMisc, 0, "Ghost", "L")
U.ghostToggle = F.makeToggle(U.pageMisc, 10, "Ghost", function() return State.Ghost end, function(v) F.setGhost(v) end)
F.makeToggle(U.pageMisc, 11, "Ghost: HUD en pantalla", function() return State.GhostHud end, function(v)
	State.GhostHud = v
	pcall(F.ghostRender)
end)
F.makeToggle(U.pageMisc, 12, "Ghost: marcador", function() return CONFIG.GhostMarker end, function(v)
	CONFIG.GhostMarker = v
end)
F.makeToggle(U.pageMisc, 13, "Ghost: esqueleto", function() return CONFIG.GhostMarkerSkel end, function(v)
	CONFIG.GhostMarkerSkel = v
end)
F.makeToggle(U.pageMisc, 14, "Ghost: volver al desactivar", function() return CONFIG.GhostReturn end, function(v)
	CONFIG.GhostReturn = v
end)
U.ghostSpeedSlider = F.makeSlider(U.pageMisc, 15, "Ghost: velocidad", function() return CONFIG.GhostSpeed end, function(v)
	CONFIG.GhostSpeed = v
end, 10, 300, 2, function(v) return tostring(math.floor(v + 0.5)) end)
U.ghostPullSlider = F.makeSlider(U.pageMisc, 16, "Ghost: distancia de arrastre", function() return CONFIG.GhostPull end, function(v)
	CONFIG.GhostPull = v
end, 15, 300, 5, function(v) return tostring(math.floor(v + 0.5)) end)
U.ghostRangeSlider = F.makeSlider(U.pageMisc, 17, "Ghost: rango de disparo", function() return CONFIG.GhostRange end, function(v)
	CONFIG.GhostRange = v
end, 20, 250, 5, function(v) return tostring(math.floor(v + 0.5)) end)
U.ghostPullBtn2 = F.makeButton(U.pageMisc, "Ghost: traer ahora", 18)
U.ghostPullBtn2.MouseButton1Click:Connect(function()
	if not S.ghost then F.notify("Ghost apagado", false); return end
	F.ghostPullNow()
end)
F.makeToggle(U.pageMisc, 19, "Ghost: disparar fuera de rango", function() return CONFIG.GhostFar end, function(v)
	CONFIG.GhostFar = v
	if U.ghostFarSlider then U.ghostFarSlider.row.Visible = v end
	if U.ghostFarWallsBtn then U.ghostFarWallsBtn.Visible = v end
	if S.ghost then
		CONFIG.IgnoreWallsShots = (v and CONFIG.GhostFarWalls) or (S.ghost.savedWalls or false)
		pcall(F.installSilentHooks)
	end
end)
U.ghostFarSlider = F.makeSlider(U.pageMisc, 20, "Ghost: rango extendido", function() return CONFIG.GhostFarRange end, function(v)
	CONFIG.GhostFarRange = v
end, 50, 900, 10, function(v) return tostring(math.floor(v + 0.5)) end)
U.ghostFarSlider.row.Visible = CONFIG.GhostFar
U.ghostFarWallsBtn = F.makeToggle(U.pageMisc, 21, "Ghost: atravesar paredes", function() return CONFIG.GhostFarWalls end, function(v)
	CONFIG.GhostFarWalls = v
	if S.ghost and CONFIG.GhostFar then
		CONFIG.IgnoreWallsShots = v
		if v then pcall(F.installSilentHooks) end
	end
end)
U.ghostFarWallsBtn.Visible = CONFIG.GhostFar

F.makeSection(U.pageMisc, 0, "Magnet", "R")
F.makeToggle(U.pageMisc, 1, "Magnet", function() return CONFIG.Magnet end, function(v)
	CONFIG.Magnet = v
	if U.magnetTypeBtn then U.magnetTypeBtn.Visible = v end
	if U.magnetAlways then U.magnetAlways.Visible = v end
	if U.magnetBotsBtn then U.magnetBotsBtn.Visible = v end
	if U.magnetSoloArma then U.magnetSoloArma.Visible = v end
end)
U.magnetTypeBtn = F.makeButton(U.pageMisc, "Type: " .. CONFIG.MagnetTipo, 2, 14)
U.magnetTypeBtn.TextColor3 = C.ACCENT_L
F.regTextL(U.magnetTypeBtn)
U.magnetTypeBtn.Visible = CONFIG.Magnet
U.magnetTypeBtn.MouseButton1Click:Connect(function()
	CONFIG.MagnetTipo = (CONFIG.MagnetTipo == "Camera") and "Enemies" or "Camera"
	U.magnetTypeBtn.Text = "Type: " .. CONFIG.MagnetTipo
	F.notify("Magnet: " .. CONFIG.MagnetTipo)
end)
U.magnetAlways = F.makeToggle(U.pageMisc, 3, "Magnet always", function() return CONFIG.MagnetMode == "Always" end, function(v)
	CONFIG.MagnetMode = v and "Always" or "OnShoot"
end)
U.magnetAlways.Visible = CONFIG.Magnet
U.magnetBotsBtn = F.makeToggle(U.pageMisc, 4, "Include bots", function() return CONFIG.MagnetBots end, function(v) CONFIG.MagnetBots = v end)
U.magnetBotsBtn.Visible = CONFIG.Magnet
U.magnetSoloArma = F.makeToggle(U.pageMisc, 5, "Only with weapon", function() return CONFIG.MagnetSoloArma end, function(v) CONFIG.MagnetSoloArma = v end)
U.magnetSoloArma.Visible = CONFIG.Magnet
F.makeSection(U.pageMisc, 6, "Weapon", "R")
F.makeToggle(U.pageMisc, 7, "Fast fire", function() return State.FastFire end, function(v)
	State.FastFire = v
	pcall(F.scanWeapon)
	if not v and not State.NoReload then pcall(F.restoreWeapon, "fire") end
end)
U.fireRateSlider = F.makeSlider(U.pageMisc, 8, "Fire rate", function() return CONFIG.FastFireRate end, function(v)
	CONFIG.FastFireRate = v
end, 0.001, 0.5, 0.001, function(v) return string.format("%.3f", v) end)
F.makeToggle(U.pageMisc, 9, "No reload", function() return State.NoReload end, function(v)
	State.NoReload = v
	pcall(F.scanWeapon)
	pcall(F.bindAnimator)
	if not v then
		pcall(F.restoreWeapon, "reload")
		pcall(F.restoreWeapon, "reloadbool")
		pcall(F.restoreWeapon, "ammo")
	end
end)
U.reloadRateSlider = F.makeSlider(U.pageMisc, 10, "Reload time", function() return CONFIG.ReloadRate end, function(v)
	CONFIG.ReloadRate = v
end, 0, 1, 0.01, function(v) return string.format("%.2f", v) end)
U.maxAmmoSlider = F.makeSlider(U.pageMisc, 11, "Ammo", function() return CONFIG.MaxAmmo end, function(v)
	CONFIG.MaxAmmo = v
end, 1, 999, 1, function(v) return tostring(math.floor(v + 0.5)) end)
F.makeToggle(U.pageMisc, 12, "Force states", function() return CONFIG.ForceStates end, function(v)
	CONFIG.ForceStates = v
	pcall(F.scanWeapon)
end)
F.makeToggle(U.pageMisc, 13, "Hitbox expander", function() return State.Hitbox end, function(v)
	State.Hitbox = v
	if not v then pcall(F.hitboxRestore) end
	if U.hitboxSlider then U.hitboxSlider.row.Visible = v end
	if U.hitboxModeBtn then U.hitboxModeBtn.Visible = v end
	if U.hitboxBotsBtn then U.hitboxBotsBtn.Visible = v end
	if U.hitboxSelfBtn then U.hitboxSelfBtn.Visible = v end
	if U.hitboxSoloBtn then U.hitboxSoloBtn.Visible = v end
end)
U.hitboxSlider = F.makeSlider(U.pageMisc, 14, "Hitbox x", function() return CONFIG.HitboxExpand end, function(v)
	CONFIG.HitboxExpand = v
end, 1.1, 3, 0.05, function(v) return string.format("%.2fx", v) end)
U.hitboxModeBtn = F.makeButton(U.pageMisc, "Hitbox: " .. CONFIG.HitboxMode, 15, 14)
U.hitboxModeBtn.TextColor3 = C.ACCENT_L
F.regTextL(U.hitboxModeBtn)
U.hitboxModeBtn.MouseButton1Click:Connect(function()
	pcall(F.hitboxRestore)
	CONFIG.HitboxMode = (CONFIG.HitboxMode == "Root") and "All" or "Root"
	U.hitboxModeBtn.Text = "Hitbox: " .. CONFIG.HitboxMode
	F.notify("Hitbox: " .. CONFIG.HitboxMode)
end)
U.hitboxBotsBtn = F.makeToggle(U.pageMisc, 16, "Hitbox: bots", function() return CONFIG.HitboxBots end, function(v) CONFIG.HitboxBots = v end)
U.hitboxSelfBtn = F.makeToggle(U.pageMisc, 17, "Hitbox: include me", function() return CONFIG.HitboxSelf end, function(v)
	CONFIG.HitboxSelf = v
	pcall(F.hitboxRestore)
end)
U.hitboxSoloBtn = F.makeToggle(U.pageMisc, 18, "Hitbox: enemies", function() return CONFIG.HitboxSoloEnemigos end, function(v)
	CONFIG.HitboxSoloEnemigos = v
	pcall(F.hitboxRestore)
end)
U.hitboxSlider.row.Visible = State.Hitbox
U.hitboxModeBtn.Visible = State.Hitbox
U.hitboxBotsBtn.Visible = State.Hitbox
U.hitboxSelfBtn.Visible = State.Hitbox
U.hitboxSoloBtn.Visible = State.Hitbox

F.makeSection(U.pageMisc, 19, "Extras", "R")
F.makeToggle(U.pageMisc, 20, "Immortal", function() return State.Immortal end, function(v)
	State.Immortal = v
	if v then pcall(F.bindImmortal) else pcall(F.unbindImmortal) end
end)
U.hooksToggle = F.makeToggle(U.pageMisc, 21, "Hooks (silent)", function() return CONFIG.Hooks end, function(v)
	CONFIG.Hooks = v
	if v then pcall(F.installSilentHooks) else pcall(F.removeSilentHooks) end
end)
F.makeToggle(U.pageMisc, 22, "Debug HUD", function() return CONFIG.Debug end, function(v) CONFIG.Debug = v end)
F.makeToggle(U.pageMisc, 23, "Silent: only shooting", function() return CONFIG.SilentSoloDisparo end, function(v) CONFIG.SilentSoloDisparo = v end)
F.makeToggle(U.pageMisc, 24, "Silent: area", function() return CONFIG.SilentArea end, function(v) CONFIG.SilentArea = v end)
F.makeToggle(U.pageMisc, 25, "Ignore walls (tiros)", function() return CONFIG.IgnoreWallsShots end, function(v)
	CONFIG.IgnoreWallsShots = v
	pcall(F.installSilentHooks)
	if U.pierceShootBtn then U.pierceShootBtn.Visible = v end
	if U.pierceMaxSlider then U.pierceMaxSlider.row.Visible = v end
end)
U.pierceShootBtn = F.makeToggle(U.pageMisc, 26, "Walls: solo al disparar", function() return CONFIG.IgnoreWallsOnlyShoot end, function(v)
	CONFIG.IgnoreWallsOnlyShoot = v
end)
U.pierceShootBtn.Visible = CONFIG.IgnoreWallsShots
U.pierceMaxSlider = F.makeSlider(U.pageMisc, 27, "Walls: capas max", function() return CONFIG.IgnoreWallsMax end, function(v)
	CONFIG.IgnoreWallsMax = v
end, 2, 30, 1, function(v) return tostring(math.floor(v + 0.5)) end)
U.pierceMaxSlider.row.Visible = CONFIG.IgnoreWallsShots

F.makeSection(U.pageMisc, 28, "Crosshair", "R")
F.makeToggle(U.pageMisc, 29, "Crosshair", function() return State.Crosshair end, function(v)
	State.Crosshair = v
	S.crossPos = nil
	if U.crossShiftBtn then U.crossShiftBtn.Visible = v end
	if U.crossFollowBtn then U.crossFollowBtn.Visible = v end
	if U.crossLockBtn then U.crossLockBtn.Visible = v end
	if U.crossGlowBtn then U.crossGlowBtn.Visible = v end
	if U.crossSpinBtn then U.crossSpinBtn.Visible = v end
	if U.crossSpinSlider then U.crossSpinSlider.row.Visible = v end
	if U.crossSizeSlider then U.crossSizeSlider.row.Visible = v end
	if U.crossColorBtn then U.crossColorBtn.Visible = v end
end)
U.crossShiftBtn = F.makeToggle(U.pageMisc, 30, "Link shift lock", function() return State.CrosshairShiftLock end, function(v)
	State.CrosshairShiftLock = v
	if v then pcall(F.installSilentHooks) end
end)
U.crossShiftBtn.Visible = State.Crosshair
U.crossFollowBtn = F.makeToggle(U.pageMisc, 31, "Follow FOV target", function() return State.CrosshairFollow end, function(v)
	State.CrosshairFollow = v
	S.crossPos = nil
end)
U.crossFollowBtn.Visible = State.Crosshair
U.crossLockBtn = F.makeToggle(U.pageMisc, 32, "Glow on lock", function() return CONFIG.CrosshairLockColor end, function(v)
	CONFIG.CrosshairLockColor = v
end)
U.crossLockBtn.Visible = State.Crosshair
U.crossGlowBtn = F.makeToggle(U.pageMisc, 33, "Glow", function() return CONFIG.CrosshairGlow end, function(v)
	CONFIG.CrosshairGlow = v
	F.buildCrosshair()
end)
U.crossGlowBtn.Visible = State.Crosshair
U.crossSpinBtn = F.makeToggle(U.pageMisc, 34, "Spin", function() return CONFIG.CrosshairSpin end, function(v)
	CONFIG.CrosshairSpin = v
end)
U.crossSpinBtn.Visible = State.Crosshair
U.crossSpinSlider = F.makeSlider(U.pageMisc, 35, "Spin speed", function() return CONFIG.CrosshairSpinSpeed end, function(v)
	CONFIG.CrosshairSpinSpeed = v
end, 0, 720, 5, function(v) return string.format("%d deg/s", math.floor(v + 0.5)) end)
U.crossSpinSlider.row.Visible = State.Crosshair
U.crossSizeSlider = F.makeSlider(U.pageMisc, 36, "Size", function() return CONFIG.CrosshairSize end, function(v)
	CONFIG.CrosshairSize = v
	F.buildCrosshair()
end, 12, 60, 1, function(v) return tostring(math.floor(v + 0.5)) end)
U.crossSizeSlider.row.Visible = State.Crosshair
U.crossColorBtn = F.makeButton(U.pageMisc, "Crosshair color", 37)
U.crossColorBtn.MouseButton1Click:Connect(function()
	C.palIndex = C.palIndex % #C.palette + 1
	CONFIG.CrosshairColor = C.palette[C.palIndex]
	F.buildCrosshair()
	F.notify("Crosshair color cambiado")
end)
U.crossColorBtn.Visible = State.Crosshair

F.makeSection(U.pageMisc, 38, "Rendimiento", "R")
F.makeToggle(U.pageMisc, 39, "High FPS", function() return State.HighFps end, function(v)
	State.HighFps = v
	if v then pcall(F.highFpsOn) else pcall(F.highFpsOff) end
end)
U.hfCapSlider = F.makeSlider(U.pageMisc, 40, "High FPS: tope", function() return CONFIG.HighFpsCap end, function(v)
	CONFIG.HighFpsCap = v
	if S.hf.on then pcall(F.fpsSet, v) end
end, 60, 1000, 10, function(v) return tostring(math.floor(v + 0.5)) end)
U.hfRadiusSlider = F.makeSlider(U.pageMisc, 41, "High FPS: radio", function() return CONFIG.HighFpsRadius end, function(v)
	CONFIG.HighFpsRadius = v
end, 40, 500, 10, function(v) return tostring(math.floor(v + 0.5)) end)
U.optLevelBtn = F.makeButton(U.pageMisc, "Optimizer: " .. CONFIG.OptLevel, 42)
U.optLevelBtn.TextColor3 = C.ACCENT_L
F.regTextL(U.optLevelBtn)
U.optLevelBtn.MouseButton1Click:Connect(function()
	local idx = 1
	for i, m in ipairs(S.OPT_LEVELS) do if m == CONFIG.OptLevel then idx = i end end
	idx = idx % #S.OPT_LEVELS + 1
	CONFIG.OptLevel = S.OPT_LEVELS[idx]
	U.optLevelBtn.Text = "Optimizer: " .. CONFIG.OptLevel
	if S.opt.on then
		pcall(F.optimizerOff)
		pcall(F.optimizerOn)
		F.notify("Optimizer: " .. CONFIG.OptLevel)
	else
		F.notify("Level: " .. CONFIG.OptLevel)
	end
end)
U.optSmallBtn = F.makeToggle(U.pageMisc, 43, "Hide small parts", function() return CONFIG.OptHideSmall end, function(v)
	CONFIG.OptHideSmall = v
	if S.opt.on then
		pcall(F.optimizerOff)
		pcall(F.optimizerOn)
	end
end)
U.optFogSlider = F.makeSlider(U.pageMisc, 44, "Render distance", function() return CONFIG.OptFogEnd end, function(v)
	CONFIG.OptFogEnd = v
	if S.opt.on then
		pcall(function() Lighting.FogEnd = v end)
		local cam = F.getCam()
		if cam and typeof(sethiddenproperty) == "function" and F.optLevel() == "Max" then
			pcall(sethiddenproperty, cam, "FarPlaneZ", math.max(350, v * 1.6))
		end
	end
end, 100, 2000, 50, function(v) return tostring(math.floor(v + 0.5)) end)
F.makeToggle(U.pageMisc, 45, "Optimizer", function() return State.Optimizer end, function(v)
	State.Optimizer = v
	if v then pcall(F.optimizerOn) else pcall(F.optimizerOff) end
end)
F.makeToggle(U.pageMisc, 46, "Night sky", function() return State.NightSky end, function(v)
	State.NightSky = v
	if U.nightDarkenBtn then U.nightDarkenBtn.Visible = v end
	if v then pcall(F.nightOn) else pcall(F.nightOff) end
end)
U.nightDarkenBtn = F.makeToggle(U.pageMisc, 47, "Night: darken map", function() return CONFIG.NightDarken end, function(v)
	CONFIG.NightDarken = v
	pcall(F.nightLightApply)
end)
U.nightDarkenBtn.Visible = State.NightSky
F.makeToggle(U.pageMisc, 48, "Unlock FPS (120)", function() return State.FpsUnlock end, function(v)
	State.FpsUnlock = v
	if v then pcall(F.fpsUnlockOn) else pcall(F.fpsUnlockOff) end
end)

-- ====== CONFIG ======
F.makeSection(U.pageConfig, 0, "Interfaz", "L")
U.accentBtn = F.makeButton(U.pageConfig, "Menu color", 1)
F.regText(U.accentBtn)
U.accentBtn.MouseButton1Click:Connect(function()
	C.accentIndex = C.accentIndex % #C.accents + 1
	F.setAccent(C.accentIndex)
	F.notify("Menu color changed")
end)
U.fpsLabel = F.makeLabelRow(U.pageConfig, 2, "FPS: 60")
U.fpsLabel.TextColor3 = C.ACCENT_L
F.regTextL(U.fpsLabel)
F.makeToggle(U.pageConfig, 3, "FPS on screen", function() return State.ShowFps end, function(v)
	State.ShowFps = v
	if U.fpsHud then U.fpsHud.Visible = v and not CONFIG.StreamMode end
end)
F.makeToggle(U.pageConfig, 4, "Notifications", function() return State.Notifs end, function(v) State.Notifs = v end)
F.makeToggle(U.pageConfig, 5, "Stream mode", function() return CONFIG.StreamMode end, function(v) F.setStreamMode(v) end)
F.makeToggle(U.pageConfig, 6, "Stream button", function() return CONFIG.StreamShowBtn end, function(v)
	CONFIG.StreamShowBtn = v
	U.streamPeek.Visible = CONFIG.StreamMode and (IS_MOBILE or CONFIG.StreamShowBtn)
end)
F.makeToggle(U.pageConfig, 7, "Stream: keep menu", function() return CONFIG.StreamOnlyCheats end, function(v)
	CONFIG.StreamOnlyCheats = v
	pcall(F.applyStreamVis)
end)

F.makeSection(U.pageConfig, 8, "Adaptación", "L")
U.modeSafeBtn = F.makeButton(U.pageConfig, "Techo: " .. (S.MODES[S.modeKey] and S.MODES[S.modeKey].name or "Auto"), 9)
U.modeSafeBtn.TextColor3 = C.ACCENT_L
F.regTextL(U.modeSafeBtn)
U.modeSafeBtn.MouseButton1Click:Connect(function()
	local i = 1
	for k, v in ipairs(S.MODE_ORDER) do if v == S.modeKey then i = k end end
	i = i % #S.MODE_ORDER + 1
	S.modeKey = S.MODE_ORDER[i]
	local m = S.MODES[S.modeKey]
	U.modeSafeBtn.Text = "Techo: " .. m.name
	pcall(F.applyProfile)
	F.notify("Techo: " .. m.name)
end)
U.adaptLbl = F.makeLabelRow(U.pageConfig, 10, "rig ? · riesgo ?")
U.reanalyzeBtn = F.makeButton(U.pageConfig, "Re-analizar juego", 11)
U.reanalyzeBtn.TextColor3 = C.ACCENT_L
F.regTextL(U.reanalyzeBtn)
U.reanalyzeBtn.MouseButton1Click:Connect(function()
	pcall(F.detectGame)
	pcall(F.applyProfile)
	F.notify("Riesgo: " .. tostring(S.adapt.risk) .. "% · rig " .. S.adapt.rig)
end)
F.makeToggle(U.pageConfig, 12, "Safe guard", function() return CONFIG.SafeGuard end, function(v) CONFIG.SafeGuard = v end)
U.writeBudgetSlider = F.makeSlider(U.pageConfig, 13, "Escrituras por ciclo", function() return CONFIG.WriteBudget end, function(v)
	CONFIG.WriteBudget = v
end, 12, 600, 6, function(v) return tostring(math.floor(v + 0.5)) end)

F.makeSection(U.pageConfig, 0, "Bypass", "R")
U.bypassBtn = F.makeButton(U.pageConfig, "Bypass: " .. CONFIG.BypassLevel, 1)
U.bypassBtn.TextColor3 = C.ACCENT_L
F.regTextL(U.bypassBtn)
U.bypassBtn.MouseButton1Click:Connect(function()
	local order = { "Off", "Soft", "Hard" }
	local idx = 1
	for i, v in ipairs(order) do if v == CONFIG.BypassLevel then idx = i end end
	idx = idx % #order + 1
	CONFIG.BypassLevel = order[idx]
	CONFIG.Bypass = CONFIG.BypassLevel ~= "Off"
	U.bypassBtn.Text = "Bypass: " .. CONFIG.BypassLevel
	pcall(F.stealthScrub)
	if CONFIG.BypassLevel ~= "Off" then pcall(F.bypassAudit) end
	F.notify("Bypass: " .. CONFIG.BypassLevel)
end)
U.hookModeBtn = F.makeButton(U.pageConfig, "Hook mode: " .. CONFIG.HookMode, 2)
U.hookModeBtn.TextColor3 = C.ACCENT_L
F.regTextL(U.hookModeBtn)
U.hookModeBtn.MouseButton1Click:Connect(function()
	pcall(F.removeSilentHooks)
	CONFIG.HookMode = (CONFIG.HookMode == "Direct") and "Meta" or "Direct"
	U.hookModeBtn.Text = "Hook mode: " .. CONFIG.HookMode
	if CONFIG.Hooks or CONFIG.IgnoreWallsShots then pcall(F.installSilentHooks) end
	F.notify("Hook mode: " .. CONFIG.HookMode)
end)
F.makeToggle(U.pageConfig, 3, "Bypass: unhook idle", function() return CONFIG.BypassUnhook end, function(v)
	CONFIG.BypassUnhook = v
	if not v then pcall(F.installSilentHooks) end
end)
F.makeToggle(U.pageConfig, 4, "Bypass: verificar hooks", function() return CONFIG.HookVerify end, function(v)
	CONFIG.HookVerify = v
	if v then pcall(F.hookVerify) end
end)
F.makeToggle(U.pageConfig, 5, "Bypass: anti-AFK", function() return CONFIG.AntiAfk end, function(v) CONFIG.AntiAfk = v end)
F.makeToggle(U.pageConfig, 6, "Bypass: auditoria", function() return CONFIG.BypassAudit end, function(v)
	CONFIG.BypassAudit = v
	if v then pcall(F.bypassAudit) end
end)
F.makeToggle(U.pageConfig, 7, "GUI oculta (gethui)", function() return CONFIG.HiddenGui end, function(v)
	CONFIG.HiddenGui = v
	F.notify("Requiere reinjectar para moverse", v)
end)
F.makeToggle(U.pageConfig, 8, "GUI con atributos", function() return CONFIG.GuiAttrs end, function(v)
	CONFIG.GuiAttrs = v
	if v then pcall(function() screenGui:SetAttribute("FEKAS0", true) end)
	else pcall(function() screenGui:SetAttribute("FEKAS0", nil) end) end
end)
U.bypassFixBtn = F.makeButton(U.pageConfig, "Bypass: reparar ahora", 9)
U.bypassFixBtn.TextColor3 = C.ACCENT_L
F.regTextL(U.bypassFixBtn)
U.bypassFixBtn.MouseButton1Click:Connect(function()
	pcall(F.removeSilentHooks)
	pcall(F.stealthScrub)
	pcall(F.protectGui, screenGui)
	pcall(F.attachGui, screenGui)
	pcall(F.installSilentHooks)
	pcall(F.rerollOrder)
	F.notify("Bypass reparado")
end)
U.speedModeBtn = F.makeButton(U.pageConfig, "Speed: " .. CONFIG.SpeedMode, 10)
U.speedModeBtn.TextColor3 = C.ACCENT_L
F.regTextL(U.speedModeBtn)
U.speedModeBtn.MouseButton1Click:Connect(function()
	local order = { "Safe", "Normal", "Raw" }
	local idx = 1
	for i, v in ipairs(order) do if v == CONFIG.SpeedMode then idx = i end end
	idx = idx % #order + 1
	CONFIG.SpeedMode = order[idx]
	U.speedModeBtn.Text = "Speed: " .. CONFIG.SpeedMode
	F.notify("Speed mode: " .. CONFIG.SpeedMode)
end)
U.speedAccelSlider = F.makeSlider(U.pageConfig, 11, "Speed: aceleracion", function() return CONFIG.SpeedAccel end, function(v)
	CONFIG.SpeedAccel = v
end, 20, 800, 10, function(v) return tostring(math.floor(v + 0.5)) end)
U.flyModeBtn = F.makeButton(U.pageConfig, "Fly: " .. CONFIG.FlyMode, 12)
U.flyModeBtn.TextColor3 = C.ACCENT_L
F.regTextL(U.flyModeBtn)
U.flyModeBtn.MouseButton1Click:Connect(function()
	CONFIG.FlyMode = (CONFIG.FlyMode == "Safe") and "Raw" or "Safe"
	U.flyModeBtn.Text = "Fly: " .. CONFIG.FlyMode
	F.notify("Fly mode: " .. CONFIG.FlyMode)
end)
U.noclipRadiusSlider = F.makeSlider(U.pageConfig, 13, "Noclip: radio", function() return CONFIG.NoclipRadius end, function(v)
	CONFIG.NoclipRadius = v
end, 8, 60, 1, function(v) return tostring(math.floor(v + 0.5)) end)
F.makeToggle(U.pageConfig, 14, "TP: modo seguro", function() return CONFIG.TpSafe end, function(v) CONFIG.TpSafe = v end)
U.immortalModeBtn = F.makeButton(U.pageConfig, "Immortal: " .. CONFIG.ImmortalMode, 15)
U.immortalModeBtn.TextColor3 = C.ACCENT_L
F.regTextL(U.immortalModeBtn)
U.immortalModeBtn.MouseButton1Click:Connect(function()
	CONFIG.ImmortalMode = (CONFIG.ImmortalMode == "Safe") and "Raw" or "Safe"
	U.immortalModeBtn.Text = "Immortal: " .. CONFIG.ImmortalMode
	F.notify("Immortal: " .. CONFIG.ImmortalMode)
end)
F.makeToggle(U.pageConfig, 16, "Speed: valor variable", function() return CONFIG.SpeedJitter end, function(v) CONFIG.SpeedJitter = v end)
F.makeToggle(U.pageConfig, 17, "Fly: liberar PlatformStand", function() return CONFIG.FlySafe end, function(v) CONFIG.FlySafe = v end)

F.makeSection(U.pageConfig, 40, "Ajustes", "R")
U.saveBtn = F.makeButton(U.pageConfig, "Save settings", 41)
U.saveBtn.MouseButton1Click:Connect(function() F.saveConfig() end)
U.loadBtn = F.makeButton(U.pageConfig, "Load settings", 42)
U.loadBtn.MouseButton1Click:Connect(function() F.loadConfig(false) end)
U.recenterBtn = F.makeButton(U.pageConfig, "Center menu", 43)
U.recenterBtn.MouseButton1Click:Connect(function()
	T.lastVp = nil
	pcall(F.applyLayout)
	F.notify("Menu centered")
end)
F.makeLabelRow(U.pageConfig, 44, "Stealth: " .. (CONFIG.Stealth and "ON" or "OFF"))
F.makeLabelRow(U.pageConfig, 45, "GUI: " .. guiName)
U.closeMenuBtn = F.makeButton(U.pageConfig, "Close script", 46)
U.closeMenuBtn.TextColor3 = C.ACCENT_L
F.regTextL(U.closeMenuBtn)
U.closeMenuBtn.MouseButton1Click:Connect(function() F.closeScript() end)

function F.setAccent(i)
	local p = C.accents[i]
	if not p then return end
	C.ACCENT, C.ACCENT_L, C.ACCENT_D = p[1], p[2], p[3]
	for _, o in ipairs(U.accentText) do if o.Parent then pcall(function() o.TextColor3 = C.ACCENT end) end end
	for _, o in ipairs(U.accentLightText) do if o.Parent then pcall(function() o.TextColor3 = C.ACCENT_L end) end end
	for _, o in ipairs(U.accentFill) do if o.Parent then pcall(function() o.BackgroundColor3 = C.ACCENT end) end end
	for _, o in ipairs(U.accentStroke) do if o.Parent then pcall(function() o.Color = C.ACCENT end) end end
	for _, o in ipairs(U.accentDarkFill) do if o.Parent then pcall(function() o.BackgroundColor3 = C.ACCENT_D end) end end
	pcall(function() U.tpScroll.ScrollBarImageColor3 = C.ACCENT end)
	for k, b in pairs(U.tabButtons) do
		local icon = b:FindFirstChild("ItemIcon", true)
		if icon and k == U.currentTab then icon.BackgroundColor3 = C.ACCENT end
	end
end

function F.refreshUI()
	for _, r in ipairs(U.allToggles) do pcall(r, false) end
	for _, r in ipairs(U.allSliders) do pcall(r) end
	pcall(F.refreshFov)
	pcall(F.refreshModeUI)
	pcall(F.ghostRender)
	if U.partBtn then U.partBtn.Text = "Part: " .. (U.PART_LABELS[CONFIG.AimPart] or "Head") end
	if U.lineModeBtn then U.lineModeBtn.Text = "Line: " .. CONFIG.LineMode end
	if U.autoMethodBtn then U.autoMethodBtn.Text = "Auto fire: " .. CONFIG.AutoFireMethod end
	if U.spinSlider then U.spinSlider.row.Visible = State.Spin end
	if U.magnetTypeBtn then
		U.magnetTypeBtn.Text = "Type: " .. CONFIG.MagnetTipo
		U.magnetTypeBtn.Visible = CONFIG.Magnet
	end
	if U.magnetAlways then U.magnetAlways.Visible = CONFIG.Magnet end
	if U.magnetBotsBtn then U.magnetBotsBtn.Visible = CONFIG.Magnet end
	if U.magnetSoloArma then U.magnetSoloArma.Visible = CONFIG.Magnet end
	if U.hitboxModeBtn then
		U.hitboxModeBtn.Text = "Hitbox: " .. CONFIG.HitboxMode
		U.hitboxModeBtn.Visible = State.Hitbox
	end
	if U.hitboxSlider then U.hitboxSlider.row.Visible = State.Hitbox end
	if U.hitboxBotsBtn then U.hitboxBotsBtn.Visible = State.Hitbox end
	if U.hitboxSelfBtn then U.hitboxSelfBtn.Visible = State.Hitbox end
	if U.hitboxSoloBtn then U.hitboxSoloBtn.Visible = State.Hitbox end
	if U.optLevelBtn then U.optLevelBtn.Text = "Optimizer: " .. CONFIG.OptLevel end
	if U.nightDarkenBtn then U.nightDarkenBtn.Visible = State.NightSky end
	if U.modeSafeBtn then
		local m = S.MODES[S.modeKey]
		U.modeSafeBtn.Text = "Techo: " .. (m and m.name or "Auto")
	end
	if U.adaptLbl then
		U.adaptLbl.Text = "rig " .. S.adapt.rig .. " · riesgo " .. tostring(S.adapt.risk) .. "%"
	end
	if U.aimSpeedSlider and U.aimSpeedSlider.label then
		if F.isMaxSpeed() then
			U.aimSpeedSlider.label.Text = "MAX (lock)"
		else
			U.aimSpeedSlider.label.Text = tostring(math.floor(CONFIG.AimSpeed + 0.5))
		end
	end
	if U.crosshair then U.crosshair.Visible = State.Crosshair end
	if U.crossShiftBtn then U.crossShiftBtn.Visible = State.Crosshair end
	if U.crossFollowBtn then U.crossFollowBtn.Visible = State.Crosshair end
	if U.crossLockBtn then U.crossLockBtn.Visible = State.Crosshair end
	if U.crossGlowBtn then U.crossGlowBtn.Visible = State.Crosshair end
	if U.crossSpinBtn then U.crossSpinBtn.Visible = State.Crosshair end
	if U.crossSpinSlider then U.crossSpinSlider.row.Visible = State.Crosshair end
	if U.crossSizeSlider then U.crossSizeSlider.row.Visible = State.Crosshair end
	if U.crossColorBtn then U.crossColorBtn.Visible = State.Crosshair end
	if U.pierceShootBtn then U.pierceShootBtn.Visible = CONFIG.IgnoreWallsShots end
	if U.pierceMaxSlider then U.pierceMaxSlider.row.Visible = CONFIG.IgnoreWallsShots end
	if U.ghostFarSlider then U.ghostFarSlider.row.Visible = CONFIG.GhostFar end
	if U.ghostFarWallsBtn then U.ghostFarWallsBtn.Visible = CONFIG.GhostFar end
	if U.bypassBtn then U.bypassBtn.Text = "Bypass: " .. CONFIG.BypassLevel end
	if U.hookModeBtn then U.hookModeBtn.Text = "Hook mode: " .. CONFIG.HookMode end
	if U.speedModeBtn then U.speedModeBtn.Text = "Speed: " .. CONFIG.SpeedMode end
	if U.flyModeBtn then U.flyModeBtn.Text = "Fly: " .. CONFIG.FlyMode end
	if U.immortalModeBtn then U.immortalModeBtn.Text = "Immortal: " .. CONFIG.ImmortalMode end
	pcall(F.buildCrosshair)
	pcall(F.updateCount)
end

function F.collectConfig()
	local data = { CONFIG = {}, State = {}, accent = C.accentIndex, mode = S.modeKey }
	for k, v in pairs(CONFIG) do
		local t = type(v)
		if t == "number" or t == "string" or t == "boolean" then data.CONFIG[k] = v end
	end
	for k, v in pairs(State) do
		if type(v) == "boolean" then data.State[k] = v end
	end
	local c = CONFIG.EspColor
	if typeof(c) == "Color3" then data.espColor = { c.R, c.G, c.B } end
	local cc = CONFIG.CrosshairColor
	if typeof(cc) == "Color3" then data.crossColor = { cc.R, cc.G, cc.B } end
	if typeof(CONFIG.StreamKey) == "EnumItem" then data.streamKey = CONFIG.StreamKey.Name end
	return data
end

function F.applyConfig(data)
	if data.CONFIG then
		for k, v in pairs(data.CONFIG) do
			if CONFIG[k] ~= nil and type(CONFIG[k]) == type(v) then CONFIG[k] = v end
		end
	end
	if data.State then
		for k, v in pairs(data.State) do
			if State[k] ~= nil and type(State[k]) == type(v) then State[k] = v end
		end
	end
	CONFIG.MaxDistance = math.clamp(CONFIG.MaxDistance, 50, 500)
	CONFIG.EspDistance = math.clamp(CONFIG.EspDistance, 50, 500)
	CONFIG.AimSpeed = math.clamp(CONFIG.AimSpeed, 1, CONFIG.AimSpeedMax)
	CONFIG.AimSmooth = math.clamp(CONFIG.AimSmooth or 26, 6, 60)
	CONFIG.Prediction = math.clamp(CONFIG.Prediction or 0.03, 0, 0.25)
	CONFIG.PingComp = math.clamp(CONFIG.PingComp or 0.3, 0, 1)
	CONFIG.StickyTime = math.clamp(CONFIG.StickyTime or 0.6, 0, 2)
	CONFIG.AutoFireDelay = math.clamp(CONFIG.AutoFireDelay or 0.12, 0.05, 1)
	CONFIG.AutoFireAlign = math.clamp(CONFIG.AutoFireAlign or 4, 1, 20)
	CONFIG.OptFogEnd = math.clamp(CONFIG.OptFogEnd, 100, 2000)
	CONFIG.CountSize = math.clamp(CONFIG.CountSize or 24, 10, 45)
	CONFIG.CrosshairSize = math.clamp(CONFIG.CrosshairSize or 26, 12, 60)
	CONFIG.CrosshairSpinSpeed = math.clamp(CONFIG.CrosshairSpinSpeed or 90, 0, 720)
	CONFIG.IgnoreWallsMax = math.clamp(CONFIG.IgnoreWallsMax or 12, 2, 30)
	CONFIG.NoclipRadius = math.clamp(tonumber(CONFIG.NoclipRadius) or 22, 8, 60)
	CONFIG.SpeedAccel = math.clamp(tonumber(CONFIG.SpeedAccel) or 120, 20, 2000)
	CONFIG.GhostSpeed = math.clamp(tonumber(CONFIG.GhostSpeed) or 18, 10, 300)
	CONFIG.GhostPull = math.clamp(tonumber(CONFIG.GhostPull) or 90, 15, 300)
	CONFIG.GhostRange = math.clamp(tonumber(CONFIG.GhostRange) or 70, 20, 250)
	CONFIG.GhostFarRange = math.clamp(tonumber(CONFIG.GhostFarRange) or 400, 50, 900)
	CONFIG.HighFpsCap = math.clamp(tonumber(CONFIG.HighFpsCap) or 240, 60, 1000)
	CONFIG.HighFpsRadius = math.clamp(tonumber(CONFIG.HighFpsRadius) or 120, 40, 500)
	CONFIG.WriteBudget = math.clamp(tonumber(CONFIG.WriteBudget) or 90, 12, 600)
	if CONFIG.Mode ~= "Vectored" and CONFIG.Mode ~= "Silent" then CONFIG.Mode = "Vectored" end
	if CONFIG.MagnetMode ~= "Always" and CONFIG.MagnetMode ~= "OnShoot" then CONFIG.MagnetMode = "OnShoot" end
	if CONFIG.HookMode ~= "Direct" and CONFIG.HookMode ~= "Meta" then CONFIG.HookMode = "Direct" end

	local okBL = false
	for _, v in ipairs({ "Off", "Soft", "Hard" }) do if v == CONFIG.BypassLevel then okBL = true end end
	if not okBL then CONFIG.BypassLevel = "Soft" end
	CONFIG.Bypass = CONFIG.BypassLevel ~= "Off"
	if CONFIG.SpeedMode ~= "Safe" and CONFIG.SpeedMode ~= "Normal" and CONFIG.SpeedMode ~= "Raw" then
		CONFIG.SpeedMode = "Safe"
	end
	if CONFIG.FlyMode ~= "Safe" and CONFIG.FlyMode ~= "Raw" then CONFIG.FlyMode = "Safe" end
	if CONFIG.ImmortalMode ~= "Safe" and CONFIG.ImmortalMode ~= "Raw" then CONFIG.ImmortalMode = "Safe" end

	local okFm = false
	for _, v in ipairs(S.FIRE_METHODS) do if v == CONFIG.AutoFireMethod then okFm = true end end
	if not okFm then CONFIG.AutoFireMethod = "Auto" end

	local okEng = false
	for _, v in ipairs(S.ENGINE_ORDER) do if v == CONFIG.AimEngine then okEng = true end end
	if not okEng then CONFIG.AimEngine = "Camera" end
	if CONFIG.AimEngine == "Camera" then S.camMode = "cframe"
	elseif CONFIG.AimEngine == "Forced" then S.camMode = "forced"
	elseif CONFIG.AimEngine == "Silent" then S.camMode = "silent"; CONFIG.Mode = "Silent"
	elseif CONFIG.AimEngine == "Mouse" then S.camMode = "mouse"
	else S.camMode = (typeof(mousemoverel) == "function") and "mouse" or "cframe" end

	local legacyLvl = { Suave = "Soft", Medio = "Medium", Maximo = "Max" }
	if legacyLvl[CONFIG.OptLevel] then CONFIG.OptLevel = legacyLvl[CONFIG.OptLevel] end
	local okLvl = false
	for _, v in ipairs(S.OPT_LEVELS) do if v == CONFIG.OptLevel then okLvl = true end end
	if not okLvl then CONFIG.OptLevel = "Medium" end

	if type(data.mode) == "string" and S.MODES[data.mode] then S.modeKey = data.mode end

	if type(data.accent) == "number" then
		C.accentIndex = math.clamp(data.accent, 1, #C.accents)
		F.setAccent(C.accentIndex)
	end
	if type(data.espColor) == "table" and #data.espColor >= 3 then
		CONFIG.EspColor = Color3.new(data.espColor[1], data.espColor[2], data.espColor[3])
	end
	if type(data.crossColor) == "table" and #data.crossColor >= 3 then
		CONFIG.CrosshairColor = Color3.new(data.crossColor[1], data.crossColor[2], data.crossColor[3])
	end
	if type(data.streamKey) == "string" then
		local o, k = pcall(function() return Enum.KeyCode[data.streamKey] end)
		if o and k then CONFIG.StreamKey = k end
	end

	if State.Speed then F.applySpeed(true)
	else local hum = F.getHum(); if hum then hum.WalkSpeed = S.baseWalk or originalSpeed end end
	if State.Fly then F.enableFly() else F.stopFly(false) end
	if State.Spin then F.startSpin() else F.stopSpin() end
	if State.Immortal then F.bindImmortal() else F.unbindImmortal() end
	if not State.NoClip then F.noclipRestore() end
	if not State.Hitbox then F.hitboxRestore() end
	if State.FastFire or State.NoReload then F.scanWeapon() end
	pcall(F.highFpsOff)
	if State.HighFps then pcall(F.highFpsOn) end
	if State.FpsUnlock then pcall(F.fpsUnlockOn) else pcall(F.fpsUnlockOff, true) end
	pcall(F.optimizerOff)
	if State.Optimizer then pcall(F.optimizerOn) end
	pcall(F.nightOff)
	if State.NightSky then pcall(F.nightOn) end
	if State.CrosshairShiftLock or CONFIG.Hooks or CONFIG.IgnoreWallsShots or CONFIG.Mode == "Silent" then
		pcall(F.installSilentHooks)
	end
	pcall(F.buildCrosshair)
	S.crossPos = nil
	F.setStreamMode(CONFIG.StreamMode == true)
	if F.bypassOn() then pcall(F.stealthScrub) end
	if State.Ghost then pcall(F.ghostOn) end
	F.refreshUI()
end

function F.saveConfig()
	local okEnc, txt = pcall(function() return HttpService:JSONEncode(F.collectConfig()) end)
	if not okEnc or not txt then F.notify("Could not serialize", false); return end
	if HAS_FILE then
		local okW = pcall(writefile, SAVE_NAME, txt)
		if okW then F.notify("Settings saved")
		else F.notify("Write failed", false) end
	else
		ENV.FEKAS0SavedConfig = txt
		F.notify("Saved (memory)")
	end
end

function F.loadConfig(quiet)
	local txt
	if HAS_FILE and typeof(isfile) == "function" and isfile(SAVE_NAME) then
		local okR, r = pcall(readfile, SAVE_NAME)
		if okR then txt = r end
	end
	if not txt then txt = ENV.FEKAS0SavedConfig end
	if not txt then
		if not quiet then F.notify("No saved settings", false) end
		return false
	end
	local okDec, data = pcall(function() return HttpService:JSONDecode(txt) end)
	if not okDec or type(data) ~= "table" then
		if not quiet then F.notify("Invalid settings", false) end
		return false
	end
	F.applyConfig(data)
	if not quiet then F.notify("Settings loaded") end
	return true
end

-- botón flotante: círculo negro con F
U.openBtn = Instance.new("TextButton")
U.openBtn.Size = UDim2.fromOffset(IS_MOBILE and 56 or 50, IS_MOBILE and 56 or 50)
U.openBtn.Position = UDim2.fromOffset(16, 16 + TOPBAR)
U.openBtn.BackgroundColor3 = Color3.fromRGB(5, 5, 7)
U.openBtn.BackgroundTransparency = 0.02
U.openBtn.BorderSizePixel = 0
U.openBtn.Font = Enum.Font.GothamBold
U.openBtn.TextSize = IS_MOBILE and 23 or 21
U.openBtn.TextColor3 = C.WHITE
U.openBtn.Text = "F"
U.openBtn.Visible = false
U.openBtn.AutoButtonColor = false
U.openBtn.ZIndex = 20
U.openBtn.Parent = root
F.rounded(U.openBtn, 9999)
local obStroke = F.rim(U.openBtn, Color3.fromRGB(78, 78, 86), 0.15)
F.pressFx(U.openBtn)
U.openScale = Instance.new("UIScale")
U.openScale.Scale = 1
U.openScale.Parent = U.openBtn

U.openBtn.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1
	or i.UserInputType == Enum.UserInputType.Touch then
		S.obDrag = true
		S.obMoved = false
		S.obStart = i.Position
		S.obPos = U.openBtn.Position
	end
end)

F.bind(UserInputService.InputChanged, function(i)
	if not S.obDrag then return end
	if i.UserInputType == Enum.UserInputType.MouseMovement
	or i.UserInputType == Enum.UserInputType.Touch then
		local d = i.Position - S.obStart
		if math.abs(d.X) > 5 or math.abs(d.Y) > 5 then S.obMoved = true end
		U.openBtn.Position = UDim2.fromOffset(
			math.clamp(S.obPos.X.Offset + d.X, 0, math.max(0, SCREEN_SIZE.X - U.openBtn.AbsoluteSize.X)),
			math.clamp(S.obPos.Y.Offset + d.Y, 0, math.max(0, SCREEN_SIZE.Y - U.openBtn.AbsoluteSize.Y))
		)
	end
end)

F.bind(UserInputService.InputEnded, function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1
	or i.UserInputType == Enum.UserInputType.Touch then
		S.obDrag = false
	end
end)

-- HUD de Ghost
function F.ghostRender()
	local on = State.Ghost
	if not U.ghostHud then return end
	U.ghostHud.Visible = State.GhostHud
	local sw = U.ghostHudSwitch
	if sw then
		sw.track.BackgroundColor3 = on and C.ACCENT or C.TOG_OFF
		sw.knob.Position = on and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
		sw.knob.BackgroundColor3 = on and C.WHITE or C.KNOB_OFF
	end
	if U.ghostHudTitle then U.ghostHudTitle.TextColor3 = on and C.ACCENT_L or C.WHITE end
	if U.ghostDist then U.ghostDist.Visible = on end
	if U.ghostPullBtn then U.ghostPullBtn.Visible = on end
	if U.ghostToggle and U.toggleRender[U.ghostToggle] then pcall(U.toggleRender[U.ghostToggle], false) end
end

function F.buildGhostHud()
	if U.ghostHud then return end
	local W = IS_MOBILE and 94 or 100
	local card = Instance.new("Frame")
	card.Name = "GhostHud"
	card.Size = UDim2.fromOffset(W, 90)
	card.Position = UDim2.fromOffset(22, 150 + TOPBAR)
	card.BackgroundColor3 = Color3.fromRGB(5, 5, 7)
	card.BackgroundTransparency = 0.04
	card.BorderSizePixel = 0
	card.ZIndex = 22
	card.Visible = false
	card.Parent = root
	F.rounded(card, 12)
	local st = Instance.new("UIStroke")
	st.Color = C.ACCENT
	st.Thickness = 1
	st.Transparency = 0.45
	st.Parent = card
	F.regStroke(st)

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 16)
	title.Position = UDim2.fromOffset(0, 6)
	title.BackgroundTransparency = 1
	title.Font = Enum.Font.GothamBold
	title.TextSize = 13
	title.TextColor3 = C.WHITE
	title.TextXAlignment = Enum.TextXAlignment.Center
	title.Text = "Ghost"
	title.ZIndex = 23
	title.Parent = card
	U.ghostHudTitle = title

	local dist = Instance.new("TextLabel")
	dist.Size = UDim2.new(1, 0, 0, 12)
	dist.Position = UDim2.fromOffset(0, 22)
	dist.BackgroundTransparency = 1
	dist.Font = Enum.Font.GothamBold
	dist.TextSize = 11
	dist.TextColor3 = C.ACCENT_L
	dist.TextXAlignment = Enum.TextXAlignment.Center
	dist.Text = "0m"
	dist.ZIndex = 23
	dist.Parent = card
	U.ghostDist = dist

	local track = Instance.new("TextButton")
	track.AnchorPoint = Vector2.new(0.5, 0.5)
	track.Position = UDim2.new(0.5, 0, 0, 43)
	track.Size = UDim2.fromOffset(38, 19)
	track.BackgroundColor3 = C.TOG_OFF
	track.BorderSizePixel = 0
	track.Text = ""
	track.AutoButtonColor = false
	track.ZIndex = 23
	track.Parent = card
	F.rounded(track, 9999)

	local knob = Instance.new("Frame")
	knob.AnchorPoint = Vector2.new(0, 0.5)
	knob.Position = UDim2.new(0, 2, 0.5, 0)
	knob.Size = UDim2.fromOffset(15, 15)
	knob.BackgroundColor3 = C.KNOB_OFF
	knob.BorderSizePixel = 0
	knob.ZIndex = 24
	knob.Parent = track
	F.rounded(knob, 9999)

	track.MouseButton1Click:Connect(function()
		F.setGhost(not State.Ghost)
		F.notify("Ghost " .. (State.Ghost and "ON" or "OFF"), State.Ghost)
	end)

	local pull = Instance.new("TextButton")
	pull.Position = UDim2.new(0, 7, 0, 64)
	pull.Size = UDim2.new(1, -14, 0, 20)
	pull.BackgroundColor3 = C.ACCENT
	pull.BackgroundTransparency = 0.85
	pull.BorderSizePixel = 0
	pull.Font = Enum.Font.GothamBold
	pull.TextSize = 10
	pull.TextColor3 = C.ACCENT_L
	pull.Text = "TRAER"
	pull.AutoButtonColor = false
	pull.ZIndex = 23
	pull.Parent = card
	F.rounded(pull, 6)
	F.pressFx(pull)
	F.regTextL(pull)
	pull.MouseButton1Click:Connect(function()
		F.ghostPullNow()
	end)

	U.ghostHud = card
	U.ghostHudSwitch = { track = track, knob = knob }
	U.ghostPullBtn = pull

	local dragging, start, origin = false, nil, nil
	card.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, start, origin = true, i.Position, card.Position
		end
	end)
	F.bind(UserInputService.InputChanged, function(i)
		if not dragging then return end
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
			local d = i.Position - start
			card.Position = UDim2.fromOffset(
				math.clamp(origin.X.Offset + d.X, 0, math.max(0, SCREEN_SIZE.X - card.AbsoluteSize.X)),
				math.clamp(origin.Y.Offset + d.Y, 0, math.max(0, SCREEN_SIZE.Y - card.AbsoluteSize.Y))
			)
		end
	end)
	F.bind(UserInputService.InputEnded, function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end
F.buildGhostHud()

function F.makeFlyBtn(text, size, pos)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(size, size)
	b.Position = pos
	b.AnchorPoint = Vector2.new(1, 1)
	b.BackgroundColor3 = C.BG
	b.BackgroundTransparency = 0.15
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamBold
	b.TextSize = size * 0.45
	b.TextColor3 = C.ACCENT
	b.TextTransparency = 0
	b.Visible = false
	b.AutoButtonColor = false
	b.ZIndex = 20
	b.Parent = root
	F.rounded(b, 9999)
	local s = Instance.new("UIStroke")
	s.Color = C.ACCENT; s.Thickness = 1.5; s.Transparency = 0.5
	s.Parent = b
	F.regText(b)
	F.regStroke(s)
	b.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			F.tween(b, { BackgroundTransparency = 0, TextTransparency = 0 }, 0.1)
		end
	end)
	b.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			F.tween(b, { BackgroundTransparency = 0.15, TextTransparency = 0 }, 0.15)
		end
	end)
	return b
end

local SZ = IS_MOBILE and 66 or 52
U.flyUpBtn   = F.makeFlyBtn("^", SZ, UDim2.new(1, -16, 1, -16 - SZ - 10))
U.flyDownBtn = F.makeFlyBtn("v", SZ, UDim2.new(1, -16 - SZ - 10, 1, -16 - SZ - 10))

function F.holdFlag(btn, setter)
	btn.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			setter(true)
		end
	end)
	btn.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			setter(false)
		end
	end)
end
F.holdFlag(U.flyUpBtn, function(v) S.flyUp = v end)
F.holdFlag(U.flyDownBtn, function(v) S.flyDown = v end)

U.statusLabel = Instance.new("TextLabel")
U.statusLabel.AnchorPoint = Vector2.new(0.5, 0)
U.statusLabel.Position = UDim2.new(0.5, 0, 0, 34 + TOPBAR)
U.statusLabel.Size = UDim2.fromOffset(560, 22)
U.statusLabel.BackgroundTransparency = 1
U.statusLabel.Font = Enum.Font.GothamBold
U.statusLabel.TextSize = 12
U.statusLabel.TextColor3 = C.ACCENT_L
U.statusLabel.TextTransparency = 1
U.statusLabel.Text = ""
U.statusLabel.ZIndex = 20
U.statusLabel.Parent = root
F.regTextL(U.statusLabel)

U.enemyLabel = Instance.new("TextLabel")
U.enemyLabel.AnchorPoint = Vector2.new(0.5, 0)
U.enemyLabel.Position = UDim2.new(0.5, 0, 0, 26 + TOPBAR)
U.enemyLabel.Size = UDim2.fromOffset(300, 24)
U.enemyLabel.BackgroundTransparency = 1
U.enemyLabel.Font = Enum.Font.GothamBold
U.enemyLabel.TextSize = CONFIG.CountSize
U.enemyLabel.TextColor3 = C.RED
U.enemyLabel.TextStrokeTransparency = 0.55
U.enemyLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
U.enemyLabel.Text = "Enemies: 0"
U.enemyLabel.Visible = false
U.enemyLabel.ZIndex = 21
U.enemyLabel.Parent = root

U.fpsHud = Instance.new("TextLabel")
U.fpsHud.AnchorPoint = Vector2.new(0, 1)
U.fpsHud.Position = UDim2.new(0, 14, 1, -14)
U.fpsHud.Size = UDim2.fromOffset(180, 20)
U.fpsHud.BackgroundTransparency = 1
U.fpsHud.Font = Enum.Font.GothamBold
U.fpsHud.TextSize = 14
U.fpsHud.TextColor3 = C.ACCENT_L
U.fpsHud.TextStrokeTransparency = 0.6
U.fpsHud.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
U.fpsHud.TextXAlignment = Enum.TextXAlignment.Left
U.fpsHud.Text = "FPS 60"
U.fpsHud.Visible = false
U.fpsHud.ZIndex = 21
U.fpsHud.Parent = root
F.regTextL(U.fpsHud)

U.errLabel = Instance.new("TextLabel")
U.errLabel.AnchorPoint = Vector2.new(0.5, 1)
U.errLabel.Position = UDim2.new(0.5, 0, 1, -8)
U.errLabel.Size = UDim2.fromOffset(470, 22)
U.errLabel.BackgroundColor3 = Color3.fromRGB(45, 8, 18)
U.errLabel.Font = Enum.Font.Code
U.errLabel.TextSize = 12
U.errLabel.TextColor3 = Color3.fromRGB(255, 120, 140)
U.errLabel.Text = ""
U.errLabel.Visible = false
U.errLabel.ZIndex = 20
U.errLabel.Parent = root

function F.applyLayout()
	local vp = F.getViewport()
	if vp == T.lastVp then return end
	T.lastVp = vp
	local margin = IS_MOBILE and 10 or 30
	local fit = math.min((vp.X - margin) / L.MENU_W, (vp.Y - margin - TOPBAR) / L.menuH)
	local scale = math.clamp(fit, 0.30, 1.05)
	if IS_MOBILE then scale = math.min(scale, 0.98) end
	U.uiScale.Scale = scale
	U.tpScale.Scale = scale
	local avail = (vp.Y * (IS_MOBILE and 0.74 or 0.90)) / scale
	local rows = math.floor((avail - (L.TOPBAR_H + L.TITLE_H)) / L.BTN_H)
	rows = math.clamp(rows, 4, 10)
	if rows ~= L.ROWS then
		L.ROWS = rows
		L.contentH = L.ROWS * L.BTN_H
		L.menuH = L.TOPBAR_H + L.TITLE_H + L.contentH
	end
	local w, h = L.MENU_W * scale, L.menuH * scale
	S.menuBase = Vector2.new(
		math.floor((vp.X - w) * 0.5),
		math.floor((vp.Y - h) * 0.5 + TOPBAR * 0.5)
	)
	pcall(F.applyMenuTransform)
end

F.bind(Workspace:GetPropertyChangedSignal("CurrentCamera"), function()
	pcall(F.applyLayout)
	local c = Workspace.CurrentCamera
	if S.vpConn then pcall(function() S.vpConn:Disconnect() end) end
	if c then
		S.vpConn = c:GetPropertyChangedSignal("ViewportSize"):Connect(F.applyLayout)
		CONNS[#CONNS + 1] = S.vpConn
	end
end)
do
	local c = Workspace.CurrentCamera
	if c then
		S.vpConn = c:GetPropertyChangedSignal("ViewportSize"):Connect(F.applyLayout)
		CONNS[#CONNS + 1] = S.vpConn
	end
end

F.bind(UserInputService.InputEnded, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
	or input.UserInputType == Enum.UserInputType.Touch then
		for _, f in ipairs(U.holdStops) do f() end
		S.flyUp, S.flyDown = false, false
	end
end)

function F.setMenuOpen(open)
	if State.MenuOpen == open then return end
	State.MenuOpen = open
	local a = S.anim
	if open then
		U.main.Visible = true
		U.openBtn.Visible = true
		F.tween(U.openBtn, { BackgroundTransparency = 1, TextTransparency = 1 }, 0.12)
		F.tween(U.openScale, { Scale = 0.6 }, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.14, function()
			if not State.MenuOpen then return end
			U.openBtn.Visible = false
			U.openBtn.BackgroundTransparency = 0.02
			U.openBtn.TextTransparency = 0
			U.openScale.Scale = 1
		end)
		a.active = true
		a.dir = 1
		a.t = 0
		a.dur = 0.46
		a.from = math.clamp(a.s, 0.5, 1)
		a.prev = a.from
		U.main.BackgroundTransparency = 1
		pcall(F.menuRipple, 2)
		pcall(F.staggerIn)
	else
		a.active = true
		a.dir = -1
		a.t = 0
		a.dur = 0.34
		a.from = math.clamp(a.s, 0.5, 1)
		a.prev = a.from
		task.delay(0.34, function()
			if State.MenuOpen then return end
			U.main.Visible = false
			U.openBtn.Visible = true
			U.openBtn.BackgroundTransparency = 1
			U.openBtn.TextTransparency = 1
			U.openScale.Scale = 0.5
			F.spring(U.openBtn, { BackgroundTransparency = 0.02, TextTransparency = 0 }, 0.55)
			F.spring(U.openScale, { Scale = 1 }, 0.55)
		end)
	end
end

function F.closeScript()
	if S.closing then return end
	S.closing = true
	pcall(function() U.main.Visible = true end)
	pcall(function() U.tpPanel.Visible = false end)
	S.anim.active = false
	F.tween(U.main, { BackgroundTransparency = 1 }, 0.18)
	F.tween(U.main, { Size = UDim2.fromOffset(L.MENU_W * 0.7, L.menuH * 0.7) }, 0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
	task.delay(0.22, function()
		if ENV.FEKAS0Unload then pcall(ENV.FEKAS0Unload) end
	end)
end

U.openBtn.MouseButton1Click:Connect(function()
	if S.obMoved then S.obMoved = false; return end
	F.setMenuOpen(true)
end)
U.closeBtn.MouseButton1Click:Connect(function() F.setMenuOpen(false) end)
redDot.MouseButton1Click:Connect(function() F.setMenuOpen(false) end)
yellowDot.MouseButton1Click:Connect(function() F.setStreamMode(not CONFIG.StreamMode) end)
greenDot.MouseButton1Click:Connect(function()
	T.lastVp = nil
	pcall(F.applyLayout)
	F.notify("Menu centered")
end)

U.header.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
	or input.UserInputType == Enum.UserInputType.Touch then
		S.dragging = true
		S.dragStart = input.Position
		S.startBase = S.menuBase
	end
end)

F.bind(UserInputService.InputChanged, function(input)
	if not S.dragging then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement
	or input.UserInputType == Enum.UserInputType.Touch then
		local delta = input.Position - S.dragStart
		local sc = U.uiScale.Scale
		local w, h = L.MENU_W * sc, L.menuH * sc
		S.menuBase = Vector2.new(
			math.clamp(S.startBase.X + delta.X, 0, math.max(0, SCREEN_SIZE.X - w)),
			math.clamp(S.startBase.Y + delta.Y, 0, math.max(0, SCREEN_SIZE.Y - h))
		)
		F.applyMenuTransform()
	end
end)

F.bind(UserInputService.InputEnded, function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
	or input.UserInputType == Enum.UserInputType.Touch then
		S.dragging = false
	end
end)

function F.applyStreamVis()
	local on = CONFIG.StreamMode
	local keepMenu = on and CONFIG.StreamOnlyCheats
	root.Visible = (not on) or keepMenu
	espFolder.Visible = not on
	U.streamPeek.Visible = on and (IS_MOBILE or CONFIG.StreamShowBtn)
	if on then
		U.fovCircle.Visible = false
		U.lockDot.Visible = false
		U.statusLabel.Visible = false
		U.fpsHud.Visible = false
		U.enemyLabel.Visible = false
		U.crosshair.Visible = false
	end
end

function F.setStreamMode(on)
	CONFIG.StreamMode = on and true or false
	F.applyStreamVis()
	print("[FEKAS0] " .. (CONFIG.StreamMode and "Stream ON" or "Stream OFF"))
	pcall(F.refreshUI)
end

F.bind(UserInputService.InputBegan, function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.RightShift then
		F.setMenuOpen(not State.MenuOpen)
	elseif input.KeyCode == CONFIG.StreamKey then
		F.setStreamMode(not CONFIG.StreamMode)
	end
end)

F.setTab("ESP")
setThemeUI(false)
State.MenuOpen = true
S.anim.s = 1
U.main.Visible = true
pcall(F.applyMenuTransform)
print("[FEKAS0] ui lista")

pcall(F.buildLoader)
if not (U.loader and U.loader.Parent and U.loadCard and U.loadCard.Parent) then
	pcall(function() if U.loader then U.loader:Destroy() end end)
	U.loader, U.loadCard, U.loadInject, U.loadExit = nil, nil, nil, nil
	U.loadStep, U.loadBarFill, U.loadPct = nil, nil, nil
	U.main.Visible = true
	pcall(F.applyProfile)
	print("[FEKAS0] loader no disponible, plan aplicado directo")
else
	print("[FEKAS0] loader montado")
end

task.defer(function()
	task.wait(0.35)
	pcall(F.calibrateGui)
	pcall(F.applyLayout)
	pcall(F.refreshFov)
	pcall(F.refreshModeUI)
	pcall(F.applyStreamVis)
	pcall(F.bindAnimator)
	pcall(F.scanToolsFire)
	pcall(F.recomputeDisc)
	pcall(F.captureBaseline)
	pcall(F.buildCrosshair)
	pcall(F.ghostRender)
	pcall(setThemeUI, false)
	pcall(F.bypassAudit)
end)

task.delay(4, function() pcall(F.stealthScrub) end)

task.delay(1.5, function()
	pcall(function()
		if U.loader and not U.loader.Parent then
			U.loader = nil
			U.main.Visible = true
			State.MenuOpen = true
			pcall(F.applyProfile)
		end
		U.main.Visible = true
		if U.main.AbsoluteSize.X < 40 or U.main.AbsoluteSize.Y < 40 then
			U.uiScale.Scale = 1
			S.anim.s = 1
			F.applyMenuTransform()
		end
		local ap = U.main.AbsolutePosition
		if ap.X < -10 or ap.Y < -10 or ap.X > SCREEN_SIZE.X - 40 or ap.Y > SCREEN_SIZE.Y - 40 then
			T.lastVp = nil
			F.applyLayout()
		end
	end)
end)

-- INPUT DE ROTACION DEL GHOST
F.bind(UserInputService.InputChanged, function(i)
	if not S.ghost then return end
	if i.UserInputType == Enum.UserInputType.MouseMovement then
		if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then
			S.ghostYaw -= i.Delta.X * 0.25
			S.ghostPitch = math.clamp(S.ghostPitch - i.Delta.Y * 0.25, -89, 89)
		end
	elseif i.UserInputType == Enum.UserInputType.Touch then
		if S.ghostDragLast then
			local d = i.Position - S.ghostDragLast
			S.ghostYaw -= d.X * 0.3
			S.ghostPitch = math.clamp(S.ghostPitch - d.Y * 0.3, -89, 89)
		end
		S.ghostDragLast = i.Position
	end
end)

F.bind(UserInputService.InputEnded, function(i)
	if i.UserInputType == Enum.UserInputType.Touch then S.ghostDragLast = nil end
end)

-- HOOKS
local HOOKS = {}

function F.installHook(obj, key, fn)
	if not obj then return false end
	local reg = S.hookKeys[obj]
	if reg and reg[key] then return true end
	local orig = obj[key]
	if type(orig) ~= "function" then return false end
	if typeof(hookfunction) == "function" then
		local o = pcall(hookfunction, orig, fn)
		if o then
			HOOKS[#HOOKS + 1] = { obj = obj, key = key, orig = orig, mode = "hook" }
			reg = S.hookKeys[obj] or {}
			reg[key] = true
			S.hookKeys[obj] = reg
			return true
		end
	end
	local o = pcall(function() obj[key] = fn end)
	if o and obj[key] == fn then
		HOOKS[#HOOKS + 1] = { obj = obj, key = key, orig = orig, mode = "shadow" }
		reg = S.hookKeys[obj] or {}
		reg[key] = true
		S.hookKeys[obj] = reg
		return true
	end
	return false
end

local realMouse
do
	local o, rm = pcall(function() return LocalPlayer:GetMouse() end)
	if o and rm then realMouse = rm end
end

local function buildMouseProxy()
	if S.mouseProxy or not realMouse then return end
	S.mouseProxy = setmetatable({}, {
		__index = function(_, k)
			if k == "UnitRay" then
				return F.aimRay() or realMouse.UnitRay
			elseif k == "Hit" then
				local r = F.aimRay()
				if r then
					local _, pos = Workspace:FindPartOnRayWithIgnoreList(r, F.buildIgnore(), false, true)
					return CFrame.new(pos)
				end
				return realMouse.Hit
			elseif k == "Target" then
				local r = F.aimRay()
				if r then
					return (Workspace:FindPartOnRayWithIgnoreList(r, F.buildIgnore(), false, true))
				end
				return realMouse.Target
			end
			return realMouse[k]
		end,
		__newindex = function(_, k, v) realMouse[k] = v end,
	})
end

-- solo en modo Meta: toca el metatable del Mouse
function F.installMouseHook()
	if S.mouseMetaHooked or not realMouse then return end
	if typeof(getrawmetatable) ~= "function" then return end
	local ok, mt = pcall(getrawmetatable, realMouse)
	if not ok or not mt then return end
	local oldIndex = rawget(mt, "__index")
	if type(oldIndex) ~= "function" then return end
	S.mouseOldIndex = oldIndex
	local ro = pcall(setreadonly, mt, false)
	mt.__index = function(self, k)
		if CONFIG.Hooks and S.aimActive and S.aimPos and F.silentAllows() then
			if k == "UnitRay" then
				local r = F.aimRay()
				if r then return r end
			elseif k == "Hit" then
				local r = F.aimRay()
				if r then
					local _, pos = Workspace:FindPartOnRayWithIgnoreList(r, F.buildIgnore(), false, true)
					return CFrame.new(pos)
				end
			elseif k == "Target" then
				local r = F.aimRay()
				if r then
					return (Workspace:FindPartOnRayWithIgnoreList(r, F.buildIgnore(), false, true))
				end
			end
		end
		return oldIndex(self, k)
	end
	if ro then pcall(setreadonly, mt, true) end
	S.mouseMetaHooked = true
end

-- MODO DIRECT (por defecto): sombrea funciones, metatable limpio
function F.installDirectHooks()
	if S.directHooksOK then return end
	pcall(function()
		local origRaycast = Workspace.Raycast
		if type(origRaycast) == "function" then
			local fn = function(self, origin, direction, params)
				if CALLER_CHECK and checkcaller() then return origRaycast(self, origin, direction, params) end
				if (S.pierceDepth or 0) > 0 then return origRaycast(self, origin, direction, params) end
				if F.pierceActive() then
					return F.pierceRaycast(origin, F.redirectDir(origin, direction), params)
				end
				if not F.silentAllows() then return origRaycast(self, origin, direction, params) end
				return origRaycast(self, origin, F.redirectDir(origin, direction), params)
			end
			if F.installHook(Workspace, "Raycast", fn) then
				S.raycastHook = fn
				S.directHooksOK = true
			end
		end
		local o1 = Workspace.FindPartOnRayWithIgnoreList
		if type(o1) == "function" then
			F.installHook(Workspace, "FindPartOnRayWithIgnoreList", function(self, ray, list, a, b)
				if CALLER_CHECK and checkcaller() then return o1(self, ray, list, a, b) end
				if (S.pierceDepth or 0) > 0 then return o1(self, ray, list, a, b) end
				if F.pierceActive() then
					return F.pierceRay(Ray.new(ray.Origin, F.redirectDir(ray.Origin, ray.Direction)), list, a, b)
				end
				if not F.silentAllows() then return o1(self, ray, list, a, b) end
				return o1(self, Ray.new(ray.Origin, F.redirectDir(ray.Origin, ray.Direction)), list, a, b)
			end)
		end
		local o2 = Workspace.FindPartOnRay
		if type(o2) == "function" then
			F.installHook(Workspace, "FindPartOnRay", function(self, ray, a, b, c)
				if CALLER_CHECK and checkcaller() then return o2(self, ray, a, b, c) end
				if not F.silentAllows() then return o2(self, ray, a, b, c) end
				return o2(self, Ray.new(ray.Origin, F.redirectDir(ray.Origin, ray.Direction)), a, b, c)
			end)
		end
		local o3 = Workspace.FindPartOnRayWithWhitelist
		if type(o3) == "function" then
			F.installHook(Workspace, "FindPartOnRayWithWhitelist", function(self, ray, list, a)
				if CALLER_CHECK and checkcaller() then return o3(self, ray, list, a) end
				if not F.silentAllows() then return o3(self, ray, list, a) end
				return o3(self, Ray.new(ray.Origin, F.redirectDir(ray.Origin, ray.Direction)), list, a)
			end)
		end
		local o4 = Workspace.Spherecast
		if type(o4) == "function" then
			F.installHook(Workspace, "Spherecast", function(self, origin, radius, direction, params)
				if CALLER_CHECK and checkcaller() then return o4(self, origin, radius, direction, params) end
				if not F.silentAllows() then return o4(self, origin, radius, direction, params) end
				return o4(self, origin, radius, F.redirectDir(origin, direction), params)
			end)
		end
		local o5 = Workspace.Blockcast
		if type(o5) == "function" then
			F.installHook(Workspace, "Blockcast", function(self, cf, size, direction, params)
				if CALLER_CHECK and checkcaller() then return o5(self, cf, size, direction, params) end
				if not F.silentAllows() then return o5(self, cf, size, direction, params) end
				return o5(self, cf, size, F.redirectDir(cf.Position, direction), params)
			end)
		end
		local o6 = Workspace.GetPartBoundsInBox
		if type(o6) == "function" then
			F.installHook(Workspace, "GetPartBoundsInBox", function(self, cf, size, params)
				if CALLER_CHECK and checkcaller() then return o6(self, cf, size, params) end
				if not (S.aimPos and CONFIG.SilentArea and F.silentAllows()) then return o6(self, cf, size, params) end
				return o6(self, CFrame.new(S.aimPos) * (cf - cf.Position), size, params)
			end)
		end
		local o7 = Workspace.GetPartBoundsInRadius
		if type(o7) == "function" then
			F.installHook(Workspace, "GetPartBoundsInRadius", function(self, pos, radius, params)
				if CALLER_CHECK and checkcaller() then return o7(self, pos, radius, params) end
				if not (S.aimPos and CONFIG.SilentArea and F.silentAllows()) then return o7(self, pos, radius, params) end
				return o7(self, S.aimPos, radius, params)
			end)
		end
		local c = F.getCam()
		if c then
			local ov = c.ScreenPointToRay
			if type(ov) == "function" then
				F.installHook(c, "ScreenPointToRay", function(self, x, y)
					local r = ov(self, x, y)
					if CALLER_CHECK and checkcaller() then return r end
					if not F.silentAllows() then return r end
					return Ray.new(r.Origin, F.redirectDir(r.Origin, r.Direction))
				end)
			end
			local ovp = c.ViewportPointToRay
			if type(ovp) == "function" then
				F.installHook(c, "ViewportPointToRay", function(self, x, y)
					local r = ovp(self, x, y)
					if CALLER_CHECK and checkcaller() then return r end
					if not F.silentAllows() then return r end
					return Ray.new(r.Origin, F.redirectDir(r.Origin, r.Direction))
				end)
			end
		end
		if S.mouseProxy then
			F.installHook(LocalPlayer, "GetMouse", function()
				if CALLER_CHECK and checkcaller() then return realMouse end
				if F.silentAllows() then return S.mouseProxy end
				return realMouse
			end)
		end
	end)
end

-- MODO META: hookmetamethod sobre __namecall
function F.installMetaHooks()
	if S.namecallHooked then return end
	pcall(function()
		local function body(self, ...)
			local m = getnamecallmethod()
			if CALLER_CHECK and checkcaller() then return S.oldNamecall(self, ...) end
			if m == "GetMouse" then
				if S.mouseProxy and S.aimActive and CONFIG.Hooks and F.silentAllows() then
					return S.mouseProxy
				end
				return S.oldNamecall(self, ...)
			end

			local silentOn = S.aimActive and S.aimPos and CONFIG.Hooks and F.silentAllows()

			if F.pierceActive() then
				if m == "Raycast" then
					local origin, direction, params = ...
					local dir = silentOn and F.redirectDir(origin, direction) or direction
					return F.pierceRaycast(origin, dir, params)
				elseif m == "Spherecast" then
					local origin, radius, direction, params = ...
					local dir = silentOn and F.redirectDir(origin, direction) or direction
					return F.pierceSphere(origin, radius, dir, params)
				elseif m == "Blockcast" then
					local cf, size, direction, params = ...
					local dir = silentOn and F.redirectDir(cf.Position, direction) or direction
					return F.pierceBlock(cf, size, dir, params)
				elseif m == "FindPartOnRayWithIgnoreList" then
					local ray, list, a, b = ...
					local dir = silentOn and F.redirectDir(ray.Origin, ray.Direction) or ray.Direction
					return F.pierceRay(Ray.new(ray.Origin, dir), list, a, b)
				elseif m == "FindPartOnRay" then
					local ray, a, b, c = ...
					local dir = silentOn and F.redirectDir(ray.Origin, ray.Direction) or ray.Direction
					return F.pierceRay(Ray.new(ray.Origin, dir), nil, a, b)
				end
			end

			if (S.aimActive and S.aimPos and CONFIG.Hooks) or State.CrosshairShiftLock then
				if m == "Raycast" then
					if not F.silentAllows() then return S.oldNamecall(self, ...) end
					local origin, direction, params = ...
					return S.oldNamecall(self, origin, F.redirectDir(origin, direction), params)
				elseif m == "Spherecast" then
					if not F.silentAllows() then return S.oldNamecall(self, ...) end
					local origin, radius, direction, params = ...
					return S.oldNamecall(self, origin, radius, F.redirectDir(origin, direction), params)
				elseif m == "Blockcast" then
					if not F.silentAllows() then return S.oldNamecall(self, ...) end
					local cfa, size, direction, params = ...
					return S.oldNamecall(self, cfa, size, F.redirectDir(cfa.Position, direction), params)
				elseif m == "FindPartOnRayWithIgnoreList" then
					if not F.silentAllows() then return S.oldNamecall(self, ...) end
					local ray, list, a, b = ...
					return S.oldNamecall(self, Ray.new(ray.Origin, F.redirectDir(ray.Origin, ray.Direction)), list, a, b)
				elseif m == "FindPartOnRay" then
					if not F.silentAllows() then return S.oldNamecall(self, ...) end
					local ray, a, b, c = ...
					return S.oldNamecall(self, Ray.new(ray.Origin, F.redirectDir(ray.Origin, ray.Direction)), a, b, c)
				elseif m == "FindPartOnRayWithWhitelist" then
					if not F.silentAllows() then return S.oldNamecall(self, ...) end
					local ray, list, a = ...
					return S.oldNamecall(self, Ray.new(ray.Origin, F.redirectDir(ray.Origin, ray.Direction)), list, a)
				elseif m == "ScreenPointToRay" or m == "ViewportPointToRay" then
					if not F.silentAllows() then return S.oldNamecall(self, ...) end
					local x, y = ...
					local r = S.oldNamecall(self, x, y)
					if typeof(r) == "Ray" then
						return Ray.new(r.Origin, F.redirectDir(r.Origin, r.Direction))
					end
					return r
				elseif m == "GetPartBoundsInBox" then
					if not (CONFIG.SilentArea and F.silentAllows()) then return S.oldNamecall(self, ...) end
					local cf, size, params = ...
					if typeof(cf) ~= "CFrame" then return S.oldNamecall(self, ...) end
					return S.oldNamecall(self, CFrame.new(S.aimPos) * (cf - cf.Position), size, params)
				elseif m == "GetPartBoundsInRadius" then
					if not (CONFIG.SilentArea and F.silentAllows()) then return S.oldNamecall(self, ...) end
					local pos, radius, params = ...
					if typeof(pos) ~= "Vector3" then return S.oldNamecall(self, ...) end
					return S.oldNamecall(self, S.aimPos, radius, params)
				end
			end
			return S.oldNamecall(self, ...)
		end

		local wrapped = body
		if typeof(newcclosure) == "function" then
			local o, w = pcall(newcclosure, body)
			if o and w then wrapped = w end
		end
		if typeof(getnamecallmethod) ~= "function" then error("no getnamecallmethod", 0) end
		if typeof(hookmetamethod) == "function" then
			local o, oldf = pcall(hookmetamethod, game, "__namecall", wrapped)
			if o and oldf then
				S.oldNamecall = oldf
				S.wrappedNamecall = wrapped
				S.namecallHooked = true
				return
			end
		end
		if typeof(getrawmetatable) == "function" then
			local okmt, mt = pcall(getrawmetatable, game)
			if okmt and mt and rawget(mt, "__namecall") then
				S.oldNamecall = rawget(mt, "__namecall")
				local ro = pcall(setreadonly, mt, false)
				local okSet = pcall(function() mt.__namecall = wrapped end)
				if ro then pcall(setreadonly, mt, true) end
				if okSet then
					S.wrappedNamecall = wrapped
					S.namecallHooked = true
					return
				end
				S.oldNamecall = nil
			end
		end
		error("no hook", 0)
	end)
end

function F.installSilentHooks()
	if S.namecallHooked or S.directHooksOK then return end
	buildMouseProxy()
	if CONFIG.HookMode == "Meta" then
		F.installMouseHook()
		F.installMetaHooks()
	end
	if not S.namecallHooked then
		F.installDirectHooks()
	end
end

function F.removeSilentHooks()
	if S.namecallHooked and S.oldNamecall then
		pcall(function()
			if typeof(hookmetamethod) == "function" then
				hookmetamethod(game, "__namecall", S.oldNamecall)
			elseif typeof(getrawmetatable) == "function" then
				local okmt, mt = pcall(getrawmetatable, game)
				if okmt and mt then
					pcall(setreadonly, mt, false)
					mt.__namecall = S.oldNamecall
					pcall(setreadonly, mt, true)
				end
			end
		end)
		S.namecallHooked = false
		S.oldNamecall = nil
		S.wrappedNamecall = nil
	end
	for i = #HOOKS, 1, -1 do
		local h = HOOKS[i]
		pcall(function()
			if h.mode == "hook" then hookfunction(h.obj[h.key], h.orig)
			else h.obj[h.key] = h.orig end
		end)
		HOOKS[i] = nil
	end
	S.hookKeys = {}
	S.directHooksOK = false
	S.raycastHook = nil
	if S.mouseMetaHooked and S.mouseOldIndex and realMouse then
		pcall(function()
			local ok, mt = pcall(getrawmetatable, realMouse)
			if ok and mt then
				pcall(setreadonly, mt, false)
				mt.__index = S.mouseOldIndex
				pcall(setreadonly, mt, true)
			end
		end)
		S.mouseMetaHooked = false
	end
end

if CONFIG.Hooks or CONFIG.IgnoreWallsShots then pcall(F.installSilentHooks) end

-- LOOP
function F.noteErr(e)
	if not S.stepErrShown then
		S.stepErrShown = true
		U.errLabel.Text = "Error: " .. tostring(e)
		U.errLabel.Visible = true
		warn("[FEKAS0] " .. tostring(e))
	end
end

function F.flyStep(dt)
	if not (State.Fly and S.flyBV and S.flyBV.Parent and S.flyHRP and S.flyHum) then return end
	if S.ghost then
		S.flyBV.Velocity = Vector3.zero
		return
	end
	local move = S.flyHum.MoveDirection
	local vert = (S.flyUp and 1 or 0) + (S.flyDown and -1 or 0)
	local speed = tonumber(CONFIG.FlySpeed) or 60
	if CONFIG.FlyMode == "Safe" then speed = math.min(speed, 60) end
	local vel = Vector3.new(0, vert * speed, 0)
	if move.Magnitude > 0.01 then
		local cam = F.getCam()
		if cam then
			local cf = cam.CFrame
			local right = cf.RightVector
			local fwd = cf.LookVector
			local flat = Vector3.new(fwd.X, 0, fwd.Z)
			if flat.Magnitude > 0.01 then
				flat = flat.Unit
			else
				local hf = S.flyHRP.CFrame.LookVector
				flat = Vector3.new(hf.X, 0, hf.Z)
				if flat.Magnitude > 0.001 then flat = flat.Unit else flat = Vector3.new(0, 0, -1) end
			end
			local dir = fwd * move:Dot(flat) + right * move:Dot(right)
			if dir.Magnitude > 0.001 then vel += dir.Unit * speed end
		else
			vel += move * speed
		end
	end
	local maxV = speed * 1.15
	if vel.Magnitude > maxV then vel = vel.Unit * maxV end
	S.flyBV.Velocity = vel
end

function F.rotateCamToward(curCF, fromDir, toDir, step)
	local axis = fromDir:Cross(toDir)
	local dot = math.clamp(fromDir:Dot(toDir), -1, 1)
	local ang = math.acos(dot)
	if ang < 1e-5 then return nil end
	if axis.Magnitude < 1e-5 then
		axis = curCF.UpVector
	else
		axis = axis.Unit
	end
	local s = math.min(ang, step)
	if s <= 0 then return nil end
	return CFrame.new(curCF.Position) * CFrame.fromAxisAngle(axis, s) * curCF.Rotation
end

function F.mouseAimApply(c, curCF, targetPos, alpha)
	if typeof(mousemoverel) ~= "function" then return false end
	local vp = c.ViewportSize
	if vp.X < 10 or vp.Y < 10 then return false end
	local rel = curCF:VectorToObjectSpace(targetPos - curCF.Position)
	local flat = math.sqrt(rel.X * rel.X + rel.Z * rel.Z)
	if flat < 1e-4 then return false end
	local yaw = math.atan2(rel.X, -rel.Z)
	local pitch = math.atan2(rel.Y, flat)
	local fov = math.rad(c.FieldOfView)
	local pxPerRad = (vp.Y * 0.5) / math.tan(fov * 0.5)
	local aspect = vp.X / math.max(vp.Y, 1)
	local lim = math.max(vp.X, vp.Y)
	local dx = math.clamp(yaw * pxPerRad * aspect * alpha, -lim, lim)
	local dy = math.clamp(-pitch * pxPerRad * alpha, -lim, lim)
	if math.abs(dx) < 0.4 and math.abs(dy) < 0.4 then return true end
	return (pcall(mousemoverel, dx, dy))
end

function F.camRestore()
	local c = F.getCam()
	if S.camSavedType and c and c.CameraType == Enum.CameraType.Scriptable then
		pcall(function() c.CameraType = S.camSavedType end)
	end
	S.camSavedType, S.camAnchorSubj, S.camAnchorOff = nil, nil, nil
	if S.mouseLocked then
		S.mouseLocked = false
		if S.mouseLockedPrev then
			pcall(function() UserInputService.MouseBehavior = S.mouseLockedPrev end)
		end
		S.mouseLockedPrev = nil
	end
end

function F.setCamMode(mode, auto)
	if S.camMode == mode then return end
	F.camRestore()
	S.camMode = mode
	S.camFail = 0
	S.camCheck = nil
	S.camAimPos = nil
	S.camAimChar = nil
	if mode == "silent" then
		CONFIG.Mode = "Silent"
		CONFIG.Hooks = true
		pcall(F.installSilentHooks)
	elseif CONFIG.Mode == "Silent" then
		CONFIG.Mode = "Vectored"
	end
	pcall(F.refreshModeUI)
	if U.engineBtn then
		U.engineBtn.Text = "Engine: " .. (CONFIG.AimEngine == "Auto" and "Auto" or (S.ENGINE_LABEL[mode] or "Auto"))
	end
	if auto then F.notify("Aim: " .. (S.ENGINE_LABEL[mode] or mode) .. " (auto)", mode ~= "silent") end
end

function F.camEscalate()
	if CONFIG.AimEngine ~= "Auto" then return end
	if S.camMode == "mouse" then
		F.setCamMode("cframe", true)
	elseif S.camMode == "cframe" then
		F.setCamMode("forced", true)
	elseif S.camMode == "forced" then
		F.setCamMode("silent", true)
	end
end

function F.camCheckStep(c)
	if not S.aimActive then S.camFail = 0; S.camCheck = nil; return end
	if not S.camCheck then return end
	if S.frameId - S.camCheck.frame > 2 then S.camCheck = nil; return end
	if S.camMode ~= "cframe" and S.camMode ~= "mouse" and S.camMode ~= "forced" then
		S.camCheck = nil; return
	end
	local look = c.CFrame.LookVector
	local ePre = math.deg(math.acos(math.clamp(look:Dot(S.camCheck.pre), -1, 1)))
	local ePost = math.deg(math.acos(math.clamp(look:Dot(S.camCheck.post), -1, 1)))
	S.camCheck = nil
	if ePost > ePre + 0.4 and ePost > 1.2 then
		S.camFail += 1
	else
		S.camFail = math.max(0, S.camFail - 1)
	end
	if S.camFail >= 12 then F.camEscalate() end
end

function F.fireRemote(tool)
	if not tool then return false end
	local ok, descs = pcall(function() return tool:GetDescendants() end)
	if not ok or not descs then return false end
	for _, d in ipairs(descs) do
		if d:IsA("RemoteEvent") then
			local n = F.norm(d.Name)
			for _, w in ipairs(S.FIRE_REMOTE_WORDS) do
				if n:find(w, 1, true) then
					if pcall(function() d:FireServer() end) then return true end
					break
				end
			end
		end
	end
	return false
end

function F.pressFire(hold)
	local method = CONFIG.AutoFireMethod or "Auto"
	local tool = F.heldTool()
	local vp = F.getViewport()
	local x = math.floor(vp.X * 0.5)
	local y = math.floor(vp.Y * 0.5)

	local function viaActivate()
		if tool then pcall(function() tool:Activate() end) end
	end

	local function viaClick()
		if typeof(mouse1press) == "function" and typeof(mouse1release) == "function" then
			if pcall(mouse1press) then
				task.spawn(function()
					task.wait(hold)
					pcall(mouse1release)
				end)
				return true
			end
		end
		if typeof(mouse1click) == "function" then
			if pcall(mouse1click) then return true end
		end
		if pcall(function()
			VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 0)
		end) then
			task.spawn(function()
				task.wait(hold)
				pcall(function()
					VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 0)
				end)
			end)
			return true
		end
		return false
	end

	if method == "Activate" then viaActivate(); return end
	if method == "Click" then if not viaClick() then viaActivate() end; return end
	if method == "Remote" then
		if os.clock() - (S.remoteLast or 0) > 0.05 and F.fireRemote(tool) then
			S.remoteLast = os.clock()
			return
		end
		if not viaClick() then viaActivate() end
		return
	end

	local fired = viaClick()
	viaActivate()
	if not fired then F.fireRemote(tool) end
end

function F.autoFireStep(target, alignDeg)
	if not CONFIG.AutoFire or not State.Aimbot then return end
	if (S.autoFireNext or 0) > os.clock() then return end
	if not target or not target.Parent then return end
	local tool = F.heldTool()
	if not tool then return end
	local sp = F.worldToScreen(target.Position)
	if not sp then return end
	if (sp - F.getAimPoint()).Magnitude > F.getFovPx() then return end
	local wallsGhost = S.ghost ~= nil and CONFIG.GhostFar and CONFIG.GhostFarWalls
	if CONFIG.AutoFireVisible and not wallsGhost and not F.hasLOS(target, 0.08) then return end
	if CONFIG.Mode == "Vectored" and S.camMode ~= "silent" and alignDeg > (CONFIG.AutoFireAlign or 4) then return end

	local now = os.clock()
	local hold = math.max(0.02, CONFIG.AutoFireHold or 0.05)
	S.autoFireNext = now + math.max(0.05, CONFIG.AutoFireDelay or 0.12)
	S.autoFireHoldUntil = now + hold
	S.autoShots += 1

	F.pressFire(hold)
end

function F.stepRaw(dt)
	if S.closing then return end
	T.dt = dt
	S.frameId += 1
	local c = F.getCam()
	if not c or not c.Parent then return end
	local vp = c.ViewportSize
	if vp.X < 1 or vp.Y < 1 then return end

	pcall(F.camCheckStep, c)
	pcall(F.animStep, dt)
	pcall(F.shiftLockStep, dt)
	if S.ghost then pcall(F.ghostCamStep, dt) end

	T.fpsFrames += 1
	T.fpsAccum += dt
	if T.fpsAccum >= 0.25 then
		T.fps = T.fpsFrames / T.fpsAccum
		T.fpsFrames = 0
		T.fpsAccum = 0
		local fpsTxt = tostring(math.floor(T.fps + 0.5))
		if U.fpsLabel and U.fpsLabel.Parent then U.fpsLabel.Text = "FPS: " .. fpsTxt end
		if U.fpsHud then
			U.fpsHud.Text = "FPS " .. fpsTxt .. (State.FpsUnlock and (" / cap " .. tostring(S.FPS_TARGET)) or "")
		end
	end

	if State.FpsUnlock then
		T.fpsRe += dt
		if T.fpsRe > 1 then T.fpsRe = 0; pcall(F.fpsSet, S.FPS_TARGET) end
	end

	T.calTimer += dt
	if T.calTimer > 0.35 then T.calTimer = 0; pcall(F.calibrateGui) end
	T.botTimer += dt
	if T.botTimer > 1.2 then T.botTimer = 0; pcall(F.scanBots) end
	T.roleTimer += dt
	if T.roleTimer > 0.7 then T.roleTimer = 0; pcall(F.roleStep) end
	T.teamDiscTimer += dt
	if T.teamDiscTimer > 2.0 then T.teamDiscTimer = 0; pcall(F.recomputeDisc) end
	T.toolScan += dt
	if T.toolScan > 1.2 then T.toolScan = 0; pcall(F.scanToolsFire) end

	if State.HighFps then pcall(F.hfStep, dt) end

	if State.Optimizer then
		T.optScan += dt
		if T.optScan > 15 then T.optScan = 0; pcall(F.optimizerSweep) end
		T.optDrain += dt
		if T.optDrain > 0.15 then
			T.optDrain = 0
			pcall(F.optimizerDrain, 250)
		end
	end

	if State.NightSky then
		T.nightScan += dt
		if T.nightScan > 0.6 then T.nightScan = 0; pcall(F.nightApply) end
	end

	if (CONFIG.Hooks or State.CrosshairShiftLock) and not S.namecallHooked and not S.directHooksOK then
		T.hookRetry += dt
		if T.hookRetry > 3 then T.hookRetry = 0; pcall(F.installSilentHooks) end
	end

	pcall(F.updateFilter)
	pcall(F.applyLayout)
	pcall(F.bypassStep, dt)
	pcall(F.guardStep, dt)

	if State.NoClip then pcall(F.noclipStep, dt) end
	if State.Spin then
		local alive = (S.spinAlign and S.spinAlign.Parent) or (S.spinGyro and S.spinGyro.Parent)
		if S.spinHum and alive then pcall(F.spinStep, dt) else pcall(F.startSpin) end
	end
	if State.Immortal then pcall(F.immortalStep) end
	if State.Hitbox then pcall(F.hitboxStep, dt) end

	local espBudget = S.plan and S.plan.espFps or 60
	local needEsp = true
	if espBudget < 60 then
		S.espSkip += 1
		needEsp = (S.espSkip % math.max(1, math.floor(60 / espBudget)) == 0)
	elseif (T.dt or 0) > 0.055 then
		S.espSkip += 1
		needEsp = (S.espSkip % 2 == 0)
	end
	if needEsp then
		local o1, e1 = pcall(F.updateESP)
		if not o1 then F.noteErr(e1) end
	end
	if S.ghost then pcall(F.drawGhostMarker) end

	if State.Fly then
		if S.flyBV and S.flyBV.Parent and S.flyHRP and S.flyHum then
			pcall(F.flyStep, dt)
		else
			pcall(F.startFly)
		end
	end

	if State.FastFire or State.NoReload then
		S.wpnT += dt
		if S.wpnT > 0.05 then S.wpnT = 0; pcall(F.applyWeapon) end
		T.weaponScan += dt
		if T.weaponScan > 1.0 then
			T.weaponScan = 0
			pcall(F.scanWeapon)
		end
	end
	if State.NoReload then
		S.reloadT += dt
		if S.reloadT > 0.1 then S.reloadT = 0; pcall(F.reloadAnimStep) end
	end

	T.pingTimer += dt
	if T.pingTimer > 1 then
		T.pingTimer = 0
		local o, v = pcall(function() return game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() end)
		T.cachedPing = o and (v / 1000) or 0
	end

	local firing = F.isFiring()
	local magnetFire = F.magnetTrigger()
	S.magnetFire = magnetFire

	if CONFIG.Magnet and CONFIG.MagnetTipo == "Enemies" then
		pcall(F.magnetStep, dt)
	end

	local vectored = (CONFIG.Mode == "Vectored")
	local modeOK = true
	if vectored and CONFIG.AimMode == "OnShoot" and not CONFIG.AutoFire then modeOK = firing end

	local active = (State.Aimbot and modeOK) or magnetFire
	S.aimActive = active

	if not active then
		if S.camSavedType or S.mouseLocked then F.camRestore() end
		S.camAimPos = nil
		S.camAimChar = nil
	end

	local aimPoint = F.getAimPoint()
	U.fovCircle.Visible = CONFIG.ShowFov and not CONFIG.StreamMode
	if U.fovCircle.Visible then U.fovCircle.Position = UDim2.fromOffset(aimPoint.X, aimPoint.Y) end

	local wantTarget = active or (State.Crosshair and State.CrosshairFollow)
	local target
	if wantTarget then
		local o2, t = pcall(F.findTarget)
		if not o2 then F.noteErr(t) else target = t end
	else
		S.dbgTargets, S.dbgInFov = 0, 0
	end
	S.curTarget = target

	U.fovStroke.Color = C.WHITE
	U.fovStroke.Transparency = target and 0.05 or 0.4

	if target and not CONFIG.StreamMode then
		local sp = F.worldToScreen(target.Position)
		U.lockDot.Visible = true
		if sp then U.lockDot.Position = UDim2.fromOffset(sp.X, sp.Y) end
	else
		U.lockDot.Visible = false
	end

	pcall(F.crosshairStep, dt)

	S.statusT += dt
	if S.statusT > 0.18 then
		S.statusT = 0
		if CONFIG.Debug then
			local hk = "fail"
			if S.namecallHooked then hk = "namecall" elseif S.directHooksOK then hk = "direct" end
			U.statusLabel.Text = string.format(
				"obj:%d fov:%d esp:%d bots:%d fire:%s | scr:%dx%d | hook:%s | eng:%s fail:%d | risk:%d | fps:%d",
				S.dbgTargets, S.dbgInFov, S.dbgEsp, #botCache, firing and "yes" or "no",
				SCREEN_SIZE.X, SCREEN_SIZE.Y, hk, S.camMode, S.camFail, S.adapt.risk, math.floor(T.fps + 0.5)
			)
			U.statusLabel.Visible = not CONFIG.StreamMode
		else
			local tags = {}
			if State.Aimbot then
				local t = "MASTER/" .. CONFIG.Mode
				if vectored then t = t .. "/" .. (S.ENGINE_LABEL[S.camMode] or "?") end
				if F.isMaxSpeed() then t = t .. " [LOCK]" end
				if CONFIG.AutoFire then t = t .. " [AF:" .. CONFIG.AutoFireMethod .. "]" end
				if vectored and CONFIG.AimMode == "OnShoot" and not CONFIG.AutoFire then
					t = t .. (firing and " [shoot]" or " [wait]")
				end
				tags[#tags + 1] = t
			end
			if CONFIG.Magnet then tags[#tags + 1] = "MAGNET " .. CONFIG.MagnetTipo end
			if State.Ghost then tags[#tags + 1] = "GHOST" end
			if State.Crosshair then tags[#tags + 1] = "XHAIR" end
			if State.CrosshairShiftLock then
				tags[#tags + 1] = S.shiftLockOn and "SHIFTLOCK LINK" or "SHIFTLOCK"
			end
			if CONFIG.IgnoreWallsShots then tags[#tags + 1] = "PIERCE" end
			if State.Fly then tags[#tags + 1] = "FLY" end
			if State.Speed then tags[#tags + 1] = "SPD" end
			if State.NoClip then tags[#tags + 1] = "NOCLIP" end
			if State.Spin then tags[#tags + 1] = "SPIN" end
			if State.Hitbox then tags[#tags + 1] = "HITBOX" end
			if State.FastFire then tags[#tags + 1] = "FASTFIRE" end
			if State.NoReload then tags[#tags + 1] = "NORELOAD" end
			if State.Immortal then tags[#tags + 1] = "IMMORTAL" end
			if State.HighFps then tags[#tags + 1] = "HFPS" end
			if State.Optimizer then tags[#tags + 1] = "OPT/" .. F.optLevel() end
			if State.NightSky then tags[#tags + 1] = "NIGHT" end
			if State.FpsUnlock then tags[#tags + 1] = "FPS 120" end
			if F.bypassOn() then tags[#tags + 1] = "BYPASS/" .. CONFIG.BypassLevel end
			tags[#tags + 1] = "TECHO/" .. (S.MODES[S.modeKey] and S.MODES[S.modeKey].name or "?")
			U.statusLabel.Text = "FEKAS0" .. (#tags > 0 and "  |  " .. table.concat(tags, "  ") or "")
			U.statusLabel.Visible = #tags > 0 and not CONFIG.StreamMode
		end
	end

	if not target then
		S.aimPos = nil
		S.camAimPos = nil
		S.camAimChar = nil
		return
	end

	local camPos = c.CFrame.Position
	local targetPos = target.Position
	local comp = math.clamp(CONFIG.Prediction + T.cachedPing * CONFIG.PingComp, 0, 0.35)
	if comp > 0 then
		local vel = target.AssemblyLinearVelocity
		if vel.Magnitude > 250 then vel = vel.Unit * 250 end
		targetPos = targetPos + vel * comp
	end

	S.aimPos = targetPos

	local engine = S.camMode
	if S.camAimChar ~= target or not S.camAimPos then
		S.camAimChar = target
		S.camAimPos = targetPos
	elseif (targetPos - S.camAimPos).Magnitude > 3 then
		S.camAimPos = targetPos
	else
		local k = math.clamp(dt * (CONFIG.AimSmooth or 26), 0.15, 1)
		S.camAimPos = S.camAimPos:Lerp(targetPos, k)
	end
	local camAim = S.camAimPos

	local curCF = c.CFrame
	local dir = camAim - curCF.Position
	local dist = dir.Magnitude
	if dist < 0.05 then return end
	dir = dir / dist

	local useMouseRay = CONFIG.AimAtMouse and not IS_MOBILE and engine ~= "mouse" and engine ~= "silent"
	local fromDir = curCF.LookVector
	if useMouseRay then
		local mp = F.mouseAbs()
		local okR, ray = pcall(c.ScreenPointToRay, c, mp.X, mp.Y)
		if okR and ray and ray.Direction.Magnitude > 0.001 then
			fromDir = ray.Direction.Unit
		end
	end

	local ang = math.acos(math.clamp(fromDir:Dot(dir), -1, 1))
	local alignDeg = math.deg(ang)

	pcall(F.autoFireStep, target, alignDeg)

	local magnetCam = magnetFire and CONFIG.MagnetTipo == "Camera"
	local doAim = (State.Aimbot and modeOK and vectored) or magnetCam
	if not doAim then return end
	if engine == "silent" then return end
	if ang < 0.0006 then return end

	local snap = F.isMaxSpeed()
	local alpha = F.speedAlpha(dt)
	if vectored then alpha = math.min(1, alpha * 1.6) end
	if snap then alpha = 1 end

	local step
	if ang < math.rad(2.5) then
		step = ang
	else
		step = ang * alpha
	end
	local maxStep = math.rad(CONFIG.AimSpeed * 4) * dt
	if step > maxStep then step = math.max(maxStep, ang * 0.02) end

	if engine == "mouse" then
		if not S.mouseLocked then
			local ok, mb = pcall(function() return UserInputService.MouseBehavior end)
			S.mouseLockedPrev = ok and mb or nil
			pcall(function() UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter end)
			S.mouseLocked = true
		end
		local probe2 = F.rotateCamToward(curCF, fromDir, dir, step)
		if probe2 then
			S.camCheck = { frame = S.frameId, pre = fromDir, post = probe2.LookVector }
		end
		if not F.mouseAimApply(c, curCF, camAim, alpha) then
			if probe2 then c.CFrame = probe2 end
		end
		return
	end

	if engine == "forced" then
		if c.CameraType ~= Enum.CameraType.Scriptable then
			S.camSavedType = S.camSavedType or c.CameraType
			pcall(function() c.CameraType = Enum.CameraType.Scriptable end)
			local subj0 = c.CameraSubject
			S.camAnchorSubj = (subj0 and subj0:IsA("BasePart")) and subj0.Position or nil
			S.camAnchorOff = S.camAnchorSubj and (curCF.Position - S.camAnchorSubj) or Vector3.new(0, 4, 10)
		end
		local subj = c.CameraSubject
		local base = curCF
		if subj and subj:IsA("BasePart") and S.camAnchorSubj and S.camAnchorOff then
			S.camAnchorSubj = subj.Position
			base = CFrame.new(subj.Position + S.camAnchorOff) * curCF.Rotation
		end
		local nc = F.rotateCamToward(base, fromDir, dir, step)
		if nc then
			c.CFrame = nc
			S.camCheck = { frame = S.frameId, pre = fromDir, post = nc.LookVector }
		end
		return
	end

	local newCF = F.rotateCamToward(curCF, fromDir, dir, step)
	if newCF then
		c.CFrame = newCF
		S.camCheck = { frame = S.frameId, pre = fromDir, post = newCF.LookVector }
	end
end

function F.step(dt)
	local o, e = pcall(F.stepRaw, dt)
	if not o then F.noteErr(e) end
end

pcall(function() RunService:UnbindFromRenderStep("FEKAS0Step") end)
pcall(function() RunService:UnbindFromRenderStep(STEP_NAME) end)
local boundOK = pcall(function()
	RunService:BindToRenderStep(STEP_NAME, Enum.RenderPriority.Last.Value, F.step)
end)
if not boundOK then F.bind(RunService.RenderStepped, F.step) end

pcall(function()
	game:BindToClose(function()
		pcall(F.saveConfig)
	end)
end)

pcall(F.captureBaseline)
pcall(F.scanBots)
pcall(F.scanToolsFire)
pcall(F.recomputeDisc)
print("[FEKAS0] v1.4.0 loaded")

ENV.FEKAS0Unload = function()
	S.closing = true
	pcall(function() RunService:UnbindFromRenderStep(STEP_NAME) end)
	pcall(function() RunService:UnbindFromRenderStep(GHOST_STEP) end)
	pcall(function() RunService:UnbindFromRenderStep("FEKAS0Step") end)
	pcall(function() RunService:UnbindFromRenderStep("FEKAS0GhostCam") end)
	for _, c in ipairs(CONNS) do pcall(function() c:Disconnect() end) end
	CONNS = {}
	pcall(F.removeSilentHooks)
	pcall(F.camRestore)
	pcall(F.ghostOff)
	pcall(F.unbindImmortal)
	pcall(F.noclipRestore)
	pcall(F.stopSpin)
	pcall(F.hitboxRestore)
	pcall(F.restoreWeapon, "fire")
	pcall(F.restoreWeapon, "reload")
	pcall(F.restoreWeapon, "reloadbool")
	pcall(F.restoreWeapon, "ammo")
	pcall(F.highFpsOff)
	pcall(F.optimizerOff)
	pcall(F.nightOff)
	pcall(F.fpsUnlockOff, true)
	pcall(F.stopFly)
	pcall(function() screenGui:Destroy() end)
	if ENV.FEKAS0Gui == screenGui then ENV.FEKAS0Gui = nil end
	ENV.FEKAS0Owned = nil
end

end, function(e)
	return tostring(e) .. "\n" .. debug.traceback("", 2)
end)

if not ok then
	print("[FEKAS0] ERROR: " .. tostring(err))
	local parents = {}
	local plr = game:GetService("Players").LocalPlayer
	local pg = plr and plr:FindFirstChildOfClass("PlayerGui")
	if pg then parents[#parents + 1] = pg end
	local o2, cg = pcall(function() return game:GetService("CoreGui") end)
	if o2 and cg then parents[#parents + 1] = cg end
	local o1, hui = pcall(function() return gethui() end)
	if o1 and hui then parents[#parents + 1] = hui end

	local holder = Instance.new("ScreenGui")
	holder.Name = "FEKAS0Err"
	holder.ResetOnSpawn = false
	holder.DisplayOrder = 2147483647

	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, -20, 0, 320)
	l.Position = UDim2.fromOffset(10, 60)
	l.BackgroundColor3 = Color3.fromRGB(45, 8, 18)
	l.BorderSizePixel = 0
	l.TextColor3 = Color3.fromRGB(255, 140, 160)
	l.Font = Enum.Font.Code
	l.TextSize = 12
	l.TextWrapped = true
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextYAlignment = Enum.TextYAlignment.Top
	l.Text = "[FEKAS0] " .. tostring(err)
	l.ZIndex = 9999
	l.Parent = holder

	for _, p in ipairs(parents) do
		pcall(function() holder.Parent = p end)
		if holder.Parent then break end
	end
	warn("[FEKAS0] " .. tostring(err))
end