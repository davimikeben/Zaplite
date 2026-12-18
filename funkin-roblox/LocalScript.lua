--[[
	Funkin (Friday Night Funkin') — simplified Luau port for Roblox Studio

	How to use:
	1. Open Roblox Studio.
	2. In StarterPlayerScripts, insert a LocalScript (right-click -> Insert Object -> LocalScript) named e.g. "FunkinPort".
	3. Paste this code into the LocalScript.
	4. Play. Controls are the same as the original game: W/A/S/D or the arrow keys.

	Behavior (simplified port):
	- A demo song plays: one note per beat (BEAT seconds).
	- Hit the arrow that is currently active (within HIT_WINDOW after its beat) using W/A/S/D or the arrow keys.
	- Pressing the wrong arrow during a note's window misses that note.
	- Missing a note or pressing the wrong arrow costs health.
	- Health reaching 0 ends the game (Game Over).
]]

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
if not player then return end

-- ===== Configuration =====
local BEAT = 0.5            -- seconds between notes
local HIT_WINDOW = 0.18     -- press tolerance after the note time
local MAX_HEALTH = 100
local HIT_GAIN = 10
local MISS_PENALTY = 10
local WRONG_PENALTY = 15

-- Keys for each arrow (original game: WASD / arrow keys).
-- "ArrowUp" etc. are the usual KeyCode names; "Up" etc. are also accepted.
local ARROW_KEYS = {
	Up =   { "W", "ArrowUp", "Up" },
	Down = { "S", "ArrowDown", "Down" },
	Left = { "A", "ArrowLeft", "Left" },
	Right = { "D", "ArrowRight", "Right" },
}

-- Demo song: sequence of arrows, one note per beat
local SONG = {
	"Up", "Down", "Left", "Right",
	"Up", "Down", "Left", "Right",
	"Down", "Up", "Right", "Left",
	"Up", "Down", "Right", "Left",
	"Down", "Up", "Left", "Right",
	"Up", "Right", "Down", "Left",
	"Left", "Down", "Up", "Right",
}

-- Build the note list from the song
local notes = {}
for i = 1, #SONG do
	notes[i] = { t = (i - 1) * BEAT, arrow = SONG[i], done = false }
end

-- ===== Input state =====
local pressed = {}

local function isArrowDown(arrow)
	for _, name in ipairs(ARROW_KEYS[arrow]) do
		if pressed[name] then
			return true
		end
	end
	return false
end

local function arrowOfKey(keyName)
	for arrow, keys in pairs(ARROW_KEYS) do
		for _, name in ipairs(keys) do
			if name == keyName then
				return arrow
			end
		end
	end
	return nil
end

-- ===== Game state =====
local state = "menu" -- "menu" | "playing" | "finished" | "failed"
local health = MAX_HEALTH
local score = 0
local now = 0

local function startGame()
	if state ~= "menu" then return end
	state = "playing"
	health = MAX_HEALTH
	score = 0
	for i = 1, #notes do
		notes[i].done = false
	end
end

-- ===== UI =====
local playerGui = player:WaitForChild("PlayerGui")

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "FNFPort"
screenGui.ResetOnSpawn = true
screenGui.Parent = playerGui

local status = Instance.new("TextLabel")
status.Name = "Status"
status.Size = UDim2.new(500, 0, 400, 120)
status.AnchorPoint = Vector2.new(0.5, 0.5)
status.BackgroundTransparency = 1
status.Text = "Loading..."
status.TextColor3 = Color3.fromRGB(255, 255, 255)
status.TextScaled = true
status.Font = Enum.Font.SourceSansBold
status.TextWrapped = true
status.Parent = screenGui

local function updateStatus()
	local lines = {}
	if state == "menu" then
		lines[#lines + 1] = "Friday Night Funkin' (Roblox port)"
		lines[#lines + 1] = "Press any key (W/A/S/D or arrows) to start"
	elseif state == "playing" then
		lines[#lines + 1] = "Song: demo (beat = " .. BEAT .. "s)"
		lines[#lines + 1] = string.format("Health: %d / %d", math.floor(health), MAX_HEALTH)
		lines[#lines + 1] = "Score: " .. score
		for i = 1, #notes do
			local note = notes[i]
			if not note.done then
				if now >= note.t then
					lines[#lines + 1] = "Press: " .. note.arrow
					break
				end
			end
		end
	elseif state == "finished" then
		lines[#lines + 1] = "All notes passed! You win!"
	else
		lines[#lines + 1] = "Game over - you died!"
	end
	status.Text = table.concat(lines, "\n")
end

updateStatus()

-- ===== Input handling =====
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	local key = input.KeyCode
	if not key then return end
	local keyName = key.Name
	pressed[keyName] = true

	if state == "menu" then
		startGame()
		-- Don't keep the starting key held down.
		pressed[keyName] = nil
		return
	end

	if state == "playing" then
		local arrow = arrowOfKey(keyName)
		if arrow then
			-- If a note is currently in its press window and the pressed
			-- arrow is different, that's a miss for that note.
			for i = 1, #notes do
				local note = notes[i]
				if not note.done then
					local dt = now - note.t
					if dt >= 0 and dt <= HIT_WINDOW and arrow ~= note.arrow then
						note.done = true
						health = health - WRONG_PENALTY
						if health <= 0 then
							state = "failed"
						end
						break
					end
				end
			end
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode then
		pressed[input.KeyCode.Name] = nil
	end
end)

-- Clicking on the screen also starts the game from the menu
screenGui.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if state == "menu" then
		startGame()
	end
end)

-- ===== Game loop =====
RunService.Heartbeat:Connect(function(dt)
	now = now + dt

	if state == "playing" then
		for i = 1, #notes do
			local note = notes[i]
			if not note.done then
				local dtNote = now - note.t
				if dtNote > HIT_WINDOW then
					-- The press window passed without a hit: miss.
					note.done = true
					health = health - MISS_PENALTY
					if health <= 0 then
						state = "failed"
					end
				elseif dtNote >= 0 and isArrowDown(note.arrow) then
					-- Correct key is down during the press window: hit.
					note.done = true
					health = health + HIT_GAIN
					if health > MAX_HEALTH then
						health = MAX_HEALTH
					end
					score = score + 10
				end
			end
		end

		if state == "playing" then
			local allDone = true
			for i = 1, #notes do
				if not notes[i].done then
					allDone = false
					break
				end
			end
			if allDone then
				state = "finished"
			end
		end
	end

	updateStatus()
end)
