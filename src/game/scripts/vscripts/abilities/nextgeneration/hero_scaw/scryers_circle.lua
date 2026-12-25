-- scawmar_scryers_circle
function ScryerProjectiles( keys )
	local caster = keys.caster
	local ability = keys.ability
	local images_count = ability:GetLevelSpecialValueFor("illusion_count", ability:GetLevel() - 1)
	local spawnRadius = ability:GetLevelSpecialValueFor("radius", ability:GetLevel() - 1)
	local delay = ability:GetLevelSpecialValueFor("spawn_delay", ability:GetLevel() - 1)

	local point = ability:GetCursorPosition() --keys.target_points[1]
	local casterForwardVec = caster:GetForwardVector()
	local rotateVar = 0

	ability:CreateVisibilityNode(point, spawnRadius, 1)

	-- Store the cast location
	ability.scryer_circle_point = point

	-- Setup a table of projectile positions
	local vProjPos = {}
	for i = 1, images_count do
		local rotate_distance = point + casterForwardVec * spawnRadius
		local rotate_angle = QAngle(0,rotateVar,0)
		rotateVar = rotateVar + 360/images_count
		local rotate_position = RotatePosition(point, rotate_angle, rotate_distance)

		local distance = (rotate_position - point):Length2D()
		local vector = (rotate_position - point):Normalized()
		local speed = distance / delay
		local projectileTable = {
			EffectName = "particles/econ/items/magnataur/shock_of_the_anvil/magnataur_shockanvil.vpcf",
			Ability = ability,
			vSpawnOrigin = point,
			vVelocity = Vector( vector.x * speed, vector.y * speed, 0 ),
			fDistance = distance,
			Source = caster,
			bHasFrontalCone = false,
			bReplaceExisting = false,
		}

		vProjPos[i] = ProjectileManager:CreateLinearProjectile(projectileTable)
	end
end

-- scawmar_scryers_circle
function CreateScryerIllusions( keys )
	local caster = keys.caster
	local ability = keys.ability
	local unit_name = caster:GetUnitName()
	local ability_lvl = ability:GetLevel()
	local images_count = ability:GetLevelSpecialValueFor("illusion_count", ability_lvl - 1)
	local duration = ability:GetLevelSpecialValueFor("fire_bomb_delay_tt", ability_lvl - 1)
	local incomingDamage = ability:GetLevelSpecialValueFor("illusion_damage_taken", ability_lvl - 1)
	local spawnRadius = ability:GetLevelSpecialValueFor("radius", ability_lvl - 1)

	local point = ability:GetCursorPosition() --keys.target_points[1]
	if not point then
		point = ability.scryer_circle_point
	end
	if point == Vector(0, 0, 0) then
		point = ability.scryer_circle_point
	end

	local casterForwardVec = caster:GetForwardVector()
	local rotateVar = 0

	-- Setup a table of potential spawn positions
	local vSpawnPos = {}
	for i = 1, images_count do
		local rotate_distance = point + casterForwardVec * spawnRadius
		local rotate_angle = QAngle(0,rotateVar,0)
		rotateVar = rotateVar + 360/images_count
		local rotate_position = RotatePosition(point, rotate_angle, rotate_distance)
		vSpawnPos[i] = rotate_position --table.insert(vSpawnPos, rotate_position)
	end

	-- Spawn illusions
	if caster:IsHero() then
		local padding = caster:GetHullRadius() -- usually 108
		local scramble = false
		local illu_table = {
			outgoing_damage = 0,
			incoming_damage = incomingDamage - 100,
			bounty_base = 0,
			bounty_growth = 0,
			outgoing_damage_structure = 0,
			outgoing_damage_roshan = 0,
			duration = duration,
		}

		local illusions = CreateIllusions(caster, caster, illu_table, images_count, padding, scramble, true)
		for j = 1, images_count do
			local origin = vSpawnPos[j] --table.remove(vSpawnPos, 1)
			local illusionForwardVec = (point - origin):Normalized()
			local illusion = illusions[j]
			illusion:SetAbsOrigin(origin)
			illusion:AddNewModifier(caster, ability, "modifier_phased", {duration = 0.03})
			illusion:SetForwardVector(illusionForwardVec)
			illusion:SetHealth(illusion:GetMaxHealth())
			illusion:SetMana(illusion:GetMaxMana())

			-- This will be overriden with LOD illusion fix, so we disable this
			--[[
			for abilitySlot = 0, caster:GetAbilityCount() - 1 do
				local ability = caster:GetAbilityByIndex(abilitySlot)
				if ability then
					local abilityLevel = ability:GetLevel()
					local abilityName = ability:GetAbilityName()
					if abilityName == "scawmar_scryers_circle" then
						illusion:RemoveAbility(abilityName)
						local fireBomb = illusion:AddAbility("scryer_fire_bomb")
						if not fireBomb then
							fireBomb = illusion:FindAbilityByName("scryer_fire_bomb")
						end
						if fireBomb then
							fireBomb:SetAbilityIndex(abilitySlot)
							fireBomb:SetLevel(abilityLevel)
						end
					end
				end
			end
			]]

			-- To bypass LOD illusion fix, we add a delay that is at least 3 frames or 0.1s
			Timers:CreateTimer(0.1, function()
				if illusion then
					local fireBomb = illusion:AddAbility("scryer_fire_bomb")
					if fireBomb then
						fireBomb:SetLevel(ability_lvl)
						-- Sets the illusion to begin channeling Fire Bomb
						illusion:CastAbilityOnPosition(point, fireBomb, illusion:GetPlayerID())
					end
				end
			end)
		end
    else
		for j = 1, images_count do
			local origin = vSpawnPos[j] --table.remove(vSpawnPos, 1)
			local illusionForwardVec = (point - origin):Normalized()

			-- handle_UnitOwner needs to be nil, else it will crash the game.
			local illusion = CreateUnitByName(unit_name, origin, true, caster, nil, caster:GetTeamNumber())
			illusion:SetOwner(caster:GetOwner())
			-- overrirde GetPlayerOwnerID to mark ownership, SetPlayerID does not exist on creeps
			illusion.GetPlayerOwnerID = function(illusion) return caster:GetPlayerID() end
			illusion:SetControllableByPlayer(caster:GetPlayerID(), false)
			illusion:SetForwardVector(illusionForwardVec)

			-- Replaces scawmar_scryers_circle with scryer_fire_bomb
			-- fixes slot for scryer_fire_bomb
			-- fixes lvls for all abilities
			for abilitySlot = 0, caster:GetAbilityCount() - 1 do
				local ability = caster:GetAbilityByIndex(abilitySlot)
				if ability then
					local abilityLevel = ability:GetLevel()
					local abilityName = ability:GetAbilityName()
					if abilityName == "scawmar_scryers_circle" then
						illusion:RemoveAbility(abilityName)
						local fireBomb = illusion:AddAbility("scryer_fire_bomb")
						if not fireBomb then
							fireBomb = illusion:FindAbilityByName("scryer_fire_bomb")
						end
						if fireBomb then
							fireBomb:SetAbilityIndex(abilitySlot)
							fireBomb:SetLevel(abilityLevel)
						end
					end
					local illusionAbility = illusion:FindAbilityByName(abilityName)
					illusionAbility:SetLevel(abilityLevel)
				end
			end

			illusion:AddNewModifier(caster, ability, "modifier_kill", {duration = duration})
			illusion:AddNewModifier(caster, ability, "modifier_phased", {duration = 0.03})
			illusion:AddNewModifier(caster, ability, "modifier_illusion", {duration = duration, outgoing_damage = 0, incoming_damage = incomingDamage-100})
			illusion:MakeIllusion()

			-- Sets the illusion to begin channeling Fire Bomb
			local fireBomb = illusion:FindAbilityByName("scryer_fire_bomb")
			if fireBomb then
				Timers:CreateTimer(0.1, function()
					if illusion then
						illusion:CastAbilityOnPosition(point, fireBomb, illusion:GetPlayerID())
					end
				end)
			end
		end
	end
end
