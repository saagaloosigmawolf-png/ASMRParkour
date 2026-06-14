--[[
  BiomeMusicController.luau
  LocalScript → StarterCharacterScripts
  Dynamic layered music that crossfades between biomes by Y height.
--]]

local Players      = game:GetService("Players")
local RunService   = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local player    = Players.LocalPlayer
local character = script.Parent
local rootPart  = character:WaitForChild("HumanoidRootPart")

local BIOMES = {
	{
		name     = "CloudGarden",
		minY = 0,    maxY = 500,
		layers = {
			{ id = "rbxassetid://MUSIC_CLOUD_A",   volume = 0.50 },
			{ id = "rbxassetid://MUSIC_CLOUD_B",   volume = 0.00 },
			{ id = "rbxassetid://MUSIC_CLOUD_C",   volume = 0.00 },
		},
		fadeTime = 3.0,
	},
	{
		name     = "LoFiCity",
		minY = 501,  maxY = 1100,
		layers = {
			{ id = "rbxassetid://MUSIC_LOFI_A",    volume = 0.50 },
			{ id = "rbxassetid://MUSIC_LOFI_B",    volume = 0.00 },
			{ id = "rbxassetid://MUSIC_LOFI_C",    volume = 0.00 },
		},
		fadeTime = 4.0,
	},
	{
		name     = "SynthwaveCavern",
		minY = 1101, maxY = 1900,
		layers = {
			{ id = "rbxassetid://MUSIC_SYNTH_A",   volume = 0.55 },
			{ id = "rbxassetid://MUSIC_SYNTH_B",   volume = 0.00 },
			{ id = "rbxassetid://MUSIC_SYNTH_C",   volume = 0.00 },
		},
		fadeTime = 5.0,
	},
	{
		name     = "CrystalForest",
		minY = 1901, maxY = 2600,
		layers = {
			{ id = "rbxassetid://MUSIC_CRYSTAL_A", volume = 0.45 },
			{ id = "rbxassetid://MUSIC_CRYSTAL_B", volume = 0.00 },
			{ id = "rbxassetid://MUSIC_CRYSTAL_C", volume = 0.00 },
		},
		fadeTime = 3.5,
	},
	{
		name     = "AetherSummit",
		minY = 2601, maxY = math.huge,
		layers = {
			{ id = "rbxassetid://MUSIC_AETHER_A",  volume = 0.50 },
			{ id = "rbxassetid://MUSIC_AETHER_B",  volume = 0.30 },
			{ id = "rbxassetid://MUSIC_AETHER_C",  volume = 0.00 },
		},
		fadeTime = 6.0,
	},
}

-- Build all sound objects up front
local musicFolder  = Instance.new("Folder")
musicFolder.Name   = "BiomeMusic"
musicFolder.Parent = player.PlayerGui

local allSounds = {}

for i, biome in ipairs(BIOMES) do
	allSounds[i] = {}
	for j, layer in ipairs(biome.layers) do
		local snd        = Instance.new("Sound")
		snd.Name         = biome.name .. "_" .. j
		snd.SoundId      = layer.id
		snd.Volume       = 0
		snd.Looped       = true
		snd.Parent       = musicFolder
		snd:Play()
		allSounds[i][j] = snd
	end
end

local currentBiome = 0

local function switchBiome(newIndex)
	if newIndex == currentBiome then return end
	local biome    = BIOMES[newIndex]
	local fadeTime = biome.fadeTime

	-- Fade out all other biomes
	for i, sounds in ipairs(allSounds) do
		for _, snd in ipairs(sounds) do
			TweenService:Create(snd, TweenInfo.new(fadeTime, Enum.EasingStyle.Sine), {
				Volume = (i == newIndex) and 0 or 0
			}):Play()
		end
	end

	-- Fade in new biome layers
	for j, snd in ipairs(allSounds[newIndex]) do
		TweenService:Create(snd, TweenInfo.new(fadeTime, Enum.EasingStyle.Sine), {
			Volume = biome.layers[j].volume
		}):Play()
	end

	-- Fade out everything else
	for i, sounds in ipairs(allSounds) do
		if i ~= newIndex then
			for _, snd in ipairs(sounds) do
				TweenService:Create(snd, TweenInfo.new(fadeTime, Enum.EasingStyle.Sine), {
					Volume = 0
				}):Play()
			end
		end
	end

	currentBiome = newIndex
end

RunService.Heartbeat:Connect(function()
	local y = rootPart.Position.Y
	for i, biome in ipairs(BIOMES) do
		if y >= biome.minY and y <= biome.maxY then
			switchBiome(i)
			break
		end
	end
end)
