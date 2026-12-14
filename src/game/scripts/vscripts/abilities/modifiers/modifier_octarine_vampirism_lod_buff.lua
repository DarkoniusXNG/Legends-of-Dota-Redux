modifier_octarine_vampirism_lod_buff = class({})

function modifier_octarine_vampirism_lod_buff:IsHidden()
    return false
end

function modifier_octarine_vampirism_lod_buff:IsDeBuff()
    return false
end

function modifier_octarine_vampirism_lod_buff:IsPurgable()
    return false
end

function modifier_octarine_vampirism_lod_buff:OnCreated( kv )
    self.hero_lifesteal = self:GetAbility():GetSpecialValueFor( "hero_lifesteal" )
    self.spell_lifesteal_penalty_against_creeps = 80
end

function modifier_octarine_vampirism_lod_buff:OnRefresh( kv )
    self.hero_lifesteal = self:GetAbility():GetSpecialValueFor( "hero_lifesteal" )
    self.spell_lifesteal_penalty_against_creeps = 80
end

function modifier_octarine_vampirism_lod_buff:DeclareFunctions()
    return {
        MODIFIER_EVENT_ON_TAKEDAMAGE,
        MODIFIER_PROPERTY_TOOLTIP,
    }
end

function modifier_octarine_vampirism_lod_buff:OnTooltip()
    return self.hero_lifesteal
end

if IsServer() then
	function modifier_octarine_vampirism_lod_buff:OnTakeDamage(event)
		local parent = self:GetParent()
        local ability = self:GetAbility()
		local caster = self:GetCaster()
		local attacker = event.attacker
		local damaged_unit = event.unit
		local dmg_flags = event.damage_flags
		local damage = event.damage
		local inflictor = event.inflictor
		local dmg_type = event.damage_type

		-- Check if attacker exists
		if not attacker or attacker:IsNull() then
			return
		end

		-- Check if aura owner exists
		if not caster or caster:IsNull() then
			return
		end

        -- Check if caster is affected by break
		if caster:PassivesDisabled() then
			return
		end

		-- Check if attacker has this modifier
		if attacker ~= parent then
			return
		end

		-- Check if damaged entity exists
		if not damaged_unit or damaged_unit:IsNull() then
			return
		end

		-- Ignore self damage
		if damaged_unit == attacker then
			return
		end

		-- Check if entity is an item, rune or something weird
		if damaged_unit.GetUnitName == nil then
			return
		end

		-- Buildings, wards and illusions can't lifesteal
		if attacker:IsTower() or attacker:IsBarracks() or attacker:IsBuilding() or attacker:IsOther() then
			return
		end

		-- Spell lifesteal should not work against buildings, wards and invulnerable units.
		if damaged_unit:IsTower() or damaged_unit:IsBarracks() or damaged_unit:IsBuilding() or damaged_unit:IsOther() or damaged_unit:IsInvulnerable() then
			return
		end

		-- Spell lifesteal should not work while dead
		if not attacker:IsAlive() then
			return
		end

		-- Check damage if 0 or negative
		if damage <= 0 then
			return
		end

		local spell_lifesteal_bool = false
		if dmg_category == DOTA_DAMAGE_CATEGORY_ATTACK then
			if event.damage_type ~= DAMAGE_TYPE_PHYSICAL and inflictor and not inflictor:IsNull() then
				-- Magical attacks with inflictor; TODO: Magical attacks without inflictor
				spell_lifesteal_bool = true
			end
		elseif dmg_category == DOTA_DAMAGE_CATEGORY_SPELL then
			-- Spell damage
			spell_lifesteal_bool = true
		end

		if not spell_lifesteal_bool then
			return
		end

		SpellLifestealCustom(event, ability, self.hero_lifesteal, self.spell_lifesteal_penalty_against_creeps, false, false)
	end
end
