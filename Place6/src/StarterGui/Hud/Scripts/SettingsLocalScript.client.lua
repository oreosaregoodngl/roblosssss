local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local remotes = ReplicatedStorage:WaitForChild("Remotes")

local Playergui = player:WaitForChild("PlayerGui")
local hud = player.PlayerGui:WaitForChild("Hud")
local buttongui = hud:WaitForChild("SideButtonsGui")
local SettingGui = hud:WaitForChild("SettingsGui")
local SettingsButton = buttongui:WaitForChild("SettingsButton")
local SettingsFrame = SettingGui:WaitForChild("SettingsFrame")
local BackgroundFrame = SettingGui:WaitForChild("BackgroundDarkFrame")
local BackgroundDark = BackgroundFrame:WaitForChild("BackgroundDark")
local CloseButton = SettingsFrame:WaitForChild("CloseButton")
local Scrollingframe = SettingsFrame:WaitForChild("ScrollingFrame")
local ShowHurtboxButton = Scrollingframe:WaitForChild("ShowHurtbox")

local Checkmark = "rbxassetid://73965231027852"
local Nothing = "rbxassetid://160612406"


local function toggleMenu(open)
	local goal2 = {}
	local goal = {}
	goal.Position = open and UDim2.new(0.15, 0, 0.15, 0) or UDim2.new(0.15, 0, 1.5, 0)
	goal2.ImageTransparency = open and 0 or 1
	TweenService:Create(SettingsFrame, TweenInfo.new(0.5, Enum.EasingStyle.Quad), goal):Play()
	TweenService:Create(BackgroundDark, TweenInfo.new(1, Enum.EasingStyle.Linear), goal2):Play()
end

-- Open/Close button functionality
SettingsButton.MouseButton1Click:Connect(function()
	toggleMenu(true)
end)

CloseButton.MouseButton1Click:Connect(function()
	toggleMenu(false)
end)
local function checkmark()
	if ShowHurtboxButton.Image == Nothing then
		ShowHurtboxButton.Image = Checkmark
	else 
		ShowHurtboxButton.Image = Nothing
	end
	 
end


ShowHurtboxButton.MouseButton1Click:Connect(checkmark)