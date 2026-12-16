function CheckDistance(keys)
	local caster = keys.caster
	local target = keys.target
	local ability = keys.ability

	local max_distance = ability:GetSpecialValueFor("distance")

	if (target:GetAbsOrigin() - caster:GetAbsOrigin()):Length2D() > max_distance then
		target:RemoveModifierByName("modifier_libation_debuff")
	else
		local damageTable = {
			attacker = caster,
			ability = ability,
			victim = target,
			damage = ability:GetSpecialValueFor("damage_per_second") * ability:GetSpecialValueFor("interval"),
			damage_type = DAMAGE_TYPE_PURE,
		}

		local damage_done = ApplyDamage(damageTable)

		-- Spell lifesteal should not work while dead
		if not caster:IsAlive() then
			return
		end

		-- Check damage if 0 or negative
		if damage_done <= 0 then
			return
		end

		local spell_lifesteal_event = {
			attacker = caster,
			damage_type = DAMAGE_TYPE_MAGICAL, -- we put magical to make spell lifesteal always work
			damage_flags = DOTA_DAMAGE_FLAG_IGNORES_PHYSICAL_ARMOR, -- we put this to make spell lifesteal always work
			unit = target,
			damage = damage_done,
		}

		SpellLifestealCustom(spell_lifesteal_event, ability, ability:GetSpecialValueFor("lifesteal"), 0, true, true)
	end
end

function ScepterLatch( keys )
	local caster = keys.caster
	local target = keys.target
	local ability = keys.ability

	if caster:HasScepter() then
		local radius = ability:GetSpecialValueFor("radius_scepter")
		local units = FindUnitsInRadius(caster:GetTeamNumber(), caster:GetAbsOrigin(), nil, radius,
			DOTA_UNIT_TARGET_TEAM_ENEMY, DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC, DOTA_UNIT_TARGET_FLAG_NONE, FIND_ANY_ORDER, false)

		for _, unit in pairs(units) do
			ability:ApplyDataDrivenModifier(caster,unit,"modifier_libation_debuff",{})
		end
	end
end
