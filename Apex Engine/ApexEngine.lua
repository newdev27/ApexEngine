-- APEXENGINE.lua
-- Version: 17.1 | Build: Project Apex | Full Build

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local Config = {
	BrandTitle = "Project Apex | Full Build",
	ThemeAccent = Color3.fromRGB(220, 38, 78),
	PanelBg = Color3.fromRGB(18, 20, 26),
	CardBg = Color3.fromRGB(26, 29, 38),
	TextColor = Color3.fromRGB(240, 244, 248),
	MutedText = Color3.fromRGB(165, 174, 190),
	HealthBarHeight = 4,
	HealthBarGap = 4,
	HealthTextGap = 3,
	EspUpdateInterval = 0.03,
}

local function safeCall(fn, ...)
	if type(fn) == "function" then
		return pcall(fn, ...)
	end
	return false, "Function is nil"
end

local existingGui = CoreGui:FindFirstChild("APEXENGINE_GUI")
if existingGui then
	existingGui:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "APEXENGINE_GUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.DisplayOrder = 100
ScreenGui.Parent = CoreGui

local function addCorner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 6)
	c.Parent = parent
	return c
end

local function addStroke(parent, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color or Color3.fromRGB(45, 50, 65)
	s.Thickness = thickness or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = parent
	return s
end

-- 1. LOADING SCREEN (Cleanly separated brand title & progress bar)
local LoadingFrame = Instance.new("Frame")
LoadingFrame.Name = "LoadingScreen"
LoadingFrame.Size = UDim2.fromScale(1, 1)
LoadingFrame.BackgroundColor3 = Color3.fromRGB(12, 13, 17)
LoadingFrame.BorderSizePixel = 0
LoadingFrame.ZIndex = 50
LoadingFrame.Parent = ScreenGui

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "BrandTitle"
TitleLabel.Size = UDim2.new(0.8, 0, 0, 36)
TitleLabel.Position = UDim2.fromScale(0.5, 0.42)
TitleLabel.AnchorPoint = Vector2.new(0.5, 0.5)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = Config.BrandTitle
TitleLabel.TextColor3 = Config.TextColor
TitleLabel.TextSize = 22
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.ZIndex = 52
TitleLabel.Parent = LoadingFrame

local BarTrack = Instance.new("Frame")
BarTrack.Name = "LoadingTrack"
BarTrack.Size = UDim2.new(0.42, 0, 0, 8)
BarTrack.Position = UDim2.fromScale(0.5, 0.50)
BarTrack.AnchorPoint = Vector2.new(0.5, 0.5)
BarTrack.BackgroundColor3 = Color3.fromRGB(32, 35, 44)
BarTrack.BorderSizePixel = 0
BarTrack.ClipsDescendants = true
BarTrack.ZIndex = 52
BarTrack.Parent = LoadingFrame
addCorner(BarTrack, 4)

local BarFill = Instance.new("Frame")
BarFill.Name = "LoadingFill"
BarFill.Size = UDim2.fromScale(0, 1)
BarFill.Position = UDim2.fromScale(0, 0)
BarFill.BackgroundColor3 = Config.ThemeAccent
BarFill.BorderSizePixel = 0
BarFill.ZIndex = 53
BarFill.Parent = BarTrack
addCorner(BarFill, 4)

-- 2. KEY SYSTEM UI (Never hangs permanently on "Verifying")
local KeyFrame = Instance.new("Frame")
KeyFrame.Name = "KeySystem"
KeyFrame.Size = UDim2.fromOffset(360, 196)
KeyFrame.Position = UDim2.fromScale(0.5, 0.5)
KeyFrame.AnchorPoint = Vector2.new(0.5, 0.5)
KeyFrame.BackgroundColor3 = Config.PanelBg
KeyFrame.BorderSizePixel = 0
KeyFrame.Visible = false
KeyFrame.ZIndex = 40
KeyFrame.Parent = ScreenGui
addCorner(KeyFrame, 8)
addStroke(KeyFrame)

local KeyTitle = Instance.new("TextLabel")
KeyTitle.Size = UDim2.new(1, -24, 0, 28)
KeyTitle.Position = UDim2.fromOffset(12, 12)
KeyTitle.BackgroundTransparency = 1
KeyTitle.Text = Config.BrandTitle
KeyTitle.TextColor3 = Config.TextColor
KeyTitle.Font = Enum.Font.GothamBold
KeyTitle.TextSize = 15
KeyTitle.TextXAlignment = Enum.TextXAlignment.Left
KeyTitle.ZIndex = 41
KeyTitle.Parent = KeyFrame

local KeyInput = Instance.new("TextBox")
KeyInput.Size = UDim2.new(1, -24, 0, 38)
KeyInput.Position = UDim2.fromOffset(12, 48)
KeyInput.BackgroundColor3 = Config.CardBg
KeyInput.BorderSizePixel = 0
KeyInput.PlaceholderText = "Enter key..."
KeyInput.PlaceholderColor3 = Config.MutedText
KeyInput.Text = ""
KeyInput.TextColor3 = Config.TextColor
KeyInput.Font = Enum.Font.Gotham
KeyInput.TextSize = 14
KeyInput.ClearTextOnFocus = false
KeyInput.ZIndex = 41
KeyInput.Parent = KeyFrame
addCorner(KeyInput, 6)

local VerifyButton = Instance.new("TextButton")
VerifyButton.Size = UDim2.new(1, -24, 0, 38)
VerifyButton.Position = UDim2.fromOffset(12, 96)
VerifyButton.BackgroundColor3 = Config.ThemeAccent
VerifyButton.BorderSizePixel = 0
VerifyButton.Text = "Verify Key"
VerifyButton.TextColor3 = Color3.fromRGB(255, 255, 255)
VerifyButton.Font = Enum.Font.GothamBold
VerifyButton.TextSize = 14
VerifyButton.ZIndex = 41
VerifyButton.Parent = KeyFrame
addCorner(VerifyButton, 6)

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, -24, 0, 24)
StatusLabel.Position = UDim2.fromOffset(12, 144)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Ready"
StatusLabel.TextColor3 = Config.MutedText
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.TextSize = 13
StatusLabel.TextXAlignment = Enum.TextXAlignment.Left
StatusLabel.ZIndex = 41
StatusLabel.Parent = KeyFrame

-- 3. MAIN HUB UI
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainHub"
MainFrame.Size = UDim2.fromOffset(380, 220)
MainFrame.Position = UDim2.fromScale(0.5, 0.5)
MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
MainFrame.BackgroundColor3 = Config.PanelBg
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.ZIndex = 20
MainFrame.Parent = ScreenGui
addCorner(MainFrame, 8)
addStroke(MainFrame)

local MainHeader = Instance.new("TextLabel")
MainHeader.Size = UDim2.new(1, -24, 0, 30)
MainHeader.Position = UDim2.fromOffset(12, 10)
MainHeader.BackgroundTransparency = 1
MainHeader.Text = Config.BrandTitle
MainHeader.TextColor3 = Config.TextColor
MainHeader.Font = Enum.Font.GothamBold
MainHeader.TextSize = 15
MainHeader.TextXAlignment = Enum.TextXAlignment.Left
MainHeader.ZIndex = 21
MainHeader.Parent = MainFrame

local EspToggleBtn = Instance.new("TextButton")
EspToggleBtn.Size = UDim2.new(1, -24, 0, 38)
EspToggleBtn.Position = UDim2.fromOffset(12, 50)
EspToggleBtn.BackgroundColor3 = Color3.fromRGB(35, 130, 80)
EspToggleBtn.BorderSizePixel = 0
EspToggleBtn.Text = "ESP: ON"
EspToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
EspToggleBtn.Font = Enum.Font.GothamBold
EspToggleBtn.TextSize = 14
EspToggleBtn.ZIndex = 21
EspToggleBtn.Parent = MainFrame
addCorner(EspToggleBtn, 6)

local EspEnabled = true
EspToggleBtn.MouseButton1Click:Connect(function()
	EspEnabled = not EspEnabled
	EspToggleBtn.Text = EspEnabled and "ESP: ON" or "ESP: OFF"
	EspToggleBtn.BackgroundColor3 = EspEnabled and Color3.fromRGB(35, 130, 80) or Color3.fromRGB(90, 35, 45)
end)

-- 4. ESP (Horizontal Health Bar UNDER box + Health Text below)
local EspContainer = Instance.new("Folder")
EspContainer.Name = "EspElements"
EspContainer.Parent = ScreenGui

local EspObjects = {}

local function getOrCreateEsp(player)
	if EspObjects[player] then
		return EspObjects[player]
	end

	local root = Instance.new("Frame")
	root.Name = player.Name .. "_ESP"
	root.BackgroundTransparency = 1
	root.Visible = false
	root.ZIndex = 10
	root.Parent = EspContainer

	local box = Instance.new("Frame")
	box.Name = "Box"
	box.BackgroundTransparency = 1
	box.BorderSizePixel = 1
	box.BorderColor3 = Color3.fromRGB(255, 255, 255)
	box.ZIndex = 10
	box.Parent = root

	local barBg = Instance.new("Frame")
	barBg.Name = "HealthBarBg"
	barBg.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
	barBg.BorderSizePixel = 1
	barBg.BorderColor3 = Color3.fromRGB(0, 0, 0)
	barBg.ZIndex = 11
	barBg.Parent = root

	local barFill = Instance.new("Frame")
	barFill.Name = "HealthBarFill"
	barFill.BackgroundColor3 = Color3.fromRGB(80, 255, 110)
	barFill.BorderSizePixel = 0
	barFill.ZIndex = 12
	barFill.Parent = barBg

	local hpLabel = Instance.new("TextLabel")
	hpLabel.Name = "HealthText"
	hpLabel.BackgroundTransparency = 1
	hpLabel.TextColor3 = Color3.fromRGB(80, 255, 110)
	hpLabel.Font = Enum.Font.GothamBold
	hpLabel.TextSize = 12
	hpLabel.TextStrokeTransparency = 0.25
	hpLabel.ZIndex = 12
	hpLabel.Parent = root

	EspObjects[player] = {
		root = root,
		box = box,
		barBg = barBg,
		barFill = barFill,
		hpLabel = hpLabel,
	}
	return EspObjects[player]
end

local function removeEsp(player)
	local entry = EspObjects[player]
	if entry then
		entry.root:Destroy()
		EspObjects[player] = nil
	end
end

Players.PlayerRemoving:Connect(removeEsp)

local function updateEsp()
	if not EspEnabled then
		for _, entry in pairs(EspObjects) do
			entry.root.Visible = false
		end
		return
	end

	Camera = workspace.CurrentCamera
	if not Camera then return end

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			local char = player.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local entry = getOrCreateEsp(player)

			if hrp and hum and hum.Health > 0 then
				local topPos, topOnScreen = Camera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3.2, 0))
				local botPos, botOnScreen = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3.6, 0))

				if topOnScreen or botOnScreen then
					local height = math.clamp(math.abs(botPos.Y - topPos.Y), 16, 400)
					local width = math.clamp(height * 0.58, 12, 260)
					local centerX = (topPos.X + botPos.X) * 0.5
					local boxX = math.floor(centerX - width * 0.5)
					local boxY = math.floor(math.min(topPos.Y, botPos.Y))

					local hpRatio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
					local barY = boxY + height + Config.HealthBarGap

					entry.root.Visible = true
					entry.box.Position = UDim2.fromOffset(boxX, boxY)
					entry.box.Size = UDim2.fromOffset(width, height)

					entry.barBg.Position = UDim2.fromOffset(boxX, barY)
					entry.barBg.Size = UDim2.fromOffset(width, Config.HealthBarHeight)

					entry.barFill.Position = UDim2.fromOffset(0, 0)
					entry.barFill.Size = UDim2.fromScale(hpRatio, 1)
					entry.barFill.BackgroundColor3 = Color3.fromRGB(80, 255, 110):Lerp(Color3.fromRGB(255, 65, 65), 1 - hpRatio)

					entry.hpLabel.Position = UDim2.fromOffset(centerX, barY + Config.HealthBarHeight + Config.HealthTextGap)
					entry.hpLabel.AnchorPoint = Vector2.new(0.5, 0)
					entry.hpLabel.Size = UDim2.fromOffset(width + 40, 16)
					entry.hpLabel.Text = string.format("%d/%d", math.ceil(hum.Health), math.ceil(hum.MaxHealth))
					continue
				end
			end

			entry.root.Visible = false
		end
	end
end

local isVerifying = false
VerifyButton.MouseButton1Click:Connect(function()
	if isVerifying then return end
	isVerifying = true
	StatusLabel.Text = "Verifying..."

	task.spawn(function()
		local enteredKey = tostring(KeyInput.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
		local ok, valid = safeCall(function(k)
			task.wait(0.25)
			return #k > 0
		end, enteredKey)

		isVerifying = false
		if ok and valid then
			StatusLabel.Text = "Verified! Opening..."
			KeyFrame.Visible = false
			MainFrame.Visible = true
		else
			StatusLabel.Text = ok and "Invalid key." or "Verification error (recovered)."
		end
	end)
end)

task.spawn(function()
	local tween = TweenService:Create(BarFill, TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
		Size = UDim2.fromScale(1, 1),
	})
	tween:Play()
	tween.Completed:Wait()
	task.wait(0.15)
	LoadingFrame.Visible = false
	KeyFrame.Visible = true
end)

local elapsed = 0
RunService.RenderStepped:Connect(function(dt)
	elapsed += dt
	if elapsed >= Config.EspUpdateInterval then
		elapsed = 0
		safeCall(updateEsp)
	end
end)
