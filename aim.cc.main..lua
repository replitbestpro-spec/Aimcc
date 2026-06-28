local repo = "https://raw.githubusercontent.com/mstudio45/LinoriaLib/main/"

local Library = loadstring(game:HttpGet(repo .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(repo .. "addons/ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(repo .. "addons/SaveManager.lua"))()

local Options = Library.Options
local Toggles = Library.Toggles

local RS = game:GetService("RunService")
local P = game:GetService("Players")
local LP = P.LocalPlayer
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")

local Window = Library:CreateWindow({
	Title = "Aim.cc Hub",
	Center = true,
	AutoShow = true,
	Resizable = true,
	ShowCustomCursor = true,
	NotifySide = "Left",
	TabPadding = 8,
	MenuFadeTime = 0.2
})

local Tabs = {
	Main = Window:AddTab("Main"),
	Visuals = Window:AddTab("Visuals"),
	Settings = Window:AddTab("Settings"),
}

-- ============= MAIN TAB =============
local AimbotBox = Tabs.Main:AddLeftGroupbox("Aimbot")

AimbotBox:AddToggle("AimbotEnabled", { Text = "Aimbot", Default = false })
AimbotBox:AddToggle("SilentAim", { Text = "Silent Aim", Default = false })
AimbotBox:AddSlider("HitChance", { Text = "Hit Chance", Default = 100, Min = 1, Max = 100, Rounding = 0 })
AimbotBox:AddSlider("AimbotSmoothness", { Text = "Smoothness", Default = 5, Min = 1, Max = 20, Rounding = 0 })
AimbotBox:AddSlider("AimbotFOV", { Text = "FOV", Default = 100, Min = 10, Max = 360, Rounding = 0 })
AimbotBox:AddToggle("VisibleCheck", { Text = "Visible Check", Default = false })
AimbotBox:AddToggle("TeamCheck", { Text = "Team Check", Default = false })

local MiscBox = Tabs.Main:AddRightGroupbox("Misc")

MiscBox:AddToggle("AntiAFK", { Text = "Anti AFK", Default = false })
MiscBox:AddToggle("NoClip", { Text = "No Clip", Default = false })
MiscBox:AddToggle("Fly", { Text = "Fly", Default = false })
MiscBox:AddToggle("SpeedBoost", { Text = "Speed Boost", Default = false })
MiscBox:AddSlider("WalkSpeed", { Text = "Walk Speed", Default = 16, Min = 10, Max = 100, Rounding = 0 })
MiscBox:AddSlider("JumpPower", { Text = "Jump Power", Default = 50, Min = 25, Max = 200, Rounding = 0 })

-- ============= VISUALS TAB =============
local VisualsBox = Tabs.Visuals:AddLeftGroupbox("ESP")

VisualsBox:AddToggle("ESPEnabled", { Text = "ESP", Default = false })
VisualsBox:AddToggle("BoxESP", { Text = "Box ESP (Rainbow)", Default = false })
VisualsBox:AddToggle("NameESP", { Text = "Name ESP", Default = false })
VisualsBox:AddToggle("DistanceESP", { Text = "Distance ESP (Rainbow)", Default = false })
VisualsBox:AddToggle("HealthBar", { Text = "Health Bar", Default = false })
VisualsBox:AddSlider("RainbowSpeed", { Text = "Rainbow Speed", Default = 1, Min = 1, Max = 10, Rounding = 0 })

local ChamsBox = Tabs.Visuals:AddRightGroupbox("Chams")

ChamsBox:AddToggle("ChamsEnabled", { Text = "Chams", Default = false })
ChamsBox:AddToggle("RainbowChams", { Text = "Rainbow Chams", Default = false })
ChamsBox:AddToggle("TeamChams", { Text = "Team Chams", Default = false })
ChamsBox:AddColorPicker("ChamsColor", { Text = "Chams Color", Default = Color3.fromRGB(255, 0, 0) })

-- ============= SETTINGS TAB =============
local SettingsBox = Tabs.Settings:AddLeftGroupbox("Settings")

SettingsBox:AddButton("Unload Script", function()
	Window:Unload()
end)

SettingsBox:AddButton("Reset Settings", function()
	SaveManager:Reset()
end)

SettingsBox:AddToggle("ShowWatermark", { Text = "Show Watermark", Default = true })

-- ============= PERFORMANCE OPTIMIZATIONS =============
-- Cache frequently accessed objects
local Camera = workspace.CurrentCamera
local Players = P
local LocalPlayer = LP
local RunService = RS

-- Throttle settings
local UPDATE_INTERVAL = 1/60
local lastUpdate = 0

-- ============= WATERMARK =============
local Watermark = Instance.new("ScreenGui")
Watermark.Name = "Watermark"
Watermark.Parent = game:GetService("CoreGui")

local WatermarkFrame = Instance.new("Frame")
WatermarkFrame.Size = UDim2.new(0, 200, 0, 30)
WatermarkFrame.Position = UDim2.new(0, 10, 0, 10)
WatermarkFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
WatermarkFrame.BackgroundTransparency = 0.5
WatermarkFrame.BorderSizePixel = 0
WatermarkFrame.Visible = true
WatermarkFrame.Parent = Watermark

local WatermarkLabel = Instance.new("TextLabel")
WatermarkLabel.Size = UDim2.new(1, 0, 1, 0)
WatermarkLabel.BackgroundTransparency = 1
WatermarkLabel.Text = "Aim.cc Hub"
WatermarkLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
WatermarkLabel.TextScaled = true
WatermarkLabel.Font = Enum.Font.GothamBold
WatermarkLabel.Parent = WatermarkFrame

local Dragging = false
WatermarkFrame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		Dragging = true
	end
end)

WatermarkFrame.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
		Dragging = false
	end
end)

RS.RenderStepped:Connect(function()
	if Dragging then
		local mouse = UIS:GetMouseLocation()
		WatermarkFrame.Position = UDim2.new(0, mouse.X, 0, mouse.Y)
	end
	WatermarkFrame.Visible = Toggles.ShowWatermark.Value
end)

-- ============= COLOR CACHE =============
local ColorCache = {}
local RainbowOffset = {}
local CACHE_LIMIT = 500

local function getRainbowColor(speed, offset)
	local key = tostring(speed) .. "_" .. tostring(offset)
	local color = ColorCache[key]
	if color then
		return color
	end
	
	local hue = (tick() * (speed / 5) + offset) % 1
	color = Color3.fromHSV(hue, 1, 1)
	ColorCache[key] = color
	
	if #ColorCache > CACHE_LIMIT then
		ColorCache = {}
	end
	
	return color
end

-- ============= HITSCAN CHECK =============
local function isHitscan(targetPos, targetCharacter)
	local origin = Camera.CFrame.Position
	local direction = (targetPos - origin).Unit
	local distance = (targetPos - origin).Magnitude
	
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {LocalPlayer.Character}
	
	local ray = workspace:Raycast(origin, direction * distance, params)
	
	if ray then
		local hit = ray.Instance
		if hit and hit:IsDescendantOf(targetCharacter) then
			return true
		end
	end
	return false
end

-- ============= VISIBILITY CHECK =============
local function isVisible(character)
	if not character then return false end
	local origin = Camera.CFrame.Position
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then return false end
	
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {LocalPlayer.Character, character}
	
	local ray = workspace:Raycast(origin, (hrp.Position - origin).Unit * 1000, params)
	return not ray or ray.Instance:IsDescendantOf(character)
end

-- ============= GET CLOSEST PLAYER =============
local function getClosestPlayer()
	local closest, closestDist = nil, math.huge
	local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
	local players = Players:GetPlayers()
	local fov = Toggles.AimbotFOV.Value
	local visibleCheck = Toggles.VisibleCheck.Value
	local teamCheck = Toggles.TeamCheck.Value
	local localTeam = LocalPlayer.Team
	
	for i = 1, #players do
		local v = players[i]
		if v ~= LocalPlayer then
			local character = v.Character
			if character then
				local hrp = character:FindFirstChild("HumanoidRootPart")
				if hrp then
					if teamCheck and v.Team == localTeam then continue end
					
					local vector, onScreen = Camera:WorldToViewportPoint(hrp.Position)
					
					if onScreen then
						if visibleCheck and not isVisible(character) then continue end
						
						local dist = (Vector2.new(vector.X, vector.Y) - center).Magnitude
						if dist < fov and dist < closestDist then
							closestDist = dist
							closest = v
						end
					end
				end
			end
		end
	end
	return closest
end

-- ============= PREDICTION =============
local function getPrediction(targetPos, targetVelocity)
	local distance = (targetPos - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
	local bulletSpeed = 9999
	local timeToReach = distance / bulletSpeed
	return targetPos + targetVelocity * timeToReach
end

-- ============= SILENT AIM =============
local SilentAimTarget = nil

local function doSilentAim()
	if not Toggles.SilentAim.Value then return end
	if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
	
	local target = SilentAimTarget
	if not target then return end
	
	local character = target.Character
	if not character then return end
	
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	
	local targetPos = hrp.Position
	local targetVelocity = hrp.Velocity or Vector3.new()
	local predictedPos = getPrediction(targetPos, targetVelocity)
	
	local hitChance = Toggles.HitChance.Value / 100
	local randomChance = math.random()
	
	if randomChance <= hitChance then
		if isHitscan(predictedPos, character) then
			local vector, onScreen = Camera:WorldToViewportPoint(predictedPos)
			if onScreen then
				local lookVector = (predictedPos - Camera.CFrame.Position).Unit
				local targetCFrame = CFrame.lookAt(Camera.CFrame.Position, Camera.CFrame.Position + lookVector)
				local smoothness = Toggles.AimbotSmoothness.Value / 20
				Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, smoothness)
			end
		end
	else
		local fov = Toggles.AimbotFOV.Value
		local randomAngle = math.random() * fov * 2 - fov
		local randomOffset = Vector2.new(
			math.cos(randomAngle) * math.random() * fov,
			math.sin(randomAngle) * math.random() * fov
		)
		local missPos = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2) + randomOffset
		local lookVector = (Camera:ScreenToWorldPoint(Vector3.new(missPos.X, missPos.Y, 100)) - Camera.CFrame.Position).Unit
		local targetCFrame = CFrame.lookAt(Camera.CFrame.Position, Camera.CFrame.Position + lookVector)
		local smoothness = Toggles.AimbotSmoothness.Value / 20
		Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, smoothness)
	end
end

-- ============= ESP =============
local espObjects = {}
local ESP_UPDATE_INTERVAL = 1/30
local lastESPUpdate = 0

local function createESP(character)
	if espObjects[character] then return end
	
	local highlight = Instance.new("Highlight")
	highlight.FillColor = Color3.new(1, 0, 0)
	highlight.OutlineColor = Color3.new(1, 1, 1)
	highlight.Enabled = false
	highlight.Parent = character
	
	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.new(0, 200, 0, 80)
	billboard.AlwaysOnTop = true
	billboard.Enabled = false
	billboard.Parent = character
	
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1, 0, 0.3, 0)
	nameLabel.Position = UDim2.new(0, 0, 0, 0)
	nameLabel.BackgroundTransparency = 1
	nameLabel.TextColor3 = Color3.new(1, 1, 1)
	nameLabel.TextScaled = true
	nameLabel.Parent = billboard
	
	local distLabel = Instance.new("TextLabel")
	distLabel.Size = UDim2.new(1, 0, 0.3, 0)
	distLabel.Position = UDim2.new(0, 0, 0.35, 0)
	distLabel.BackgroundTransparency = 1
	distLabel.TextColor3 = Color3.new(1, 1, 1)
	distLabel.TextScaled = true
	distLabel.TextSize = 14
	distLabel.Font = Enum.Font.GothamBold
	distLabel.Parent = billboard
	
	local healthBar = Instance.new("Frame")
	healthBar.Size = UDim2.new(0, 100, 0, 5)
	healthBar.Position = UDim2.new(0.5, -50, 0, 0.7)
	healthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
	healthBar.BorderSizePixel = 0
	healthBar.Parent = billboard
	
	local healthBG = Instance.new("Frame")
	healthBG.Size = UDim2.new(1, 0, 1, 0)
	healthBG.Position = UDim2.new(0, 0, 0, 0)
	healthBG.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	healthBG.BorderSizePixel = 0
	healthBG.Parent = healthBar
	
	RainbowOffset[character] = math.random()
	
	espObjects[character] = {
		highlight = highlight,
		billboard = billboard,
		nameLabel = nameLabel,
		distLabel = distLabel,
		healthBar = healthBar,
		healthBG = healthBG,
		offset = RainbowOffset[character],
		lastUpdate = 0
	}
end

local function updateESP()
	local currentTime = tick()
	if currentTime - lastESPUpdate < ESP_UPDATE_INTERVAL then return end
	lastESPUpdate = currentTime
	
	local speed = Toggles.RainbowSpeed.Value or 1
	local espEnabled = Toggles.ESPEnabled.Value
	local boxESP = Toggles.BoxESP.Value
	local nameESP = Toggles.NameESP.Value
	local distESP = Toggles.DistanceESP.Value
	local healthESP = Toggles.HealthBar.Value
	local localChar = LocalPlayer.Character
	local localHrp = localChar and localChar:FindFirstChild("HumanoidRootPart")
	
	if not localHrp then return end
	
	for character, data in pairs(espObjects) do
		if not character or not character.Parent then
			data.highlight:Destroy()
			data.billboard:Destroy()
			espObjects[character] = nil
			RainbowOffset[character] = nil
			continue
		end
		
		local humanoid = character:FindFirstChild("Humanoid")
		if not humanoid or humanoid.Health <= 0 then
			data.highlight.Enabled = false
			data.billboard.Enabled = false
			continue
		end
		
		local hrp = character:FindFirstChild("HumanoidRootPart")
		if not hrp then continue end
		
		local vector, onScreen = Camera:WorldToViewportPoint(hrp.Position)
		
		if espEnabled and onScreen then
			local rainbowColor = getRainbowColor(speed, data.offset)
			
			if boxESP then
				data.highlight.Enabled = true
				data.highlight.FillColor = rainbowColor
				data.highlight.OutlineColor = rainbowColor
			else
				data.highlight.Enabled = false
			end
			
			if nameESP or distESP or healthESP then
				data.billboard.Enabled = true
				
				if nameESP then
					data.nameLabel.Text = character.Name
					data.nameLabel.TextColor3 = Color3.new(1, 1, 1)
				else
					data.nameLabel.Text = ""
				end
				
				if distESP then
					local dist = (hrp.Position - localHrp.Position).Magnitude
					data.distLabel.Text = string.format("%.0f", dist) .. "m"
					local distRainbow = getRainbowColor(speed, data.offset + 0.5)
					data.distLabel.TextColor3 = distRainbow
				else
					data.distLabel.Text = ""
				end
				
				if healthESP then
					data.healthBar.Visible = true
					local healthPercent = humanoid.Health / humanoid.MaxHealth
					data.healthBar.Size = UDim2.new(healthPercent, 0, 1, 0)
					data.healthBar.BackgroundColor3 = Color3.fromRGB(255 * (1 - healthPercent), 255 * healthPercent, 0)
				else
					data.healthBar.Visible = false
				end
			else
				data.billboard.Enabled = false
			end
		else
			data.highlight.Enabled = false
			data.billboard.Enabled = false
		end
	end
end

-- ============= CHAMS =============
local chamsData = {}
local CHAMS_UPDATE_INTERVAL = 1/10
local lastChamsUpdate = 0

local function applyChams(character)
	if chamsData[character] then return end
	
	local chams = {}
	local parts = character:GetDescendants()
	for i = 1, #parts do
		local part = parts[i]
		if part:IsA("BasePart") then
			local originalColor = part.Color
			local material = part.Material
			local transparency = part.Transparency
			
			table.insert(chams, {
				part = part,
				originalColor = originalColor,
				material = material,
				transparency = transparency
			})
		end
	end
	
	chamsData[character] = chams
end

local function removeChams(character)
	local data = chamsData[character]
	if data then
		for i = 1, #data do
			local partData = data[i]
			if partData.part then
				partData.part.Color = partData.originalColor
				partData.part.Material = partData.material
				partData.part.Transparency = partData.transparency
			end
		end
		chamsData[character] = nil
	end
end

local function updateChams()
	local currentTime = tick()
	if currentTime - lastChamsUpdate < CHAMS_UPDATE_INTERVAL then return end
	lastChamsUpdate = currentTime
	
	local chamsEnabled = Toggles.ChamsEnabled.Value
	local rainbowChams = Toggles.RainbowChams.Value
	local teamChams = Toggles.TeamChams.Value
	local chamsColor = Toggles.ChamsColor.Value
	local speed = Toggles.RainbowSpeed.Value or 1
	
	for character, data in pairs(chamsData) do
		if not character or not character.Parent then
			removeChams(character)
			continue
		end
		
		if chamsEnabled then
			local humanoid = character:FindFirstChild("Humanoid")
			if humanoid and humanoid.Health > 0 then
				local teamColor = character.Team and character.Team.TeamColor.Color or chamsColor
				for i = 1, #data do
					local partData = data[i]
					if partData.part then
						partData.part.Material = Enum.Material.Neon
						if rainbowChams then
							partData.part.Color = getRainbowColor(speed, RainbowOffset[character] or 0)
						elseif teamChams then
							partData.part.Color = teamColor
						else
							partData.part.Color = chamsColor
						end
						partData.part.Transparency = 0.3
					end
				end
			end
		else
			removeChams(character)
		end
	end
end

-- ============= MISC FEATURES =============
-- Fly
local flyEnabled = false
local flyBodyVelocity = nil
local flyBodyGyro = nil

local function startFly()
	if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
	
	local hrp = LocalPlayer.Character.HumanoidRootPart
	local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
	if humanoid then
		humanoid.PlatformStand = true
	end
	
	flyBodyVelocity = Instance.new("BodyVelocity")
	flyBodyVelocity.MaxForce = Vector3.new(1e5, 1e5, 1e5)
	flyBodyVelocity.Velocity = Vector3.new(0, 0, 0)
	flyBodyVelocity.Parent = hrp
	
	flyBodyGyro = Instance.new("BodyGyro")
	flyBodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
	flyBodyGyro.Parent = hrp
	
	flyEnabled = true
end

local function stopFly()
	if flyBodyVelocity then
		flyBodyVelocity:Destroy()
		flyBodyVelocity = nil
	end
	if flyBodyGyro then
		flyBodyGyro:Destroy()
		flyBodyGyro = nil
	end
	if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
		local humanoid = LocalPlayer.Character.Humanoid
		humanoid.PlatformStand = false
	end
	flyEnabled = false
end

-- Fly update (optimized)
local flySpeed = 50
local function updateFly()
	if not flyEnabled then return end
	if not LocalPlayer.Character then return end
	
	local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end
	
	if not flyBodyVelocity or not flyBodyGyro then
		startFly()
		return
	end
	
	local forward = Camera.CFrame.LookVector * flySpeed
	local right = Camera.CFrame.RightVector * flySpeed
	local up = Camera.CFrame.UpVector * flySpeed
	
	local velocity = Vector3.new()
	if UIS:IsKeyDown(Enum.KeyCode.W) then velocity = velocity + forward end
	if UIS:IsKeyDown(Enum.KeyCode.S) then velocity = velocity - forward end
	if UIS:IsKeyDown(Enum.KeyCode.A) then velocity = velocity - right end
	if UIS:IsKeyDown(Enum.KeyCode.D) then velocity = velocity + right end
	if UIS:IsKeyDown(Enum.KeyCode.Space) then velocity = velocity + up end
	if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then velocity = velocity - up end
	
	flyBodyVelocity.Velocity = velocity
	flyBodyGyro.CFrame = Camera.CFrame
end

-- ============= MAIN LOOP =============
local lastAimTime = 0
local lastFlyTime = 0

RS.Heartbeat:Connect(function()
	local currentTime = tick()
	
	-- Aimbot (throttled)
	if Toggles.AimbotEnabled.Value and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
		if currentTime - lastAimTime >= UPDATE_INTERVAL then
			lastAimTime = currentTime
			
			local target = getClosestPlayer()
			
			if target then
				SilentAimTarget = target
				
				if not Toggles.SilentAim.Value then
					local hrp = target.Character.HumanoidRootPart
					local targetPos = hrp.Position
					local targetVelocity = hrp.Velocity or Vector3.new()
					local predictedPos = getPrediction(targetPos, targetVelocity)
					
					local LP_hrp = LocalPlayer.Character.HumanoidRootPart
					local lookVector = (predictedPos - LP_hrp.Position).Unit
					local targetCFrame = CFrame.lookAt(LP_hrp.Position, LP_hrp.Position + lookVector)
					
					local smoothness = Toggles.AimbotSmoothness.Value / 20
					Camera.CFrame = Camera.CFrame:Lerp(targetCFrame, smoothness)
				end
			else
				SilentAimTarget = nil
			end
			
			if Toggles.SilentAim.Value then
				doSilentAim()
			end
		end
	end
	
	-- Fly (throttled)
	if Toggles.Fly.Value then
		if not flyEnabled then
			startFly()
		end
		if currentTime - lastFlyTime >= UPDATE_INTERVAL then
			lastFlyTime = currentTime
			updateFly()
		end
	else
		if flyEnabled then
			stopFly()
		end
	end
	
	-- Misc features (optimized - run less frequently)
	if currentTime % 5 < 0.1 then
		-- Anti AFK
		if Toggles.AntiAFK.Value then
			local keystrokes = {
				Enum.KeyCode.W,
				Enum.KeyCode.A,
				Enum.KeyCode.S,
				Enum.KeyCode.D,
				Enum.KeyCode.Space
			}
			for i = 1, #keystrokes do
				local key = keystrokes[i]
				UIS:SetKeyDown(key, true)
				task.wait()
				UIS:SetKeyDown(key, false)
			end
		end
		
		-- No Clip
		if LocalPlayer.Character then
			local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
			if hrp then
				hrp.CanCollide = not Toggles.NoClip.Value
			end
		end
		
		-- Speed Boost
		if LocalPlayer.Character then
			local humanoid = LocalPlayer.Character:FindFirstChild("Humanoid")
			if humanoid then
				if Toggles.SpeedBoost.Value then
					humanoid.WalkSpeed = Toggles.WalkSpeed.Value
					humanoid.JumpPower = Toggles.JumpPower.Value
				else
					humanoid.WalkSpeed = 16
					humanoid.JumpPower = 50
				end
			end
		end
	end
	
	-- ESP (throttled)
	updateESP()
	
	-- Chams (throttled)
	updateChams()
end)

-- ============= DETECT NEW CHARACTERS =============
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		task.wait(0.5)
		if player ~= LocalPlayer then
			createESP(character)
			if Toggles.ChamsEnabled.Value then
				applyChams(character)
			end
		end
	end)
end)

-- Setup existing players
for _, player in pairs(Players:GetPlayers()) do
	if player ~= LocalPlayer and player.Character then
		createESP(player.Character)
		if Toggles.ChamsEnabled.Value then
			applyChams(player.Character)
		end
	end
end

-- ============= CLEANUP =============
Players.PlayerRemoving:Connect(function(player)
	if player.Character and espObjects[player.Character] then
		espObjects[player.Character].highlight:Destroy()
		espObjects[player.Character].billboard:Destroy()
		espObjects[player.Character] = nil
		RainbowOffset[player.Character] = nil
	end
	if player.Character then
		removeChams(player.Character)
	end
end)

-- ============= THEME AND SAVE =============
ThemeManager:SetLibrary(Library)
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:SetIgnoreIndexes({ "MenuKeybind" })
ThemeManager:SetFolder("AimCC")
SaveManager:SetFolder("AimCC/Main")
SaveManager:BuildConfigSection(Tabs.Settings)
ThemeManager:ApplyToTab(Tabs.Settings)
SaveManager:LoadAutoloadConfig()