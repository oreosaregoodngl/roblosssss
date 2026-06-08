local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local hud = player.PlayerGui:WaitForChild("Hud")
local gui = hud:WaitForChild("CharacterGui")

local buttongui = hud:WaitForChild("SideButtonsGui")
local OpenMenuButton = buttongui:WaitForChild("OpenMenuButton")
local MenuFrame = gui:WaitForChild("MenuFrame")
local ButtonFrame = MenuFrame:WaitForChild("ButtonFrame")
local SurvivorButton = ButtonFrame:WaitForChild("SurvivorButton")
local KillerButton = ButtonFrame:WaitForChild("KillerButton")
local SelectButton = ButtonFrame:WaitForChild("SelectButton")
local CharacterList = MenuFrame:WaitForChild("CharacterList")
local CloseButton = MenuFrame:WaitForChild("CloseButton")
local StatsAbilitiesFrame = MenuFrame:WaitForChild("Stats/AbilitiesFrame")
local Abilitylist = StatsAbilitiesFrame:WaitForChild("AbilityList")
local StatFrame = Abilitylist:WaitForChild("StatFrame")
local AbilityFrame = Abilitylist:WaitForChild("AbilityFrame")
local SkinsFrame = MenuFrame:WaitForChild("SkinsFrame")
local SkinList = SkinsFrame:WaitForChild("SkinList")
local BackgroundFrame = gui:WaitForChild("BackgroundDarkFrame")
local BackgroundDark = BackgroundFrame:WaitForChild("BackgroundDark")

local currentCategory = "Survivors"
local selectedCharacter = nil

local THEMES = {
	Survivors = { main = Color3.fromRGB(64, 156, 255), deep = Color3.fromRGB(22, 34, 58) },
	Killers = { main = Color3.fromRGB(234, 66, 90), deep = Color3.fromRGB(54, 22, 30) },
}
local function theme() return THEMES[currentCategory] end

local sampleStats = {
	{ name = "Health", description = "120" },
	{ name = "Speed", description = "16" },
}
local sampleAbilities = {
	{ name = "Dash", description = "Quick burst forward" },
	{ name = "Cloak", description = "Go invisible for 3s" },
}

local fakeData = {
	Survivors = {
		{ name = "Naul", owned = true, ownedSkins = { Default = true, CandyCane = true }, skins = { "Default", "CandyCane" } },
		{ name = "Nurse", owned = true, ownedSkins = { Default = true }, skins = { "Default", "Festive", "Garden" } },
		{ name = "Sprinter", owned = true, ownedSkins = { Default = true, Reindeer = true }, skins = { "Default", "Reindeer" } },
	},
	Killers = {
		{ name = "Null", owned = true, ownedSkins = { Default = true, OMEGA = true }, skins = { "Default", "OMEGA", "Statue", "Inverted" } },
		{ name = "Mimic", owned = true, ownedSkins = { Default = true }, skins = { "Default" } },
	},
}

-- styling helpers
local function round(inst, px)
	local c = inst:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px)
	c.Parent = inst
	return c
end
local function stroke(inst, color, thickness)
	local s = inst:FindFirstChildOfClass("UIStroke") or Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end
local function gradient(inst, c1, c2, rot)
	local g = inst:FindFirstChildOfClass("UIGradient") or Instance.new("UIGradient")
	g.Color = ColorSequence.new(c1, c2)
	g.Rotation = rot or 90
	g.Parent = inst
	return g
end
local function pad(inst, px)
	local p = inst:FindFirstChildOfClass("UIPadding") or Instance.new("UIPadding")
	p.PaddingLeft, p.PaddingRight = UDim.new(0, px), UDim.new(0, px)
	p.PaddingTop, p.PaddingBottom = UDim.new(0, px), UDim.new(0, px)
	p.Parent = inst
	return p
end

-- one time look pass on the static frames
MenuFrame.BackgroundColor3 = Color3.fromRGB(15, 16, 23)
MenuFrame.BackgroundTransparency = 0.05
round(MenuFrame, 16)
gradient(MenuFrame, Color3.fromRGB(30, 32, 46), Color3.fromRGB(13, 14, 20), 90)
stroke(MenuFrame, theme().main, 1.5)

BackgroundDark.Image = ""
BackgroundDark.BackgroundColor3 = Color3.new(0, 0, 0)
BackgroundDark.BackgroundTransparency = 1

local function styleScroller(frame, cell)
	frame.BackgroundColor3 = Color3.fromRGB(11, 12, 18)
	frame.BackgroundTransparency = 0.25
	frame.ScrollBarThickness = 5
	frame.ScrollBarImageColor3 = theme().main
	frame.ScrollingDirection = Enum.ScrollingDirection.Y
	frame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	frame.CanvasSize = UDim2.new(0, 0, 0, 0)
	round(frame, 12)
	pad(frame, 8)
	stroke(frame, theme().main, 1.5)
	local g = frame:FindFirstChildOfClass("UIGridLayout") or Instance.new("UIGridLayout")
	g.CellSize = cell
	g.CellPadding = UDim2.new(0, 12, 0, 12)
	g.FillDirection = Enum.FillDirection.Horizontal
	g.SortOrder = Enum.SortOrder.LayoutOrder
	g.HorizontalAlignment = Enum.HorizontalAlignment.Center
	g.FillDirectionMaxCells = 0
	g.Parent = frame
end
styleScroller(CharacterList, UDim2.new(0, 150, 0, 185))
styleScroller(SkinList, UDim2.new(0, 120, 0, 120))

SkinsFrame.BackgroundColor3 = Color3.fromRGB(15, 16, 23)
SkinsFrame.BackgroundTransparency = 0.1
round(SkinsFrame, 12)
stroke(SkinsFrame, theme().main, 1.5)

StatsAbilitiesFrame.BackgroundColor3 = Color3.fromRGB(15, 16, 23)
StatsAbilitiesFrame.BackgroundTransparency = 0.1
round(StatsAbilitiesFrame, 12)
pad(StatsAbilitiesFrame, 10)
stroke(StatsAbilitiesFrame, theme().main, 1.5)

local function styleNav(button, color, text)
	button.AutoButtonColor = false
	button.BackgroundColor3 = Color3.fromRGB(20, 22, 32)
	button.Text = ""
	round(button, 10)
	stroke(button, color, 1.5)
	gradient(button, color, Color3.fromRGB(18, 20, 30), 90)
	local lbl = button:FindFirstChildWhichIsA("TextLabel")
	if not lbl then
		lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.Parent = button
	end
	lbl.Font = Enum.Font.GothamBold
	lbl.TextColor3 = Color3.new(1, 1, 1)
	lbl.TextScaled = true
	lbl.Text = text
	local tc = lbl:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
	tc.MaxTextSize = 22
	tc.Parent = lbl
end
styleNav(KillerButton, THEMES.Killers.main, "KILLERS")
styleNav(SurvivorButton, THEMES.Survivors.main, "SURVIVORS")
styleNav(SelectButton, theme().main, "SELECT")

-- header
local header = MenuFrame:FindFirstChild("HeaderLabel") or Instance.new("TextLabel")
header.Name = "HeaderLabel"
header.Size = UDim2.new(0.6, 0, 0.09, 0)
header.Position = UDim2.new(0.32, 0, 0.02, 0)
header.BackgroundTransparency = 1
header.Font = Enum.Font.GothamBlack
header.TextColor3 = Color3.new(1, 1, 1)
header.TextScaled = true
header.TextXAlignment = Enum.TextXAlignment.Left
header.Text = "SELECT CHARACTER"
header.Parent = MenuFrame
local htc = header:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
htc.MaxTextSize = 30
htc.Parent = header

local menuScale = MenuFrame:FindFirstChildOfClass("UIScale") or Instance.new("UIScale")
menuScale.Scale = 0.92
menuScale.Parent = MenuFrame

local function applyTheme()
	local col = theme().main
	for _, f in ipairs({ MenuFrame, CharacterList, SkinList, SkinsFrame, StatsAbilitiesFrame, SelectButton }) do
		local s = f:FindFirstChildOfClass("UIStroke")
		if s then TweenService:Create(s, TweenInfo.new(0.3), { Color = col }):Play() end
	end
	CharacterList.ScrollBarImageColor3 = col
	SkinList.ScrollBarImageColor3 = col
	TweenService:Create(header, TweenInfo.new(0.3), { TextColor3 = col }):Play()
end

local function toggleMenu(open)
	TweenService:Create(MenuFrame, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Position = open and UDim2.new(0.15, 0, 0.5, 0) or UDim2.new(0.15, 0, 1.5, 0),
	}):Play()
	TweenService:Create(menuScale, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Scale = open and 1 or 0.92,
	}):Play()
	TweenService:Create(BackgroundDark, TweenInfo.new(0.5, Enum.EasingStyle.Quad), {
		BackgroundTransparency = open and 0.4 or 1,
	}):Play()
end

local function toggleButtons(hover, button)
	local s = button:FindFirstChildOfClass("UIStroke")
	if s then TweenService:Create(s, TweenInfo.new(0.2), { Thickness = hover and 3 or 1.5 }):Play() end

	if button == CloseButton then
		TweenService:Create(CloseButton, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {
			Size = hover and UDim2.new(0.06, 0, 0.06, 0) or UDim2.new(0.05, 0, 0.05, 0),
		}):Play()
	elseif button == SurvivorButton then
		TweenService:Create(SurvivorButton, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {
			Position = hover and UDim2.new(-0.03, 60, 0.17, 0) or UDim2.new(-0.025, 60, 0.18, 0),
			Size = hover and UDim2.new(0.21, 0, 0.125, 0) or UDim2.new(0.2, 0, 0.1, 0),
		}):Play()
	elseif button == KillerButton then
		TweenService:Create(KillerButton, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {
			Position = hover and UDim2.new(-0.03, 60, 0.06, 0) or UDim2.new(-0.025, 60, 0.07, 0),
			Size = hover and UDim2.new(0.21, 0, 0.125, 0) or UDim2.new(0.2, 0, 0.1, 0),
		}):Play()
	elseif button == SelectButton then
		TweenService:Create(SelectButton, TweenInfo.new(0.25, Enum.EasingStyle.Quad), {
			Position = hover and UDim2.new(-0.03, 60, 0.29, 0) or UDim2.new(-0.025, 60, 0.3, 0),
			Size = hover and UDim2.new(0.21, 0, 0.125, 0) or UDim2.new(0.2, 0, 0.1, 0),
		}):Play()
	end
end

OpenMenuButton.MouseButton1Click:Connect(function() toggleMenu(true) end)
CloseButton.MouseButton1Click:Connect(function() toggleMenu(false) end)
for _, b in ipairs({ CloseButton, SurvivorButton, KillerButton, SelectButton }) do
	b.MouseEnter:Connect(function() toggleButtons(true, b) end)
	b.MouseLeave:Connect(function() toggleButtons(false, b) end)
end

-- card factory + hover/select juice
local function makeCard(parent, title)
	local card = Instance.new("TextButton")
	card.Size = UDim2.new(1, 0, 1, 0)
	card.BackgroundColor3 = Color3.fromRGB(24, 26, 38)
	card.AutoButtonColor = false
	card.Text = ""
	card.ClipsDescendants = true
	card.Parent = parent
	round(card, 12)
	gradient(card, Color3.fromRGB(36, 39, 56), Color3.fromRGB(17, 18, 27), 90)
	local cs = stroke(card, theme().main, 1)
	cs.Transparency = 0.45

	local scale = Instance.new("UIScale")
	scale.Scale = 0
	scale.Parent = card

	local thumb = Instance.new("ImageLabel")
	thumb.Name = "Viewport"
	thumb.BackgroundColor3 = Color3.fromRGB(42, 45, 66)
	thumb.Image = ""
	thumb.Size = UDim2.new(1, -16, 0.62, 0)
	thumb.Position = UDim2.new(0, 8, 0, 8)
	thumb.Parent = card
	round(thumb, 8)
	gradient(thumb, theme().deep, Color3.fromRGB(28, 30, 44), 45)

	local name = Instance.new("TextLabel")
	name.Size = UDim2.new(1, -12, 0.24, 0)
	name.Position = UDim2.new(0, 6, 0.7, 0)
	name.BackgroundTransparency = 1
	name.Font = Enum.Font.GothamBold
	name.TextColor3 = Color3.new(1, 1, 1)
	name.TextScaled = true
	name.Text = title
	name.Parent = card
	local ntc = Instance.new("UITextSizeConstraint")
	ntc.MaxTextSize = 18
	ntc.Parent = name

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0.25, 0, 0, 3)
	bar.Position = UDim2.new(0.5, 0, 0.95, 0)
	bar.AnchorPoint = Vector2.new(0.5, 0)
	bar.BackgroundColor3 = theme().main
	bar.BorderSizePixel = 0
	bar.Parent = card
	round(bar, 2)

	return { card = card, scale = scale, stroke = cs, bar = bar }
end

local function hoverCard(p, on)
	TweenService:Create(p.scale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = on and 1.07 or 1 }):Play()
	TweenService:Create(p.stroke, TweenInfo.new(0.18), { Thickness = on and 2.5 or 1, Transparency = on and 0 or 0.45 }):Play()
	TweenService:Create(p.bar, TweenInfo.new(0.18), { Size = on and UDim2.new(0.7, 0, 0, 3) or UDim2.new(0.25, 0, 0, 3) }):Play()
end

-- fresh selection tracker per grid so a destroyed card never gets tweened
local function newSelector()
	local cur = nil
	return function(p, onClick)
		p.card.MouseEnter:Connect(function() if cur ~= p then hoverCard(p, true) end end)
		p.card.MouseLeave:Connect(function() if cur ~= p then hoverCard(p, false) end end)
		p.card.MouseButton1Click:Connect(function()
			if cur and cur ~= p then hoverCard(cur, false) end
			cur = p
			hoverCard(p, true)
			onClick()
		end)
	end
end

local function clearGrid(grid)
	for _, child in ipairs(grid:GetChildren()) do
		if child:IsA("TextButton") then child:Destroy() end
	end
end

local function showStats(entry)
	for _, child in ipairs(StatFrame:GetChildren()) do
		if child:IsA("GuiObject") and child.Name ~= "UIGridLayout" then child:Destroy() end
	end
	for _, child in ipairs(AbilityFrame:GetChildren()) do
		if child:IsA("GuiObject") and child.Name ~= "UIGridLayout" then child:Destroy() end
	end
	for _, stat in ipairs(entry.stats or sampleStats) do
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, 0, 0.2, 0)
		label.BackgroundTransparency = 1
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.Font = Enum.Font.GothamMedium
		label.TextSize = 16
		label.TextColor3 = Color3.fromRGB(210, 215, 230)
		label.Text = (stat.name or "Stat") .. "  ·  " .. (stat.description or "")
		label.Parent = StatFrame
	end
	for _, ability in ipairs(entry.abilities or sampleAbilities) do
		local label = Instance.new("TextLabel")
		label.Size = UDim2.new(1, 0, 0.3, 0)
		label.BackgroundTransparency = 1
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.TextWrapped = true
		label.Font = Enum.Font.Gotham
		label.TextSize = 13
		label.TextColor3 = Color3.fromRGB(180, 185, 205)
		label.Text = (ability.name or "Ability") .. ": " .. (ability.description or "")
		label.Parent = AbilityFrame
	end
end

local function loadSkins(entry)
	clearGrid(SkinList)
	local wire = newSelector()
	local i = 0
	for _, skinName in ipairs(entry.skins) do
		if entry.ownedSkins[skinName] then
			i += 1
			local p = makeCard(SkinList, skinName)
			wire(p, function()
				print("equipped skin:", currentCategory, entry.name, skinName)
			end)
			TweenService:Create(p.scale, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, i * 0.04), { Scale = 1 }):Play()
		end
	end
	SkinsFrame.Visible = true
end

local function loadCharacters(category)
	currentCategory = category
	selectedCharacter = nil
	clearGrid(CharacterList)
	CharacterList.Visible = true
	StatsAbilitiesFrame.Visible = true
	SkinsFrame.Visible = true
	applyTheme()

	TweenService:Create(KillerButton:FindFirstChildOfClass("UIStroke"), TweenInfo.new(0.25), { Transparency = category == "Killers" and 0 or 0.55 }):Play()
	TweenService:Create(SurvivorButton:FindFirstChildOfClass("UIStroke"), TweenInfo.new(0.25), { Transparency = category == "Survivors" and 0 or 0.55 }):Play()

	local wire = newSelector()
	local i = 0
	for _, entry in ipairs(fakeData[category]) do
		if entry.owned then
			i += 1
			local p = makeCard(CharacterList, entry.name)
			wire(p, function()
				selectedCharacter = entry
				showStats(entry)
				loadSkins(entry)
			end)
			TweenService:Create(p.scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, i * 0.05), { Scale = 1 }):Play()
		end
	end
end

SurvivorButton.MouseButton1Click:Connect(function() loadCharacters("Survivors") end)
KillerButton.MouseButton1Click:Connect(function() loadCharacters("Killers") end)
SelectButton.MouseButton1Click:Connect(function()
	if not selectedCharacter then return end
	print("equipped character:", currentCategory, selectedCharacter.name)
end)

loadCharacters(currentCategory)