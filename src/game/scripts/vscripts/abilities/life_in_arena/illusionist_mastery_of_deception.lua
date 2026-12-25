-- illusionist_mastery_of_deception
function illusions(event)
	local caster = event.caster
	local ability = event.ability
	local attacker = event.attacker

	if attacker:IsBuilding() or attacker:IsRoshanCustom() then return end

	if caster:IsIllusion() then
		return
	end

	if caster:PassivesDisabled() then return end

	local duration = ability:GetLevelSpecialValueFor("time", ability:GetLevel() - 1)
	local outgoingDamage = ability:GetLevelSpecialValueFor("outgoing_damage", ability:GetLevel() - 1)
	local outgoingDamageHeroes = ability:GetLevelSpecialValueFor("outgoing_damage_heroes", ability:GetLevel() - 1)
	local incomingDamage = ability:GetLevelSpecialValueFor("incoming_damage", ability:GetLevel() - 1)

	local origin = attacker:GetAbsOrigin()

	local illusion
	if attacker:IsHero() then
		local number_of_illusions = 1
		local padding = attacker:GetHullRadius() -- usually 108
		local scramble = false
		local illu_table = {
			outgoing_damage = outgoingDamageHeroes - 100,
			incoming_damage = incomingDamage - 100,
			bounty_base = 0,
			bounty_growth = 0,
			outgoing_damage_structure = outgoingDamageHeroes - 100,
			outgoing_damage_roshan = outgoingDamageHeroes - 100,
			duration = duration,
		}

		illusion = CreateIllusions(caster, attacker, illu_table, number_of_illusions, padding, scramble, true)[1]
		illusion:SetHealth(illusion:GetMaxHealth())
		illusion:SetMana(illusion:GetMaxMana())
		illusion:SetAbsOrigin(origin)
		illusion:AddNewModifier(caster, ability, "modifier_phased", {duration = 0.03})
	else
		illusion = CreateUnitByName(attacker:GetUnitName(), origin, true, caster, nil, caster:GetTeamNumber())
		illusion:SetOwner(caster:GetOwner())
		-- overrirde GetPlayerOwnerID to mark ownership, SetPlayerID does not exist on creeps
		illusion.GetPlayerOwnerID = function(illusion) return caster:GetPlayerID() end
		illusion:SetControllableByPlayer(caster:GetPlayerID(), true)

		for abilitySlot = 0, attacker:GetAbilityCount() - 1 do
			local ability = attacker:GetAbilityByIndex(abilitySlot)
			if ability then
				local abilityLevel = ability:GetLevel()
				local abilityName = ability:GetAbilityName()
				local illusionAbility = illusion:FindAbilityByName(abilityName)
				if illusionAbility then
					illusionAbility:SetLevel(abilityLevel)
				end
			end
		end

		illusion:AddNewModifier(caster, ability, "modifier_kill", {duration = duration})
		illusion:AddNewModifier(caster, ability, "modifier_phased", {duration = 0.03})
		illusion:AddNewModifier(caster, ability, "modifier_illusion", {duration = duration, outgoing_damage = outgoingDamage-100, incoming_damage = incomingDamage-100})
		illusion:MakeIllusion()
	end
	
	if illusion then
		illusion:SetRenderColor(249, 127, 127)
	end

	if not caster.temp_agi then
		caster.temp_agi = 0
	end

	-- дадим ловкость Антаро за каждую вызванную иллюзию: повесим модификатор, где будем все делать
	local ability2 = caster:FindAbilityByName('illusionist_agility_paws')
	if ability2 and ability2:GetLevel() > 0 then
		local bonus_agi = ability2:GetLevelSpecialValueFor("bonus_agility", ability2:GetLevel() - 1)
		local max_bonus = ability2:GetLevelSpecialValueFor("max_bonus", ability2:GetLevel() - 1)
		if caster.temp_agi < max_bonus then
			local actual_bonus_agi = bonus_agi
			if caster.temp_agi + bonus_agi > max_bonus then
				actual_bonus_agi = max_bonus - caster.temp_agi
			end
			caster.temp_agi = caster.temp_agi + actual_bonus_agi
			local temp_mod = caster:FindModifierByName('modifier_illusionist_agility_paws_i')
			if not temp_mod then
				temp_mod = ability2:ApplyDataDrivenModifier(caster, caster, "modifier_illusionist_agility_paws_i", {})
			end
			if temp_mod then
				temp_mod:SetStackCount(caster.temp_agi)
			end
			caster:ModifyAgility(actual_bonus_agi)
			caster:CalculateStatBonus(true)
			if illusion then
				illusion.bonus_agi = actual_bonus_agi -- чтобы каждый крип знал сколько он добавил ловки герою
				ability2:ApplyDataDrivenModifier(caster, illusion, "modifier_illusionist_agility_paws", {})
			end
		end
	end
end
