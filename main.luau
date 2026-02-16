local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local Terrain = Workspace:FindFirstChildOfClass("Terrain")

local CONFIG = {
	DisableGlobalShadows = true,
	FogEnd = 9e9,
	Brightness = 0,
	DisableWaterEffects = true,
	QualityLevel = Enum.QualityLevel.Level01,
	ForcePlasticMaterials = true,
	ZeroReflectance = true,
	DisableCastShadow = true,
	HideDecalsAndTextures = true,
	DisableParticlesAndTrails = true,
	DisableLightsAndEffects = true,
	RemoveMeshTextures = true,
	YieldEvery = 350,
}

local function safeSetHiddenProperty(obj, prop, value)
	pcall(function()
		if sethiddenproperty then
			sethiddenproperty(obj, prop, value)
		end
	end)
end

local function safeSetQuality(level)
	pcall(function()
		settings().Rendering.QualityLevel = level
	end)
end

local function yieldSometimes(i)
	if CONFIG.YieldEvery > 0 and (i % CONFIG.YieldEvery == 0) then
		task.wait()
	end
end

safeSetHiddenProperty(Lighting, "Technology", 2)
if Terrain then
	safeSetHiddenProperty(Terrain, "Decoration", false)
end

if CONFIG.DisableWaterEffects and Terrain then
	Terrain.WaterWaveSize = 0
	Terrain.WaterWaveSpeed = 0
	Terrain.WaterReflectance = 0
	Terrain.WaterTransparency = 0
end

if CONFIG.DisableGlobalShadows then
	Lighting.GlobalShadows = false
end

Lighting.FogEnd = CONFIG.FogEnd
Lighting.Brightness = CONFIG.Brightness
safeSetQuality(CONFIG.QualityLevel)

for _, effect in ipairs(Lighting:GetChildren()) do
	if effect:IsA("PostEffect") then
		effect.Enabled = false
	end
end

local descendants = game:GetDescendants()
for i, inst in ipairs(descendants) do
	if CONFIG.ForcePlasticMaterials and inst:IsA("BasePart") then
		inst.Material = Enum.Material.Plastic
		if CONFIG.ZeroReflectance then inst.Reflectance = 0 end
		if CONFIG.DisableCastShadow then inst.CastShadow = false end
	end

	if CONFIG.HideDecalsAndTextures and (inst:IsA("Decal") or inst:IsA("Texture")) then
		inst.Transparency = 1
	end

	if CONFIG.DisableParticlesAndTrails then
		if inst:IsA("ParticleEmitter") then
			inst.Lifetime = NumberRange.new(0)
			inst.Rate = 0
			inst.Enabled = false
		elseif inst:IsA("Trail") then
			inst.Enabled = false
		end
	end

	if inst:IsA("Explosion") then
		inst.BlastPressure = 1
		inst.BlastRadius = 1
	end

	if CONFIG.DisableLightsAndEffects then
		if inst:IsA("Fire") or inst:IsA("Smoke") or inst:IsA("Sparkles") then
			inst.Enabled = false
		elseif inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight") then
			inst.Enabled = false
		end
	end

	if CONFIG.RemoveMeshTextures and inst:IsA("MeshPart") then
		inst.TextureID = ""
		inst.Material = Enum.Material.Plastic
		if CONFIG.ZeroReflectance then inst.Reflectance = 0 end
		if CONFIG.DisableCastShadow then inst.CastShadow = false end
	end

	yieldSometimes(i)
end

game.DescendantAdded:Connect(function(inst)
	if inst:IsA("PostEffect") and inst.Parent == Lighting then
		inst.Enabled = false
		return
	end

	if inst:IsA("BasePart") then
		if CONFIG.ForcePlasticMaterials then inst.Material = Enum.Material.Plastic end
		if CONFIG.ZeroReflectance then inst.Reflectance = 0 end
		if CONFIG.DisableCastShadow then inst.CastShadow = false end
	elseif CONFIG.HideDecalsAndTextures and (inst:IsA("Decal") or inst:IsA("Texture")) then
		inst.Transparency = 1
	elseif CONFIG.DisableParticlesAndTrails and inst:IsA("ParticleEmitter") then
		inst.Lifetime = NumberRange.new(0)
		inst.Rate = 0
		inst.Enabled = false
	elseif CONFIG.DisableParticlesAndTrails and inst:IsA("Trail") then
		inst.Enabled = false
	elseif inst:IsA("Explosion") then
		inst.BlastPressure = 1
		inst.BlastRadius = 1
	elseif CONFIG.DisableLightsAndEffects and (inst:IsA("Fire") or inst:IsA("Smoke") or inst:IsA("Sparkles")) then
		inst.Enabled = false
	elseif CONFIG.DisableLightsAndEffects and (inst:IsA("PointLight") or inst:IsA("SpotLight") or inst:IsA("SurfaceLight")) then
		inst.Enabled = false
	elseif CONFIG.RemoveMeshTextures and inst:IsA("MeshPart") then
		inst.TextureID = ""
		if CONFIG.ForcePlasticMaterials then inst.Material = Enum.Material.Plastic end
		if CONFIG.ZeroReflectance then inst.Reflectance = 0 end
		if CONFIG.DisableCastShadow then inst.CastShadow = false end
	end
end)
