function CreateExplosiveSpore(keys)
	local caster = keys.caster
    local ability = keys.ability
    local point = ability:GetCursorPosition() -- --keys.target_points[1]

    local ability_level = ability:GetLevel()
    local owner = caster:GetOwner()
    local fv = caster:GetForwardVector()
    local playerid = caster:GetPlayerID()

    local duration = ability:GetLevelSpecialValueFor("delay", ability_level - 1)

    local spore = CreateUnitByName("explosive_spore", point, false, owner, owner, caster:GetTeamNumber() )
    spore:SetControllableByPlayer(playerid, true)
    spore:SetForwardVector(fv)

    ability:ApplyDataDrivenModifier(caster, spore, "modifier_explosive_spore", {})
    spore:AddNewModifier(caster, nil, "modifier_phased", {duration = 0.03})
    spore:AddNewModifier(caster, ability, "modifier_kill", {duration = duration})

    spore:EmitSound("Hero_Broodmother.SpawnSpiderlings")
end

function ExplosiveSporeDamageAndHeal(keys)
	local caster = keys.caster
	local target = keys.target
	local ability = keys.ability

    local ability_level = ability:GetLevel()
    local damage = ability:GetLevelSpecialValueFor("damage", ability_level - 1)
    local spell_lifesteal = ability:GetLevelSpecialValueFor("lifesteal_hero", ability_level - 1)

	local damage_table = {
        attacker = caster,
        ability = ability,
        victim = target,
        damage = damage,
        damage_type = DAMAGE_TYPE_MAGICAL,
    }

    local damage_done = ApplyDamage(damage_table)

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

    SpellLifestealCustom(spell_lifesteal_event, ability, spell_lifesteal, 80, true, true)
end
