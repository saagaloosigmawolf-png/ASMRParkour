--[[
  OrbService.luau
  Script → ServerScriptService
  Spawns, animates and manages collectible orbs.
--]]

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local TweenService      = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Orb definitions — position these around your world
local ORB_DEFINITIONS = {
	-- { position, type, color }
	-- Standard orbs
	{ pos = Vector3.new(0,   5,   0),   orbType = "Standard", color = Color3.fromRGB(255, 220, 100) },
	{ pos = Vector3.new(10,  8,   5),   orbType = "Standard", color = Color3.fromRGB(255, 220, 100) },
	{ pos = Vector3.new(-10, 12,  10),  orbType = "Standard", color = Color3.fromRGB(255, 220, 100) },
	{ pos = Vector3.new(20,  15,  -5),  orbType = "Standard", color = Color3.fromRGB(255, 220, 100) },
	{ pos = Vector3.new(-20, 20,  15),  orbType = "Standard", color = Color3.fromRGB(255, 220, 100) },
	-- Echo orbs (hidden, worth more)
	{ pos = Vector3.new(50,  25,  50),  orbType = "Echo",     color = Color3.fromRGB(100, 200, 255) },
	{ pos = Vector3.new(-50, 30,  -50), orbType = "Echo",     color = Color3.fromRGB(100, 200, 255) },
	-- Aura fragments (checkpoint rewards)
	{ pos = Vector3.new(0,   50,  0),   orbType = "Aura",     color = Color3.fromRGB(200, 100, 255) },
}

local ORB_SIZES = {
	Standard = Vector3.new(2, 2, 2),
	Echo     = Vector3.new(2.5, 2.5, 2.5),
	Aura     = Vector3.new(3, 3, 3),
}

local ORB_GLOW = {
	Standard = 2,
	Echo     = 5,
	Aura     = 8,
}

local collectedOrbs = {}

local function createOrb(def)
	local orb             = Instance.new("Part")
	orb.Name              = def.orbType .. "Orb"
	orb.Shape             = Enum.PartType.Ball
	orb.Size              = ORB_SIZES[def.orbType]
	orb.Color             = def.color
	orb.Material          = Enum.Material.Neon
	orb.CastShadow        = false
	orb.CanCollide        = false
	orb.Anchored          = true
	orb.Position          = def.pos
	orb:SetAttribute("OrbType", def.orbType)
	orb:SetAttribute("Collected", false)

	-- Glow
	local light           = Instance.new("PointLight")
	light.Brightness      = ORB_GLOW[def.orbType]
	light.Range           = 16
	light.Color           = def.color
	light.Parent          = orb

	-- Particle shimmer
	local emitter               = Instance.new("ParticleEmitter")
	emitter.Rate                = 4
	emitter.Lifetime            = NumberRange.new(0.5, 1.0)
	emitter.Speed               = NumberRange.new(1, 3)
	emitter.SpreadAngle         = Vector2.new(180, 180)
	emitter.Color               = ColorSequence.new(def.color)
	emitter.Transparency        = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(1, 1.0),
	})
	emitter.Size                = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3),
		NumberSequenceKeypoint.new(1, 0.0),
	})
	emitter.Parent              = orb
	orb.Parent                  = workspace

	-- Bob animation
	local baseY = def.pos.Y
	local t     = math.random() * math.pi * 2
	RunService.Heartbeat:Connect(function(dt)
		if not orb.Parent then return end
		t += dt
		orb.Position = Vector3.new(def.pos.X, baseY + math.sin(t * 1.2) * 0.4, def.pos.Z)
		orb.CFrame   = orb.CFrame * CFrame.Angles(0, dt * 1.5, 0)
	end)

	-- Touch detection
	orb.Touched:Connect(function(hit)
		local character = hit.Parent
		local player    = Players:GetPlayerFromCharacter(character)
		if not player then return end
		if orb:GetAttribute("Collected") then return end
		orb:SetAttribute("Collected", true)

		-- Collect burst
		local emitterRef = orb:FindFirstChildOfClass("ParticleEmitter")
		if emitterRef then emitterRef:Emit(20) end

		-- Scale up then vanish
		TweenService:Create(orb, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
			Size        = Vector3.new(0, 0, 0),
			Transparency = 1,
		}):Play()

		task.wait(0.3)
		orb:Destroy()

		-- Respawn after delay
		task.delay(30, function()
			createOrb(def)
		end)
	end)
end

-- Spawn all orbs
for _, def in ipairs(ORB_DEFINITIONS) do
	task.spawn(createOrb, def)
end

print("[OrbService] " .. #ORB_DEFINITIONS .. " orbs spawned.")
