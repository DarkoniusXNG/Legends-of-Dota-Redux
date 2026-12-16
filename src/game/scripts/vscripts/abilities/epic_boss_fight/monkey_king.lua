function JinguHit(keys)
	local caster = keys.caster
	local ability = keys.ability
	local target = keys.target
	local damage = keys.attack_damage

	if not target:IsBuilding() then
		-- damage is pre mitigation so we calculate damage post mitigation for lifesteal
		-- problem: ignores shields (e.g. Pavise), dmg reductions (e.g. Dispersion), dmg blocks (e.g. Vanguard) etc.
		local armor = target:GetPhysicalArmorValue(false)
		local phys_reduction = (0.06 * armor) / (1 + 0.06 * math.abs(armor))
		local event_dmg = damage * (1 - phys_reduction)

		local lifesteal_event - {
			attacker = caster,
			damage_type = DAMAGE_TYPE_PHYSICAL,
			damage_flags = DOTA_DAMAGE_FLAG_BYPASSES_PHYSICAL_BLOCK,
			unit = target,
			damage = event_dmg,
		}

		NormalLifestealCustom(lifesteal_event, ability, ability:GetSpecialValueFor("lifesteal"), 40, false)

		-- explosion particles on target
		local hitPfx = ParticleManager:CreateParticle("particles/units/heroes/hero_monkey_king/monkey_king_quad_tap_hit.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
		ParticleManager:SetParticleControl(hitPfx, 1, target:GetAbsOrigin())
		ParticleManager:ReleaseParticleIndex(hitPfx)
	end

	local jinguBuff = caster:FindModifierByName("modifier_jingu_mastery_activated")
	if jinguBuff then
		jinguBuff:DecrementStackCount()
		if jinguBuff:GetStackCount() <= 0 then
			jinguBuff:Destroy()
			caster:RemoveModifierByName("modifier_jingu_mastery_activated_damage")
		end
	end
end

function CheckJingu(keys)
	local caster = keys.caster
	local ability = keys.ability
	local target = keys.target

	if caster:HasModifier("modifier_jingu_mastery_activated") or not target:IsRealHero() or not caster:IsRealHero() or caster:PassivesDisabled() then return
	else
		local jinguStack = target:FindModifierByName("modifier_jingu_mastery_hitcount")
		if jinguStack then
			jinguStack:ForceRefresh()
		else
			jinguStack = ability:ApplyDataDrivenModifier(caster, target, "modifier_jingu_mastery_hitcount", {duration = ability:GetTalentSpecialValueFor("counter_duration")})
			jinguStack:SetStackCount(0)
		end
		jinguStack:SetStackCount(jinguStack:GetStackCount() + 1)
		--print(jinguStack:GetStackCount())

		if not target.OverHeadJingu then
			target.OverHeadJingu = ParticleManager:CreateParticle(keys.particle, PATTACH_OVERHEAD_FOLLOW, target)
			ParticleManager:SetParticleControl(target.OverHeadJingu, 0, target:GetAbsOrigin())
		end
		ParticleManager:SetParticleControl(target.OverHeadJingu, 1, Vector(0,jinguStack:GetStackCount(),0))

		if jinguStack:GetStackCount() == ability:GetTalentSpecialValueFor("required_hits") then
			--shiny explosion particles on caster
			local startPfx = ParticleManager:CreateParticle("particles/units/heroes/hero_monkey_king/monkey_king_quad_tap_start.vpcf", PATTACH_ABSORIGIN_FOLLOW, caster)
			ParticleManager:SetParticleControl(startPfx, 0, caster:GetAbsOrigin())
			ParticleManager:ReleaseParticleIndex(startPfx)

			EmitSoundOn("Hero_MonkeyKing.IronCudgel", caster)

			local jinguBuff = ability:ApplyDataDrivenModifier(caster, caster, "modifier_jingu_mastery_activated", {})
			ability:ApplyDataDrivenModifier(caster, caster, "modifier_jingu_mastery_activated_damage", {})
			jinguBuff:SetStackCount(ability:GetTalentSpecialValueFor("charges"))
			jinguStack:Destroy()
		end
	end
end

function JinguOverheadDestroy(keys)
	local target = keys.target

	ParticleManager:DestroyParticle(target.OverHeadJingu, false)
	ParticleManager:ReleaseParticleIndex(target.OverHeadJingu)
	target.OverHeadJingu = nil
end
