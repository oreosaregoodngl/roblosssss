local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local hud = player.PlayerGui:WaitForChild("Hud")

local ShopFrame = hud:WaitForChild("ShopGui"):WaitForChild("ShopFrame")
local buttongui = hud:WaitForChild("SideButtonsGui")
local OpenShopButton = buttongui:WaitForChild("ShopButton")
local CloseButton = ShopFrame:WaitForChild("CloseButton")
local CharacterGrid = ShopFrame:WaitForChild("CharacterGrid")
local SkinGrid = ShopFrame:WaitForChild("SkinGrid")
local StatsAbilitiesFrame = ShopFrame:WaitForChild("Stats/AbilitiesFrame")
local Abilitylist = StatsAbilitiesFrame:WaitForChild("AbilityList")
local StatFrame = Abilitylist:WaitForChild("StatFrame")
local AbilityFrame = Abilitylist:WaitForChild("AbilityFrame")
local KillerButton = ShopFrame:WaitForChild("KillerButton")
local SurvivorButton = ShopFrame:WaitForChild("SurvivorButton")

local currentCategory = "Survivors"
local selectedCharacter = nil

-- everything below is fake test data, swap back to the real folders/remotes later
local mones = 1200

local sampleStats = {
	{ name = "Health", description = "120", icon = "" },
	{ name = "Speed", description = "16", icon = "" },
}
local sampleAbilities = {
	{ name = "Dash", description = "Quick burst forward", icon = "" },
	{ name = "Cloak", description = "Go invisible for 3s", icon = "" },
}

local fakeData = {
	Survivors = {
		{ name = "Naul", price = 0, owned = true, ownedSkins = { Default = true }, skins = { Default = 0, CandyCane = 300 } },
		{ name = "Nurse", price = 500, owned = false, ownedSkins = { Default = true }, skins = { Default = 0, Festive = 400, Garden = 250 } },
		{ name = "Sprinter", price = 750, owned = false, ownedSkins = { Default = true }, skins = { Default = 0, Reindeer = 500 } },
	},
	Killers = {
		{ name = "Null", price = 0, owned = true, ownedSkins = { Default = true }, skins = { Default = 0, OMEGA = 1000, Statue = 600, Inverted = 450 } },
		{ name = "Mimic", price = 800, owned = false, ownedSkins = { Default = true }, skins = { Default = 0 } },
	},
}

local function findEntry(category, name)
	for _, e in ipairs(fakeData[category]) do
		if e.name == name then return e end
	end
end

local function toggleMenu(open)
	local goal = { Position = open and UDim2.new(0.15, 0, 0.5, 0) or UDim2.new(0.15, 0, 1.5, 0) }
	TweenService:Create(ShopFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quad), goal):Play()
end
OpenShopButton.MouseButton1Click:Connect(function() toggleMenu(true) end)
CloseButton.MouseButton1Click:Connect(function() toggleMenu(false) end)

local function toggleButtons(hover, button)
	if button == CloseButton then
		local goal = { Size = hover and UDim2.new(0, 0, 0.095, 0) or UDim2.new(0, 0, 0.08, 0) }
		TweenService:Create(CloseButton, TweenInfo.new(0.2, Enum.EasingStyle.Quad), goal):Play()

	elseif button == SurvivorButton then
		local goal = {
			Position = hover and UDim2.new(0.03, 0, 0.30, 0) or UDim2.new(0.025, 0, 0.30, 0),
			Size = hover and UDim2.new(0.25, 0, 0.12, 0) or UDim2.new(0.24, 0, 0.11, 0),
		}
		TweenService:Create(SurvivorButton, TweenInfo.new(0.2, Enum.EasingStyle.Quad), goal):Play()

	elseif button == KillerButton then
		local goal = {
			Position = hover and UDim2.new(0.03, 0, 0.16, 0) or UDim2.new(0.025, 0, 0.16, 0),
			Size = hover and UDim2.new(0.25, 0, 0.12, 0) or UDim2.new(0.24, 0, 0.11, 0),
		}
		TweenService:Create(KillerButton, TweenInfo.new(0.2, Enum.EasingStyle.Quad), goal):Play()
	end
end

CloseButton.MouseEnter:Connect(function() toggleButtons(true, CloseButton) end)
CloseButton.MouseLeave:Connect(function() toggleButtons(false, CloseButton) end)
SurvivorButton.MouseEnter:Connect(function() toggleButtons(true, SurvivorButton) end)
SurvivorButton.MouseLeave:Connect(function() toggleButtons(false, SurvivorButton) end)
KillerButton.MouseEnter:Connect(function() toggleButtons(true, KillerButton) end)
KillerButton.MouseLeave:Connect(function() toggleButtons(false, KillerButton) end)

local function clearGrid(grid)
	for _, child in ipairs(grid:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end
end

local function loadSkins(entry)
	clearGrid(SkinGrid)
	selectedCharacter = entry

	for skinName, price in pairs(entry.skins) do
		local button = Instance.new("TextButton")
		button.Size = UDim2.new(1, 0, 1, 0)
		button.TextWrapped = true
		button.Parent = SkinGrid

		local imageLabel = Instance.new("ImageLabel")
		imageLabel.Size = UDim2.new(1, 0, 1, 0)
		imageLabel.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
		imageLabel.BackgroundTransparency = 0
		imageLabel.Image = ""
		imageLabel.ZIndex = 0
		imageLabel.Parent = button

		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.new(0.9, 0, 1, 0)
		nameLabel.Position = UDim2.new(0.05, 0, 0, 0)
		nameLabel.BackgroundTransparency = 1
		nameLabel.TextColor3 = Color3.new(1, 1, 1)
		nameLabel.Font = Enum.Font.SourceSansBold
		nameLabel.TextSize = 20
		nameLabel.TextXAlignment = Enum.TextXAlignment.Center
		nameLabel.ZIndex = 2
		nameLabel.Parent = button

		local uiaspectratio = Instance.new("UIAspectRatioConstraint")
		uiaspectratio.AspectRatio = 1
		uiaspectratio.Parent = button

		local cost = tonumber(price) or 0
		local owned = entry.ownedSkins[skinName] == true
		nameLabel.Text = owned and (skinName .. "\nOwned") or (skinName .. "\n" .. cost)

		button.MouseButton1Click:Connect(function()
			if not entry.owned then warn("You don't own this character yet!") return end
			if entry.ownedSkins[skinName] then warn("Already own this skin!") return end
			if mones < cost then warn("Not enough Mones!") return end
			mones -= cost
			entry.ownedSkins[skinName] = true
			nameLabel.Text = skinName .. "\nOwned"
			print("bought skin", skinName, "mones left", mones)
		end)
	end

	SkinGrid.Visible = true
end

local function showStats(entry)
	for _, child in ipairs(StatFrame:GetChildren()) do
		if child:IsA("GuiObject") and child.Name ~= "UIGridLayout" then child:Destroy() end
	end
	for _, child in ipairs(AbilityFrame:GetChildren()) do
		if child:IsA("GuiObject") and child.Name ~= "UIGridLayout" then child:Destroy() end
	end

	for _, stat in ipairs(entry.stats or sampleStats) do
		local container = Instance.new("Frame")
		container.Size = UDim2.new(1, 0, 0.2, 0)
		container.BackgroundTransparency = 1
		container.Name = "StatContainer"
		container.Parent = StatFrame

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, 0, 1, 0)
		label.BackgroundTransparency = 1
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Font = Enum.Font.Gotham
		label.TextSize = 16
		label.TextColor3 = Color3.new(1, 1, 1)
		label.Text = (stat.name or "Stat") .. ": " .. (stat.description or "")
		label.Parent = container
	end

	for _, ability in ipairs(entry.abilities or sampleAbilities) do
		local container = Instance.new("Frame")
		container.Size = UDim2.new(1, 0, 0.3, 0)
		container.BackgroundTransparency = 1
		container.Name = "AbilityContainer"
		container.Parent = AbilityFrame

		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, 0, 1, 0)
		label.BackgroundTransparency = 1
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextWrapped = true
		label.Font = Enum.Font.Gotham
		label.TextSize = 13
		label.TextColor3 = Color3.new(1, 1, 1)
		label.Text = (ability.name or "Ability") .. ": " .. (ability.description or "")
		label.Parent = container
	end
end

local function loadCharacters(category)
	currentCategory = category
	selectedCharacter = nil
	clearGrid(CharacterGrid)
	SkinGrid.Visible = true
	StatsAbilitiesFrame.Visible = true
	CharacterGrid.Visible = true

	for _, entry in ipairs(fakeData[category]) do
		local button = Instance.new("TextButton")
		button.Size = UDim2.new(1, 0, 1.1, 0)
		button.TextWrapped = true
		button.BackgroundTransparency = 1
		button.Parent = CharacterGrid

		local viewport = Instance.new("ImageLabel")
		viewport.Name = "Viewport"
		viewport.Image = ""
		viewport.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
		viewport.Size = UDim2.new(0.9, 0, 0.7, 0)
		viewport.Position = UDim2.new(0.05, 0, 0.05, 0)
		viewport.ZIndex = 0
		viewport.Parent = button

		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.new(0.9, 0, 0.3, 0)
		nameLabel.Position = UDim2.new(0.05, 0, 0.7, 0)
		nameLabel.BackgroundTransparency = 1
		nameLabel.TextColor3 = Color3.new(1, 1, 1)
		nameLabel.Font = Enum.Font.SourceSansBold
		nameLabel.TextSize = 18
		nameLabel.TextXAlignment = Enum.TextXAlignment.Center
		nameLabel.ZIndex = 2
		nameLabel.Parent = button

		local uiaspectratio = Instance.new("UIAspectRatioConstraint")
		uiaspectratio.AspectRatio = 1
		uiaspectratio.Parent = button

		nameLabel.Text = entry.owned and (entry.name .. "\nOwned") or (entry.name .. "\n" .. entry.price)

		button.MouseButton1Click:Connect(function()
			selectedCharacter = entry
			showStats(entry)

			if entry.owned then
				loadSkins(entry)
				return
			end
			if mones < entry.price then warn("Not enough Mones!") return end
			mones -= entry.price
			entry.owned = true
			nameLabel.Text = entry.name .. "\nOwned"
			print("bought", entry.name, "mones left", mones)
			loadSkins(entry)
		end)
	end
end

KillerButton.MouseButton1Click:Connect(function() loadCharacters("Killers") end)
SurvivorButton.MouseButton1Click:Connect(function() loadCharacters("Survivors") end)