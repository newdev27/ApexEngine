-- Project Apex | Mobile (V17.0)
-- Re-execution safe: destroys any prior instance before starting.
local function safeService(name)
	local ok, svc = pcall(function() return game:GetService(name) end)
	return ok and svc or nil
end

local Players          = safeService("Players")
local RunService       = safeService("RunService")
local TweenService     = safeService("TweenService")
local UserInputService = safeService("UserInputService")
local Lighting         = safeService("Lighting")
local HttpService      = safeService("HttpService")
local LocalPlayer      = Players and (Players.LocalPlayer or (function()
	local ok, sig = pcall(function() return Players:GetPropertyChangedSignal("LocalPlayer") end)
	if ok and sig and sig.Wait then pcall(function() sig:Wait() end) end
	return Players.LocalPlayer
end)())

do
	local _toClean = {"ApexMobileUI", "ApexMobileKey", "ApexMobileLoader", "ApexMobileWM", "ApexMobileESP", "ApexMobileWorldESP", "ApexMobileCH"}
	local _cg = safeService("CoreGui")
	if _cg then
		for _, n in ipairs(_toClean) do
			pcall(function()
				local old = _cg:FindFirstChild(n)
				if old then old:Destroy() end
			end)
		end
	end
	if LocalPlayer then
		pcall(function()
			local _pgui = LocalPlayer:FindFirstChildOfClass("PlayerGui")
			if _pgui then
				for _, n in ipairs(_toClean) do
					local old = _pgui:FindFirstChild(n)
					if old then old:Destroy() end
				end
			end
		end)
	end
end

local _env = nil
pcall(function()
	if type(getgenv) == "function" then
		_env = getgenv()
	end
end)
if type(_env) ~= "table" then _env = _G end

if _env.ApexMobileUnload then
	pcall(_env.ApexMobileUnload)
end

pcall(function() _env.apexengine_mobile_loaded = true end)

local _conn = {}
local _guis = {}
local _unloaded = false

local function track(c)
	_conn[#_conn + 1] = c
	return c
end

local function sc(px)
	return math.max(1, math.floor(px))
end

local function GetGui()
	local ok, h = pcall(function()
		if type(gethui) == "function" then
			return gethui()
		end
	end)
	if ok and h then return h end

	local cg = safeService("CoreGui")
	if cg then
		local canUseCoreGui = pcall(function()
			local f = Instance.new("Folder")
			f.Name = "_ApexProbe"
			f.Parent = cg
			f:Destroy()
		end)
		if canUseCoreGui then
			return cg
		end
	end

	if LocalPlayer then
		local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
		if pg then return pg end
		local okPg, waitedPg = pcall(function()
			return LocalPlayer:WaitForChild("PlayerGui", 10)
		end)
		if okPg and waitedPg then return waitedPg end
		local createdPg = Instance.new("PlayerGui")
		createdPg.Name = "PlayerGui"
		createdPg.Parent = LocalPlayer
		return createdPg
	end

	return cg or _G
end

-- ── Brand Palette ─────────────────────────────────────────
local T = {
	Bg       = Color3.fromRGB(11, 11, 14),
	Panel    = Color3.fromRGB(20, 20, 26),
	Card     = Color3.fromRGB(20, 20, 26),
	Border   = Color3.fromRGB(40, 40, 52),
	Accent   = Color3.fromRGB(230, 57, 70),
	NeonRed  = Color3.fromRGB(255, 24, 52),
	Glow     = Color3.fromRGB(255, 77, 90),
	Text     = Color3.fromRGB(241, 241, 245),
	Dim      = Color3.fromRGB(130, 132, 143),
	On       = Color3.fromRGB(230, 57, 70),
	Off      = Color3.fromRGB(40, 40, 52),
	Red      = Color3.fromRGB(230, 57, 70),
	Green    = Color3.fromRGB(60, 220, 110),
}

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
	if c and p then
		pcall(function() c.Parent = p end)
	end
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

-- ── GunFire Reference ─────────────────────────────────────
local GunFire = nil
task.spawn(function()
	GunFire = game:GetService("ReplicatedStorage"):WaitForChild("GunFire", 15)
end)

-- ── Flags & Widget Registry ───────────────────────────────
local Flags = {
	no_recoil = false,
	no_spread = false,
	sa_bulletspeed = 2000,
	always_headshot = false,
	ab_enabled = false,
	ab_part = "Head",
	ab_fov = 120,
	ab_fov_circle = true,
	ab_smooth = 2,
	ab_predict = true,
	ab_maxdist = 2000,
	esp_enabled = false,
	esp_box = false,
	esp_box_col = Color3.new(1, 1, 1),
	esp_name = false,
	esp_name_col = Color3.new(1, 1, 1),
	esp_health = false,
	esp_health_col = Color3.fromRGB(80, 255, 120),
	esp_dist = false,
	esp_maxdist = 1500,
	esp_textsize = 11,
	esp_chams = false,
	esp_fill_col = Color3.fromRGB(255, 60, 90),
	esp_fill_opacity = 50,
	esp_outline_col = Color3.new(1, 1, 1),
	w_fovchanger = false,
	w_customfov = 70,
	wesp_harv = false,
	wesp_ore = false,
	wesp_sleepers = false,
	wesp_c4 = false,
	wesp_c4_alert = false,
	wesp_rockets = false,
	wesp_maxdist = 1000,
	wesp_turrets = false,
	wesp_storage = false,
	wesp_beds = false,
	wesp_barricades = false,
	wesp_flags = false,
	wesp_other = false,
	w_fullbright = false,
	w_nofog = false,
	w_noshadows = false,
	w_notrees = false,
	w_nograss = false,
	m_omnisprint = false,
	m_omnisprint_bonus = 8,
	m_noclip = false,
	m_xray = false,
	m_xray_trans = 0.85,
	m_freecam = false,
	m_freecam_speed = 40,
	crosshair_enabled = false,
	crosshair_col = Color3.new(1, 1, 1),
	crosshair_gap = 4,
	crosshair_size = 8,
	crosshair_thick = 1,
	_fire_held = false,
	_crouch_held = false,
	tc_enabled = false,
	tb_enabled = false,
	tb_fov = 60,
	tb_delay = 0,
	fr_enabled = false,
	fr_rpm = 600,
}

local _toggleWidgets = {}
local _sliderWidgets = {}
local function setFlag(flagKey, val)
	if type(val) == "number" then
		local sw = _sliderWidgets[flagKey]
		if sw and sw.Set then
			sw:Set(val)
		else
			Flags[flagKey] = val
		end
		return
	end
	local b = (val == true)
	local w = _toggleWidgets[flagKey]
	if w and w.Set then
		w:Set(b)
	else
		Flags[flagKey] = b
	end
	if flagKey == "tb_enabled" and tbQuick then tbQuick.sync()
	elseif flagKey == "ab_enabled" and abQuick then abQuick.sync()
	elseif flagKey == "esp_enabled" and espQuick then espQuick.sync() end
end

-- ── Key System & Tier Metadata ────────────────────────────
local KEY_FILE  = "ApexEngine/key.dat"
local HWID_FILE = "ApexEngine/hwid.dat"
local KEYS_URL  = "https://raw.githubusercontent.com/newdev27/ApexEngine/main/Apex%20Engine/keys.json"
local SALT      = "AX_br27_$3cr3t_2k25"
local CHARS     = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"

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
	tier = "1 Day",
}

local function getHWID()
	local ok, id = pcall(function() return tostring(game:GetService("RbxAnalyticsService"):GetClientId()) end)
	local uid = (LocalPlayer and LocalPlayer.UserId) or 0
	return (ok and id or "unknown") .. "_" .. tostring(uid)
end

local function readFile(p)
	if type(isfile) == "function" and type(readfile) == "function" then
		local okExists, exists = pcall(isfile, p)
		if okExists and exists then
			local ok, data = pcall(readfile, p)
			if ok then return data end
		end
	end
end

local function writeFile(p, d)
	if type(writefile) == "function" then
		pcall(function()
			if type(makefolder) == "function" then
				local folder = p:match("^(.-)/[^/]+$")
				if folder and folder ~= "" then
					pcall(makefolder, folder)
				end
			end
			writefile(p, d)
		end)
	end
end

local function validFormat(k)
	return k and type(k) == "string"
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

local function resolveTierLabel(k, entry)
	if entry and type(entry.tier) == "string" and entry.tier ~= "" then
		return entry.tier
	end
	if entry and type(entry.duration) == "string" and entry.duration ~= "" then
		return entry.duration
	end
	local code = tostring(k or ""):sub(6, 7):upper()
	return TIER_LABELS[code] or "Standard Key"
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
	local hwid = getHWID()
	if keys then
		local entry = keys[inputKey]
		if not entry then
			return false, "Key not found."
		end
		if entry.blocked then
			return false, "Key revoked."
		end
		if entry.expires_at and entry.expires_at ~= false and os.time() > entry.expires_at then
			return false, "Key expired."
		end
		if entry.hwid and entry.hwid ~= "" and entry.hwid ~= hwid then
			return false, "HWID mismatch."
		end
		writeFile(KEY_FILE, inputKey)
		writeFile(HWID_FILE, hwid)
		return true, "OK", { key = inputKey, tier = resolveTierLabel(inputKey, entry) }
	end

	writeFile(KEY_FILE, inputKey)
	writeFile(HWID_FILE, hwid)
	return true, "OK (Offline Mode)", { key = inputKey, tier = resolveTierLabel(inputKey, nil) }
end

-- ══════════════════════════════════════════════════════════
-- 1. LOADING SCREEN (320x172)
-- ══════════════════════════════════════════════════════════
do
	local loadGui = New("ScreenGui", {
		Name = "ApexMobileLoader",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 1000,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
		Parent = GetGui(),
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

	local lApex = New("TextLabel", {
		Text = "Project Apex",
		BackgroundTransparency = 1,
		Font = Enum.Font.RobotoMono,
		TextSize = sc(13),
		TextColor3 = T.NeonRed,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutomaticSize = Enum.AutomaticSize.X,
		Position = UDim2.fromOffset(sc(12), sc(10)),
		Size = UDim2.new(0, 0, 0, sc(20)),
		ZIndex = 3,
		Parent = loadBox,
	})

	local lMob = New("TextLabel", {
		Text = " | Mobile Loader",
		BackgroundTransparency = 1,
		Font = Enum.Font.RobotoMono,
		TextSize = sc(11),
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutomaticSize = Enum.AutomaticSize.X,
		Position = UDim2.fromOffset(sc(104), sc(10)),
		Size = UDim2.new(0, 0, 0, sc(20)),
		ZIndex = 3,
		Parent = loadBox,
	})

	task.defer(function()
		if lApex and lMob then
			lMob.Position = UDim2.fromOffset(sc(12) + lApex.TextBounds.X, sc(10))
		end
	end)

	New("Frame", {
		Size = UDim2.new(1, -sc(24), 0, 1),
		Position = UDim2.fromOffset(sc(12), sc(33)),
		BackgroundColor3 = T.Border,
		BorderSizePixel = 0,
		ZIndex = 3,
		Parent = loadBox,
	})

	local initLabel = New("TextLabel", {
		Text = "Initializing",
		BackgroundTransparency = 1,
		Font = Enum.Font.RobotoMono,
		TextSize = sc(11),
		TextColor3 = T.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(sc(12), sc(50)),
		Size = UDim2.new(1, -sc(64), 0, sc(18)),
		ZIndex = 3,
		Parent = loadBox,
	})

	local pctLabel = New("TextLabel", {
		Text = "0%",
		BackgroundTransparency = 1,
		Font = Enum.Font.RobotoMono,
		TextSize = sc(11),
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Right,
		Position = UDim2.new(1, -sc(52), 0, sc(50)),
		Size = UDim2.fromOffset(sc(40), sc(18)),
		ZIndex = 3,
		Parent = loadBox,
	})

	local barBg = New("Frame", {
		Position = UDim2.fromOffset(sc(12), sc(76)),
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
		BackgroundColor3 = T.NeonRed,
		BorderSizePixel = 0,
		ZIndex = 4,
		Parent = barBg,
	})
	Corner(sc(3), barFill)

	local detailLabel = New("TextLabel", {
		Text = "Preparing mobile interface & modules...",
		BackgroundTransparency = 1,
		Font = Enum.Font.RobotoMono,
		TextSize = sc(10),
		TextColor3 = T.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(sc(12), sc(116)),
		Size = UDim2.new(1, -sc(24), 0, sc(24)),
		ZIndex = 3,
		Parent = loadBox,
	})

	local steps = {
		{ p = 0.25, txt = "Initializing", sub = "Checking mobile environment..." },
		{ p = 0.55, txt = "Initializing", sub = "Optimizing render & ESP loops..." },
		{ p = 0.85, txt = "Initializing", sub = "Binding quick toggles & combat hooks..." },
		{ p = 1.00, txt = "Complete",     sub = "Ready for key verification." },
	}

	for _, st in ipairs(steps) do
		initLabel.Text = st.txt
		detailLabel.Text = st.sub
		pctLabel.Text = tostring(math.floor(st.p * 100)) .. "%"
		Tween(barFill, 0.20, { Size = UDim2.new(st.p, 0, 1, 0) })
		task.wait(0.22)
	end

	task.wait(0.12)
	Tween(backdrop, 0.18, { BackgroundTransparency = 1 })
	task.wait(0.20)
	loadGui:Destroy()
end

-- ══════════════════════════════════════════════════════════
-- 2. KEY SYSTEM UI (320x172)
-- ══════════════════════════════════════════════════════════
do
	local done = false
	local kg = New("ScreenGui", {
		Name = "ApexMobileKey",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 999,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
		Parent = GetGui(),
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
		Size = UDim2.fromOffset(sc(320), sc(172)),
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

	local kApex = New("TextLabel", {
		Text = "Project Apex",
		BackgroundTransparency = 1,
		Font = Enum.Font.RobotoMono,
		TextSize = sc(13),
		TextColor3 = T.NeonRed,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutomaticSize = Enum.AutomaticSize.X,
		Position = UDim2.fromOffset(sc(12), sc(10)),
		Size = UDim2.new(0, 0, 0, sc(20)),
		ZIndex = 3,
		Parent = win,
	})

	local kMob = New("TextLabel", {
		Text = " | Mobile Key System",
		BackgroundTransparency = 1,
		Font = Enum.Font.RobotoMono,
		TextSize = sc(11),
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		AutomaticSize = Enum.AutomaticSize.X,
		Position = UDim2.fromOffset(sc(104), sc(10)),
		Size = UDim2.new(0, 0, 0, sc(20)),
		ZIndex = 3,
		Parent = win,
	})

	task.defer(function()
		if kApex and kMob then
			kMob.Position = UDim2.fromOffset(sc(12) + kApex.TextBounds.X, sc(10))
		end
	end)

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
		Font = Enum.Font.RobotoMono,
		TextSize = sc(11),
		PlaceholderText = "APEX-XXXXXX-XXXXXX-XX",
		PlaceholderColor3 = T.Dim,
		Text = "",
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -sc(24), 0, sc(34)),
		Position = UDim2.fromOffset(sc(12), sc(44)),
		ZIndex = 3,
		Parent = win,
	})
	Corner(sc(3), box)
	New("UIStroke", {
		Color = T.Border,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = box,
	})
	New("UIPadding", { PaddingLeft = UDim.new(0, sc(8)), PaddingRight = UDim.new(0, sc(8)), Parent = box })

	local statusLbl = New("TextLabel", {
		BackgroundTransparency = 1,
		Font = Enum.Font.RobotoMono,
		TextSize = sc(10),
		TextColor3 = T.Dim,
		Text = "Enter your access key to continue.",
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, -sc(24), 0, sc(16)),
		Position = UDim2.fromOffset(sc(12), sc(84)),
		ZIndex = 3,
		Parent = win,
	})

	local submitBtn = New("TextButton", {
		BackgroundColor3 = T.Accent,
		AutoButtonColor = false,
		Text = "Verify Key",
		Font = Enum.Font.RobotoMono,
		TextSize = sc(11),
		TextColor3 = T.Text,
		Size = UDim2.new(0.58, -sc(14), 0, sc(32)),
		Position = UDim2.fromOffset(sc(12), sc(114)),
		ZIndex = 3,
		Parent = win,
	})
	Corner(sc(3), submitBtn)

	local clearBtn = New("TextButton", {
		BackgroundColor3 = T.Panel,
		AutoButtonColor = false,
		Text = "Clear",
		Font = Enum.Font.RobotoMono,
		TextSize = sc(11),
		TextColor3 = T.Dim,
		Size = UDim2.new(0.42, -sc(14), 0, sc(32)),
		Position = UDim2.new(0.58, sc(2), 0, sc(114)),
		ZIndex = 3,
		Parent = win,
	})
	Corner(sc(3), clearBtn)
	New("UIStroke", {
		Color = T.Border,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = clearBtn,
	})

	clearBtn.Activated:Connect(function()
		box.Text = ""
		statusLbl.Text = "Cleared."
		statusLbl.TextColor3 = T.Dim
	end)

	local submitting = false
	submitBtn.Activated:Connect(function()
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
				statusLbl.TextColor3 = T.Red
				submitting = false
			end
		end)
	end)

	local function completeAuth(info)
		ActiveKeyInfo = info
		statusLbl.Text = "Authenticated (" .. tostring(info.tier) .. ")"
		statusLbl.TextColor3 = T.Green
		task.delay(0.25, function()
			kg:Destroy()
			done = true
		end)
	end

	local savedKey = readFile(KEY_FILE)
	local savedHwid = readFile(HWID_FILE)
	if type(savedKey) == "string" and savedKey ~= "" and savedHwid == getHWID() then
		pcall(function()
			if box then box.Text = savedKey end
			submitting = true
			if statusLbl then
				statusLbl.Text = "Checking saved key..."
				statusLbl.TextColor3 = T.Dim
			end
		end)
		task.spawn(function()
			local ok, _, info = validateKey(savedKey)
			pcall(function()
				if ok and info then
					completeAuth(info)
				else
					if statusLbl then
						statusLbl.Text = "Saved key needs verification."
						statusLbl.TextColor3 = T.Dim
					end
					submitting = false
				end
			end)
		end)
	end

	repeat task.wait(0.05) until done
end

-- ══════════════════════════════════════════════════════════
-- ROOT GUI & CLICKABLE FEATURE TOGGLE BUTTONS (TB, AB, ESP)
-- ══════════════════════════════════════════════════════════
local rootGui = New("ScreenGui", {
	Name = "ApexMobileUI",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	ZIndexBehavior = Enum.ZIndexBehavior.Global,
	Parent = GetGui(),
})

local function makeQuickToggleButton(opts)
	local btn = New("TextButton", {
		Name = "QuickToggle_" .. opts.text,
		Text = opts.text,
		AnchorPoint = Vector2.new(0, 0.5),
		Position = opts.pos,
		Size = UDim2.fromOffset(sc(40), sc(38)),
		BackgroundColor3 = T.Off,
		AutoButtonColor = false,
		Active = true,
		Font = Enum.Font.RobotoMono,
		TextSize = sc(11),
		TextColor3 = T.Text,
		ZIndex = 50,
		Parent = rootGui,
	})
	Corner(sc(3), btn)
	local stroke = New("UIStroke", {
		Color = T.Border,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = btn,
	})

	local function syncVisual()
		if not btn or not btn.Parent then return end
		local on = (Flags[opts.flag] == true)
		btn.BackgroundColor3 = on and T.NeonRed or T.Off
		stroke.Color = on and T.Glow or T.Border
	end

	local dragging = false
	local dragStart = nil
	local btnStart = nil
	local didDrag = false
	local activeInput = nil

	btn.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			if activeInput ~= nil then return end
			activeInput = i
			dragging = true
			didDrag = false
			dragStart = i.Position
			btnStart = btn.Position
			Tween(btn, 0.08, { Size = UDim2.fromOffset(sc(36), sc(34)) })
		end
	end)

	track(UserInputService.InputChanged:Connect(function(i)
		if not dragging or not dragStart or not btnStart or not activeInput then return end
		if i == activeInput or (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement) then
			local d = i.Position - dragStart
			if d.Magnitude > sc(12) then
				didDrag = true
			end
			if didDrag then
				btn.Position = UDim2.new(btnStart.X.Scale, btnStart.X.Offset + d.X, btnStart.Y.Scale, btnStart.Y.Offset + d.Y)
			end
		end
	end))

	track(UserInputService.InputEnded:Connect(function(i)
		if not activeInput then return end
		if i == activeInput or (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseButton1) then
			local wasDrag = didDrag
			activeInput = nil
			dragging = false
			didDrag = false
			Tween(btn, 0.12, { Size = UDim2.fromOffset(sc(40), sc(38)) })
			if not wasDrag then
				local nextState = not (Flags[opts.flag] == true)
				setFlag(opts.flag, nextState)
				syncVisual()
			end
		end
	end))

	syncVisual()
	return { button = btn, sync = syncVisual }
end
local tbQuick  = makeQuickToggleButton({ text = "TB",  flag = "tb_enabled",  pos = UDim2.new(0, sc(10), 0.5, -sc(44)) })
local abQuick  = makeQuickToggleButton({ text = "AB",  flag = "ab_enabled",  pos = UDim2.new(0, sc(10), 0.5, 0) })
local espQuick = makeQuickToggleButton({ text = "ESP", flag = "esp_enabled", pos = UDim2.new(0, sc(10), 0.5, sc(44)) })

do
	local _qTick = 0
	track(RunService.Heartbeat:Connect(function(dt)
		if _unloaded then return end
		_qTick += dt
		if _qTick < 0.25 then return end
		_qTick = 0
		tbQuick.sync()
		abQuick.sync()
		espQuick.sync()
	end))
end

local togglePanel
local openBtn = New("TextButton", {
	Text = "APEX",
	AnchorPoint = Vector2.new(0, 1),
	Position = UDim2.new(0, sc(10), 1, -sc(12)),
	Size = UDim2.fromOffset(sc(58), sc(34)),
	BackgroundColor3 = T.Accent,
	AutoButtonColor = false,
	Font = Enum.Font.RobotoMono,
	TextSize = sc(12),
	TextColor3 = T.Text,
	ZIndex = 20,
	Parent = rootGui,
})
Corner(sc(3), openBtn)
New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = openBtn })

do
	local activeInput, dragStart, btnStart, moved
	openBtn.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			if activeInput ~= nil then return end
			activeInput = i
			moved = false
			dragStart = i.Position
			btnStart = openBtn.Position
			Tween(openBtn, 0.10, { BackgroundColor3 = T.Glow })
		end
	end)
	track(UserInputService.InputChanged:Connect(function(i)
		if not activeInput then return end
		if i == activeInput or (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement) then
			local d = i.Position - dragStart
			if d.Magnitude > sc(10) then moved = true end
			if moved then
				openBtn.Position = UDim2.new(btnStart.X.Scale, btnStart.X.Offset + d.X, btnStart.Y.Scale, btnStart.Y.Offset + d.Y)
			end
		end
	end))
	track(UserInputService.InputEnded:Connect(function(i)
		if not activeInput then return end
		if i == activeInput or (activeInput.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseButton1) then
			activeInput = nil
			Tween(openBtn, 0.15, { BackgroundColor3 = T.Accent })
			if not moved and togglePanel then togglePanel() end
		end
	end))
end

-- ══════════════════════════════════════════════════════════
-- SETTINGS PANEL
-- Tabs: Stats | Combat | Visual | World | Player | Config
-- ══════════════════════════════════════════════════════════
local Mono = Enum.Font.RobotoMono
local MonoBold = Enum.Font.RobotoMono

local PANEL_W, PANEL_H = 480, 325
local panel = New("Frame", {
	Name = "ApexPanel",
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
Corner(sc(4), panel)
New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = panel })

local panelScale = New("UIScale", { Parent = panel })
track(RunService.RenderStepped:Connect(function()
	if _unloaded then return end
	local cam = workspace.CurrentCamera
	if not cam then return end
	local v = cam.ViewportSize
	local s = math.min((v.X - 16) / PANEL_W, (v.Y - 16) / PANEL_H, 1.2)
	panelScale.Scale = math.max(0.5, s)
end))

local panelOpen = true
togglePanel = function()
	panelOpen = not panelOpen
	panel.Visible = panelOpen
	Tween(openBtn, 0.12, { BackgroundColor3 = panelOpen and T.Accent or T.Panel })
end

local TOP = sc(26)
local topBar = New("Frame", {
	Size = UDim2.new(1, 0, 0, TOP),
	BackgroundColor3 = T.Bg,
	BorderSizePixel = 0,
	ZIndex = 11,
	Parent = panel,
})
New("Frame", {
	Size = UDim2.new(1, 0, 0, 1),
	Position = UDim2.new(0, 0, 1, -1),
	BackgroundColor3 = T.Border,
	BorderSizePixel = 0,
	ZIndex = 12,
	Parent = topBar,
})
local titleApex = New("TextLabel", {
	Text = "Project Apex",
	BackgroundTransparency = 1,
	Font = MonoBold,
	TextSize = sc(11),
	TextColor3 = T.NeonRed,
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.new(0, 0, 0, TOP),
	Position = UDim2.fromOffset(sc(8), 0),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	ZIndex = 12,
	Parent = topBar,
})
local titleSub = New("TextLabel", {
	Text = " | Mobile",
	BackgroundTransparency = 1,
	Font = Mono,
	TextSize = sc(10),
	TextColor3 = T.Dim,
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.new(0, 0, 0, TOP),
	Position = UDim2.fromOffset(sc(92), 0),
	TextXAlignment = Enum.TextXAlignment.Left,
	TextYAlignment = Enum.TextYAlignment.Center,
	ZIndex = 12,
	Parent = topBar,
})
task.defer(function()
	if titleApex and titleSub then
		titleSub.Position = UDim2.fromOffset(sc(8) + titleApex.TextBounds.X, 0)
	end
end)

do
	local dragging, dragStart, panStart
	topBar.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = i.Position
			panStart = panel.Position
		end
	end)
	track(UserInputService.InputChanged:Connect(function(i)
		if not dragging then return end
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement then
			local d = i.Position - dragStart
			panel.Position = UDim2.new(panStart.X.Scale, panStart.X.Offset + d.X, panStart.Y.Scale, panStart.Y.Offset + d.Y)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end))
end

local TAB_NAMES = { "Stats", "Combat", "Visual", "World", "Player", "Config" }
local TAB_H = sc(22)
local tabBar = New("Frame", {
	Size = UDim2.new(1, 0, 0, TAB_H),
	Position = UDim2.fromOffset(0, TOP),
	BackgroundColor3 = T.Bg,
	BorderSizePixel = 0,
	ZIndex = 11,
	Parent = panel,
})
New("Frame", {
	Size = UDim2.new(1, 0, 0, 1),
	Position = UDim2.new(0, 0, 1, -1),
	BackgroundColor3 = T.Border,
	BorderSizePixel = 0,
	ZIndex = 12,
	Parent = tabBar,
})
local tabScroll = New("ScrollingFrame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 0,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.X,
	ScrollingDirection = Enum.ScrollingDirection.X,
	CanvasPosition = Vector2.new(0, 0),
	Parent = tabBar,
})
New("UIListLayout", {
	FillDirection = Enum.FillDirection.Horizontal,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 0),
	Parent = tabScroll,
})
New("UIPadding", { PaddingLeft = UDim.new(0, sc(2)), Parent = tabScroll })

local COL_TOP = TOP + TAB_H + sc(4)
local COL_GAP = sc(4)
local contentWrap = New("Frame", {
	Size = UDim2.new(1, -COL_GAP * 2, 1, -COL_TOP - sc(4)),
	Position = UDim2.fromOffset(COL_GAP, COL_TOP),
	BackgroundTransparency = 1,
	ZIndex = 11,
	Parent = panel,
})
local leftCol = New("ScrollingFrame", {
	Size = UDim2.new(0.5, -COL_GAP / 2, 1, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = sc(2),
	ScrollBarImageColor3 = T.Accent,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	Parent = contentWrap,
})
local rightCol = New("ScrollingFrame", {
	Size = UDim2.new(0.5, -COL_GAP / 2, 1, 0),
	Position = UDim2.new(0.5, COL_GAP / 2, 0, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = sc(2),
	ScrollBarImageColor3 = T.Accent,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	ScrollingDirection = Enum.ScrollingDirection.Y,
	Parent = contentWrap,
})
for _, c in ipairs({ leftCol, rightCol }) do
	New("UIListLayout", { Padding = UDim.new(0, sc(4)), SortOrder = Enum.SortOrder.LayoutOrder, Parent = c })
	New("UIPadding", { PaddingBottom = UDim.new(0, sc(6)), PaddingRight = UDim.new(0, sc(3)), Parent = c })
end

local tabCards = {}
local tabBtns = {}
local tabUnderline = {}
local recTab, recCol, recSection
local _order = 0
local function nO() _order += 1; return _order end
local function colFrame(side) return (side == "Right") and rightCol or leftCol end

local function showTab(name)
	leftCol.CanvasPosition = Vector2.new(0, 0)
	rightCol.CanvasPosition = Vector2.new(0, 0)
	for tname, cards in pairs(tabCards) do
		local vis = (tname == name)
		for _, c in ipairs(cards) do
			c.Visible = vis
		end
	end
end

local function makeSection(title, side)
	local col = colFrame(side or recCol or "Left")
	local card = New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = T.Panel,
		BorderSizePixel = 0,
		LayoutOrder = nO(),
		ZIndex = 12,
		Parent = col,
	})
	Corner(sc(3), card)
	New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = card })
	New("UIPadding", {
		PaddingTop = UDim.new(0, sc(6)),
		PaddingBottom = UDim.new(0, sc(6)),
		PaddingLeft = UDim.new(0, sc(7)),
		PaddingRight = UDim.new(0, sc(7)),
		Parent = card,
	})
	New("UIListLayout", { Padding = UDim.new(0, sc(4)), SortOrder = Enum.SortOrder.LayoutOrder, Parent = card })
	local head = New("Frame", {
		Size = UDim2.new(1, 0, 0, sc(14)),
		BackgroundTransparency = 1,
		LayoutOrder = 0,
		ZIndex = 13,
		Parent = card,
	})
	New("TextLabel", {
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
	New("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = T.Border,
		BorderSizePixel = 0,
		Parent = head,
	})
	recSection = card
	if recTab then
		tabCards[recTab][#tabCards[recTab] + 1] = card
	end
	return card
end

local function makeSep(title)
	return makeSection(title)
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

local function makeLabel(prefix, initial)
	local row = makeRow(sc(18))
	New("TextLabel", {
		Text = (prefix or "") .. ":",
		BackgroundTransparency = 1,
		Font = Mono,
		TextSize = sc(10),
		TextColor3 = T.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Size = UDim2.fromOffset(sc(76), sc(18)),
		Position = UDim2.fromOffset(0, 0),
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 14,
		Parent = row,
	})
	local val = New("TextLabel", {
		Text = tostring(initial or ""),
		BackgroundTransparency = 1,
		Font = Mono,
		TextSize = sc(10),
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Size = UDim2.new(1, -sc(78), 0, sc(18)),
		Position = UDim2.fromOffset(sc(78), 0),
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 14,
		Parent = row,
	})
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
		Size = UDim2.new(1, -sc(20), 1, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 14,
		Parent = row,
	})
	local box = New("Frame", {
		Size = UDim2.fromOffset(sc(12), sc(12)),
		Position = UDim2.new(1, -sc(12), 0.5, -sc(6)),
		BackgroundColor3 = state and T.Accent or T.Panel,
		BorderSizePixel = 0,
		ZIndex = 14,
		Parent = row,
	})
	Corner(sc(2), box)
	New("UIStroke", {
		Color = T.Border,
		Transparency = state and 1 or 0,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = box,
	})
	local mark = New("TextLabel", {
		Text = state and "✓" or "",
		BackgroundTransparency = 1,
		Font = MonoBold,
		TextSize = sc(9),
		TextColor3 = T.Text,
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
	local function set(v)
		state = (v == true)
		Flags[flagKey] = state
		Tween(box, 0.10, { BackgroundColor3 = state and T.Accent or T.Panel })
		mark.Text = state and "✓" or ""
		lbl.TextColor3 = state and T.Text or T.Dim
		if onChanged then onChanged(state) end
	end
	hit.Activated:Connect(function() set(not state) end)
	Flags[flagKey] = state
	local api = { Set = set, Get = function() return state end }
	if flagKey then _toggleWidgets[flagKey] = api end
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
		Size = UDim2.new(1, -sc(56), 0, sc(14)),
		Position = UDim2.fromOffset(0, 0),
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 14,
		Parent = row,
	})

	local function fmt(v)
		if decimals > 0 then
			return string.format("%." .. decimals .. "f%s", v, suffix)
		end
		return tostring(math.floor(v + 0.5)) .. suffix
	end

	local valLbl = New("TextLabel", {
		Text = fmt(curVal),
		BackgroundTransparency = 1,
		Font = Mono,
		TextSize = sc(10),
		TextColor3 = T.Accent,
		Size = UDim2.fromOffset(sc(54), sc(14)),
		Position = UDim2.new(1, -sc(54), 0, 0),
		TextXAlignment = Enum.TextXAlignment.Right,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = 14,
		Parent = row,
	})

	local trackBg = New("Frame", {
		Size = UDim2.new(1, 0, 0, sc(6)),
		Position = UDim2.fromOffset(0, sc(19)),
		BackgroundColor3 = T.Bg,
		BorderSizePixel = 0,
		ZIndex = 14,
		Parent = row,
	})
	Corner(sc(3), trackBg)
	New("UIStroke", {
		Color = T.Border,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = trackBg,
	})

	local initPct = (maxVal > minVal) and ((curVal - minVal) / (maxVal - minVal)) or 0
	local fill = New("Frame", {
		Size = UDim2.new(initPct, 0, 1, 0),
		BackgroundColor3 = T.Accent,
		BorderSizePixel = 0,
		ZIndex = 15,
		Parent = trackBg,
	})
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
		if onChanged then onChanged(clamped) end
	end

	local sliding = false
	local function updateFromInput(posX)
		local absX = trackBg.AbsolutePosition.X
		local absW = math.max(trackBg.AbsoluteSize.X, 1)
		local pct = math.clamp((posX - absX) / absW, 0, 1)
		set(minVal + (maxVal - minVal) * pct)
	end

	hit.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			sliding = true
			updateFromInput(i.Position.X)
		end
	end)
	track(UserInputService.InputChanged:Connect(function(i)
		if not sliding then return end
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseMovement then
			updateFromInput(i.Position.X)
		end
	end))
	track(UserInputService.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			sliding = false
		end
	end))

	local api = { Set = set, Get = function() return curVal end }
	if flagKey then _sliderWidgets[flagKey] = api end
	return api
end

local function makeButton(label, cb)
	local row = makeRow(sc(22))
	local btn = New("TextButton", {
		Text = label or "",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = T.Panel,
		AutoButtonColor = false,
		Font = MonoBold,
		TextSize = sc(10),
		TextColor3 = T.Accent,
		ZIndex = 14,
		Parent = row,
	})
	Corner(sc(2), btn)
	New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = btn })
	btn.Activated:Connect(function()
		Tween(btn, 0.08, { BackgroundColor3 = T.Accent, TextColor3 = T.Text })
		task.delay(0.10, function() Tween(btn, 0.16, { BackgroundColor3 = T.Panel, TextColor3 = T.Accent }) end)
		if cb then cb() end
	end)
	return btn
end

for i, name in ipairs(TAB_NAMES) do
	tabCards[name] = {}
	local wrap = New("Frame", {
		Size = UDim2.fromOffset(sc(66), TAB_H),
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
		for n, b in pairs(tabBtns) do
			local on = (n == name)
			b.TextColor3 = on and T.Accent or T.Dim
			tabUnderline[n].Visible = on
		end
	end)
end

-- ══════════════════════════════════════════════════════════
-- TAB CONTENT
-- ══════════════════════════════════════════════════════════

recTab = "Stats"
recCol = "Left"
makeSep("Session")
local stTime = makeLabel("Time", "0:00")
local stFps  = makeLabel("FPS", "0")
local stPl   = makeLabel("Players", "0")
local stPing = makeLabel("Ping", "0ms")

makeSep("Build")
makeLabel("Hub", "Project Apex")
makeLabel("Platform", "Mobile")

recCol = "Right"
makeSep("User")
makeLabel("Username", (LocalPlayer and LocalPlayer.Name) or "Unknown")
makeLabel("Key Tier", ActiveKeyInfo.tier or "1 Day")

do
	local _t0 = os.clock()
	local _fr = 0
	local _samp = _t0
	track(RunService.RenderStepped:Connect(function()
		if _unloaded then return end
		_fr += 1
	end))
	local _st = 0
	track(RunService.Heartbeat:Connect(function(dt)
		if _unloaded then return end
		_st += dt
		if _st < 0.5 then return end
		_st = 0
		local now = os.clock()
		local e = math.floor(now - _t0)
		local fps = math.floor(_fr / math.max(now - _samp, 0.001) + 0.5)
		_fr = 0
		_samp = now
		stTime.Set(string.format("%d:%02d", math.floor(e / 60), e % 60))
		stFps.Set(tostring(fps))
		stPl.Set(tostring(#Players:GetPlayers()))
		local pingOk, pingVal = pcall(function() return LocalPlayer:GetNetworkPing() end)
		stPing.Set((pingOk and math.floor(pingVal * 1000) or 0) .. "ms")
	end))
end

recTab = "Combat"
recCol = "Left"
makeSep("Aim & Targeting")
makeToggle("Aimbot", "ab_enabled")
makeToggle("FOV Circle", "ab_fov_circle")
makeSlider("FOV Size", "ab_fov", 20, 450, 0, "px")
-- 0 = instant lock, 10 = slowest smooth tracking
makeSlider("Smoothness", "ab_smooth", 0, 10, 1)
makeSlider("Aim Distance", "ab_maxdist", 0, 2000, 0, "m")
makeToggle("Triggerbot", "tb_enabled")
makeToggle("Always Headshot", "always_headshot")
makeToggle("Team Check", "tc_enabled")

recCol = "Right"
makeSep("Weapon")
makeToggle("No Recoil", "no_recoil")
makeToggle("No Spread", "no_spread")
makeToggle("Fire Rate", "fr_enabled")
makeSlider("Fire Rate RPM", "fr_rpm", 0, 2000, 0)

recTab = "Visual"
recCol = "Left"
makeSep("Player ESP")
makeToggle("ESP Enabled", "esp_enabled")
makeToggle("Box", "esp_box")
makeToggle("Name", "esp_name")
makeToggle("Health Bar", "esp_health")
makeToggle("Distance", "esp_dist")
makeToggle("Highlight Chams", "esp_chams")
makeSlider("ESP Distance", "esp_maxdist", 50, 3000, 0, "m")
makeSlider("ESP Text Size", "esp_textsize", 8, 28, 0, "px")

recCol = "Right"
makeSep("Camera & Overlay")
makeToggle("Crosshair", "crosshair_enabled")
makeToggle("FOV Changer", "w_fovchanger")
makeSlider("Camera FOV", "w_customfov", 30, 120, 0)
makeToggle("X-Ray", "m_xray")

recTab = "World"
recCol = "Left"
makeSep("World ESP")
makeSlider("World ESP Distance", "wesp_maxdist", 0, 3000, 0, "m")
makeToggle("Harvestables", "wesp_harv")
makeToggle("Ore / Stone", "wesp_ore")
makeToggle("Sleepers", "wesp_sleepers")
makeToggle("Placed C4", "wesp_c4")
makeToggle("C4 Alert", "wesp_c4_alert")
makeToggle("Rockets", "wesp_rockets")
makeToggle("Turrets", "wesp_turrets")
makeToggle("Storage", "wesp_storage")
makeToggle("Sleeping Bags", "wesp_beds")
makeToggle("Barricades", "wesp_barricades")
makeToggle("Flags", "wesp_flags")
makeToggle("Other Deployables", "wesp_other")

recCol = "Right"
makeSep("Lighting & Map")
makeToggle("Full Bright", "w_fullbright")
makeToggle("No Fog", "w_nofog")
makeToggle("No Shadows", "w_noshadows")
makeToggle("No Leaves", "w_notrees")
makeToggle("No Grass", "w_nograss")

recTab = "Player"
recCol = "Left"
makeSep("Movement")
makeToggle("Omni Sprint", "m_omnisprint")
makeToggle("No Clip", "m_noclip")
makeToggle("Free Cam", "m_freecam")
makeSlider("Free Cam Speed", "m_freecam_speed", 5, 200, 0)

recTab = "Config"
recCol = "Left"
makeSep("Mobile Actions")
makeButton("Hide / Show Panel", function()
	if togglePanel then togglePanel() end
end)
makeButton("Unload Script", function()
	if _env.ApexMobileUnload then
		_env.ApexMobileUnload()
	end
end)

recCol = "Right"
makeSep("Config Manager")
do
	local CFG_DIR = "ApexEngine/configs"
	local CFG_INDEX_FILE = "ApexEngine/configs/_index.json"
	local selectedCfg = ""
	local dropdownOpen = false

	_env._ApexSavedConfigs = _env._ApexSavedConfigs or {}
	local memStore = _env._ApexSavedConfigs

	local function sanitizeCfgName(raw)
		local s = tostring(raw or ""):gsub("^%s*(.-)%s*$", "%1")
		s = s:gsub("[^%w_%-]", "_")
		s = s:sub(1, 32)
		return s
	end

	local function cfgFilePath(name)
		return CFG_DIR .. "/" .. name .. ".json"
	end

	local function readIndex()
		local list = {}
		local seen = {}
		local function addName(n)
			n = sanitizeCfgName(n)
			if n ~= "" and n ~= "_index" and not seen[n] then
				seen[n] = true
				list[#list + 1] = n
			end
		end

		local rawIdx = readFile(CFG_INDEX_FILE)
		if type(rawIdx) == "string" and rawIdx ~= "" then
			local ok, decoded = pcall(function() return HttpService:JSONDecode(rawIdx) end)
			if ok and type(decoded) == "table" then
				for _, item in ipairs(decoded) do
					addName(item)
				end
			end
		end

		if type(listfiles) == "function" then
			local okL, files = pcall(listfiles, CFG_DIR)
			if okL and type(files) == "table" then
				for _, fp in ipairs(files) do
					local fname = tostring(fp):match("([^/\\]+)%.json$")
					if fname then
						addName(fname)
					end
				end
			end
		end

		for k in pairs(memStore) do
			addName(k)
		end

		table.sort(list)
		return list
	end

	local function writeIndex(list)
		local clean = {}
		for _, n in ipairs(list) do
			if n ~= "_index" then clean[#clean + 1] = n end
		end
		local ok, encoded = pcall(function() return HttpService:JSONEncode(clean) end)
		if ok and type(encoded) == "string" then
			writeFile(CFG_INDEX_FILE, encoded)
		end
	end

	local function serializeFlags()
		local out = {}
		for k, v in pairs(Flags) do
			if type(k) == "string" and k:sub(1, 1) ~= "_" then
				local tv = type(v)
				if tv == "boolean" or tv == "number" or tv == "string" then
					out[k] = v
				elseif tv == "userdata" and tostring(v):find("Color3") then
					out[k] = { __color3 = { v.R, v.G, v.B } }
				end
			end
		end
		return out
	end

	local function applyConfigData(data)
		if type(data) ~= "table" then return end
		for k, v in pairs(data) do
			if type(k) == "string" and k:sub(1, 1) ~= "_" and Flags[k] ~= nil then
				if type(v) == "table" and type(v.__color3) == "table" then
					local c = v.__color3
					Flags[k] = Color3.new(tonumber(c[1]) or 1, tonumber(c[2]) or 1, tonumber(c[3]) or 1)
				elseif type(v) == "boolean" or type(v) == "number" or type(v) == "string" then
					setFlag(k, v)
				end
			end
		end
	end

	local function loadConfigByName(name)
		name = sanitizeCfgName(name)
		if name == "" then return false, "Select or enter a config name." end

		local raw = readFile(cfgFilePath(name))
		if type(raw) == "string" and raw ~= "" then
			local ok, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
			if ok and type(decoded) == "table" then
				memStore[name] = decoded
				applyConfigData(decoded)
				return true, "Loaded: " .. name
			end
		end

		if type(memStore[name]) == "table" then
			applyConfigData(memStore[name])
			return true, "Loaded: " .. name
		end

		return false, "Config not found: " .. name
	end

	local function saveOrOverwriteConfig(name)
		name = sanitizeCfgName(name)
		if name == "" then return false, "Type a config name first." end
		local existed = (type(memStore[name]) == "table")
		if not existed and type(isfile) == "function" then
			local okEx, ex = pcall(isfile, cfgFilePath(name))
			if okEx and ex then existed = true end
		end

		local payload = serializeFlags()
		memStore[name] = payload
		local okEnc, encoded = pcall(function() return HttpService:JSONEncode(payload) end)
		if okEnc and type(encoded) == "string" then
			writeFile(cfgFilePath(name), encoded)
		end
		local idx = readIndex()
		writeIndex(idx)
		selectedCfg = name
		return true, (existed and "Overwrote: " or "Saved: ") .. name
	end

	local function deleteConfigByName(name)
		name = sanitizeCfgName(name)
		if name == "" then return false, "Select a config to delete." end
		memStore[name] = nil
		if type(delfile) == "function" then
			pcall(function()
				if type(isfile) ~= "function" or isfile(cfgFilePath(name)) then
					delfile(cfgFilePath(name))
				end
			end)
		end
		local remaining = {}
		for _, item in ipairs(readIndex()) do
			if item ~= name then
				remaining[#remaining + 1] = item
			end
		end
		writeIndex(remaining)
		if selectedCfg == name then
			selectedCfg = remaining[1] or ""
		end
		return true, "Deleted: " .. name
	end

	-- 1. Config Name TextBox
	local nameRow = makeRow(sc(22))
	local nameBox = New("TextBox", {
		Text = "",
		PlaceholderText = "Config name...",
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
	Corner(sc(2), nameBox)
	New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = nameBox })
	New("UIPadding", { PaddingLeft = UDim.new(0, sc(6)), PaddingRight = UDim.new(0, sc(6)), Parent = nameBox })

	-- 2. Config Dropdown Button + Expandable List
	local ddRow = makeRow(sc(22))
	local ddBtn = New("TextButton", {
		Text = "Select Config ▾",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = T.Bg,
		AutoButtonColor = false,
		Font = Mono,
		TextSize = sc(10),
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 15,
		Parent = ddRow,
	})
	Corner(sc(2), ddBtn)
	New("UIStroke", { Color = T.Border, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = ddBtn })
	New("UIPadding", { PaddingLeft = UDim.new(0, sc(6)), PaddingRight = UDim.new(0, sc(6)), Parent = ddBtn })

	local ddListFrame = New("Frame", {
		Size = UDim2.new(1, 0, 0, sc(72)),
		BackgroundColor3 = T.Bg,
		BorderSizePixel = 0,
		Visible = false,
		LayoutOrder = nO(),
		ZIndex = 25,
		Parent = recSection,
	})
	Corner(sc(2), ddListFrame)
	New("UIStroke", { Color = T.Accent, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = ddListFrame })

	local ddScroll = New("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = sc(2),
		ScrollBarImageColor3 = T.Accent,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 26,
		Parent = ddListFrame,
	})
	New("UIListLayout", { Padding = UDim.new(0, sc(2)), SortOrder = Enum.SortOrder.LayoutOrder, Parent = ddScroll })
	New("UIPadding", {
		PaddingTop = UDim.new(0, sc(3)),
		PaddingBottom = UDim.new(0, sc(3)),
		PaddingLeft = UDim.new(0, sc(4)),
		PaddingRight = UDim.new(0, sc(4)),
		Parent = ddScroll,
	})

	local statusRow = makeRow(sc(14))
	local cfgStatusLbl = New("TextLabel", {
		Text = "Ready",
		BackgroundTransparency = 1,
		Font = Mono,
		TextSize = sc(9),
		TextColor3 = T.Dim,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 14,
		Parent = statusRow,
	})

	local function setCfgStatus(msg, isErr)
		if cfgStatusLbl and cfgStatusLbl.Parent then
			cfgStatusLbl.Text = tostring(msg or "")
			cfgStatusLbl.TextColor3 = isErr and T.Red or T.Dim
		end
	end

	local function rebuildDropdown()
		for _, child in ipairs(ddScroll:GetChildren()) do
			if child:IsA("TextButton") or child:IsA("TextLabel") then
				child:Destroy()
			end
		end
		local items = readIndex()
		if selectedCfg ~= "" then
			ddBtn.Text = selectedCfg .. (dropdownOpen and " ▴" or " ▾")
		else
			ddBtn.Text = (#items > 0 and "Select Config" or "No Saved Configs") .. (dropdownOpen and " ▴" or " ▾")
		end

		if #items == 0 then
			New("TextLabel", {
				Text = "No configs saved yet",
				BackgroundTransparency = 1,
				Font = Mono,
				TextSize = sc(9),
				TextColor3 = T.Dim,
				Size = UDim2.new(1, 0, 0, sc(18)),
				ZIndex = 27,
				Parent = ddScroll,
			})
			return
		end

		for idx, cfgName in ipairs(items) do
			local isSel = (cfgName == selectedCfg)
			local optBtn = New("TextButton", {
				Text = cfgName,
				Size = UDim2.new(1, 0, 0, sc(20)),
				BackgroundColor3 = isSel and T.Accent or T.Panel,
				AutoButtonColor = false,
				Font = Mono,
				TextSize = sc(10),
				TextColor3 = isSel and T.Text or T.Dim,
				TextXAlignment = Enum.TextXAlignment.Left,
				LayoutOrder = idx,
				ZIndex = 27,
				Parent = ddScroll,
			})
			Corner(sc(2), optBtn)
			New("UIPadding", { PaddingLeft = UDim.new(0, sc(6)), PaddingRight = UDim.new(0, sc(6)), Parent = optBtn })

			optBtn.Activated:Connect(function()
				selectedCfg = cfgName
				nameBox.Text = cfgName
				dropdownOpen = false
				ddListFrame.Visible = false
				rebuildDropdown()
				local okLoad, msg = loadConfigByName(cfgName)
				setCfgStatus(msg, not okLoad)
			end)
		end
	end

	ddBtn.Activated:Connect(function()
		dropdownOpen = not dropdownOpen
		ddListFrame.Visible = dropdownOpen
		rebuildDropdown()
	end)

	nameBox.FocusLost:Connect(function()
		local cleaned = sanitizeCfgName(nameBox.Text)
		if nameBox.Text ~= cleaned then
			nameBox.Text = cleaned
		end
		selectedCfg = cleaned
		rebuildDropdown()
	end)

	-- 3. Save / Overwrite Button
	makeButton("Save / Overwrite", function()
		local targetName = sanitizeCfgName(nameBox.Text ~= "" and nameBox.Text or selectedCfg)
		if targetName == "" then
			setCfgStatus("Type a config name first.", true)
			return
		end
		nameBox.Text = targetName
		local okSave, msg = saveOrOverwriteConfig(targetName)
		rebuildDropdown()
		setCfgStatus(msg, not okSave)
	end)

	-- 4. Delete Button
	makeButton("Delete Config", function()
		local targetName = sanitizeCfgName(selectedCfg ~= "" and selectedCfg or nameBox.Text)
		if targetName == "" then
			setCfgStatus("Select a config to delete.", true)
			return
		end
		local okDel, msg = deleteConfigByName(targetName)
		if nameBox.Text == targetName then
			nameBox.Text = ""
		end
		rebuildDropdown()
		setCfgStatus(msg, not okDel)
	end)

	local initialList = readIndex()
	if #initialList > 0 then
		selectedCfg = initialList[1]
		nameBox.Text = selectedCfg
	end
	rebuildDropdown()
end

recTab = nil
recCol = nil
recSection = nil

showTab("Stats")
tabBtns["Stats"].TextColor3 = T.Accent
tabUnderline["Stats"].Visible = true

-- ══════════════════════════════════════════════════════════
-- MOBILE CONTROLS HOOK
-- ══════════════════════════════════════════════════════════
task.spawn(function()
	local pg = LocalPlayer:WaitForChild("PlayerGui", 30)
	if not pg or _unloaded then return end
	local _hookedGuis = {}
	local function hookControls(gui)
		if _unloaded or _hookedGuis[gui] then return end
		_hookedGuis[gui] = true
		local function findBtn(root, name)
			for _, d in ipairs(root:GetDescendants()) do
				if (d:IsA("TextButton") or d:IsA("ImageButton") or d:IsA("Frame"))
					and d.Name:lower() == name:lower() then
					return d
				end
			end
		end
		local fireBtn = findBtn(gui, "Fire")
		local crouchBtn = findBtn(gui, "Crouch") or findBtn(gui, "Sprint") or findBtn(gui, "Run")
		if fireBtn then
			fireBtn.InputBegan:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.Touch then Flags._fire_held = true end
			end)
			fireBtn.InputEnded:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.Touch then Flags._fire_held = false end
			end)
		end
		if crouchBtn then
			crouchBtn.InputBegan:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.Touch then Flags._crouch_held = true end
			end)
			crouchBtn.InputEnded:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.Touch then Flags._crouch_held = false end
			end)
		end
	end
	local names = { "BriskMobileControls", "MobileControls", "TouchGui", "MobileGui" }
	local function tryFind()
		for _, n in ipairs(names) do
			local g = pg:FindFirstChild(n, true)
			if g then hookControls(g); return true end
		end
	end
	if not tryFind() then
		track(pg.ChildAdded:Connect(function(c)
			if _unloaded then return end
			task.defer(function() hookControls(c) end)
		end))
	end
	track(LocalPlayer.CharacterAdded:Connect(function()
		if _unloaded then return end
		task.wait(2)
		if _unloaded then return end
		for _, n in ipairs(names) do
			local g = pg:FindFirstChild(n, true)
			if g then hookControls(g) end
		end
	end))
end)

-- ══════════════════════════════════════════════════════════
-- COMBAT HELPERS & GUNFIRE HOOK
-- ══════════════════════════════════════════════════════════
local R6 = {
	Head = "Head",
	Torso = "Torso",
	["Left Arm"] = "Left Arm",
	["Right Arm"] = "Right Arm",
	["Left Leg"] = "Left Leg",
	["Right Leg"] = "Right Leg",
}

local function getR6Part(char, name)
	return char:FindFirstChild(R6[name] or name)
		or char:FindFirstChild("Torso")
		or char:FindFirstChild("HumanoidRootPart")
end

local _enemyCache = {}
local _enemyCacheTick = 0
local function getEnemies()
	local now = os.clock()
	if now == _enemyCacheTick then return _enemyCache end
	_enemyCacheTick = now
	local list = {}
	local myClanId = Flags.tc_enabled and LocalPlayer:GetAttribute("ClanId")
	for _, p in ipairs(Players:GetPlayers()) do
		if p == LocalPlayer then continue end
		if myClanId ~= nil and p:GetAttribute("ClanId") == myClanId then continue end
		local char = p.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if char and hum and hum.Health > 0 and root then
			list[#list + 1] = { player = p, char = char, hum = hum, root = root }
		end
	end
	_enemyCache = list
	return list
end

local function predictPos(partPos, vel, camPos)
	local bulletSpeed = Flags.sa_bulletspeed or 2000
	local dist = (partPos - camPos).Magnitude
	local travelTime = dist / bulletSpeed
	local pingOk, pingVal = pcall(function() return LocalPlayer:GetNetworkPing() end)
	local ping = math.min(pingOk and pingVal or 0, 0.15)
	local speed = vel.Magnitude
	local speedScale = math.clamp(1 - (speed / 80), 0, 1)
	local pingOffset = ping * speedScale
	return partPos + vel * (travelTime + pingOffset)
end

local function screenDist(worldPos)
	local cam = workspace.CurrentCamera
	if not cam then return math.huge end
	local sp, on = cam:WorldToViewportPoint(worldPos)
	if not on or sp.Z <= 0 then return math.huge end
	local vps = cam.ViewportSize
	return math.sqrt((sp.X - vps.X * 0.5) ^ 2 + (sp.Y - vps.Y * 0.5) ^ 2)
end

local _visParamsAim = RaycastParams.new()
_visParamsAim.FilterType = Enum.RaycastFilterType.Exclude
local function isEnemyVisible(e)
	local char = e.char
	local torso = char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
	if not torso then return false end
	local cam = workspace.CurrentCamera
	if not cam then return false end
	_visParamsAim.FilterDescendantsInstances = { LocalPlayer.Character, char }
	local hit = workspace:Raycast(cam.CFrame.Position, torso.Position - cam.CFrame.Position, _visParamsAim)
	return hit == nil
end

local function getClosest(partName, fovPx, maxWorldDist)
	local bestVisible, bestVisibleDist = nil, math.huge
	local bestAny, bestAnyDist = nil, math.huge
	local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not myRoot then return nil end
	for _, e in ipairs(getEnemies()) do
		local part = e.char:FindFirstChild(partName or "Head") or e.char:FindFirstChild("HumanoidRootPart")
		if part then
			local worldDist = (part.Position - myRoot.Position).Magnitude
			if maxWorldDist ~= nil and worldDist > maxWorldDist then continue end
			if fovPx and fovPx < math.huge then
				local sd = screenDist(part.Position)
				if sd > fovPx then continue end
			end
			if isEnemyVisible(e) then
				if worldDist < bestVisibleDist then
					bestVisibleDist = worldDist
					bestVisible = e
				end
			else
				if worldDist < bestAnyDist then
					bestAnyDist = worldDist
					bestAny = e
				end
			end
		end
	end
	return bestVisible or bestAny
end

local _hooked = false
track(RunService.Heartbeat:Connect(function()
	if _unloaded or _hooked or not GunFire or type(hookfunction) ~= "function" then return end
	_hooked = true
	local orig = GunFire.FireServer
	local wrapFn = newcclosure or function(f) return f end
	hookfunction(orig, wrapFn(function(self, ...)
		if _unloaded then return orig(self, ...) end
		local args = { ... }
		local cam = workspace.CurrentCamera
		local origin = typeof(args[1]) == "Vector3" and args[1] or (cam and cam.CFrame.Position or Vector3.zero)

		if Flags.always_headshot then
			local maxD = tonumber(Flags.ab_maxdist)
			if maxD == nil then maxD = 2000 end
			local target = getClosest("Head", math.huge, maxD)
			if target then
				local head = target.char:FindFirstChild("Head")
				if head then
					local dir = head.Position - origin
					if dir.Magnitude > 0.01 then
						args[3] = dir.Unit
						return orig(self, (table.unpack or unpack)(args))
					end
				end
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

-- Fire Rate auto-fire loop
do
	local _frLastShot = 0
	track(RunService.Heartbeat:Connect(function()
		if _unloaded or not Flags.fr_enabled or not GunFire then return end
		if not Flags._fire_held then return end
		local rpm = Flags.fr_rpm or 600
		local interval = 60 / rpm
		local now = os.clock()
		if now - _frLastShot < interval then return end
		_frLastShot = now
		local cam = workspace.CurrentCamera
		if not cam then return end
		pcall(function() GunFire:FireServer(cam.CFrame.Position, Vector3.zero, cam.CFrame.LookVector) end)
	end))
end

local _lastTool = ""
track(RunService.Heartbeat:Connect(function()
	if _unloaded or not Flags.no_recoil then return end
	local char = LocalPlayer.Character
	if not char then return end
	for _, tool in ipairs(char:GetChildren()) do
		if tool:IsA("Tool") and tool.Name ~= _lastTool then
			_lastTool = tool.Name
			pcall(function() RunService:UnbindFromRenderStep("Recoil_" .. tool.Name) end)
		end
	end
end))

track(RunService.RenderStepped:Connect(function()
	if _unloaded then return end
	local aimActive = Flags.ab_enabled or Flags._fire_held
	if not aimActive then return end
	local partName = Flags.ab_part or "Head"
	local maxD = tonumber(Flags.ab_maxdist)
	if maxD == nil then maxD = 2000 end
	local target = getClosest(partName, Flags.ab_fov or 120, maxD)
	if not target then return end
	local part = getR6Part(target.char, partName)
	if not part then return end
	local targetPos = part.Position
	local cam = workspace.CurrentCamera
	if not cam then return end
	if Flags.ab_predict then
		targetPos = predictPos(part.Position, target.root.AssemblyLinearVelocity, cam.CFrame.Position)
	end
	local sp, onScreen = cam:WorldToViewportPoint(targetPos)
	if not onScreen or sp.Z <= 0 then return end

	-- Smoothness 0 - 10: 0 = instant lock, 10 = slowest tracking
	local smoothVal = math.clamp(tonumber(Flags.ab_smooth) or 0, 0, 10)
	local w = cam.CFrame
	local goalCF = CFrame.lookAt(w.Position, targetPos)
	if smoothVal <= 0 then
		cam.CFrame = goalCF
	else
		local alpha = math.clamp(1 / (1 + smoothVal * 2.5), 0.03, 0.95)
		cam.CFrame = w:Lerp(goalCF, alpha)
	end
end))

-- ══════════════════════════════════════════════════════════
-- ESP (Full 3D Character Bounding Box Projection for R6/R15/Custom)
-- ══════════════════════════════════════════════════════════
do
	local espGui = New("ScreenGui", {
		Name = "ApexMobileESP",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = GetGui(),
	})
	local _espData = {}

	-- Projects all 8 corners of the character's full 3D bounding box
	-- (or union of character BaseParts) so R6, R15, and custom rigs always get a perfect tight box.
	local function getCharBounds(char)
		local cam = workspace.CurrentCamera
		if not cam then return nil end

		local minX, minY = math.huge, math.huge
		local maxX, maxY = -math.huge, -math.huge
		local anyVisible = false

		local function projectBox(cf, size)
			local hx, hy, hz = size.X * 0.5, size.Y * 0.5, size.Z * 0.5
			for sx = -1, 1, 2 do
				for sy = -1, 1, 2 do
					for sz = -1, 1, 2 do
						local worldCorner = cf:PointToWorldSpace(Vector3.new(hx * sx, hy * sy, hz * sz))
						local sp, on = cam:WorldToViewportPoint(worldCorner)
						if sp.Z > 0 then
							if on then anyVisible = true end
							if sp.X < minX then minX = sp.X end
							if sp.Y < minY then minY = sp.Y end
							if sp.X > maxX then maxX = sp.X end
							if sp.Y > maxY then maxY = sp.Y end
						end
					end
				end
			end
		end

		local partCount = 0
		for _, obj in ipairs(char:GetChildren()) do
			if obj:IsA("BasePart") and obj.Name ~= "HumanoidRootPart" and obj.Transparency < 1 then
				projectBox(obj.CFrame, obj.Size)
				partCount += 1
			end
		end

		-- Fallback to Model:GetBoundingBox() if parts are transparent or non-standard
		if partCount == 0 then
			local ok, bbCF, bbSize = pcall(function() return char:GetBoundingBox() end)
			if ok and bbCF and bbSize then
				projectBox(bbCF, bbSize)
			end
		end

		if not anyVisible or minX >= maxX or minY >= maxY or minX == math.huge then
			return nil
		end

		return minX, minY, maxX, maxY
	end

	local _visCache = {}
	local _visTick = {}
	local _visParams = RaycastParams.new()
	_visParams.FilterType = Enum.RaycastFilterType.Exclude
	local VIS_RATE = 0.02
	local function isVisible(p, char, root)
		local now = os.clock()
		if not _visTick[p] or (now - _visTick[p]) >= VIS_RATE then
			_visTick[p] = now
			local cam = workspace.CurrentCamera
			if not cam then return false end
			_visParams.FilterDescendantsInstances = { LocalPlayer.Character, char }
			local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso") or root
			local hit = workspace:Raycast(cam.CFrame.Position, torso.Position - cam.CFrame.Position, _visParams)
			_visCache[p] = (hit == nil)
		end
		return _visCache[p]
	end

	local function makeESP(p)
		if _espData[p] then return end
		local d = {}
		local bf = New("Frame", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(0, 0),
			Visible = false,
			Parent = espGui,
		})
		local function ml()
			return New("Frame", { BorderSizePixel = 0, BackgroundColor3 = Color3.new(1, 1, 1), Parent = bf })
		end
		d.bT = ml(); d.bB = ml(); d.bL = ml(); d.bR = ml(); d.bf = bf
		d.nl = New("TextLabel", {
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextStrokeTransparency = 0.5,
			TextStrokeColor3 = Color3.new(0, 0, 0),
			Visible = false,
			Parent = espGui,
		})
		d.hBg = New("Frame", {
			BackgroundColor3 = Color3.fromRGB(30, 30, 30),
			BorderSizePixel = 0,
			Visible = false,
			Parent = espGui,
		})
		d.hFill = New("Frame", {
			BackgroundColor3 = Color3.fromRGB(80, 255, 120),
			BorderSizePixel = 0,
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Parent = d.hBg,
		})
		d.hlTxt = New("TextLabel", {
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			TextSize = 11,
			TextColor3 = Color3.fromRGB(80, 255, 120),
			TextStrokeTransparency = 0.5,
			TextStrokeColor3 = Color3.new(0, 0, 0),
			Visible = false,
			Parent = espGui,
		})
		d.dl = New("TextLabel", {
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			TextSize = 10,
			TextStrokeTransparency = 0.5,
			TextStrokeColor3 = Color3.new(0, 0, 0),
			Visible = false,
			Parent = espGui,
		})
		d.hl = New("Highlight", {
			FillTransparency = 0.5,
			OutlineTransparency = 0,
			DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			Enabled = false,
			Parent = espGui,
		})
		_espData[p] = d
	end

	local function hideESP(d)
		if not d then return end
		d.bf.Visible = false; d.nl.Visible = false; d.hBg.Visible = false
		d.hlTxt.Visible = false; d.dl.Visible = false; d.hl.Enabled = false
	end

	local function removeESP(p)
		local d = _espData[p]
		if not d then return end
		for _, k in ipairs({ "bf", "nl", "hBg", "hlTxt", "dl", "hl" }) do
			pcall(function() d[k]:Destroy() end)
		end
		_espData[p] = nil
	end

	local function drawBox(d, x1, y1, x2, y2, col)
		local w, h = math.max(2, x2 - x1), math.max(2, y2 - y1)
		d.bf.Position = UDim2.fromOffset(x1, y1); d.bf.Size = UDim2.fromOffset(w, h); d.bf.Visible = true
		d.bT.Position = UDim2.fromOffset(0, 0); d.bT.Size = UDim2.fromOffset(w, 1); d.bT.BackgroundColor3 = col
		d.bB.Position = UDim2.fromOffset(0, h - 1); d.bB.Size = UDim2.fromOffset(w, 1); d.bB.BackgroundColor3 = col
		d.bL.Position = UDim2.fromOffset(0, 0); d.bL.Size = UDim2.fromOffset(1, h); d.bL.BackgroundColor3 = col
		d.bR.Position = UDim2.fromOffset(w - 1, 0); d.bR.Size = UDim2.fromOffset(1, h); d.bR.BackgroundColor3 = col
	end

	track(RunService.RenderStepped:Connect(function()
		if _unloaded then return end
		local myChar = LocalPlayer.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
		local maxDist = Flags.esp_maxdist or 1500
		local txtSize = Flags.esp_textsize or 11
		local cam = workspace.CurrentCamera
		if not cam then return end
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
			if not Flags.esp_enabled or not char or not hum or hum.Health <= 0 or not root then
				hideESP(d)
				continue
			end
			local dist = myRoot and (root.Position - myRoot.Position).Magnitude or 0
			if dist > maxDist then
				hideESP(d)
				continue
			end
			local x1, y1, x2, y2 = getCharBounds(char)
			if not x1 then
				hideESP(d)
				continue
			end
			x1 -= 2; y1 -= 2; x2 += 2; y2 += 2
			local bw, bh = x2 - x1, y2 - y1
			local lineH = txtSize + 4

			local visible = isVisible(p, char, root)
			if Flags.esp_box then
				local col = visible and (Flags.esp_box_col or Color3.new(1, 1, 1)) or Color3.fromRGB(255, 60, 60)
				drawBox(d, x1, y1, x2, y2, col)
			else
				d.bf.Visible = false
			end

			if Flags.esp_name then
				d.nl.Text = p.DisplayName
				d.nl.TextColor3 = Flags.esp_name_col or Color3.new(1, 1, 1)
				d.nl.TextSize = txtSize
				d.nl.Size = UDim2.fromOffset(math.max(bw + 40, 120), lineH)
				d.nl.Position = UDim2.fromOffset((x1 + x2) * 0.5 - math.max(bw + 40, 120) * 0.5, y1 - lineH - 2)
				d.nl.TextXAlignment = Enum.TextXAlignment.Center
				d.nl.Visible = true
			else
				d.nl.Visible = false
			end

			local bottomY = y2 + 2
			if Flags.esp_health then
				local curHp = math.floor(hum.Health + 0.5)
				local maxHp = math.floor(math.max(hum.MaxHealth, 1) + 0.5)
				local hp = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
				d.hBg.Position = UDim2.fromOffset(x1 - 6, y1)
				d.hBg.Size = UDim2.fromOffset(3, bh)
				d.hBg.Visible = true
				d.hFill.BackgroundColor3 = Flags.esp_health_col or Color3.fromRGB(80, 255, 120)
				d.hFill.Size = UDim2.new(1, 0, hp, 0)

				d.hlTxt.Text = string.format("%d/%d", curHp, maxHp)
				d.hlTxt.TextColor3 = Flags.esp_health_col or Color3.fromRGB(80, 255, 120)
				d.hlTxt.TextSize = txtSize
				d.hlTxt.Size = UDim2.fromOffset(math.max(bw + 40, 120), lineH)
				d.hlTxt.Position = UDim2.fromOffset((x1 + x2) * 0.5 - math.max(bw + 40, 120) * 0.5, bottomY)
				d.hlTxt.TextXAlignment = Enum.TextXAlignment.Center
				d.hlTxt.Visible = true
				bottomY += lineH
			else
				d.hBg.Visible = false
				d.hlTxt.Visible = false
			end

			if Flags.esp_dist then
				d.dl.Text = math.floor(dist) .. "m"
				d.dl.TextColor3 = Flags.esp_name_col or Color3.new(1, 1, 1)
				d.dl.TextSize = txtSize
				d.dl.Size = UDim2.fromOffset(math.max(bw + 40, 120), lineH)
				d.dl.Position = UDim2.fromOffset((x1 + x2) * 0.5 - math.max(bw + 40, 120) * 0.5, bottomY)
				d.dl.TextXAlignment = Enum.TextXAlignment.Center
				d.dl.Visible = true
			else
				d.dl.Visible = false
			end

			if Flags.esp_chams then
				d.hl.Adornee = char
				d.hl.FillColor = Flags.esp_fill_col or Color3.fromRGB(255, 60, 90)
				d.hl.FillTransparency = 1 - (Flags.esp_fill_opacity or 50) / 100
				d.hl.OutlineColor = Flags.esp_outline_col or Color3.new(1, 1, 1)
				d.hl.Enabled = true
			else
				d.hl.Enabled = false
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
	track(Players.PlayerRemoving:Connect(removeESP))
end

-- ══════════════════════════════════════════════════════════
-- FOV CHANGER
-- ══════════════════════════════════════════════════════════
local _origFov = nil
track(RunService.RenderStepped:Connect(function()
	if _unloaded then return end
	local cam = workspace.CurrentCamera
	if not cam then return end
	if Flags.w_fovchanger then
		if not _origFov then _origFov = cam.FieldOfView end
		cam.FieldOfView = Flags.w_customfov or 90
	elseif _origFov then
		cam.FieldOfView = _origFov
		_origFov = nil
	end
end))

-- ══════════════════════════════════════════════════════════
-- WORLD ESP & C4 ALERT
-- ══════════════════════════════════════════════════════════
do
	local wGui = New("ScreenGui", {
		Name = "ApexMobileWorldESP",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = GetGui(),
	})
	local _wl = {}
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
				TextSize = 10,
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
		if e then e.bg.Visible = false end
	end
	local function placeL(id, pos, text, col)
		local cam = workspace.CurrentCamera
		if not cam then return end
		local sp, on = cam:WorldToViewportPoint(pos)
		if not on or sp.Z <= 0 then
			hideL(id)
			return
		end
		local e = getLabel(id)
		e.lbl.Text = text
		e.lbl.TextColor3 = col
		e.bg.Position = UDim2.fromOffset(sp.X, sp.Y)
		e.bg.Visible = true
	end

	local _wTick = 0
	track(RunService.Heartbeat:Connect(function(dt)
		if _unloaded then return end
		_wTick += dt
		if _wTick < 0.1 then return end
		_wTick = 0
		local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
		local maxD = Flags.wesp_maxdist or 1000
		local drawn = {}

		local function resolveObjPos(obj)
			if not obj then return nil end
			if obj:IsA("BasePart") then return obj.Position end
			if obj:IsA("Model") then
				if obj.PrimaryPart then return obj.PrimaryPart.Position end
				local part = obj:FindFirstChildWhichIsA("BasePart", true)
				if part then return part.Position end
				local okP, piv = pcall(function() return obj:GetPivot() end)
				if okP and piv then return piv.Position end
			end
			return nil
		end

		local function scanFolder(fname, cb)
			local f = workspace:FindFirstChild(fname)
			if not f then return end
			for _, obj in ipairs(f:GetChildren()) do
				local pos = resolveObjPos(obj)
				if pos and (not myRoot or (pos - myRoot.Position).Magnitude <= maxD) then
					cb(obj, pos)
				end
			end
		end

		if Flags.wesp_harv or Flags.wesp_ore then
			local oreExact = {
				["ironore"] = "IronOre",
				["iron ore"] = "IronOre",
				["nitrateore"] = "NitrateOre",
				["nitrate ore"] = "NitrateOre",
				["stone"] = "Stone",
			}
			local harvExact = {
				["cactus1"] = "Cactus1",
				["cactus2"] = "Cactus2",
				["cactus3"] = "Cactus3",
				["pine1"] = "Pine1",
				["pine2"] = "Pine2",
				["tree1"] = "Tree1",
				["tree2"] = "Tree2",
			}
			scanFolder("SpawnedHarvestables", function(obj, pos)
				local rawLower = obj.Name:lower()
				local compactLower = rawLower:gsub("%s+", "")
				local cleanName = oreExact[rawLower] or oreExact[compactLower] or harvExact[rawLower] or harvExact[compactLower] or obj.Name
				local isOre = (oreExact[rawLower] ~= nil or oreExact[compactLower] ~= nil)
					or rawLower:find("ironore") or rawLower:find("nitrateore") or rawLower == "stone"
				local isHarv = (harvExact[rawLower] ~= nil or harvExact[compactLower] ~= nil)
					or rawLower:find("cactus") or rawLower:find("tree") or rawLower:find("pine")
				local show = (isOre and Flags.wesp_ore) or (isHarv and Flags.wesp_harv)
				if show then
					local id = "h_" .. obj:GetDebugId()
					drawn[id] = true
					local dist = myRoot and math.floor((pos - myRoot.Position).Magnitude) or 0
					placeL(id, pos, cleanName .. " [" .. dist .. "m]", isOre and Color3.fromRGB(250, 204, 21) or Color3.fromRGB(100, 220, 100))
				end
			end)
		end

		if Flags.wesp_sleepers then
			scanFolder("OfflineSleepers", function(obj, pos)
				local id = "s_" .. obj:GetDebugId()
				drawn[id] = true
				local dist = myRoot and math.floor((pos - myRoot.Position).Magnitude) or 0
				placeL(id, pos, "SLEEPER [" .. dist .. "m]", Color3.fromRGB(170, 170, 220))
			end)
		end

		if Flags.wesp_c4 or Flags.wesp_c4_alert then
			scanFolder("PlacedC4", function(obj, pos)
				local id = "c4_" .. obj:GetDebugId()
				drawn[id] = true
				local dist = myRoot and math.floor((pos - myRoot.Position).Magnitude) or 0
				local tag = Flags.wesp_c4_alert and ("! C4 ALERT [" .. dist .. "m]") or ("C4 [" .. dist .. "m]")
				placeL(id, pos, tag, Color3.fromRGB(255, 50, 65))
			end)
		end

		if Flags.wesp_rockets then
			for _, fn in ipairs({ "FiredRockets", "SpawnedRockets", "Rockets" }) do
				scanFolder(fn, function(obj, pos)
					local id = "r_" .. obj:GetDebugId()
					drawn[id] = true
					local dist = myRoot and math.floor((pos - myRoot.Position).Magnitude) or 0
					placeL(id, pos, "ROCKET [" .. dist .. "m]", Color3.fromRGB(255, 150, 40))
				end)
			end
		end

		local storageNames = {
			LargeBox = true,
			SmallBox = true,
			ModularContainer = true,
			Storage = true,
		}
		local anyDep = Flags.wesp_turrets or Flags.wesp_storage or Flags.wesp_beds or Flags.wesp_barricades or Flags.wesp_flags or Flags.wesp_other
		if anyDep then
			scanFolder("PlacedDeployables", function(obj, pos)
				local kind = obj.Name
				local kindLower = kind:lower()
				local col, show, labelText = nil, false, kind

				if kind == "Turret" and Flags.wesp_turrets then
					col = Color3.fromRGB(244, 63, 94); show = true; labelText = "Turret"
				elseif storageNames[kind] and Flags.wesp_storage then
					col = Color3.fromRGB(245, 158, 11); show = true; labelText = kind
				elseif (kind == "RespawnPad" or kind == "Bed") and Flags.wesp_beds then
					col = Color3.fromRGB(99, 102, 241); show = true; labelText = kind
				elseif (kind == "Flag" or kind:find("Flag") or kindLower:find("flag")) and Flags.wesp_flags then
					col = Color3.fromRGB(56, 189, 248); show = true; labelText = kind
				elseif kindLower:find("barricade") and Flags.wesp_barricades then
					col = Color3.fromRGB(168, 85, 247); show = true; labelText = kind
				elseif Flags.wesp_other then
					col = Color3.fromRGB(180, 180, 180); show = true; labelText = kind
				end

				if show then
					local id = "d_" .. obj:GetDebugId()
					drawn[id] = true
					local dist = myRoot and math.floor((pos - myRoot.Position).Magnitude) or 0
					placeL(id, pos, labelText .. " [" .. dist .. "m]", col)
				end
			end)
		end
		for id in pairs(_wl) do
			if not drawn[id] then hideL(id) end
		end
	end))
end

-- ══════════════════════════════════════════════════════════
-- LIGHTING
-- ══════════════════════════════════════════════════════════
local _origLighting = {}
pcall(function()
	_origLighting = {
		Brightness = Lighting.Brightness,
		Ambient = Lighting.Ambient,
		OutdoorAmbient = Lighting.OutdoorAmbient,
		FogEnd = Lighting.FogEnd,
		FogStart = Lighting.FogStart,
		GlobalShadows = Lighting.GlobalShadows,
	}
end)
do
	local prevFB, prevFog = false, false
	local _lTick = 0
	track(RunService.Heartbeat:Connect(function(dt)
		if _unloaded then return end
		_lTick += dt
		if _lTick < 0.2 then return end
		_lTick = 0
		if Flags.w_fullbright then
			Lighting.Brightness = 10
			Lighting.Ambient = Color3.new(1, 1, 1)
			Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
		elseif prevFB then
			Lighting.Brightness = _origLighting.Brightness
			Lighting.Ambient = _origLighting.Ambient
			Lighting.OutdoorAmbient = _origLighting.OutdoorAmbient
		end
		prevFB = (Flags.w_fullbright == true)

		if Flags.w_nofog then
			Lighting.FogEnd = 9e8
			Lighting.FogStart = 9e8
		elseif prevFog then
			Lighting.FogEnd = _origLighting.FogEnd
			Lighting.FogStart = _origLighting.FogStart
		end
		prevFog = (Flags.w_nofog == true)

		Lighting.GlobalShadows = not (Flags.w_noshadows == true)
	end))
end

-- ══════════════════════════════════════════════════════════
-- CROSSHAIR & FOV CIRCLE
-- ══════════════════════════════════════════════════════════
do
	local chGui = New("ScreenGui", {
		Name = "ApexMobileCH",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = GetGui(),
	})
	local function ml()
		return New("Frame", { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Parent = chGui })
	end
	local chT = ml(); local chB = ml(); local chL = ml(); local chR = ml()

	local fovFrame = New("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Visible = false,
		Parent = chGui,
	})
	New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = fovFrame })
	local fovStroke = New("UIStroke", {
		Color = T.NeonRed,
		Thickness = 1.5,
		Transparency = 0.15,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = fovFrame,
	})

	track(RunService.RenderStepped:Connect(function()
		if _unloaded then return end
		local cam = workspace.CurrentCamera
		if not cam then return end
		local vps = cam.ViewportSize
		local cx, cy = vps.X * 0.5, vps.Y * 0.5

		if Flags.ab_fov_circle then
			local r = math.max(10, tonumber(Flags.ab_fov) or 120)
			fovFrame.Position = UDim2.fromOffset(cx, cy)
			fovFrame.Size = UDim2.fromOffset(r * 2, r * 2)
			fovStroke.Color = Flags.ab_enabled and T.NeonRed or T.Dim
			fovFrame.Visible = true
		else
			fovFrame.Visible = false
		end

		if not Flags.crosshair_enabled then
			chT.Visible = false; chB.Visible = false; chL.Visible = false; chR.Visible = false
			return
		end
		local gap = Flags.crosshair_gap or 4
		local size = Flags.crosshair_size or 8
		local thick = Flags.crosshair_thick or 1
		local col = Flags.crosshair_col or Color3.new(1, 1, 1)
		chT.BackgroundColor3 = col; chT.Size = UDim2.fromOffset(thick, size); chT.Position = UDim2.fromOffset(cx, cy - gap - size * 0.5); chT.Visible = true
		chB.BackgroundColor3 = col; chB.Size = UDim2.fromOffset(thick, size); chB.Position = UDim2.fromOffset(cx, cy + gap + size * 0.5); chB.Visible = true
		chL.BackgroundColor3 = col; chL.Size = UDim2.fromOffset(size, thick); chL.Position = UDim2.fromOffset(cx - gap - size * 0.5, cy); chL.Visible = true
		chR.BackgroundColor3 = col; chR.Size = UDim2.fromOffset(size, thick); chR.Position = UDim2.fromOffset(cx + gap + size * 0.5, cy); chR.Visible = true
	end))
end

-- ══════════════════════════════════════════════════════════
-- OMNI SPRINT
-- ══════════════════════════════════════════════════════════
local _origWS = nil
track(RunService.Heartbeat:Connect(function()
	if _unloaded then return end
	local active = Flags.m_omnisprint or Flags._crouch_held
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not active then
		if _origWS and hum then
			hum.WalkSpeed = _origWS
		end
		_origWS = nil
		return
	end
	if not hum or hum.Health <= 0 then return end
	if not _origWS then _origWS = hum.WalkSpeed end
	hum.WalkSpeed = 16 + (Flags.m_omnisprint_bonus or 8)
end))

-- ══════════════════════════════════════════════════════════
-- X-RAY
-- ══════════════════════════════════════════════════════════
local _xrayParts = {}
local function removeXray()
	for part, orig in pairs(_xrayParts) do
		pcall(function() part.LocalTransparencyModifier = orig end)
	end
	table.clear(_xrayParts)
end
do
	local _prevXray = false
	local function getCharParts()
		local set = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Character then
				for _, v in ipairs(p.Character:GetDescendants()) do
					if v:IsA("BasePart") then set[v] = true end
				end
			end
		end
		return set
	end
	local function applyXray()
		local charParts = getCharParts()
		local trans = Flags.m_xray_trans or 0.85
		for part in pairs(_xrayParts) do
			if not part or not part.Parent then
				_xrayParts[part] = nil
			elseif charParts[part] then
				pcall(function() part.LocalTransparencyModifier = _xrayParts[part] end)
				_xrayParts[part] = nil
			else
				part.LocalTransparencyModifier = trans
			end
		end
		for _, v in ipairs(workspace:GetDescendants()) do
			if _xrayParts[v] == nil and not charParts[v] and v:IsA("BasePart") then
				_xrayParts[v] = v.LocalTransparencyModifier
				v.LocalTransparencyModifier = trans
			end
		end
	end
	local _xTick = 0
	track(RunService.Heartbeat:Connect(function(dt)
		if _unloaded then return end
		local enabled = (Flags.m_xray == true)
		if enabled ~= _prevXray then
			_prevXray = enabled
			if not enabled then
				removeXray()
			else
				_xTick = 0.8
				applyXray()
			end
		end
		if not enabled then return end
		_xTick += dt
		if _xTick < 0.8 then return end
		_xTick = 0
		applyXray()
	end))
end

-- ══════════════════════════════════════════════════════════
-- NO CLIP
-- ══════════════════════════════════════════════════════════
do
	local ncConn = nil
	local prevNC = false
	track(RunService.Heartbeat:Connect(function()
		if _unloaded then return end
		local cur = (Flags.m_noclip == true)
		if cur == prevNC then return end
		prevNC = cur
		if cur then
			ncConn = RunService.Stepped:Connect(function()
				if _unloaded then return end
				local char = LocalPlayer.Character
				if not char then return end
				for _, p in ipairs(char:GetDescendants()) do
					if p:IsA("BasePart") then p.CanCollide = false end
				end
			end)
		else
			if ncConn then ncConn:Disconnect(); ncConn = nil end
			local char = LocalPlayer.Character
			if not char then return end
			for _, p in ipairs(char:GetDescendants()) do
				if p:IsA("BasePart") then p.CanCollide = true end
			end
		end
	end))
end

-- ══════════════════════════════════════════════════════════
-- WATERMARK
-- ══════════════════════════════════════════════════════════
do
	local wmGui = New("ScreenGui", {
		Name = "ApexMobileWM",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
		Parent = GetGui(),
	})
	local wmF = New("Frame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -sc(8), 0, sc(8)),
		Size = UDim2.fromOffset(sc(224), sc(22)),
		BackgroundColor3 = T.Bg,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		Parent = wmGui,
	})
	Corner(sc(3), wmF)
	New("UIStroke", {
		Color = T.Border,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = wmF,
	})
	New("Frame", {
		Size = UDim2.new(0, sc(3), 1, -sc(4)),
		Position = UDim2.fromOffset(sc(2), sc(2)),
		BackgroundColor3 = T.NeonRed,
		BorderSizePixel = 0,
		Parent = wmF,
	})
	local wmL = New("TextLabel", {
		BackgroundTransparency = 1,
		Font = Enum.Font.RobotoMono,
		TextSize = sc(10),
		TextColor3 = T.Text,
		TextXAlignment = Enum.TextXAlignment.Center,
		Position = UDim2.fromOffset(sc(6), 0),
		Size = UDim2.new(1, -sc(8), 1, 0),
		Parent = wmF,
	})

	local _start = os.clock()
	local _frames = 0
	local _sample = _start
	track(RunService.RenderStepped:Connect(function()
		if _unloaded then return end
		_frames += 1
	end))
	local _wTick = 0
	track(RunService.Heartbeat:Connect(function(dt)
		if _unloaded then return end
		_wTick += dt
		if _wTick < 0.5 then return end
		_wTick = 0
		local now = os.clock()
		local e = math.floor(now - _start)
		local fps = math.floor(_frames / math.max(now - _sample, 0.001) + 0.5)
		_frames = 0
		_sample = now
		local pingOk, pingVal = pcall(function() return LocalPlayer:GetNetworkPing() end)
		local ms = pingOk and math.floor(pingVal * 1000) or 0
		wmL.Text = string.format("APEX  |  %d FPS  |  %dms  |  %d:%02d", fps, ms, math.floor(e / 60), e % 60)
	end))
end

-- ══════════════════════════════════════════════════════════
-- NO LEAVES & NO GRASS
-- ══════════════════════════════════════════════════════════
local _hiddenLeaves = {}
local _hiddenLeafMap = {}
local function restoreLeaves()
	for _, entry in ipairs(_hiddenLeaves) do
		pcall(function()
			if entry[1] and entry[2] then
				entry[1].Parent = entry[2]
			end
		end)
	end
	table.clear(_hiddenLeaves)
	table.clear(_hiddenLeafMap)
end

local _hiddenGrass = {}
local _hiddenGrassMap = {}
local _origTerrainDeco = nil
local function restoreGrass()
	for _, entry in ipairs(_hiddenGrass) do
		pcall(function()
			if entry[1] and entry[2] then
				entry[1].Parent = entry[2]
			end
		end)
	end
	table.clear(_hiddenGrass)
	table.clear(_hiddenGrassMap)
	local terrain = workspace:FindFirstChildOfClass("Terrain")
	if terrain then
		terrain.Decoration = (_origTerrainDeco ~= nil) and _origTerrainDeco or true
	end
end

do
	local _descAddedConn = nil
	local _prevNoTrees = false

	local function isLeafInstance(inst)
		if not inst or not inst.Parent then return false end
		local n = inst.Name:lower()
		return n == "leaves" or n == "leaf" or n:find("foliage") or n:find("canopy")
	end

	local function hideLeafObj(leafObj)
		if not leafObj or not leafObj.Parent or _hiddenLeafMap[leafObj] then return end
		local origParent = leafObj.Parent
		_hiddenLeafMap[leafObj] = true
		_hiddenLeaves[#_hiddenLeaves + 1] = { leafObj, origParent }
		pcall(function() leafObj.Parent = nil end)
	end

	local _fullLeafSweepAccum = 0

	local function scanAndHideLeaves(fullScan)
		local sh = workspace:FindFirstChild("SpawnedHarvestables")
		if sh then
			for _, d in ipairs(sh:GetDescendants()) do
				if _hiddenLeafMap[d] == nil and isLeafInstance(d) then
					hideLeafObj(d)
				end
			end
		end
		if fullScan then
			for _, d in ipairs(workspace:GetDescendants()) do
				if _hiddenLeafMap[d] == nil and d.Name:lower() == "leaves" then
					hideLeafObj(d)
				end
			end
		end
	end

	local function ensureLeafWatcher(on)
		if on then
			scanAndHideLeaves(true)
			if not _descAddedConn then
				_descAddedConn = workspace.DescendantAdded:Connect(function(d)
					if _unloaded or not Flags.w_notrees or _hiddenLeafMap[d] then return end
					if isLeafInstance(d) then
						task.defer(function()
							if not _unloaded and Flags.w_notrees then
								hideLeafObj(d)
							end
						end)
					elseif d:IsA("Model") or d:IsA("Folder") then
						task.defer(function()
							if not _unloaded and Flags.w_notrees then
								for _, sub in ipairs(d:GetDescendants()) do
									if _hiddenLeafMap[sub] == nil and isLeafInstance(sub) then
										hideLeafObj(sub)
									end
								end
							end
						end)
					end
				end)
			end
		else
			if _descAddedConn then _descAddedConn:Disconnect(); _descAddedConn = nil end
			restoreLeaves()
		end
	end

	local _ntTick = 0
	track(RunService.Heartbeat:Connect(function(dt)
		if _unloaded then return end
		local cur = (Flags.w_notrees == true)
		if cur ~= _prevNoTrees then
			_prevNoTrees = cur
			_fullLeafSweepAccum = 0
			ensureLeafWatcher(cur)
		end
		if not cur then return end
		_ntTick += dt
		if _ntTick < 0.4 then return end
		_fullLeafSweepAccum += _ntTick
		_ntTick = 0
		local doFull = (_fullLeafSweepAccum >= 1.5)
		if doFull then _fullLeafSweepAccum = 0 end
		scanAndHideLeaves(doFull)
	end))

	local _prevGrass = false
	local _grassTick = 0

	local function isGrassPart(inst)
		if not inst or _hiddenGrassMap[inst] or not inst.Parent or not inst:IsA("BasePart") then return false end
		local n = inst.Name:lower()
		local nameMatch = (n == "grass" or n:find("grassblade") or n:find("grass_blade") or n:find("tuft") or n:find("foliage_grass"))
		local matMatch = (inst.Material == Enum.Material.Grass and inst.Size.Y <= 4 and inst.Size.X <= 6 and inst.Size.Z <= 6)
		if not nameMatch and not matMatch then
			return false
		end
		local ancestorModel = inst:FindFirstAncestorOfClass("Model")
		if ancestorModel and ancestorModel:FindFirstChildOfClass("Humanoid") then
			return false
		end
		return true
	end

	local function hideGrassPart(part)
		if not part or not part.Parent or _hiddenGrassMap[part] then return end
		local origParent = part.Parent
		_hiddenGrassMap[part] = true
		_hiddenGrass[#_hiddenGrass + 1] = { part, origParent }
		pcall(function() part.Parent = nil end)
	end

	local function applyNoGrass(on)
		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if on then
			if terrain then
				if _origTerrainDeco == nil then
					_origTerrainDeco = terrain.Decoration
				end
				terrain.Decoration = false
			end
			for _, d in ipairs(workspace:GetDescendants()) do
				if isGrassPart(d) then
					hideGrassPart(d)
				end
			end
		else
			restoreGrass()
			_origTerrainDeco = nil
		end
	end

	track(RunService.Heartbeat:Connect(function(dt)
		if _unloaded then return end
		local cur = (Flags.w_nograss == true)
		if cur ~= _prevGrass then
			_prevGrass = cur
			applyNoGrass(cur)
		end
		if not cur then return end
		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if terrain and terrain.Decoration ~= false then
			terrain.Decoration = false
		end
		_grassTick += dt
		if _grassTick < 1.0 then return end
		_grassTick = 0
		for _, d in ipairs(workspace:GetDescendants()) do
			if isGrassPart(d) then
				hideGrassPart(d)
			end
		end
	end))
end
-- ══════════════════════════════════════════════════════════
-- FREE CAM (Mobile two-finger touch: left=move, right=look)
-- ══════════════════════════════════════════════════════════
do
	local _prevFC = false
	local _fcCamCF = nil
	local _fcYaw, _fcPitch = 0, 0
	local _bv, _bg = nil, nil
	local _moveStart = nil
	local _moveCur = nil
	local _lookPrev = nil
	local _moveTouchId = nil
	local _lookTouchId = nil

	local function freezeChar(on)
		local char = LocalPlayer.Character
		if not char then return end
		local root = char:FindFirstChild("HumanoidRootPart")
		local hum = char:FindFirstChildOfClass("Humanoid")
		if not root then return end
		if on then
			if hum then hum.PlatformStand = true end
			if not _bv then
				_bv = Instance.new("BodyVelocity")
				_bv.Velocity = Vector3.zero
				_bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
				_bv.P = 1e4
				_bv.Parent = root
			end
			if not _bg then
				_bg = Instance.new("BodyGyro")
				_bg.CFrame = root.CFrame
				_bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
				_bg.P = 1e4
				_bg.Parent = root
			end
		else
			if hum then hum.PlatformStand = false end
			if _bv then _bv:Destroy(); _bv = nil end
			if _bg then _bg:Destroy(); _bg = nil end
		end
	end

	track(UserInputService.TouchStarted:Connect(function(touch)
		if _unloaded or not Flags.m_freecam then return end
		local cam = workspace.CurrentCamera
		if not cam then return end
		local vps = cam.ViewportSize
		local pos = Vector2.new(touch.Position.X, touch.Position.Y)
		if pos.X < vps.X * 0.5 then
			_moveTouchId = touch
			_moveStart = pos; _moveCur = pos
		else
			_lookTouchId = touch
			_lookPrev = pos
		end
	end))

	track(UserInputService.TouchMoved:Connect(function(touch)
		if _unloaded or not Flags.m_freecam then return end
		local pos = Vector2.new(touch.Position.X, touch.Position.Y)
		if touch == _moveTouchId then
			_moveCur = pos
		elseif touch == _lookTouchId then
			if _lookPrev then
				local delta = pos - _lookPrev
				local sens = 0.006
				_fcYaw = _fcYaw - delta.X * sens
				_fcPitch = math.clamp(_fcPitch - delta.Y * sens, -math.pi * 0.49, math.pi * 0.49)
			end
			_lookPrev = pos
		end
	end))

	track(UserInputService.TouchEnded:Connect(function(touch)
		if touch == _moveTouchId then _moveTouchId = nil; _moveStart = nil; _moveCur = nil end
		if touch == _lookTouchId then _lookTouchId = nil; _lookPrev = nil end
	end))

	track(RunService.RenderStepped:Connect(function(dt)
		if _unloaded then return end
		local cur = (Flags.m_freecam == true)
		local cam = workspace.CurrentCamera
		if not cam then return end
		if cur ~= _prevFC then
			_prevFC = cur
			if cur then
				_fcCamCF = cam.CFrame
				local lookVec = _fcCamCF.LookVector
				_fcYaw = math.atan2(-lookVec.X, -lookVec.Z)
				_fcPitch = math.asin(math.clamp(lookVec.Y, -1, 1))
				cam.CameraType = Enum.CameraType.Scriptable
				freezeChar(true)
			else
				cam.CameraType = Enum.CameraType.Custom
				cam.CameraSubject = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
				freezeChar(false)
				_moveStart = nil; _moveCur = nil; _lookPrev = nil
				_moveTouchId = nil; _lookTouchId = nil
			end
		end
		if not cur then return end
		local rot = CFrame.Angles(0, _fcYaw, 0) * CFrame.Angles(_fcPitch, 0, 0)
		local move = Vector3.zero
		if _moveStart and _moveCur then
			local d = _moveCur - _moveStart
			local deadzone = 10
			local mx = math.abs(d.X) > deadzone and d.X / 100 or 0
			local my = math.abs(d.Y) > deadzone and d.Y / 100 or 0
			move = Vector3.new(math.clamp(mx, -1, 1), 0, math.clamp(my, -1, 1))
		end
		local spd = (Flags.m_freecam_speed or 40) * dt
		local fwd = rot.LookVector
		local right = rot.RightVector
		local newPos = _fcCamCF.Position + fwd * (-move.Z * spd) + right * (move.X * spd)
		_fcCamCF = CFrame.new(newPos) * rot
		cam.CFrame = _fcCamCF
	end))
end

-- ══════════════════════════════════════════════════════════
-- CLEAN MOBILE UNLOAD HANDLER
-- ══════════════════════════════════════════════════════════
_env.ApexMobileUnload = function()
	if _unloaded then return end
	_unloaded = true
	getgenv().apexengine_mobile_loaded = false

	for k in pairs(Flags) do
		if type(Flags[k]) == "boolean" then
			Flags[k] = false
		end
	end

	for _, c in ipairs(_conn) do
		pcall(function() c:Disconnect() end)
	end
	table.clear(_conn)

	removeXray()
	restoreLeaves()
	restoreGrass()

	pcall(function()
		local terrain = workspace:FindFirstChildOfClass("Terrain")
		if terrain then terrain.Decoration = true end
	end)

	pcall(function()
		Lighting.Brightness = _origLighting.Brightness
		Lighting.Ambient = _origLighting.Ambient
		Lighting.OutdoorAmbient = _origLighting.OutdoorAmbient
		Lighting.FogEnd = _origLighting.FogEnd
		Lighting.FogStart = _origLighting.FogStart
		Lighting.GlobalShadows = _origLighting.GlobalShadows
	end)

	pcall(function()
		local cam = workspace.CurrentCamera
		if cam then
			cam.CameraType = Enum.CameraType.Custom
			if _origFov then cam.FieldOfView = _origFov end
			local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then cam.CameraSubject = hum end
		end
	end)

	pcall(function()
		local char = LocalPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if hum then
			hum.PlatformStand = false
			if _origWS then hum.WalkSpeed = _origWS end
		end
		if root then
			for _, child in ipairs(root:GetChildren()) do
				if child:IsA("BodyVelocity") or child:IsA("BodyGyro") then
					child:Destroy()
				end
			end
		end
	end)

	for _, g in ipairs(_guis) do
		pcall(function() g:Destroy() end)
	end
	table.clear(_guis)

	local extraNames = { "ApexMobileUI", "ApexMobileKey", "ApexMobileLoader", "ApexMobileWM", "ApexMobileESP", "ApexMobileWorldESP", "ApexMobileCH" }
	local cg = game:GetService("CoreGui")
	for _, n in ipairs(extraNames) do
		local f = cg:FindFirstChild(n)
		if f then pcall(function() f:Destroy() end) end
	end
	local pg = LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if pg then
		for _, n in ipairs(extraNames) do
			local f = pg:FindFirstChild(n)
			if f then pcall(function() f:Destroy() end) end
		end
	end

	print("[Project Apex Mobile] Unloaded.")
end

print("[Project Apex Mobile] Ready.")
