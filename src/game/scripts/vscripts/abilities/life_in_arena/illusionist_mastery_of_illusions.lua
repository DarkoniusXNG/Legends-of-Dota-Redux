-- illusionist_mastery_of_illusions
function AddModifier(keys)
	local ability = keys.ability
	local target = keys.target
	local caster = keys.caster

	if target:TriggerSpellAbsorb(ability) then
		return
	end

	if target:IsRoshanCustom() then
		return
	end

	local durationTarget
	if target:IsHero() then
		durationTarget = ability:GetLevelSpecialValueFor("duration_hero", ability:GetLevel() - 1)
	else
		durationTarget = ability:GetLevelSpecialValueFor("duration_other", ability:GetLevel() - 1)
	end

	-- Sound
	target:EmitSound("Hero_Pugna.Decrepify")

	-- Decrepify effect
	ability:ApplyDataDrivenModifier(caster, target, 'modifier_illusionist_mastery_of_illusions', {duration = durationTarget})

	if not caster.temp_agi then
		caster.temp_agi = 0
	end

	local count_illusion = ability:GetLevelSpecialValueFor("count_illusion", ability:GetLevel() - 1)
	local duration = ability:GetLevelSpecialValueFor("life_illusion", ability:GetLevel() - 1)
	local outgoingDamage = ability:GetLevelSpecialValueFor("outgoing_damage", ability:GetLevel() - 1)
	local incomingDamage = ability:GetLevelSpecialValueFor("incoming_damage", ability:GetLevel() - 1)

	local target_location = target:GetAbsOrigin()
	local ability2 = caster:FindAbilityByName('illusionist_agility_paws')

	if target:IsHero() then
		local padding = target:GetHullRadius() -- usually 108
		local scramble = false
		local illu_table = {
			outgoing_damage = outgoingDamage - 100,
			incoming_damage = incomingDamage - 100,
			bounty_base = 0,
			bounty_growth = 0,
			outgoing_damage_structure = outgoingDamage - 100,
			outgoing_damage_roshan = outgoingDamage - 100,
			duration = duration,
		}

		local illusions = CreateIllusions(caster, target, illu_table, count_illusion, padding, scramble, true)
		for i = 1, count_illusion do
			local origin = target_location + RandomVector(128)
			local illusion = illusions[i]
			illusion:SetAbsOrigin(origin)
			illusion:AddNewModifier(caster, ability, "modifier_phased", {duration = 0.03})
			--illusion:SetHealth(illusion:GetMaxHealth())
			--illusion:SetMana(illusion:GetMaxMana())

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
	else
		for i = 1, count_illusion do
			local origin = target_location + RandomVector(128)
			local illusion = CreateUnitByName(target:GetUnitName(), origin, true, caster, caster, caster:GetTeamNumber())
			illusion:SetOwner(caster:GetOwner())
			-- overrirde GetPlayerOwnerID to mark ownership, SetPlayerID does not exist on creeps
			illusion.GetPlayerOwnerID = function(illusion) return caster:GetPlayerID() end
			illusion:SetControllableByPlayer(caster:GetPlayerID(), true)

			for abilitySlot = 0, target:GetAbilityCount() - 1 do
				local ability = target:GetAbilityByIndex(abilitySlot)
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
	end
end
