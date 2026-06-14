--[[
  AudioController.luau
  LocalScript → StarterCharacterScripts/AudioController
--]]

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local UserInputService  = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MaterialConfig    = require(ReplicatedStorage.Modules.MaterialConfig)

local character = script.Parent
local humanoid  = character:WaitForChild("Humanoid")
local rootPart  = character:WaitForChild("HumanoidRootPart")

local CONFIG = {
	stepIntervalBase         = 0.38,
	referenceSpeed           = 16,
	stepIntervalMin          = 0.18,
	minimumMoveSpeed         = 1.5,
	landingVelocityThreshold = -18,
	perfectLandingThreshold  = -32,
	raycastDistance          = 4.5,
	poolSize                 = 8,
	globalVolume             = 1.0,
	sameAssetCooldown        = 0.8,
	jumpSoundCooldown        = 0.25,
}

local raycastParams = RaycastParams.new()
raycastParams.FilterDescendantsInstances = { character }
raycastParams.FilterType                 = Enum.RaycastFilterType.Exclude
raycastParams.IgnoreWater                = true

local soundPool  = {}
local poolCursor = 1
local container  = Instance.new("Folder")
container.Name   = "AudioPool"
container.Parent = rootPart

for i = 1, CONFIG.poolSize do
	local snd              = Instance.new("Sound")
	snd.Name               = "Pool_" .. i
	snd.RollOffMode        = Enum.RollOffMode.InverseTapered
	snd.RollOffMaxDistance = 40
	snd.RollOffMinDistance = 5
	snd.Parent             = container
	soundPool[i]           = snd
end

local landingSound      = Instance.new("Sound")
landingSound.Name       = "LandingSound"
landingSound.Parent     = rootPart

local jumpSound         = Instance.new("Sound")
jumpSound.Name          = "JumpSound"
jumpSound.Parent        = rootPart

local lastPlayedAt      = {}
local stepTimer         = 0
local wasAirborne       = false
local peakFallVelocity  = 0
local lastJumpTime      = -999

local function getNextSlot()
	local snd    = soundPool[poolCursor]
	poolCursor   = (poolCursor % CONFIG.poolSize) + 1
	return snd
end

local function applyPitch(snd, entry)
	snd.PlaybackSpeed = math.clamp(
		entry.basePitch + (math.random() * 2 - 1) * entry.pitchVariance,
		0.50, 2.00
	)
end

local function pickAndGuard(entry)
	local now    = os.clock()
	local chosen = MaterialConfig.pickVariant(entry)
	for _ = 1, #entry.variants + 1 do
		if (now - (lastPlayedAt[chosen.assetId] or 0)) >= CONFIG.sameAssetCooldown then
			break
		end
		chosen = MaterialConfig.pickVariant(entry)
	end
	lastPlayedAt[chosen.assetId] = now
	return chosen
end

local function detectSurface()
	local result = workspace:Raycast(
		rootPart.Position,
		Vector3.new(0, -CONFIG.raycastDistance, 0),
		raycastParams
	)
	if not result then
		return MaterialConfig.EnumToKey[humanoid.FloorMaterial] or "Default"
	end
	local custom = result.Instance:GetAttribute("MaterialType")
	if custom and MaterialConfig[custom] then return custom end
	return MaterialConfig.EnumToKey[result.Instance.Material] or "Default"
end

local function playFootstep()
	local entry   = MaterialConfig.resolve(detectSurface())
	local variant = pickAndGuard(entry)
	local snd     = getNextSlot()
	snd.SoundId   = variant.assetId
	snd.Volume    = entry.volumeMultiplier * CONFIG.globalVolume
	applyPitch(snd, entry)
	if entry.trimStartSeconds and entry.trimStartSeconds > 0 then
		snd.TimePosition = entry.trimStartSeconds
	end
	snd:Play()
end

local function playLanding(isPerfect)
	local entry      = isPerfect and MaterialConfig.Landing.Perfect or MaterialConfig.Landing.Normal
	local variant    = pickAndGuard(entry)
	landingSound.SoundId = variant.assetId
	landingSound.Volume  = entry.volumeMultiplier * CONFIG.globalVolume
	applyPitch(landingSound, entry)
	landingSound:Play()
end

local function playJump()
	local now = os.clock()
	if (now - lastJumpTime) < CONFIG.jumpSoundCooldown then return end
	lastJumpTime      = now
	local entry       = MaterialConfig.resolve("Jump")
	local variant     = pickAndGuard(entry)
	jumpSound.SoundId = variant.assetId
	jumpSound.Volume  = entry.volumeMultiplier * CONFIG.globalVolume
	applyPitch(jumpSound, entry)
	jumpSound:Play()
end

humanoid.Jumping:Connect(function(active)
	if active then playJump() end
end)
UserInputService.JumpRequest:Connect(playJump)

RunService.Heartbeat:Connect(function(dt)
	local vel        = rootPart.AssemblyLinearVelocity
	local vertVel    = vel.Y
	local horizVel   = Vector3.new(vel.X, 0, vel.Z).Magnitude
	local isAirborne = humanoid.FloorMaterial == Enum.Material.Air

	if isAirborne then
		peakFallVelocity = math.min(peakFallVelocity, vertVel)
		wasAirborne      = true
	elseif wasAirborne then
		wasAirborne = false
		if peakFallVelocity < CONFIG.landingVelocityThreshold then
			playLanding(peakFallVelocity < CONFIG.perfectLandingThreshold)
		end
		peakFallVelocity = 0
		stepTimer        = 0
	end

	if not isAirborne and horizVel > CONFIG.minimumMoveSpeed then
		local interval = math.max(
			CONFIG.stepIntervalBase * (CONFIG.referenceSpeed / math.max(horizVel, 0.01)),
			CONFIG.stepIntervalMin
		)
		stepTimer += dt
		if stepTimer >= interval then
			stepTimer -= interval
			playFootstep()
		end
	else
		stepTimer = math.max(stepTimer - dt * 4, 0)
	end
end)
