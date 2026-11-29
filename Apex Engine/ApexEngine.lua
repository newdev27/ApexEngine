if getgenv().apexengine_loaded then
    while task.wait(99999999) do end
end
getgenv().apexengine_loaded = true

local _runtimeConnections = {}
local function trackConnection(c)
    _runtimeConnections[#_runtimeConnections + 1] = c
    return c
end

-- ── Services ──────────────────────────────────────────────
local Players          = game:GetService("Players")
local RunService       = game:GetService("RunService")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Lighting         = game:GetService("Lighting")
local HttpService      = game:GetService("HttpService")
local LocalPlayer      = Players.LocalPlayer

-- ── Game identity ─────────────────────────────────────────
local GAME_IDS = {
    ["131634900549298"] = "Brisk Survival",
}
local GAME_NAME = GAME_IDS[tostring(game.PlaceId)] or "Unknown"

-- ── Fonts ─────────────────────────────────────────────────
local FontURLs = {
    Museo500    = "https://raw.githubusercontent.com/B5RLAS/ApexEngine/main/Font/Museo500.ttf",
    Museo900    = "https://raw.githubusercontent.com/B5RLAS/ApexEngine/main/Font/Museo900.ttf",
}
local function LoadFont(name)
    local ok, result = pcall(function()
        local folder = "ApexEngine"
        if isfolder and not isfolder(folder) then makefolder(folder) end
        local ttf = folder .. "/" .. name .. ".ttf"
        if not (isfile and isfile(ttf)) then
            writefile(ttf, game:HttpGet(FontURLs[name]))
        end
        local json = folder .. "/" .. name .. ".json"
        writefile(json, game:GetService("HttpService"):JSONEncode({
            name = name,
            faces = { { name = "Regular", weight = 400, style = "normal", assetId = getcustomasset(ttf) } },
        }))
        return Font.new(getcustomasset(json), Enum.FontWeight.Regular, Enum.FontStyle.Normal)
    end)
    if ok then return result end
    warn("[ApexEngine] font load failed (" .. name .. "): " .. tostring(result))
    return nil
end
local Fonts = {
    Museo500 = LoadFont("Museo500"),
    Museo900 = LoadFont("Museo900"),
}

-- ── Theme ─────────────────────────────────────────────────
local function rgbf(r,g,b) return Color3.new(r,g,b) end
local Theme = {
    Accent        = rgbf(0.30, 0.49, 1.00),
    Text          = rgbf(1, 1, 1),
    TextDisabled  = rgbf(0.51, 0.52, 0.56),
    Border        = rgbf(1, 1, 1), BorderTransparency = 0.97,
    FrameInactive = rgbf(0.023, 0.039, 0.070),
    FrameActive   = rgbf(0.043, 0.070, 0.137),
    Button        = rgbf(0.031, 0.035, 0.058),
    ButtonHovered = rgbf(0.050, 0.054, 0.078),
    ButtonActive  = rgbf(0.070, 0.074, 0.098),
    GroupBoxBg    = rgbf(0.019, 0.035, 0.062),
    WindowBg      = Color3.fromRGB(2, 2, 2),
    Font          = Fonts.Museo500 or Enum.Font.GothamMedium,
    FontBold      = Fonts.Museo900 or Enum.Font.GothamBlack,
    TextSize      = 13,
}

-- ── UI helpers ────────────────────────────────────────────
local function New(class, props, children)
    local o = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k == "Font" and typeof(v) == "Font" then o.FontFace = v
        elseif k ~= "Parent" then o[k] = v end
    end
    for _, c in ipairs(children or {}) do c.Parent = o end
    if props and props.Parent then o.Parent = props.Parent end
    return o
end
local function Corner(r) return New("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function Stroke(color, trans)
    return New("UIStroke", {
        Color = color or Theme.Border,
        Transparency = trans or Theme.BorderTransparency,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Thickness = 1,
    })
end
local function Tween(obj, t, props, style)
    if t == 0 then for k,v in pairs(props) do obj[k]=v end return end
    local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
    tw:Play(); return tw
end
local function Label(props)
    props.BackgroundTransparency = 1
    props.Font        = props.Font     or Theme.Font
    props.TextSize    = props.TextSize or Theme.TextSize
    props.TextColor3  = props.TextColor3 or Theme.Text
    props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
    return New("TextLabel", props)
end
local function GetParentGui()
    local ok, hui = pcall(function() return gethui and gethui() end)
    if ok and hui then return hui end
    local ok2, core = pcall(function() return game:GetService("CoreGui") end)
    if ok2 and core then
        local test = pcall(function() local f=Instance.new("Folder"); f.Parent=core; f:Destroy() end)
        if test then return core end
    end
    return LocalPlayer:WaitForChild("PlayerGui")
end

-- ── Key system ────────────────────────────────────────────
local KEY_FILE  = "ApexEngine/key.dat"
local HWID_FILE = "ApexEngine/hwid.dat"
local KEYS_URL  = "https://raw.githubusercontent.com/newdev27/ApexEngine/main/Apex%20Engine/keys.json"
local SALT      = "AX_br27_$3cr3t_2k25"
local DISCORD_INVITE = "discord.gg/apexengine"

local function getHWID()
    local ok, id = pcall(function() return tostring(game:GetService("RbxAnalyticsService"):GetClientId()) end)
    return (ok and id or "unknown") .. "_" .. tostring(LocalPlayer.UserId)
end
local function readFile(path)
    if isfile and isfile(path) then return readfile(path) end
    return nil
end
local function writeFile(path, data)
    if writefile then writefile(path, data) end
end

local function validFormat(key)
    return key ~= nil and type(key) == "string"
        and key:match("^APEX%-[A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9]%-[A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9][A-Z0-9]%-[A-Z0-9][A-Z0-9]$") ~= nil
end
local VALID_TIER_CODES = { MN=true,HR=true,DY=true,FR=true,WK=true,MO=true,YR=true,LT=true }
local function validTierCode(key) return VALID_TIER_CODES[key:sub(6,7)] == true end

local CHARS = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
local function verifyChecksum(key)
    local body = key:sub(1,-4); local expected = key:sub(-2)
    local hash = 5381; local str = body .. SALT
    for i = 1, #str do hash = ((hash*33)+string.byte(str,i)) % 1048576 end
    local c1 = CHARS:sub((hash%#CHARS)+1,(hash%#CHARS)+1)
    local c2 = CHARS:sub((math.floor(hash/#CHARS)%#CHARS)+1,(math.floor(hash/#CHARS)%#CHARS)+1)
    return (c1..c2) == expected
end
local function fetchKeys()
    local ok, res = pcall(function()
        return HttpService:JSONDecode(game:HttpGet(KEYS_URL.."?t="..tostring(os.time())))
    end)
    if ok and res and res.keys then return res.keys end
    return nil
end
local function isExpired(entry)
    if entry.expires_at == nil or entry.expires_at == false then return false end
    return os.time() > entry.expires_at
end

local KeySystem = {}
function KeySystem:Validate(inputKey)
    inputKey = tostring(inputKey or ""):upper():gsub("%s","")
    if not validFormat(inputKey)    then return false, "Invalid key format." end
    if not validTierCode(inputKey)  then return false, "Invalid key format." end
    if not verifyChecksum(inputKey) then return false, "Invalid key." end
    local keys = fetchKeys()
    if not keys then return false, "Could not reach key server. Check your connection." end
    local entry = keys[inputKey]
    if not entry then return false, "Key not found." end
    if entry.blocked then return false, "This key has been revoked." end
    if isExpired(entry) then return false, "Key expired. Renew at discord.gg/apexengine" end
    local hwid = getHWID()
    if entry.hwid ~= nil and entry.hwid ~= "" and entry.hwid ~= hwid then
        return false, "Key is locked to another device. Key has been flagged."
    end
    writeFile(KEY_FILE, inputKey)
    writeFile(HWID_FILE, hwid)
    return true, "OK", entry
end
function KeySystem:GetSaved()
    local key = readFile(KEY_FILE); local hwid = readFile(HWID_FILE)
    if key and hwid and hwid == getHWID() then return key end
    writeFile(KEY_FILE,""); writeFile(HWID_FILE,"")
    return nil
end

-- ── Discord helper ────────────────────────────────────────
local function JoinDiscord()
    local code = DISCORD_INVITE:match("discord%.gg/([%w]+)") or DISCORD_INVITE
    local copy = setclipboard or toclipboard
    if copy then pcall(copy, "https://discord.gg/"..code) end
    local req = request or (syn and syn.request) or (http and http.request)
    if req then
        pcall(req, {
            Url = "http://127.0.0.1:6463/rpc?v=1", Method = "POST",
            Headers = { ["Content-Type"]="application/json", ["Origin"]="https://discord.com" },
            Body = HttpService:JSONEncode({ cmd="INVITE_BROWSER", args={code=code}, nonce=HttpService:GenerateGUID(false) }),
            Timeout = 2,
        })
    end
end

-- ── Shared slider/colorpicker input routing ───────────────
local _sliders, _colorModes = {}, {}
trackConnection(UserInputService.InputChanged:Connect(function(i)
    local t = i.UserInputType
    if t == Enum.UserInputType.MouseMovement or t == Enum.UserInputType.Touch then
        for _, fn in ipairs(_sliders)    do fn(i.Position.X) end
        for _, fn in ipairs(_colorModes) do fn(i.Position)   end
    end
end))
trackConnection(UserInputService.InputEnded:Connect(function(i)
    local t = i.UserInputType
    if t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
        for _, fn in ipairs(_sliders)    do fn(nil) end
        for _, fn in ipairs(_colorModes) do fn(nil) end
    end
end))

-- ── ApexEngine core ───────────────────────────────────────
local ApexEngine = { Flags = {}, Theme = Theme, ToggleKey = Enum.KeyCode.RightShift }
ApexEngine.__index = ApexEngine

function ApexEngine:Destroy()
    getgenv().apexengine_loaded = nil
    for _, c in ipairs(_runtimeConnections) do pcall(function() c:Disconnect() end) end
    table.clear(_runtimeConnections)
end

function ApexEngine:CreateWindow(cfg)
    cfg = cfg or {}

    -- Key gate
    local authed = false
    local savedKey = KeySystem:GetSaved()
    if savedKey then
        local ok, msg, entry = KeySystem:Validate(savedKey)
        authed = ok
        if ok and entry then cfg.Tier = entry.tier; cfg.ExpiresAt = entry.expires_at end
        if not ok then warn("[ApexEngine] Saved key rejected: "..msg) end
    end

    if not authed then
        local done, submitting = false, false
        local keyGui = New("ScreenGui", {
            Name="ApexEngineKey", ResetOnSpawn=false,
            ZIndexBehavior=Enum.ZIndexBehavior.Sibling,
            IgnoreGuiInset=true, DisplayOrder=999,
            Parent=GetParentGui(),
        })
        New("Frame", { Size=UDim2.fromScale(1,1), BackgroundColor3=Color3.new(0,0,0),
            BackgroundTransparency=0.5, BorderSizePixel=0, Parent=keyGui })

        local window = New("CanvasGroup", {
            Name="KeyWindow", AnchorPoint=Vector2.new(0.5,0.5),
            BackgroundColor3=Theme.WindowBg, BorderSizePixel=0,
            ClipsDescendants=true, GroupTransparency=1,
            Position=UDim2.fromScale(0.5,0.5), Size=UDim2.fromOffset(520,310),
            Parent=keyGui,
        }, { Corner(14) })

        local sidebar = New("Frame", {
            BackgroundColor3=Color3.fromRGB(8,8,10), BorderSizePixel=0,
            Size=UDim2.fromOffset(148,310), ZIndex=2, Parent=window,
        })
        New("Frame", { BackgroundColor3=Theme.Border, BackgroundTransparency=0.90,
            BorderSizePixel=0, Position=UDim2.new(1,-1,0,0), Size=UDim2.new(0,1,1,0), Parent=sidebar })

        local brand = New("Frame", { BackgroundColor3=Color3.fromRGB(14,14,18), BorderSizePixel=0,
            Position=UDim2.fromOffset(10,10), Size=UDim2.new(1,-20,0,42), Parent=sidebar }, { Corner(10) })
        New("Frame", { BackgroundColor3=Theme.Accent, BorderSizePixel=0,
            Size=UDim2.fromOffset(3,24), Position=UDim2.fromOffset(10,9), Parent=brand }, { Corner(2) })
        Label({ Text=cfg.Title or "APEX ENGINE", Font=Theme.FontBold, TextSize=12,
            TextColor3=Theme.Accent, TextTruncate=Enum.TextTruncate.AtEnd,
            Size=UDim2.new(1,-32,0,18), Position=UDim2.fromOffset(20,6), Parent=brand })
        Label({ Text="Key system", TextColor3=Theme.TextDisabled, TextSize=10,
            Size=UDim2.new(1,-32,0,13), Position=UDim2.fromOffset(20,22), Parent=brand })

        local footerBtn = New("TextButton", {
            BackgroundColor3=Color3.fromRGB(14,14,18), BorderSizePixel=0,
            AutoButtonColor=false, Text="",
            Position=UDim2.new(0,10,1,-53), Size=UDim2.new(1,-20,0,44), Parent=sidebar,
        }, { Corner(10) })
        Label({ Text=DISCORD_INVITE, Font=Theme.FontBold, TextSize=10,
            TextColor3=Theme.Accent, TextXAlignment=Enum.TextXAlignment.Center,
            Size=UDim2.new(1,-12,0,20), Position=UDim2.fromOffset(6,4), Parent=footerBtn })
        local footerSub = Label({ Text="Click to join", TextColor3=Theme.TextDisabled, TextSize=10,
            TextXAlignment=Enum.TextXAlignment.Center,
            Size=UDim2.new(1,-12,0,14), Position=UDim2.fromOffset(6,22), Parent=footerBtn })
        footerBtn.MouseEnter:Connect(function() Tween(footerBtn,0.12,{BackgroundColor3=Theme.GroupBoxBg}) end)
        footerBtn.MouseLeave:Connect(function() Tween(footerBtn,0.12,{BackgroundColor3=Color3.fromRGB(14,14,18)}) end)
        footerBtn.Activated:Connect(function()
            task.spawn(JoinDiscord)
            footerSub.Text="Copied to clipboard!"
            task.delay(2, function() footerSub.Text="Click to join" end)
        end)

        local main = New("Frame", { BackgroundColor3=Theme.WindowBg, BorderSizePixel=0,
            Position=UDim2.fromOffset(148,0), Size=UDim2.new(1,-148,1,0), ZIndex=2, Parent=window })
        local header = New("Frame", { BackgroundColor3=Color3.fromRGB(5,5,7), BorderSizePixel=0,
            Size=UDim2.new(1,0,0,58), Parent=main })
        New("Frame", { BackgroundColor3=Theme.Border, BackgroundTransparency=0.90, BorderSizePixel=0,
            Position=UDim2.new(0,0,1,-1), Size=UDim2.new(1,0,0,1), Parent=header })
        Label({ Text="Key verification", Font=Theme.FontBold, TextSize=15,
            Size=UDim2.new(1,-50,0,22), Position=UDim2.fromOffset(14,10), Parent=header })
        Label({ Text="Submit your key to unlock the script", TextColor3=Theme.TextDisabled, TextSize=11,
            TextTruncate=Enum.TextTruncate.AtEnd,
            Size=UDim2.new(1,-50,0,14), Position=UDim2.fromOffset(14,32), Parent=header })

        local content = New("Frame", { BackgroundTransparency=1, BorderSizePixel=0,
            Position=UDim2.fromOffset(14,68), Size=UDim2.new(1,-28,1,-78), Parent=main })
        Label({ Text="ACCESS KEY", Font=Theme.FontBold, TextColor3=Theme.TextDisabled, TextSize=11,
            Size=UDim2.fromOffset(80,20), Parent=content })
        New("Frame", { BackgroundColor3=Theme.Border, BackgroundTransparency=0.80, BorderSizePixel=0,
            Position=UDim2.new(0,88,0,9), Size=UDim2.new(1,-88,0,1), Parent=content })

        local keyBox = New("TextBox", {
            Name="KeyInput", BackgroundColor3=Color3.fromRGB(10,10,14), BorderSizePixel=0,
            ClearTextOnFocus=false, Font=Theme.Font,
            PlaceholderColor3=Theme.TextDisabled, PlaceholderText="APEX-XXXXXX-XXXXXX-XX",
            Size=UDim2.new(1,0,0,36), Position=UDim2.fromOffset(0,24),
            Text="", TextColor3=Theme.Text, TextSize=11,
            TextXAlignment=Enum.TextXAlignment.Left, Parent=content,
        }, { Corner(8) })
        New("UIPadding", { PaddingLeft=UDim.new(0,10), PaddingRight=UDim.new(0,10), Parent=keyBox })
        local kbStroke = Stroke(Theme.Border, 0.70); kbStroke.Parent = keyBox
        keyBox.Focused:Connect(function()
            Tween(keyBox,0.12,{BackgroundColor3=Color3.fromRGB(14,14,20)})
            Tween(kbStroke,0.12,{Color=Theme.Accent,Transparency=0.30})
        end)

        local submitBtn = New("TextButton", {
            BackgroundColor3=Theme.Accent, AutoButtonColor=false,
            Position=UDim2.fromOffset(0,72), Size=UDim2.new(0.6,-4,0,29),
            Text="Submit key", Font=Theme.FontBold, TextSize=12,
            TextColor3=Color3.fromRGB(8,8,8), Parent=content,
        }, { Corner(8) })
        local getKeyBtn = New("TextButton", {
            BackgroundColor3=Theme.Button, AutoButtonColor=false,
            Position=UDim2.new(0.6,4,0,72), Size=UDim2.new(0.4,-4,0,29),
            Text="Get key", Font=Theme.FontBold, TextSize=12,
            TextColor3=Theme.TextDisabled, Parent=content,
        }, { Corner(8) })
        local function animBtn(b,normal,hover)
            b.MouseEnter:Connect(function() Tween(b,0.12,{BackgroundColor3=hover}) end)
            b.MouseLeave:Connect(function() Tween(b,0.12,{BackgroundColor3=normal}) end)
            b.MouseButton1Down:Connect(function() Tween(b,0.07,{BackgroundColor3=normal:Lerp(Color3.new(0,0,0),0.1)}) end)
            b.MouseButton1Up:Connect(function() Tween(b,0.1,{BackgroundColor3=hover}) end)
        end
        animBtn(submitBtn, Theme.Accent, Theme.Accent:Lerp(Color3.new(1,1,1),0.08))
        animBtn(getKeyBtn, Theme.Button, Theme.ButtonHovered)

        local resultFrame = New("Frame", { BackgroundColor3=Theme.GroupBoxBg, BorderSizePixel=0,
            Position=UDim2.fromOffset(0,114), Size=UDim2.new(1,0,0,38), Parent=content,
        }, { Corner(8), Stroke(Theme.Border,0.75) })
        local resultDot = New("Frame", { BackgroundColor3=Theme.TextDisabled, BorderSizePixel=0,
            Position=UDim2.fromOffset(10,15), Size=UDim2.fromOffset(7,7), Parent=resultFrame }, { Corner(4) })
        local resultLbl = Label({ Text="Enter your key and press Submit key.",
            Font=Theme.Font, TextColor3=Theme.TextDisabled, TextSize=11,
            TextTruncate=Enum.TextTruncate.AtEnd,
            Size=UDim2.new(1,-36,1,0), Position=UDim2.fromOffset(26,0), Parent=resultFrame })
        local resultStroke = resultFrame:FindFirstChildWhichIsA("UIStroke")

        local function setKeyResult(message, kind)
            local color = Theme.TextDisabled
            if kind=="success" then color=Theme.Accent
            elseif kind=="error" then color=Color3.fromRGB(241,112,112) end
            resultLbl.Text = tostring(message or "")
            Tween(resultLbl,0.12,{TextColor3=color})
            Tween(resultDot,0.12,{BackgroundColor3=color})
            if resultStroke then
                Tween(resultStroke,0.12,{Color=color,Transparency=(kind=="info") and 0.75 or 0.40})
            end
        end

        local function trySubmit()
            if submitting then return end
            local key = (keyBox.Text or ""):match("^%s*(.-)%s*$")
            if key=="" then setKeyResult("Enter a key before submitting.","error"); return end
            submitting = true
            setKeyResult("Checking key...","info")
            task.spawn(function()
                local ok, msg, entry = KeySystem:Validate(key)
                if ok then
                    authed = true; submitting = false
                    if entry then cfg.Tier=entry.tier; cfg.ExpiresAt=entry.expires_at end
                    setKeyResult("Success! Loading script...","success")
                    Tween(window,0.20,{GroupTransparency=1})
                    task.delay(0.22, function() keyGui:Destroy(); done=true end)
                else
                    setKeyResult(msg,"error")
                    local orig = window.Position
                    for _, ox in ipairs({-6,6,-4,4,-2,2,0}) do
                        window.Position = UDim2.new(orig.X.Scale,orig.X.Offset+ox,orig.Y.Scale,orig.Y.Offset)
                        task.wait(0.045)
                    end
                    submitting = false
                end
            end)
        end

        keyBox.FocusLost:Connect(function(enter)
            Tween(keyBox,0.12,{BackgroundColor3=Color3.fromRGB(10,10,14)})
            Tween(kbStroke,0.12,{Color=Theme.Border,Transparency=0.70})
            if enter then task.spawn(trySubmit) end
        end)
        submitBtn.Activated:Connect(trySubmit)
        getKeyBtn.Activated:Connect(function()
            task.spawn(JoinDiscord)
            setKeyResult("Invite copied! Check Discord for your key.","info")
        end)

        -- Drag key window
        local dragInput, dragStart, winStart
        header.InputBegan:Connect(function(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
                dragInput=input; dragStart=input.Position; winStart=window.Position
            end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if not dragInput then return end
            local isMouse = dragInput.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement
            local isTouch = dragInput.UserInputType==Enum.UserInputType.Touch and input==dragInput
            if isMouse or isTouch then
                local d = input.Position - dragStart
                window.Position = UDim2.new(winStart.X.Scale,winStart.X.Offset+d.X,winStart.Y.Scale,winStart.Y.Offset+d.Y)
            end
        end)
        UserInputService.InputEnded:Connect(function(input)
            if input==dragInput then dragInput=nil end
        end)

        local rawSaved = (isfile and isfile(KEY_FILE)) and readfile(KEY_FILE) or nil
        if rawSaved and rawSaved~="" then keyBox.Text=rawSaved; task.delay(0.4,trySubmit) end
        Tween(window,0.24,{GroupTransparency=0})
        repeat task.wait(0.1) until done
    end

    -- Window shell
    local Window = { Tabs = {}, CurrentTab = nil }
    local gui = New("ScreenGui", {
        Name="ApexEngineUI", ResetOnSpawn=false,
        ZIndexBehavior=Enum.ZIndexBehavior.Global,
        IgnoreGuiInset=true, Parent=GetParentGui(),
    })
    Window.Gui = gui
    local blur = New("BlurEffect", { Size=0, Name="ApexEngineBlur", Parent=Lighting })
    Tween(blur, 0.4, { Size=cfg.Blur or 12 })

    local main = New("Frame", {
        Name="Main", Size=UDim2.fromOffset(690,500),
        Position=UDim2.new(0.5,-345,0.5,-250),
        BackgroundTransparency=1, Parent=gui,
    })
    Window.Main = main

    local function Panel(x,y,w,h,ox,oy,ew,eh,alpha)
        local clip = New("Frame", {
            Size=UDim2.fromOffset(w,h), Position=UDim2.fromOffset(x,y),
            BackgroundTransparency=1, ClipsDescendants=true, BorderSizePixel=0, Parent=main,
        })
        New("Frame", {
            Size=UDim2.fromOffset(w+ew,h+eh), Position=UDim2.fromOffset(ox,oy),
            BackgroundColor3=Theme.WindowBg, BackgroundTransparency=alpha, BorderSizePixel=0, Parent=clip,
        }, { Corner(8) })
        return clip
    end

    Panel(0,0,170,500,0,0,10,0,0.1)
    local topbar = Panel(170,0,520,60,-10,0,10,10,0.05)
    New("Frame", { Size=UDim2.fromOffset(520,1), Position=UDim2.fromOffset(170,60),
        BackgroundColor3=Theme.WindowBg, BackgroundTransparency=0.1, BorderSizePixel=0, Parent=main })
    Panel(170,61,520,439,-10,-10,10,10,0)

    local title = cfg.Title or "APEX ENGINE"
    Label({ Text=title, Font=Theme.FontBold, TextSize=26, TextColor3=Theme.Accent,
        TextXAlignment=Enum.TextXAlignment.Left, Size=UDim2.fromOffset(170,30),
        Position=UDim2.fromOffset(15,17), Parent=main })
    Label({ Text=title, Font=Theme.FontBold, TextSize=26, TextColor3=Theme.Text,
        TextXAlignment=Enum.TextXAlignment.Left, Size=UDim2.fromOffset(170,30),
        Position=UDim2.fromOffset(14,17), Parent=main })

    New("Frame", { Size=UDim2.fromOffset(170,1), Position=UDim2.fromOffset(0,450),
        BackgroundColor3=Theme.WindowBg, BackgroundTransparency=0.5, BorderSizePixel=0, Parent=main })
    local av = New("ImageLabel", {
        Size=UDim2.fromOffset(30,30), Position=UDim2.fromOffset(15,460),
        BackgroundColor3=Theme.FrameActive, Image="", Parent=main,
    }, { Corner(100) })
    pcall(function()
        av.Image = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
    end)
    Label({ Text=LocalPlayer.DisplayName, Size=UDim2.fromOffset(115,14), Position=UDim2.fromOffset(50,460), Parent=main })
    Label({ Text="License:", TextColor3=Theme.TextDisabled, Size=UDim2.fromOffset(50,14), Position=UDim2.fromOffset(50,475), Parent=main })
    local licLbl = Label({ Text="...", TextColor3=Theme.Accent, Size=UDim2.fromOffset(90,14), Position=UDim2.fromOffset(102,475), Parent=main })

    local function updateLicLabel()
        local expiresAt = cfg.ExpiresAt
        local tier = (cfg.Tier or "LT"):upper()
        if tier=="LT" then licLbl.Text="Lifetime"
        elseif tier=="FR" then licLbl.Text="Free"
        elseif expiresAt and type(expiresAt)=="number" then
            local left = math.max(0, expiresAt - os.time())
            if left==0 then licLbl.Text="Expired"; licLbl.TextColor3=Color3.fromRGB(255,80,80); return end
            local d=math.floor(left/86400); local h=math.floor((left%86400)/3600)
            local m=math.floor((left%3600)/60); local s=left%60
            if d>0 then licLbl.Text=d.."d "..h.."h"
            elseif h>0 then licLbl.Text=h.."h "..m.."m"
            else licLbl.Text=m.."m "..s.."s" end
        else licLbl.Text=tier end
    end
    updateLicLabel()
    local _licTick = 0
    trackConnection(RunService.Heartbeat:Connect(function(dt)
        _licTick += dt
        if _licTick < 1 then return end
        _licTick = 0; updateLicLabel()
    end))

    local tabList = New("Frame", {
        Size=UDim2.fromOffset(150,380), Position=UDim2.fromOffset(10,70),
        BackgroundTransparency=1, Parent=main,
    }, { New("UIListLayout", { Padding=UDim.new(0,4), SortOrder=Enum.SortOrder.LayoutOrder }) })
    local order = 0
    local function nextOrder() order+=1; return order end

    local subHolder = New("Frame", { Size=UDim2.fromOffset(240,25), Position=UDim2.fromOffset(300,20), BackgroundTransparency=1, Parent=main })
    local pageHolder = New("Frame", {
        Size=UDim2.fromOffset(490,404), Position=UDim2.fromOffset(185,81),
        BackgroundTransparency=1, ClipsDescendants=true, Parent=main,
    })
    local fade = New("CanvasGroup", { Size=UDim2.fromScale(1,1), BackgroundTransparency=1, Parent=pageHolder })

    local function animatePage()
        fade.GroupTransparency=1
        pageHolder.Position=UDim2.fromOffset(185,81)
        Tween(fade,0.35,{GroupTransparency=0})
        Tween(pageHolder,0.35,{Position=UDim2.fromOffset(185,76)})
    end
    Window.Animate = animatePage

    do
        local dragging, dragStart, startPos
        local dragArea = New("Frame", { Size=UDim2.fromOffset(170,60), BackgroundTransparency=1, Parent=main })
        local function beginDrag(input)
            if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
                dragging,dragStart,startPos = true,input.Position,main.Position
                input.Changed:Connect(function() if input.UserInputState==Enum.UserInputState.End then dragging=false end end)
            end
        end
        dragArea.InputBegan:Connect(beginDrag)
        topbar.InputBegan:Connect(beginDrag)
        trackConnection(UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
                local d = input.Position - dragStart
                main.Position = UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y)
            end
        end))
    end

    trackConnection(UserInputService.InputBegan:Connect(function(input, gp)
        if not gp and input.KeyCode == ApexEngine.ToggleKey then
            main.Visible = not main.Visible
            Tween(blur,0.3,{Size=main.Visible and (cfg.Blur or 12) or 0})
        end
    end))

    function Window:AddTab(name, icon)
        local Tab = { Subtabs={}, Current=nil }
        local btn = New("TextButton", {
            Size=UDim2.fromOffset(150,30), BackgroundColor3=Theme.FrameActive, BackgroundTransparency=1,
            AutoButtonColor=false, Text="", LayoutOrder=nextOrder(), Parent=tabList,
        }, { Corner(5) })
        if icon and icon~="" then
            New("ImageLabel", { BackgroundTransparency=1, Image=icon, ImageColor3=Theme.Accent,
                Size=UDim2.fromOffset(14,14), Position=UDim2.fromOffset(10,8),
                ScaleType=Enum.ScaleType.Fit, Parent=btn })
        end
        Label({ Text=name, Size=UDim2.fromOffset(110,30), Position=UDim2.fromOffset(35,0), Parent=btn })
        local subBar = New("Frame", {
            Size=UDim2.fromScale(1,1), BackgroundColor3=Theme.Button, Visible=false, Parent=subHolder,
        }, { Corner(4), Stroke(), New("UIListLayout", { FillDirection=Enum.FillDirection.Horizontal, SortOrder=Enum.SortOrder.LayoutOrder }) })
        Tab.Button, Tab.SubBar = btn, subBar
        local function layoutSubs()
            local n=#Tab.Subtabs
            subBar.Visible = n>0 and Window.CurrentTab==Tab
            for _,s in ipairs(Tab.Subtabs) do s.Button.Size=UDim2.new(1/math.max(n,1),0,1,0) end
        end
        function Tab:Select()
            if Window.CurrentTab==Tab then return end
            for _,t in ipairs(Window.Tabs) do
                Tween(t.Button,.3,{BackgroundTransparency=1})
                t.SubBar.Visible=false
                for _,s in ipairs(t.Subtabs) do s.Page.Visible=false end
            end
            Window.CurrentTab=Tab
            Tween(btn,.3,{BackgroundTransparency=0.5})
            layoutSubs()
            if Tab.Current then Tab.Current.Page.Visible=true
            elseif Tab.Subtabs[1] then Tab.Subtabs[1]:Select() end
            animatePage()
        end
        btn.MouseButton1Click:Connect(function() Tab:Select() end)
        function Tab:AddSubtab(sname)
            local Sub={}
            local sb = New("TextButton", {
                BackgroundColor3=Theme.FrameActive, BackgroundTransparency=1, AutoButtonColor=false,
                Text=sname, Font=Theme.Font, TextSize=Theme.TextSize, TextColor3=Theme.TextDisabled,
                LayoutOrder=#Tab.Subtabs+1, Parent=subBar,
            }, { Corner(4) })
            local page = New("Frame", { Size=UDim2.fromScale(1,1), BackgroundTransparency=1, Visible=false, Parent=fade })
            local function column(x)
                return New("ScrollingFrame", {
                    Size=UDim2.fromOffset(241,404), Position=UDim2.fromOffset(x,0),
                    BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=0,
                    CanvasSize=UDim2.new(), AutomaticCanvasSize=Enum.AutomaticSize.Y, Parent=page,
                }, { New("UIListLayout", { Padding=UDim.new(0,8), SortOrder=Enum.SortOrder.LayoutOrder }) })
            end
            Sub.Left,Sub.Right = column(0),column(249)
            Sub.Button,Sub.Page = sb,page
            function Sub:Select()
                for _,s in ipairs(Tab.Subtabs) do
                    s.Page.Visible=false
                    Tween(s.Button,.3,{BackgroundTransparency=1})
                    s.Button.TextColor3=Theme.TextDisabled
                end
                Tab.Current=Sub; page.Visible=true
                Tween(sb,.3,{BackgroundTransparency=0.2}); sb.TextColor3=Theme.Text
                animatePage()
            end
            sb.MouseButton1Click:Connect(function() Sub:Select() end)
            local groupCount=0
            function Sub:AddGroup(gname, gicon, side, height)
                local col=(side=="Right") and Sub.Right or Sub.Left
                local G={}; groupCount+=1
                local holder = New("Frame", {
                    Size=UDim2.fromOffset(241,height or 404), BackgroundTransparency=1,
                    LayoutOrder=groupCount, Parent=col,
                })
                local tx=12
                if gicon then
                    New("ImageLabel", { BackgroundTransparency=1, Image=gicon, ImageColor3=Theme.Text,
                        ImageTransparency=0.5, Size=UDim2.fromOffset(12,12),
                        Position=UDim2.fromOffset(12,2), ScaleType=Enum.ScaleType.Fit, Parent=holder })
                    tx=28
                end
                Label({ Text=gname, TextTransparency=0.5, Size=UDim2.fromOffset(200,16), Position=UDim2.fromOffset(tx,0), Parent=holder })
                local box = New("Frame", {
                    Size=UDim2.new(1,0,1,-20), Position=UDim2.fromOffset(0,20),
                    BackgroundColor3=Theme.GroupBoxBg, BorderSizePixel=0, Parent=holder,
                }, { Corner(6), Stroke() })
                local list = New("ScrollingFrame", {
                    Size=UDim2.new(1,-24,1,-1), Position=UDim2.fromOffset(12,1),
                    BackgroundTransparency=1, BorderSizePixel=0, ScrollBarThickness=0,
                    CanvasSize=UDim2.new(), AutomaticCanvasSize=Enum.AutomaticSize.Y, Parent=box,
                }, {
                    New("UIListLayout", { Padding=UDim.new(0,10), SortOrder=Enum.SortOrder.LayoutOrder }),
                    New("UIPadding", { PaddingTop=UDim.new(0,10), PaddingBottom=UDim.new(0,10) }),
                })
                local n=0
                local function row(h) n+=1; return New("Frame", { Size=UDim2.new(1,0,0,h), BackgroundTransparency=1, LayoutOrder=n, Parent=list }) end
                local function flag(f,v) if f then ApexEngine.Flags[f]=v end end

                function G:AddCheckbox(o)
                    o = type(o)=="string" and {Name=o} or o
                    local state=o.Default or false
                    local r=row(17)
                    local lbl=Label({ Text=o.Name, Size=UDim2.new(1,-40,1,0), TextColor3=state and Theme.Text or Theme.TextDisabled, Parent=r })
                    local sw=New("TextButton", {
                        Size=UDim2.fromOffset(30,17), Position=UDim2.new(1,-30,0,0),
                        BackgroundColor3=Theme.FrameInactive, AutoButtonColor=false, Text="", Parent=r,
                    }, { Corner(10), Stroke() })
                    local knob=New("Frame", {
                        Size=UDim2.fromOffset(14,14), AnchorPoint=Vector2.new(0.5,0.5),
                        Position=UDim2.new(0,8,0.5,0), BackgroundColor3=Theme.TextDisabled, Parent=sw,
                    }, { Corner(7) })
                    local obj={}
                    function obj:Set(v)
                        state=v
                        Tween(sw,.25,{BackgroundColor3=v and Theme.FrameActive or Theme.FrameInactive})
                        Tween(knob,.25,{Position=UDim2.new(0,v and 22 or 8,0.5,0), BackgroundColor3=v and Theme.Accent or Theme.TextDisabled})
                        lbl.TextColor3=v and Theme.Text or Theme.TextDisabled
                        flag(o.Flag,v)
                        if o.Callback then task.spawn(o.Callback,v) end
                    end
                    function obj:Get() return state end
                    sw.MouseButton1Click:Connect(function() obj:Set(not state) end)
                    if state then sw.BackgroundColor3=Theme.FrameActive; knob.Position=UDim2.new(0,22,0.5,0); knob.BackgroundColor3=Theme.Accent end
                    flag(o.Flag,state); return obj
                end

                function G:AddSlider(o)
                    local min,max=o.Min or 0,o.Max or 100
                    local val=math.clamp(o.Default or min,min,max)
                    local suffix=o.Suffix or ""
                    local r=row(16)
                    Label({ Text=o.Name, TextColor3=Theme.TextDisabled, Size=UDim2.new(1,-135,1,0), Parent=r })
                    local bar=New("TextButton", {
                        Size=UDim2.fromOffset(92,4), Position=UDim2.new(1,-130,0,6),
                        BackgroundColor3=Theme.FrameActive, AutoButtonColor=false, Text="", Parent=r,
                    }, { Corner(5) })
                    local fill=New("Frame", { Size=UDim2.new(0,0,1,0), BackgroundColor3=Theme.Accent, BorderSizePixel=0, Parent=bar }, { Corner(5) })
                    local grab=New("Frame", {
                        Size=UDim2.fromOffset(12,12), AnchorPoint=Vector2.new(0.5,0.5), Position=UDim2.new(0,-2,0.5,0),
                        BackgroundColor3=Theme.Accent, Parent=bar,
                    }, { Corner(6) })
                    local vbox=New("Frame", { Size=UDim2.fromOffset(30,17), Position=UDim2.new(1,-30,0,1), BackgroundColor3=Theme.FrameInactive, Parent=r }, { Corner(4), Stroke() })
                    local vt=Label({ Text="", TextSize=12, TextXAlignment=Enum.TextXAlignment.Center, Size=UDim2.fromScale(1,1), Parent=vbox })
                    local obj={}
                    function obj:Set(v,instant)
                        v=math.clamp(v,min,max)
                        if not o.Decimals then v=math.floor(v+0.5) else v=math.floor(v*10^o.Decimals+.5)/10^o.Decimals end
                        val=v
                        local p=(v-min)/(max-min); local t=instant and 0 or .12
                        Tween(fill,t,{Size=UDim2.new(p,0,1,0)}); Tween(grab,t,{Position=UDim2.new(p,-2,0.5,0)})
                        vt.Text=tostring(v)..suffix; flag(o.Flag,v)
                        if o.Callback then task.spawn(o.Callback,v) end
                    end
                    function obj:Get() return val end
                    local sliding=false
                    local function update(x) obj:Set(min+(max-min)*math.clamp((x-bar.AbsolutePosition.X)/bar.AbsoluteSize.X,0,1)) end
                    bar.InputBegan:Connect(function(i)
                        if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then sliding=true; update(i.Position.X) end
                    end)
                    table.insert(_sliders, function(x) if x==nil then sliding=false elseif sliding then update(x) end end)
                    obj:Set(val,true); return obj
                end

                function G:AddDropdown(o)
                    local items=o.Items or {}; local sel=o.Default or items[1]
                    local r=row(20); r.ZIndex=5
                    Label({ Text=o.Name, TextColor3=Theme.TextDisabled, Size=UDim2.new(1,-135,1,0), Parent=r })
                    local box=New("TextButton", {
                        Size=UDim2.fromOffset(130,20), Position=UDim2.new(1,-130,0,0),
                        BackgroundColor3=Theme.FrameInactive, AutoButtonColor=false, Text="", Parent=r,
                    }, { Corner(3), Stroke() })
                    local pv=Label({ Text=tostring(sel or ""), TextColor3=Theme.TextDisabled, ClipsDescendants=true,
                        Size=UDim2.new(1,-24,1,0), Position=UDim2.fromOffset(4,0), Parent=box })
                    Label({ Text="v", TextSize=9, TextXAlignment=Enum.TextXAlignment.Center,
                        Size=UDim2.fromOffset(14,20), Position=UDim2.new(1,-17,0,0), Parent=box })
                    local popup=New("ScrollingFrame", {
                        Visible=false, ZIndex=50, Size=UDim2.fromOffset(130,0),
                        BackgroundColor3=Theme.FrameInactive, BackgroundTransparency=0.1, BorderSizePixel=0,
                        ScrollBarThickness=2, ScrollBarImageColor3=Theme.Accent,
                        CanvasSize=UDim2.new(), AutomaticCanvasSize=Enum.AutomaticSize.Y, Parent=gui,
                    }, { Corner(3), Stroke(), New("UIListLayout", { SortOrder=Enum.SortOrder.LayoutOrder }) })
                    local obj,open={},false
                    local function build()
                        for _,c in ipairs(popup:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
                        for i,it in ipairs(items) do
                            local b=New("TextButton", {
                                Size=UDim2.new(1,0,0,20), BackgroundColor3=Theme.FrameActive,
                                BackgroundTransparency=(it==sel) and 0.3 or 1, AutoButtonColor=false, ZIndex=51,
                                Text="  "..tostring(it), Font=Theme.Font, TextSize=Theme.TextSize,
                                TextColor3=(it==sel) and Theme.Text or Theme.TextDisabled,
                                TextXAlignment=Enum.TextXAlignment.Left, LayoutOrder=i, Parent=popup,
                            })
                            b.MouseEnter:Connect(function() if it~=sel then b.TextColor3=Theme.Text end end)
                            b.MouseLeave:Connect(function() if it~=sel then b.TextColor3=Theme.TextDisabled end end)
                            b.MouseButton1Click:Connect(function() obj:Set(it); obj:Close() end)
                        end
                    end
                    function obj:Close()
                        open=false
                        Tween(popup,.15,{Size=UDim2.fromOffset(130,0)}).Completed:Connect(function() if not open then popup.Visible=false end end)
                    end
                    function obj:Open()
                        open=true; build(); popup.Visible=true
                        Tween(popup,.2,{Size=UDim2.fromOffset(130,math.min(#items,8)*20)})
                        task.defer(function() if not open then return end; local ap=box.AbsolutePosition; popup.Position=UDim2.fromOffset(ap.X,ap.Y+22) end)
                    end
                    function obj:Set(v) sel=v; pv.Text=tostring(v); flag(o.Flag,v); if o.Callback then task.spawn(o.Callback,v) end end
                    function obj:Refresh(newItems) items=newItems; if open then build() end end
                    function obj:Get() return sel end
                    box.MouseEnter:Connect(function() Tween(box,.2,{BackgroundColor3=Theme.FrameInactive:Lerp(Theme.FrameActive,.5)}) end)
                    box.MouseLeave:Connect(function() Tween(box,.2,{BackgroundColor3=Theme.FrameInactive}) end)
                    box.MouseButton1Click:Connect(function() if open then obj:Close() else obj:Open() end end)
                    UserInputService.InputBegan:Connect(function(i)
                        if open and i.UserInputType==Enum.UserInputType.MouseButton1 then
                            local m,p,s=i.Position,popup.AbsolutePosition,popup.AbsoluteSize
                            local b,bs=box.AbsolutePosition,box.AbsoluteSize
                            if not (m.X>=p.X and m.X<=p.X+s.X and m.Y>=p.Y and m.Y<=p.Y+s.Y) and
                               not (m.X>=b.X and m.X<=b.X+bs.X and m.Y>=b.Y and m.Y<=b.Y+bs.Y) then obj:Close() end
                        end
                    end)
                    flag(o.Flag,sel); return obj
                end
                G.AddCombo = G.AddDropdown

                function G:AddColorPicker(o)
                    local h,s,v=(o.Default or Color3.new(1,1,1)):ToHSV()
                    local alpha=o.Alpha or 1
                    local r=row(16)
                    Label({ Text=o.Name, TextColor3=Theme.TextDisabled, Size=UDim2.new(1,-30,1,0), Parent=r })
                    local prev=New("TextButton", {
                        Size=UDim2.fromOffset(16,16), Position=UDim2.new(1,-16,0,0),
                        BackgroundColor3=Color3.fromHSV(h,s,v), AutoButtonColor=false, Text="", Parent=r,
                    }, { Corner(8) })
                    local pop=New("Frame", { Visible=false, ZIndex=60, Size=UDim2.fromOffset(180,214), BackgroundColor3=Theme.FrameInactive, Parent=gui }, { Corner(4), Stroke() })
                    local sv=New("ImageButton", { ZIndex=61, Size=UDim2.fromOffset(164,164), Position=UDim2.fromOffset(8,8), BackgroundColor3=Color3.fromHSV(h,1,1), AutoButtonColor=false, Image="", Parent=pop }, { Corner(4) })
                    New("Frame", { ZIndex=62, Size=UDim2.fromScale(1,1), BackgroundColor3=Color3.new(1,1,1), Parent=sv }, { Corner(4), New("UIGradient", { Transparency=NumberSequence.new(0,1) }) })
                    New("Frame", { ZIndex=63, Size=UDim2.fromScale(1,1), BackgroundColor3=Color3.new(0,0,0), Parent=sv }, { Corner(4), New("UIGradient", { Rotation=90, Transparency=NumberSequence.new(1,0) }) })
                    local svKnob=New("Frame", { ZIndex=64, Size=UDim2.fromOffset(8,8), AnchorPoint=Vector2.new(.5,.5), BackgroundTransparency=1, Parent=sv }, { Corner(4), Stroke(Color3.new(1,1,1),0) })
                    local hue=New("ImageButton", { ZIndex=61, Size=UDim2.fromOffset(164,8), Position=UDim2.fromOffset(8,178), BackgroundColor3=Color3.new(1,1,1), AutoButtonColor=false, Image="", Parent=pop }, { Corner(4), New("UIGradient", { Color=ColorSequence.new({ ColorSequenceKeypoint.new(0,Color3.fromHSV(0,1,1)), ColorSequenceKeypoint.new(1/6,Color3.fromHSV(1/6,1,1)), ColorSequenceKeypoint.new(2/6,Color3.fromHSV(2/6,1,1)), ColorSequenceKeypoint.new(3/6,Color3.fromHSV(3/6,1,1)), ColorSequenceKeypoint.new(4/6,Color3.fromHSV(4/6,1,1)), ColorSequenceKeypoint.new(5/6,Color3.fromHSV(5/6,1,1)), ColorSequenceKeypoint.new(1,Color3.fromHSV(1,1,1)) }) }) })
                    local hueKnob=New("Frame", { ZIndex=62, Size=UDim2.fromOffset(12,12), AnchorPoint=Vector2.new(.5,.5), Position=UDim2.new(h,0,.5,0), BackgroundColor3=Color3.fromHSV(h,1,1), Parent=hue }, { Corner(6) })
                    local abar=New("ImageButton", { ZIndex=61, Size=UDim2.fromOffset(164,8), Position=UDim2.fromOffset(8,196), BackgroundColor3=Color3.fromHSV(h,s,v), AutoButtonColor=false, Image="", Parent=pop }, { Corner(3), New("UIGradient", { Transparency=NumberSequence.new(1,0) }) })
                    local aKnob=New("Frame", { ZIndex=62, Size=UDim2.fromOffset(12,12), AnchorPoint=Vector2.new(.5,.5), Position=UDim2.new(alpha,0,.5,0), BackgroundColor3=Color3.fromHSV(h,s,v), Parent=abar }, { Corner(6) })
                    local obj={}
                    local function refresh()
                        local c=Color3.fromHSV(h,s,v); prev.BackgroundColor3=c; sv.BackgroundColor3=Color3.fromHSV(h,1,1)
                        svKnob.Position=UDim2.fromScale(s,1-v); hueKnob.Position=UDim2.new(h,0,.5,0); hueKnob.BackgroundColor3=Color3.fromHSV(h,1,1)
                        abar.BackgroundColor3=c; aKnob.Position=UDim2.new(alpha,0,.5,0); aKnob.BackgroundColor3=c
                        flag(o.Flag,c); if o.Callback then task.spawn(o.Callback,c,alpha) end
                    end
                    function obj:Set(c,a) h,s,v=c:ToHSV(); alpha=a or alpha; refresh() end
                    function obj:Get() return Color3.fromHSV(h,s,v),alpha end
                    local mode
                    local function drag(pos)
                        if mode=="sv" then s=math.clamp((pos.X-sv.AbsolutePosition.X)/sv.AbsoluteSize.X,0,1); v=1-math.clamp((pos.Y-sv.AbsolutePosition.Y)/sv.AbsoluteSize.Y,0,1)
                        elseif mode=="h" then h=math.clamp((pos.X-hue.AbsolutePosition.X)/hue.AbsoluteSize.X,0,0.999)
                        elseif mode=="a" then alpha=math.clamp((pos.X-abar.AbsolutePosition.X)/abar.AbsoluteSize.X,0,1) end
                        refresh()
                    end
                    for el,m in pairs({[sv]="sv",[hue]="h",[abar]="a"}) do
                        el.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then mode=m; drag(i.Position) end end)
                    end
                    table.insert(_colorModes, function(pos) if pos==nil then mode=nil elseif mode then drag(pos) end end)
                    prev.MouseButton1Click:Connect(function()
                        pop.Visible=not pop.Visible
                        if pop.Visible then task.defer(function() if not pop.Visible then return end; local ap=prev.AbsolutePosition; pop.Position=UDim2.fromOffset(ap.X+24,ap.Y) end) end
                    end)
                    UserInputService.InputBegan:Connect(function(i)
                        if pop.Visible and i.UserInputType==Enum.UserInputType.MouseButton1 then
                            local m,p,sz=i.Position,pop.AbsolutePosition,pop.AbsoluteSize; local b=prev.AbsolutePosition
                            if not (m.X>=p.X and m.X<=p.X+sz.X and m.Y>=p.Y and m.Y<=p.Y+sz.Y) and
                               not (m.X>=b.X and m.X<=b.X+16 and m.Y>=b.Y and m.Y<=b.Y+16) then pop.Visible=false end
                        end
                    end)
                    refresh(); return obj
                end

                function G:AddKeybind(o)
                    local key=o.Default; local r=row(20)
                    -- key is either an EnumItem (KeyCode or UserInputType for mouse buttons)
                    local function keyName(k)
                        if not k then return "None" end
                        if k == Enum.UserInputType.MouseButton2 then return "RMB" end
                        if k == Enum.UserInputType.MouseButton1 then return "LMB" end
                        if k == Enum.UserInputType.MouseButton3 then return "MMB" end
                        return k.Name
                    end
                    Label({ Text=o.Name, TextColor3=Theme.TextDisabled, Size=UDim2.new(1,-75,1,0), Parent=r })
                    local b=New("TextButton", {
                        Size=UDim2.fromOffset(70,20), Position=UDim2.new(1,-70,0,0), BackgroundColor3=Theme.FrameInactive,
                        AutoButtonColor=false, Text=keyName(key), Font=Theme.Font, TextSize=12,
                        TextColor3=Theme.TextDisabled, Parent=r,
                    }, { Corner(3), Stroke() })
                    local listening=false
                    b.MouseButton1Click:Connect(function() listening=true; b.Text="..." end)
                    UserInputService.InputBegan:Connect(function(i,gp)
                        if listening then
                            if i.UserInputType==Enum.UserInputType.Keyboard then
                                listening=false
                                key=(i.KeyCode~=Enum.KeyCode.Escape) and i.KeyCode or nil
                                b.Text=keyName(key); flag(o.Flag,key)
                            elseif i.UserInputType==Enum.UserInputType.MouseButton2
                                or i.UserInputType==Enum.UserInputType.MouseButton3 then
                                listening=false
                                key=i.UserInputType
                                b.Text=keyName(key); flag(o.Flag,key)
                            end
                        elseif not gp and o.Callback then
                            local isKey = typeof(key)=="EnumItem" and key.EnumType==Enum.KeyCode
                            if isKey and i.KeyCode==key then
                                task.spawn(o.Callback,key)
                            end
                        end
                    end)
                    flag(o.Flag,key)
                end

                function G:AddButton(o)
                    o=type(o)=="string" and {Name=o} or o; local r=row(25)
                    local b=New("TextButton", {
                        Size=UDim2.fromScale(1,1), BackgroundColor3=Theme.Button, AutoButtonColor=false,
                        Text=o.Name, Font=Theme.Font, TextSize=Theme.TextSize, TextColor3=Theme.TextDisabled, Parent=r,
                    }, { Corner(4), Stroke() })
                    b.MouseEnter:Connect(function() Tween(b,.15,{BackgroundColor3=Theme.ButtonHovered}); b.TextColor3=Theme.Text end)
                    b.MouseLeave:Connect(function() Tween(b,.15,{BackgroundColor3=Theme.Button}); b.TextColor3=Theme.TextDisabled end)
                    b.MouseButton1Down:Connect(function() Tween(b,.1,{BackgroundColor3=Theme.ButtonActive}) end)
                    b.MouseButton1Up:Connect(function() Tween(b,.1,{BackgroundColor3=Theme.ButtonHovered}) end)
                    b.MouseButton1Click:Connect(function() if o.Callback then task.spawn(o.Callback) end end)
                    return b
                end

                function G:AddSeparator()
                    local r=row(1); r.BackgroundColor3=Theme.Border; r.BackgroundTransparency=0.94; r.BorderSizePixel=0
                end
                function G:AddLabel(text)
                    local r=row(14); return Label({ Text=text, TextColor3=Theme.TextDisabled, Size=UDim2.fromScale(1,1), Parent=r })
                end
                return G
            end
            table.insert(Tab.Subtabs,Sub); layoutSubs()
            if Window.CurrentTab==Tab and not Tab.Current then Sub:Select() end
            return Sub
        end
        function Tab:AddGroup(...) Tab._default=Tab._default or Tab:AddSubtab("General"); return Tab._default:AddGroup(...) end
        table.insert(Window.Tabs,Tab)
        if not Window.CurrentTab then Tab:Select() end
        return Tab
    end

    function Window:Destroy() blur:Destroy(); gui:Destroy(); ApexEngine:Destroy() end
    Window._authed = authed
    return Window
end

-- ============================================================
-- WIDGET REGISTRY (must be before any tab UI)
-- ============================================================
local _widgetRegistry = {}
local function registerWidget(flag, obj) if flag then _widgetRegistry[flag] = obj end end

-- ============================================================
-- ICONS
-- ============================================================
local Icons = {
    crosshairs = "rbxassetid://96677288280405",
    ghost      = "rbxassetid://95400397758754",
    mouse      = "rbxassetid://74350468513068",
    user       = "rbxassetid://97066657594742",
    pallet     = "rbxassetid://83365140694071",
    hammer     = "rbxassetid://118512898552101",
    code       = "rbxassetid://100793810819046",
    save       = "rbxassetid://136566823798983",
    feather    = "rbxassetid://130188814728078",
    crown      = "rbxassetid://73317911385704",
    dagger     = "rbxassetid://133081986539088",
    eye        = "rbxassetid://95400397758754",
    world      = "rbxassetid://83365140694071",
    config     = "rbxassetid://136566823798983",
}

-- ============================================================
-- CREATE WINDOW
-- ============================================================
local Window = ApexEngine:CreateWindow({ Title = "APEX ENGINE", Blur = 12 })

-- ============================================================
-- TABS
-- ============================================================
local CombatTab  = Window:AddTab("Combat",  Icons.crosshairs)
local VisualTab  = Window:AddTab("Visual",  Icons.eye)
local WorldTab   = Window:AddTab("World",   Icons.world)
local PlayerTab  = Window:AddTab("Player",  Icons.user)
local ConfigTab  = Window:AddTab("Configs", Icons.config)

-- ============================================================
-- COMBAT TAB
-- ============================================================
local CombatPage = CombatTab:AddSubtab("Main")

local abG = CombatPage:AddGroup("Aimbot", Icons.mouse, "Left", 404)
registerWidget("ab_enabled",     abG:AddCheckbox({ Name="Enabled",        Default=false, Flag="ab_enabled" }))
abG:AddKeybind({  Name="Aimbot Key",     Default=Enum.KeyCode.E, Flag="ab_key" })
registerWidget("ab_part",        abG:AddDropdown({ Name="Aim Part",       Items={"Head","Torso","Left Arm","Right Arm","Left Leg","Right Leg"}, Default="Head", Flag="ab_part" }))
registerWidget("ab_fov",         abG:AddSlider({   Name="FOV",            Min=10,Max=500,Default=80,Suffix="px",Flag="ab_fov" }))
registerWidget("ab_maxdist",     abG:AddSlider({   Name="Max Distance",   Min=50,Max=2000,Default=1000,Suffix="m",Flag="ab_maxdist" }))
registerWidget("ab_predict",     abG:AddCheckbox({ Name="Prediction",     Default=true,  Flag="ab_predict" }))
registerWidget("ab_smooth",      abG:AddSlider({   Name="Smoothness",     Min=1, Max=50, Default=10, Flag="ab_smooth" }))
abG:AddSeparator()
registerWidget("sa_enabled",     abG:AddCheckbox({ Name="Silent Aim",     Default=false, Flag="sa_enabled" }))
registerWidget("sa_part",        abG:AddDropdown({ Name="SA Part",        Items={"Head","Torso","Left Arm","Right Arm","Left Leg","Right Leg"}, Default="Head", Flag="sa_part" }))
registerWidget("sa_fov",         abG:AddSlider({   Name="SA FOV",         Min=10,Max=999,Default=999,Suffix="px",Flag="sa_fov" }))
registerWidget("sa_fov_show",    abG:AddCheckbox({ Name="Show SA FOV",    Default=true,  Flag="sa_fov_show" }))
registerWidget("sa_predict",     abG:AddCheckbox({ Name="SA Prediction",  Default=true,  Flag="sa_predict" }))
registerWidget("sa_vischeck",    abG:AddCheckbox({ Name="SA Vis Check",    Default=true,  Flag="sa_vischeck" }))
registerWidget("sa_bulletspeed", abG:AddSlider({   Name="Bullet Speed",   Min=200,Max=5000,Default=2000,Suffix=" sps",Flag="sa_bulletspeed" }))
registerWidget("ab_lag_comp",  abG:AddSlider({   Name="AB Lag Comp",   Min=0,   Max=250,  Default=50,   Suffix="ms",  Flag="ab_lag_comp" }))
registerWidget("sa_lag_comp",  abG:AddSlider({   Name="SA Lag Comp",   Min=0,   Max=250,  Default=50,   Suffix="ms",  Flag="sa_lag_comp" }))
registerWidget("sa_lead_accel",abG:AddCheckbox({ Name="Lead Accel",     Default=true, Flag="sa_lead_accel" }))

local miscG = CombatPage:AddGroup("Misc", Icons.feather, "Right", 560)
registerWidget("no_recoil",      miscG:AddCheckbox({ Name="No Recoil",      Default=false, Flag="no_recoil" }))
registerWidget("no_spread",      miscG:AddCheckbox({ Name="No Spread",       Default=false, Flag="no_spread" }))
registerWidget("always_headshot",miscG:AddCheckbox({ Name="Always Headshot", Default=false, Flag="always_headshot" }))
registerWidget("instant_bullet", miscG:AddCheckbox({ Name="Instant Bullet",  Default=false, Flag="instant_bullet" }))
miscG:AddSeparator()
registerWidget("fr_enabled",     miscG:AddCheckbox({ Name="Fire Rate Changer", Default=false, Flag="fr_enabled" }))
registerWidget("fr_rpm",         miscG:AddSlider({   Name="Fire Rate",        Min=250, Max=1500, Default=600, Suffix=" RPM", Flag="fr_rpm" }))
miscG:AddSeparator()
registerWidget("tb_enabled",     miscG:AddCheckbox({ Name="Triggerbot",      Default=false, Flag="tb_enabled" }))
miscG:AddKeybind({  Name="Triggerbot Key",  Default=Enum.KeyCode.CapsLock, Flag="tb_key" })
registerWidget("tb_fov",         miscG:AddSlider({   Name="Trigger FOV",     Min=1, Max=60, Default=15, Suffix="px", Flag="tb_fov" }))
registerWidget("tb_delay",       miscG:AddSlider({   Name="Reaction Delay",  Min=0, Max=500, Default=50, Suffix="ms", Flag="tb_delay" }))
registerWidget("tb_maxdist",     miscG:AddSlider({   Name="TB Max Distance", Min=50, Max=2000, Default=850, Suffix="m", Flag="tb_maxdist" }))

-- ============================================================
-- VISUAL TAB
-- ============================================================
local VisualPage = VisualTab:AddSubtab("ESP")

local espG = VisualPage:AddGroup("ESP", Icons.eye, "Left", 340)
registerWidget("esp_enabled",   espG:AddCheckbox({ Name="Enabled",        Default=false, Flag="esp_enabled" }))
espG:AddSeparator()
registerWidget("esp_box",       espG:AddCheckbox({ Name="Box",            Default=true,  Flag="esp_box" }))
registerWidget("esp_box_col",   espG:AddColorPicker({ Name="Box Color",   Default=Color3.fromRGB(255,255,255), Flag="esp_box_col" }))
espG:AddSeparator()
registerWidget("esp_name",      espG:AddCheckbox({ Name="Name",           Default=true,  Flag="esp_name" }))
registerWidget("esp_name_col",  espG:AddColorPicker({ Name="Name Color",  Default=Color3.fromRGB(255,255,255), Flag="esp_name_col" }))
espG:AddSeparator()
registerWidget("esp_health",    espG:AddCheckbox({ Name="Health Bar",     Default=true,  Flag="esp_health" }))
registerWidget("esp_health_col",espG:AddColorPicker({ Name="Health Color",Default=Color3.fromRGB(80,255,120),  Flag="esp_health_col" }))
espG:AddSeparator()
registerWidget("esp_dist",      espG:AddCheckbox({ Name="Distance",       Default=false, Flag="esp_dist" }))
registerWidget("esp_maxdist",   espG:AddSlider({   Name="Max Distance",   Min=50,Max=5000,Default=1500,Suffix="m",Flag="esp_maxdist" }))
registerWidget("esp_textsize",  espG:AddSlider({   Name="Text Size",      Min=8,Max=24,Default=13,Flag="esp_textsize" }))

local tcG = VisualPage:AddGroup("Team Check", Icons.crown, "Left", 80)
registerWidget("tc_enabled", tcG:AddCheckbox({ Name="Team Check", Default=true, Flag="tc_enabled" }))
tcG:AddLabel("Skip clan teammates in all features")

local espR = VisualPage:AddGroup("Extra", Icons.ghost, "Right", 340)
registerWidget("esp_chams",       espR:AddCheckbox({ Name="Highlight",      Default=false, Flag="esp_chams" }))
registerWidget("esp_fill_col",    espR:AddColorPicker({ Name="Fill Color",  Default=Color3.fromRGB(255,60,90),   Flag="esp_fill_col" }))
registerWidget("esp_fill_opacity",espR:AddSlider({   Name="Fill Opacity",   Min=0,Max=100,Default=50,Suffix="%", Flag="esp_fill_opacity" }))
registerWidget("esp_outline_col", espR:AddColorPicker({ Name="Outline Color",Default=Color3.fromRGB(255,255,255),Flag="esp_outline_col" }))
espR:AddSeparator()
registerWidget("crosshair_enabled",espR:AddCheckbox({ Name="Crosshair",      Default=false, Flag="crosshair_enabled" }))
registerWidget("crosshair_col",    espR:AddColorPicker({ Name="CH Color",    Default=Color3.fromRGB(255,255,255), Flag="crosshair_col" }))
registerWidget("crosshair_gap",    espR:AddSlider({   Name="CH Gap",         Min=1,Max=20,Default=4,Flag="crosshair_gap" }))
registerWidget("crosshair_size",   espR:AddSlider({   Name="CH Size",        Min=2,Max=30,Default=8,Flag="crosshair_size" }))
registerWidget("crosshair_thick",  espR:AddSlider({   Name="CH Thickness",   Min=1,Max=5,Default=1,Flag="crosshair_thick" }))

-- ============================================================
-- WORLD ESP TAB (extra subtab on Visual)
-- ============================================================
local WorldESPPage = VisualTab:AddSubtab("World")

local wespLeft = WorldESPPage:AddGroup("Resources", Icons.world, "Left", 380)
wespLeft:AddCheckbox({ Name="Harvestables",  Default=false, Flag="wesp_harv" })
wespLeft:AddCheckbox({ Name="Ore / Stone",   Default=false, Flag="wesp_ore" })
wespLeft:AddSeparator()
wespLeft:AddCheckbox({ Name="Sleepers",      Default=false, Flag="wesp_sleepers" })
wespLeft:AddSeparator()
wespLeft:AddCheckbox({ Name="Placed C4",     Default=false, Flag="wesp_c4" })
wespLeft:AddCheckbox({ Name="C4 Alert",      Default=false, Flag="wesp_c4_alert" })
wespLeft:AddSeparator()
wespLeft:AddCheckbox({ Name="Rockets",       Default=false, Flag="wesp_rockets" })
wespLeft:AddCheckbox({ Name="Rocket Timer",  Default=true,  Flag="wesp_rocket_timer" })
wespLeft:AddSeparator()
wespLeft:AddSlider({   Name="Max Distance",  Min=50,Max=3000,Default=1000,Suffix="m",Flag="wesp_maxdist" })

local wespRight = WorldESPPage:AddGroup("Deployables", Icons.hammer, "Right", 300)
wespRight:AddCheckbox({ Name="Turrets",       Default=false, Flag="wesp_turrets" })
wespRight:AddCheckbox({ Name="Storage Boxes", Default=false, Flag="wesp_storage" })
wespRight:AddCheckbox({ Name="Sleeping Bags", Default=false, Flag="wesp_beds" })
wespRight:AddCheckbox({ Name="Barricades",    Default=false, Flag="wesp_barricades" })
wespRight:AddCheckbox({ Name="Other",         Default=false, Flag="wesp_other" })

-- ============================================================
-- WORLD TAB
-- ============================================================
local WorldPage = WorldTab:AddSubtab("Environment")

local lightG = WorldPage:AddGroup("Lighting", Icons.pallet, "Left", 320)
registerWidget("w_fullbright",  lightG:AddCheckbox({ Name="Full Bright",    Default=false, Flag="w_fullbright" }))
lightG:AddKeybind({  Name="Full Bright Key", Default=nil, Flag="w_fullbright_key" })
registerWidget("w_nofog",       lightG:AddCheckbox({ Name="No Fog",         Default=false, Flag="w_nofog" }))
registerWidget("w_noshadows",   lightG:AddCheckbox({ Name="No Shadows",     Default=false, Flag="w_noshadows" }))
lightG:AddSeparator()
registerWidget("w_ambient",     lightG:AddCheckbox({ Name="Custom Ambient", Default=false, Flag="w_ambient" }))
registerWidget("w_ambient_col", lightG:AddColorPicker({ Name="Ambient Color",Default=Color3.fromRGB(120,120,160), Flag="w_ambient_col" }))
registerWidget("w_bright",      lightG:AddSlider({   Name="Brightness",     Min=0,Max=10,Default=2,Decimals=1,Flag="w_bright" }))
lightG:AddSeparator()
registerWidget("w_forcetime",   lightG:AddCheckbox({ Name="Force Time",     Default=false, Flag="w_forcetime" }))
registerWidget("w_time",        lightG:AddSlider({   Name="Time of Day",    Min=0,Max=24,Default=14,Suffix="h",Flag="w_time" }))

local envG = WorldPage:AddGroup("Environment", Icons.world, "Right", 300)
registerWidget("w_notrees",     envG:AddCheckbox({ Name="No Leaves",        Default=false, Flag="w_notrees" }))
registerWidget("w_nograss",     envG:AddCheckbox({ Name="No Grass",         Default=false, Flag="w_nograss" }))
envG:AddSeparator()
registerWidget("w_bloom",       envG:AddCheckbox({ Name="Bloom",            Default=false, Flag="w_bloom" }))
registerWidget("w_bloom_int",   envG:AddSlider({   Name="Bloom Intensity",  Min=0,Max=100,Default=40,Suffix="%",Flag="w_bloom_int" }))
envG:AddSeparator()
registerWidget("w_fovchanger",  envG:AddCheckbox({ Name="FOV Changer",      Default=false, Flag="w_fovchanger" }))
registerWidget("w_customfov",   envG:AddSlider({   Name="Custom FOV",       Min=30,Max=120,Default=70,Flag="w_customfov" }))

-- ============================================================
-- PLAYER TAB
-- ============================================================
local PlayerPage = PlayerTab:AddSubtab("Movement")

local moveG = PlayerPage:AddGroup("Movement", Icons.user, "Left", 220)
registerWidget("m_omnisprint",       moveG:AddCheckbox({ Name="Omni Sprint",     Default=false, Flag="m_omnisprint" }))
registerWidget("m_omnisprint_bonus", moveG:AddSlider({   Name="Sprint Speed",    Min=0, Max=30, Default=0, Flag="m_omnisprint_bonus" }))
moveG:AddSeparator()
registerWidget("m_fly",              moveG:AddCheckbox({ Name="Fly",             Default=false, Flag="m_fly" }))
registerWidget("m_flyspeed",         moveG:AddSlider({   Name="Fly Speed",       Min=1,Max=100,Default=20,Flag="m_flyspeed" }))
moveG:AddSeparator()
registerWidget("m_spectate",         moveG:AddCheckbox({ Name="Spectate",        Default=false, Flag="m_spectate" }))
moveG:AddButton({   Name="Set Spectate Target", Callback=function()
    local pg = GetParentGui()
    local ov = New("ScreenGui",{Name="ApexSpecPrompt",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling,IgnoreGuiInset=true,DisplayOrder=9999,Parent=pg})
    New("Frame",{Size=UDim2.fromScale(1,1),BackgroundColor3=Color3.new(0,0,0),BackgroundTransparency=0.55,BorderSizePixel=0,Parent=ov})
    local bx=New("Frame",{AnchorPoint=Vector2.new(0.5,0.5),Position=UDim2.fromScale(0.5,0.5),Size=UDim2.fromOffset(300,90),BackgroundColor3=Theme.WindowBg,BorderSizePixel=0,Parent=ov},{Corner(10),Stroke()})
    Label({Text="Spectate target username:",Font=Theme.FontBold,TextSize=12,Size=UDim2.new(1,-20,0,18),Position=UDim2.fromOffset(10,8),Parent=bx})
    local tb=New("TextBox",{BackgroundColor3=Theme.FrameInactive,BorderSizePixel=0,ClearTextOnFocus=false,Font=Theme.Font,TextSize=12,PlaceholderText="username...",PlaceholderColor3=Theme.TextDisabled,Text=ApexEngine.Flags["m_spectate_target"] or "",TextColor3=Theme.Text,Size=UDim2.new(1,-20,0,28),Position=UDim2.fromOffset(10,30),Parent=bx},{Corner(6),Stroke(Theme.Border,0.6)})
    New("UIPadding",{PaddingLeft=UDim.new(0,8),Parent=tb})
    local ok=New("TextButton",{BackgroundColor3=Theme.Accent,AutoButtonColor=false,Text="Set",Font=Theme.FontBold,TextSize=12,TextColor3=Color3.fromRGB(8,8,8),Size=UDim2.new(0.48,-5,0,24),Position=UDim2.fromOffset(10,62),Parent=bx},{Corner(6)})
    local cl=New("TextButton",{BackgroundColor3=Theme.Button,AutoButtonColor=false,Text="Cancel",Font=Theme.Font,TextSize=12,TextColor3=Theme.TextDisabled,Size=UDim2.new(0.48,-5,0,24),Position=UDim2.new(0.52,0,0,62),Parent=bx},{Corner(6)})
    ok.MouseButton1Click:Connect(function() ApexEngine.Flags["m_spectate_target"]=tb.Text:match("^%s*(.-)%s*$"); ov:Destroy() end)
    cl.MouseButton1Click:Connect(function() ov:Destroy() end)
    tb.FocusLost:Connect(function(e) if e then ApexEngine.Flags["m_spectate_target"]=tb.Text:match("^%s*(.-)%s*$"); ov:Destroy() end end)
    task.defer(function() tb:CaptureFocus() end)
end })

local miscPG = PlayerPage:AddGroup("Misc", Icons.hammer, "Right", 300)
registerWidget("m_freecam",       miscPG:AddCheckbox({ Name="Free Cam",       Default=false, Flag="m_freecam" }))
miscPG:AddKeybind({  Name="Free Cam Key",   Default=Enum.KeyCode.V, Flag="m_freecam_key", Callback=function()
    ApexEngine.Flags["m_freecam"] = not ApexEngine.Flags["m_freecam"]
end })
registerWidget("m_freecam_speed", miscPG:AddSlider({   Name="Cam Speed",      Min=10, Max=200, Default=50, Flag="m_freecam_speed" }))
miscPG:AddSeparator()
registerWidget("m_noclip",        miscPG:AddCheckbox({ Name="No Clip",        Default=false, Flag="m_noclip" }))
miscPG:AddLabel("NoClip: walk through walls")
miscPG:AddSeparator()
registerWidget("m_xray",          miscPG:AddCheckbox({ Name="X-Ray",          Default=false, Flag="m_xray" }))
miscPG:AddKeybind({  Name="X-Ray Key",       Default=nil, Flag="m_xray_key" })
registerWidget("m_xray_trans",    miscPG:AddSlider({   Name="X-Ray Trans",    Min=10, Max=98, Default=85, Suffix="%", Flag="m_xray_trans" }))
miscPG:AddSeparator()
registerWidget("m_zoom",          miscPG:AddCheckbox({ Name="Zoom",           Default=false, Flag="m_zoom" }))
miscPG:AddKeybind({  Name="Zoom Key",       Default=Enum.KeyCode.Z, Flag="m_zoom_key",
    Callback=function() ApexEngine.Flags["m_zoom"] = not ApexEngine.Flags["m_zoom"] end })
registerWidget("m_zoom_fov",      miscPG:AddSlider({   Name="Zoom FOV",       Min=5, Max=60, Default=20, Flag="m_zoom_fov" }))

local vmPage = PlayerTab:AddSubtab("ViewModel")
local vmG = vmPage:AddGroup("ViewModel Changer", Icons.dagger, "Left", 260)
registerWidget("vm_enabled",  vmG:AddCheckbox({ Name="Enabled", Default=false, Flag="vm_enabled" }))
registerWidget("vm_material", vmG:AddDropdown({ Name="Material", Flag="vm_material", Default="Forcefield", Items={
    "Forcefield","Neon","Glass","SmoothPlastic","Metal","DiamondPlate",
    "Granite","Marble","Brick","Wood","WoodPlanks","Cobblestone",
    "CorrodedMetal","Ice","Fabric","Sand","Sandstone","Slate",
    "Concrete","Foil","Pebble","Rock","Grass","LeafyGrass",
} }))
registerWidget("vm_color", vmG:AddDropdown({ Name="Color", Flag="vm_color", Default="Cyan", Items={
    "Cyan","White","Black","Red","Lime","Blue","Yellow","Magenta",
    "Orange","Pink","Purple","Teal","Gold","Silver","Hot Pink",
    "Electric Blue","Bright Red","Bright Green","Bright Blue",
    "Dark Red","Dark Green","Dark Blue","Coral","Lavender",
} }))
registerWidget("vm_transparency", vmG:AddSlider({ Name="Transparency", Min=0, Max=95, Default=0, Suffix="%", Flag="vm_transparency" }))

local vmInfoG = vmPage:AddGroup("Info", Icons.code, "Right", 200)
vmInfoG:AddLabel("Applies to all VM parts")
vmInfoG:AddLabel("Left Arm + Right Arm + Tool")
vmInfoG:AddSeparator()
vmInfoG:AddLabel("Forcefield = glowing effect")
vmInfoG:AddLabel("Neon = bright glow")
vmInfoG:AddLabel("Glass = transparent look")

-- ============================================================
-- CONFIG TAB
-- ============================================================
local CFG_FOLDER = "ApexEngine/configs"
if isfolder and not isfolder(CFG_FOLDER) then pcall(function() makefolder(CFG_FOLDER) end) end

local function listConfigs()
    local list={}
    if listfiles then pcall(function() for _,f in ipairs(listfiles(CFG_FOLDER)) do local n=f:match("([^/\\]+)%.json$"); if n then list[#list+1]=n end end end) end
    if #list==0 then list={"default"} end
    return list
end
local function saveConfig(name)
    if not name or name=="" then return end
    local data={}
    for k,v in pairs(ApexEngine.Flags) do
        local t=type(v)
        if t=="boolean" or t=="number" or t=="string" then data[k]=v
        elseif t=="userdata" then
            if typeof(v)=="Color3" then data[k]={__type="Color3",r=v.R,g=v.G,b=v.B}
            elseif typeof(v)=="EnumItem" then data[k]={__type="EnumItem",enum=tostring(v.EnumType),value=v.Name} end
        end
    end
    pcall(function() writefile(CFG_FOLDER.."/"..name..".json", game:GetService("HttpService"):JSONEncode(data)) end)
end
local function loadConfig(name)
    if not name or name=="" then return end
    local raw = (isfile and isfile(CFG_FOLDER.."/"..name..".json")) and readfile(CFG_FOLDER.."/"..name..".json") or nil
    if not raw then return end
    local ok,data=pcall(function() return game:GetService("HttpService"):JSONDecode(raw) end)
    if not ok or not data then return end
    for k,v in pairs(data) do
        if type(v)=="table" then
            if v.__type=="Color3" then ApexEngine.Flags[k]=Color3.new(v.r,v.g,v.b)
            elseif v.__type=="EnumItem" then pcall(function() ApexEngine.Flags[k]=Enum[v.enum][v.value] end) end
        else ApexEngine.Flags[k]=v end
    end
    -- Sync UI widgets to loaded flag values
    for k, obj in pairs(_widgetRegistry) do
        if ApexEngine.Flags[k] ~= nil then
            pcall(function() obj:Set(ApexEngine.Flags[k]) end)
        end
    end
end

local ConfigPage = ConfigTab:AddSubtab("Configs")
local cfgLeft = ConfigPage:AddGroup("Configs", Icons.save, "Left", 240)
local cfgDrop = cfgLeft:AddDropdown({ Name="Config", Items=listConfigs(), Flag="cfg_sel" })

cfgLeft:AddButton({ Name="Save (overwrite)", Callback=function()
    local name=ApexEngine.Flags["cfg_sel"]; if not name or name=="" then return end
    saveConfig(name); cfgDrop:Refresh(listConfigs()); cfgDrop:Set(name)
end })
cfgLeft:AddButton({ Name="Save as 'new'", Callback=function()
    local name="new"
    saveConfig(name); cfgDrop:Refresh(listConfigs()); cfgDrop:Set(name)
end })
cfgLeft:AddButton({ Name="Load", Callback=function()
    local name=ApexEngine.Flags["cfg_sel"]; if not name or name=="" then return end; loadConfig(name)
end })
cfgLeft:AddButton({ Name="Delete", Callback=function()
    local name=ApexEngine.Flags["cfg_sel"]; if not name or name=="" then return end
    pcall(function() delfile(CFG_FOLDER.."/"..name..".json") end); cfgDrop:Refresh(listConfigs())
end })

local cfgRight = ConfigPage:AddGroup("Interface", Icons.hammer, "Right", 210)
cfgRight:AddKeybind({ Name="Hide UI Key", Default=Enum.KeyCode.RightShift, Flag="hide_key", Callback=function(key)
    ApexEngine.ToggleKey = key
end })
cfgRight:AddCheckbox({ Name="Watermark", Default=true, Flag="m_watermark" })
cfgRight:AddCheckbox({ Name="Auto Load", Default=false, Flag="cfg_autoload" })
cfgRight:AddSeparator()
cfgRight:AddButton({ Name="Unload Script", Callback=function()
    -- Restore world state BEFORE disconnecting connections
    pcall(function()
        Lighting.Brightness      = _origBrightness
        Lighting.Ambient         = _origAmbient
        Lighting.OutdoorAmbient  = _origOutdoor
        Lighting.FogEnd          = _origFogEnd
        Lighting.FogStart        = _origFogStart
        Lighting.GlobalShadows   = _origGlobalShadows
        Lighting.ClockTime       = _origClockTime
    end)
    -- Restore grass
    pcall(function()
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then terrain.Decoration = true end
    end)
    -- Restore leaves
    pcall(function()
        for _, entry in ipairs(_hiddenTrees) do
            pcall(function() entry[1].Parent = entry[2] end)
        end
        table.clear(_hiddenTrees)
    end)
    -- Clean up all runtime connections
    for _, c in ipairs(_runtimeConnections) do pcall(function() c:Disconnect() end) end
    table.clear(_runtimeConnections)
    -- Destroy GUIs
    pcall(function() Window:Destroy() end)
    pcall(function()
        for _, gui in ipairs({ "ApexWatermark", "ApexESP", "ApexFOV", "ApexEngineUI",
            "ApexKeybinds", "ApexNotices", "ApexCrosshair", "ApexSnapline",
            "ApexWorldESP", "ApexC4ESP", "ApexBulletTracers" }) do
            local g = GetParentGui():FindFirstChild(gui)
            if g then g:Destroy() end
        end
    end)
    -- Remove blur
    pcall(function()
        local b = game:GetService("Lighting"):FindFirstChild("ApexEngineBlur")
        if b then b:Destroy() end
    end)
    -- Restore camera
    pcall(function()
        local cam = workspace.CurrentCamera
        cam.CameraType = Enum.CameraType.Custom
        cam.FieldOfView = 70
        game:GetService("UserInputService").MouseBehavior = Enum.MouseBehavior.Default
    end)
    getgenv().apexengine_loaded = nil
end })

-- ============================================================
-- KEYBIND LIST (bottom-left HUD)
-- ============================================================
do
    local kbGui = Instance.new("ScreenGui")
    kbGui.Name = "ApexKeybinds"
    kbGui.ResetOnSpawn = false
    kbGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    kbGui.IgnoreGuiInset = true
    kbGui.Parent = GetParentGui()

    local kbFrame = New("Frame", {
        AnchorPoint = Vector2.new(0, 0.5),
        Position    = UDim2.new(0, 8, 0.55, 0),
        Size        = UDim2.fromOffset(160, 20),  -- auto-grows via list
        BackgroundColor3 = Color3.fromRGB(4, 4, 6),
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        Parent = kbGui,
    }, { Corner(6), Stroke(Color3.fromRGB(80,80,90), 0.55) })

    -- Title bar
    local kbTitle = New("Frame", {
        Size = UDim2.new(1, 0, 0, 20),
        BackgroundColor3 = Color3.fromRGB(8, 8, 12),
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        Parent = kbFrame,
    }, { Corner(6) })
    -- bottom fill to square off the title bar bottom corners
    New("Frame", { Size=UDim2.new(1,0,0,6), Position=UDim2.new(0,0,1,-6),
        BackgroundColor3=Color3.fromRGB(8,8,12), BackgroundTransparency=0.2,
        BorderSizePixel=0, Parent=kbTitle })
    New("Frame", { BackgroundColor3=Color3.fromRGB(80,80,90), BackgroundTransparency=0.55,
        BorderSizePixel=0, Size=UDim2.new(1,0,0,1), Position=UDim2.new(0,0,1,-1), Parent=kbTitle })
    Label({ Text="Keybinds", Font=Theme.FontBold, TextSize=11,
        TextColor3=Color3.fromRGB(160,160,170), TextXAlignment=Enum.TextXAlignment.Center,
        Size=UDim2.fromScale(1,1), Parent=kbTitle })

    -- Scrollable list below title
    local kbList = New("Frame", {
        Position = UDim2.fromOffset(0, 20),
        Size = UDim2.new(1, 0, 1, -20),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = kbFrame,
    }, {
        New("UIListLayout", { Padding=UDim.new(0,0), SortOrder=Enum.SortOrder.LayoutOrder }),
        New("UIPadding", { PaddingTop=UDim.new(0,4), PaddingBottom=UDim.new(0,4),
            PaddingLeft=UDim.new(0,6), PaddingRight=UDim.new(0,6) }),
    })

    -- kbFrame height = title + list content; anchor bottom-left so it grows upward
    kbFrame.AutomaticSize = Enum.AutomaticSize.Y

    -- Each entry: { flag, label, keyFlag (optional) }
    -- keyFlag = nil means the key is fixed/display-only
    local KB_ENTRIES = {
        { flag="ab_enabled",         label="Aimbot",        keyFlag="ab_key" },
        { flag="sa_enabled",         label="Silent Aim",    keyFlag=nil },
        { flag="tb_enabled",         label="Triggerbot",    keyFlag="tb_key" },
        { flag="esp_enabled",        label="ESP",           keyFlag=nil },
        { flag="no_recoil",          label="No Recoil",     keyFlag=nil },
        { flag="no_spread",          label="No Spread",     keyFlag=nil },
        { flag="always_headshot",    label="Always HS",     keyFlag=nil },
        { flag="instant_bullet",     label="Instant Bullet",keyFlag=nil },
        { flag="fr_enabled",         label="Fire Rate",     keyFlag=nil },
        { flag="m_fly",              label="Fly",           keyFlag=nil },
        { flag="m_noclip",           label="No Clip",       keyFlag=nil },
        { flag="m_freecam",          label="Free Cam",      keyFlag="m_freecam_key" },
        { flag="m_xray",             label="X-Ray",         keyFlag=nil },
        { flag="m_omnisprint",       label="Omni Sprint",   keyFlag=nil },
        { flag="crosshair_enabled",  label="Crosshair",     keyFlag=nil },
        { flag="esp_chams",          label="Highlight",     keyFlag=nil },
        { flag="w_fullbright",       label="Full Bright",   keyFlag=nil },
        { flag="w_nofog",            label="No Fog",        keyFlag=nil },
        { flag="w_notrees",          label="No Leaves",     keyFlag=nil },
    }

    -- Build row frames (hidden by default, shown when flag is true)
    local _kbRows = {}
    for i, entry in ipairs(KB_ENTRIES) do
        local row = New("Frame", {
            Size = UDim2.new(1, 0, 0, 16),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            LayoutOrder = i,
            Visible = false,
            Parent = kbList,
        })
        -- colored dot
        local dot = New("Frame", {
            Size = UDim2.fromOffset(5, 5),
            Position = UDim2.fromOffset(0, 5),
            BackgroundColor3 = Color3.fromRGB(100, 100, 110),
            BorderSizePixel = 0,
            Parent = row,
        }, { Corner(3) })
        -- feature name
        local nameLbl = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(10, 0),
            Size = UDim2.new(1, -50, 1, 0),
            Font = Theme.Font,
            FontFace = Theme.Font,
            TextSize = 11,
            TextColor3 = Color3.fromRGB(120, 120, 130),
            TextXAlignment = Enum.TextXAlignment.Left,
            Text = entry.label,
            Parent = row,
        })
        -- key badge
        local keyLbl = New("TextLabel", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(44, 14),
            Font = Theme.Font,
            FontFace = Theme.Font,
            TextSize = 10,
            TextColor3 = Color3.fromRGB(100, 100, 110),
            TextXAlignment = Enum.TextXAlignment.Right,
            Text = "",
            Parent = row,
        })
        _kbRows[i] = { row=row, dot=dot, nameLbl=nameLbl, keyLbl=keyLbl, entry=entry }
    end

    local function keyShortName(k)
        if not k then return "" end
        if k == Enum.UserInputType.MouseButton2 then return "RMB" end
        if k == Enum.UserInputType.MouseButton1 then return "LMB" end
        if k == Enum.UserInputType.MouseButton3 then return "MMB" end
        local n = k.Name
        -- shorten common names
        if n:sub(1,7)=="LeftAlt" then return "LAlt" end
        if n:sub(1,8)=="RightAlt" then return "RAlt" end
        if n:sub(1,9)=="CapsLock" then return "Caps" end
        if #n > 6 then return n:sub(1,6) end
        return n
    end

    local COL_ACTIVE   = Color3.fromRGB(220, 220, 230)
    local COL_INACTIVE = Color3.fromRGB(100, 100, 110)
    local COL_DOT_ON   = Color3.fromRGB(100, 200, 120)
    local COL_DOT_OFF  = Color3.fromRGB(80, 80, 90)

    trackConnection(RunService.Heartbeat:Connect(function()
        local flags = ApexEngine.Flags
        local anyActive = false
        for _, r in ipairs(_kbRows) do
            local active = flags[r.entry.flag] == true
            r.row.Visible = true  -- always show all rows
            if active then
                anyActive = true
                r.dot.BackgroundColor3 = COL_DOT_ON
                r.nameLbl.TextColor3   = COL_ACTIVE
                r.keyLbl.TextColor3    = COL_ACTIVE
            else
                r.dot.BackgroundColor3 = COL_DOT_OFF
                r.nameLbl.TextColor3   = COL_INACTIVE
                r.keyLbl.TextColor3    = COL_INACTIVE
            end
            -- update key label
            if r.entry.keyFlag then
                r.keyLbl.Text = keyShortName(flags[r.entry.keyFlag])
            end
        end
        -- panel glow when any feature active
        local stroke = kbFrame:FindFirstChildWhichIsA("UIStroke")
        if stroke then
            if anyActive then
                Tween(stroke, 0.3, { Color=Color3.fromRGB(200,200,215), Transparency=0.15 })
            else
                Tween(stroke, 0.3, { Color=Color3.fromRGB(80,80,90), Transparency=0.55 })
            end
        end
    end))
end

-- ============================================================
-- NOTICE POPUPS (top-right, toggle-only features)
-- ============================================================
do
    local noticeGui = Instance.new("ScreenGui")
    noticeGui.Name = "ApexNotices"
    noticeGui.ResetOnSpawn = false
    noticeGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
    noticeGui.IgnoreGuiInset = true
    noticeGui.Parent = GetParentGui()

    local noticeStack = New("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position    = UDim2.new(1, -8, 0, 8),
        Size        = UDim2.fromOffset(180, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        AutomaticSize = Enum.AutomaticSize.Y,
        Parent = noticeGui,
    }, { New("UIListLayout", { Padding=UDim.new(0,4), SortOrder=Enum.SortOrder.LayoutOrder,
        HorizontalAlignment=Enum.HorizontalAlignment.Right }) })

    -- Features that fire a notice on toggle (not hold-to-use)
    -- { flag, label, onText, offText }
    local NOTICE_FLAGS = {
        { flag="ab_enabled",        label="Aimbot" },
        { flag="sa_enabled",        label="Silent Aim" },
        { flag="tb_enabled",        label="Triggerbot" },
        { flag="esp_enabled",       label="ESP" },
        { flag="no_recoil",         label="No Recoil" },
        { flag="no_spread",         label="No Spread" },
        { flag="always_headshot",   label="Always Headshot" },
        { flag="instant_bullet",    label="Instant Bullet" },
        { flag="fr_enabled",        label="Fire Rate Changer" },
        { flag="m_fly",             label="Fly" },
        { flag="m_noclip",          label="No Clip" },
        { flag="m_xray",            label="X-Ray" },
        { flag="m_omnisprint",      label="Omni Sprint" },
        { flag="crosshair_enabled", label="Crosshair" },
        { flag="esp_chams",         label="Highlight" },
        { flag="w_fullbright",      label="Full Bright" },
        { flag="w_nofog",           label="No Fog" },
        { flag="w_noshadows",       label="No Shadows" },
        { flag="w_notrees",         label="No Leaves" },
        { flag="w_nograss",         label="No Grass" },
        { flag="w_bloom",           label="Bloom" },
        { flag="w_fovchanger",      label="FOV Changer" },
        { flag="w_forcetime",       label="Force Time" },
        { flag="w_ambient",         label="Custom Ambient" },
        { flag="m_spectate",        label="Spectate" },
        { flag="tc_enabled",        label="Team Check" },
    }

    local _noticePrev = {}
    local _noticeOrder = 0

    local function spawnNotice(text, isOn)
        _noticeOrder += 1
        local col = isOn and Color3.fromRGB(80,220,120) or Color3.fromRGB(220,80,80)
        local card = New("CanvasGroup", {
            Size = UDim2.fromOffset(180, 28),
            BackgroundColor3 = Color3.fromRGB(6, 6, 9),
            BackgroundTransparency = 0,
            GroupTransparency = 1,
            BorderSizePixel = 0,
            LayoutOrder = _noticeOrder,
            Parent = noticeStack,
        }, { Corner(6), Stroke(col, 0.35) })
        -- colored left bar
        New("Frame", {
            Size = UDim2.fromOffset(3, 18),
            Position = UDim2.fromOffset(6, 5),
            BackgroundColor3 = col,
            BorderSizePixel = 0,
            Parent = card,
        }, { Corner(2) })
        -- status dot
        New("Frame", {
            Size = UDim2.fromOffset(6, 6),
            Position = UDim2.fromOffset(14, 11),
            BackgroundColor3 = col,
            BorderSizePixel = 0,
            Parent = card,
        }, { Corner(3) })
        New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(25, 0),
            Size = UDim2.new(1, -60, 1, 0),
            Font = Theme.Font,
            FontFace = Theme.Font,
            TextSize = 11,
            TextColor3 = Color3.fromRGB(210, 210, 220),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Text = text,
            Parent = card,
        })
        New("TextLabel", {
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -8, 0.5, 0),
            Size = UDim2.fromOffset(30, 14),
            Font = Theme.FontBold,
            FontFace = Theme.FontBold,
            TextSize = 10,
            TextColor3 = col,
            TextXAlignment = Enum.TextXAlignment.Right,
            Text = isOn and "ON" or "OFF",
            Parent = card,
        })
        -- fade in
        Tween(card, 0.18, { GroupTransparency = 0 })
        -- hold 2s then fade out and destroy
        task.delay(2, function()
            local tw = Tween(card, 0.3, { GroupTransparency = 1 })
            if tw then tw.Completed:Connect(function() pcall(function() card:Destroy() end) end)
            else task.delay(0.35, function() pcall(function() card:Destroy() end) end) end
        end)
    end

    trackConnection(RunService.Heartbeat:Connect(function()
        local flags = ApexEngine.Flags
        for _, entry in ipairs(NOTICE_FLAGS) do
            local cur = flags[entry.flag] == true
            local prev = _noticePrev[entry.flag]
            if prev ~= nil and cur ~= prev then
                spawnNotice(entry.label, cur)
            end
            _noticePrev[entry.flag] = cur
        end
    end))
end

-- ============================================================
-- WATERMARK + FPS
-- ============================================================
local Camera = workspace.CurrentCamera
local wmGui = Instance.new("ScreenGui", GetParentGui())
wmGui.Name="ApexWatermark"; wmGui.ResetOnSpawn=false; wmGui.ZIndexBehavior=Enum.ZIndexBehavior.Global

local wmFrame = New("Frame", {
    Size=UDim2.fromOffset(300,24), Position=UDim2.fromOffset(8,8),
    BackgroundColor3=Theme.WindowBg, BackgroundTransparency=0.3, BorderSizePixel=0, Parent=wmGui,
}, { Corner(4), Stroke() })
local wmLabel = Label({ Text="APEX ENGINE  |  "..GAME_NAME.."  |  0:00  |  0 fps  |  0 ms",
    Font=Theme.FontBold, TextSize=12, TextColor3=Theme.Accent,
    Size=UDim2.fromScale(1,1), TextXAlignment=Enum.TextXAlignment.Center, Parent=wmFrame })

local _wmStart = os.clock()
local _wmFrames = 0
local _wmFpsSample = _wmStart
trackConnection(RunService.RenderStepped:Connect(function() _wmFrames+=1 end))

local _hbTick = 0
trackConnection(RunService.Heartbeat:Connect(function(dt)
    local flags = ApexEngine.Flags
    _hbTick += dt
    if _hbTick < 0.1 then return end
    _hbTick = 0

    wmFrame.Visible = flags["m_watermark"] ~= false
    if wmFrame.Visible then
        local now = os.clock()
        local elapsed = math.floor(now - _wmStart)
        local h=math.floor(elapsed/3600); local m=math.floor(elapsed%3600/60); local s=elapsed%60
        local timeStr = h>0 and string.format("%d:%02d:%02d",h,m,s) or string.format("%d:%02d",m,s)
        local dur = math.max(now-_wmFpsSample,0.001)
        local fps = math.floor(_wmFrames/dur+0.5)
        local ms  = math.floor(dt*1000+0.5)
        _wmFrames=0; _wmFpsSample=now
        wmLabel.Text = "APEX ENGINE  |  "..GAME_NAME.."  |  "..timeStr.."  |  "..fps.." fps  |  "..ms.." ms"
    end

    -- ── World ────────────────────────────────────────────
    -- Fullbright / ambient
    if flags["w_fullbright"] then
        Lighting.Brightness=10
        Lighting.Ambient=Color3.new(1,1,1)
        Lighting.OutdoorAmbient=Color3.new(1,1,1)
    elseif flags["w_ambient"] then
        local c=flags["w_ambient_col"] or Color3.fromRGB(120,120,160)
        Lighting.Ambient=c; Lighting.OutdoorAmbient=c
        Lighting.Brightness=flags["w_bright"] or 2
    end
    -- No fog
    if flags["w_nofog"] then
        Lighting.FogEnd=9e8; Lighting.FogStart=9e8
    end
    -- No shadows
    Lighting.GlobalShadows = not (flags["w_noshadows"] == true)
    -- Force time
    if flags["w_forcetime"] then
        Lighting.ClockTime = flags["w_time"] or 14
    end
    -- Bloom
    local bloom = Lighting:FindFirstChildOfClass("BloomEffect")
    if bloom then
        bloom.Enabled = flags["w_bloom"] == true
        if bloom.Enabled then bloom.Intensity=(flags["w_bloom_int"] or 40)/100*2 end
    end
    -- No grass
    local terrain = workspace:FindFirstChildOfClass("Terrain")
    if terrain then
        local want = flags["w_nograss"] ~= true
        if terrain.Decoration ~= want then terrain.Decoration = want end
    end

    -- ── Player ───────────────────────────────────────────
    -- (Omni Sprint handled in dedicated block below)
end))

-- ============================================================
-- WORLD: persistent watchers
-- ============================================================
local _origBrightness    = Lighting.Brightness
local _origAmbient       = Lighting.Ambient
local _origOutdoor       = Lighting.OutdoorAmbient
local _origFogEnd        = Lighting.FogEnd
local _origFogStart      = Lighting.FogStart
local _origGlobalShadows = Lighting.GlobalShadows
local _origClockTime     = Lighting.ClockTime
local _hiddenTrees       = {}
do
    -- Restore lighting when features turn off
    local _prevFullbright, _prevAmbient, _prevFog, _prevShadows, _prevTime = false,false,false,false,false
    local _fbKeyWas = false
    trackConnection(RunService.Heartbeat:Connect(function()
        local flags = ApexEngine.Flags
        -- Fullbright restore
        if _prevFullbright and not flags["w_fullbright"] and not flags["w_ambient"] then
            Lighting.Brightness=_origBrightness; Lighting.Ambient=_origAmbient; Lighting.OutdoorAmbient=_origOutdoor
        end
        _prevFullbright = flags["w_fullbright"] == true
        -- Fullbright keybind toggle
        local fbKey = flags["w_fullbright_key"]
        if fbKey and typeof(fbKey)=="EnumItem" and fbKey.EnumType==Enum.KeyCode then
            local held = UserInputService:IsKeyDown(fbKey)
            if held and not _fbKeyWas then
                local w = _widgetRegistry["w_fullbright"]
                if w then w:Set(not flags["w_fullbright"]) end
            end
            _fbKeyWas = held
        end
        -- Ambient restore
        if _prevAmbient and not flags["w_ambient"] and not flags["w_fullbright"] then
            Lighting.Brightness=_origBrightness; Lighting.Ambient=_origAmbient; Lighting.OutdoorAmbient=_origOutdoor
        end
        _prevAmbient = flags["w_ambient"] == true
        -- Fog restore
        if _prevFog and not flags["w_nofog"] then
            Lighting.FogEnd=_origFogEnd; Lighting.FogStart=_origFogStart
        end
        _prevFog = flags["w_nofog"] == true
        -- Shadows restore
        if _prevShadows and not flags["w_noshadows"] then
            Lighting.GlobalShadows=_origGlobalShadows
        end
        _prevShadows = flags["w_noshadows"] == true
        -- Time restore
        if _prevTime and not flags["w_forcetime"] then
            Lighting.ClockTime=_origClockTime
        end
        _prevTime = flags["w_forcetime"] == true
    end))

    -- No grass: also hook terrain.Changed so the game can't re-enable it while flag is on
    do
        local terrain = workspace:FindFirstChildOfClass("Terrain")
        if terrain then
            trackConnection(terrain:GetPropertyChangedSignal("Decoration"):Connect(function()
                if ApexEngine.Flags["w_nograss"] == true and terrain.Decoration == true then
                    terrain.Decoration = false
                end
            end))
        end
    end

    -- No Trees: unparent existing + watch ChildAdded
    local _noTreesConn = nil

    local function hideObj(obj, parent)
        if obj.Parent then
            _hiddenTrees[#_hiddenTrees+1] = {obj, obj.Parent}
            obj.Parent = nil
        end
    end

    local function hideLeaves(v)
        -- hide direct Leaves child or any Leaves nested inside
        local leaves = v:FindFirstChild("Leaves")
        if leaves then hideObj(leaves) end
        -- also catch Leaves added later as descendants
        for _, desc in ipairs(v:GetDescendants()) do
            if desc.Name == "Leaves" and desc:IsA("BasePart") or desc:IsA("MeshPart") or desc:IsA("UnionOperation") or desc:IsA("Model") then
                hideObj(desc)
            end
        end
    end

    local function applyNoTrees(enabled)
        if enabled then
            local sh = workspace:FindFirstChild("SpawnedHarvestables")
            if sh then
                for _,v in ipairs(sh:GetChildren()) do
                    hideLeaves(v)
                end
                if not _noTreesConn then
                    _noTreesConn = sh.ChildAdded:Connect(function(v)
                        if not ApexEngine.Flags["w_notrees"] then return end
                        -- wait a frame for the tree to fully load its children
                        task.defer(function()
                            hideLeaves(v)
                            -- also watch for late-added Leaves on this specific tree
                            v.DescendantAdded:Connect(function(desc)
                                if not ApexEngine.Flags["w_notrees"] then return end
                                if desc.Name == "Leaves" then
                                    task.defer(function() hideObj(desc) end)
                                end
                            end)
                        end)
                    end)
                end
            end
        else
            if _noTreesConn then _noTreesConn:Disconnect(); _noTreesConn=nil end
            for _,entry in ipairs(_hiddenTrees) do
                pcall(function() entry[1].Parent = entry[2] end)
            end
            table.clear(_hiddenTrees)
        end
    end

    local _prevNoTrees = false
    trackConnection(RunService.Heartbeat:Connect(function()
        local cur = ApexEngine.Flags["w_notrees"] == true
        if cur ~= _prevNoTrees then
            _prevNoTrees = cur
            applyNoTrees(cur)
        end
    end))
end

-- Auto load config
if ApexEngine.Flags["cfg_autoload"] then
    local sel=ApexEngine.Flags["cfg_sel"]
    if sel and sel~="" then pcall(function() loadConfig(sel) end) end
end

-- ============================================================
-- WORLD ESP LOGIC
-- ============================================================
do
    local worldEspGui = Instance.new("ScreenGui")
    worldEspGui.Name = "ApexWorldESP"
    worldEspGui.ResetOnSpawn = false
    worldEspGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    worldEspGui.IgnoreGuiInset = true
    worldEspGui.Parent = GetParentGui()

    -- label pool: id -> { bg, lbl }
    local _wlabels = {}

    local function getLabel(id, col)
        if not _wlabels[id] then
            local bg = Instance.new("Frame")
            bg.BackgroundColor3 = Color3.new(0,0,0)
            bg.BackgroundTransparency = 0.5
            bg.BorderSizePixel = 0
            bg.AutomaticSize = Enum.AutomaticSize.XY
            bg.Parent = worldEspGui
            local lbl = Instance.new("TextLabel")
            lbl.BackgroundTransparency = 1
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 11
            lbl.TextStrokeTransparency = 0.4
            lbl.TextStrokeColor3 = Color3.new(0,0,0)
            lbl.AutomaticSize = Enum.AutomaticSize.XY
            lbl.Parent = bg
            _wlabels[id] = { bg = bg, lbl = lbl }
        end
        local e = _wlabels[id]
        e.lbl.TextColor3 = col or Color3.new(1,1,1)
        return e
    end

    local function hideLabel(id)
        local e = _wlabels[id]
        if e then e.bg.Visible = false end
    end

    local function placeLabel(id, worldPos, text, col)
        local cam = workspace.CurrentCamera
        local sp, onScreen = cam:WorldToViewportPoint(worldPos)
        if not onScreen or sp.Z <= 0 then hideLabel(id); return end
        local e = getLabel(id, col)
        e.lbl.Text = text
        e.bg.Position = UDim2.fromOffset(sp.X, sp.Y)
        e.bg.Visible = true
    end

    trackConnection(RunService.RenderStepped:Connect(function()
        local flags = ApexEngine.Flags
        local cam = workspace.CurrentCamera
        local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local maxDist = flags["wesp_maxdist"] or 1000
        local drawn = {}

        -- Harvestables
        if flags["wesp_harv"] or flags["wesp_ore"] then
            local folder = workspace:FindFirstChild("SpawnedHarvestables")
            if folder then
                for _, obj in ipairs(folder:GetChildren()) do
                    local pos = obj:IsA("BasePart") and obj.Position
                        or (obj.PrimaryPart and obj.PrimaryPart.Position)
                    if pos and myRoot and (pos - myRoot.Position).Magnitude <= maxDist then
                        local isOre = obj.Name:find("Ore") or obj.Name == "Stone"
                        local show = (isOre and flags["wesp_ore"]) or (not isOre and flags["wesp_harv"])
                        if show then
                            local id = "harv_" .. obj:GetDebugId()
                            drawn[id] = true
                            local dist = math.floor((pos - myRoot.Position).Magnitude)
                            local col = isOre and Color3.fromRGB(250,204,21) or Color3.fromRGB(100,220,100)
                            placeLabel(id, pos, obj.Name .. " [" .. dist .. "m]", col)
                        end
                    end
                end
            end
        end

        -- Sleepers
        if flags["wesp_sleepers"] then
            local folder = workspace:FindFirstChild("OfflineSleepers")
            if folder then
                for _, obj in ipairs(folder:GetChildren()) do
                    local pos = obj:IsA("BasePart") and obj.Position
                        or (obj.PrimaryPart and obj.PrimaryPart.Position)
                    if pos and myRoot and (pos - myRoot.Position).Magnitude <= maxDist then
                        local id = "slp_" .. obj:GetDebugId()
                        drawn[id] = true
                        local dist = math.floor((pos - myRoot.Position).Magnitude)
                        placeLabel(id, pos, "SLEEPER: " .. obj.Name .. " [" .. dist .. "m]",
                            Color3.fromRGB(170,170,220))
                    end
                end
            end
        end

        -- Deployables
        local anyDeploy = flags["wesp_turrets"] or flags["wesp_storage"]
            or flags["wesp_beds"] or flags["wesp_barricades"] or flags["wesp_other"]
        if anyDeploy then
            local folder = workspace:FindFirstChild("PlacedDeployables")
            if folder then
                for _, obj in ipairs(folder:GetChildren()) do
                    local pos = obj:IsA("BasePart") and obj.Position
                        or (obj.PrimaryPart and obj.PrimaryPart.Position)
                    if pos and myRoot and (pos - myRoot.Position).Magnitude <= maxDist then
                        local kind = obj.Name
                        local col, show
                        local isStorage = kind == "LargeBox" or kind == "SmallBox" or kind == "ModularContainer"
                        local isBed     = kind == "RespawnPad"
                        if kind == "Turret"       and flags["wesp_turrets"]    then col = Color3.fromRGB(244,63,94);   show = true
                        elseif isStorage           and flags["wesp_storage"]   then col = Color3.fromRGB(245,158,11);  show = true
                        elseif isBed               and flags["wesp_beds"]      then col = Color3.fromRGB(99,102,241);  show = true
                        elseif kind == "Barricade" and flags["wesp_barricades"] then col = Color3.fromRGB(168,85,247); show = true
                        elseif flags["wesp_other"] and not (kind=="Turret" or isStorage or isBed or kind=="Barricade") then col = Color3.fromRGB(180,180,180); show = true end
                        if show then
                            local id = "dep_" .. obj:GetDebugId()
                            drawn[id] = true
                            local dist = math.floor((pos - myRoot.Position).Magnitude)
                            placeLabel(id, pos, kind .. " [" .. dist .. "m]", col)
                        end
                    end
                end
            end
        end

        -- Hide stale labels
        for id in pairs(_wlabels) do
            if not drawn[id] then hideLabel(id) end
        end
    end))
end

-- ============================================================
-- COMBAT
-- ============================================================
do
    local GunFire = nil

    -- ── Shared helpers ────────────────────────────────────────
    -- Enemy list cache (refreshed once per render step)
    local _enemyCache, _enemyCacheTick = {}, -1
    local function getEnemies()
        local now = os.clock()
        if math.abs(now - _enemyCacheTick) < 0.001 then return _enemyCache end
        _enemyCacheTick = now
        local list = {}
        local myClanId = ApexEngine.Flags["tc_enabled"] and LocalPlayer:GetAttribute("ClanId")
        for _, p in ipairs(Players:GetPlayers()) do
            if p == LocalPlayer then continue end
            if myClanId ~= nil and p:GetAttribute("ClanId") == myClanId then continue end
            local char = p.Character
            local hum  = char and char:FindFirstChildOfClass("Humanoid")
            local root = char and char:FindFirstChild("HumanoidRootPart")
            if char and hum and hum.Health > 0 and root then
                list[#list+1] = { player=p, char=char, hum=hum, root=root }
            end
        end
        _enemyCache = list
        return list
    end

    local function getAimPart(char, partName)
        -- Never fall back silently — return nil if the exact part isn't found
        -- so callers can skip rather than aim at the wrong body part
        return char:FindFirstChild(partName)
    end

    -- Locked aim target: set by aimbot RenderStepped, read by GunFire hook
    -- This guarantees both systems aim at the exact same predicted position
    local _lockedTarget   = nil  -- enemy entry
    local _lockedAimPos   = nil  -- predicted world position (Vector3)
    local _lockedPartName = nil  -- part name used

    local function screenDist(worldPos)
        local cam = workspace.CurrentCamera
        local sp, onScreen = cam:WorldToViewportPoint(worldPos)
        if not onScreen or sp.Z <= 0 then return math.huge end
        local vp = cam.ViewportSize
        local cx, cy = vp.X/2, vp.Y/2
        return math.sqrt((sp.X-cx)^2 + (sp.Y-cy)^2)
    end

    local _visParamsAim = RaycastParams.new()
    _visParamsAim.FilterType = Enum.RaycastFilterType.Exclude
    local function isPartVisible(char, targetPart)
        local part = targetPart or char:FindFirstChild("Head") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart")
        if not part then return false end
        local cam = workspace.CurrentCamera
        _visParamsAim.FilterDescendantsInstances = { LocalPlayer.Character, char }
        local hit = workspace:Raycast(cam.CFrame.Position, part.Position - cam.CFrame.Position, _visParamsAim)
        return hit == nil
    end

    local function isEnemyVisible(e, partName)
        local part = partName and getAimPart(e.char, partName) or nil
        return isPartVisible(e.char, part)
    end

    local function getClosestEnemy(partName, fovPx, maxWorldDist)
        local bestVisible, bestVisibleScore = nil, math.huge
        local bestAny, bestAnyScore = nil, math.huge
        local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not myRoot then return nil end
        for _, e in ipairs(getEnemies()) do
            local part = getAimPart(e.char, partName or "Head")
            if not part then continue end  -- skip if exact part missing, never fall back
            local worldDist = (part.Position - myRoot.Position).Magnitude
            if maxWorldDist and worldDist > maxWorldDist then continue end
            local sd = screenDist(part.Position)
            if fovPx and fovPx < math.huge and sd > fovPx then continue end
            if isPartVisible(e.char, part) then
                if sd < bestVisibleScore then bestVisibleScore = sd; bestVisible = e end
            else
                if sd < bestAnyScore then bestAnyScore = sd; bestAny = e end
            end
        end
        return bestVisible or bestAny
    end

    -- Helper: check if a bound key (KeyCode or UserInputType mouse button) is held
    local _mobileAbHeld = false
    local function isBindHeld(key)
        if _mobileAbHeld then return true end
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

    -- Mobile aimbot hold button
    if UserInputService.TouchEnabled then
        local mobileGui = Instance.new("ScreenGui")
        mobileGui.Name = "ApexMobileAB"
        mobileGui.ResetOnSpawn = false
        mobileGui.IgnoreGuiInset = true
        mobileGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
        mobileGui.DisplayOrder = 100
        mobileGui.Parent = GetParentGui()

        local abBtn = New("TextButton", {
            AnchorPoint = Vector2.new(1, 1),
            Position    = UDim2.new(1, -16, 1, -120),
            Size        = UDim2.fromOffset(72, 72),
            BackgroundColor3 = Color3.fromRGB(20, 30, 60),
            BackgroundTransparency = 0.25,
            AutoButtonColor = false,
            Text = "AIM",
            Font = Theme.FontBold,
            TextSize = 16,
            TextColor3 = Theme.Accent,
            Parent = mobileGui,
        }, { Corner(36), Stroke(Theme.Accent, 0.35) })

        abBtn.InputBegan:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.Touch then
                _mobileAbHeld = true
                Tween(abBtn, 0.1, { BackgroundColor3 = Theme.Accent, TextColor3 = Color3.fromRGB(8,8,8) })
            end
        end)
        abBtn.InputEnded:Connect(function(i)
            if i.UserInputType == Enum.UserInputType.Touch then
                _mobileAbHeld = false
                Tween(abBtn, 0.1, { BackgroundColor3 = Color3.fromRGB(20,30,60), TextColor3 = Theme.Accent })
            end
        end)

        -- Show/hide based on ab_enabled flag
        trackConnection(RunService.Heartbeat:Connect(function()
            abBtn.Visible = ApexEngine.Flags["ab_enabled"] == true
        end))
    end

    -- Motion history + RTT lag tracker for lead & lag compensation
    local _motionHist = {} -- [player] = { lastPos, lastVel, smoothVel, smoothAccel, lastT }
    local _smoothedPing = 0

    Players.PlayerRemoving:Connect(function(p)
        _motionHist[p] = nil
    end)

    local function getLagSeconds(flagName, defaultMs)
        local rawPing = 0
        pcall(function() rawPing = LocalPlayer:GetNetworkPing() end)
        if type(rawPing) ~= "number" or rawPing < 0 then rawPing = 0 end
        _smoothedPing = (_smoothedPing == 0) and rawPing or (_smoothedPing + (rawPing - _smoothedPing) * 0.2)
        local extraMs = ApexEngine.Flags[flagName]
        if extraMs == nil then extraMs = defaultMs end
        return math.clamp(_smoothedPing + (extraMs / 1000), 0, 0.65)
    end

    local function updateAndGetMotion(root)
        local char = root and root.Parent
        local plr = char and Players:GetPlayerFromCharacter(char)
        local pos = root.Position
        local vel = root.AssemblyLinearVelocity
        local now = os.clock()

        if not plr then
            return vel, Vector3.zero
        end

        local h = _motionHist[plr]
        if not h then
            _motionHist[plr] = {
                lastPos = pos,
                lastVel = vel,
                smoothVel = vel,
                smoothAccel = Vector3.zero,
                lastT = now,
            }
            return vel, Vector3.zero
        end

        local dt = now - h.lastT
        if dt > 0.002 and dt < 0.25 then
            local instVel = (pos - h.lastPos) / dt
            local blendedVel = vel.Magnitude > 0.1 and vel:Lerp(instVel, 0.35) or instVel
            -- Detect sudden vertical spike (jump/land): bypass lerp for Y axis
            local velDeltaY = math.abs(blendedVel.Y - h.smoothVel.Y)
            local lerpFactor = velDeltaY > 12 and 0.92 or 0.80
            h.smoothVel = h.smoothVel:Lerp(blendedVel, lerpFactor)

            local rawAccel = (h.smoothVel - h.lastVel) / dt
            -- Higher clamp: sprinting direction changes can spike to ~600 studs/s²
            if rawAccel.Magnitude > 600 then
                rawAccel = rawAccel.Unit * 600
            end
            -- Faster accel tracking for jumps/sprints
            h.smoothAccel = h.smoothAccel:Lerp(rawAccel, 0.40)
            h.lastVel = h.smoothVel
        end

        h.lastPos = pos
        h.lastT = now
        return h.smoothVel, h.smoothAccel
    end

    local function getSmoothedVel(root)
        local v = select(1, updateAndGetMotion(root))
        return v
    end

    local function predictPos(partPos, vel, originPos, opts)
        opts = opts or {}
        local usePred = (opts.predictFlag and ApexEngine.Flags[opts.predictFlag]) ~= false
        if not usePred then return partPos end

        local bulletSpeed = math.max(ApexEngine.Flags["sa_bulletspeed"] or 600, 1)
        local lagSec = getLagSeconds(opts.lagFlag or "sa_lag_comp", opts.defaultLagMs or 50)
        local accel = opts.accel or Vector3.zero
        local useAccel = (ApexEngine.Flags["sa_lead_accel"] ~= false) and (opts.allowAccel ~= false)

        -- First pass: estimate travel time using current part position
        local dist1 = (partPos - originPos).Magnitude
        local t1 = dist1 / bulletSpeed + lagSec
        local pred1 = partPos + vel * t1
        if useAccel then pred1 = pred1 + accel * (0.5 * t1 * t1) end

        -- Second pass: refine using predicted position distance (corrects for target movement)
        local dist2 = (pred1 - originPos).Magnitude
        local t2 = dist2 / bulletSpeed + lagSec
        local pred2 = partPos + vel * t2
        if useAccel then pred2 = pred2 + accel * (0.5 * t2 * t2) end

        return pred2
    end

    -- ── FOV circle ────────────────────────────────────────────
    local fovGui = Instance.new("ScreenGui")
    fovGui.Name = "ApexFOV"
    fovGui.ResetOnSpawn = false
    fovGui.IgnoreGuiInset = true
    fovGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    fovGui.Parent = GetParentGui()

    local fovCircle = Instance.new("Frame")
    fovCircle.BackgroundTransparency = 1
    fovCircle.BorderSizePixel = 0
    fovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
    fovCircle.Visible = false
    fovCircle.Parent = fovGui
    local fovStroke = Instance.new("UICorner")
    fovStroke.CornerRadius = UDim.new(1, 0)
    fovStroke.Parent = fovCircle
    local fovBorder = Instance.new("UIStroke")
    fovBorder.Color = Color3.fromRGB(255,255,255)
    fovBorder.Transparency = 0.4
    fovBorder.Thickness = 1
    fovBorder.Parent = fovCircle

    trackConnection(RunService.RenderStepped:Connect(function()
        local flags = ApexEngine.Flags
        local showAb = flags["ab_enabled"] == true
        local showSa = flags["sa_enabled"] == true and (flags["sa_fov_show"] ~= false)
        if showAb or showSa then
            local cam = workspace.CurrentCamera
            local vp  = cam.ViewportSize
            local fov = showSa and (flags["sa_fov"] or 120) or (flags["ab_fov"] or 80)
            fovCircle.Position = UDim2.fromOffset(vp.X/2, vp.Y/2)
            fovCircle.Size     = UDim2.fromOffset(fov*2, fov*2)
            fovCircle.Visible  = true
        else
            fovCircle.Visible = false
        end
    end))


    -- R6 aim part resolver
    local R6_PARTS = { Head="Head", Torso="Torso" }
    R6_PARTS["Left Arm"]  = "Left Arm"
    R6_PARTS["Right Arm"] = "Right Arm"
    R6_PARTS["Left Leg"]  = "Left Leg"
    R6_PARTS["Right Leg"] = "Right Leg"
    local function getR6Part(char, name)
        return char:FindFirstChild(R6_PARTS[name] or name)
            or char:FindFirstChild("Torso")
            or char:FindFirstChild("HumanoidRootPart")
    end

    -- Silent Aim
    local rs = game:GetService("ReplicatedStorage")
    task.spawn(function()
        local gf = rs:WaitForChild("GunFire", 15)
        if gf then GunFire = gf end
    end)

    -- Bullet tracer drawing (screen-space line from muzzle to hit)
    local _tracerGui = Instance.new("ScreenGui")
    _tracerGui.Name = "ApexBulletTracers"
    _tracerGui.ResetOnSpawn = false
    _tracerGui.IgnoreGuiInset = true
    _tracerGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    _tracerGui.Parent = GetParentGui()

    local function drawBulletTracer(fromWorld, toWorld)
        local cam = workspace.CurrentCamera
        local spA, onA = cam:WorldToViewportPoint(fromWorld)
        local spB, onB = cam:WorldToViewportPoint(toWorld)
        -- if the destination is behind the camera, draw from origin to screen center instead
        local ax, ay = spA.X, spA.Y
        local bx, by
        if onB and spB.Z > 0 then
            bx, by = spB.X, spB.Y
        else
            -- target off-screen: clamp to viewport edge using direction
            local vp = cam.ViewportSize
            bx, by = vp.X * 0.5, vp.Y * 0.5
        end
        -- if origin itself is behind camera, use screen center as origin
        if not onA or spA.Z <= 0 then
            local vp = cam.ViewportSize
            ax, ay = vp.X * 0.5, vp.Y
        end
        local dx, dy = bx - ax, by - ay
        local len = math.sqrt(dx*dx + dy*dy)
        if len < 2 then return end
        local line = Instance.new("Frame")
        line.BackgroundColor3 = ApexEngine.Flags["esp_tracer_col"] or Color3.fromRGB(255,80,80)
        line.BackgroundTransparency = 0.15
        line.BorderSizePixel = 0
        line.AnchorPoint = Vector2.new(0, 0.5)
        line.Position = UDim2.fromOffset(ax, ay)
        line.Size = UDim2.fromOffset(len, 2)
        line.Rotation = math.deg(math.atan2(dy, dx))
        line.ZIndex = 5
        line.Parent = _tracerGui
        game:GetService("Debris"):AddItem(line, 0.25)
    end

    local _frLastFired = 0
    local _saHooked = false
    trackConnection(RunService.Heartbeat:Connect(function()
        if _saHooked or not GunFire or not hookfunction then return end
        _saHooked = true
        local orig = GunFire.FireServer
        hookfunction(orig, newcclosure(function(self, ...)
            local args = {...}
            local flags = ApexEngine.Flags

            -- Fire Rate Changer: block shots that come in too fast
            local frCooldown = getgenv()._apexFRCooldown or 0
            if frCooldown > 0 then
                local now = os.clock()
                if now - _frLastFired < frCooldown then return end
                _frLastFired = now
            end

            local origin = (typeof(args[1]) == "Vector3") and args[1] or workspace.CurrentCamera.CFrame.Position
            local camOrigin = workspace.CurrentCamera.CFrame.Position

            -- Silent Aim with Lead & Lag Compensation
            if flags["sa_enabled"] then
                local saPartName = flags["sa_part"] or "Head"
                local saFov      = flags["sa_fov"] or 999
                local saMaxDist  = flags["ab_maxdist"] or 1000
                local visOnly    = flags["sa_vischeck"] ~= false
                -- Use math.huge FOV so SA always finds a target regardless of crosshair position
                local saTarget   = getClosestEnemy(saPartName, saFov >= 999 and math.huge or saFov, saMaxDist)
                if saTarget then
                    local saPart = getAimPart(saTarget.char, saPartName)
                    -- Fallback to Torso then HumanoidRootPart if exact part missing
                    if not saPart then
                        saPart = saTarget.char:FindFirstChild("Torso") or saTarget.root
                    end
                    if saPart and (not visOnly or isPartVisible(saTarget.char, saPart)) then
                        local muzzle = (typeof(args[1]) == "Vector3") and args[1] or camOrigin
                        local vel, accel = updateAndGetMotion(saTarget.root)
                        local saPos = predictPos(saPart.Position, vel, muzzle, {
                            predictFlag = "sa_predict",
                            lagFlag = "sa_lag_comp",
                            defaultLagMs = 50,
                            accel = accel,
                        })
                        local dir = saPos - muzzle
                        if dir.Magnitude > 0.01 then
                            args[3] = dir.Unit
                        end
                        if flags["bullet_tracers"] then
                            task.spawn(drawBulletTracer, muzzle, saPos)
                        end
                        return orig(self, table.unpack(args))
                    end
                end
            end

            -- Aimbot shot redirection (uses frame-locked lead/lag-compensated _lockedAimPos)
            if flags["ab_enabled"] and isBindHeld(flags["ab_key"] or Enum.KeyCode.E) and not flags["sa_enabled"] then
                if _lockedAimPos then
                    local muzzle = (typeof(args[1]) == "Vector3") and args[1] or camOrigin
                    args[3] = (_lockedAimPos - muzzle).Unit
                end
            end

            -- Always Headshot / Instant Bullet with Lead & Lag Compensation
            if flags["always_headshot"] or flags["instant_bullet"] then
                local cam = workspace.CurrentCamera
                local bestDist, bestTarget = math.huge, nil
                for _, e in ipairs(getEnemies()) do
                    local head = e.char:FindFirstChild("Head")
                    if head then
                        local sp, onSc = cam:WorldToViewportPoint(head.Position)
                        if onSc and sp.Z > 0 then
                            local vp = cam.ViewportSize
                            local d = (Vector2.new(sp.X, sp.Y) - Vector2.new(vp.X*0.5, vp.Y*0.5)).Magnitude
                            if d < bestDist then
                                bestDist = d
                                bestTarget = { head = head, root = e.root }
                            end
                        end
                    end
                end
                if bestTarget then
                    local vel, accel = updateAndGetMotion(bestTarget.root)
                    local targetPos = predictPos(bestTarget.head.Position, vel, camOrigin, {
                        predictFlag = "sa_predict",
                        lagFlag = "sa_lag_comp",
                        defaultLagMs = 75,
                        accel = accel,
                    })
                    if flags["instant_bullet"] then
                        if #args >= 1 and typeof(args[1]) == "Vector3" then args[1] = targetPos end
                        camOrigin = targetPos
                    end
                    local dir = (targetPos - camOrigin)
                    if dir.Magnitude > 0.01 then
                        args[3] = dir.Unit
                    end
                    if flags["bullet_tracers"] then
                        task.spawn(drawBulletTracer, origin, targetPos)
                    end
                    return orig(self, table.unpack(args))
                end
            end

            -- No Spread: force exact camera look direction (no random offset)
            if flags["no_spread"] then
                if #args >= 3 and typeof(args[3]) == "Vector3" then
                    args[3] = workspace.CurrentCamera.CFrame.LookVector
                end
            end

            -- Bullet Tracers (no redirect, just visual)
            if flags["bullet_tracers"] and typeof(args[3]) == "Vector3" then
                local params = RaycastParams.new()
                params.FilterType = Enum.RaycastFilterType.Exclude
                params.FilterDescendantsInstances = {LocalPlayer.Character}
                local hit = workspace:Raycast(camOrigin, args[3] * 900, params)
                local endPos = hit and hit.Position or (camOrigin + args[3] * 900)
                task.spawn(drawBulletTracer, camOrigin, endPos)
            end

            return orig(self, table.unpack(args))
        end))
    end))

    -- No Recoil
    local _noRecoilUnbound = {}
    trackConnection(RunService.Heartbeat:Connect(function()
        local char = LocalPlayer.Character
        if not char then table.clear(_noRecoilUnbound); return end
        for _, tool in ipairs(char:GetChildren()) do
            if tool:IsA("Tool") then
                local bindName = "Recoil_" .. tool.Name
                if ApexEngine.Flags["no_recoil"] then
                    RunService:UnbindFromRenderStep(bindName)
                    _noRecoilUnbound[bindName] = true
                elseif _noRecoilUnbound[bindName] then
                    _noRecoilUnbound[bindName] = nil
                end
            end
        end
    end))

    -- Aimbot
    trackConnection(RunService.RenderStepped:Connect(function(dt)
        local flags = ApexEngine.Flags
        -- Always clear lock at start of frame
        _lockedTarget   = nil
        _lockedAimPos   = nil
        _lockedPartName = nil

        if not flags["ab_enabled"] or not isBindHeld(flags["ab_key"] or Enum.KeyCode.E) then return end
        local partName = flags["ab_part"] or "Head"
        local target = getClosestEnemy(partName, flags["ab_fov"] or 80, flags["ab_maxdist"] or 1000)
        if not target then return end
        local part = getAimPart(target.char, partName)
        if not part then return end
        local cam = workspace.CurrentCamera
        local vel, accel = updateAndGetMotion(target.root)
        local targetPos = predictPos(part.Position, vel, cam.CFrame.Position, {
            predictFlag = "ab_predict",
            lagFlag = "ab_lag_comp",
            defaultLagMs = 50,
            accel = accel,
        })
        local sp, onScreen = cam:WorldToViewportPoint(targetPos)
        if not onScreen or sp.Z <= 0 then return end
        local smooth = math.clamp(1 - (flags["ab_smooth"] or 10) / 50, 0.02, 0.98)
        local w = cam.CFrame
        cam.CFrame = w:Lerp(CFrame.lookAt(w.Position, targetPos), smooth)
        -- Lock for this frame so the GunFire hook uses the exact same target + position
        _lockedTarget   = target
        _lockedAimPos   = targetPos
        _lockedPartName = partName
    end))

    -- Triggerbot
    local _tbLastFire = 0
    trackConnection(RunService.Heartbeat:Connect(function()
        local flags = ApexEngine.Flags
        if not flags["tb_enabled"] then return end
        local delay = (flags["tb_delay"] or 50) / 1000
        if os.clock() - _tbLastFire < delay then return end
        -- Use aimbot's part when aimbot is active so triggerbot fires at the same target
        local partName = (flags["ab_enabled"] and flags["ab_part"]) or "Head"
        local fov = flags["tb_fov"] or 15
        -- When aimbot is active and holding key, require target to be within a tighter screen dist
        -- so triggerbot only fires once the camera is actually on the target
        if flags["ab_enabled"] and isBindHeld(flags["ab_key"] or Enum.KeyCode.E) then
            fov = math.min(fov, 12)
        end
        local tbMaxDist = flags["tb_maxdist"] or 850
        local target = getClosestEnemy(partName, fov, tbMaxDist)
        if not target then return end
        if not isEnemyVisible(target) then return end
        _tbLastFire = os.clock()
        if mouse1press and mouse1release then
            mouse1press(); task.delay(0.05, mouse1release)
        end
    end))
end

-- ============================================================
-- ESP
-- ============================================================
do
    local espGui = Instance.new("ScreenGui")
    espGui.Name = "ApexESP"
    espGui.ResetOnSpawn = false
    espGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    espGui.IgnoreGuiInset = true
    espGui.Parent = GetParentGui()

    -- Per-player ESP state
    local _espData = {} -- [player] = { box, nameLabel, healthBg, healthFill, distLabel, tracer, highlight }

    local function getChar(p)
        return p ~= LocalPlayer and p.Character or nil
    end
    local function getHum(char)
        return char and char:FindFirstChildOfClass("Humanoid")
    end
    local function getRoot(char)
        return char and char:FindFirstChild("HumanoidRootPart")
    end
    local function getHead(char)
        return char and char:FindFirstChild("Head")
    end

    -- World -> screen
    local function worldToScreen(pos)
        local cam = workspace.CurrentCamera
        local sp, onScreen = cam:WorldToViewportPoint(pos)
        return Vector2.new(sp.X, sp.Y), onScreen, sp.Z
    end

    -- Fast visibility cache: raycast result per player, refreshed at 50Hz
    local _visCache   = {}  -- [player] = bool
    local _visTick    = {}  -- [player] = last update clock
    local _visParams  = RaycastParams.new()
    _visParams.FilterType = Enum.RaycastFilterType.Exclude
    local _VIS_RATE   = 0.02  -- 50 updates/sec

    local function isVisible(p, char, torso)
        local now = os.clock()
        if not _visTick[p] or (now - _visTick[p]) >= _VIS_RATE then
            _visTick[p] = now
            local cam = workspace.CurrentCamera
            _visParams.FilterDescendantsInstances = { LocalPlayer.Character, char }
            local hit = workspace:Raycast(cam.CFrame.Position, torso.Position - cam.CFrame.Position, _visParams)
            _visCache[p] = (hit == nil)
        end
        return _visCache[p]
    end

    -- Fast bounds: 2 VP calls using Head top + foot bottom
    local function getCharBounds(char)
        local cam  = workspace.CurrentCamera
        local head = char:FindFirstChild("Head")
        local root = char:FindFirstChild("HumanoidRootPart")
        local lleg = char:FindFirstChild("Left Leg") or root
        if not head or not root then return nil end
        -- top = head top, bottom = lowest leg bottom
        local topY    = head.Position.Y  + head.Size.Y  * 0.5
        local botY    = (lleg or root).Position.Y - (lleg or root).Size.Y * 0.5
        local spTop,  onT = cam:WorldToViewportPoint(Vector3.new(root.Position.X, topY, root.Position.Z))
        local spBot,  onB = cam:WorldToViewportPoint(Vector3.new(root.Position.X, botY, root.Position.Z))
        if (not onT and not onB) or (spTop.Z <= 0 and spBot.Z <= 0) then return nil end
        local h = math.abs(spTop.Y - spBot.Y)
        -- Project left/right shoulder width for accurate box width
        local larm = char:FindFirstChild("Left Arm") or char:FindFirstChild("LeftUpperArm")
        local rarm = char:FindFirstChild("Right Arm") or char:FindFirstChild("RightUpperArm")
        local midY = (spTop.Y + spBot.Y) * 0.5
        local w
        if larm and rarm then
            local spL = cam:WorldToViewportPoint(larm.Position + Vector3.new(-larm.Size.X * 0.5, 0, 0))
            local spR = cam:WorldToViewportPoint(rarm.Position + Vector3.new( rarm.Size.X * 0.5, 0, 0))
            w = math.max(math.abs(spR.X - spL.X) * 0.5, h * 0.3)
        else
            w = h * 0.35
        end
        local cx = (spTop.X + spBot.X) * 0.5
        local minY = math.min(spTop.Y, spBot.Y)
        return cx - w, minY, cx + w, minY + h
    end

    local function makeESP(p)
        if _espData[p] then return end
        local d = {}

        -- Box (4 lines via Frames)
        local boxFrame = Instance.new("Frame")
        boxFrame.BackgroundTransparency = 1
        boxFrame.BorderSizePixel = 0
        boxFrame.Size = UDim2.fromOffset(0, 0)
        boxFrame.Visible = false
        boxFrame.Parent = espGui
        local function makeLine()
            local f = Instance.new("Frame")
            f.BorderSizePixel = 0
            f.BackgroundColor3 = Color3.new(1,1,1)
            f.Parent = boxFrame
            return f
        end
        d.boxTop    = makeLine()
        d.boxBottom = makeLine()
        d.boxLeft   = makeLine()
        d.boxRight  = makeLine()
        d.boxFrame  = boxFrame

        -- Name label
        local nameL = Instance.new("TextLabel")
        nameL.BackgroundTransparency = 1
        nameL.TextStrokeTransparency = 0.5
        nameL.TextStrokeColor3 = Color3.new(0,0,0)
        nameL.Font = Enum.Font.GothamBold
        nameL.TextSize = 13
        nameL.Visible = false
        nameL.Parent = espGui
        d.nameLabel = nameL

        -- Health bar (bg + fill, left side vertical)
        local hBg = Instance.new("Frame")
        hBg.BackgroundColor3 = Color3.fromRGB(30,30,30)
        hBg.BorderSizePixel = 0
        hBg.Visible = false
        hBg.Parent = espGui
        local hFill = Instance.new("Frame")
        hFill.BackgroundColor3 = Color3.fromRGB(80,255,120)
        hFill.BorderSizePixel = 0
        hFill.AnchorPoint = Vector2.new(0, 1)  -- anchor bottom-left so it grows upward
        hFill.Position = UDim2.new(0, 0, 1, 0) -- pin to bottom of hBg
        hFill.Parent = hBg
        local hText = Instance.new("TextLabel")
        hText.BackgroundTransparency = 1
        hText.TextColor3 = Color3.new(1,1,1)
        hText.TextStrokeTransparency = 0.3
        hText.TextStrokeColor3 = Color3.new(0,0,0)
        hText.Font = Enum.Font.GothamBold
        hText.TextSize = 9
        hText.TextXAlignment = Enum.TextXAlignment.Center
        hText.Size = UDim2.new(3, 0, 0, 10)
        hText.Position = UDim2.new(-1, 0, 0, -11)  -- above the bar
        hText.Visible = false
        hText.Parent = hBg
        d.healthBg   = hBg
        d.healthFill = hFill
        d.healthText = hText

        -- Distance label
        local distL = Instance.new("TextLabel")
        distL.BackgroundTransparency = 1
        distL.TextStrokeTransparency = 0.5
        distL.TextStrokeColor3 = Color3.new(0,0,0)
        distL.Font = Enum.Font.GothamBold
        distL.TextSize = 11
        distL.Visible = false
        distL.Parent = espGui
        d.distLabel = distL

        -- Tracer (single line Frame)
        local tracerF = Instance.new("Frame")
        tracerF.BackgroundColor3 = Color3.fromRGB(0,180,255)
        tracerF.BorderSizePixel = 0
        tracerF.AnchorPoint = Vector2.new(0, 0.5)
        tracerF.Visible = false
        tracerF.Parent = espGui
        d.tracer = tracerF

        -- Highlight (chams)
        local hl = Instance.new("Highlight")
        hl.FillTransparency = 0.5
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Enabled = false
        hl.Parent = espGui
        d.highlight = hl

        _espData[p] = d
    end

    local function removeESP(p)
        local d = _espData[p]
        if not d then return end
        pcall(function() d.boxFrame:Destroy() end)
        pcall(function() d.nameLabel:Destroy() end)
        pcall(function() d.healthBg:Destroy() end)
        pcall(function() d.distLabel:Destroy() end)
        pcall(function() d.tracer:Destroy() end)
        pcall(function() d.highlight:Destroy() end)
        _espData[p] = nil
    end

    local function hideESP(d)
        d.boxFrame.Visible   = false
        d.nameLabel.Visible  = false
        d.healthBg.Visible   = false
        d.healthText.Visible = false
        d.distLabel.Visible  = false
        d.tracer.Visible     = false
        d.highlight.Enabled  = false
    end

    -- Draw a box using 4 line frames
    local function drawBox(d, x1, y1, x2, y2, col, thick)
        thick = thick or 1
        local w, h = x2-x1, y2-y1
        d.boxFrame.Position = UDim2.fromOffset(x1, y1)
        d.boxFrame.Size     = UDim2.fromOffset(w, h)
        d.boxFrame.Visible  = true
        -- top
        d.boxTop.Position    = UDim2.fromOffset(0, 0)
        d.boxTop.Size        = UDim2.fromOffset(w, thick)
        d.boxTop.BackgroundColor3 = col
        -- bottom
        d.boxBottom.Position = UDim2.fromOffset(0, h - thick)
        d.boxBottom.Size     = UDim2.fromOffset(w, thick)
        d.boxBottom.BackgroundColor3 = col
        -- left
        d.boxLeft.Position   = UDim2.fromOffset(0, 0)
        d.boxLeft.Size       = UDim2.fromOffset(thick, h)
        d.boxLeft.BackgroundColor3 = col
        -- right
        d.boxRight.Position  = UDim2.fromOffset(w - thick, 0)
        d.boxRight.Size      = UDim2.fromOffset(thick, h)
        d.boxRight.BackgroundColor3 = col
    end

    -- Draw tracer line from origin point to target screen pos
    local function drawTracer(d, tx, ty, col, origin)
        local cam = workspace.CurrentCamera
        local vp  = cam.ViewportSize
        local ox, oy
        if origin == "Center" then
            ox, oy = vp.X/2, vp.Y/2
        elseif origin == "Mouse" then
            local mp = UserInputService:GetMouseLocation()
            ox, oy = mp.X, mp.Y
        else -- Bottom
            ox, oy = vp.X/2, vp.Y
        end
        local dx, dy = tx - ox, ty - oy
        local len = math.sqrt(dx*dx + dy*dy)
        if len < 2 then d.tracer.Visible = false; return end
        d.tracer.Position         = UDim2.fromOffset(ox, oy)
        d.tracer.Size             = UDim2.fromOffset(len, 1)
        d.tracer.Rotation         = math.deg(math.atan2(dy, dx))
        d.tracer.BackgroundColor3 = col
        d.tracer.BackgroundTransparency = 0
        d.tracer.Visible          = true
    end

    -- Main ESP update loop
    trackConnection(RunService.RenderStepped:Connect(function()
        local flags = ApexEngine.Flags
        local enabled = flags["esp_enabled"] == true
        local cam = workspace.CurrentCamera
        local myChar = LocalPlayer.Character
        local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
        local maxDist = flags["esp_maxdist"] or 1500
        local textSize = flags["esp_textsize"] or 13

        for _, p in ipairs(Players:GetPlayers()) do
            if p == LocalPlayer then continue end

            -- Ensure ESP objects exist
            if not _espData[p] then makeESP(p) end
            local d = _espData[p]
            if not d then continue end

            local char = getChar(p)
            local hum  = getHum(char)
            local root = getRoot(char)
            local head = getHead(char)

            -- Hide if disabled or dead/no char
            if not enabled or not char or not hum or hum.Health <= 0 or not root or not head then
                hideESP(d); continue
            end

            -- Distance check
            local dist = myRoot and (root.Position - myRoot.Position).Magnitude or 0
            if dist > maxDist then hideESP(d); continue end

            -- Check on screen
            local headSP, onScreen = worldToScreen(head.Position)
            if not onScreen then hideESP(d); continue end

            -- Bounding box
            local x1, y1, x2, y2 = getCharBounds(char)
            if not x1 then hideESP(d); continue end

            -- Pad box slightly
            local pad = 2
            x1 -= pad; y1 -= pad; x2 += pad; y2 += pad
            local bw, bh = x2-x1, y2-y1

            -- Visibility check (50Hz cached raycast)
            local torso = char:FindFirstChild("Torso") or root
            local visible = isVisible(p, char, torso)

            -- Box
            if flags["esp_box"] then
                local col = visible
                    and (flags["esp_box_col"] or Color3.new(1,1,1))
                    or  Color3.fromRGB(255,60,60)
                drawBox(d, x1, y1, x2, y2, col, 1)
            else
                d.boxFrame.Visible = false
            end

            -- Name
            if flags["esp_name"] then
                local col = flags["esp_name_col"] or Color3.new(1,1,1)
                d.nameLabel.Text      = p.DisplayName
                d.nameLabel.TextColor3 = col
                d.nameLabel.TextSize  = textSize
                d.nameLabel.Size      = UDim2.fromOffset(bw + 20, textSize + 4)
                d.nameLabel.Position  = UDim2.fromOffset(x1 - 10, y1 - textSize - 4)
                d.nameLabel.TextXAlignment = Enum.TextXAlignment.Center
                d.nameLabel.Visible   = true
            else
                d.nameLabel.Visible = false
            end

            -- Health bar (left side, vertical, grows bottom-up)
            if flags["esp_health"] then
                local hp  = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
                local r   = math.clamp(2*(1-hp), 0, 1)
                local g   = math.clamp(2*hp, 0, 1)
                local col = flags["esp_health_col"] or Color3.new(r, g, 0.1)
                local barW = 4
                d.healthBg.Position = UDim2.fromOffset(x1 - barW - 3, y1)
                d.healthBg.Size     = UDim2.fromOffset(barW, bh)
                d.healthBg.Visible  = true
                d.healthFill.BackgroundColor3 = col
                d.healthFill.Size     = UDim2.new(1, 0, hp, 0)
                -- AnchorPoint=(0,1) + Position=(0,0,1,0) means fill grows upward from bottom
                d.healthText.Text    = math.floor(hum.Health) .. "/" .. math.floor(hum.MaxHealth)
                d.healthText.Visible = true
            else
                d.healthBg.Visible   = false
                d.healthText.Visible = false
            end

            -- Distance
            if flags["esp_dist"] then
                local col = flags["esp_name_col"] or Color3.new(1,1,1)
                d.distLabel.Text       = math.floor(dist).."m"
                d.distLabel.TextColor3 = col
                d.distLabel.TextSize   = textSize - 2
                d.distLabel.Size       = UDim2.fromOffset(bw + 20, textSize)
                d.distLabel.Position   = UDim2.fromOffset(x1 - 10, y2 + 2)
                d.distLabel.TextXAlignment = Enum.TextXAlignment.Center
                d.distLabel.Visible    = true
            else
                d.distLabel.Visible = false
            end

            -- Tracer
            if flags["esp_tracer"] then
                local col    = flags["esp_tracer_col"] or Color3.fromRGB(0,180,255)
                local origin = flags["esp_tracer_origin"] or "Bottom"
                local cx     = (x1 + x2) / 2
                drawTracer(d, cx, y2, col, origin)
            else
                d.tracer.Visible = false
            end

            -- Highlight / chams
            if flags["esp_chams"] then
                local fillCol     = flags["esp_fill_col"]     or Color3.fromRGB(255,60,90)
                local outlineCol  = flags["esp_outline_col"]  or Color3.new(1,1,1)
                local fillOpacity = (flags["esp_fill_opacity"] or 50) / 100
                d.highlight.Adornee          = char
                d.highlight.FillColor        = fillCol
                d.highlight.FillTransparency = 1 - fillOpacity
                d.highlight.OutlineColor     = outlineCol
                d.highlight.OutlineTransparency = 0
                d.highlight.Enabled          = true
            else
                d.highlight.Enabled = false
            end

        end

        -- Clean up left players
        for p, _ in pairs(_espData) do
            if not p.Parent then
                _visCache[p] = nil
                _visTick[p]  = nil
                removeESP(p)
            end
        end
    end))

    -- Hook player added/removed
    Players.PlayerAdded:Connect(function(p)
        p.CharacterRemoving:Connect(function()
            local d = _espData[p]
            if d then hideESP(d) end
        end)
    end)
    Players.PlayerRemoving:Connect(removeESP)

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            p.CharacterRemoving:Connect(function()
                local d = _espData[p]
                if d then hideESP(d) end
            end)
        end
    end
end

-- ============================================================
-- FREE CAM
-- ============================================================
do
    local Camera       = workspace.CurrentCamera
    local _fcActive    = false
    local _fcCF        = CFrame.new(0, 20, 0)
    local _fcYaw       = 0
    local _fcPitch     = 0
    local _fcConn      = nil
    local _fcInputConn = nil
    local _origCamType = nil
    local _origCamSubj = nil

    local _fcBV, _fcBG = nil, nil
    local function freezeChar(on)
        local char = LocalPlayer.Character; if not char then return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum  = char:FindFirstChildOfClass("Humanoid")
        if not root then return end
        if on then
            if hum then hum.PlatformStand = true end
            if not _fcBV then
                _fcBV = Instance.new("BodyVelocity")
                _fcBV.Velocity = Vector3.zero
                _fcBV.MaxForce = Vector3.new(1e5,1e5,1e5)
                _fcBV.P = 1e4
                _fcBV.Parent = root
            end
            if not _fcBG then
                _fcBG = Instance.new("BodyGyro")
                _fcBG.CFrame = root.CFrame
                _fcBG.MaxTorque = Vector3.new(1e5,1e5,1e5)
                _fcBG.P = 1e4
                _fcBG.Parent = root
            end
        else
            if hum then hum.PlatformStand = false end
            if _fcBV then _fcBV:Destroy(); _fcBV = nil end
            if _fcBG then _fcBG:Destroy(); _fcBG = nil end
        end
    end

    local function enableFreeCam()
        if _fcActive then return end
        _fcActive = true
        Camera = workspace.CurrentCamera
        _origCamType = Camera.CameraType
        _origCamSubj = Camera.CameraSubject
        -- Seed position from current camera
        _fcCF = Camera.CFrame
        local rx, ry, rz = _fcCF:ToEulerAnglesYXZ()
        _fcYaw   = ry
        _fcPitch = rx
        Camera.CameraType = Enum.CameraType.Scriptable
        freezeChar(true)
        -- Lock mouse
        UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
        -- Mouse delta -> yaw/pitch
        _fcInputConn = UserInputService.InputChanged:Connect(function(i)
            if not _fcActive then return end
            if i.UserInputType == Enum.UserInputType.MouseMovement then
                local sens = 0.003
                _fcYaw   = _fcYaw   - i.Delta.X * sens
                _fcPitch = math.clamp(_fcPitch - i.Delta.Y * sens, -math.pi/2 + 0.01, math.pi/2 - 0.01)
            end
        end)
        -- RenderStepped: move + apply CFrame
        _fcConn = RunService.RenderStepped:Connect(function(dt)
            if not _fcActive then return end
            Camera = workspace.CurrentCamera
            local speed = (ApexEngine.Flags["m_freecam_speed"] or 50) * dt
            -- Shift = 3x boost
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then speed = speed * 3 end
            local cf = CFrame.new(_fcCF.Position) * CFrame.Angles(0, _fcYaw, 0) * CFrame.Angles(_fcPitch, 0, 0)
            local fwd   = cf.LookVector
            local right = cf.RightVector
            local up    = Vector3.new(0, 1, 0)
            local move  = Vector3.new(0, 0, 0)
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + fwd   end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - fwd   end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + right end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - right end
            if UserInputService:IsKeyDown(Enum.KeyCode.E) then move = move + up    end
            if UserInputService:IsKeyDown(Enum.KeyCode.Q) then move = move - up    end
            if move.Magnitude > 0.001 then
                _fcCF = CFrame.new(_fcCF.Position + move.Unit * speed)
            end
            Camera.CFrame = CFrame.new(_fcCF.Position) * CFrame.Angles(0, _fcYaw, 0) * CFrame.Angles(_fcPitch, 0, 0)
        end)
    end

    local function disableFreeCam()
        if not _fcActive then return end
        _fcActive = false
        if _fcConn      then _fcConn:Disconnect();      _fcConn      = nil end
        if _fcInputConn then _fcInputConn:Disconnect(); _fcInputConn = nil end
        UserInputService.MouseBehavior = Enum.MouseBehavior.Default
        freezeChar(false)
        Camera = workspace.CurrentCamera
        Camera.CameraType    = _origCamType or Enum.CameraType.Custom
        Camera.CameraSubject = _origCamSubj
    end

    -- Watch flag changes
    local _prevFC = false
    trackConnection(RunService.Heartbeat:Connect(function()
        local cur = ApexEngine.Flags["m_freecam"] == true
        if cur == _prevFC then return end
        _prevFC = cur
        if cur then enableFreeCam() else disableFreeCam() end
    end))

    -- Disable on character respawn (camera subject resets)
    LocalPlayer.CharacterAdded:Connect(function()
        if _fcActive then
            disableFreeCam()
            ApexEngine.Flags["m_freecam"] = false
        end
    end)
end

-- ============================================================
-- X-RAY
-- ============================================================
do
    local _xrayParts = {} -- part -> original LocalTransparencyModifier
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
        local char = LocalPlayer.Character
        if char then
            for _, v in ipairs(char:GetDescendants()) do
                if v:IsA("BasePart") then set[v] = true end
            end
        end
        return set
    end

    local function applyXray()
        local charParts = getCharParts()
        for _, v in ipairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") and not charParts[v] then
                if _xrayParts[v] == nil then
                    _xrayParts[v] = v.LocalTransparencyModifier
                end
                v.LocalTransparencyModifier = (ApexEngine.Flags["m_xray_trans"] or 85) / 100
            end
        end
    end

    local function removeXray()
        for part, orig in pairs(_xrayParts) do
            pcall(function() part.LocalTransparencyModifier = orig end)
        end
        table.clear(_xrayParts)
    end

    local _xrayTick = 0
    local _xrayKeyWas = false
    trackConnection(RunService.Heartbeat:Connect(function(dt)
        local enabled = ApexEngine.Flags["m_xray"] == true
        -- X-Ray keybind toggle
        local xrKey = ApexEngine.Flags["m_xray_key"]
        if xrKey and typeof(xrKey)=="EnumItem" and xrKey.EnumType==Enum.KeyCode then
            local held = UserInputService:IsKeyDown(xrKey)
            if held and not _xrayKeyWas then
                local w = _widgetRegistry["m_xray"]
                if w then w:Set(not ApexEngine.Flags["m_xray"]) end
                enabled = ApexEngine.Flags["m_xray"] == true
            end
            _xrayKeyWas = held
        end
        if enabled ~= _prevXray then
            _prevXray = enabled
            if not enabled then removeXray() end
        end
        if not enabled then return end
        _xrayTick += dt
        if _xrayTick < 0.5 then return end  -- re-scan every 0.5s for new parts
        _xrayTick = 0
        applyXray()
    end))
end

-- ============================================================
-- ZOOM
-- ============================================================
do
    local _origFOV = nil

    trackConnection(RunService.RenderStepped:Connect(function()
        local flags = ApexEngine.Flags
        if flags["m_zoom"] then
            if not _origFOV then _origFOV = workspace.CurrentCamera.FieldOfView end
            workspace.CurrentCamera.FieldOfView = flags["m_zoom_fov"] or 20
        else
            if _origFOV then
                workspace.CurrentCamera.FieldOfView = _origFOV
                _origFOV = nil
            end
        end
    end))
end

-- ============================================================
-- CROSSHAIR
-- ============================================================
do
    local chGui = Instance.new("ScreenGui")
    chGui.Name = "ApexCrosshair"
    chGui.ResetOnSpawn = false
    chGui.IgnoreGuiInset = true
    chGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    chGui.Parent = GetParentGui()

    local function makeLine()
        local f = Instance.new("Frame")
        f.BorderSizePixel = 0
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Parent = chGui
        return f
    end
    local chTop    = makeLine()
    local chBottom = makeLine()
    local chLeft   = makeLine()
    local chRight  = makeLine()

    trackConnection(RunService.RenderStepped:Connect(function()
        local flags = ApexEngine.Flags
        if not flags["crosshair_enabled"] then
            chTop.Visible=false; chBottom.Visible=false
            chLeft.Visible=false; chRight.Visible=false
            return
        end
        local cam = workspace.CurrentCamera
        local vp  = cam.ViewportSize
        local cx, cy = vp.X/2, vp.Y/2
        local gap   = flags["crosshair_gap"]   or 4
        local size  = flags["crosshair_size"]  or 8
        local thick = flags["crosshair_thick"] or 1
        local col   = flags["crosshair_col"]   or Color3.new(1,1,1)
        -- Top
        chTop.BackgroundColor3 = col
        chTop.Size     = UDim2.fromOffset(thick, size)
        chTop.Position = UDim2.fromOffset(cx, cy - gap - size/2)
        chTop.Visible  = true
        -- Bottom
        chBottom.BackgroundColor3 = col
        chBottom.Size     = UDim2.fromOffset(thick, size)
        chBottom.Position = UDim2.fromOffset(cx, cy + gap + size/2)
        chBottom.Visible  = true
        -- Left
        chLeft.BackgroundColor3 = col
        chLeft.Size     = UDim2.fromOffset(size, thick)
        chLeft.Position = UDim2.fromOffset(cx - gap - size/2, cy)
        chLeft.Visible  = true
        -- Right
        chRight.BackgroundColor3 = col
        chRight.Size     = UDim2.fromOffset(size, thick)
        chRight.Position = UDim2.fromOffset(cx + gap + size/2, cy)
        chRight.Visible  = true
    end))
end

-- ============================================================
-- SNAPLINE
-- ============================================================
do
    local snapGui = Instance.new("ScreenGui")
    snapGui.Name = "ApexSnapline"
    snapGui.ResetOnSpawn = false
    snapGui.IgnoreGuiInset = true
    snapGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    snapGui.Parent = GetParentGui()

    local snapLine = Instance.new("Frame")
    snapLine.BorderSizePixel = 0
    snapLine.AnchorPoint = Vector2.new(0, 0.5)
    snapLine.Visible = false
    snapLine.Parent = snapGui

    trackConnection(RunService.RenderStepped:Connect(function()
        local flags = ApexEngine.Flags
        if not flags["snap_enabled"] then snapLine.Visible = false; return end
        -- find closest enemy
        local cam = workspace.CurrentCamera
        local vp  = cam.ViewportSize
        local cx, cy = vp.X/2, vp.Y/2
        local best, bestDist = nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if p == LocalPlayer then continue end
            local char = p.Character
            local hum  = char and char:FindFirstChildOfClass("Humanoid")
            local head = char and char:FindFirstChild("Head")
            if hum and hum.Health > 0 and head then
                local sp, onSc = cam:WorldToViewportPoint(head.Position)
                if onSc and sp.Z > 0 then
                    local d = math.sqrt((sp.X-cx)^2+(sp.Y-cy)^2)
                    if d < bestDist then bestDist=d; best={sp=sp} end
                end
            end
        end
        if not best then snapLine.Visible=false; return end
        local tx, ty = best.sp.X, best.sp.Y
        local origin = flags["snap_origin"] or "Bottom"
        local ox = cx
        local oy = origin == "Center" and cy or vp.Y
        local dx, dy = tx-ox, ty-oy
        local len = math.sqrt(dx*dx+dy*dy)
        if len < 1 then snapLine.Visible=false; return end
        local col   = flags["snap_col"]   or Color3.fromRGB(255,200,0)
        local thick = flags["snap_thick"] or 1
        snapLine.BackgroundColor3 = col
        snapLine.Position  = UDim2.fromOffset(ox, oy)
        snapLine.Size      = UDim2.fromOffset(len, thick)
        snapLine.Rotation  = math.deg(math.atan2(dy, dx))
        snapLine.Visible   = true
    end))
end

-- ============================================================
-- CAMLOCK
-- ============================================================
do
    trackConnection(RunService.RenderStepped:Connect(function(dt)
        local flags = ApexEngine.Flags
        if not flags["ab_camlock"] then return end
        if not isBindHeld(flags["ab_camlock_key"] or Enum.KeyCode.F) then return end
        local cam = workspace.CurrentCamera
        local vp  = cam.ViewportSize
        local cx, cy = vp.X/2, vp.Y/2
        local best, bestDist = nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if p == LocalPlayer then continue end
            local char = p.Character
            local hum  = char and char:FindFirstChildOfClass("Humanoid")
            local head = char and char:FindFirstChild("Head")
            if hum and hum.Health > 0 and head then
                local sp, onSc = cam:WorldToViewportPoint(head.Position)
                if onSc and sp.Z > 0 then
                    local d = math.sqrt((sp.X-cx)^2+(sp.Y-cy)^2)
                    if d < bestDist then bestDist=d; best=head end
                end
            end
        end
        if not best then return end
        local targetPos = best.Position
        -- velocity prediction
        local hroot = best.Parent and best.Parent:FindFirstChild("HumanoidRootPart")
        if hroot then
            targetPos = targetPos + hroot.AssemblyLinearVelocity * ((flags["ab_camlock_smooth"] or 10) * 0.012)
        end
        local smooth = math.clamp((flags["ab_camlock_smooth"] or 10) / 50, 0.01, 1)
        local w = cam.CFrame
        cam.CFrame = w:Lerp(CFrame.lookAt(w.Position, targetPos), math.clamp(1-smooth, 0.01, 0.99))
    end))
end

-- ============================================================
-- FIRE RATE CHANGER
-- ============================================================
do
    -- We gate rapid fire calls by the configured RPM interval.
    -- The hook already fires the shot; we just suppress extra calls that come
    -- in faster than the configured rate by tracking time between shots.
    -- This works by hooking into the existing GunFire hook via a shared flag.
    -- We expose _frCooldown so the GunFire hook can read it.
    getgenv()._apexFRCooldown = 0
    trackConnection(RunService.Heartbeat:Connect(function()
        local flags = ApexEngine.Flags
        if flags["fr_enabled"] then
            local rpm = flags["fr_rpm"] or 600
            getgenv()._apexFRCooldown = 60 / rpm
        else
            getgenv()._apexFRCooldown = 0
        end
    end))
end

-- ============================================================
-- FOV CHANGER
-- ============================================================
do
    local _origFovChanger = nil
    trackConnection(RunService.RenderStepped:Connect(function()
        local flags = ApexEngine.Flags
        if flags["w_fovchanger"] then
            if not _origFovChanger then
                _origFovChanger = workspace.CurrentCamera.FieldOfView
            end
            workspace.CurrentCamera.FieldOfView = flags["w_customfov"] or 70
        else
            if _origFovChanger then
                workspace.CurrentCamera.FieldOfView = _origFovChanger
                _origFovChanger = nil
            end
        end
    end))
end

-- ============================================================
-- NO CLIP
-- ============================================================
do
    local _ncConn = nil
    local _prevNC = false
    trackConnection(RunService.Heartbeat:Connect(function()
        local cur = ApexEngine.Flags["m_noclip"] == true
        if cur == _prevNC then return end
        _prevNC = cur
        if cur then
            _ncConn = RunService.Stepped:Connect(function()
                local char = LocalPlayer.Character
                if not char then return end
                for _, p in ipairs(char:GetDescendants()) do
                    if p:IsA("BasePart") then
                        p.CanCollide = false
                    end
                end
            end)
        else
            if _ncConn then _ncConn:Disconnect(); _ncConn = nil end
            local char = LocalPlayer.Character
            if char then
                for _, p in ipairs(char:GetDescendants()) do
                    if p:IsA("BasePart") then
                        p.CanCollide = true
                    end
                end
            end
        end
    end))
end

-- ============================================================
-- FLY
-- ============================================================
do
    local _flyConn    = nil
    local _flyInput   = nil
    local _flyActive  = false
    local _flyBV      = nil
    local _flyYaw     = 0
    local _flyPitch   = 0

    local function enableFly()
        if _flyActive then return end
        _flyActive = true
        local char = LocalPlayer.Character
        if not char then _flyActive=false; return end
        local root = char:FindFirstChild("HumanoidRootPart")
        local hum  = char:FindFirstChildOfClass("Humanoid")
        if not root or not hum then _flyActive=false; return end
        hum.PlatformStand = true
        -- BodyVelocity for movement
        local bv = Instance.new("BodyVelocity")
        bv.Velocity = Vector3.new(0,0,0)
        bv.MaxForce = Vector3.new(1e5,1e5,1e5)
        bv.Parent = root
        _flyBV = bv
        -- BodyGyro to hold orientation
        local bg = Instance.new("BodyGyro")
        bg.MaxTorque = Vector3.new(1e5,1e5,1e5)
        bg.D = 100
        bg.Parent = root
        _flyInput = UserInputService.InputChanged:Connect(function(i)
            if not _flyActive then return end
            if i.UserInputType == Enum.UserInputType.MouseMovement then
                _flyYaw   = _flyYaw   - i.Delta.X * 0.003
                _flyPitch = math.clamp(_flyPitch - i.Delta.Y * 0.003, -math.pi/2+0.01, math.pi/2-0.01)
            end
        end)
        _flyConn = RunService.RenderStepped:Connect(function(dt)
            if not _flyActive then return end
            local speed = (ApexEngine.Flags["m_flyspeed"] or 20)
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then speed = speed * 2 end
            local cf    = CFrame.Angles(0, _flyYaw, 0) * CFrame.Angles(_flyPitch, 0, 0)
            local fwd   = cf.LookVector
            local right = cf.RightVector
            local up    = Vector3.new(0,1,0)
            local move  = Vector3.new(0,0,0)
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then move = move + fwd   end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then move = move - fwd   end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then move = move + right end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then move = move - right end
            if UserInputService:IsKeyDown(Enum.KeyCode.E) then move = move + up    end
            if UserInputService:IsKeyDown(Enum.KeyCode.Q) then move = move - up    end
            if _flyBV then
                _flyBV.Velocity = move.Magnitude > 0.001 and move.Unit * speed or Vector3.new(0,0,0)
            end
            if bg and bg.Parent then
                bg.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, _flyYaw, 0)
            end
        end)
    end

    local function disableFly()
        if not _flyActive then return end
        _flyActive = false
        if _flyConn  then _flyConn:Disconnect();  _flyConn  = nil end
        if _flyInput then _flyInput:Disconnect(); _flyInput = nil end
        if _flyBV    then _flyBV:Destroy();       _flyBV    = nil end
        local char = LocalPlayer.Character
        if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then hum.PlatformStand = false end
            local root = char:FindFirstChild("HumanoidRootPart")
            if root then
                for _, v in ipairs(root:GetChildren()) do
                    if v:IsA("BodyGyro") or v:IsA("BodyVelocity") then v:Destroy() end
                end
            end
        end
    end

    local _prevFly = false
    trackConnection(RunService.Heartbeat:Connect(function()
        local cur = ApexEngine.Flags["m_fly"] == true
        if cur == _prevFly then return end
        _prevFly = cur
        if cur then enableFly() else disableFly() end
    end))
    LocalPlayer.CharacterAdded:Connect(function()
        if _flyActive then disableFly(); ApexEngine.Flags["m_fly"]=false end
    end)
end

-- ============================================================
-- SPECTATE
-- ============================================================
do
    local _prevSpec = false
    trackConnection(RunService.Heartbeat:Connect(function()
        local flags = ApexEngine.Flags
        if not flags["m_spectate"] then
            if _prevSpec then
                local cam = workspace.CurrentCamera
                local char = LocalPlayer.Character
                local hum  = char and char:FindFirstChildOfClass("Humanoid")
                if hum then cam.CameraSubject = hum end
                cam.CameraType = Enum.CameraType.Custom
                _prevSpec = false
            end
            return
        end
        _prevSpec = true
        local target = flags["m_spectate_target"]
        if not target or target == "" then return end
        local cam = workspace.CurrentCamera
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and (p.Name:lower() == target:lower() or p.DisplayName:lower() == target:lower()) then
                local char = p.Character
                local hum  = char and char:FindFirstChildOfClass("Humanoid")
                if hum and cam.CameraSubject ~= hum then
                    cam.CameraSubject = hum
                    cam.CameraType = Enum.CameraType.Follow
                end
                return
            end
        end
    end))
end

-- ============================================================
-- INSTANT BULLET (hook extension — adds to existing GunFire hook)
-- ============================================================
-- Handled inside the existing _saHooked block via flags["instant_bullet"]
-- We patch the hook to also check instant_bullet:
do
    -- The existing hook already fires; we extend it by watching the flag.
    -- Instant bullet is applied inside the hookfunction via args[1] redirect.
    -- We add a post-hook watcher that modifies args[1] (muzzle pos) to near target.
    -- Since hookfunction is already set, we use a flag check inside the existing hook.
    -- The existing hook block checks flags["always_headshot"] — we piggyback instant_bullet there.
    -- No additional code needed here; the hook block below is updated.
end

-- ============================================================
-- OMNI SPRINT
-- ============================================================
do
    -- Directly set WalkSpeed every Heartbeat while enabled.
    -- The bonus slider adds extra speed on top of the game's sprint speed (20).
    trackConnection(RunService.Heartbeat:Connect(function()
        local flags = ApexEngine.Flags
        if not flags["m_omnisprint"] then return end
        local char = LocalPlayer.Character
        local hum  = char and char:FindFirstChildOfClass("Humanoid")
        if not hum or hum.Health <= 0 then return end
        hum.WalkSpeed = 20 + (flags["m_omnisprint_bonus"] or 0)
    end))
end

-- ============================================================
-- WORLD ESP: C4 + ROCKETS (extended)
-- ============================================================
do
    local _c4Cache    = {} -- id -> {pos, expireAt}
    local _rocketData = {} -- id -> {pos, expireAt, blast}
    local _rocketFolders = {"FiredRockets","SpawnedRockets","Rockets"}

    local function playAlertSound(dist)
        local vol = math.clamp(1 - dist/500, 0.1, 1)
        local snd = Instance.new("Sound")
        snd.SoundId = "rbxassetid://9125402735"
        snd.Volume  = vol
        snd.Parent  = workspace
        snd:Play()
        game:GetService("Debris"):AddItem(snd, 2)
    end

    local _c4Gui = Instance.new("ScreenGui")
    _c4Gui.Name = "ApexC4ESP"
    _c4Gui.ResetOnSpawn = false
    _c4Gui.IgnoreGuiInset = true
    _c4Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    _c4Gui.Parent = GetParentGui()

    local _c4Labels = {}
    local function getC4Label(id)
        if not _c4Labels[id] then
            local bg = Instance.new("Frame")
            bg.BackgroundColor3 = Color3.new(0,0,0)
            bg.BackgroundTransparency = 0.5
            bg.BorderSizePixel = 0
            bg.AutomaticSize = Enum.AutomaticSize.XY
            bg.Parent = _c4Gui
            local lbl = Instance.new("TextLabel")
            lbl.BackgroundTransparency = 1
            lbl.Font = Enum.Font.GothamBold
            lbl.TextSize = 11
            lbl.TextStrokeTransparency = 0.4
            lbl.TextStrokeColor3 = Color3.new(0,0,0)
            lbl.AutomaticSize = Enum.AutomaticSize.XY
            lbl.Parent = bg
            _c4Labels[id] = {bg=bg, lbl=lbl}
        end
        return _c4Labels[id]
    end
    local function hideC4Label(id)
        local e = _c4Labels[id]
        if e then e.bg.Visible = false end
    end
    local function placeC4Label(id, worldPos, text, col)
        local cam = workspace.CurrentCamera
        local sp, onSc = cam:WorldToViewportPoint(worldPos)
        if not onSc or sp.Z <= 0 then hideC4Label(id); return end
        local e = getC4Label(id)
        e.lbl.Text = text
        e.lbl.TextColor3 = col
        e.bg.Position = UDim2.fromOffset(sp.X, sp.Y)
        e.bg.Visible = true
    end

    trackConnection(RunService.RenderStepped:Connect(function()
        local flags = ApexEngine.Flags
        local cam   = workspace.CurrentCamera
        local camPos = cam.CFrame.Position
        local t = os.clock()
        local drawn = {}

        -- C4
        if flags["wesp_c4"] then
            local c4folder = workspace:FindFirstChild("PlacedC4")
            if c4folder then
                for _, obj in ipairs(c4folder:GetChildren()) do
                    local pos = obj:IsA("BasePart") and obj.Position
                        or (obj.PrimaryPart and obj.PrimaryPart.Position)
                    if pos then
                        local id = "c4_"..obj:GetDebugId()
                        if not _c4Cache[id] then
                            _c4Cache[id] = {pos=pos, expireAt=t+30}
                            if flags["wesp_c4_alert"] then
                                task.spawn(playAlertSound, (pos-camPos).Magnitude)
                            end
                        else
                            _c4Cache[id].pos = pos
                        end
                    end
                end
            end
            for id, data in pairs(_c4Cache) do
                local remaining = data.expireAt - t
                if remaining > 0 then
                    drawn[id] = true
                    local dist = math.floor((data.pos-camPos).Magnitude)
                    placeC4Label(id, data.pos,
                        string.format("C4 [%dm | %.1fs]", dist, remaining),
                        Color3.fromRGB(255,60,60))
                else
                    _c4Cache[id] = nil
                    hideC4Label(id)
                end
            end
        end

        -- Rockets
        if flags["wesp_rockets"] then
            for _, fname in ipairs(_rocketFolders) do
                local folder = workspace:FindFirstChild(fname)
                if folder then
                    for _, obj in ipairs(folder:GetChildren()) do
                        local pos = obj:IsA("BasePart") and obj.Position
                            or (obj.PrimaryPart and obj.PrimaryPart.Position)
                        if pos then
                            local id = "rkt_"..obj:GetDebugId()
                            if not _rocketData[id] then
                                _rocketData[id] = {pos=pos, expireAt=t+15, blast=false}
                            else
                                _rocketData[id].pos = pos
                            end
                        end
                    end
                end
            end
            for id, data in pairs(_rocketData) do
                local remaining = data.expireAt - t
                if remaining > 0 then
                    drawn[id] = true
                    local dist = math.floor((data.pos-camPos).Magnitude)
                    local label
                    if flags["wesp_rocket_timer"] then
                        label = string.format("ROCKET [%dm | %.1fs]", dist, remaining)
                    else
                        label = string.format("ROCKET [%dm]", dist)
                    end
                    placeC4Label(id, data.pos, label, Color3.fromRGB(255,150,40))
                else
                    _rocketData[id] = nil
                    hideC4Label(id)
                end
            end
        end

        -- Hide stale
        for id in pairs(_c4Labels) do
            if not drawn[id] then hideC4Label(id) end
        end
    end))
end

-- ============================================================
-- VIEWMODEL CHANGER
-- ============================================================
do
    local RS = game:GetService("ReplicatedStorage")
    local VM_NAMES = {
        "AHammer_VM","APC9_VM","Bandage_VM","BreachHook_VM","C4_VM",
        "Hammer_VM","HealSpray_VM","IHammer_VM","ImpPistol_VM","ImprovisedExplosive_VM",
        "JackHammer_VM","MTAC_VM","MtacS_VM","PrimitivePistol_VM","PrimitiveRifle_VM",
        "Prototype-57_VM","R80_VM","RocketLauncher_VM","SHammer_VM","SR-96_VM",
        "SyntheticBandage_VM","Syringe_VM","TrackerGrenade_VM","VintageSmg_VM","Viper_VM",
    }
    local VM_COLORS = {
        Cyan=Color3.fromRGB(0,255,255), White=Color3.fromRGB(255,255,255),
        Black=Color3.fromRGB(0,0,0), Red=Color3.fromRGB(255,0,0),
        Lime=Color3.fromRGB(0,255,0), Blue=Color3.fromRGB(0,0,255),
        Yellow=Color3.fromRGB(255,255,0), Magenta=Color3.fromRGB(255,0,255),
        Orange=Color3.fromRGB(255,128,0), Pink=Color3.fromRGB(255,105,180),
        Purple=Color3.fromRGB(128,0,128), Teal=Color3.fromRGB(0,128,128),
        Gold=Color3.fromRGB(255,215,0), Silver=Color3.fromRGB(192,192,192),
        ["Hot Pink"]=Color3.fromRGB(255,20,147), ["Electric Blue"]=Color3.fromRGB(0,120,255),
        ["Bright Red"]=Color3.fromRGB(255,30,30), ["Bright Green"]=Color3.fromRGB(30,255,30),
        ["Bright Blue"]=Color3.fromRGB(30,30,255), ["Dark Red"]=Color3.fromRGB(139,0,0),
        ["Dark Green"]=Color3.fromRGB(0,100,0), ["Dark Blue"]=Color3.fromRGB(0,0,139),
        Coral=Color3.fromRGB(255,127,80), Lavender=Color3.fromRGB(230,190,255),
    }
    -- saved originals: vm name -> { part -> {Color3, Material, Transparency} }
    local _vmOrig = {}

    local function getVMParts(name)
        local model = RS:FindFirstChild(name)
        if not model then return {} end
        local parts = {}
        for _, v in ipairs(model:GetDescendants()) do
            if v:IsA("BasePart") then parts[#parts+1] = v end
        end
        return parts
    end

    local VM_MAT_MAP = {
        ["Forcefield"] = Enum.Material.ForceField,
        ["Neon"] = Enum.Material.Neon,
        ["Glass"] = Enum.Material.Glass,
        ["SmoothPlastic"] = Enum.Material.SmoothPlastic,
        ["Metal"] = Enum.Material.Metal,
        ["DiamondPlate"] = Enum.Material.DiamondPlate,
        ["Granite"] = Enum.Material.Granite,
        ["Marble"] = Enum.Material.Marble,
        ["Brick"] = Enum.Material.Brick,
        ["Wood"] = Enum.Material.Wood,
        ["WoodPlanks"] = Enum.Material.WoodPlanks,
        ["Cobblestone"] = Enum.Material.Cobblestone,
        ["CorrodedMetal"] = Enum.Material.CorrodedMetal,
        ["Ice"] = Enum.Material.Ice,
        ["Fabric"] = Enum.Material.Fabric,
        ["Sand"] = Enum.Material.Sand,
        ["Sandstone"] = Enum.Material.Sandstone,
        ["Slate"] = Enum.Material.Slate,
        ["Concrete"] = Enum.Material.Concrete,
        ["Foil"] = Enum.Material.Foil,
        ["Pebble"] = Enum.Material.Pebble,
        ["Rock"] = Enum.Material.Rock,
        ["Grass"] = Enum.Material.Grass,
        ["LeafyGrass"] = Enum.Material.LeafyGrass,
    }

    local function applyVM()
        local flags = ApexEngine.Flags
        local mat = VM_MAT_MAP[flags["vm_material"] or "Forcefield"] or Enum.Material.ForceField
        local col = VM_COLORS[flags["vm_color"] or "Cyan"] or Color3.fromRGB(0,255,255)
        local trans = (flags["vm_transparency"] or 0) / 100
        -- Apply to RS templates
        for _, name in ipairs(VM_NAMES) do
            for _, p in ipairs(getVMParts(name)) do
                if not _vmOrig[p] then
                    _vmOrig[p] = { Color3=p.Color, Material=p.Material, Transparency=p.Transparency }
                end
                pcall(function() p.Color=col; p.Material=mat; p.Transparency=trans end)
            end
        end
        -- Also apply to any equipped tool's descendants (game clones from RS on equip)
        local char = LocalPlayer.Character
        if char then
            for _, child in ipairs(char:GetChildren()) do
                if child:IsA("Tool") then
                    for _, p in ipairs(child:GetDescendants()) do
                        if p:IsA("BasePart") then
                            if not _vmOrig[p] then
                                _vmOrig[p] = { Color3=p.Color, Material=p.Material, Transparency=p.Transparency }
                            end
                            pcall(function() p.Color=col; p.Material=mat; p.Transparency=trans end)
                        end
                    end
                end
            end
        end
    end

    local function restoreVM()
        for part, orig in pairs(_vmOrig) do
            pcall(function()
                part.Color = orig.Color3
                part.Material = orig.Material
                part.Transparency = orig.Transparency
            end)
        end
        table.clear(_vmOrig)
    end

    local _prevVM = false
    local _prevMat, _prevCol, _prevTrans
    trackConnection(RunService.Heartbeat:Connect(function()
        local flags = ApexEngine.Flags
        local enabled = flags["vm_enabled"] == true
        if not enabled then
            if _prevVM then restoreVM() end
            _prevVM = false
            _prevMat, _prevCol, _prevTrans = nil, nil, nil
            return
        end
        local mat   = flanvgs["vm_material"] or "Forcefield"
        local col   = flags["vm_color"] or "Cyan"
        local trans = flags["vm_transparency"] or 0
        if not _prevVM or mat ~= _prevMat or col ~= _prevCol or trans ~= _prevTrans then
            _prevVM, _prevMat, _prevCol, _prevTrans = true, mat, col, trans
            table.clear(_vmOrig)  -- force re-save so game-reset parts get re-applied
            applyVM()
        end
    end))
    -- Re-apply whenever a tool is equipped (game resets RS parts on equip)
    local function onCharAdded(char)
        table.clear(_vmOrig)
        char.ChildAdded:Connect(function(child)
            if child:IsA("Tool") and ApexEngine.Flags["vm_enabled"] then
                task.defer(applyVM)
            end
        end)
        if ApexEngine.Flags["vm_enabled"] then
            task.defer(applyVM)
        end
    end
    LocalPlayer.CharacterAdded:Connect(onCharAdded)
    if LocalPlayer.Character then onCharAdded(LocalPlayer.Character) end
end

return ApexEngine
