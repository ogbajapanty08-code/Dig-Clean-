local ChitukHub = {}

local players = game:GetService("Players")
local tweenService = game:GetService("TweenService")
local userInputService = game:GetService("UserInputService")
local runService = game:GetService("RunService")
local replicatedStorage = game:GetService("ReplicatedStorage")
local workspace = game:GetService("Workspace")
local virtualInput = game:GetService("VirtualInputManager")

local localPlayer = players.LocalPlayer
local hiddenUI = gethui()

-- Cleanup previous instance if reinjected
if hiddenUI:FindFirstChild("ChitukHub") then
	hiddenUI.ChitukHub:Destroy()
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ChitukHub"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.DisplayOrder = 999
screenGui.IgnoreGuiInset = true
screenGui.Parent = hiddenUI

-- Theme colors
local COLOR_BG = Color3.fromRGB(10, 10, 12)
local COLOR_HEADER = Color3.fromRGB(14, 14, 16)
local COLOR_ACCENT = Color3.fromRGB(255, 55, 65)
local COLOR_TEXT = Color3.fromRGB(240, 240, 242)
local COLOR_DANGER = Color3.fromRGB(255, 55, 65)
local COLOR_GREEN = Color3.fromRGB(0, 200, 80)
local COLOR_BLUE = Color3.fromRGB(50, 150, 255)

local function corner(inst, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 6)
	c.Parent = inst
	return c
end

local function stroke(inst, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color or COLOR_ACCENT
	s.Thickness = thickness or 1
	s.Transparency = transparency or 0.4
	s.Parent = inst
	return s
end

local function hoverColor(button, normal, hovered)
	button.MouseEnter:Connect(function()
		tweenService:Create(button, TweenInfo.new(0.15), { BackgroundColor3 = hovered }):Play()
	end)
	button.MouseLeave:Connect(function()
		tweenService:Create(button, TweenInfo.new(0.15), { BackgroundColor3 = normal }):Play()
	end)
end

local function makeDraggable(dragHandle, target)
	local dragging, dragStart, startPos = false, nil, nil

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = target.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	dragHandle.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			target.Position = UDim2.new(
				startPos.X.Scale, startPos.X.Offset + delta.X,
				startPos.Y.Scale, startPos.Y.Offset + delta.Y
			)
		end
	end)
end

----------------------------------------------------------------
-- Floating toggle button
----------------------------------------------------------------

local toggleButton = Instance.new("TextButton")
toggleButton.Name = "ToggleButton"
toggleButton.Size = UDim2.fromOffset(54, 54)
toggleButton.Position = UDim2.new(0.9, 0, 0.85, 0)
toggleButton.BackgroundColor3 = Color3.fromRGB(16, 16, 19)
toggleButton.Text = "CH"
toggleButton.Font = Enum.Font.GothamBlack
toggleButton.TextSize = 17
toggleButton.TextColor3 = COLOR_ACCENT
toggleButton.AutoButtonColor = false
toggleButton.Active = true
toggleButton.ZIndex = 10
toggleButton.Parent = screenGui
corner(toggleButton, 10)
stroke(toggleButton, COLOR_ACCENT, 2, 0.15)

toggleButton.MouseEnter:Connect(function()
	tweenService:Create(toggleButton, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(22, 22, 25) }):Play()
end)
toggleButton.MouseLeave:Connect(function()
	tweenService:Create(toggleButton, TweenInfo.new(0.15), { BackgroundColor3 = Color3.fromRGB(16, 16, 19) }):Play()
end)

makeDraggable(toggleButton, toggleButton)

----------------------------------------------------------------
-- Main window
----------------------------------------------------------------

local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.fromOffset(640, 420)
mainFrame.Position = UDim2.new(0.5, -320, 0.5, -210)
mainFrame.BackgroundColor3 = COLOR_BG
mainFrame.ClipsDescendants = true
mainFrame.Visible = false
mainFrame.Parent = screenGui
corner(mainFrame, 8)
stroke(mainFrame, COLOR_ACCENT, 1, 0.5)

local sizeConstraint = Instance.new("UISizeConstraint")
sizeConstraint.MinSize = Vector2.new(480, 320)
sizeConstraint.MaxSize = Vector2.new(1000, 700)
sizeConstraint.Parent = mainFrame

-- Header
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 60)
header.BackgroundColor3 = COLOR_HEADER
header.Parent = mainFrame
corner(header, 8)

local headerFix = Instance.new("Frame")
headerFix.Size = UDim2.new(1, 0, 0, 14)
headerFix.Position = UDim2.new(0, 0, 1, -14)
headerFix.BackgroundColor3 = COLOR_HEADER
headerFix.BorderSizePixel = 0
headerFix.Parent = header

local accentBar = Instance.new("Frame")
accentBar.Size = UDim2.new(1, 0, 0, 2)
accentBar.Position = UDim2.new(0, 0, 1, 0)
accentBar.BackgroundColor3 = COLOR_ACCENT
accentBar.BorderSizePixel = 0
accentBar.ZIndex = 6
accentBar.Parent = header

local logoBox = Instance.new("Frame")
logoBox.Size = UDim2.fromOffset(34, 34)
logoBox.Position = UDim2.fromOffset(16, 13)
logoBox.BackgroundColor3 = COLOR_ACCENT
logoBox.Parent = header
corner(logoBox, 7)

local logoText = Instance.new("TextLabel")
logoText.Size = UDim2.fromScale(1, 1)
logoText.BackgroundTransparency = 1
logoText.Text = "C"
logoText.Font = Enum.Font.GothamBlack
logoText.TextSize = 18
logoText.TextColor3 = Color3.fromRGB(15, 15, 15)
logoText.Parent = logoBox

local title = Instance.new("TextLabel")
title.Size = UDim2.new(0, 260, 1, 0)
title.Position = UDim2.fromOffset(60, 0)
title.BackgroundTransparency = 1
title.Text = "CHITUK HUB"
title.Font = Enum.Font.GothamBlack
title.TextSize = 18
title.TextColor3 = COLOR_TEXT
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.fromOffset(30, 30)
closeButton.Position = UDim2.new(1, -44, 0.5, -15)
closeButton.BackgroundColor3 = Color3.fromRGB(22, 22, 25)
closeButton.Text = "X"
closeButton.Font = Enum.Font.GothamBold
closeButton.TextSize = 13
closeButton.TextColor3 = COLOR_TEXT
closeButton.AutoButtonColor = false
closeButton.Active = true
closeButton.ZIndex = 6
closeButton.Parent = header
corner(closeButton, 6)
hoverColor(closeButton, Color3.fromRGB(22, 22, 25), COLOR_DANGER)

makeDraggable(header, mainFrame)

local destroyButton = Instance.new("TextButton")
destroyButton.Name = "DestroyButton"
destroyButton.Size = UDim2.fromOffset(30, 30)
destroyButton.Position = UDim2.new(1, -84, 0.5, -15)
destroyButton.BackgroundColor3 = Color3.fromRGB(22, 22, 25)
destroyButton.Text = "DEL"
destroyButton.Font = Enum.Font.GothamBold
destroyButton.TextSize = 10
destroyButton.TextColor3 = COLOR_TEXT
destroyButton.AutoButtonColor = false
destroyButton.Active = true
destroyButton.ZIndex = 6
destroyButton.Parent = header
corner(destroyButton, 6)
hoverColor(destroyButton, Color3.fromRGB(22, 22, 25), COLOR_DANGER)

----------------------------------------------------------------
-- Tabs
----------------------------------------------------------------

local tabContainer = Instance.new("Frame")
tabContainer.Name = "TabContainer"
tabContainer.Size = UDim2.new(1, 0, 0, 36)
tabContainer.Position = UDim2.new(0, 0, 0, 60)
tabContainer.BackgroundColor3 = Color3.fromRGB(14, 14, 16)
tabContainer.BorderSizePixel = 0
tabContainer.Parent = mainFrame

local tabs = {"Auto Farm", "Movement", "Island"}
local tabButtons = {}
local selectedTab = "Auto Farm"

local function createTabButton(name, position)
	local btn = Instance.new("TextButton")
	btn.Name = name .. "Tab"
	btn.Size = UDim2.new(0, 100, 1, 0)
	btn.Position = UDim2.new(0, position, 0, 0)
	btn.BackgroundColor3 = name == selectedTab and COLOR_ACCENT or Color3.fromRGB(14, 14, 16)
	btn.Text = name
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 13
	btn.TextColor3 = name == selectedTab and Color3.fromRGB(15, 15, 15) or COLOR_TEXT
	btn.AutoButtonColor = false
	btn.Active = true
	btn.Parent = tabContainer
	corner(btn, 0)
	return btn
end

for i, name in ipairs(tabs) do
	tabButtons[name] = createTabButton(name, (i - 1) * 100 + 4)
end

local contentFrame = Instance.new("Frame")
contentFrame.Name = "ContentFrame"
contentFrame.Size = UDim2.new(1, -16, 1, -118)
contentFrame.Position = UDim2.new(0, 8, 0, 104)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = mainFrame

local autoFarmContent = Instance.new("Frame")
autoFarmContent.Name = "AutoFarmContent"
autoFarmContent.Size = UDim2.fromScale(1, 1)
autoFarmContent.BackgroundTransparency = 1
autoFarmContent.Visible = true
autoFarmContent.Parent = contentFrame

local movementContent = Instance.new("Frame")
movementContent.Name = "MovementContent"
movementContent.Size = UDim2.fromScale(1, 1)
movementContent.BackgroundTransparency = 1
movementContent.Visible = false
movementContent.Parent = contentFrame

local islandContent = Instance.new("Frame")
islandContent.Name = "IslandContent"
islandContent.Size = UDim2.fromScale(1, 1)
islandContent.BackgroundTransparency = 1
islandContent.Visible = false
islandContent.Parent = contentFrame

local contentMap = {
	["Auto Farm"] = autoFarmContent,
	Movement = movementContent,
	Island = islandContent
}

for name, btn in pairs(tabButtons) do
	btn.MouseButton1Click:Connect(function()
		for tabName, content in pairs(contentMap) do
			content.Visible = (tabName == name)
		end
		for tabName, button in pairs(tabButtons) do
			local isSelected = (tabName == name)
			button.BackgroundColor3 = isSelected and COLOR_ACCENT or Color3.fromRGB(14, 14, 16)
			button.TextColor3 = isSelected and Color3.fromRGB(15, 15, 15) or COLOR_TEXT
		end
		selectedTab = name
	end)
end

----------------------------------------------------------------
-- Helpers
----------------------------------------------------------------

local function createToggle(parent, labelText, defaultState, callback)
	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, -20, 0, 40)
	container.Position = UDim2.new(0, 10, 0, #parent:GetChildren() * 48 + 10)
	container.BackgroundTransparency = 1
	container.Parent = parent

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0, 180, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = labelText
	label.Font = Enum.Font.Gotham
	label.TextSize = 15
	label.TextColor3 = COLOR_TEXT
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = container

	local toggle = Instance.new("TextButton")
	toggle.Size = UDim2.fromOffset(44, 24)
	toggle.Position = UDim2.new(1, -54, 0.5, -12)
	toggle.BackgroundColor3 = defaultState and COLOR_ACCENT or Color3.fromRGB(40, 40, 45)
	toggle.Text = defaultState and "ON" or "OFF"
	toggle.Font = Enum.Font.GothamBold
	toggle.TextSize = 11
	toggle.TextColor3 = defaultState and Color3.fromRGB(15, 15, 15) or Color3.fromRGB(160, 160, 160)
	toggle.AutoButtonColor = false
	toggle.Active = true
	toggle.Parent = container
	corner(toggle, 12)

	local state = defaultState

	local function toggleState()
		state = not state
		toggle.BackgroundColor3 = state and COLOR_ACCENT or Color3.fromRGB(40, 40, 45)
		toggle.Text = state and "ON" or "OFF"
		toggle.TextColor3 = state and Color3.fromRGB(15, 15, 15) or Color3.fromRGB(160, 160, 160)
		callback(state)
	end

	toggle.MouseButton1Click:Connect(toggleState)
	toggle.TouchTap:Connect(toggleState)

	toggle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			task.wait(0.05)
			toggleState()
		end
	end)

	return toggle
end

local function createSlider(parent, labelText, minVal, maxVal, defaultVal, callback)
	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, -20, 0, 48)
	container.Position = UDim2.new(0, 10, 0, #parent:GetChildren() * 52 + 10)
	container.BackgroundTransparency = 1
	container.Parent = parent

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0.6, 0, 0.5, 0)
	label.Position = UDim2.new(0, 0, 0, 0)
	label.BackgroundTransparency = 1
	label.Text = labelText .. ": " .. tostring(defaultVal)
	label.Font = Enum.Font.Gotham
	label.TextSize = 14
	label.TextColor3 = COLOR_TEXT
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = container

	local valueDisplay = Instance.new("TextLabel")
	valueDisplay.Size = UDim2.new(0.2, 0, 0.5, 0)
	valueDisplay.Position = UDim2.new(0.8, 0, 0, 0)
	valueDisplay.BackgroundTransparency = 1
	valueDisplay.Text = tostring(defaultVal)
	valueDisplay.Font = Enum.Font.GothamBold
	valueDisplay.TextSize = 16
	valueDisplay.TextColor3 = COLOR_ACCENT
	valueDisplay.TextXAlignment = Enum.TextXAlignment.Right
	valueDisplay.Parent = container

	local sliderBg = Instance.new("Frame")
	sliderBg.Size = UDim2.new(1, 0, 0, 6)
	sliderBg.Position = UDim2.new(0, 0, 1, -8)
	sliderBg.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	sliderBg.Parent = container
	corner(sliderBg, 3)

	local sliderFill = Instance.new("Frame")
	sliderFill.Size = UDim2.new((defaultVal - minVal) / (maxVal - minVal), 0, 1, 0)
	sliderFill.BackgroundColor3 = COLOR_ACCENT
	sliderFill.Parent = sliderBg
	corner(sliderFill, 3)

	local sliderBtn = Instance.new("TextButton")
	sliderBtn.Size = UDim2.fromOffset(18, 18)
	sliderBtn.Position = UDim2.new((defaultVal - minVal) / (maxVal - minVal), -9, 0.5, -9)
	sliderBtn.BackgroundColor3 = COLOR_ACCENT
	sliderBtn.Text = ""
	sliderBtn.AutoButtonColor = false
	sliderBtn.Active = true
	sliderBtn.Parent = sliderBg
	corner(sliderBtn, 9)

	local value = defaultVal

	local function updateSlider(input)
		local relX = math.clamp((input.Position.X - sliderBg.AbsolutePosition.X) / sliderBg.AbsoluteSize.X, 0, 1)
		value = math.round((minVal + (maxVal - minVal) * relX) * 10) / 10
		value = math.clamp(value, minVal, maxVal)
		sliderFill.Size = UDim2.new(relX, 0, 1, 0)
		sliderBtn.Position = UDim2.new(relX, -9, 0.5, -9)
		label.Text = labelText .. ": " .. tostring(value)
		valueDisplay.Text = tostring(value)
		callback(value)
	end

	local dragging = false

	sliderBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			updateSlider(input)
		end
	end)

	sliderBtn.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			updateSlider(input)
		end
	end)

	sliderBtn.InputEnded:Connect(function()
		dragging = false
	end)

	sliderBg.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			updateSlider(input)
		end
	end)

	return { setValue = function(v)
		value = math.clamp(v, minVal, maxVal)
		local relX = (value - minVal) / (maxVal - minVal)
		sliderFill.Size = UDim2.new(relX, 0, 1, 0)
		sliderBtn.Position = UDim2.new(relX, -9, 0.5, -9)
		label.Text = labelText .. ": " .. tostring(value)
		valueDisplay.Text = tostring(value)
		callback(value)
	end }
end

----------------------------------------------------------------
-- Cargar módulo ShovelNetwork
----------------------------------------------------------------

local function getShovelNetwork()
	local playerScripts = localPlayer:FindFirstChild("PlayerScripts")
	if not playerScripts then return nil end
	local ts = playerScripts:FindFirstChild("TS")
	if not ts then return nil end
	local network = ts:FindFirstChild("network")
	if not network then return nil end
	local shovelNetMod = network:FindFirstChild("ShovelNetwork")
	if not shovelNetMod then return nil end
	local success, result = pcall(require, shovelNetMod)
	if success then return result end
	return nil
end

local shovelNet = getShovelNetwork()
local ShovelEvents = shovelNet and shovelNet.ShovelEvents
local ShovelFunctions = shovelNet and shovelNet.ShovelFunctions

----------------------------------------------------------------
-- AUTO FARM TAB
----------------------------------------------------------------

local autoDigEnabled = false
local bestDetectorEnabled = false
local ultraCleanEnabled = false
local autoCleanEnabled = false

local originalFunctions = {}
local digConnections = {}
local cleanConnections = {}
local processing = {}
local isDigging = false
local currentSessionId = nil
local digInputConnection = nil

-- Auto Dig
local function startDigInput(sessionId)
	if digInputConnection then
		digInputConnection:Disconnect()
		digInputConnection = nil
	end
	
	isDigging = true
	currentSessionId = sessionId
	
	digInputConnection = runService.Heartbeat:Connect(function()
		if not autoDigEnabled or not isDigging then
			return
		end
		pcall(function()
			if ShovelEvents and ShovelEvents.DigInput then
				ShovelEvents.DigInput:fire(1)
			end
		end)
	end)
end

local function claimSurfacedItem()
	if not ShovelFunctions or not ShovelFunctions.GetSurfacedItems then return end
	pcall(function()
		local items = ShovelFunctions.GetSurfacedItems:invoke()
		if items and type(items) == "table" then
			for _, item in ipairs(items) do
				pcall(function()
					if ShovelEvents and ShovelEvents.SurfacedItemClaimed then
						ShovelEvents.SurfacedItemClaimed:fire(item.id, item.kg)
					end
				end)
			end
		end
	end)
end

local function setupDigEvents()
	if not ShovelEvents then return end
	
	if not digConnections.DigSceneStart then
		digConnections.DigSceneStart = ShovelEvents.DigSceneStart:connect(function(sessionId, itemId, kg, oneIn, position, isMint)
			if not autoDigEnabled then return end
			startDigInput(sessionId)
		end)
	end
	
	if not digConnections.DigSceneProgress then
		digConnections.DigSceneProgress = ShovelEvents.DigSceneProgress:connect(function(sessionId, progress)
			if not autoDigEnabled then return end
		end)
	end
	
	if not digConnections.DigSceneEnd then
		digConnections.DigSceneEnd = ShovelEvents.DigSceneEnd:connect(function(sessionId, success)
			if not autoDigEnabled then return end
			
			isDigging = false
			currentSessionId = nil
			
			if digInputConnection then
				digInputConnection:Disconnect()
				digInputConnection = nil
			end
			
			if success then
				task.wait(0.3)
				claimSurfacedItem()
			end
		end)
	end
	
	if not digConnections.SurfacedItemSpawned then
		digConnections.SurfacedItemSpawned = ShovelEvents.SurfacedItemSpawned:connect(function(itemData)
			if not autoDigEnabled then return end
			pcall(function()
				if ShovelEvents and ShovelEvents.SurfacedItemClaimed then
					ShovelEvents.SurfacedItemClaimed:fire(itemData.id, itemData.kg)
				end
			end)
		end)
	end
end

createToggle(autoFarmContent, "Auto Dig", false, function(state)
	autoDigEnabled = state
	
	if state then
		isDigging = false
		currentSessionId = nil
		setupDigEvents()
	else
		isDigging = false
		currentSessionId = nil
		if digInputConnection then
			digInputConnection:Disconnect()
			digInputConnection = nil
		end
	end
end)

-- Auto Clean
local itemsNetMod = localPlayer:FindFirstChild("PlayerScripts") and localPlayer.PlayerScripts:FindFirstChild("TS") and localPlayer.PlayerScripts.TS:FindFirstChild("network") and localPlayer.PlayerScripts.TS.network:FindFirstChild("ItemsNetwork")
local itemsNet = itemsNetMod and require(itemsNetMod)
local ItemsFunctions = itemsNet and itemsNet.ItemsFunctions
local ItemsEvents = itemsNet and itemsNet.ItemsEvents

local function cleanTool(tool)
	if not tool or not tool:IsA("Tool") then return end
	local invId = tool:GetAttribute("inventoryId")
	local isDirty = tool:GetAttribute("dirty")
	
	if isDirty and invId and not processing[invId] then
		processing[invId] = true
		task.spawn(function()
			pcall(function()
				if ItemsFunctions and ItemsFunctions.beginCleaning then
					local promise = ItemsFunctions.beginCleaning:invoke(invId)
					if promise and promise.expect then
						promise:expect()
					end
				end
				task.wait(0.05)
				if ItemsEvents and ItemsEvents.finishCleaning then
					ItemsEvents.finishCleaning:fire(invId)
				end
			end)
			task.wait(0.25)
			processing[invId] = nil
		end)
	end
end

local function scanAll()
	if localPlayer:FindFirstChild("Backpack") then
		for _, t in ipairs(localPlayer.Backpack:GetChildren()) do
			if t:GetAttribute("dirty") then
				cleanTool(t)
				task.wait(0.08)
			end
		end
	end
	if localPlayer.Character then
		for _, t in ipairs(localPlayer.Character:GetChildren()) do
			if t:IsA("Tool") and t:GetAttribute("dirty") then
				cleanTool(t)
				task.wait(0.08)
			end
		end
	end
end

createToggle(autoFarmContent, "Auto Clean", false, function(state)
	autoCleanEnabled = state
	
	if state then
		scanAll()
		
		if cleanConnections.BackpackConn then cleanConnections.BackpackConn:Disconnect() end
		if localPlayer:FindFirstChild("Backpack") then
			cleanConnections.BackpackConn = localPlayer.Backpack.ChildAdded:Connect(function(child)
				task.wait(0.05)
				cleanTool(child)
			end)
		end
		
		if cleanConnections.CharConn then cleanConnections.CharConn:Disconnect() end
		if localPlayer.Character then
			cleanConnections.CharConn = localPlayer.Character.ChildAdded:Connect(function(child)
				task.wait(0.05)
				cleanTool(child)
			end)
		end
		
		if cleanConnections.PlayerConn then cleanConnections.PlayerConn:Disconnect() end
		cleanConnections.PlayerConn = localPlayer.CharacterAdded:Connect(function(char)
			task.wait(0.5)
			if cleanConnections.CharConn then cleanConnections.CharConn:Disconnect() end
			cleanConnections.CharConn = char.ChildAdded:Connect(function(child)
				task.wait(0.05)
				cleanTool(child)
			end)
			local bp = localPlayer:WaitForChild("Backpack")
			if cleanConnections.BackpackConn then cleanConnections.BackpackConn:Disconnect() end
			cleanConnections.BackpackConn = bp.ChildAdded:Connect(function(child)
				task.wait(0.05)
				cleanTool(child)
			end)
		end)
		
		if cleanConnections.Loop then cleanConnections.Loop:Disconnect() end
		local lastCheck = 0
		cleanConnections.Loop = runService.Heartbeat:Connect(function()
			local now = os.clock()
			if now - lastCheck >= 0.8 then
				lastCheck = now
				scanAll()
			end
		end)
	else
		for key, conn in pairs(cleanConnections) do
			if conn then
				pcall(function() conn:Disconnect() end)
				cleanConnections[key] = nil
			end
		end
		for k in pairs(processing) do
			processing[k] = nil
		end
	end
end)

-- Best Detector
local function getModule(path)
	local module = replicatedStorage
	for _, part in ipairs(path) do
		module = module and module:FindFirstChild(part)
		if not module then break end
	end
	if module then
		local success, result = pcall(require, module)
		if success then return result end
	end
	return nil
end

createToggle(autoFarmContent, "Best Detector", false, function(state)
	bestDetectorEnabled = state
	local Detectors = getModule({"TS", "constants", "digging", "Detectors"})
	if state and Detectors and Detectors.Detectors then
		if not originalFunctions.Detectors then
			originalFunctions.Detectors = Detectors.Detectors
		end
		for id, data in pairs(Detectors.Detectors) do
			data.luck = 99999
			data.rarityBias = 99999
			data.range = 999
			data.junkFloor = 0
		end
	elseif not state and Detectors and originalFunctions.Detectors then
		Detectors.Detectors = originalFunctions.Detectors
		originalFunctions.Detectors = nil
	end
end)

-- Ultra Clean
createToggle(autoFarmContent, "Ultra Clean", false, function(state)
	ultraCleanEnabled = state
	local SprayBottles = getModule({"TS", "constants", "cleaning", "SprayBottles"})
	if state and SprayBottles and SprayBottles.SprayBottles then
		if not originalFunctions.SprayBottles then
			originalFunctions.SprayBottles = SprayBottles.SprayBottles
		end
		for id, data in pairs(SprayBottles.SprayBottles) do
			data.dissolveRate = 999
			data.rangeRating = 999
			data.dissolveRadius = 999
		end
	elseif not state and SprayBottles and originalFunctions.SprayBottles then
		SprayBottles.SprayBottles = originalFunctions.SprayBottles
		originalFunctions.SprayBottles = nil
	end
end)

----------------------------------------------------------------
-- MOVEMENT TAB
----------------------------------------------------------------

local speedEnabled = false
local currentSpeed = 16
local noClipEnabled = false
local infiniteJumpEnabled = false

createToggle(movementContent, "Custom Speed", false, function(state)
	speedEnabled = state
	if not state then
		local char = localPlayer.Character
		if char and char:FindFirstChild("Humanoid") then
			char.Humanoid.WalkSpeed = 16
		end
	end
end)

createSlider(movementContent, "Speed", 16, 120, 16, function(val)
	currentSpeed = val
	if speedEnabled then
		local char = localPlayer.Character
		if char and char:FindFirstChild("Humanoid") then
			char.Humanoid.WalkSpeed = val
		end
	end
end)

createToggle(movementContent, "NoClip", false, function(state)
	noClipEnabled = state
	local char = localPlayer.Character
	if char then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = not state
			end
		end
	end
end)

createToggle(movementContent, "Infinite Jump", false, function(state)
	infiniteJumpEnabled = state
end)

runService.Stepped:Connect(function()
	if speedEnabled then
		local char = localPlayer.Character
		if char and char:FindFirstChild("Humanoid") then
			local hum = char.Humanoid
			if hum.WalkSpeed ~= currentSpeed then
				hum.WalkSpeed = currentSpeed
			end
		end
	end
end)

runService.Stepped:Connect(function()
	if noClipEnabled then
		local char = localPlayer.Character
		if char then
			for _, part in ipairs(char:GetDescendants()) do
				if part:IsA("BasePart") and part.CanCollide == true then
					part.CanCollide = false
				end
			end
		end
	end
end)

-- Infinite Jump
local function onJump()
	if infiniteJumpEnabled then
		local char = localPlayer.Character
		if char then
			local hum = char:FindFirstChild("Humanoid")
			if hum then
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
				task.wait(0.05)
				hum:ChangeState(Enum.HumanoidStateType.Jumping)
			end
		end
	end
end

userInputService.JumpRequest:Connect(onJump)

local function onCharacterAdded(char)
	task.wait(0.1)
	if speedEnabled then
		local hum = char:FindFirstChild("Humanoid")
		if hum then
			hum.WalkSpeed = currentSpeed
		end
	end
	if noClipEnabled then
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end
end

localPlayer.CharacterAdded:Connect(onCharacterAdded)

if localPlayer.Character then
	task.wait(0.1)
	onCharacterAdded(localPlayer.Character)
end

----------------------------------------------------------------
-- AUTO CLICK
----------------------------------------------------------------

local autoClickEnabled = false
local autoClickConnection = nil
local autoClickButton = nil

local function createAutoClickButton()
	if autoClickButton then
		autoClickButton:Destroy()
		autoClickButton = nil
	end
	
	autoClickButton = Instance.new("TextButton")
	autoClickButton.Size = UDim2.fromOffset(90, 45)
	autoClickButton.Position = UDim2.new(0.8, 0, 0.4, 0)
	autoClickButton.BackgroundColor3 = Color3.fromRGB(30, 30, 35)
	autoClickButton.Text = "CLICK: OFF"
	autoClickButton.Font = Enum.Font.GothamBold
	autoClickButton.TextSize = 14
	autoClickButton.TextColor3 = COLOR_TEXT
	autoClickButton.AutoButtonColor = false
	autoClickButton.Active = true
	autoClickButton.ZIndex = 10
	autoClickButton.Parent = screenGui
	corner(autoClickButton, 8)
	stroke(autoClickButton, COLOR_ACCENT, 1.5, 0.3)
	
	makeDraggable(autoClickButton, autoClickButton)
	
	local function toggleAutoClick()
		autoClickEnabled = not autoClickEnabled
		autoClickButton.BackgroundColor3 = autoClickEnabled and COLOR_GREEN or Color3.fromRGB(30, 30, 35)
		autoClickButton.Text = autoClickEnabled and "CLICK: ON" or "CLICK: OFF"
		
		if autoClickEnabled then
			if not autoClickConnection then
				autoClickConnection = runService.Heartbeat:Connect(function()
					if autoClickEnabled then
						virtualInput:SendMouseButtonEvent(0, 0, 0, true, game, 0)
						task.wait()
						virtualInput:SendMouseButtonEvent(0, 0, 0, false, game, 0)
					end
				end)
			end		else
			if autoClickConnection then
				autoClickConnection:Disconnect()
				autoClickConnection = nil
			end
		end
	end
	
	autoClickButton.MouseButton1Click:Connect(toggleAutoClick)
	autoClickButton.TouchTap:Connect(toggleAutoClick)
end

local autoClickButtonVisible = false

createToggle(autoFarmContent, "Auto Click (Botón flotante)", false, function(state)
	autoClickButtonVisible = state
	if state then
		createAutoClickButton()
	else
		if autoClickButton then
			autoClickButton:Destroy()
			autoClickButton = nil
		end
		autoClickEnabled = false
		if autoClickConnection then
			autoClickConnection:Disconnect()
			autoClickConnection = nil
		end
	end
end)

----------------------------------------------------------------
-- ISLAND TAB (Botones de teletransporte)
----------------------------------------------------------------

local function createTeleportButton(parent, text, position, color)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0.8, 0, 0, 50)
	btn.Position = UDim2.new(0.1, 0, 0, #parent:GetChildren() * 60 + 10)
	btn.BackgroundColor3 = color or Color3.fromRGB(25, 25, 30)
	btn.Text = text
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 16
	btn.TextColor3 = COLOR_TEXT
	btn.AutoButtonColor = false
	btn.Active = true
	btn.Parent = parent
	corner(btn, 8)
	stroke(btn, COLOR_ACCENT, 1, 0.3)
	
	hoverColor(btn, color or Color3.fromRGB(25, 25, 30), Color3.fromRGB(40, 40, 50))
	
	btn.MouseButton1Click:Connect(function()
		local char = localPlayer.Character
		if char then
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if hrp then
				hrp.CFrame = CFrame.new(position)
				print("Teletransportado a:", text)
			end
		end
	end)
	
	btn.TouchTap:Connect(function()
		local char = localPlayer.Character
		if char then
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if hrp then
				hrp.CFrame = CFrame.new(position)
				print("Teletransportado a:", text)
			end
		end
	end)
	
	return btn
end

-- Botones de islas
createTeleportButton(islandContent, "🏝️ Shipwreck Cove", Vector3.new(1386.23, 19.30, 46.60), Color3.fromRGB(30, 60, 100))
createTeleportButton(islandContent, "🏠 Home Beach", Vector3.new(-171.26, 19.00, -441.91), Color3.fromRGB(60, 130, 60))
createTeleportButton(islandContent, "🚢 Shipwreck Cove (New)", Vector3.new(2554.83, 31.00, 1985.86), Color3.fromRGB(100, 70, 40))

----------------------------------------------------------------
-- Open/close logic
----------------------------------------------------------------

local guiOpen = false

local function setOpen(state)
	guiOpen = state
	if state then
		mainFrame.Visible = true
		mainFrame.Size = UDim2.fromOffset(640, 0)
		tweenService:Create(mainFrame, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Size = UDim2.fromOffset(640, 420)
		}):Play()
	else
		local tween = tweenService:Create(mainFrame, TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
			Size = UDim2.fromOffset(640, 0)
		})
		tween:Play()
		tween.Completed:Connect(function()
			mainFrame.Visible = false
		end)
	end
end

toggleButton.MouseButton1Click:Connect(function()
	setOpen(not guiOpen)
end)

closeButton.MouseButton1Click:Connect(function()
	setOpen(false)
end)

----------------------------------------------------------------
-- Destroy GUI
----------------------------------------------------------------

local destroyed = false

destroyButton.MouseButton1Down:Connect(function()
	if destroyed then return end
	destroyed = true

	destroyButton.Active = false
	toggleButton.Active = false
	closeButton.Active = false

	screenGui:Destroy()

	if getgenv().ChitukHub == ChitukHub then
		getgenv().ChitukHub = nil
	end
end)

getgenv().ChitukHub = ChitukHub

return ChitukHub
