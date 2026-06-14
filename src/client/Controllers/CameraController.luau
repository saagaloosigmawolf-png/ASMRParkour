--[[
  CameraController.luau
  LocalScript → StarterCharacterScripts
  Smooth camera bob, sway, and landing impact shake.
--]]

local RunService = game:GetService("RunService")
local Players    = game:GetService("Players")

local player    = Players.LocalPlayer
local character = script.Parent
local humanoid  = character:WaitForChild("Humanoid")
local rootPart  = character:WaitForChild("HumanoidRootPart")
local camera    = workspace.CurrentCamera

local CONFIG = {
	bobSpeed      = 1.4,
	bobAmount     = 0.055,
	swayAmount    = 0.03,
	landShakeAmt  = 0.18,
	landShakeDur  = 0.35,
	smoothing     = 8,
}

local bobT        = 0
local currentSway = Vector2.new(0, 0)
local shakeCF     = CFrame.new()
local isShaking   = false

-- Landing shake
local wasAirborne = false

local function triggerShake(intensity)
	if isShaking then return end
	isShaking = true
	local t = 0
	local dur = CONFIG.landShakeDur
	RunService.Heartbeat:Connect(function(dt)
		if not isShaking then return end
		t += dt
		local progress  = t / dur
		local magnitude = intensity * (1 - progress)
		shakeCF = CFrame.new(
			math.sin(t * 40) * magnitude,
			math.cos(t * 30) * magnitude * 0.5,
			0
		)
		if t >= dur then
			shakeCF   = CFrame.new()
			isShaking = false
		end
	end)
end

humanoid:GetPropertyChangedSignal("FloorMaterial"):Connect(function()
	local isAirborne = humanoid.FloorMaterial == Enum.Material.Air
	if wasAirborne and not isAirborne then
		local vel       = rootPart.AssemblyLinearVelocity.Y
		local intensity = math.clamp(math.abs(vel) / 100, 0, CONFIG.landShakeAmt)
		triggerShake(intensity)
	end
	wasAirborne = isAirborne
end)

RunService.RenderStepped:Connect(function(dt)
	local vel         = rootPart.AssemblyLinearVelocity
	local horizSpeed  = Vector3.new(vel.X, 0, vel.Z).Magnitude
	local isGrounded  = humanoid.FloorMaterial ~= Enum.Material.Air
	local isMoving    = horizSpeed > 1.5

	if isGrounded and isMoving then
		bobT += dt * CONFIG.bobSpeed * (horizSpeed / 16)
		local bobX = math.sin(bobT) * CONFIG.bobAmount
		local bobY = math.abs(math.cos(bobT)) * CONFIG.bobAmount * 0.5
		local targetSway = Vector2.new(bobX, bobY)
		currentSway = currentSway:Lerp(targetSway, dt * CONFIG.smoothing)
	else
		bobT = 0
		currentSway = currentSway:Lerp(Vector2.new(0, 0), dt * CONFIG.smoothing)
	end

	local bobCF   = CFrame.new(currentSway.X, currentSway.Y, 0)
	camera.CFrame = camera.CFrame * bobCF * shakeCF
end)
