function remove_agi(event)
	local caster = event.caster
	local target = event.target

	if not caster.temp_agi then
		caster.temp_agi = 0
	end
	
	if not caster:IsAlive() and caster.temp_agi ~= 0 then
		caster:ModifyAgility(-caster.temp_agi)
		caster:CalculateStatBonus(true)
		caster.temp_agi = 0
		return
	end

	local agi_per_this_illusion = target.bonus_agi

	local temp_mod = caster:FindModifierByName('modifier_illusionist_agility_paws_i')
	if temp_mod then
		caster.temp_agi = math.max(caster.temp_agi - agi_per_this_illusion, 0)
		temp_mod:SetStackCount(caster.temp_agi)
	end

	-- Actually remove the bonus agi gained from this illusion
	caster:ModifyAgility(-agi_per_this_illusion)
	caster:CalculateStatBonus(true)
end

function stay_agi(event)
	local caster = event.caster
	local target = event.target
	local ability = event.ability

	if not caster.perm_agi then
		caster.perm_agi = 0
	end

	-- This should be impossible, but just in case
	if not caster.temp_agi then
		caster.temp_agi = 0
	end

	local agi_per_this_illusion = target.bonus_agi
	-- If this illusion wasnt created by specified abilities then dont continue
	if not agi_per_this_illusion then
		return
	end

	local perm_mod = caster:FindModifierByName('modifier_illusionist_agility_paws_permanent')
	caster.perm_agi = caster.perm_agi + agi_per_this_illusion
	if not perm_mod then
		perm_mod = ability:ApplyDataDrivenModifier(caster, caster, "modifier_illusionist_agility_paws_permanent", {})
	end
	if perm_mod then
		perm_mod:SetStackCount(caster.perm_agi)
	end
	
	if not caster:IsAlive() and caster.temp_agi ~= 0 then
		caster:ModifyAgility(-caster.temp_agi)
		caster:CalculateStatBonus(true)
		caster.temp_agi = 0
		return
	end

	local temp_mod = caster:FindModifierByName('modifier_illusionist_agility_paws_i')
	caster.temp_agi = math.max(caster.temp_agi - agi_per_this_illusion, 0)
	if not temp_mod then
		temp_mod = ability:ApplyDataDrivenModifier(caster, caster, "modifier_illusionist_agility_paws_i", {})
	end
	if temp_mod then
		temp_mod:SetStackCount(caster.temp_agi)
	end
end

function FixStacks(event)
	local caster = event.caster
	local ability = event.ability
	local unit = event.unit
	if caster == unit then
		if not caster.perm_agi then
			caster.perm_agi = 0
		end
		local perm_mod = caster:FindModifierByName('modifier_illusionist_agility_paws_permanent')
		if not perm_mod then
			perm_mod = ability:ApplyDataDrivenModifier(caster, caster, "modifier_illusionist_agility_paws_permanent", {})
		end
		if perm_mod then
			perm_mod:SetStackCount(caster.perm_agi)
		end
	end
end
