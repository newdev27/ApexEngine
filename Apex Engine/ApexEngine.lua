local function safeService(name)
	local ok, svc = pcall(function() return game:GetService(name) end)
	return ok and svc or nil
end

local Players           = safeService("Players")
local RunService        = safeService("RunService")
local TweenService      = safeService("TweenService")
local UserInputService  = safeService("UserInputService")
local Lighting          = safeService("Lighting")
local HttpService       = safeService("HttpService")
local Debris            = safeService("Debris")
local ReplicatedStorage = safeService("ReplicatedStorage")

local LocalPlayer = Players and (Players.LocalPlayer or (function()
	local ok, sig = pcall(function() return Players:GetPropertyChangedSignal("LocalPlayer") end)
	if ok and sig and sig.Wait then pcall(function() sig:Wait() end) end
	return Players.LocalPlayer
end)())

local _env = nil
pcall(function()
	if type(getgenv) == "function" then
		_env = getgenv()
	end
end)
if type(_env) ~= "table" then _env = _G end

local _runtimeConnections = {}
local _guis = {}
local _unloaded = false

local function trackConnection(c)
	if c then
		_runtimeConnections[#_runtimeConnections + 1] = c
	end
	return c
end

local function sc(px)
	return math.max(1, math.floor(px))
end

local function GetParentGui()
	local ok, hui = pcall(function() return type(gethui) == "function" and gethui() or nil end)
	if ok and hui then return hui end
	local cg = safeService("CoreGui")
	if cg then
		local test = pcall(function()
			local f = Instance.new("Folder")
			f.Name = "_ProjectApexProbe"
			f.Parent = cg
			f:Destroy()
		end)
		if test then return cg end
	end
	if LocalPlayer then
		local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if pg then return pg end
		local okPg, waited = pcall(function() return LocalPlayer:WaitForChild("PlayerGui", 10) end)
		if okPg and waited then return waited end
	end
	return cg or _G
end

-- Cleanup old instances from prior runs
do
	local oldNames = {
		"ProjectApexLoader", "ProjectApexKey", "ProjectApexUI", "ProjectApexKeybinds",
		"ProjectApexNotices", "ProjectApexWM", "ProjectApexESP", "ProjectApexWorldESP",
		"ProjectApexC4ESP", "ProjectApexCH", "ProjectApexFOV", "ProjectApexSnapline",
		"ProjectApexBulletTracers", "ProjectApexSpecPrompt",
		"ApexEngineKey", "ApexEngineUI", "ApexKeybinds", "ApexNotices", "ApexWatermark",
		"ApexESP", "ApexFOV", "ApexCrosshair", "ApexSnapline", "ApexWorldESP",
		"ApexC4ESP", "ApexBulletTracers", "ApexSpecPrompt",
		"ApexMobileUI", "ApexMobileKey", "ApexMobileLoader", "ApexMobileWM",
		"ApexMobileESP", "ApexMobileWorldESP", "ApexMobileCH",
	}
	local parentGui = GetParentGui()
	for _, n in ipairs(oldNames) do
		pcall(function()
			local old = parentGui:FindFirstChild(n)
			if old then old:Destroy() end
		end)
	end
	pcall(function()
		local oldBlur = Lighting:FindFirstChild("ProjectApexBlur") or Lighting:FindFirstChild("ApexEngineBlur")
		if oldBlur then oldBlur:Destroy() end
	end)
	if type(_env.ProjectApexUnload) == "function" then
		pcall(_env.ProjectApexUnload)
	end
	if type(_env.ApexMobileUnload) == "function" then
		pcall(_env.ApexMobileUnload)
	end
	_unloaded = false
end

_env.project_apex_loaded = true
_env.apexengine_loaded = true
_env.apexengine_mobile_loaded = true

-- ── Game Identity ─────────────────────────────────────────
local GAME_IDS = {
	["131634900549298"] = "Brisk Survival",
}
local GAME_NAME = GAME_IDS[tostring(game.PlaceId)] or "Unknown"

-- ── Valuable Materials Theme Presets ──────────────────────
local MATERIAL_ORDER = { "Coal", "Copper", "Iron", "Gold", "Diamond", "Ruby", "Emerald" }

local MATERIAL_THEMES = {
	Coal = {
		Bg      = Color3.fromRGB(10, 10, 12),
		Panel   = Color3.fromRGB(18, 18, 22),
		Card    = Color3.fromRGB(18, 18, 22),
		Border  = Color3.fromRGB(42, 42, 48),
		Accent  = Color3.fromRGB(115, 118, 128),
		Neon    = Color3.fromRGB(145, 148, 160),
		Glow    = Color3.fromRGB(175, 178, 190),
		Text    = Color3.fromRGB(238, 238, 242),
		Dim     = Color3.fromRGB(122, 125, 136),
		On      = Color3.fromRGB(115, 118, 128),
		Off     = Color3.fromRGB(28, 28, 34),
		Success = Color3.fromRGB(80, 220, 120),
		Error   = Color3.fromRGB(235, 75, 85),
	},
	Copper = {
		Bg      = Color3.fromRGB(15, 10, 8),
		Panel   = Color3.fromRGB(26, 17, 13),
		Card    = Color3.fromRGB(26, 17, 13),
		Border  = Color3.fromRGB(68, 42, 30),
		Accent  = Color3.fromRGB(214, 118, 68),
		Neon    = Color3.fromRGB(238, 132, 76),
		Glow    = Color3.fromRGB(255, 158, 104),
		Text    = Color3.fromRGB(248, 241, 236),
		Dim     = Color3.fromRGB(156, 126, 110),
		On      = Color3.fromRGB(214, 118, 68),
		Off     = Color3.fromRGB(42, 27, 20),
		Success = Color3.fromRGB(80, 220, 120),
		Error   = Color3.fromRGB(240, 75, 80),
	},
	Iron = {
		Bg      = Color3.fromRGB(11, 13, 16),
		Panel   = Color3.fromRGB(20, 23, 28),
		Card    = Color3.fromRGB(20, 23, 28),
		Border  = Color3.fromRGB(52, 58, 68),
		Accent  = Color3.fromRGB(168, 180, 196),
		Neon    = Color3.fromRGB(196, 208, 224),
		Glow    = Color3.fromRGB(224, 234, 246),
		Text    = Color3.fromRGB(244, 247, 250),
		Dim     = Color3.fromRGB(130, 138, 150),
		On      = Color3.fromRGB(168, 180, 196),
		Off     = Color3.fromRGB(32, 37, 45),
		Success = Color3.fromRGB(80, 220, 120),
		Error   = Color3.fromRGB(235, 75, 85),
	},
	Gold = {
		Bg      = Color3.fromRGB(16, 13, 7),
		Panel   = Color3.fromRGB(28, 23, 12),
		Card    = Color3.fromRGB(28, 23, 12),
		Border  = Color3.fromRGB(76, 60, 24),
		Accent  = Color3.fromRGB(245, 196, 48),
		Neon    = Color3.fromRGB(255, 210, 56),
		Glow    = Color3.fromRGB(255, 228, 115),
		Text    = Color3.fromRGB(252, 248, 232),
		Dim     = Color3.fromRGB(162, 144, 96),
		On      = Color3.fromRGB(245, 196, 48),
		Off     = Color3.fromRGB(44, 36, 18),
		Success = Color3.fromRGB(80, 220, 120),
		Error   = Color3.fromRGB(240, 75, 80),
	},
	Diamond = {
		Bg      = Color3.fromRGB(8, 14, 18),
		Panel   = Color3.fromRGB(14, 25, 32),
		Card    = Color3.fromRGB(14, 25, 32),
		Border  = Color3.fromRGB(36, 72, 92),
		Accent  = Color3.fromRGB(86, 224, 255),
		Neon    = Color3.fromRGB(110, 234, 255),
		Glow    = Color3.fromRGB(168, 246, 255),
		Text    = Color3.fromRGB(242, 252, 255),
		Dim     = Color3.fromRGB(124, 168, 186),
		On      = Color3.fromRGB(86, 224, 255),
		Off     = Color3.fromRGB(22, 38, 48),
		Success = Color3.fromRGB(80, 220, 120),
		Error   = Color3.fromRGB(240, 75, 80),
	},
	Ruby = {
		Bg      = Color3.fromRGB(14, 8, 10),
		Panel   = Color3.fromRGB(24, 14, 18),
		Card    = Color3.fromRGB(24, 14, 18),
		Border  = Color3.fromRGB(64, 28, 38),
		Accent  = Color3.fromRGB(230, 46, 74),
		Neon    = Color3.fromRGB(255, 42, 76),
		Glow    = Color3.fromRGB(255, 96, 120),
		Text    = Color3.fromRGB(250, 240, 243),
		Dim     = Color3.fromRGB(154, 118, 128),
		On      = Color3.fromRGB(230, 46, 74),
		Off     = Color3.fromRGB(40, 20, 26),
		Success = Color3.fromRGB(80, 220, 120),
		Error   = Color3.fromRGB(255, 65, 80),
	},
	Emerald = {
		Bg      = Color3.fromRGB(8, 15, 11),
		Panel   = Color3.fromRGB(14, 26, 19),
		Card    = Color3.fromRGB(14, 26, 19),
		Border  = Color3.fromRGB(32, 68, 48),
		Accent  = Color3.fromRGB(42, 214, 124),
		Neon    = Color3.fromRGB(52, 242, 142),
		Glow    = Color3.fromRGB(115, 255, 178),
		Text    = Color3.fromRGB(240, 252, 245),
		Dim     = Color3.fromRGB(118, 162, 138),
		On      = Color3.fromRGB(42, 214, 124),
		Off     = Color3.fromRGB(20, 40, 29),
		Success = Color3.fromRGB(52, 242, 142),
		Error   = Color3.fromRGB(240, 75, 80),
	},
}

local T = {}
for k, v in pairs(MATERIAL_THEMES.Ruby) do
	T[k] = v
end

local _themeBindings = {}
local _themeListeners = {}
local CurrentMaterialTheme = "Ruby"

local function bindTheme(inst, prop, token)
	if not inst then return inst end
	_themeBindings[#_themeBindings + 1] = { inst = inst, prop = prop, token = token }
	pcall(function() inst[prop] = T[token] end)
	return inst
end

local function onThemeChanged(fn)
	_themeListeners[#_themeListeners + 1] = fn
end

-- ── UI Helpers ────────────────────────────────────────────
local Mono = Enum.Font.RobotoMono
local MonoBold = Enum.Font.RobotoMono

local function New(cls, props, kids)
	local okInst, o = pcall(Instance.new, cls)
	if not okInst or not o then return nil end
	for k, v in pairs(props or {}) do
		if k ~= "Parent" then
			pcall(function() o[k] = v end)
		end
	end
	for _, c in ipairs(kids or {}) do
		if c then pcall(function() c.Parent = o end) end
	end
	if props and props.Parent then
		pcall(function() o.Parent = props.Parent end)
	end
	if cls == "ScreenGui" then
		_guis[#_guis + 1] = o
	end
	return o
end

local function Corner(r, p)
	local c = New("UICorner", { CornerRadius = UDim.new(0, r) })
	if c and p then pcall(function() c.Parent = p end) end
	return c
end

local function Tween(o, t, props)
	if not o or not o.Parent then return end
	if t == 0 then
		for k, v in pairs(props) do
			pcall(function() o[k] = v end)
		end
		return
	end
	if TweenService then
		pcall(function()
			TweenService:Create(o, TweenInfo.new(t, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
		end)
	end
end

-- ── Flags & Widget Registry ───────────────────────────────
local ProjectApex = {
	Flags = {
		ui_theme = "Ruby",
		-- Combat: Aimbot & Silent Aim (Unified FOV)
		ab_enabled = false,
		ab_key = Enum.KeyCode.E,
		ab_part = "Head",
		ab_fov = 80,
		ab_maxdist = 1000,
		ab_predict = true,
		ab_smooth = 10,
		ab_lag_comp = 50,
		sa_enabled = false,
		sa_key = nil,
		sa_part = "Head",
		sa_fov_show = true,
		sa_predict = true,
		sa_vischeck = true,
		sa_bulletspeed = 2000,
		sa_lag_comp = 50,
		sa_lead_accel = true,
		-- Combat: Weapon & Triggerbot
		fr_enabled = false,
		fr_rpm = 600,
		no_recoil = false,
		no_spread = false,
		always_headshot = false,
		instant_bullet = false,
		tb_enabled = false,
		tb_key = Enum.KeyCode.CapsLock,
		tb_fov = 15,
		tb_delay = 50,
		tb_maxdist = 850,
		-- Visual: Player ESP
		esp_enabled = false,
		esp_box = true,
		esp_box_col = Color3.fromRGB(255, 255, 255),
		esp_name = true,
		esp_name_col = Color3.fromRGB(255, 255, 255),
		esp_health = true,
		esp_health_col = Color3.fromRGB(80, 255, 120),
		esp_dist = false,
		esp_maxdist = 1500,
		esp_textsize = 12,
		tc_enabled = true,
		-- Visual: Extra & Crosshair
		esp_chams = false,
		esp_fill_col = Color3.fromRGB(255, 60, 90),
		esp_fill_opacity = 50,
		esp_outline_col = Color3.fromRGB(255, 255, 255),
		esp_tracer = false,
		esp_tracer_col = Color3.fromRGB(0, 180, 255),
		esp_tracer_origin = "Bottom",
		crosshair_enabled = false,
		crosshair_col = Color3.fromRGB(255, 255, 255),
		crosshair_gap = 4,
		crosshair_size = 8,
		crosshair_thick = 1,
		-- World ESP
		wesp_harv = false,
		wesp_ore = false,
		wesp_sleepers = false,
		wesp_c4 = false,
		wesp_c4_alert = false,
		wesp_rockets = false,
		wesp_rocket_timer = true,
		wesp_maxdist = 1000,
		wesp_turrets = false,
		wesp_storage = false,
		wesp_beds = false,
		wesp_barricades = false,
		wesp_flags = false,
		wesp_other = false,
		-- World Environment
		w_fullbright = false,
		w_fullbright_key = nil,
		w_nofog = false,
		w_noshadows = false,
		w_ambient = false,
		w_ambient_col = Color3.fromRGB(120, 120, 160),
		w_bright = 2,
		w_forcetime = false,
		w_time = 14,
		w_notrees = false,
		w_nograss = false,
		w_bloom = false,
		w_bloom_int = 40,
		w_fovchanger = false,
		w_customfov = 70,
		-- Player Movement & Misc
		m_omnisprint = false,
		m_omnisprint_bonus = 0,
		m_fly = false,
		m_flyspeed = 20,
		m_spectate = false,
		m_spectate_target = "",
		m_freecam = false,
		m_freecam_key = Enum.KeyCode.V,
		m_freecam_speed = 50,
		m_noclip = false,
		m_xray = false,
		m_xray_key = nil,
		m_xray_trans = 85,
		m_zoom = false,
		m_zoom_key = Enum.KeyCode.Z,
		m_zoom_fov = 20,
		-- ViewModel
		vm_enabled = false,
		vm_material = "Forcefield",
		vm_color = "Cyan",
		vm_transparency = 0,
		-- Interface & Config
		hide_key = Enum.KeyCode.RightShift,
		m_watermark = true,
		m_keybind_list = true,
		cfg_sel = "default",
		cfg_autoload = false,
	},
	ToggleKey = Enum.KeyCode.RightShift,
}

local Flags = ProjectApex.Flags
local _widgetRegistry = {}

local function setFlag(flagKey, val)
	if not flagKey then return end
	local w = _widgetRegistry[flagKey]
	if w and w.Set then
		w.Set(val)
	else
		Flags[flagKey] = val
	end
end

local function applyMaterialTheme(name)
	local preset = MATERIAL_THEMES[name]
	if not preset then return end
	CurrentMaterialTheme = name
	Flags.ui_theme = name
	for k, v in pairs(preset) do
		T[k] = v
	end
	for i = #_themeBindings, 1, -1 do
		local b = _themeBindings[i]
		if b.inst and b.inst.Parent then
			pcall(function() b.inst[b.prop] = T[b.token] end)
		else
			table.remove(_themeBindings, i)
		end
	end
	for _, fn in ipairs(_themeListeners) do
		pcall(fn, name, T)
	end
end

ProjectApex.ApplyTheme = applyMaterialTheme

-- ── File & Key Helpers ────────────────────────────────────
local KEY_FILE  = "ProjectApex/key.dat"
local HWID_FILE = "ProjectApex/hwid.dat"
local LEGACY_KEY_FILE  = "ApexEngine/key.dat"
local LEGACY_HWID_FILE = "ApexEngine/hwid.dat"
local KEYS_URL  = "https://raw.githubusercontent.com/newdev27/ApexEngine/main/Apex%20Engine/keys.json"
local SALT      = "AX_br27_$3cr3t_2k25"
local CHARS     = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
local DISCORD_INVITE = "discord.gg/apexengine"

local TIER_LABELS = {
	MN = "30 Minutes",
	HR = "1 Hour",
	DY = "1 Day",
	FR = "Trial",
	WK = "7 Days",
	MO = "1 Month",
	YR = "1 Year",
	LT = "Lifetime",
}

local ActiveKeyInfo = {
	key = "APEX-DEMO-KEY",
	tier = "LT",
	tierLabel = "Lifetime",
	expiresAt = nil,
}

local function getHWID()
	local ok, id = pcall(function() return tostring(game:GetService("RbxAnalyticsService"):GetClientId()) end)
	local uid = (LocalPlayer and LocalPlayer.UserId) or 0
	return (ok and id or "unknown") .. "_" .. tostring(uid)
end

local function ensureFolderTree(filePath)
	if type(makefolder) ~= "function" then return end
	local clean = tostring(filePath):gsub("\\", "/")
	local parts = {}
	for part in clean:gmatch("[^/]+") do
		parts[#parts + 1] = part
	end
	local cur = ""
	for i = 1, #parts - 1 do
		cur = (cur == "") and parts[i] or (cur .. "/" .. parts[i])
		local exists = false
		if type(isfolder) == "function" then
			local okF, isF = pcall(isfolder, cur)
			exists = okF and isF == true
		end
		if not exists then
			pcall(makefolder, cur)
		end
	end
end

local function readFile(p)
	if type(readfile) ~= "function" then return nil end
	local exists = true
	if type(isfile) == "function" then
		local okEx, ex = pcall(isfile, p)
		exists = okEx and ex == true
	end
	if not exists then return nil end
	local ok, d = pcall(readfile, p)
	return (ok and type(d) == "string") and d or nil
end

local function writeFile(p, d)
	if type(writefile) ~= "function" then return false end
	ensureFolderTree(p)
	local ok = pcall(writefile, p, d)
	return ok == true
end

local function validFormat(k)
	return k ~= nil and type(k) == "string"
		and k:match("^APEX%-[A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9]%-[A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9]%-[A-Z0-9][A-Z0-9]$") ~= nil
end

local function verifyChecksum(k)
	local body = k:sub(1, -4)
	local exp = k:sub(-2)
	local hash = 5381
	local str = body .. SALT
	for i = 1, #str do
		hash = ((hash * 33) + string.byte(str, i)) % 1048576
	end
	local c1 = CHARS:sub((hash % #CHARS) + 1, (hash % #CHARS) + 1)
	local c2 = CHARS:sub((math.floor(hash / #CHARS) % #CHARS) + 1, (math.floor(hash / #CHARS) % #CHARS) + 1)
	return (c1 .. c2) == exp
end

local function fetchKeys()
	local url = KEYS_URL .. "?t=" .. tostring(os.time())
	local raw = nil
	local hasHttpGet, httpGetFn = pcall(function() return game.HttpGet end)
	if hasHttpGet and type(httpGetFn) == "function" then
		local ok, out = pcall(function() return game:HttpGet(url) end)
		if ok and type(out) == "string" then raw = out end
	elseif type(request) == "function" then
		local ok, resp = pcall(function() return request({ Url = url, Method = "GET" }) end)
		if ok and type(resp) == "table" and type(resp.Body) == "string" then raw = resp.Body end
	elseif type(http_request) == "function" then
		local ok, resp = pcall(function() return http_request({ Url = url, Method = "GET" }) end)
		if ok and type(resp) == "table" and type(resp.Body) == "string" then raw = resp.Body end
	end
	if not raw or raw == "" then return nil end
	local ok, res = pcall(function() return HttpService:JSONDecode(raw) end)
	if ok and type(res) == "table" and type(res.keys) == "table" then
		return res.keys
	end
	return nil
end

local function isExpired(entry)
	if entry.expires_at == nil or entry.expires_at == false then return false end
	return os.time() > entry.expires_at
end

local function resolveTierLabel(k, entry)
	if entry and type(entry.tier) == "string" and entry.tier ~= "" then
		return TIER_LABELS[entry.tier:upper()] or entry.tier
	end
	local code = tostring(k or ""):sub(6, 7):upper()
	return TIER_LABELS[code] or "Standard"
end

local function JoinDiscord()
	local code = DISCORD_INVITE:match("discord%.gg/([%w]+)") or DISCORD_INVITE
	local copy = setclipboard or toclipboard
	if copy then pcall(copy, "https://discord.gg/" .. code) end
	local req = request or (syn and syn.request) or (http and http.request)
	if req then
		pcall(req, {
			Url = "http://127.0.0.1:6463/rpc?v=1",
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json", ["Origin"] = "https://discord.com" },
			Body = HttpService:JSONEncode({ cmd = "INVITE_BROWSER", args = { code = code }, nonce = HttpService:GenerateGUID(false) }),
			Timeout = 2,
		})
	end
end

local function validateKey(inputKey)
	inputKey = tostring(inputKey or ""):upper():gsub("%s+", "")
	if inputKey == "" then
		return false, "Enter a key first."
	end
	if not validFormat(inputKey) then
		return false, "Invalid format (APEX-XXXXXX-XXXXXX-XX)."
	end
	local code = inputKey:sub(6, 7)
	if not TIER_LABELS[code] then
		return false, "Unknown key duration code."
	end
	if not verifyChecksum(inputKey) then
		return false, "Invalid key checksum."
	end

	local keys = fetchKeys()
	if not keys then
		return false, "Could not reach key server."
	end

	local entry = keys[inputKey]
	if not entry then
		return false, "Key not found."
	end
	if entry.blocked then
		return false, "This key has been revoked."
	end
	if isExpired(entry) then
		return false, "Key expired. Renew at discord.gg/apexengine"
	end

	local hwid = getHWID()
	if entry.hwid ~= nil and entry.hwid ~= "" and entry.hwid ~= hwid then
		return false, "HWID mismatch (locked to another device)."
	end

	writeFile(KEY_FILE, inputKey)
	writeFile(HWID_FILE, hwid)
	return true, "OK", {
		key = inputKey,
		tier = (entry.tier or code):upper(),
		tierLabel = resolveTierLabel(inputKey, entry),
		expiresAt = entry.expires_at,
	}
end

-- ══════════════════════════════════════════════════════════
-- 1. LOADING SCREEN (Fast & Non-Blocking)
-- ══════════════════════════════════════════════════════════
do
	local loadGui = New("ScreenGui", {
		Name = "ProjectApexLoader",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 1000,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
		Parent = GetParentGui(),
	})

	local backdrop = New("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.45,
		BorderSizePixel = 0,
		ZIndex = 1,
		Parent = loadGui,
	})

	local loadBox = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(sc(320), sc(172)),
		BackgroundColor3 = T.Bg,
		BorderSizePixel = 0,
		ZIndex = 2,
		Parent = loadGui,
	})
	Corner(sc(4), loadBox)
	New("UIStroke", {
		Color = T.Border,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = loadBox,
	})

	local titleRow = New("Frame", {
		Size = UDim2.new(1, -sc(24), 0, sc(22)),
		Position = UDim2.fromOffset(sc(12), sc(12)),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = loadBox,
	})
	local lApex = New("TextLabel", {
		Text = "Project Apex",
		BackgroundTransparency = 1,
		Font = MonoBold,
		TextSize = sc(13),
		TextColor3 = T.Neon,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutomaticSize = Enum.AutomaticSize.X,
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.new(0, 0, 1, 0),
		ZIndex = 3,
		Parent = titleRow,
	})
	local lSub = New("TextLabel", {
		Text = " | Loader",
		BackgroundTransparency = 1,
		Font = Mono,
		TextSize = sc(11),
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutomaticSize = Enum.AutomaticSize.X,
		Position = UDim2.fromOffset(sc(96), 0),
		Size = UDim2.new(0, 0, 1, 0),
		ZIndex = 3,
		Parent = titleRow,
	})
	task.defer(function()
		if lApex and lSub then
			lSub.Position = UDim2.fromOffset(lApex.TextBounds.X, 0)
		end
	end)

	New("Frame", {
		Size = UDim2.new(1, -sc(24), 0, 1),
		Position = UDim2.fromOffset(sc(12), sc(38)),
		BackgroundColor3 = T.Border,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = loadBox,
	})

	local initLabel = New("TextLabel", {
		Text = "Initializing",
		BackgroundTransparency = 1,
		Font = Mono,
		TextSize = sc(11),
		TextColor3 = T.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(sc(12), sc(48)),
		Size = UDim2.new(1, -sc(64), 0, sc(16)),
		ZIndex = 3,
		Parent = loadBox,
	})

	local pctLabel = New("TextLabel", {
		Text = "0%",
		BackgroundTransparency = 1,
		Font = Mono,
		TextSize = sc(11),
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.new(1, -sc(52), 0, sc(48)),
		Size = UDim2.fromOffset(sc(40), sc(16)),
		ZIndex = 3,
		Parent = loadBox,
	})

	local barBg = New("Frame", {
		Position = UDim2.fromOffset(sc(12), sc(70)),
		Size = UDim2.new(1, -sc(24), 0, sc(10)),
		BackgroundColor3 = T.Panel,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = loadBox,
	})
	Corner(sc(3), barBg)
	New("UIStroke", {
		Color = T.Border,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = barBg,
	})

	local barFill = New("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = T.Neon,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = barBg,
	})
	Corner(sc(3), barFill)

	local detailLabel = New("TextLabel", {
		Text = "Preparing Project Apex modules...",
		BackgroundTransparency = 1,
		Font = Mono,
		TextSize = sc(10),
		TextColor3 = T.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(sc(12), sc(90)),
		Size = UDim2.new(1, -sc(24), 0, sc(24)),
		ZIndex = 3,
		Parent = loadBox,
	})

	local steps = {
		{ p = 0.35, txt = "Initializing", sub = "Checking environment..." },
		{ p = 0.70, txt = "Initializing", sub = "Loading UI & caches..." },
		{ p = 1.00, txt = "Complete",     sub = "Ready." },
	}

	for _, st in ipairs(steps) do
		initLabel.Text = st.txt
		detailLabel.Text = st.sub
		pctLabel.Text = tostring(math.floor(st.p * 100)) .. "%"
		Tween(barFill, 0.12, { Size = UDim2.new(st.p, 0, 1, 0) })
		task.wait(0.12)
	end

	Tween(backdrop, 0.12, { BackgroundTransparency = 1 })
	task.wait(0.12)
	loadGui:Destroy()
end

-- ══════════════════════════════════════════════════════════
-- 2. KEY SYSTEM & VALIDATION UI
-- ══════════════════════════════════════════════════════════
do
	local authed = false
	local savedKey = readFile(KEY_FILE) or readFile(LEGACY_KEY_FILE)
	local savedHwid = readFile(HWID_FILE) or readFile(LEGACY_HWID_FILE)
	if savedKey and savedKey ~= "" and savedHwid == getHWID() then
		local ok, _, info = validateKey(savedKey)
		if ok and info then
			ActiveKeyInfo = info
			authed = true
		end
	end

	if not authed then
		local done = false
		local kg = New("ScreenGui", {
			Name = "ProjectApexKey",
			ResetOnSpawn = false,
			IgnoreGuiInset = true,
			DisplayOrder = 999,
			ZIndexBehavior = Enum.ZIndexBehavior.Global,
			Parent = GetParentGui(),
		})

		New("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.45,
			BorderSizePixel = 0,
			ZIndex = 1,
			Parent = kg,
		})

		local win = New("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(sc(320), sc(186)),
			BackgroundColor3 = T.Bg,
			BorderSizePixel = 0,
			ZIndex = 2,
			Parent = kg,
		})
		Corner(sc(4), win)
		New("UIStroke", {
			Color = T.Border,
			Thickness = 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = win,
		})

		local kHeader = New("Frame", {
			Size = UDim2.new(1, 0, 0, sc(33)),
			BackgroundTransparency = 1,
			ZIndex = 3,
			Parent = win,
		})

		local kApex = New("TextLabel", {
			Text = "Project Apex",
			BackgroundTransparency = 1,
			Font = MonoBold,
			TextSize = sc(13),
			TextColor3 = T.Neon,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutomaticSize = Enum.AutomaticSize.X,
			Position = UDim2.fromOffset(sc(12), sc(10)),
			Size = UDim2.new(0, 0, 0, sc(20)),
			ZIndex = 3,
			Parent = kHeader,
		})

		local kMob = New("TextLabel", {
			Text = " | Key Validation",
			BackgroundTransparency = 1,
			Font = Mono,
			TextSize = sc(11),
			TextColor3 = T.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			AutomaticSize = Enum.AutomaticSize.X,
			Position = UDim2.fromOffset(sc(104), sc(10)),
			Size = UDim2.new(0, 0, 0, sc(20)),
			ZIndex = 3,
			Parent = kHeader,
		})

		task.defer(function()
			if kApex and kMob then
				kMob.Position = UDim2.fromOffset(sc(12) + kApex.TextBounds.X, sc(10))
			end
		end)

		do
			local dragging, dragStart, winStart
			kHeader.InputBegan:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					dragStart = i.Position
					winStart = win.Position
				end
			end)
			local c1 = UserInputService.InputChanged:Connect(function(i)
				if not dragging then return end
				if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
					local d = i.Position - dragStart
					win.Position = UDim2.new(winStart.X.Scale, winStart.X.Offset + d.X, winStart.Y.Scale, winStart.Y.Offset + d.Y)
				end
			end)
			local c2 = UserInputService.InputEnded:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
					dragging = false
				end
			end)
			kg.Destroying:Connect(function()
				c1:Disconnect()
				c2:Disconnect()
			end)
		end

		New("Frame", {
			Size = UDim2.new(1, -sc(24), 0, 1),
			Position = UDim2.fromOffset(sc(12), sc(33)),
			BackgroundColor3 = T.Border,
			BorderSizePixel = 0,
			ZIndex = 3,
			Parent = win,
		})

		local box = New("TextBox", {
			BackgroundColor3 = T.Panel,
			BorderSizePixel = 0,
			ClearTextOnFocus = false,
			Font = Mono,
			TextSize = sc(11),
			PlaceholderText = "APEX-XXXXXX-XXXXXX-XX",
			PlaceholderColor3 = T.Dim,
			Text = savedKey or "",
			TextColor3 = T.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			Size = UDim2.new(1, -sc(24), 0, sc(34)),
			Position = UDim2.fromOffset(sc(12), sc(44)),
			ZIndex = 3,
			Parent = win,
		})
		Corner(sc(3), box)
		local boxStroke = New("UIStroke", {
			Color = T.Border,
			Thickness = 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = box,
		})
		New("UIPadding", { PaddingLeft = UDim.new(0, sc(8)), PaddingRight = UDim.new(0, sc(8)), Parent = box })

		box.Focused:Connect(function()
			Tween(boxStroke, 0.12, { Color = T.Accent })
		end)
		box.FocusLost:Connect(function()
			Tween(boxStroke, 0.12, { Color = T.Border })
		end)

		local statusLbl = New("TextLabel", {
			BackgroundTransparency = 1,
			Font = Mono,
			TextSize = sc(10),
			TextColor3 = T.Dim,
			Text = "Enter your access key to continue.",
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Size = UDim2.new(1, -sc(24), 0, sc(16)),
			Position = UDim2.fromOffset(sc(12), sc(84)),
			ZIndex = 3,
			Parent = win,
		})

		local submitBtn = New("TextButton", {
			BackgroundColor3 = T.Accent,
			AutoButtonColor = false,
			Text = "Verify Key",
			Font = MonoBold,
			TextSize = sc(11),
			TextColor3 = T.Text,
			Size = UDim2.new(0.46, -sc(10), 0, sc(32)),
			Position = UDim2.fromOffset(sc(12), sc(110)),
			ZIndex = 3,
			Parent = win,
		})
		Corner(sc(3), submitBtn)

		local getKeyBtn = New("TextButton", {
			BackgroundColor3 = T.Panel,
			AutoButtonColor = false,
			Text = "Get Key",
			Font = Mono,
			TextSize = sc(11),
			TextColor3 = T.Text,
			Size = UDim2.new(0.28, -sc(6), 0, sc(32)),
			Position = UDim2.new(0.46, sc(6), 0, sc(110)),
			ZIndex = 3,
			Parent = win,
		})
		Corner(sc(3), getKeyBtn)
		New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = getKeyBtn })

		local clearBtn = New("TextButton", {
			BackgroundColor3 = T.Panel,
			AutoButtonColor = false,
			Text = "Clear",
			Font = Mono,
			TextSize = sc(11),
			TextColor3 = T.Dim,
			Size = UDim2.new(0.26, -sc(10), 0, sc(32)),
			Position = UDim2.new(0.74, sc(4), 0, sc(110)),
			ZIndex = 3,
			Parent = win,
		})
		Corner(sc(3), clearBtn)
		New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = clearBtn })

		local discordFooter = New("TextButton", {
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = DISCORD_INVITE .. "  (Click to copy)",
			Font = Mono,
			TextSize = sc(9),
			TextColor3 = T.Dim,
			Size = UDim2.new(1, -sc(24), 0, sc(16)),
			Position = UDim2.fromOffset(sc(12), sc(152)),
			ZIndex = 3,
			Parent = win,
		})
		discordFooter.Activated:Connect(function()
			task.spawn(JoinDiscord)
			discordFooter.Text = "Discord invite copied to clipboard!"
			discordFooter.TextColor3 = T.Accent
			task.delay(2, function()
				if discordFooter and discordFooter.Parent then
					discordFooter.Text = DISCORD_INVITE .. "  (Click to copy)"
					discordFooter.TextColor3 = T.Dim
				end
			end)
		end)

		local function completeAuth(info)
			ActiveKeyInfo = info
			statusLbl.Text = "Authenticated (" .. tostring(info.tierLabel) .. ")"
			statusLbl.TextColor3 = T.Success
			task.delay(0.2, function()
				kg:Destroy()
				done = true
			end)
		end

		local submitting = false
		local function doVerify()
			if submitting then return end
			local rawKey = box.Text:match("^%s*(.-)%s*$")
			submitting = true
			statusLbl.Text = "Validating key..."
			statusLbl.TextColor3 = T.Dim
			task.spawn(function()
				local ok, msg, info = validateKey(rawKey)
				if ok and info then
					completeAuth(info)
				else
					statusLbl.Text = msg or "Invalid key."
					statusLbl.TextColor3 = T.Error
					local orig = win.Position
					for _, ox in ipairs({ -5, 5, -3, 3, 0 }) do
						win.Position = UDim2.new(orig.X.Scale, orig.X.Offset + ox, orig.Y.Scale, orig.Y.Offset)
						task.wait(0.03)
					end
					submitting = false
				end
			end)
		end

		submitBtn.Activated:Connect(doVerify)
		box.FocusLost:Connect(function(enter)
			if enter then doVerify() end
		end)
		getKeyBtn.Activated:Connect(function()
			task.spawn(JoinDiscord)
			statusLbl.Text = "Discord link copied! Get your key there."
			statusLbl.TextColor3 = T.Accent
		end)
		clearBtn.Activated:Connect(function()
			box.Text = ""
			statusLbl.Text = "Cleared."
			statusLbl.TextColor3 = T.Dim
		end)

		repeat task.wait(0.05) until done
	end
end

-- ══════════════════════════════════════════════════════════
-- 3. MAIN PORTRAIT UI
-- ══════════════════════════════════════════════════════════
local rootGui = New("ScreenGui", {
	Name = "ProjectApexUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Global,
	Parent = GetParentGui(),
})

local PANEL_W, PANEL_H = 380, 540
local panel = New("Frame", {
	Name = "ProjectApexPanel",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(PANEL_W, PANEL_H),
	BackgroundColor3 = T.Bg,
	BorderSizePixel = 0,
	ClipsDescendants = true,
	ZIndex = 10,
	Visible = true,
	Parent = rootGui,
})
bindTheme(panel, "BackgroundColor3", "Bg")
Corner(sc(4), panel)
local panelStroke = New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = panel })
bindTheme(panelStroke, "Color", "Border")

local panelScale = New("UIScale", { Parent = panel })
do
	local function updateScale()
		local cam = workspace.CurrentCamera
		if not cam then return end
		local v = cam.ViewportSize
		local s = math.min((v.X - 20) / PANEL_W, (v.Y - 20) / PANEL_H, 1.15)
		panelScale.Scale = math.max(0.55, s)
	end
	updateScale()
	local cam = workspace.CurrentCamera
	if cam then
		trackConnection(cam:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale))
	end
end

-- PC Toggle Keybind (RightShift default, customizable in Config tab)
trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
	if _unloaded then return end
	if gp or UserInputService:GetFocusedTextBox() then return end
	if input.KeyCode == ProjectApex.ToggleKey then
		panel.Visible = not panel.Visible
	end
end))

-- Top Bar
local TOP = sc(28)
local topBar = New("Frame", {
	Size = UDim2.new(1, 0, 0, TOP),
	BackgroundColor3 = T.Bg,
	BorderSizePixel = 0,
	ZIndex = 11,
	Parent = panel,
})
bindTheme(topBar, "BackgroundColor3", "Bg")

local topLine = New("Frame", {
	Size = UDim2.new(1, 0, 0, 1),
	Position = UDim2.new(0, 0, 1, -1),
	BackgroundColor3 = T.Border,
	BorderSizePixel = 0,
	ZIndex = 12,
	Parent = topBar,
})
bindTheme(topLine, "BackgroundColor3", "Border")

local titleApex = New("TextLabel", {
	Text = "Project Apex",
	BackgroundTransparency = 1,
	Font = MonoBold,
	TextSize = sc(12),
	TextColor3 = T.Neon,
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.new(0, 0, 0, TOP),
	Position = UDim2.fromOffset(sc(10), 0),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	ZIndex = 12,
	Parent = topBar,
})
bindTheme(titleApex, "TextColor3", "Neon")

local titleSub = New("TextLabel", {
	Text = " | Full Build",
	BackgroundTransparency = 1,
	Font = Mono,
	TextSize = sc(10),
	TextColor3 = T.Dim,
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.new(0, 0, 0, TOP),
	Position = UDim2.fromOffset(sc(98), 0),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	ZIndex = 12,
	Parent = topBar,
})
bindTheme(titleSub, "TextColor3", "Dim")

local themeBadge = New("TextLabel", {
	Text = "[" .. CurrentMaterialTheme:upper() .. "]",
	BackgroundTransparency = 1,
	Font = MonoBold,
	TextSize = sc(9),
	TextColor3 = T.Accent,
	AutomaticSize = Enum.AutomaticSize.X,
	AnchorPoint = Vector2.new(1, 0.5),
	Position = UDim2.new(1, -sc(10), 0.5, 0),
	Size = UDim2.new(0, 0, 0, sc(16)),
	TextXAlignment = Enum.TextXAlignment.Right,
	ZIndex = 12,
	Parent = topBar,
})
bindTheme(themeBadge, "TextColor3", "Accent")
onThemeChanged(function(name)
	if themeBadge and themeBadge.Parent then
		themeBadge.Text = "[" .. tostring(name):upper() .. "]"
	end
end)

task.defer(function()
	if titleApex and titleSub then
		titleSub.Position = UDim2.fromOffset(sc(10) + titleApex.TextBounds.X, 0)
	end
end)

trackConnection(titleApex:GetPropertyChangedSignal("TextBounds"):Connect(function()
	if titleSub then
		titleSub.Position = UDim2.fromOffset(sc(10) + titleApex.TextBounds.X, 0)
	end
end))

-- Drag Portrait Window
do
	local dragging, dragStart, panStart
	topBar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = i.Position
			panStart = panel.Position
		end
	end)
	trackConnection(UserInputService.InputChanged:Connect(function(i)
		if not dragging then return end
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
			local d = i.Position - dragStart
			panel.Position = UDim2.new(panStart.X.Scale, panStart.X.Offset + d.X, panStart.Y.Scale, panStart.Y.Offset + d.Y)
		end
	end))
	trackConnection(UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end))
end

-- Navigation Tabs
local TAB_NAMES = { "Stats", "Combat", "Visual", "World", "Player", "Config" }
local TAB_H = sc(24)
local tabBar = New("Frame", {
	Size = UDim2.new(1, 0, 0, TAB_H),
	Position = UDim2.fromOffset(0, TOP),
	BackgroundColor3 = T.Bg,
	BorderSizePixel = 0,
	ZIndex = 11,
	Parent = panel,
})
bindTheme(tabBar, "BackgroundColor3", "Bg")

local tabBottomLine = New("Frame", {
	Size = UDim2.new(1, 0, 0, 1),
	Position = UDim2.new(0, 0, 1, -1),
	BackgroundColor3 = T.Border,
	BorderSizePixel = 0,
	ZIndex = 12,
	Parent = tabBar,
})
bindTheme(tabBottomLine, "BackgroundColor3", "Border")

local tabScroll = New("ScrollingFrame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 0,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.X,
	ScrollingDirection = Enum.ScrollingDirection.X,
	Parent = tabBar,
})
New("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 0),
	Parent = tabScroll,
})

-- Portrait Single-Column Scroll Container
local FOOTER_H = sc(26)
local BODY_TOP = TOP + TAB_H + sc(6)
local BODY_PAD = sc(6)

local portraitScroll = New("ScrollingFrame", {
	Size = UDim2.new(1, -BODY_PAD * 2, 1, -BODY_TOP - FOOTER_H - sc(4)),
	Position = UDim2.fromOffset(BODY_PAD, BODY_TOP),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = sc(2),
	ScrollBarImageColor3 = T.Accent,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	ZIndex = 11,
	Parent = panel,
})
bindTheme(portraitScroll, "ScrollBarImageColor3", "Accent")
New("UIListLayout", { Padding = UDim.new(0, sc(6)), SortOrder = Enum.SortOrder.LayoutOrder, Parent = portraitScroll })
New("UIPadding", { PaddingBottom = UDim.new(0, sc(8)), PaddingRight = UDim.new(0, sc(3)), Parent = portraitScroll })

-- Portrait Bottom User & License Footer
local footerBar = New("Frame", {
	Size = UDim2.new(1, 0, 0, FOOTER_H),
	Position = UDim2.new(0, 0, 1, -FOOTER_H),
	BackgroundColor3 = T.Panel,
	BorderSizePixel = 0,
	ZIndex = 11,
	Parent = panel,
})
bindTheme(footerBar, "BackgroundColor3", "Panel")
local footerTopLine = New("Frame", {
	Size = UDim2.new(1, 0, 0, 1),
	Position = UDim2.fromOffset(0, 0),
	BackgroundColor3 = T.Border,
	BorderSizePixel = 0,
	ZIndex = 12,
	Parent = footerBar,
})
bindTheme(footerTopLine, "BackgroundColor3", "Border")

local footerUser = New("TextLabel", {
	Text = (LocalPlayer and LocalPlayer.DisplayName or "User") .. "  |  " .. GAME_NAME,
	BackgroundTransparency = 1,
	Font = Mono,
	TextSize = sc(9),
	TextColor3 = T.Dim,
	TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Position = UDim2.fromOffset(sc(8), 0),
	Size = UDim2.new(0.62, -sc(8), 1, 0),
	ZIndex = 12,
	Parent = footerBar,
})
bindTheme(footerUser, "TextColor3", "Dim")

local footerLic = New("TextLabel", {
	Text = "License: " .. tostring(ActiveKeyInfo.tierLabel or "Lifetime"),
	BackgroundTransparency = 1,
	Font = MonoBold,
	TextSize = sc(9),
	TextColor3 = T.Accent,
	TextXAlignment = Enum.TextXAlignment.Right,
	TextTruncate = Enum.TextTruncate.AtEnd,
	Position = UDim2.new(0.62, 0, 0, 0),
	Size = UDim2.new(0.38, -sc(8), 1, 0),
	ZIndex = 12,
	Parent = footerBar,
})
bindTheme(footerLic, "TextColor3", "Accent")

-- Live license countdown updater (1s interval)
do
	local function updateLicFooter()
		local expiresAt = ActiveKeyInfo.expiresAt
		local tier = (ActiveKeyInfo.tier or "LT"):upper()
		if tier == "LT" then
			footerLic.Text = "License: Lifetime"
		elseif tier == "FR" then
			footerLic.Text = "License: Trial"
		elseif expiresAt and type(expiresAt) == "number" then
			local left = math.max(0, expiresAt - os.time())
			if left == 0 then
				footerLic.Text = "License: Expired"
				footerLic.TextColor3 = T.Error
				return
			end
			local d = math.floor(left / 86400)
			local h = math.floor((left % 86400) / 3600)
			local m = math.floor((left % 3600) / 60)
			local s = left % 60
			if d > 0 then footerLic.Text = string.format("Lic: %dd %dh", d, h)
			elseif h > 0 then footerLic.Text = string.format("Lic: %dh %dm", h, m)
			else footerLic.Text = string.format("Lic: %dm %ds", m, s) end
		else
			footerLic.Text = "License: " .. tostring(ActiveKeyInfo.tierLabel or tier)
		end
	end
	updateLicFooter()
	local _licTick = 0
	trackConnection(RunService.Heartbeat:Connect(function(dt)
		if _unloaded then return end
		_licTick += dt
		if _licTick < 1 then return end
		_licTick = 0
		updateLicFooter()
	end))
end

-- ── Portrait Component Builders ───────────────────────────
local tabCards = {}
local tabBtns = {}
local tabUnderline = {}
local activeTabName = "Stats"
local recTab, recSection
local _order = 0
local function nO() _order += 1; return _order end

local _dynamicRefreshers = {}
local function registerDynamicRefresh(fn)
	_dynamicRefreshers[#_dynamicRefreshers + 1] = fn
end
onThemeChanged(function()
	for _, fn in ipairs(_dynamicRefreshers) do
		pcall(fn)
	end
end)

local function showTab(name)
	activeTabName = name
	portraitScroll.CanvasPosition = Vector2.new(0, 0)
	for tname, cards in pairs(tabCards) do
		local vis = (tname == name)
		for _, c in ipairs(cards) do
			c.Visible = vis
		end
	end
	for n, b in pairs(tabBtns) do
		local on = (n == name)
		b.TextColor3 = on and T.Accent or T.Dim
		tabUnderline[n].Visible = on
	end
end

onThemeChanged(function()
	for n, b in pairs(tabBtns) do
		local on = (n == activeTabName)
		b.TextColor3 = on and T.Accent or T.Dim
		tabUnderline[n].BackgroundColor3 = T.Accent
	end
end)

local function makeSection(title)
	local card = New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = T.Panel,
		BorderSizePixel = 0,
		LayoutOrder = nO(),
		ZIndex = 12,
		Parent = portraitScroll,
	})
	bindTheme(card, "BackgroundColor3", "Panel")
	Corner(sc(3), card)
	local st = New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = card })
	bindTheme(st, "Color", "Border")
	New("UIPadding", {
		PaddingTop = UDim.new(0, sc(7)),
		PaddingBottom = UDim.new(0, sc(7)),
		PaddingLeft = UDim.new(0, sc(9)),
		PaddingRight = UDim.new(0, sc(9)),
		Parent = card,
	})
	New("UIListLayout", { Padding = UDim.new(0, sc(5)), SortOrder = Enum.SortOrder.LayoutOrder, Parent = card })

	local head = New("Frame", {
		Size = UDim2.new(1, 0, 0, sc(15)),
		BackgroundTransparency = 1,
		LayoutOrder = 0,
		ZIndex = 13,
		Parent = card,
	})
	local headLbl = New("TextLabel", {
		Text = (title or ""):upper(),
		BackgroundTransparency = 1,
		Font = MonoBold,
		TextSize = sc(9),
		TextColor3 = T.Accent,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.fromScale(1, 1),
		TextYAlignment = Enum.TextYAlignment.Center,
		Parent = head,
	})
	bindTheme(headLbl, "TextColor3", "Accent")

	local headLine = New("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = T.Border,
		BorderSizePixel = 0,
		Parent = head,
	})
	bindTheme(headLine, "BackgroundColor3", "Border")

	recSection = card
	if recTab then
		tabCards[recTab][#tabCards[recTab] + 1] = card
	end
	return card
end

local function makeRow(h)
	return New("Frame", {
		Size = UDim2.new(1, 0, 0, h or sc(20)),
		BackgroundTransparency = 1,
		LayoutOrder = nO(),
		ZIndex = 13,
		Parent = recSection,
	})
end

local function makeSep()
	local r = makeRow(sc(4))
	local line = New("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 0.5, 0),
		BackgroundColor3 = T.Border,
		BorderSizePixel = 0,
		Parent = r,
	})
	bindTheme(line, "BackgroundColor3", "Border")
	return r
end

local function makeInfoLabel(text)
	local r = makeRow(sc(16))
	local l = New("TextLabel", {
		Text = tostring(text or ""),
		BackgroundTransparency = 1,
		Font = Mono,
		TextSize = sc(9),
		TextColor3 = T.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 14,
		Parent = r,
	})
	bindTheme(l, "TextColor3", "Dim")
	return l
end

local function makeStatLabel(prefix, initial)
	local row = makeRow(sc(18))
	local pLbl = New("TextLabel", {
		Text = (prefix or "") .. ":",
		BackgroundTransparency = 1,
		Font = Mono,
		TextSize = sc(10),
		TextColor3 = T.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.fromOffset(sc(110), sc(18)),
		ZIndex = 14,
		Parent = row,
	})
	bindTheme(pLbl, "TextColor3", "Dim")

	local val = New("TextLabel", {
		Text = tostring(initial or ""),
		BackgroundTransparency = 1,
		Font = MonoBold,
		TextSize = sc(10),
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Right,
		Size = UDim2.new(1, -sc(112), 0, sc(18)),
		Position = UDim2.fromOffset(sc(112), 0),
		ZIndex = 14,
		Parent = row,
	})
	bindTheme(val, "TextColor3", "Text")
	return {
		Set = function(s) if val and val.Parent then val.Text = tostring(s) end end,
		Get = function() return val.Text end,
	}
end

local function makeToggle(label, flagKey, onChanged)
	local state = (Flags[flagKey] == true)
	local row = makeRow(sc(20))
	local lbl = New("TextLabel", {
		Text = label,
		BackgroundTransparency = 1,
		Font = Mono,
		TextSize = sc(10),
		TextColor3 = state and T.Text or T.Dim,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Size = UDim2.new(1, -sc(22), 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 14,
		Parent = row,
	})
	local box = New("Frame", {
		Size = UDim2.fromOffset(sc(13), sc(13)),
		Position = UDim2.new(1, -sc(13), 0.5, -sc(6.5)),
		BackgroundColor3 = state and T.Accent or T.Bg,
		BorderSizePixel = 0,
		ZIndex = 14,
		Parent = row,
	})
	Corner(sc(2), box)
	local boxStroke = New("UIStroke", {
		Color = state and T.Accent or T.Border,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = box,
	})
	local mark = New("TextLabel", {
		Text = state and "✓" or "",
		BackgroundTransparency = 1,
		Font = MonoBold,
		TextSize = sc(9),
		TextColor3 = T.Bg,
		Size = UDim2.fromScale(1, 1),
		TextYAlignment = Enum.TextYAlignment.Center,
		Parent = box,
	})
	local hit = New("TextButton", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 20,
		Parent = row,
	})

	local function refreshVisual()
		lbl.TextColor3 = state and T.Text or T.Dim
		box.BackgroundColor3 = state and T.Accent or T.Bg
		boxStroke.Color = state and T.Accent or T.Border
		mark.TextColor3 = (CurrentMaterialTheme == "Gold" or CurrentMaterialTheme == "Diamond" or CurrentMaterialTheme == "Iron" or CurrentMaterialTheme == "Emerald")
			and Color3.fromRGB(10, 10, 12) or T.Text
	end
	registerDynamicRefresh(refreshVisual)

	local function set(v)
		state = (v == true)
		Flags[flagKey] = state
		mark.Text = state and "✓" or ""
		refreshVisual()
		if onChanged then task.spawn(onChanged, state) end
	end
	hit.Activated:Connect(function() set(not state) end)
	Flags[flagKey] = state
	refreshVisual()
	local api = { Set = set, Get = function() return state end }
	if flagKey then _widgetRegistry[flagKey] = api end
	return api
end

local function makeSlider(label, flagKey, minVal, maxVal, decimals, suffix, onChanged)
	decimals = decimals or 0
	suffix = suffix or ""
	local curVal = math.clamp(tonumber(Flags[flagKey]) or minVal, minVal, maxVal)
	Flags[flagKey] = curVal

	local row = makeRow(sc(30))
	local titleLbl = New("TextLabel", {
		Text = label,
		BackgroundTransparency = 1,
		Font = Mono,
		TextSize = sc(10),
		TextColor3 = T.Text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Size = UDim2.new(1, -sc(64), 0, sc(14)),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 14,
		Parent = row,
	})
	bindTheme(titleLbl, "TextColor3", "Text")

	local function fmt(v)
		if decimals > 0 then
			return string.format("%." .. decimals .. "f%s", v, suffix)
		end
		return tostring(math.floor(v + 0.5)) .. suffix
	end

	local valLbl = New("TextLabel", {
		Text = fmt(curVal),
		BackgroundTransparency = 1,
		Font = MonoBold,
		TextSize = sc(10),
		TextColor3 = T.Accent,
		Size = UDim2.fromOffset(sc(62), sc(14)),
		Position = UDim2.new(1, -sc(62), 0, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 14,
		Parent = row,
	})
	bindTheme(valLbl, "TextColor3", "Accent")

	local trackBg = New("Frame", {
		Size = UDim2.new(1, 0, 0, sc(6)),
		Position = UDim2.fromOffset(0, sc(19)),
		BackgroundColor3 = T.Bg,
		BorderSizePixel = 0,
		ZIndex = 14,
		Parent = row,
	})
	bindTheme(trackBg, "BackgroundColor3", "Bg")
	Corner(sc(3), trackBg)
	local trkStroke = New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = trackBg })
	bindTheme(trkStroke, "Color", "Border")

	local initPct = (maxVal > minVal) and ((curVal - minVal) / (maxVal - minVal)) or 0
	local fill = New("Frame", {
		Size = UDim2.new(initPct, 0, 1, 0),
		BackgroundColor3 = T.Accent,
		BorderSizePixel = 0,
		ZIndex = 15,
		Parent = trackBg,
	})
	bindTheme(fill, "BackgroundColor3", "Accent")
	Corner(sc(3), fill)

	local knob = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(sc(10), sc(10)),
		Position = UDim2.new(initPct, 0, 0.5, 0),
		BackgroundColor3 = T.Text,
		BorderSizePixel = 0,
		ZIndex = 16,
		Parent = trackBg,
	})
	bindTheme(knob, "BackgroundColor3", "Text")
	Corner(sc(5), knob)

	local hit = New("TextButton", {
		Size = UDim2.new(1, sc(6), 0, sc(18)),
		Position = UDim2.fromOffset(-sc(3), sc(13)),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 20,
		Parent = row,
	})

	local function set(v)
		local clamped = math.clamp(tonumber(v) or minVal, minVal, maxVal)
		local mult = 10 ^ decimals
		clamped = math.floor(clamped * mult + 0.5) / mult
		curVal = clamped
		Flags[flagKey] = clamped
		local pct = (maxVal > minVal) and ((clamped - minVal) / (maxVal - minVal)) or 0
		fill.Size = UDim2.new(pct, 0, 1, 0)
		knob.Position = UDim2.new(pct, 0, 0.5, 0)
		valLbl.Text = fmt(clamped)
		if onChanged then task.spawn(onChanged, clamped) end
	end

	local sliding = false
	local function updateFromInput(posX)
		local absX = trackBg.AbsolutePosition.X
		local absW = math.max(trackBg.AbsoluteSize.X, 1)
		local pct = math.clamp((posX - absX) / absW, 0, 1)
		set(minVal + (maxVal - minVal) * pct)
	end

	hit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			updateFromInput(i.Position.X)
		end
	end)
	trackConnection(UserInputService.InputChanged:Connect(function(i)
		if not sliding then return end
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
			updateFromInput(i.Position.X)
		end
	end))
	trackConnection(UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end))

	local api = { Set = set, Get = function() return curVal end }
	if flagKey then _widgetRegistry[flagKey] = api end
	return api
end

local function makeDropdown(label, flagKey, items, onChanged)
	items = items or {}
	local sel = Flags[flagKey] or items[1] or ""
	Flags[flagKey] = sel
	local isOpen = false

	local row = makeRow(sc(22))
	local lbl = New("TextLabel", {
		Text = label,
		BackgroundTransparency = 1,
		Font = Mono,
		TextSize = sc(10),
		TextColor3 = T.Dim,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Size = UDim2.new(0.46, 0, 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 14,
		Parent = row,
	})
	bindTheme(lbl, "TextColor3", "Dim")

	local btn = New("TextButton", {
		Text = tostring(sel) .. " ▾",
		Size = UDim2.new(0.54, 0, 1, 0),
		Position = UDim2.new(0.46, 0, 0, 0),
		BackgroundColor3 = T.Bg,
		AutoButtonColor = false,
		Font = Mono,
		TextSize = sc(10),
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 15,
		Parent = row,
	})
	bindTheme(btn, "BackgroundColor3", "Bg")
	bindTheme(btn, "TextColor3", "Text")
	Corner(sc(2), btn)
	local btnStroke = New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = btn })
	bindTheme(btnStroke, "Color", "Border")
	New("UIPadding", { PaddingLeft = UDim.new(0, sc(6)), PaddingRight = UDim.new(0, sc(6)), Parent = btn })

	local listFrame = New("Frame", {
		Size = UDim2.new(1, 0, 0, sc(96)),
		BackgroundColor3 = T.Bg,
		BorderSizePixel = 0,
		Visible = false,
		LayoutOrder = nO(),
		ZIndex = 25,
		Parent = recSection,
	})
	bindTheme(listFrame, "BackgroundColor3", "Bg")
	Corner(sc(2), listFrame)
	local lfStroke = New("UIStroke", { Color = T.Accent, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = listFrame })
	bindTheme(lfStroke, "Color", "Accent")

	local listScroll = New("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = sc(2),
		ScrollBarImageColor3 = T.Accent,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 26,
		Parent = listFrame,
	})
	bindTheme(listScroll, "ScrollBarImageColor3", "Accent")
	New("UIListLayout", { Padding = UDim.new(0, sc(2)), SortOrder = Enum.SortOrder.LayoutOrder, Parent = listScroll })
	New("UIPadding", {
		PaddingTop = UDim.new(0, sc(3)),
		PaddingBottom = UDim.new(0, sc(3)),
		PaddingLeft = UDim.new(0, sc(4)),
		PaddingRight = UDim.new(0, sc(4)),
		Parent = listScroll,
	})

	local rebuild
	local function set(v)
		sel = v
		Flags[flagKey] = v
		btn.Text = tostring(sel) .. (isOpen and " ▴" or " ▾")
		if isOpen then rebuild() end
		if onChanged then task.spawn(onChanged, v) end
	end

	rebuild = function()
		for _, c in ipairs(listScroll:GetChildren()) do
			if c:IsA("TextButton") then c:Destroy() end
		end
		listFrame.Size = UDim2.new(1, 0, 0, sc(math.min(math.max(#items, 1), 5) * 21 + 6))
		for idx, it in ipairs(items) do
			local active = (it == sel)
			local opt = New("TextButton", {
				Text = tostring(it),
				Size = UDim2.new(1, 0, 0, sc(19)),
				BackgroundColor3 = active and T.Accent or T.Panel,
				AutoButtonColor = false,
				Font = Mono,
				TextSize = sc(10),
				TextColor3 = active and ((CurrentMaterialTheme == "Gold" or CurrentMaterialTheme == "Diamond" or CurrentMaterialTheme == "Iron" or CurrentMaterialTheme == "Emerald") and Color3.fromRGB(10, 10, 12) or T.Text) or T.Dim,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = idx,
				ZIndex = 27,
				Parent = listScroll,
			})
			Corner(sc(2), opt)
			New("UIPadding", { PaddingLeft = UDim.new(0, sc(6)), PaddingRight = UDim.new(0, sc(6)), Parent = opt })
			opt.Activated:Connect(function()
				isOpen = false
				listFrame.Visible = false
				set(it)
			end)
		end
	end

	registerDynamicRefresh(function()
		if isOpen then rebuild() end
	end)

	btn.Activated:Connect(function()
		isOpen = not isOpen
		listFrame.Visible = isOpen
		btn.Text = tostring(sel) .. (isOpen and " ▴" or " ▾")
		if isOpen then rebuild() end
	end)

	local api = {
		Set = set,
		Get = function() return sel end,
		Refresh = function(_, newItems)
			items = newItems or {}
			if isOpen then rebuild() end
		end,
	}
	if flagKey then _widgetRegistry[flagKey] = api end
	return api
end

-- PC Keybind Assignment Widget (Single Global Listener for O(1) Input Handling)
local function keyDisplayName(k)
	if not k then return "None" end
	if k == Enum.UserInputType.MouseButton2 then return "RMB" end
	if k == Enum.UserInputType.MouseButton1 then return "LMB" end
	if k == Enum.UserInputType.MouseButton3 then return "MMB" end
	if typeof(k) == "EnumItem" then return k.Name end
	return tostring(k)
end

local _activeKeybindListener = nil
local _keybindEntries = {}

trackConnection(UserInputService.InputBegan:Connect(function(i, gp)
	if _unloaded then return end

	if _activeKeybindListener then
		if i.UserInputType == Enum.UserInputType.Keyboard then
			local newKey = (i.KeyCode ~= Enum.KeyCode.Escape and i.KeyCode ~= Enum.KeyCode.Backspace) and i.KeyCode or nil
			_activeKeybindListener(newKey)
			_activeKeybindListener = nil
		elseif i.UserInputType == Enum.UserInputType.MouseButton2 or i.UserInputType == Enum.UserInputType.MouseButton3 then
			_activeKeybindListener(i.UserInputType)
			_activeKeybindListener = nil
		end
		return
	end

	if gp or UserInputService:GetFocusedTextBox() then return end

	for _, entry in ipairs(_keybindEntries) do
		local key = entry.getKey()
		if key then
			local matched = false
			if typeof(key) == "EnumItem" then
				if key.EnumType == Enum.KeyCode and i.KeyCode == key then
					matched = true
				elseif key.EnumType == Enum.UserInputType and i.UserInputType == key then
					matched = true
				end
			end
			if matched and entry.onPressed then
				task.spawn(entry.onPressed, key)
			end
		end
	end
end))

local function makeKeybind(label, flagKey, onPressed)
	local key = Flags[flagKey]
	local row = makeRow(sc(20))
	local lbl = New("TextLabel", {
		Text = label,
		BackgroundTransparency = 1,
		Font = Mono,
		TextSize = sc(10),
		TextColor3 = T.Dim,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Size = UDim2.new(1, -sc(78), 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 14,
		Parent = row,
	})
	bindTheme(lbl, "TextColor3", "Dim")

	local btn = New("TextButton", {
		Text = keyDisplayName(key),
		Size = UDim2.fromOffset(sc(74), sc(18)),
		Position = UDim2.new(1, -sc(74), 0.5, -sc(9)),
		BackgroundColor3 = T.Bg,
		AutoButtonColor = false,
		Font = MonoBold,
		TextSize = sc(9),
		TextColor3 = T.Accent,
		ZIndex = 15,
		Parent = row,
	})
	bindTheme(btn, "BackgroundColor3", "Bg")
	bindTheme(btn, "TextColor3", "Accent")
	Corner(sc(2), btn)
	local bStroke = New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = btn })
	bindTheme(bStroke, "Color", "Border")

	local function applyNewKey(newKey)
		key = newKey
		Flags[flagKey] = newKey
		btn.Text = keyDisplayName(newKey)
		bStroke.Color = T.Border
	end

	btn.Activated:Connect(function()
		btn.Text = "[ ... ]"
		bStroke.Color = T.Accent
		_activeKeybindListener = function(newKey)
			applyNewKey(newKey)
			if flagKey == "hide_key" and newKey then
				ProjectApex.ToggleKey = newKey
			end
		end
	end)

	_keybindEntries[#_keybindEntries + 1] = {
		getKey = function() return key end,
		onPressed = onPressed,
	}

	local api = {
		Set = function(newKey)
			applyNewKey(newKey)
			if flagKey == "hide_key" and newKey then
				ProjectApex.ToggleKey = newKey
			end
		end,
		Get = function() return key end,
	}
	if flagKey then _widgetRegistry[flagKey] = api end
	return api
end

local function makeColorPicker(label, flagKey, onChanged)
	local curCol = Flags[flagKey] or Color3.new(1, 1, 1)
	local h, s, v = curCol:ToHSV()
	local row = makeRow(sc(20))

	local lbl = New("TextLabel", {
		Text = label,
		BackgroundTransparency = 1,
		Font = Mono,
		TextSize = sc(10),
		TextColor3 = T.Dim,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Size = UDim2.new(1, -sc(26), 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 14,
		Parent = row,
	})
	bindTheme(lbl, "TextColor3", "Dim")

	local prev = New("TextButton", {
		Size = UDim2.fromOffset(sc(20), sc(14)),
		Position = UDim2.new(1, -sc(20), 0.5, -sc(7)),
		BackgroundColor3 = curCol,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 15,
		Parent = row,
	})
	Corner(sc(2), prev)
	local pStroke = New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = prev })
	bindTheme(pStroke, "Color", "Border")

	local pickerBox = New("Frame", {
		Size = UDim2.new(1, 0, 0, sc(52)),
		BackgroundColor3 = T.Bg,
		BorderSizePixel = 0,
		Visible = false,
		LayoutOrder = nO(),
		ZIndex = 16,
		Parent = recSection,
	})
	bindTheme(pickerBox, "BackgroundColor3", "Bg")
	Corner(sc(2), pickerBox)
	local pkStroke = New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = pickerBox })
	bindTheme(pkStroke, "Color", "Border")

	local hueBar = New("TextButton", {
		Size = UDim2.new(1, -sc(12), 0, sc(10)),
		Position = UDim2.fromOffset(sc(6), sc(8)),
		BackgroundColor3 = Color3.new(1, 1, 1),
		AutoButtonColor = false,
		Text = "",
		ZIndex = 17,
		Parent = pickerBox,
	})
	Corner(sc(2), hueBar)
	New("UIGradient", {
		Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromHSV(0, 1, 1)),
			ColorSequenceKeypoint.new(1 / 6, Color3.fromHSV(1 / 6, 1, 1)),
			ColorSequenceKeypoint.new(2 / 6, Color3.fromHSV(2 / 6, 1, 1)),
			ColorSequenceKeypoint.new(3 / 6, Color3.fromHSV(3 / 6, 1, 1)),
			ColorSequenceKeypoint.new(4 / 6, Color3.fromHSV(4 / 6, 1, 1)),
			ColorSequenceKeypoint.new(5 / 6, Color3.fromHSV(5 / 6, 1, 1)),
			ColorSequenceKeypoint.new(1, Color3.fromHSV(1, 1, 1)),
		}),
		Parent = hueBar,
	})

	local valBar = New("TextButton", {
		Size = UDim2.new(1, -sc(12), 0, sc(10)),
		Position = UDim2.fromOffset(sc(6), sc(24)),
		BackgroundColor3 = Color3.fromHSV(h, 1, 1),
		AutoButtonColor = false,
		Text = "",
		ZIndex = 17,
		Parent = pickerBox,
	})
	Corner(sc(2), valBar)
	New("UIGradient", {
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromHSV(h, 1, 1)),
		Parent = valBar,
	})

	local hexLbl = New("TextLabel", {
		Text = string.format("#%02X%02X%02X", math.floor(curCol.R * 255), math.floor(curCol.G * 255), math.floor(curCol.B * 255)),
		BackgroundTransparency = 1,
		Font = Mono,
		TextSize = sc(9),
		TextColor3 = T.Dim,
		Position = UDim2.fromOffset(sc(6), sc(36)),
		Size = UDim2.new(1, -sc(12), 0, sc(14)),
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 17,
		Parent = pickerBox,
	})

	local function updateColor()
		local c = Color3.fromHSV(h, s, v)
		curCol = c
		Flags[flagKey] = c
		prev.BackgroundColor3 = c
		valBar.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		hexLbl.Text = string.format("#%02X%02X%02X", math.floor(c.R * 255), math.floor(c.G * 255), math.floor(c.B * 255))
		if onChanged then task.spawn(onChanged, c) end
	end

	local dragMode = nil
	hueBar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragMode = "h"
			h = math.clamp((i.Position.X - hueBar.AbsolutePosition.X) / math.max(hueBar.AbsoluteSize.X, 1), 0, 0.999)
			updateColor()
		end
	end)
	valBar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragMode = "s"
			s = math.clamp((i.Position.X - valBar.AbsolutePosition.X) / math.max(valBar.AbsoluteSize.X, 1), 0, 1)
			v = 1
			updateColor()
		end
	end)
	trackConnection(UserInputService.InputChanged:Connect(function(i)
		if not dragMode then return end
		if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
			if dragMode == "h" then
				h = math.clamp((i.Position.X - hueBar.AbsolutePosition.X) / math.max(hueBar.AbsoluteSize.X, 1), 0, 0.999)
			elseif dragMode == "s" then
				s = math.clamp((i.Position.X - valBar.AbsolutePosition.X) / math.max(valBar.AbsoluteSize.X, 1), 0, 1)
			end
			updateColor()
		end
	end))
	trackConnection(UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragMode = nil
		end
	end))

	prev.Activated:Connect(function()
		pickerBox.Visible = not pickerBox.Visible
	end)

	local api = {
		Set = function(c)
			if typeof(c) == "Color3" then
				h, s, v = c:ToHSV()
				updateColor()
			end
		end,
		Get = function() return curCol end,
	}
	if flagKey then _widgetRegistry[flagKey] = api end
	return api
end

local function makeButton(label, cb)
	local row = makeRow(sc(22))
	local btn = New("TextButton", {
		Text = label or "",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = T.Bg,
		AutoButtonColor = false,
		Font = MonoBold,
		TextSize = sc(10),
		TextColor3 = T.Accent,
		ZIndex = 14,
		Parent = row,
	})
	bindTheme(btn, "BackgroundColor3", "Bg")
	bindTheme(btn, "TextColor3", "Accent")
	Corner(sc(2), btn)
	local st = New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = btn })
	bindTheme(st, "Color", "Border")
	btn.Activated:Connect(function()
		Tween(btn, 0.08, { BackgroundColor3 = T.Accent, TextColor3 = T.Bg })
		task.delay(0.12, function()
			Tween(btn, 0.16, { BackgroundColor3 = T.Bg, TextColor3 = T.Accent })
		end)
		if cb then task.spawn(cb) end
	end)
	return btn
end

-- Build Tab Strip
for i, name in ipairs(TAB_NAMES) do
	tabCards[name] = {}
	local wrap = New("Frame", {
		Size = UDim2.fromOffset(sc(63), TAB_H),
		BackgroundTransparency = 1,
		LayoutOrder = i,
		ZIndex = 12,
		Parent = tabScroll,
	})
	local btn = New("TextButton", {
		Text = name,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Font = MonoBold,
		TextSize = sc(10),
		TextColor3 = T.Dim,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 13,
		Parent = wrap,
	})
	local underline = New("Frame", {
		Size = UDim2.new(1, 0, 0, 2),
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = T.Accent,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 14,
		Parent = wrap,
	})
	tabBtns[name] = btn
	tabUnderline[name] = underline
	btn.Activated:Connect(function()
		showTab(name)
	end)
end

-- ══════════════════════════════════════════════════════════
-- POPULATE PORTRAIT TABS
-- ══════════════════════════════════════════════════════════

-- 1. STATS TAB
recTab = "Stats"
makeSection("Session Telemetry")
local stTime = makeStatLabel("Session Time", "0:00")
local stFps  = makeStatLabel("Framerate", "0 FPS")
local stPl   = makeStatLabel("Players", "0")
local stPing = makeStatLabel("Network Ping", "0 ms")

makeSection("Build & Profile")
makeStatLabel("Client", "Project Apex")
makeStatLabel("Layout", "Portrait (PC)")
makeStatLabel("Experience", GAME_NAME)
makeStatLabel("Account", (LocalPlayer and LocalPlayer.Name) or "Unknown")
makeStatLabel("Key Tier", ActiveKeyInfo.tierLabel or "Lifetime")
local stThemeStat = makeStatLabel("Current Theme", CurrentMaterialTheme)
onThemeChanged(function(tName)
	if stThemeStat then stThemeStat.Set(tName) end
end)

-- 2. COMBAT TAB
recTab = "Combat"
makeSection("Aimbot")
makeToggle("Enabled", "ab_enabled")
makeKeybind("Aimbot Hold Key", "ab_key")
makeDropdown("Aim Part", "ab_part", { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" })
makeSlider("FOV (Aimbot & Silent)", "ab_fov", 10, 500, 0, "px")
makeSlider("Max Distance", "ab_maxdist", 50, 2000, 0, "m")
makeToggle("Prediction", "ab_predict")
makeSlider("Smoothness", "ab_smooth", 1, 50, 0)
makeSlider("AB Lag Comp", "ab_lag_comp", 0, 250, 0, "ms")

makeSection("Silent Aim")
makeToggle("Silent Aim", "sa_enabled")
makeKeybind("Silent Aim Toggle Key", "sa_key", function()
	setFlag("sa_enabled", not Flags.sa_enabled)
end)
makeDropdown("SA Part", "sa_part", { "Head", "Torso", "Left Arm", "Right Arm", "Left Leg", "Right Leg" })
makeToggle("Show FOV Circle", "sa_fov_show")
makeToggle("SA Prediction", "sa_predict")
makeToggle("SA Vis Check", "sa_vischeck")
makeSlider("Bullet Speed", "sa_bulletspeed", 200, 5000, 0, " sps")
makeSlider("SA Lag Comp", "sa_lag_comp", 0, 250, 0, "ms")
makeToggle("Lead Accel", "sa_lead_accel")

makeSection("Weapon & Triggerbot")
makeToggle("No Recoil", "no_recoil")
makeToggle("No Spread", "no_spread")
makeToggle("Always Headshot", "always_headshot")
makeToggle("Instant Bullet", "instant_bullet")
makeSep()
makeToggle("Triggerbot", "tb_enabled")
makeKeybind("Triggerbot Hold Key", "tb_key")
makeSlider("Trigger FOV", "tb_fov", 1, 60, 0, "px")
makeSlider("Reaction Delay", "tb_delay", 0, 500, 0, "ms")
makeSlider("TB Max Distance", "tb_maxdist", 50, 2000, 0, "m")

makeSection("Fire Rate Changer")
makeToggle("Fire Rate Changer", "fr_enabled")
makeSlider("Fire Rate (RPM)", "fr_rpm", 60, 1200, 0, " rpm")

-- 3. VISUAL TAB
recTab = "Visual"
makeSection("Player ESP")
makeToggle("Enabled", "esp_enabled")
makeToggle("Team Check (Skip Clan)", "tc_enabled")
makeSep()
makeToggle("Box", "esp_box")
makeColorPicker("Box Color", "esp_box_col")
makeToggle("Name", "esp_name")
makeColorPicker("Name Color", "esp_name_col")
makeToggle("Health Bar", "esp_health")
makeColorPicker("Health Color", "esp_health_col")
makeToggle("Distance", "esp_dist")
makeSlider("Max Distance", "esp_maxdist", 50, 5000, 0, "m")
makeSlider("Text Size", "esp_textsize", 8, 24, 0, "px")

makeSection("Chams, Tracers & Crosshair")
makeToggle("Highlight Chams", "esp_chams")
makeColorPicker("Fill Color", "esp_fill_col")
makeSlider("Fill Opacity", "esp_fill_opacity", 0, 100, 0, "%")
makeColorPicker("Outline Color", "esp_outline_col")
makeSep()
makeToggle("Tracers", "esp_tracer")
makeColorPicker("Tracer Color", "esp_tracer_col")
makeDropdown("Tracer Origin", "esp_tracer_origin", { "Bottom", "Center", "Mouse" })
makeSep()
makeToggle("Crosshair", "crosshair_enabled")
makeColorPicker("CH Color", "crosshair_col")
makeSlider("CH Gap", "crosshair_gap", 1, 20, 0)
makeSlider("CH Size", "crosshair_size", 2, 30, 0)
makeSlider("CH Thickness", "crosshair_thick", 1, 5, 0)

-- 4. WORLD TAB
recTab = "World"
makeSection("World ESP - Resources & Raids")
makeSlider("Max Distance", "wesp_maxdist", 50, 3000, 0, "m")
makeToggle("Harvestables", "wesp_harv")
makeToggle("Ore / Stone", "wesp_ore")
makeToggle("Sleepers", "wesp_sleepers")
makeToggle("Placed C4", "wesp_c4")
makeToggle("C4 Alert Sound", "wesp_c4_alert")
makeToggle("Rockets", "wesp_rockets")
makeToggle("Rocket Timer", "wesp_rocket_timer")

makeSection("World ESP - Deployables")
makeToggle("Turrets", "wesp_turrets")
makeToggle("Storage Boxes", "wesp_storage")
makeToggle("Sleeping Bags", "wesp_beds")
makeToggle("Barricades", "wesp_barricades")
makeToggle("Flags", "wesp_flags")
makeToggle("Other Deployables", "wesp_other")

makeSection("Lighting & Atmosphere")
makeToggle("Full Bright", "w_fullbright")
makeKeybind("Full Bright Key", "w_fullbright_key", function()
	setFlag("w_fullbright", not Flags.w_fullbright)
end)
makeToggle("No Fog", "w_nofog")
makeToggle("No Shadows", "w_noshadows")
makeToggle("Custom Ambient", "w_ambient")
makeColorPicker("Ambient Color", "w_ambient_col")
makeSlider("Brightness", "w_bright", 0, 10, 1)
makeToggle("Force Time", "w_forcetime")
makeSlider("Time of Day", "w_time", 0, 24, 0, "h")

makeSection("Environment & Camera")
makeToggle("No Leaves", "w_notrees")
makeToggle("No Grass", "w_nograss")
makeToggle("Bloom", "w_bloom")
makeSlider("Bloom Intensity", "w_bloom_int", 0, 100, 0, "%")
makeToggle("FOV Changer", "w_fovchanger")
makeSlider("Custom FOV", "w_customfov", 30, 120, 0)

-- 5. PLAYER TAB
recTab = "Player"
makeSection("Movement")
makeToggle("Omni Sprint", "m_omnisprint")
makeSlider("Sprint Speed Bonus", "m_omnisprint_bonus", 0, 30, 0)
makeSep()
makeToggle("Fly (WASD + E/Q)", "m_fly")
makeSlider("Fly Speed", "m_flyspeed", 1, 100, 0)
makeSep()
makeToggle("No Clip", "m_noclip")
makeSep()
makeToggle("Spectate", "m_spectate")
makeButton("Set Spectate Target", function()
	local pg = GetParentGui()
	local old = pg:FindFirstChild("ProjectApexSpecPrompt")
	if old then old:Destroy() end
	local ov = New("ScreenGui", {
		Name = "ProjectApexSpecPrompt",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
		IgnoreGuiInset = true,
		DisplayOrder = 9999,
		Parent = pg,
	})
	New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.55, BorderSizePixel = 0, Parent = ov })
	local bx = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(sc(300), sc(104)),
		BackgroundColor3 = T.Bg,
		BorderSizePixel = 0,
		Parent = ov,
	})
	Corner(sc(4), bx)
	New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = bx })
	New("TextLabel", {
		Text = "Spectate Target Username",
		BackgroundTransparency = 1,
		Font = MonoBold,
		TextSize = sc(11),
		TextColor3 = T.Accent,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -sc(20), 0, sc(18)),
		Position = UDim2.fromOffset(sc(10), sc(8)),
		Parent = bx,
	})
	local tb = New("TextBox", {
		BackgroundColor3 = T.Panel,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Font = Mono,
		TextSize = sc(11),
		PlaceholderText = "Enter username...",
		PlaceholderColor3 = T.Dim,
		Text = Flags.m_spectate_target or "",
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -sc(20), 0, sc(28)),
		Position = UDim2.fromOffset(sc(10), sc(30)),
		Parent = bx,
	})
	Corner(sc(3), tb)
	New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = tb })
	New("UIPadding", { PaddingLeft = UDim.new(0, sc(8)), Parent = tb })

	local okBtn = New("TextButton", {
		BackgroundColor3 = T.Accent,
		AutoButtonColor = false,
		Text = "Set",
		Font = MonoBold,
		TextSize = sc(11),
		TextColor3 = T.Text,
		Size = UDim2.new(0.48, -sc(5), 0, sc(26)),
		Position = UDim2.fromOffset(sc(10), sc(66)),
		Parent = bx,
	})
	Corner(sc(3), okBtn)

	local clBtn = New("TextButton", {
		BackgroundColor3 = T.Panel,
		AutoButtonColor = false,
		Text = "Cancel",
		Font = Mono,
		TextSize = sc(11),
		TextColor3 = T.Dim,
		Size = UDim2.new(0.48, -sc(5), 0, sc(26)),
		Position = UDim2.new(0.52, 0, 0, sc(66)),
		Parent = bx,
	})
	Corner(sc(3), clBtn)
	New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = clBtn })

	okBtn.Activated:Connect(function()
		Flags.m_spectate_target = tb.Text:match("^%s*(.-)%s*$")
		ov:Destroy()
	end)
	clBtn.Activated:Connect(function() ov:Destroy() end)
	tb.FocusLost:Connect(function(e)
		if e then
			Flags.m_spectate_target = tb.Text:match("^%s*(.-)%s*$")
			ov:Destroy()
		end
	end)
	task.defer(function() tb:CaptureFocus() end)
end)

makeSection("Camera & Vision")
makeToggle("Free Cam", "m_freecam")
makeKeybind("Free Cam Key", "m_freecam_key", function()
	setFlag("m_freecam", not Flags.m_freecam)
end)
makeSlider("Free Cam Speed", "m_freecam_speed", 10, 200, 0)
makeSep()
makeToggle("X-Ray", "m_xray")
makeKeybind("X-Ray Key", "m_xray_key", function()
	setFlag("m_xray", not Flags.m_xray)
end)
makeSlider("X-Ray Transparency", "m_xray_trans", 10, 98, 0, "%")
makeSep()
makeToggle("Zoom", "m_zoom")
makeKeybind("Zoom Key", "m_zoom_key", function()
	setFlag("m_zoom", not Flags.m_zoom)
end)
makeSlider("Zoom FOV", "m_zoom_fov", 5, 60, 0)

makeSection("ViewModel Changer")
makeToggle("Enabled", "vm_enabled")
makeDropdown("Material", "vm_material", {
	"Forcefield", "Neon", "Glass", "SmoothPlastic", "Metal", "DiamondPlate",
	"Granite", "Marble", "Brick", "Wood", "WoodPlanks", "Cobblestone",
	"CorrodedMetal", "Ice", "Fabric", "Sand", "Sandstone", "Slate",
	"Concrete", "Foil", "Pebble", "Rock", "Grass", "LeafyGrass",
})
makeDropdown("Color", "vm_color", {
	"Cyan", "White", "Black", "Red", "Lime", "Blue", "Yellow", "Magenta",
	"Orange", "Pink", "Purple", "Teal", "Gold", "Silver", "Hot Pink",
	"Electric Blue", "Bright Red", "Bright Green", "Bright Blue",
	"Dark Red", "Dark Green", "Dark Blue", "Coral", "Lavender",
})
makeSlider("Transparency", "vm_transparency", 0, 95, 0, "%")

-- 6. CONFIG & VALUABLE MATERIAL THEMES TAB
recTab = "Config"
makeSection("Valuable Materials Theme")
makeDropdown("Material Theme", "ui_theme", MATERIAL_ORDER, function(selected)
	applyMaterialTheme(selected)
end)

makeSection("Interface & Keybinds")
makeKeybind("Toggle UI Key", "hide_key", function(key)
	ProjectApex.ToggleKey = key
end)
makeToggle("Watermark HUD", "m_watermark")
makeToggle("Active Keybind List HUD", "m_keybind_list")
makeToggle("Auto Load Config", "cfg_autoload")

makeSection("Config Manager")
do
	local CFG_FOLDER = "ProjectApex/configs"
	local CFG_META   = "ProjectApex/autoload.dat"
	ensureFolderTree(CFG_FOLDER .. "/init.txt")

	local function hasFileIO()
		return type(writefile) == "function" and type(readfile) == "function"
	end

	local function listConfigs()
		local list = {}
		local seen = {}
		if type(listfiles) == "function" then
			pcall(function()
				for _, f in ipairs(listfiles(CFG_FOLDER)) do
					local n = tostring(f):gsub("\\", "/"):match("([^/]+)%.json$")
					if n and not seen[n] then
						seen[n] = true
						list[#list + 1] = n
					end
				end
			end)
		end
		if not seen["default"] then
			list[#list + 1] = "default"
		end
		table.sort(list)
		return list
	end

	local function saveConfig(name)
		name = tostring(name or ""):gsub("[^%w_%-]", "_")
		if name == "" then name = "default" end
		if not hasFileIO() then
			return false, "Executor lacks file IO (writefile)"
		end
		local data = {}
		for k, v in pairs(Flags) do
			if k == "cfg_sel" then continue end
			local t = type(v)
			if t == "boolean" or t == "number" or t == "string" then
				data[k] = v
			elseif t == "userdata" then
				if typeof(v) == "Color3" then
					data[k] = { __type = "Color3", r = v.R, g = v.G, b = v.B }
				elseif typeof(v) == "EnumItem" then
					local enumName = tostring(v.EnumType):gsub("^Enum%.", "")
					data[k] = { __type = "EnumItem", enum = enumName, value = v.Name }
				end
			end
		end
		local okEnc, encoded = pcall(function() return HttpService:JSONEncode(data) end)
		if not okEnc or not encoded then
			return false, "Failed to encode JSON"
		end
		local okWrite = writeFile(CFG_FOLDER .. "/" .. name .. ".json", encoded)
		if not okWrite then
			return false, "Failed writing file"
		end
		return true, name
	end

	local function loadConfig(name)
		name = tostring(name or ""):gsub("[^%w_%-]", "_")
		if name == "" then name = "default" end
		if not hasFileIO() then
			return false, "Executor lacks file IO (readfile)"
		end
		local raw = readFile(CFG_FOLDER .. "/" .. name .. ".json")
		if not raw or raw == "" then
			return false, "Config '" .. name .. "' not found"
		end
		local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
		if not ok or type(data) ~= "table" then
			return false, "Corrupted config JSON"
		end
		for k, v in pairs(data) do
			if k ~= "cfg_sel" then
				if type(v) == "table" then
					if v.__type == "Color3" then
						Flags[k] = Color3.new(v.r, v.g, v.b)
					elseif v.__type == "EnumItem" then
						local ok2, enumVal = pcall(function() return Enum[v.enum][v.value] end)
						if ok2 and enumVal then Flags[k] = enumVal end
					end
				else
					Flags[k] = v
				end
			end
		end
		for k, obj in pairs(_widgetRegistry) do
			if k ~= "cfg_sel" then
				local v = Flags[k]
				if v ~= nil and type(v) ~= "table" and obj.Set then
					pcall(function() obj.Set(v) end)
				end
			end
		end
		if Flags.ui_theme and MATERIAL_THEMES[Flags.ui_theme] then
			applyMaterialTheme(Flags.ui_theme)
		end
		if Flags.hide_key then
			ProjectApex.ToggleKey = Flags.hide_key
		end
		return true, name
	end

	local nameRow = makeRow(sc(22))
	local cfgNameBox = New("TextBox", {
		Text = "",
		PlaceholderText = "New config name...",
		PlaceholderColor3 = T.Dim,
		ClearTextOnFocus = false,
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = T.Bg,
		BorderSizePixel = 0,
		Font = Mono,
		TextSize = sc(10),
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 14,
		Parent = nameRow,
	})
	bindTheme(cfgNameBox, "BackgroundColor3", "Bg")
	bindTheme(cfgNameBox, "TextColor3", "Text")
	Corner(sc(2), cfgNameBox)
	local nbStroke = New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = cfgNameBox })
	bindTheme(nbStroke, "Color", "Border")
	New("UIPadding", { PaddingLeft = UDim.new(0, sc(6)), PaddingRight = UDim.new(0, sc(6)), Parent = cfgNameBox })

	local initialConfigs = listConfigs()
	Flags.cfg_sel = Flags.cfg_sel or initialConfigs[1] or "default"
	local cfgDrop = makeDropdown("Selected Config", "cfg_sel", initialConfigs)
	local cfgStatus = makeInfoLabel("Status: Ready")

	makeButton("Save / Overwrite Config", function()
		local typed = (cfgNameBox.Text or ""):gsub("[^%w_%-]", "_")
		local target = (typed ~= "" and typed) or Flags.cfg_sel or "default"
		cfgNameBox.Text = ""
		local ok, res = saveConfig(target)
		if ok then
			cfgDrop:Refresh(listConfigs())
			cfgDrop:Set(res)
			writeFile(CFG_META, res)
			cfgStatus.Text = "Status: Saved '" .. res .. "'"
			cfgStatus.TextColor3 = T.Success
		else
			cfgStatus.Text = "Error: " .. tostring(res)
			cfgStatus.TextColor3 = T.Error
		end
	end)

	makeButton("Load Selected Config", function()
		local target = tostring(Flags.cfg_sel or "default")
		local ok, res = loadConfig(target)
		if ok then
			writeFile(CFG_META, res)
			cfgStatus.Text = "Status: Loaded '" .. res .. "'"
			cfgStatus.TextColor3 = T.Success
		else
			cfgStatus.Text = "Error: " .. tostring(res)
			cfgStatus.TextColor3 = T.Error
		end
	end)

	makeButton("Delete Selected Config", function()
		local target = tostring(Flags.cfg_sel or "")
		if target == "" then return end
		if type(delfile) == "function" then
			pcall(function() delfile(CFG_FOLDER .. "/" .. target .. ".json") end)
		end
		local updated = listConfigs()
		cfgDrop:Refresh(updated)
		cfgDrop:Set(updated[1] or "default")
		cfgStatus.Text = "Status: Deleted '" .. target .. "'"
		cfgStatus.TextColor3 = T.Dim
	end)

	-- Auto-load saved config on startup if enabled
	task.defer(function()
		local savedAuto = readFile(CFG_META)
		local target = (savedAuto and savedAuto ~= "") and savedAuto or tostring(Flags.cfg_sel or "default")
		local ok, res = loadConfig(target)
		if ok and Flags.cfg_autoload then
			cfgDrop:Set(res)
			cfgStatus.Text = "Status: Auto-loaded '" .. res .. "'"
			cfgStatus.TextColor3 = T.Success
		end
	end)
end

makeSection("Session Control")
makeButton("Unload Project Apex", function()
	if _env.ProjectApexUnload then
		_env.ProjectApexUnload()
	end
end)

recTab = nil
recSection = nil
showTab("Stats")

-- ══════════════════════════════════════════════════════════
-- 4. MOBILE-STYLE ACTIVE KEYBIND LIST HUD
-- ══════════════════════════════════════════════════════════
local kbFrame, kbStroke, _kbRows, keyShort
do
	local kbGui = New("ScreenGui", {
		Name = "ProjectApexKeybinds",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
		IgnoreGuiInset = true,
		Parent = GetParentGui(),
	})

	kbFrame = New("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, sc(8), 0.55, 0),
		Size = UDim2.fromOffset(sc(176), sc(22)),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = T.Bg,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		Parent = kbGui,
	})
	bindTheme(kbFrame, "BackgroundColor3", "Bg")
	Corner(sc(3), kbFrame)
	kbStroke = New("UIStroke", {
		Color = T.Border,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = kbFrame,
	})
	bindTheme(kbStroke, "Color", "Border")

	local kbHeader = New("Frame", {
		Size = UDim2.new(1, 0, 0, sc(20)),
		BackgroundColor3 = T.Panel,
		BorderSizePixel = 0,
		Parent = kbFrame,
	})
	bindTheme(kbHeader, "BackgroundColor3", "Panel")
	Corner(sc(3), kbHeader)

	local kbHeaderAccent = New("Frame", {
		Size = UDim2.new(0, sc(2), 1, -sc(6)),
		Position = UDim2.fromOffset(sc(5), sc(3)),
		BackgroundColor3 = T.Neon,
		BorderSizePixel = 0,
		Parent = kbHeader,
	})
	bindTheme(kbHeaderAccent, "BackgroundColor3", "Neon")

	local kbTitleLbl = New("TextLabel", {
		Text = "KEYBINDS",
		BackgroundTransparency = 1,
		Font = MonoBold,
		TextSize = sc(9),
		TextColor3 = T.Accent,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(sc(11), 0),
		Size = UDim2.new(1, -sc(14), 1, 0),
		Parent = kbHeader,
	})
	bindTheme(kbTitleLbl, "TextColor3", "Accent")

	local kbSep = New("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -1),
		BackgroundColor3 = T.Border,
		BorderSizePixel = 0,
		Parent = kbHeader,
	})
	bindTheme(kbSep, "BackgroundColor3", "Border")

	local kbList = New("Frame", {
		Position = UDim2.fromOffset(0, sc(20)),
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Parent = kbFrame,
	})
	New("UIListLayout", { Padding = UDim.new(0, sc(2)), SortOrder = Enum.SortOrder.LayoutOrder, Parent = kbList })
	New("UIPadding", {
		PaddingTop = UDim.new(0, sc(4)),
		PaddingBottom = UDim.new(0, sc(5)),
		PaddingLeft = UDim.new(0, sc(7)),
		PaddingRight = UDim.new(0, sc(7)),
		Parent = kbList,
	})

	do
		local dragging, dragStart, posStart
		kbHeader.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = i.Position
				posStart = kbFrame.Position
			end
		end)
		trackConnection(UserInputService.InputChanged:Connect(function(i)
			if not dragging then return end
			if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
				local d = i.Position - dragStart
				kbFrame.Position = UDim2.new(posStart.X.Scale, posStart.X.Offset + d.X, posStart.Y.Scale, posStart.Y.Offset + d.Y)
			end
		end))
		trackConnection(UserInputService.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end))
	end

	local KB_ENTRIES = {
		{ flag = "ab_enabled",        label = "Aimbot",        keyFlag = "ab_key" },
		{ flag = "sa_enabled",        label = "Silent Aim",    keyFlag = "sa_key" },
		{ flag = "tb_enabled",        label = "Triggerbot",    keyFlag = "tb_key" },
		{ flag = "fr_enabled",        label = "Fire Rate",     keyFlag = nil },
		{ flag = "esp_enabled",       label = "ESP",           keyFlag = nil },
		{ flag = "no_recoil",         label = "No Recoil",     keyFlag = nil },
		{ flag = "no_spread",         label = "No Spread",     keyFlag = nil },
		{ flag = "always_headshot",   label = "Always HS",     keyFlag = nil },
		{ flag = "instant_bullet",    label = "Instant Bullet",keyFlag = nil },
		{ flag = "m_fly",             label = "Fly",           keyFlag = nil },
		{ flag = "m_noclip",          label = "No Clip",       keyFlag = nil },
		{ flag = "m_freecam",         label = "Free Cam",      keyFlag = "m_freecam_key" },
		{ flag = "m_xray",            label = "X-Ray",         keyFlag = "m_xray_key" },
		{ flag = "m_zoom",            label = "Zoom",          keyFlag = "m_zoom_key" },
		{ flag = "m_omnisprint",      label = "Omni Sprint",   keyFlag = nil },
		{ flag = "crosshair_enabled", label = "Crosshair",     keyFlag = nil },
		{ flag = "esp_chams",         label = "Highlight",     keyFlag = nil },
		{ flag = "w_fullbright",      label = "Full Bright",   keyFlag = "w_fullbright_key" },
		{ flag = "w_nofog",           label = "No Fog",        keyFlag = nil },
		{ flag = "w_notrees",         label = "No Leaves",     keyFlag = nil },
	}

	_kbRows = {}
	for i, entry in ipairs(KB_ENTRIES) do
		local row = New("Frame", {
			Size = UDim2.new(1, 0, 0, sc(15)),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = i,
			Parent = kbList,
		})
		local dot = New("Frame", {
			Size = UDim2.fromOffset(sc(4), sc(4)),
			Position = UDim2.fromOffset(0, sc(5.5)),
			BackgroundColor3 = T.Dim,
			BorderSizePixel = 0,
			Parent = row,
		})
		Corner(sc(2), dot)

		local nameLbl = New("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(sc(9), 0),
			Size = UDim2.new(1, -sc(56), 1, 0),
			Font = Mono,
			TextSize = sc(9),
			TextColor3 = T.Dim,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = entry.label,
			Parent = row,
		})

		local keyBadge = New("TextLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(sc(46), sc(14)),
			Font = MonoBold,
			TextSize = sc(9),
			TextColor3 = T.Dim,
			TextXAlignment = Enum.TextXAlignment.Right,
			Text = "",
			Parent = row,
		})

		_kbRows[i] = { row = row, dot = dot, nameLbl = nameLbl, keyBadge = keyBadge, entry = entry }
	end

	keyShort = function(k)
		if not k then return "" end
		if k == Enum.UserInputType.MouseButton2 then return "[RMB]" end
		if k == Enum.UserInputType.MouseButton1 then return "[LMB]" end
		if k == Enum.UserInputType.MouseButton3 then return "[MMB]" end
		local n = k.Name
		if n == "LeftAlt" then return "[LAlt]" end
		if n == "RightAlt" then return "[RAlt]" end
		if n == "CapsLock" then return "[Caps]" end
		if n == "RightShift" then return "[RShf]" end
		if #n > 5 then return "[" .. n:sub(1, 5) .. "]" end
		return "[" .. n .. "]"
	end
end

-- ══════════════════════════════════════════════════════════
-- 5. WATERMARK & TOGGLE NOTICES (Consolidated Telemetry Loop)
-- ══════════════════════════════════════════════════════════
do
	local wmGui = New("ScreenGui", {
		Name = "ProjectApexWM",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
		Parent = GetParentGui(),
	})

	local wmF = New("Frame", {
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromOffset(sc(8), sc(8)),
		Size = UDim2.fromOffset(sc(290), sc(22)),
		BackgroundColor3 = T.Bg,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
		Parent = wmGui,
	})
	bindTheme(wmF, "BackgroundColor3", "Bg")
	Corner(sc(3), wmF)
	local wmStroke = New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = wmF })
	bindTheme(wmStroke, "Color", "Border")

	local wmBar = New("Frame", {
		Size = UDim2.new(0, sc(3), 1, -sc(4)),
		Position = UDim2.fromOffset(sc(2), sc(2)),
		BackgroundColor3 = T.Neon,
		BorderSizePixel = 0,
		Parent = wmF,
	})
	bindTheme(wmBar, "BackgroundColor3", "Neon")

	local wmL = New("TextLabel", {
		BackgroundTransparency = 1,
		Font = MonoBold,
		TextSize = sc(10),
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.fromOffset(sc(6), 0),
		Size = UDim2.new(1, -sc(8), 1, 0),
		Text = "PROJECT APEX  |  0 FPS  |  0ms  |  0:00",
		Parent = wmF,
	})
	bindTheme(wmL, "TextColor3", "Text")

	local noticeGui = New("ScreenGui", {
		Name = "ProjectApexNotices",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
		IgnoreGuiInset = true,
		Parent = GetParentGui(),
	})

	local noticeStack = New("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -sc(8), 0, sc(8)),
		Size = UDim2.fromOffset(sc(184), 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AutomaticSize = Enum.AutomaticSize.Y,
		Parent = noticeGui,
	})
	New("UIListLayout", {
		Padding = UDim.new(0, sc(4)),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		Parent = noticeStack,
	})

	local NOTICE_FLAGS = {
		{ flag = "ab_enabled",        label = "Aimbot" },
		{ flag = "sa_enabled",        label = "Silent Aim" },
		{ flag = "tb_enabled",        label = "Triggerbot" },
		{ flag = "fr_enabled",        label = "Fire Rate" },
		{ flag = "esp_enabled",       label = "ESP" },
		{ flag = "no_recoil",         label = "No Recoil" },
		{ flag = "no_spread",         label = "No Spread" },
		{ flag = "always_headshot",   label = "Always Headshot" },
		{ flag = "instant_bullet",    label = "Instant Bullet" },
		{ flag = "m_fly",             label = "Fly" },
		{ flag = "m_noclip",          label = "No Clip" },
		{ flag = "m_xray",            label = "X-Ray" },
		{ flag = "m_zoom",            label = "Zoom" },
		{ flag = "m_omnisprint",      label = "Omni Sprint" },
		{ flag = "crosshair_enabled", label = "Crosshair" },
		{ flag = "esp_chams",         label = "Highlight" },
		{ flag = "w_fullbright",      label = "Full Bright" },
		{ flag = "w_nofog",           label = "No Fog" },
		{ flag = "w_noshadows",       label = "No Shadows" },
		{ flag = "w_notrees",         label = "No Leaves" },
		{ flag = "w_nograss",         label = "No Grass" },
		{ flag = "w_bloom",           label = "Bloom" },
		{ flag = "w_fovchanger",      label = "FOV Changer" },
		{ flag = "w_forcetime",       label = "Force Time" },
		{ flag = "w_ambient",         label = "Custom Ambient" },
		{ flag = "m_spectate",        label = "Spectate" },
		{ flag = "tc_enabled",        label = "Team Check" },
	}

	local _noticePrev = {}
	local _noticeOrder = 0

	local function spawnNotice(text, isOn)
		_noticeOrder += 1
		local col = isOn and T.Accent or T.Error
		local card = New("CanvasGroup", {
			Size = UDim2.fromOffset(sc(184), sc(24)),
			BackgroundColor3 = T.Bg,
			GroupTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = _noticeOrder,
			Parent = noticeStack,
		})
		Corner(sc(3), card)
		New("UIStroke", { Color = col, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = card })
		New("Frame", {
			Size = UDim2.new(0, sc(3), 1, -sc(4)),
			Position = UDim2.fromOffset(sc(2), sc(2)),
			BackgroundColor3 = col,
			BorderSizePixel = 0,
			Parent = card,
		})
		New("TextLabel", {
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(sc(10), 0),
			Size = UDim2.new(1, -sc(44), 1, 0),
			Font = Mono,
			TextSize = sc(10),
			TextColor3 = T.Text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = text,
			Parent = card,
		})
		New("TextLabel", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, -sc(6), 0.5, 0),
			Size = UDim2.fromOffset(sc(28), sc(14)),
			Font = MonoBold,
			TextSize = sc(9),
			TextColor3 = col,
			TextXAlignment = Enum.TextXAlignment.Right,
			Text = isOn and "ON" or "OFF",
			Parent = card,
		})
		Tween(card, 0.16, { GroupTransparency = 0 })
		task.delay(2, function()
			Tween(card, 0.25, { GroupTransparency = 1 })
			task.delay(0.28, function() pcall(function() card:Destroy() end) end)
		end)
	end

	-- Single lightweight 0.5s telemetry & HUD updater (eliminates redundant RenderStepped counters)
	local _start = os.clock()
	local _smoothFps = 60
	trackConnection(RunService.RenderStepped:Connect(function(dt)
		if _unloaded then return end
		if dt > 0 then
			_smoothFps = _smoothFps * 0.9 + (1 / dt) * 0.1
		end
	end))

	local _hudTick = 0
	trackConnection(RunService.Heartbeat:Connect(function(dt)
		if _unloaded then return end
		_hudTick += dt
		if _hudTick < 0.25 then return end
		local runFullStats = (_hudTick >= 0.5)
		_hudTick = _hudTick - (runFullStats and 0.5 or 0.25)

		-- Notices
		for _, entry in ipairs(NOTICE_FLAGS) do
			local cur = (Flags[entry.flag] == true)
			local prev = _noticePrev[entry.flag]
			if prev ~= nil and cur ~= prev then
				spawnNotice(entry.label, cur)
			end
			_noticePrev[entry.flag] = cur
		end

		-- Keybind List HUD
		if kbFrame then
			kbFrame.Visible = (Flags.m_keybind_list ~= false)
			if kbFrame.Visible then
				local anyActive = false
				for _, r in ipairs(_kbRows) do
					local active = (Flags[r.entry.flag] == true)
					if active then
						anyActive = true
						r.dot.BackgroundColor3 = T.Accent
						r.nameLbl.TextColor3 = T.Text
						r.keyBadge.TextColor3 = T.Accent
					else
						r.dot.BackgroundColor3 = T.Border
						r.nameLbl.TextColor3 = T.Dim
						r.keyBadge.TextColor3 = T.Dim
					end
					if r.entry.keyFlag then
						r.keyBadge.Text = keyShort(Flags[r.entry.keyFlag])
					else
						r.keyBadge.Text = active and "[ON]" or ""
					end
				end
				kbStroke.Color = anyActive and T.Accent or T.Border
			end
		end

		-- Stats & Watermark (0.5s)
		if runFullStats then
			local now = os.clock()
			local e = math.floor(now - _start)
			local fps = math.floor(_smoothFps + 0.5)
			local pingOk, pingVal = pcall(function() return LocalPlayer:GetNetworkPing() end)
			local ms = pingOk and math.floor(pingVal * 1000) or 0

			if activeTabName == "Stats" and panel.Visible then
				stTime.Set(string.format("%d:%02d", math.floor(e / 60), e % 60))
				stFps.Set(tostring(fps) .. " FPS")
				stPl.Set(tostring(#Players:GetPlayers()))
				stPing.Set(tostring(ms) .. " ms")
			end

			wmF.Visible = (Flags.m_watermark ~= false)
			if wmF.Visible then
				wmL.Text = string.format("PROJECT APEX  |  %s  |  %d FPS  |  %dms  |  %d:%02d",
					CurrentMaterialTheme:upper(), fps, ms, math.floor(e / 60), e % 60)
			end
		end
	end))
end

-- ══════════════════════════════════════════════════════════
-- 6. GAMEPLAY & PC SYSTEMS (ULTRA-OPTIMIZED)
-- ══════════════════════════════════════════════════════════

-- Shared Cached Player Roster (rebuilt every 0.25s instead of per-frame)
local _cachedPlayers = {}
local _playerCharCache = {}
local function rebuildPlayerCache()
	local myClanId = Flags.tc_enabled and LocalPlayer:GetAttribute("ClanId")
	local list = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p == LocalPlayer then continue end
		if myClanId ~= nil and p:GetAttribute("ClanId") == myClanId then continue end
		local char = p.Character
		local hum  = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if char and hum and hum.Health > 0 and root then
			local head = char:FindFirstChild("Head")
			local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or root
			list[#list + 1] = {
				player = p,
				char = char,
				hum = hum,
				root = root,
				head = head,
				torso = torso,
			}
		end
	end
	_cachedPlayers = list
end

do
	local _pCacheTick = 0
	rebuildPlayerCache()
	trackConnection(RunService.Heartbeat:Connect(function(dt)
		if _unloaded then return end
		_pCacheTick += dt
		if _pCacheTick >= 0.25 then
			_pCacheTick = 0
			rebuildPlayerCache()
		end
	end))
end

-- ── Combat: Aimbot, Silent Aim (Unified FOV), Triggerbot, Fire Rate ──
do
	local GunFire = nil
	task.spawn(function()
		if ReplicatedStorage then
			local gf = ReplicatedStorage:WaitForChild("GunFire", 15)
			if gf then GunFire = gf end
		end
	end)

	local R6_PARTS = {
		Head = "Head", Torso = "Torso",
		["Left Arm"] = "Left Arm", ["Right Arm"] = "Right Arm",
		["Left Leg"] = "Left Leg", ["Right Leg"] = "Right Leg",
	}
	local function getAimPart(char, partName)
		local mapped = R6_PARTS[partName] or partName
		return char:FindFirstChild(mapped)
			or char:FindFirstChild("Torso")
			or char:FindFirstChild("UpperTorso")
			or char:FindFirstChild("HumanoidRootPart")
	end

	local function screenDist(worldPos)
		local cam = workspace.CurrentCamera
		if not cam then return math.huge end
		local sp, onScreen = cam:WorldToViewportPoint(worldPos)
		if not onScreen or sp.Z <= 0 then return math.huge end
		local vp = cam.ViewportSize
		local dx, dy = sp.X - vp.X * 0.5, sp.Y - vp.Y * 0.5
		return math.sqrt(dx * dx + dy * dy)
	end

	local _visParamsAim = RaycastParams.new()
	_visParamsAim.FilterType = Enum.RaycastFilterType.Exclude
	local function isPartVisible(char, targetPart)
		local part = targetPart or char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
		if not part then return false end
		local cam = workspace.CurrentCamera
		if not cam then return false end
		_visParamsAim.FilterDescendantsInstances = { LocalPlayer.Character, char }
		local hit = workspace:Raycast(cam.CFrame.Position, part.Position - cam.CFrame.Position, _visParamsAim)
		return hit == nil
	end

	local function getClosestEnemy(partName, fovPx, maxWorldDist, requireVis)
		local bestVisible, bestVisibleScore = nil, math.huge
		local bestAny, bestAnyScore = nil, math.huge
		local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		if not myRoot then return nil end
		local myPos = myRoot.Position

		for i = 1, #_cachedPlayers do
			local e = _cachedPlayers[i]
			if not e.char.Parent or e.hum.Health <= 0 then continue end
			local part = (partName == "Head" and e.head) or getAimPart(e.char, partName or "Head")
			if not part then continue end
			local worldDist = (part.Position - myPos).Magnitude
			if maxWorldDist and worldDist > maxWorldDist then continue end
			local sd = screenDist(part.Position)
			if fovPx and fovPx < math.huge and sd > fovPx then continue end
			if isPartVisible(e.char, part) then
				if sd < bestVisibleScore then bestVisibleScore = sd; bestVisible = e end
			elseif not requireVis then
				if sd < bestAnyScore then bestAnyScore = sd; bestAny = e end
			end
		end
		return bestVisible or bestAny
	end

	local function isBindHeld(key)
		if not key then return false end
		if typeof(key) == "EnumItem" then
			if key.EnumType == Enum.KeyCode then
				return UserInputService:IsKeyDown(key)
			elseif key.EnumType == Enum.UserInputType then
				return UserInputService:IsMouseButtonPressed(key)
			end
		end
		return false
	end

	-- Aimbot prediction: camera steering only, no bullet travel time
	local function predictPosAimbot(partPos, vel, lagCompMs)
		local pingOk, pingVal = pcall(function() return LocalPlayer:GetNetworkPing() end)
		local ping = math.min(pingOk and pingVal or 0, 0.1)
		local extraLag = (tonumber(lagCompMs) or 0) / 1000
		return partPos + vel * (ping + extraLag)
	end

	-- Silent Aim prediction: bullet travel + ping + lag comp
	local function predictPos(partPos, vel, camPos, lagCompMs)
		local bulletSpeed = Flags.sa_bulletspeed or 2000
		local dist = (partPos - camPos).Magnitude
		local travelTime = dist / bulletSpeed
		local pingOk, pingVal = pcall(function() return LocalPlayer:GetNetworkPing() end)
		local ping = math.min(pingOk and pingVal or 0, 0.1)
		local extraLag = (tonumber(lagCompMs) or 0) / 1000
		local speed = vel.Magnitude
		local speedScale = Flags.sa_lead_accel and math.clamp(1 - (speed / 80), 0, 1) or 1
		local pingOffset = (ping + extraLag) * speedScale
		return partPos + vel * (travelTime + pingOffset)
	end

	-- Unified FOV Circle (Used by both Aimbot and Silent Aim)
	local fovGui = New("ScreenGui", {
		Name = "ProjectApexFOV",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = GetParentGui(),
	})

	local fovCircle = New("Frame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Visible = false,
		Parent = fovGui,
	})
	Corner(9999, fovCircle)
	local fovBorder = New("UIStroke", {
		Color = T.Accent,
		Transparency = 0.35,
		Thickness = 1.2,
		Parent = fovCircle,
	})
	bindTheme(fovBorder, "Color", "Accent")

	trackConnection(RunService.RenderStepped:Connect(function()
		if _unloaded then return end
		local showAb = Flags.ab_enabled == true
		local showSa = Flags.sa_enabled == true and (Flags.sa_fov_show ~= false)
		if showAb or showSa then
			local cam = workspace.CurrentCamera
			if not cam then return end
			local vp = cam.ViewportSize
			local fov = Flags.ab_fov or 80
			fovCircle.Position = UDim2.fromOffset(vp.X * 0.5, vp.Y * 0.5)
			fovCircle.Size     = UDim2.fromOffset(fov * 2, fov * 2)
			fovCircle.Visible  = true
		else
			fovCircle.Visible = false
		end
	end))

	-- GunFire Hook (Silent Aim uses unified ab_fov, Always Headshot, Instant Bullet, No Spread)
	local _saHooked = false
	trackConnection(RunService.Heartbeat:Connect(function()
		if _unloaded or _saHooked or not GunFire or type(hookfunction) ~= "function" then return end
		_saHooked = true
		local orig = GunFire.FireServer
		local wrapFn = newcclosure or function(f) return f end
		hookfunction(orig, wrapFn(function(self, ...)
			if _unloaded then return orig(self, ...) end
			local args = { ... }
			local cam = workspace.CurrentCamera
			local camOrigin = cam and cam.CFrame.Position or Vector3.zero
			local origin = (typeof(args[1]) == "Vector3") and args[1] or camOrigin
			local unifiedFov = Flags.ab_fov or 80

			if Flags.ab_enabled and isBindHeld(Flags.ab_key) and not Flags.sa_enabled then
				local partName = Flags.ab_part or "Head"
				local target = getClosestEnemy(partName, unifiedFov, Flags.ab_maxdist or 1000)
				if target then
					local part = getAimPart(target.char, partName)
					if part then
						local aimPos = Flags.ab_predict
							and predictPos(part.Position, target.root.AssemblyLinearVelocity, origin, Flags.ab_lag_comp)
							or part.Position
						local dist = (part.Position - origin).Magnitude
						if dist <= 80 then args[1] = aimPos end
						args[3] = (aimPos - origin).Unit
					end
				end
			end

			if Flags.sa_enabled then
				local saPartName = Flags.sa_part or "Head"
				local target = getClosestEnemy(saPartName, unifiedFov, Flags.ab_maxdist or 1000, Flags.sa_vischeck)
				if target then
					local part = getAimPart(target.char, saPartName)
					if part and typeof(origin) == "Vector3" then
						local aimPos = Flags.sa_predict
							and predictPos(part.Position, target.root.AssemblyLinearVelocity, origin, Flags.sa_lag_comp)
							or part.Position
						local dist = (part.Position - origin).Magnitude
						if dist <= 80 then args[1] = aimPos end
						args[3] = (aimPos - origin).Unit
					end
				end
			end

			if (Flags.always_headshot or Flags.instant_bullet) and cam then
				local target = getClosestEnemy("Head", unifiedFov, Flags.ab_maxdist or 1000, false)
				if target and target.head then
					local targetPos = predictPos(target.head.Position, target.root.AssemblyLinearVelocity, camOrigin, Flags.sa_lag_comp)
					if Flags.instant_bullet then
						if #args >= 1 and typeof(args[1]) == "Vector3" then args[1] = targetPos end
						camOrigin = targetPos
					end
					local dir = (targetPos - camOrigin)
					if dir.Magnitude > 0.01 then args[3] = dir.Unit end
					return orig(self, (table.unpack or unpack)(args))
				end
			end

			if Flags.no_spread and cam then
				if #args >= 3 and typeof(args[3]) == "Vector3" then
					args[3] = cam.CFrame.LookVector
				end
			end

			return orig(self, (table.unpack or unpack)(args))
		end))
	end))

	-- No Recoil
	local function applyNoRecoilToChar(char)
		if not char then return end
		for _, tool in ipairs(char:GetChildren()) do
			if tool:IsA("Tool") then
				pcall(function() RunService:UnbindFromRenderStep("Recoil_" .. tool.Name) end)
			end
		end
	end
	trackConnection(RunService.Heartbeat:Connect(function()
		if _unloaded then return end
		if Flags.no_recoil then
			applyNoRecoilToChar(LocalPlayer.Character)
		end
	end))
	local function bindNoRecoilChar(char)
		char.ChildAdded:Connect(function(child)
			if child:IsA("Tool") and Flags.no_recoil then
				task.defer(function()
					pcall(function() RunService:UnbindFromRenderStep("Recoil_" .. child.Name) end)
				end)
			end
		end)
	end
	LocalPlayer.CharacterAdded:Connect(bindNoRecoilChar)
	if LocalPlayer.Character then bindNoRecoilChar(LocalPlayer.Character) end

	-- Aimbot (PC Hold Key)
	trackConnection(RunService.RenderStepped:Connect(function()
		if _unloaded then return end
		if not Flags.ab_enabled or not isBindHeld(Flags.ab_key) then return end
		local partName = Flags.ab_part or "Head"
		local target = getClosestEnemy(partName, Flags.ab_fov or 80, Flags.ab_maxdist or 1000)
		if not target then return end
		local part = getAimPart(target.char, partName)
		if not part then return end
		local cam = workspace.CurrentCamera
		if not cam then return end
		local targetPos = part.Position
		if Flags.ab_predict then
			targetPos = predictPosAimbot(part.Position, target.root.AssemblyLinearVelocity, Flags.ab_lag_comp)
		end
		local sp, onScreen = cam:WorldToViewportPoint(targetPos)
		if not onScreen or sp.Z <= 0 then return end
		local smooth = math.clamp((Flags.ab_smooth or 10) / 50, 0.01, 1)
		local w = cam.CFrame
		cam.CFrame = w:Lerp(CFrame.lookAt(w.Position, targetPos), math.clamp(1 - smooth, 0.01, 0.99))
	end))

	-- Fire Rate Changer (weapon-only: only fires when a gun tool is equipped)
	local _frLastFire = 0
	local WEAPON_KEYWORDS = { "gun", "rifle", "pistol", "smg", "shotgun", "sniper", "ak", "m4", "ar", "mp", "sr", "r80", "viper", "mtac", "prototype", "vintage", "apc" }
	local function isWeaponTool(tool)
		if not tool then return false end
		local lower = tool.Name:lower()
		for _, kw in ipairs(WEAPON_KEYWORDS) do
			if lower:find(kw, 1, true) then return true end
		end
		-- Also check if the tool has a GunFire remote or a "Fire" event (common gun pattern)
		if tool:FindFirstChild("Fire") or tool:FindFirstChild("GunFire") then return true end
		if GunFire and tool:IsDescendantOf(LocalPlayer.Character or game) then return true end
		return false
	end
	trackConnection(RunService.Heartbeat:Connect(function()
		if _unloaded or not Flags.fr_enabled then return end
		local char = LocalPlayer.Character
		if not char then return end
		local tool = char:FindFirstChildOfClass("Tool")
		if not tool or not isWeaponTool(tool) then return end
		local interval = 60 / math.max(Flags.fr_rpm or 600, 1)
		if os.clock() - _frLastFire < interval then return end
		_frLastFire = os.clock()
		if type(mouse1press) == "function" and type(mouse1release) == "function" then
			mouse1press()
			task.delay(0.03, mouse1release)
		end
	end))

	-- Triggerbot
	local _tbLastFire = 0
	trackConnection(RunService.Heartbeat:Connect(function()
		if _unloaded or not Flags.tb_enabled then return end
		if Flags.tb_key ~= nil and not isBindHeld(Flags.tb_key) then return end
		local delaySec = (Flags.tb_delay or 50) / 1000
		if os.clock() - _tbLastFire < delaySec then return end
		local partName = (Flags.ab_enabled and Flags.ab_part) or "Head"
		local fov = Flags.tb_fov or 15
		if Flags.ab_enabled and isBindHeld(Flags.ab_key) then
			fov = math.min(fov, 12)
		end
		local target = getClosestEnemy(partName, fov, Flags.tb_maxdist or 850, true)
		if not target then return end
		_tbLastFire = os.clock()
		if type(mouse1press) == "function" and type(mouse1release) == "function" then
			mouse1press()
			task.delay(0.05, mouse1release)
		end
	end))

end

-- ── Visual: Player ESP (Fixed Line Tracers & Fast Bounding Box), Crosshair ──
do
	local espGui = New("ScreenGui", {
		Name = "ProjectApexESP",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
		Parent = GetParentGui(),
	})

	local _espData = {}
	local _visCache = {}
	local _visTick = {}
	local _visParams = RaycastParams.new()
	_visParams.FilterType = Enum.RaycastFilterType.Exclude

	local function isVisible(p, char, torso)
		local now = os.clock()
		if not _visTick[p] or (now - _visTick[p]) >= 0.1 then
			_visTick[p] = now
			local cam = workspace.CurrentCamera
			if not cam then return false end
			_visParams.FilterDescendantsInstances = { LocalPlayer.Character, char }
			local hit = workspace:Raycast(cam.CFrame.Position, torso.Position - cam.CFrame.Position, _visParams)
			_visCache[p] = (hit == nil)
		end
		return _visCache[p]
	end

	-- Fast 2-point Head/Feet projection (replaces expensive 64-corner per-part loop)
	local function getFastCharBounds(cam, root, head)
		local rootPos = root.Position
		local topWorld = head and (head.Position + Vector3.new(0, 0.75, 0)) or (rootPos + Vector3.new(0, 2.75, 0))
		local botWorld = rootPos - Vector3.new(0, 3.0, 0)

		local spTop, onTop = cam:WorldToViewportPoint(topWorld)
		local spBot, onBot = cam:WorldToViewportPoint(botWorld)
		if (not onTop and not onBot) or spTop.Z <= 0 or spBot.Z <= 0 then
			return nil
		end

		local h = math.max(12, math.abs(spBot.Y - spTop.Y))
		local w = h * 0.58
		local cx = (spTop.X + spBot.X) * 0.5
		local y1 = math.min(spTop.Y, spBot.Y)
		local y2 = y1 + h
		return cx - w * 0.5, y1, cx + w * 0.5, y2
	end

	local function makeESP(p)
		if _espData[p] then return end
		local d = {}
		local boxFrame = New("Frame", { BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, Parent = espGui })
		local function makeLine()
			return New("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), Parent = boxFrame })
		end
		d.boxTop = makeLine(); d.boxBottom = makeLine(); d.boxLeft = makeLine(); d.boxRight = makeLine(); d.boxFrame = boxFrame
		d.nameLabel = New("TextLabel", {
			BackgroundTransparency = 1, TextStrokeTransparency = 0.5, TextStrokeColor3 = Color3.new(0, 0, 0),
			Font = Enum.Font.GothamBold, TextSize = 12, Visible = false, Parent = espGui,
		})
		d.healthBg = New("Frame", { BackgroundColor3 = Color3.fromRGB(30, 30, 30), BorderSizePixel = 0, Visible = false, Parent = espGui })
		d.healthFill = New("Frame", {
			BackgroundColor3 = Color3.fromRGB(80, 255, 120), BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Parent = d.healthBg,
		})
		d.healthText = New("TextLabel", {
			BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(80, 255, 120),
			TextStrokeTransparency = 0.3, TextStrokeColor3 = Color3.new(0, 0, 0),
			Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Center,
			Visible = false, Parent = espGui,
		})
		d.distLabel = New("TextLabel", {
			BackgroundTransparency = 1, TextStrokeTransparency = 0.5, TextStrokeColor3 = Color3.new(0, 0, 0),
			Font = Enum.Font.GothamBold, TextSize = 11, Visible = false, Parent = espGui,
		})
		-- Centered AnchorPoint (0.5, 0.5) positioned at exact midpoint so rotation pivots accurately to enemy
		d.tracer = New("Frame", {
			BackgroundColor3 = Color3.fromRGB(0, 180, 255), BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, Parent = espGui,
		})
		d.highlight = New("Highlight", {
			FillTransparency = 0.5, OutlineTransparency = 0,
			DepthMode = Enum.HighlightDepthMode.AlwaysOnTop, Enabled = false, Parent = espGui,
		})
		_espData[p] = d
	end

	local function removeESP(p)
		local d = _espData[p]
		if not d then return end
		for _, k in ipairs({ "boxFrame", "nameLabel", "healthBg", "healthText", "distLabel", "tracer", "highlight" }) do
			pcall(function() d[k]:Destroy() end)
		end
		_espData[p] = nil
	end

	local function hideESP(d)
		d.boxFrame.Visible = false; d.nameLabel.Visible = false; d.healthBg.Visible = false
		d.healthText.Visible = false; d.distLabel.Visible = false; d.tracer.Visible = false
		d.highlight.Enabled = false
	end

	local function drawBox(d, x1, y1, x2, y2, col)
		local w, h = math.max(2, x2 - x1), math.max(2, y2 - y1)
		d.boxFrame.Position = UDim2.fromOffset(x1, y1); d.boxFrame.Size = UDim2.fromOffset(w, h); d.boxFrame.Visible = true
		d.boxTop.Position = UDim2.fromOffset(0, 0); d.boxTop.Size = UDim2.fromOffset(w, 1); d.boxTop.BackgroundColor3 = col
		d.boxBottom.Position = UDim2.fromOffset(0, h - 1); d.boxBottom.Size = UDim2.fromOffset(w, 1); d.boxBottom.BackgroundColor3 = col
		d.boxLeft.Position = UDim2.fromOffset(0, 0); d.boxLeft.Size = UDim2.fromOffset(1, h); d.boxLeft.BackgroundColor3 = col
		d.boxRight.Position = UDim2.fromOffset(w - 1, 0); d.boxRight.Size = UDim2.fromOffset(1, h); d.boxRight.BackgroundColor3 = col
	end

	-- Fixed Tracer Math: Midpoint Positioning + Atan2 Rotation
	local function drawTracer(d, vp, tx, ty, col, origin)
		local ox, oy
		if origin == "Center" then
			ox, oy = vp.X * 0.5, vp.Y * 0.5
		elseif origin == "Mouse" then
			local mp = UserInputService:GetMouseLocation()
			ox, oy = mp.X, mp.Y
		else
			ox, oy = vp.X * 0.5, vp.Y
		end
		local dx, dy = tx - ox, ty - oy
		local len = math.sqrt(dx * dx + dy * dy)
		if len < 2 then
			d.tracer.Visible = false
			return
		end
		d.tracer.Position = UDim2.fromOffset((ox + tx) * 0.5, (oy + ty) * 0.5)
		d.tracer.Size = UDim2.fromOffset(len, 1.5)
		d.tracer.Rotation = math.deg(math.atan2(dy, dx))
		d.tracer.BackgroundColor3 = col
		d.tracer.Visible = true
	end

	trackConnection(RunService.RenderStepped:Connect(function()
		if _unloaded then return end
		local enabled = (Flags.esp_enabled == true)
		if not enabled then
			for _, d in pairs(_espData) do hideESP(d) end
			return
		end

		local cam = workspace.CurrentCamera
		if not cam then return end
		local vp = cam.ViewportSize
		local myChar = LocalPlayer.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
		local maxDist = Flags.esp_maxdist or 1500
		local textSize = Flags.esp_textsize or 12
		local lineH = textSize + 4
		local myClanId = Flags.tc_enabled and LocalPlayer:GetAttribute("ClanId")

		for _, p in ipairs(Players:GetPlayers()) do
			if p == LocalPlayer then continue end
			if myClanId ~= nil and p:GetAttribute("ClanId") == myClanId then
				if _espData[p] then hideESP(_espData[p]) end
				continue
			end
			if not _espData[p] then makeESP(p) end
			local d = _espData[p]
			if not d then continue end

			local char = p.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if not char or not hum or hum.Health <= 0 or not root then
				hideESP(d); continue
			end

			local dist = myRoot and (root.Position - myRoot.Position).Magnitude or 0
			if dist > maxDist then hideESP(d); continue end

			local head = char:FindFirstChild("Head")
			local x1, y1, x2, y2 = getFastCharBounds(cam, root, head)
			if not x1 then hideESP(d); continue end

			local bw, bh = x2 - x1, y2 - y1
			local labelW = math.max(bw + 40, 120)
			local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or root
			local visible = isVisible(p, char, torso)

			if Flags.esp_box then
				local col = visible and (Flags.esp_box_col or Color3.new(1, 1, 1)) or Color3.fromRGB(255, 60, 60)
				drawBox(d, x1, y1, x2, y2, col)
			else
				d.boxFrame.Visible = false
			end

			if Flags.esp_name then
				d.nameLabel.Text = p.DisplayName
				d.nameLabel.TextColor3 = Flags.esp_name_col or Color3.new(1, 1, 1)
				d.nameLabel.TextSize = textSize
				d.nameLabel.Size = UDim2.fromOffset(labelW, lineH)
				d.nameLabel.Position = UDim2.fromOffset((x1 + x2) * 0.5 - labelW * 0.5, y1 - lineH - 2)
				d.nameLabel.TextXAlignment = Enum.TextXAlignment.Center
				d.nameLabel.Visible = true
			else
				d.nameLabel.Visible = false
			end

			local bottomY = y2 + 2
			if Flags.esp_health then
				local curHp = math.floor(hum.Health + 0.5)
				local maxHp = math.floor(math.max(hum.MaxHealth, 1) + 0.5)
				local hp = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
				local col = Flags.esp_health_col or Color3.fromRGB(80, 255, 120)
				d.healthBg.Position = UDim2.fromOffset(x1 - 6, y1)
				d.healthBg.Size = UDim2.fromOffset(3, bh)
				d.healthBg.Visible = true
				d.healthFill.BackgroundColor3 = col
				d.healthFill.Size = UDim2.new(1, 0, hp, 0)

				d.healthText.Text = string.format("%d/%d", curHp, maxHp)
				d.healthText.TextColor3 = col
				d.healthText.TextSize = textSize
				d.healthText.Size = UDim2.fromOffset(labelW, lineH)
				d.healthText.Position = UDim2.fromOffset((x1 + x2) * 0.5 - labelW * 0.5, bottomY)
				d.healthText.TextXAlignment = Enum.TextXAlignment.Center
				d.healthText.Visible = true
				bottomY += lineH
			else
				d.healthBg.Visible = false
				d.healthText.Visible = false
			end

			if Flags.esp_dist then
				d.distLabel.Text = math.floor(dist) .. "m"
				d.distLabel.TextColor3 = Flags.esp_name_col or Color3.new(1, 1, 1)
				d.distLabel.TextSize = textSize
				d.distLabel.Size = UDim2.fromOffset(labelW, lineH)
				d.distLabel.Position = UDim2.fromOffset((x1 + x2) * 0.5 - labelW * 0.5, bottomY)
				d.distLabel.TextXAlignment = Enum.TextXAlignment.Center
				d.distLabel.Visible = true
			else
				d.distLabel.Visible = false
			end

			if Flags.esp_tracer then
				drawTracer(d, vp, (x1 + x2) * 0.5, y2, Flags.esp_tracer_col or Color3.fromRGB(0, 180, 255), Flags.esp_tracer_origin or "Bottom")
			else
				d.tracer.Visible = false
			end

			if Flags.esp_chams then
				d.highlight.Adornee = char
				d.highlight.FillColor = Flags.esp_fill_col or Color3.fromRGB(255, 60, 90)
				d.highlight.FillTransparency = 1 - (Flags.esp_fill_opacity or 50) / 100
				d.highlight.OutlineColor = Flags.esp_outline_col or Color3.new(1, 1, 1)
				d.highlight.Enabled = true
			else
				d.highlight.Enabled = false
			end
		end

		for p in pairs(_espData) do
			if not p.Parent then
				_visCache[p] = nil
				_visTick[p] = nil
				removeESP(p)
			end
		end
	end))
	trackConnection(Players.PlayerRemoving:Connect(removeESP))
end

-- Crosshair
do
	local chGui = New("ScreenGui", {
		Name = "ProjectApexCH",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = GetParentGui(),
	})
	local function makeLine()
		return New("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Visible = false, Parent = chGui })
	end
	local chTop = makeLine(); local chBtm = makeLine(); local chLft = makeLine(); local chRgt = makeLine()

	trackConnection(RunService.RenderStepped:Connect(function()
		if _unloaded then return end
		if not Flags.crosshair_enabled then
			if chTop.Visible then
				chTop.Visible = false; chBtm.Visible = false; chLft.Visible = false; chRgt.Visible = false
			end
			return
		end
		local cam = workspace.CurrentCamera
		if not cam then return end
		local vp = cam.ViewportSize
		local cx, cy = vp.X * 0.5, vp.Y * 0.5
		local gap = Flags.crosshair_gap or 4
		local size = Flags.crosshair_size or 8
		local thick = Flags.crosshair_thick or 1
		local col = Flags.crosshair_col or Color3.new(1, 1, 1)
		chTop.BackgroundColor3 = col; chTop.Size = UDim2.fromOffset(thick, size); chTop.Position = UDim2.fromOffset(cx, cy - gap - size * 0.5); chTop.Visible = true
		chBtm.BackgroundColor3 = col; chBtm.Size = UDim2.fromOffset(thick, size); chBtm.Position = UDim2.fromOffset(cx, cy + gap + size * 0.5); chBtm.Visible = true
		chLft.BackgroundColor3 = col; chLft.Size = UDim2.fromOffset(size, thick); chLft.Position = UDim2.fromOffset(cx - gap - size * 0.5, cy); chLft.Visible = true
		chRgt.BackgroundColor3 = col; chRgt.Size = UDim2.fromOffset(size, thick); chRgt.Position = UDim2.fromOffset(cx + gap + size * 0.5, cy); chRgt.Visible = true
	end))
end

-- ── World ESP (Cached Object Discovery at 0.25s + Fast 2D Projection) ──
do
	local wGui = New("ScreenGui", {
		Name = "ProjectApexWorldESP",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
		Parent = GetParentGui(),
	})

	local _wl = {}
	local _c4Cache = {}
	local _rocketData = {}
	local _rocketFolders = { "FiredRockets", "SpawnedRockets", "Rockets" }
	local _cachedWorldItems = {}

	local function playAlertSound(dist)
		local vol = math.clamp(1 - dist / 500, 0.1, 1)
		local snd = Instance.new("Sound")
		snd.SoundId = "rbxassetid://9125402735"
		snd.Volume = vol
		snd.Parent = workspace
		snd:Play()
		if Debris then Debris:AddItem(snd, 2) end
	end

	local function getLabel(id)
		if not _wl[id] then
			local bg = New("Frame", {
				BackgroundColor3 = Color3.new(0, 0, 0),
				BackgroundTransparency = 0.5,
				BorderSizePixel = 0,
				AutomaticSize = Enum.AutomaticSize.XY,
				Parent = wGui,
			})
			local lbl = New("TextLabel", {
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				TextSize = 11,
				TextStrokeTransparency = 0.4,
				TextStrokeColor3 = Color3.new(0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.XY,
				Parent = bg,
			})
			_wl[id] = { bg = bg, lbl = lbl }
		end
		return _wl[id]
	end

	local function hideL(id)
		local e = _wl[id]
		if e and e.bg.Visible then e.bg.Visible = false end
	end

	local function placeL(id, pos, text, col)
		local cam = workspace.CurrentCamera
		if not cam then return end
		local sp, on = cam:WorldToViewportPoint(pos)
		if not on or sp.Z <= 0 then hideL(id); return end
		local e = getLabel(id)
		e.lbl.Text = text
		e.lbl.TextColor3 = col or Color3.new(1, 1, 1)
		e.bg.Position = UDim2.fromOffset(sp.X, sp.Y)
		e.bg.Visible = true
	end

	local function resolvePart(obj)
		if obj:IsA("BasePart") then return obj end
		if obj.PrimaryPart then return obj.PrimaryPart end
		return obj:FindFirstChildWhichIsA("BasePart", true)
	end

	local oreNames = { ironore = true, ["iron ore"] = true, nitrateore = true, ["nitrate ore"] = true, stone = true }
	local harvNames = { cactus1 = true, cactus2 = true, cactus3 = true, pine1 = true, pine2 = true, tree1 = true, tree2 = true }

	local function anyWorldEspActive()
		return Flags.wesp_harv or Flags.wesp_ore or Flags.wesp_sleepers
			or Flags.wesp_c4 or Flags.wesp_c4_alert or Flags.wesp_rockets
			or Flags.wesp_turrets or Flags.wesp_storage or Flags.wesp_beds
			or Flags.wesp_barricades or Flags.wesp_flags or Flags.wesp_other
	end

	-- Scan workspace folders every 0.25s instead of every frame
	local function scanWorldItems()
		table.clear(_cachedWorldItems)
		if not anyWorldEspActive() then return end

		local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		local myPos = myRoot and myRoot.Position
		local maxDist = Flags.wesp_maxdist or 1000
		local cam = workspace.CurrentCamera
		local camPos = cam and cam.CFrame.Position or Vector3.zero
		local t = os.clock()

		if Flags.wesp_harv or Flags.wesp_ore then
			local folder = workspace:FindFirstChild("SpawnedHarvestables")
			if folder then
				for _, obj in ipairs(folder:GetChildren()) do
					local part = resolvePart(obj)
					if part and myPos then
						local dist = (part.Position - myPos).Magnitude
						if dist <= maxDist then
							local rawLower = obj.Name:lower()
							local compactLower = rawLower:gsub("%s+", "")
							local isOre = oreNames[rawLower] or oreNames[compactLower] or rawLower:find("ironore", 1, true) or rawLower:find("nitrateore", 1, true) or rawLower == "stone"
							local isHarv = harvNames[rawLower] or harvNames[compactLower] or rawLower:find("cactus", 1, true) or rawLower:find("tree", 1, true) or rawLower:find("pine", 1, true)
							if (isOre and Flags.wesp_ore) or (isHarv and Flags.wesp_harv) then
								_cachedWorldItems[#_cachedWorldItems + 1] = {
									id = "harv_" .. obj:GetDebugId(),
									part = part,
									text = obj.Name .. " [" .. math.floor(dist) .. "m]",
									col = isOre and Color3.fromRGB(250, 204, 21) or Color3.fromRGB(100, 220, 100),
								}
							end
						end
					end
				end
			end
		end

		if Flags.wesp_sleepers then
			local folder = workspace:FindFirstChild("OfflineSleepers")
			if folder then
				for _, obj in ipairs(folder:GetChildren()) do
					local part = resolvePart(obj)
					if part and myPos then
						local dist = (part.Position - myPos).Magnitude
						if dist <= maxDist then
							_cachedWorldItems[#_cachedWorldItems + 1] = {
								id = "slp_" .. obj:GetDebugId(),
								part = part,
								text = "SLEEPER: " .. obj.Name .. " [" .. math.floor(dist) .. "m]",
								col = Color3.fromRGB(170, 170, 220),
							}
						end
					end
				end
			end
		end

		if Flags.wesp_turrets or Flags.wesp_storage or Flags.wesp_beds or Flags.wesp_barricades or Flags.wesp_flags or Flags.wesp_other then
			local folder = workspace:FindFirstChild("PlacedDeployables")
			if folder then
				for _, obj in ipairs(folder:GetChildren()) do
					local part = resolvePart(obj)
					if part and myPos then
						local dist = (part.Position - myPos).Magnitude
						if dist <= maxDist then
							local kind = obj.Name
							local isStorage = (kind == "LargeBox" or kind == "SmallBox" or kind == "ModularContainer")
							local isBed = (kind == "RespawnPad")
							local isFlag = (kind == "Flag" or kind:find("Flag", 1, true) ~= nil)
							local col, show
							if kind == "Turret" and Flags.wesp_turrets then col = Color3.fromRGB(244, 63, 94); show = true
							elseif isStorage and Flags.wesp_storage then col = Color3.fromRGB(245, 158, 11); show = true
							elseif isBed and Flags.wesp_beds then col = Color3.fromRGB(99, 102, 241); show = true
							elseif kind == "Barricade" and Flags.wesp_barricades then col = Color3.fromRGB(168, 85, 247); show = true
							elseif isFlag and Flags.wesp_flags then col = Color3.fromRGB(56, 189, 248); show = true
							elseif Flags.wesp_other and not (kind == "Turret" or isStorage or isBed or kind == "Barricade" or isFlag) then
								col = Color3.fromRGB(180, 180, 180); show = true
							end
							if show then
								_cachedWorldItems[#_cachedWorldItems + 1] = {
									id = "dep_" .. obj:GetDebugId(),
									part = part,
									text = kind .. " [" .. math.floor(dist) .. "m]",
									col = col,
								}
							end
						end
					end
				end
			end
		end

		if Flags.wesp_c4 or Flags.wesp_c4_alert then
			local c4folder = workspace:FindFirstChild("PlacedC4")
			if c4folder then
				for _, obj in ipairs(c4folder:GetChildren()) do
					local part = resolvePart(obj)
					if part then
						local id = "c4_" .. obj:GetDebugId()
						if not _c4Cache[id] then
							_c4Cache[id] = { part = part, pos = part.Position, expireAt = t + 30 }
							if Flags.wesp_c4_alert then task.spawn(playAlertSound, (part.Position - camPos).Magnitude) end
						else
							_c4Cache[id].part = part
							_c4Cache[id].pos = part.Position
						end
					end
				end
			end
			for id, data in pairs(_c4Cache) do
				local remaining = data.expireAt - t
				if remaining > 0 then
					local pos = (data.part and data.part.Parent) and data.part.Position or data.pos
					local dist = math.floor((pos - camPos).Magnitude)
					_cachedWorldItems[#_cachedWorldItems + 1] = {
						id = id,
						part = data.part,
						fallbackPos = pos,
						text = string.format("C4 [%dm | %.1fs]", dist, remaining),
						col = Color3.fromRGB(255, 60, 60),
					}
				else
					_c4Cache[id] = nil
				end
			end
		end

		if Flags.wesp_rockets then
			for _, fname in ipairs(_rocketFolders) do
				local folder = workspace:FindFirstChild(fname)
				if folder then
					for _, obj in ipairs(folder:GetChildren()) do
						local part = resolvePart(obj)
						if part then
							local id = "rkt_" .. obj:GetDebugId()
							if not _rocketData[id] then
								_rocketData[id] = { part = part, pos = part.Position, expireAt = t + 15 }
							else
								_rocketData[id].part = part
								_rocketData[id].pos = part.Position
							end
						end
					end
				end
			end
			for id, data in pairs(_rocketData) do
				local remaining = data.expireAt - t
				if remaining > 0 then
					local pos = (data.part and data.part.Parent) and data.part.Position or data.pos
					local dist = math.floor((pos - camPos).Magnitude)
					local lbl = Flags.wesp_rocket_timer and string.format("ROCKET [%dm | %.1fs]", dist, remaining) or string.format("ROCKET [%dm]", dist)
					_cachedWorldItems[#_cachedWorldItems + 1] = {
						id = id,
						part = data.part,
						fallbackPos = pos,
						text = lbl,
						col = Color3.fromRGB(255, 150, 40),
					}
				else
					_rocketData[id] = nil
				end
			end
		end
	end

	local _wScanTick = 0
	trackConnection(RunService.Heartbeat:Connect(function(dt)
		if _unloaded then return end
		_wScanTick += dt
		if _wScanTick >= 0.25 then
			_wScanTick = 0
			scanWorldItems()
		end
	end))

	local _drawnWorld = {}
	trackConnection(RunService.RenderStepped:Connect(function()
		if _unloaded then return end
		if #_cachedWorldItems == 0 then
			for id in pairs(_wl) do hideL(id) end
			return
		end
		table.clear(_drawnWorld)
		for i = 1, #_cachedWorldItems do
			local item = _cachedWorldItems[i]
			local pos = (item.part and item.part.Parent) and item.part.Position or item.fallbackPos
			if pos then
				_drawnWorld[item.id] = true
				placeL(item.id, pos, item.text, item.col)
			end
		end
		for id in pairs(_wl) do
			if not _drawnWorld[id] then hideL(id) end
		end
	end))
end

-- ── World Environment, Lighting, Leaves, Grass ────────────
local _origBrightness    = Lighting.Brightness
local _origAmbient       = Lighting.Ambient
local _origOutdoor       = Lighting.OutdoorAmbient
local _origFogEnd        = Lighting.FogEnd
local _origFogStart      = Lighting.FogStart
local _origGlobalShadows = Lighting.GlobalShadows
local _origClockTime     = Lighting.ClockTime
local _hiddenTrees       = {}

do
	local _prevFB, _prevAmb, _prevFog, _prevShad, _prevTime = false, false, false, false, false
	local _noTreesConn = nil
	local _prevNoTrees = false

	local function hideObj(obj)
		if obj and obj.Parent then
			_hiddenTrees[#_hiddenTrees + 1] = { obj, obj.Parent }
			obj.Parent = nil
		end
	end

	local function hideLeaves(v)
		local leaves = v:FindFirstChild("Leaves")
		if leaves then hideObj(leaves) end
		for _, desc in ipairs(v:GetDescendants()) do
			if desc.Name == "Leaves" and (desc:IsA("BasePart") or desc:IsA("MeshPart") or desc:IsA("UnionOperation") or desc:IsA("Model")) then
				hideObj(desc)
			end
		end
	end

	local function applyNoTrees(enabled)
		if enabled then
			local sh = workspace:FindFirstChild("SpawnedHarvestables")
			if sh then
				for _, v in ipairs(sh:GetChildren()) do hideLeaves(v) end
				if not _noTreesConn then
					_noTreesConn = sh.ChildAdded:Connect(function(v)
						if not Flags.w_notrees then return end
						task.defer(function()
							hideLeaves(v)
							v.DescendantAdded:Connect(function(desc)
								if Flags.w_notrees and desc.Name == "Leaves" then
									task.defer(function() hideObj(desc) end)
								end
							end)
						end)
					end)
				end
			end
		else
			if _noTreesConn then _noTreesConn:Disconnect(); _noTreesConn = nil end
			for _, entry in ipairs(_hiddenTrees) do
				pcall(function() entry[1].Parent = entry[2] end)
			end
			table.clear(_hiddenTrees)
		end
	end

	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		trackConnection(terrain:GetPropertyChangedSignal("Decoration"):Connect(function()
			if not _unloaded and Flags.w_nograss and terrain.Decoration == true then
				terrain.Decoration = false
			end
		end))
	end

	local _envTick = 0
	trackConnection(RunService.Heartbeat:Connect(function(dt)
		if _unloaded then return end
		_envTick += dt
		if _envTick < 0.2 then return end
		_envTick = 0

		if Flags.w_fullbright then
			Lighting.Brightness = 10
			Lighting.Ambient = Color3.new(1, 1, 1)
			Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
		elseif Flags.w_ambient then
			local c = Flags.w_ambient_col or Color3.fromRGB(120, 120, 160)
			Lighting.Ambient = c
			Lighting.OutdoorAmbient = c
			Lighting.Brightness = Flags.w_bright or 2
		elseif (_prevFB or _prevAmb) then
			Lighting.Brightness = _origBrightness
			Lighting.Ambient = _origAmbient
			Lighting.OutdoorAmbient = _origOutdoor
		end
		_prevFB = (Flags.w_fullbright == true)
		_prevAmb = (Flags.w_ambient == true)

		if Flags.w_nofog then
			Lighting.FogEnd = 9e8
			Lighting.FogStart = 9e8
		elseif _prevFog then
			Lighting.FogEnd = _origFogEnd
			Lighting.FogStart = _origFogStart
		end
		_prevFog = (Flags.w_nofog == true)

		if Flags.w_noshadows then
			Lighting.GlobalShadows = false
		elseif _prevShad then
			Lighting.GlobalShadows = _origGlobalShadows
		end
		_prevShad = (Flags.w_noshadows == true)

		if Flags.w_forcetime then
			Lighting.ClockTime = Flags.w_time or 14
		elseif _prevTime then
			Lighting.ClockTime = _origClockTime
		end
		_prevTime = (Flags.w_forcetime == true)

		local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
		if bloom then
			bloom.Enabled = (Flags.w_bloom == true)
			if bloom.Enabled then bloom.Intensity = (Flags.w_bloom_int or 40) / 100 * 2 end
		end

		local tr = workspace:FindFirstChildOfClass("Terrain")
		if tr then
			local want = (Flags.w_nograss ~= true)
			if tr.Decoration ~= want then tr.Decoration = want end
		end

		local curNT = (Flags.w_notrees == true)
		if curNT ~= _prevNoTrees then
			_prevNoTrees = curNT
			applyNoTrees(curNT)
		end
	end))
end

-- ── Camera: FOV Changer & Zoom ────────────────────────────
do
	local _origFOV = nil
	trackConnection(RunService.RenderStepped:Connect(function()
		if _unloaded then return end
		local cam = workspace.CurrentCamera
		if not cam then return end
		if Flags.m_zoom then
			if not _origFOV then _origFOV = cam.FieldOfView end
			cam.FieldOfView = Flags.m_zoom_fov or 20
		elseif Flags.w_fovchanger then
			if not _origFOV then _origFOV = cam.FieldOfView end
			cam.FieldOfView = Flags.w_customfov or 70
		elseif _origFOV then
			cam.FieldOfView = _origFOV
			_origFOV = nil
		end
	end))
end

-- ── Player: Omni Sprint, NoClip, Fly, FreeCam, Incremental X-Ray, Spectate, ViewModel ──
do
	-- Omni Sprint
	trackConnection(RunService.Heartbeat:Connect(function()
		if _unloaded or not Flags.m_omnisprint then return end
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.Health > 0 then
			hum.WalkSpeed = 20 + (Flags.m_omnisprint_bonus or 0)
		end
	end))

	-- No Clip
	local _ncConn = nil
	local _prevNC = false
	trackConnection(RunService.Heartbeat:Connect(function()
		if _unloaded then return end
		local cur = (Flags.m_noclip == true)
		if cur == _prevNC then return end
		_prevNC = cur
		if cur then
			_ncConn = RunService.Stepped:Connect(function()
				if _unloaded then return end
				local char = LocalPlayer.Character
				if not char then return end
				for _, p in ipairs(char:GetDescendants()) do
					if p:IsA("BasePart") and p.CanCollide then p.CanCollide = false end
				end
			end)
		else
			if _ncConn then _ncConn:Disconnect(); _ncConn = nil end
			local char = LocalPlayer.Character
			if char then
				for _, p in ipairs(char:GetDescendants()) do
					if p:IsA("BasePart") then p.CanCollide = true end
				end
			end
		end
	end))

	-- Fly (PC WASD + E/Q + Mouse)
	local _flyConn, _flyInput, _flyBV, _flyBG = nil, nil, nil, nil
	local _flyActive = false
	local _flyYaw, _flyPitch = 0, 0

	local _flyOrigCamType, _flyOrigCamSubj = nil, nil

	local function disableFly()
		if not _flyActive then return end
		_flyActive = false
		if _flyConn then _flyConn:Disconnect(); _flyConn = nil end
		if _flyInput then _flyInput:Disconnect(); _flyInput = nil end
		if _flyBV then _flyBV:Destroy(); _flyBV = nil end
		if _flyBG then _flyBG:Destroy(); _flyBG = nil end
		local cam = workspace.CurrentCamera
		if cam then
			cam.CameraType = _flyOrigCamType or Enum.CameraType.Custom
			cam.CameraSubject = _flyOrigCamSubj
		end
		local char = LocalPlayer.Character
		if char then
			local hum = char:FindFirstChildOfClass("Humanoid")
			if hum then hum.PlatformStand = false end
		end
	end

	local function enableFly()
		if _flyActive then return end
		local char = LocalPlayer.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not root or not hum then return end
		_flyActive = true
		hum.PlatformStand = true

		-- Take over camera so Roblox's default script stops writing cam.CFrame
		local cam = workspace.CurrentCamera
		if cam then
			_flyOrigCamType = cam.CameraType
			_flyOrigCamSubj = cam.CameraSubject
			local rx, ry = cam.CFrame:ToEulerAnglesYXZ()
			_flyYaw = ry
			_flyPitch = math.clamp(rx, -math.pi / 2 + 0.01, math.pi / 2 - 0.01)
			cam.CameraType = Enum.CameraType.Scriptable
		end

		_flyBV = Instance.new("BodyVelocity")
		_flyBV.Velocity = Vector3.zero
		_flyBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
		_flyBV.Parent = root

		_flyBG = Instance.new("BodyGyro")
		_flyBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
		_flyBG.D = 100
		_flyBG.Parent = root

		_flyInput = UserInputService.InputChanged:Connect(function(i)
			if not _flyActive then return end
			if i.UserInputType == Enum.UserInputType.MouseMovement then
				_flyYaw = _flyYaw - i.Delta.X * 0.003
				_flyPitch = math.clamp(_flyPitch - i.Delta.Y * 0.003, -math.pi / 2 + 0.01, math.pi / 2 - 0.01)
			end
		end)

		_flyConn = RunService.RenderStepped:Connect(function()
			if not _flyActive then return end
			local speed = Flags.m_flyspeed or 20
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then speed = speed * 2 end
			local cf = CFrame.Angles(0, _flyYaw, 0) * CFrame.Angles(_flyPitch, 0, 0)
			local move = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cf.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cf.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cf.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cf.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.E) then move += Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.Q) then move -= Vector3.new(0, 1, 0) end
			if _flyBV then _flyBV.Velocity = move.Magnitude > 0.001 and move.Unit * speed or Vector3.zero end
			if _flyBG and _flyBG.Parent and root then _flyBG.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, _flyYaw, 0) end
			-- Drive camera (we own it via Scriptable; skip only when aimbot is actively steering)
			if not (Flags.ab_enabled and isBindHeld(Flags.ab_key)) then
				local c = workspace.CurrentCamera
				if c then c.CFrame = CFrame.new(c.CFrame.Position) * CFrame.Angles(0, _flyYaw, 0) * CFrame.Angles(_flyPitch, 0, 0) end
			end
		end)
	end

	local _prevFly = false
	trackConnection(RunService.Heartbeat:Connect(function()
		if _unloaded then return end
		local cur = (Flags.m_fly == true)
		if cur == _prevFly then return end
		_prevFly = cur
		if cur then enableFly() else disableFly() end
	end))

	-- Free Cam (PC WASD + E/Q + Mouse LockCenter)
	local _fcActive = false
	local _fcCF = CFrame.new(0, 20, 0)
	local _fcYaw, _fcPitch = 0, 0
	local _fcConn, _fcInputConn, _fcBV, _fcBG = nil, nil, nil, nil
	local _origCamType, _origCamSubj = nil, nil

	local function freezeChar(on)
		local char = LocalPlayer.Character
		if not char then return end
		local root = char:FindFirstChild("HumanoidRootPart")
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not root then return end
		if on then
			if hum then hum.PlatformStand = true end
			if not _fcBV then
				_fcBV = Instance.new("BodyVelocity")
				_fcBV.Velocity = Vector3.zero
				_fcBV.MaxForce = Vector3.new(1e5, 1e5, 1e5)
				_fcBV.P = 1e4
				_fcBV.Parent = root
			end
			if not _fcBG then
				_fcBG = Instance.new("BodyGyro")
				_fcBG.CFrame = root.CFrame
				_fcBG.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
				_fcBG.P = 1e4
				_fcBG.Parent = root
			end
		else
			if hum then hum.PlatformStand = false end
			if _fcBV then _fcBV:Destroy(); _fcBV = nil end
			if _fcBG then _fcBG:Destroy(); _fcBG = nil end
		end
	end

	local function disableFreeCam()
		if not _fcActive then return end
		_fcActive = false
		if _fcConn then _fcConn:Disconnect(); _fcConn = nil end
		if _fcInputConn then _fcInputConn:Disconnect(); _fcInputConn = nil end
		UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		freezeChar(false)
		local cam = workspace.CurrentCamera
		if cam then
			cam.CameraType = _origCamType or Enum.CameraType.Custom
			cam.CameraSubject = _origCamSubj
		end
	end

	local function enableFreeCam()
		if _fcActive then return end
		local cam = workspace.CurrentCamera
		if not cam then return end
		_fcActive = true
		_origCamType = cam.CameraType
		_origCamSubj = cam.CameraSubject
		_fcCF = cam.CFrame
		local rx, ry = _fcCF:ToEulerAnglesYXZ()
		_fcYaw, _fcPitch = ry, rx
		cam.CameraType = Enum.CameraType.Scriptable
		freezeChar(true)
		UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter

		_fcInputConn = UserInputService.InputChanged:Connect(function(i)
			if not _fcActive then return end
			if i.UserInputType == Enum.UserInputType.MouseMovement then
				_fcYaw = _fcYaw - i.Delta.X * 0.003
				_fcPitch = math.clamp(_fcPitch - i.Delta.Y * 0.003, -math.pi / 2 + 0.01, math.pi / 2 - 0.01)
			end
		end)

		_fcConn = RunService.RenderStepped:Connect(function(dt)
			if not _fcActive then return end
			local c = workspace.CurrentCamera
			if not c then return end
			local speed = (Flags.m_freecam_speed or 50) * dt
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then speed = speed * 3 end
			local cf = CFrame.new(_fcCF.Position) * CFrame.Angles(0, _fcYaw, 0) * CFrame.Angles(_fcPitch, 0, 0)
			local move = Vector3.zero
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += cf.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= cf.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += cf.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= cf.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.E) then move += Vector3.new(0, 1, 0) end
			if UserInputService:IsKeyDown(Enum.KeyCode.Q) then move -= Vector3.new(0, 1, 0) end
			if move.Magnitude > 0.001 then
				_fcCF = CFrame.new(_fcCF.Position + move.Unit * speed)
			end
			c.CFrame = CFrame.new(_fcCF.Position) * CFrame.Angles(0, _fcYaw, 0) * CFrame.Angles(_fcPitch, 0, 0)
		end)
	end

	local _prevFC = false
	trackConnection(RunService.Heartbeat:Connect(function()
		if _unloaded then return end
		local cur = (Flags.m_freecam == true)
		if cur == _prevFC then return end
		_prevFC = cur
		if cur then enableFreeCam() else disableFreeCam() end
	end))

	LocalPlayer.CharacterAdded:Connect(function()
		if _fcActive then disableFreeCam(); setFlag("m_freecam", false) end
		if _flyActive then disableFly(); setFlag("m_fly", false) end
	end)

	-- Incremental X-Ray (Zero full-workspace scans every 0.5s; uses DescendantAdded)
	local _xrayParts = {}
	local _xrayConn = nil
	local _prevXray = false
	local _prevXrayTrans = -1

	local function isPlayerPart(part)
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Character and part:IsDescendantOf(p.Character) then
				return true
			end
		end
		return false
	end

	local function removeXray()
		if _xrayConn then _xrayConn:Disconnect(); _xrayConn = nil end
		for part, orig in pairs(_xrayParts) do
			if part and part.Parent then
				part.LocalTransparencyModifier = orig
			end
		end
		table.clear(_xrayParts)
	end

	local function applyXrayInitial()
		local trans = (Flags.m_xray_trans or 85) / 100
		_prevXrayTrans = trans
		local desc = workspace:GetDescendants()
		for i = 1, #desc do
			local v = desc[i]
			if v:IsA("BasePart") and not isPlayerPart(v) then
				if _xrayParts[v] == nil then
					_xrayParts[v] = v.LocalTransparencyModifier
				end
				v.LocalTransparencyModifier = trans
			end
			if i % 2500 == 0 then task.wait() end
		end
		if not _xrayConn then
			_xrayConn = workspace.DescendantAdded:Connect(function(v)
				if not Flags.m_xray or _unloaded then return end
				if v:IsA("BasePart") and not isPlayerPart(v) then
					if _xrayParts[v] == nil then
						_xrayParts[v] = v.LocalTransparencyModifier
					end
					v.LocalTransparencyModifier = (Flags.m_xray_trans or 85) / 100
				end
			end)
		end
	end

	local function updateXrayTrans()
		local trans = (Flags.m_xray_trans or 85) / 100
		if trans == _prevXrayTrans then return end
		_prevXrayTrans = trans
		for part in pairs(_xrayParts) do
			if part and part.Parent then
				part.LocalTransparencyModifier = trans
			else
				_xrayParts[part] = nil
			end
		end
	end

	trackConnection(RunService.Heartbeat:Connect(function()
		if _unloaded then return end
		local enabled = (Flags.m_xray == true)
		if enabled ~= _prevXray then
			_prevXray = enabled
			if not enabled then
				removeXray()
			else
				task.spawn(applyXrayInitial)
			end
		elseif enabled then
			updateXrayTrans()
		end
	end))

	-- Spectate
	local _prevSpec = false
	trackConnection(RunService.Heartbeat:Connect(function()
		if _unloaded then return end
		local cam = workspace.CurrentCamera
		if not cam then return end
		if not Flags.m_spectate then
			if _prevSpec then
				local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
				if hum then cam.CameraSubject = hum end
				cam.CameraType = Enum.CameraType.Custom
				_prevSpec = false
			end
			return
		end
		_prevSpec = true
		local target = Flags.m_spectate_target
		if not target or target == "" then return end
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer and (p.Name:lower() == target:lower() or p.DisplayName:lower() == target:lower()) then
				local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
				if hum and cam.CameraSubject ~= hum then
					cam.CameraSubject = hum
					cam.CameraType = Enum.CameraType.Follow
				end
				return
			end
		end
	end))

	-- ViewModel Changer
	local VM_NAMES = {
		"AHammer_VM", "APC9_VM", "Bandage_VM", "BreachHook_VM", "C4_VM",
		"Hammer_VM", "HealSpray_VM", "IHammer_VM", "ImpPistol_VM", "ImprovisedExplosive_VM",
		"JackHammer_VM", "MTAC_VM", "MtacS_VM", "PrimitivePistol_VM", "PrimitiveRifle_VM",
		"Prototype-57_VM", "R80_VM", "RocketLauncher_VM", "SHammer_VM", "SR-96_VM",
		"SyntheticBandage_VM", "Syringe_VM", "TrackerGrenade_VM", "VintageSmg_VM", "Viper_VM",
	}
	local VM_COLORS = {
		Cyan = Color3.fromRGB(0, 255, 255), White = Color3.fromRGB(255, 255, 255),
		Black = Color3.fromRGB(0, 0, 0), Red = Color3.fromRGB(255, 0, 0),
		Lime = Color3.fromRGB(0, 255, 0), Blue = Color3.fromRGB(0, 0, 255),
		Yellow = Color3.fromRGB(255, 255, 0), Magenta = Color3.fromRGB(255, 0, 255),
		Orange = Color3.fromRGB(255, 128, 0), Pink = Color3.fromRGB(255, 105, 180),
		Purple = Color3.fromRGB(128, 0, 128), Teal = Color3.fromRGB(0, 128, 128),
		Gold = Color3.fromRGB(255, 215, 0), Silver = Color3.fromRGB(192, 192, 192),
		["Hot Pink"] = Color3.fromRGB(255, 20, 147), ["Electric Blue"] = Color3.fromRGB(0, 120, 255),
		["Bright Red"] = Color3.fromRGB(255, 30, 30), ["Bright Green"] = Color3.fromRGB(30, 255, 30),
		["Bright Blue"] = Color3.fromRGB(30, 30, 255), ["Dark Red"] = Color3.fromRGB(139, 0, 0),
		["Dark Green"] = Color3.fromRGB(0, 100, 0), ["Dark Blue"] = Color3.fromRGB(0, 0, 139),
		Coral = Color3.fromRGB(255, 127, 80), Lavender = Color3.fromRGB(230, 190, 255),
	}
	local VM_MAT_MAP = {
		Forcefield = Enum.Material.ForceField, Neon = Enum.Material.Neon, Glass = Enum.Material.Glass,
		SmoothPlastic = Enum.Material.SmoothPlastic, Metal = Enum.Material.Metal, DiamondPlate = Enum.Material.DiamondPlate,
		Granite = Enum.Material.Granite, Marble = Enum.Material.Marble, Brick = Enum.Material.Brick,
		Wood = Enum.Material.Wood, WoodPlanks = Enum.Material.WoodPlanks, Cobblestone = Enum.Material.Cobblestone,
		CorrodedMetal = Enum.Material.CorrodedMetal, Ice = Enum.Material.Ice, Fabric = Enum.Material.Fabric,
		Sand = Enum.Material.Sand, Sandstone = Enum.Material.Sandstone, Slate = Enum.Material.Slate,
		Concrete = Enum.Material.Concrete, Foil = Enum.Material.Foil, Pebble = Enum.Material.Pebble,
		Rock = Enum.Material.Rock, Grass = Enum.Material.Grass, LeafyGrass = Enum.Material.LeafyGrass,
	}
	local _vmOrig = {}

	local function applyVM()
		local mat = VM_MAT_MAP[Flags.vm_material or "Forcefield"] or Enum.Material.ForceField
		local col = VM_COLORS[Flags.vm_color or "Cyan"] or Color3.fromRGB(0, 255, 255)
		local trans = (Flags.vm_transparency or 0) / 100
		if ReplicatedStorage then
			for _, name in ipairs(VM_NAMES) do
				local model = ReplicatedStorage:FindFirstChild(name)
				if model then
					for _, p in ipairs(model:GetDescendants()) do
						if p:IsA("BasePart") then
							if not _vmOrig[p] then _vmOrig[p] = { Color3 = p.Color, Material = p.Material, Transparency = p.Transparency } end
							pcall(function() p.Color = col; p.Material = mat; p.Transparency = trans end)
						end
					end
				end
			end
		end
		local char = LocalPlayer.Character
		if char then
			for _, child in ipairs(char:GetChildren()) do
				if child:IsA("Tool") then
					for _, p in ipairs(child:GetDescendants()) do
						if p:IsA("BasePart") then
							if not _vmOrig[p] then _vmOrig[p] = { Color3 = p.Color, Material = p.Material, Transparency = p.Transparency } end
							pcall(function() p.Color = col; p.Material = mat; p.Transparency = trans end)
						end
					end
				end
			end
		end
	end

	local function restoreVM()
		for part, orig in pairs(_vmOrig) do
			pcall(function() part.Color = orig.Color3; part.Material = orig.Material; part.Transparency = orig.Transparency end)
		end
		table.clear(_vmOrig)
	end

	local _prevVM = false
	local _prevMat, _prevCol, _prevTrans
	trackConnection(RunService.Heartbeat:Connect(function()
		if _unloaded then return end
		local enabled = (Flags.vm_enabled == true)
		if not enabled then
			if _prevVM then restoreVM() end
			_prevVM = false
			_prevMat, _prevCol, _prevTrans = nil, nil, nil
			return
		end
		local mat, col, trans = Flags.vm_material, Flags.vm_color, Flags.vm_transparency
		if not _prevVM or mat ~= _prevMat or col ~= _prevCol or trans ~= _prevTrans then
			_prevVM, _prevMat, _prevCol, _prevTrans = true, mat, col, trans
			table.clear(_vmOrig)
			applyVM()
		end
	end))

	local function hookCharVM(char)
		table.clear(_vmOrig)
		char.ChildAdded:Connect(function(child)
			if child:IsA("Tool") and Flags.vm_enabled then task.defer(applyVM) end
		end)
		if Flags.vm_enabled then task.defer(applyVM) end
	end
	LocalPlayer.CharacterAdded:Connect(hookCharVM)
	if LocalPlayer.Character then hookCharVM(LocalPlayer.Character) end

	-- ══════════════════════════════════════════════════════════
	-- 7. CLEAN UNLOAD HANDLER
	-- ══════════════════════════════════════════════════════════
	_env.ProjectApexUnload = function()
		if _unloaded then return end
		_unloaded = true
		_env.project_apex_loaded = nil
		_env.apexengine_loaded = nil
		_env.apexengine_mobile_loaded = nil

		for k, v in pairs(Flags) do
			if type(v) == "boolean" then Flags[k] = false end
		end

		disableFreeCam()
		disableFly()
		removeXray()
		restoreVM()

		for _, c in ipairs(_runtimeConnections) do
			pcall(function() c:Disconnect() end)
		end
		table.clear(_runtimeConnections)

		pcall(function()
			Lighting.Brightness = _origBrightness
			Lighting.Ambient = _origAmbient
			Lighting.OutdoorAmbient = _origOutdoor
			Lighting.FogEnd = _origFogEnd
			Lighting.FogStart = _origFogStart
			Lighting.GlobalShadows = _origGlobalShadows
			Lighting.ClockTime = _origClockTime
		end)

		pcall(function()
			local tr = workspace:FindFirstChildOfClass("Terrain")
			if tr then tr.Decoration = true end
		end)

		for _, entry in ipairs(_hiddenTrees) do
			pcall(function() entry[1].Parent = entry[2] end)
		end
		table.clear(_hiddenTrees)

		pcall(function()
			local cam = workspace.CurrentCamera
			if cam then
				cam.CameraType = Enum.CameraType.Custom
				cam.FieldOfView = 70
				local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
				if hum then cam.CameraSubject = hum end
			end
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end)

		for _, g in ipairs(_guis) do
			pcall(function() g:Destroy() end)
		end
		table.clear(_guis)

		print("[Project Apex] Unloaded.")
	end
end

print("[Project Apex] Full Build Loaded (" .. CurrentMaterialTheme .. " Theme).")

-- ══════════════════════════════════════════════════════════
-- ANTI-CHEAT BYPASS
-- ══════════════════════════════════════════════════════════
do
	local AC_PATTERNS = {
		"report", "anticheat", "anti_cheat", "cheatdetect",
		"flagplayer", "detectcheat", "banrequest",
		"speedcheck", "flycheck", "noclipcheck", "teleportcheck",
		"positioncheck", "velocitycheck",
	}
	local function isACRemote(name)
		local lower = tostring(name):lower()
		for _, pat in ipairs(AC_PATTERNS) do
			if lower:find(pat, 1, true) then return true end
		end
		return false
	end
	if type(hookfunction) == "function" and type(newcclosure) == "function" and ReplicatedStorage then
		local _hooked = {}
		local function hookRemote(remote)
			if not remote or _hooked[remote] then return end
			local okRE, isRE = pcall(function() return remote:IsA("RemoteEvent") end)
			local okRF, isRF = pcall(function() return remote:IsA("RemoteFunction") end)
			if not isACRemote(remote.Name) then return end
			_hooked[remote] = true
			if okRE and isRE then
				pcall(function()
					local orig = remote.FireServer
					hookfunction(orig, newcclosure(function(self, ...) if self == remote then return end; return orig(self, ...) end))
				end)
			elseif okRF and isRF then
				pcall(function()
					local orig = remote.InvokeServer
					hookfunction(orig, newcclosure(function(self, ...) if self == remote then return nil end; return orig(self, ...) end))
				end)
			end
		end
		for _, v in ipairs(ReplicatedStorage:GetDescendants()) do hookRemote(v) end
		trackConnection(ReplicatedStorage.DescendantAdded:Connect(function(v)
			if _unloaded then return end
			task.defer(function() hookRemote(v) end)
		end))
	end
end

return ProjectApex
