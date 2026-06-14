--[[
  CrumbleBlockService.luau
  Script → ServerScriptService
  Handles kinetic sand, jelly, bubble, slime, stretch blocks.
  Tag parts in Studio with CollectionService tags to activate.
  Tags: CrumbleBlock | JellyPad | BubblePlatform | SlimeBlock | StretchBlock
--]]

local CollectionService = game:GetService("CollectionService")
local TweenService      = game:GetService("TweenService")
local Debris            = game:GetService("Debris")
local RunService        = game:GetService("RunService")

-- ── CRUMBLE BLOCK (Kinetic Sand) ─────────────────────────────────────────────
local function setupCrumble(part)
	local originalCFrame      = part.CFrame
	local originalColor       = part.Color
	local originalSize        = part.Size
	local originalTransparency = part.Transparency
	local isCrumbling         = false

	local function restore()
		task.wait(4.0)
		part.CanCollide   = true
		part.Transparency = originalTransparency
		part.Color        = originalColor
		part.Size         = originalSize
		part.CFrame       = originalCFrame
		isCrumbling       = false
	end

	local function crumble()
		if isCrumbling then return end
		isCrumbling = true

		-- Shake
		for _ = 1, 8 do
			local shake = CFrame.new(
				math.random(-5,5) * 0.01,
				0,
				math.random(-5,5) * 0.01
			)
			TweenService:Create(part, TweenInfo.new(0.06), {
				CFrame = originalCFrame * shake
			}):Play()
			task.wait(0.07)
		end

		-- Crumble sink + colour shift
		TweenService:Create(part, TweenInfo.new(0.8, Enum.EasingStyle.Sine), {
			Color        = Color3.fromRGB(194, 178, 128),
			Transparency = 0.6,
			Size         = Vector3.new(originalSize.X, originalSize.Y * 0.3, originalSize.Z),
			CFrame       = originalCFrame * CFrame.new(0, -originalSize.Y * 0.35, 0),
		}):Play()

		task.wait(0.8)
		part.CanCollide = false

		task.spawn(restore)
	end

	part.Touched:Connect(function(hit)
		if hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid") then
			crumble()
		end
	end)
end

-- ── JELLY PAD (Bouncy) ────────────────────────────────────────────────────────
local function setupJelly(part)
	local originalSize  = part.Size
	local isBouncing    = false

	part.Touched:Connect(function(hit)
		local character = hit.Parent
		local humanoid  = character and character:FindFirstChildOfClass("Humanoid")
		local rootPart  = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or not rootPart then return end

		-- Launch player upward
		local bv = Instance.new("BodyVelocity")
		bv.Velocity       = Vector3.new(0, 80, 0)
		bv.MaxForce       = Vector3.new(0, math.huge, 0)
		bv.Parent         = rootPart
		Debris:AddItem(bv, 0.15)

		if isBouncing then return end
		isBouncing = true

		-- Squash down
		TweenService:Create(part, TweenInfo.new(0.08, Enum.EasingStyle.Sine), {
			Size = Vector3.new(originalSize.X * 1.3, originalSize.Y * 0.4, originalSize.Z * 1.3)
		}):Play()
		task.wait(0.08)

		-- Stretch back up and overshoot
		TweenService:Create(part, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = Vector3.new(originalSize.X * 0.85, originalSize.Y * 1.4, originalSize.Z * 0.85)
		}):Play()
		task.wait(0.15)

		-- Settle
		TweenService:Create(part, TweenInfo.new(0.2, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {
			Size = originalSize
		}):Play()
		task.wait(0.4)
		isBouncing = false
	end)
end

-- ── BUBBLE PLATFORM ───────────────────────────────────────────────────────────
local function setupBubble(part)
	local originalCFrame      = part.CFrame
	local originalTransparency = part.Transparency
	local originalColor       = part.Color
	local isPopping           = false

	local function wobble()
		for _ = 1, 3 do
			TweenService:Create(part, TweenInfo.new(0.1), {
				CFrame = originalCFrame * CFrame.Angles(
					math.rad(math.random(-3, 3)),
					0,
					math.rad(math.random(-3, 3))
				)
			}):Play()
			task.wait(0.1)
		end
		part.CFrame = originalCFrame
	end

	local function pop()
		if isPopping then return end
		isPopping = true

		task.spawn(wobble)
		task.wait(1.5)

		-- Expand then vanish (pop effect)
		TweenService:Create(part, TweenInfo.new(0.12, Enum.EasingStyle.Sine), {
			Size         = part.Size * 1.4,
			Transparency = 1,
		}):Play()
		task.wait(0.12)

		part.CanCollide = false

		-- Respawn
		task.wait(3.0)
		part.Size        = part.Size / 1.4
		part.Transparency = originalTransparency
		part.Color        = originalColor
		part.CFrame       = originalCFrame
		part.CanCollide   = true
		isPopping         = false
	end

	part.Touched:Connect(function(hit)
		if hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid") then
			pop()
		end
	end)
end

-- ── SLIME BLOCK (Sticky slow + squish) ───────────────────────────────────────
local function setupSlime(part)
	local originalSize = part.Size
	local playersOnSlime = {}

	part.Touched:Connect(function(hit)
		local character = hit.Parent
		local humanoid  = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid then return end
		if playersOnSlime[character] then return end
		playersOnSlime[character] = true

		-- Slow player
		local originalSpeed   = humanoid.WalkSpeed
		humanoid.WalkSpeed    = originalSpeed * 0.4

		-- Squish block down
		TweenService:Create(part, TweenInfo.new(0.2, Enum.EasingStyle.Sine), {
			Size   = Vector3.new(originalSize.X, originalSize.Y * 0.7, originalSize.Z),
			CFrame = part.CFrame * CFrame.new(0, -originalSize.Y * 0.15, 0),
		}):Play()

		task.wait(0.8)

		-- Restore speed and shape
		humanoid.WalkSpeed = originalSpeed
		TweenService:Create(part, TweenInfo.new(0.3, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {
			Size  = originalSize,
			CFrame = part.CFrame * CFrame.new(0, originalSize.Y * 0.15, 0),
		}):Play()

		task.wait(0.5)
		playersOnSlime[character] = nil
	end)
end

-- ── STRETCH BLOCK ─────────────────────────────────────────────────────────────
local function setupStretch(part)
	local originalSize  = part.Size
	local originalCF    = part.CFrame
	local isStretching  = false

	part.Touched:Connect(function(hit)
		if not hit.Parent:FindFirstChildOfClass("Humanoid") then return end
		if isStretching then return end
		isStretching = true

		-- Stretch tall
		TweenService:Create(part, TweenInfo.new(0.3, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {
			Size   = Vector3.new(originalSize.X * 0.6, originalSize.Y * 2.5, originalSize.Z * 0.6),
			CFrame = originalCF * CFrame.new(0, originalSize.Y * 0.75, 0),
		}):Play()

		task.wait(0.5)

		-- Snap back
		TweenService:Create(part, TweenInfo.new(0.4, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
			Size   = originalSize,
			CFrame = originalCF,
		}):Play()

		task.wait(0.8)
		isStretching = false
	end)
end

-- ── LEAK BLOCK (drips particles downward) ─────────────────────────────────────
local function setupLeak(part)
	-- Create a particle emitter that drips downward
	local emitter               = Instance.new("ParticleEmitter")
	emitter.Rate                = 8
	emitter.Lifetime            = NumberRange.new(0.8, 1.4)
	emitter.Speed               = NumberRange.new(4, 8)
	emitter.SpreadAngle         = Vector2.new(10, 10)
	emitter.Rotation            = NumberRange.new(0, 360)
	emitter.Color               = ColorSequence.new(Color3.fromRGB(100, 200, 255))
	emitter.Transparency        = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.2),
		NumberSequenceKeypoint.new(1, 1.0),
	})
	emitter.Size                = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.3),
		NumberSequenceKeypoint.new(1, 0.0),
	})
	emitter.EmissionDirection   = Enum.NormalId.Bottom
	emitter.Parent              = part

	part.Touched:Connect(function(hit)
		if hit.Parent and hit.Parent:FindFirstChildOfClass("Humanoid") then
			emitter.Rate = 40
			task.wait(0.5)
			emitter.Rate = 8
		end
	end)
end

-- ── BURST BLOCK (explodes particles on touch) ─────────────────────────────────
local function setupBurst(part)
	local originalColor = part.Color
	local isBursting    = false

	local emitter               = Instance.new("ParticleEmitter")
	emitter.Rate                = 0
	emitter.Lifetime            = NumberRange.new(0.3, 0.7)
	emitter.Speed               = NumberRange.new(15, 30)
	emitter.SpreadAngle         = Vector2.new(90, 90)
	emitter.Color               = ColorSequence.new(part.Color)
	emitter.Transparency        = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.0),
		NumberSequenceKeypoint.new(1, 1.0),
	})
	emitter.Size                = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.5),
		NumberSequenceKeypoint.new(1, 0.0),
	})
	emitter.Parent              = part

	part.Touched:Connect(function(hit)
		if not hit.Parent:FindFirstChildOfClass("Humanoid") then return end
		if isBursting then return end
		isBursting = true

		-- Flash white then burst colour
		TweenService:Create(part, TweenInfo.new(0.05), {
			Color = Color3.fromRGB(255, 255, 255)
		}):Play()
		task.wait(0.05)

		emitter:Emit(30)

		TweenService:Create(part, TweenInfo.new(0.3), {
			Color = originalColor
		}):Play()

		task.wait(1.0)
		isBursting = false
	end)
end

-- ── SQUISH BLOCK ──────────────────────────────────────────────────────────────
local function setupSquish(part)
	local originalSize = part.Size
	local isSquishin   = false

	part.Touched:Connect(function(hit)
		if not hit.Parent:FindFirstChildOfClass("Humanoid") then return end
		if isSquishin then return end
		isSquishin = true

		-- Squish flat
		TweenService:Create(part, TweenInfo.new(0.1, Enum.EasingStyle.Sine), {
			Size = Vector3.new(originalSize.X * 1.5, originalSize.Y * 0.2, originalSize.Z * 1.5)
		}):Play()
		task.wait(0.15)

		-- Spring back with overshoot
		TweenService:Create(part, TweenInfo.new(0.5, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out), {
			Size = originalSize
		}):Play()
		task.wait(0.7)
		isSquishin = false
	end)
end

-- ── REGISTER ALL TAGGED PARTS ─────────────────────────────────────────────────
local tagHandlers = {
	CrumbleBlock    = setupCrumble,
	JellyPad        = setupJelly,
	BubblePlatform  = setupBubble,
	SlimeBlock      = setupSlime,
	StretchBlock    = setupStretch,
	LeakBlock       = setupLeak,
	BurstBlock      = setupBurst,
	SquishBlock     = setupSquish,
}

for tag, handler in pairs(tagHandlers) do
	for _, part in ipairs(CollectionService:GetTagged(tag)) do
		task.spawn(handler, part)
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(function(part)
		task.spawn(handler, part)
	end)
end

print("[BlockService] All interactive block handlers registered.")
