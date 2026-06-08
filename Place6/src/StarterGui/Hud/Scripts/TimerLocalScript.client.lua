local Players = game:GetService("Players")
local tweenService = game:GetService("TweenService")
local runService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local hud = playerGui:WaitForChild("Hud")
local text = hud:WaitForChild("TimeGui"):WaitForChild("TimeFrame"):WaitForChild("TextLabel")
local fade = hud:WaitForChild("FadeGui"):WaitForChild("FadeFrame")

local function formatTime(seconds)
	seconds = math.floor(seconds)
	local minutes = math.floor(seconds / 60)
	local secs = seconds % 60
	if secs < 10 then
		secs = "0" .. secs
	end
	return minutes .. ":" .. secs
end

local function toggleFade(open)
	local goal = {}
	goal.BackgroundTransparency = open and 0 or 1
	tweenService:Create(fade, TweenInfo.new(0.75, Enum.EasingStyle.Linear), goal):Play()
end

-- quick fade flash whenever we swap between lobby and round
workspace:GetAttributeChangedSignal("inLobby"):Connect(function()
	task.spawn(function()
		toggleFade(true)
		task.wait(1.25)
		toggleFade(false)
	end)
end)

runService.RenderStepped:Connect(function()
	local inLobby = workspace:GetAttribute("inLobby")
	if inLobby == nil then
		return
	end

	-- lobby / intermission
	if inLobby == true then
		local result = workspace:GetAttribute("RoundResult")
		if result then
			if result == "Killer" then
				text.Text = "Killer wins!"
			elseif result == "Survivors" then
				text.Text = "Survivors escaped!"
			else
				text.Text = "Round over"
			end
			text.TextColor3 = Color3.fromRGB(255, 255, 255)
			return
		end

		local lobbyEndTime = workspace:GetAttribute("LobbyEndTime")
		if not lobbyEndTime then
			return
		end

		if #Players:GetPlayers() < 2 then
			text.Text = "Waiting for players..."
			text.TextColor3 = Color3.fromRGB(0, 0, 0)
			return
		end

		local timeLeft = math.max(lobbyEndTime - workspace:GetServerTimeNow(), 0)
		text.Text = formatTime(timeLeft)
		text.TextColor3 = timeLeft <= 15 and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(0, 0, 0)

		-- round
	else
		local roundEndTime = workspace:GetAttribute("RoundEndTime")
		if not roundEndTime then
			return
		end

		local timeLeft = math.max(roundEndTime - workspace:GetServerTimeNow(), 0)
		text.Text = formatTime(timeLeft)
		text.TextColor3 = timeLeft <= 15 and Color3.fromRGB(255, 0, 0) or Color3.fromRGB(0, 0, 0)
	end
end)