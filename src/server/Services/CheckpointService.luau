--[[
  CheckpointService.luau
  Script → ServerScriptService
--]]

local Players           = game:GetService("Players")
local DataStoreService  = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CheckpointStore = DataStoreService:GetDataStore("CheckpointData_v1")

local remotes = ReplicatedStorage:FindFirstChild("AsmrRemotes")
if not remotes then
	remotes        = Instance.new("Folder")
	remotes.Name   = "AsmrRemotes"
	remotes.Parent = ReplicatedStorage
end

local function getOrCreate(name, class)
	return remotes:FindFirstChild(name) or (function()
		local r = Instance.new(class)
		r.Name   = name
		r.Parent = remotes
		return r
	end)()
end

local collectOrb = getOrCreate("CollectOrb",    "RemoteEvent")
local landingVFX = getOrCreate("LandingVFX",    "RemoteEvent")
local setCheckpt = getOrCreate("SetCheckpoint",  "RemoteEvent")
local setVolume  = getOrCreate("SetVolume",      "BindableEvent")

local orbCooldowns = {}

collectOrb.OnServerEvent:Connect(function(player, orbType)
	local now = os.clock()
	if (now - (orbCooldowns[player.UserId] or 0)) < 0.1 then return end
	orbCooldowns[player.UserId] = now
	local reward = ({ Echo = 10, Aura = 0 })[orbType] or 1
	print(("[Orb] %s collected %s (+%d)"):format(player.Name, orbType, reward))
end)

setCheckpt.OnServerEvent:Connect(function(player, index)
	pcall(function()
		CheckpointStore:SetAsync(tostring(player.UserId), index)
	end)
end)

Players.PlayerAdded:Connect(function(player)
	local ok, data = pcall(function()
		return CheckpointStore:GetAsync(tostring(player.UserId))
	end)
	if ok and data then
		print(("[Checkpoint] Loaded stage %d for %s"):format(data, player.Name))
	end
end)
