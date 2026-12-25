-- illusionist_whiff_of_deception
function startd(event)
	local caster = event.caster
	local ability = event.ability
	local value_p = ability:GetSpecialValueFor("value_p")
	local radius = ability:GetSpecialValueFor("radius")
	local agility = caster:GetAgility()
	local location = caster:GetAbsOrigin()

	local illusion_candidates = FindUnitsInRadius(
		caster:GetTeamNumber(),
		location,
		nil,
		FIND_UNITS_EVERYWHERE,
		DOTA_UNIT_TARGET_TEAM_FRIENDLY,
		DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		DOTA_UNIT_TARGET_FLAG_INVULNERABLE + DOTA_UNIT_TARGET_FLAG_OUT_OF_WORLD + DOTA_UNIT_TARGET_FLAG_PLAYER_CONTROLLED,
		FIND_ANY_ORDER,
		false
	)

	local count_illusion = 0
	for _, v in pairs(illusion_candidates) do
		if v and not v:IsNull() then
			if (v:IsIllusion() or v:HasModifier("modifier_illusion")) and v:GetPlayerOwnerID() == caster:GetPlayerOwnerID() then
				count_illusion = count_illusion + 1
			end
		end
	end

	--print("illusionist_whiff_of_deception number of illusions: "..tostring(count_illusion))

	local damage = agility * value_p
	if count_illusion ~= 0 then
		damage = agility * count_illusion * value_p
	end

	local targets = event.target_entities
	--local targets = FindUnitsInRadius(
		--caster:GetTeamNumber(),
		--location,
		--nil,
		--radius,
		--DOTA_UNIT_TARGET_TEAM_ENEMY,
		--DOTA_UNIT_TARGET_HERO + DOTA_UNIT_TARGET_BASIC,
		--DOTA_UNIT_TARGET_FLAG_MAGIC_IMMUNE_ENEMIES,
		--FIND_ANY_ORDER,
		--false
	--)
	for _, unit in pairs(targets) do
		ApplyDamage({
			victim = unit,
			attacker = caster,
			damage = damage,
			damage_type = DAMAGE_TYPE_PHYSICAL,
			ability = ability,
			damage_flags = DOTA_DAMAGE_FLAG_BYPASSES_PHYSICAL_BLOCK,
		})

		local particle = ParticleManager:CreateParticle("particles/units/heroes/hero_arc_warden/arc_warden_flux_cast.vpcf", PATTACH_POINT, caster)
		ParticleManager:SetParticleControlEnt(particle, 0, caster, PATTACH_POINT_FOLLOW, "attach_attack1", location, true)
		ParticleManager:SetParticleControlEnt(particle, 1, unit, PATTACH_POINT_FOLLOW, "attach_hitloc", unit:GetAbsOrigin(), true)
		ParticleManager:SetParticleControlEnt(particle, 2, caster, PATTACH_POINT_FOLLOW, "attach_attack2", location, true)
		ParticleManager:ReleaseParticleIndex(particle)
	end
end
