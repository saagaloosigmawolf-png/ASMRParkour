--[[
  CheckpointService.luau
  Script → ServerScriptService
  Saves and loads player checkpoints via DataStore.
  Tag checkpoint parts with "Checkpoint" and set Attribute "CheckpointIndex".
--]]

local Players           = game:GetService("Players")
local DataStoreService  = game:GetService("DataStoreService")
local CollectionService = game:GetService("CollectionService")
local TweenService      = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CheckpointStore = DataStoreService:GetDataStore("CheckpointData_v2")

-- Ensure remotes exist
local remotes = ReplicatedStorage:FindFirstChild("AsmrRemotes")
if not remotes then
	remotes      = Instance.new("Folder")
	remotes.Name = "AsmrRemotes"
	remotes.Parent = ReplicatedStorage
end

local function getOrCreate(name, class)
	local existing = remotes:FindFirstChild(name)
	if existing then return existing end
	local r = Instance.new(class)
	r.Name   = name
	r.Parent = remotes
	return r
end

local collectOrb  = getOrCreate("CollectOrb",    "RemoteEvent")
local landingVFX  = getOrCreate("LandingVFX",    "RemoteEvent")
local setCheckpt  = getOrCreate("SetCheckpoint",  "RemoteEvent")
local setVolume   = getOrCreate("SetVolume",      "BindableEvent")

-- Checkpoint part positions indexed by CheckpointIndex attribute
local checkpointPositions = {}

for _, part in ipairs(CollectionService:GetTagged("Checkpoint")) do
	local index = part:GetAttribute("CheckpointIndex")
	if index then
		checkpointPositions[index] = part.Position + Vector3.new(0, 5, 0)

		-- Animate checkpoint beacon
		local beam = Instance.new("PointLight")
		beam.Brightness = 3
		beam.Range      = 20
		beam.Color      = Color3.fromRGB(255, 220, 100)
		beam.Parent     = part

		TweenService:Create(beam,
			TweenInfo.new(1.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
			{ Brightness = 6 }
		):Play()
	end
end

-- Orb cooldowns
local orbCooldowns = {}

collectOrb.OnServerEvent:Connect(function(player, orbType)
	local now = os.clock()
	if (now - (orbCooldowns[player.UserId] or 0)) < 0.1 then return end
	orbCooldowns[player.UserId] = now
	local reward = ({ Echo = 10, Aura = 5, Standard = 1 })[orbType] or 1
	print(("[Orb] %s +%d (%s)"):format(player.Name, reward, orbType))
	-- Add to leaderstats here
end)

-- Save checkpoint
setCheckpt.OnServerEvent:Connect(function(player, index)
	pcall(function()
		CheckpointStore:SetAsync(tostring(player.UserId), index)
	end)
	print(("[Checkpoint] Saved stage %d for %s"):format(index, player.Name))
end)

-- Load checkpoint on join and spawn player there
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		task.wait(1)
		local ok, savedIndex = pcall(function()
			return CheckpointStore:GetAsync(tostring(player.UserId))
		end)
		if ok and savedIndex and checkpointPositions[savedIndex] then
			local rootPart = character:FindFirstChild("HumanoidRootPart")
			if rootPart then
				rootPart.CFrame = CFrame.new(checkpointPositions[savedIndex])
				print(("[Checkpoint] Spawned %s at stage %d"):format(player.Name, savedIndex))
			end
		end
	end)
end)
