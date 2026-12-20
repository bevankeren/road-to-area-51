-- R51 Hub - target discovery
-- Reads the game's own Damageable registry (ReplicatedStorage.GunKernel.Damageable)
-- so aim features share the exact list the game uses for hit resolution.

local Services = require(script.Parent.services)

local Target = {}

local DamageableModule

local function getDamageable()
	if DamageableModule then
		return DamageableModule
	end

	local GunKernel = Services.ReplicatedStorage:FindFirstChild("GunKernel")
	local Damageable = GunKernel and GunKernel:FindFirstChild("Damageable")
	if not Damageable then
		return nil
	end

	local success, result = pcall(require, Damageable)
	if success and type(result) == "table" then
		DamageableModule = result
	end

	return DamageableModule
end

-- All live enemy entities (models tagged Damageable, tracked by the game).
function Target.getEnemies()
	local Damageable = getDamageable()
	if not Damageable then
		return {}
	end

	local success, list = pcall(Damageable.GetAll)
	if not success or type(list) ~= "table" then
		return {}
	end

	return list
end

-- Nearest live BasePart on a model, used to pick a precise hit point.
function Target.limbOf(model, origin, radius)
	if not model then
		return nil
	end
	radius = radius or 10

	local best, bestDist
	local pivot = model:GetPivot().Position

	for _, descendant in ipairs(model:GetDescendants()) do
		if not descendant:IsA("BasePart") then
			continue
		end
		if descendant.Transparency >= 0.98 then
			continue
		end

		local distance = (descendant.Position - origin).Magnitude
		if radius and (descendant.Position - pivot).Magnitude > radius then
			continue
		end
		if distance > (bestDist or math.huge) then
			continue
		end

		best = descendant
		bestDist = distance
	end

	return best
end

-- Best point on the target to aim at.
function Target.hitPoint(entity, cameraPosition, mode, radius)
	local model = entity.Model or entity
	if not model or not model.Parent then
		return nil
	end

	if mode == "Head" then
		return model:FindFirstChild("Head") and model.Head or nil
	end
	if mode == "HumanoidRootPart" then
		return model:FindFirstChild("HumanoidRootPart") or nil
	end
	if mode == "Torso" then
		local torso = model:FindFirstChild("Torso") or model:FindFirstChild("UpperTorso")
		return torso or nil
	end

	return Target.limbOf(model, cameraPosition, radius)
end

-- Nearest enemy to a world point within maxDistance.
function Target.nearestEnemy(origin, maxDistance)
	local best, bestDistance

	for _, entity in ipairs(Target.getEnemies()) do
		local model = entity.Model
		if not model or not model.Parent then
			continue
		end
		if entity.IsAlive and not entity:IsAlive() then
			continue
		end

		local distance = (entity:GetPosition() - origin).Magnitude
		if distance > maxDistance then
			continue
		end
		if bestDistance and distance >= bestDistance then
			continue
		end

		best = entity
		bestDistance = distance
	end

	return best, bestDistance
end

-- Instakill: one huge TakeDamage on the entity's humanoid.
-- Verified live on Workspace.Entities.Creatures.TestDummy (1000 -> -98999).
function Target.kill(entity)
	local model = entity and (entity.Model or entity)
	if not model or not model.Parent then
		return false
	end

	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return false
	end

	local ok = pcall(function()
		humanoid:TakeDamage(1e9)
	end)

	return ok and humanoid.Health <= 0
end

-- Kill every enemy inside a radius of a world point. Returns how many died.
function Target.killAll(origin, radius)
	local killed = 0

	for _, entity in ipairs(Target.getEnemies()) do
		local model = entity.Model
		if not model or not model.Parent then
			continue
		end
		if entity.IsAlive and not entity:IsAlive() then
			continue
		end
		if radius and (entity:GetPosition() - origin).Magnitude > radius then
			continue
		end

		if Target.kill(entity) then
			killed += 1
		end
	end

	return killed
end

return Target
