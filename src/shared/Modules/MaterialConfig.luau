--[[
  MaterialConfig.luau
  ModuleScript → ReplicatedStorage/Modules/MaterialConfig
  Single source of truth for all material → audio mappings.
  Replace every placeholder rbxassetid with real uploaded asset IDs.
--]]

export type SoundVariant = {
	assetId : string,
	weight  : number,
}

export type MaterialEntry = {
	variants         : { SoundVariant },
	volumeMultiplier : number,
	basePitch        : number,
	pitchVariance    : number,
	trimStartSeconds : number?,
}

local function entry(variants, volumeMultiplier, basePitch, pitchVariance, trimStartSeconds)
	return {
		variants         = variants,
		volumeMultiplier = volumeMultiplier,
		basePitch        = basePitch,
		pitchVariance    = pitchVariance,
		trimStartSeconds = trimStartSeconds,
	}
end

local function v(assetId, weight)
	return { assetId = assetId, weight = weight or 1 }
end

local MaterialConfig = {}

-- ── DEFAULT ──────────────────────────────────────────────────────────────────
MaterialConfig.Default = entry(
	{ v("rbxassetid://0000000001"), v("rbxassetid://0000000002") },
	0.45, 1.00, 0.05
)

-- ── NATIVE ROBLOX MATERIALS ───────────────────────────────────────────────────
MaterialConfig.Grass = entry(
	{
		v("rbxassetid://0000000101", 3),
		v("rbxassetid://0000000102", 3),
		v("rbxassetid://0000000103", 2),
		v("rbxassetid://0000000104", 1),
	},
	0.55, 1.00, 0.06, 0.02
)

MaterialConfig.SmoothPlastic = entry(
	{
		v("rbxassetid://0000000201", 2),
		v("rbxassetid://0000000202", 2),
		v("rbxassetid://0000000203", 1),
	},
	0.40, 1.02, 0.04
)

MaterialConfig.Plastic = entry(
	{ v("rbxassetid://0000000301", 2), v("rbxassetid://0000000302", 1) },
	0.38, 1.00, 0.04
)

MaterialConfig.Wood = entry(
	{
		v("rbxassetid://0000000401", 3),
		v("rbxassetid://0000000402", 3),
		v("rbxassetid://0000000403", 1),
	},
	0.60, 0.98, 0.05
)
MaterialConfig.WoodPlanks = MaterialConfig.Wood

MaterialConfig.Glass = entry(
	{
		v("rbxassetid://0000000501", 2),
		v("rbxassetid://0000000502", 2),
		v("rbxassetid://0000000503", 1),
	},
	0.50, 1.05, 0.06, 0.01
)

MaterialConfig.Neon = entry(
	{
		v("rbxassetid://0000000601", 2),
		v("rbxassetid://0000000602", 2),
		v("rbxassetid://0000000603", 1),
	},
	0.52, 1.08, 0.07
)

MaterialConfig.Metal = entry(
	{
		v("rbxassetid://0000000701", 3),
		v("rbxassetid://0000000702", 2),
		v("rbxassetid://0000000703", 1),
	},
	0.65, 1.03, 0.05
)

MaterialConfig.Ice = entry(
	{
		v("rbxassetid://0000000801", 2),
		v("rbxassetid://0000000802", 2),
		v("rbxassetid://0000000803", 1),
	},
	0.48, 0.95, 0.04
)

MaterialConfig.Concrete = entry(
	{
		v("rbxassetid://0000000901", 3),
		v("rbxassetid://0000000902", 2),
		v("rbxassetid://0000000903", 1),
	},
	0.70, 0.96, 0.04
)

MaterialConfig.Ground = entry(
	{
		v("rbxassetid://0000001001", 2),
		v("rbxassetid://0000001002", 2),
		v("rbxassetid://0000001003", 1),
	},
	0.58, 0.99, 0.05
)

MaterialConfig.Rock = entry(
	{ v("rbxassetid://0000001101", 2), v("rbxassetid://0000001102", 2) },
	0.60, 0.97, 0.04
)

-- ── CUSTOM ASMR MATERIALS ─────────────────────────────────────────────────────
-- Set Attribute "MaterialType" = one of these keys on any Part in Studio

MaterialConfig.SquishySlime = entry(
	{
		v("rbxassetid://0000002001", 3),
		v("rbxassetid://0000002002", 3),
		v("rbxassetid://0000002003", 2),
		v("rbxassetid://0000002004", 1),
	},
	0.72, 0.93, 0.07, 0.00
)

MaterialConfig.CrumblySand = entry(
	{
		v("rbxassetid://0000002101", 3),
		v("rbxassetid://0000002102", 3),
		v("rbxassetid://0000002103", 2),
		v("rbxassetid://0000002104", 1),
	},
	0.60, 1.01, 0.06
)

MaterialConfig.CrispGrass = entry(
	{
		v("rbxassetid://0000002201", 3),
		v("rbxassetid://0000002202", 3),
		v("rbxassetid://0000002203", 2),
		v("rbxassetid://0000002204", 1),
	},
	0.58, 1.00, 0.07
)

MaterialConfig.Crystal = entry(
	{
		v("rbxassetid://0000002301", 2),
		v("rbxassetid://0000002302", 2),
		v("rbxassetid://0000002303", 1),
	},
	0.55, 1.12, 0.06
)

MaterialConfig.CloudJelly = entry(
	{
		v("rbxassetid://0000002401", 3),
		v("rbxassetid://0000002402", 2),
		v("rbxassetid://0000002403", 1),
	},
	0.50, 1.06, 0.08
)

MaterialConfig.NeonTile = entry(
	{
		v("rbxassetid://0000002501", 2),
		v("rbxassetid://0000002502", 2),
		v("rbxassetid://0000002503", 1),
	},
	0.60, 1.10, 0.07
)

MaterialConfig.HollowWood = entry(
	{
		v("rbxassetid://0000002601", 3),
		v("rbxassetid://0000002602", 2),
		v("rbxassetid://0000002603", 1),
	},
	0.65, 0.94, 0.05
)

-- ── LANDING SOUNDS ────────────────────────────────────────────────────────────
MaterialConfig.Landing = {}

MaterialConfig.Landing.Normal = entry(
	{ v("rbxassetid://0000003001"), v("rbxassetid://0000003002") },
	0.75, 0.98, 0.04
)

MaterialConfig.Landing.Perfect = entry(
	{ v("rbxassetid://0000003101"), v("rbxassetid://0000003102") },
	0.90, 1.00, 0.03
)

-- ── INTERACTION ONE-SHOTS ─────────────────────────────────────────────────────
MaterialConfig.Jump = entry(
	{ v("rbxassetid://0000004001") },
	0.45, 1.02, 0.05
)

MaterialConfig.CheckpointPass = entry(
	{ v("rbxassetid://0000004101") },
	0.80, 1.00, 0.02
)

MaterialConfig.OrbCollect = entry(
	{ v("rbxassetid://0000004201", 2), v("rbxassetid://0000004202", 1) },
	0.65, 1.00, 0.08
)

MaterialConfig.BubblePop = entry(
	{
		v("rbxassetid://0000004301", 2),
		v("rbxassetid://0000004302", 2),
		v("rbxassetid://0000004303", 1),
	},
	0.70, 1.00, 0.10
)

-- ── ENUM → KEY MAP ────────────────────────────────────────────────────────────
MaterialConfig.EnumToKey = {
	[Enum.Material.Grass]         = "Grass",
	[Enum.Material.SmoothPlastic] = "SmoothPlastic",
	[Enum.Material.Plastic]       = "Plastic",
	[Enum.Material.Wood]          = "Wood",
	[Enum.Material.WoodPlanks]    = "WoodPlanks",
	[Enum.Material.Glass]         = "Glass",
	[Enum.Material.Neon]          = "Neon",
	[Enum.Material.Metal]         = "Metal",
	[Enum.Material.Ice]           = "Ice",
	[Enum.Material.Concrete]      = "Concrete",
	[Enum.Material.Ground]        = "Ground",
	[Enum.Material.Rock]          = "Rock",
	[Enum.Material.Cobblestone]   = "Rock",
	[Enum.Material.Sandstone]     = "CrumblySand",
	[Enum.Material.Sand]          = "CrumblySand",
}

-- ── UTILITIES ─────────────────────────────────────────────────────────────────
function MaterialConfig.pickVariant(matEntry)
	local totalWeight = 0
	for _, variant in ipairs(matEntry.variants) do
		totalWeight += variant.weight
	end
	local roll = math.random() * totalWeight
	local cumulative = 0
	for _, variant in ipairs(matEntry.variants) do
		cumulative += variant.weight
		if roll <= cumulative then
			return variant
		end
	end
	return matEntry.variants[#matEntry.variants]
end

function MaterialConfig.resolve(key)
	if typeof(key) == "EnumItem" then
		key = MaterialConfig.EnumToKey[key] or "Default"
	end
	return MaterialConfig[key] or MaterialConfig.Default
end

return MaterialConfig
