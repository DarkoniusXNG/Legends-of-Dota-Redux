--------------------------------------------------------------------------------------------------------
--		Hero: Night Stalker
--		Perk: Lifesteal and Spell lifesteal during the night
--------------------------------------------------------------------------------------------------------
modifier_npc_dota_hero_night_stalker_perk = modifier_npc_dota_hero_night_stalker_perk or class({})
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_night_stalker_perk:IsPassive()
	return true
end

function modifier_npc_dota_hero_night_stalker_perk:IsHidden()
	return false
end
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_night_stalker_perk:IsPurgable()
	return false
end

function modifier_npc_dota_hero_night_stalker_perk:RemoveOnDeath()
	return false
end
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_night_stalker_perk:GetTexture()
	return "custom/npc_dota_hero_night_stalker_perk"
end

function modifier_npc_dota_hero_night_stalker_perk:OnCreated()
    self.lifesteal = 30
    self.spell_lifesteal = 20
	self.lifesteal_penalty_against_creeps = 40
	self.spell_lifesteal_penalty_against_creeps = 80
    --if IsServer() then
        --self:StartIntervalThink(0.3)
    --end
end

--function modifier_npc_dota_hero_night_stalker_perk:OnIntervalThink()
    --if not GameRules:IsDaytime() or GameRules:IsNightstalkerNight() or GameRules:IsTemporaryNight() then
        --self:SetStackCount(-1)
    --else
        --self:SetStackCount(0)
    --end
--end

function modifier_npc_dota_hero_night_stalker_perk:DeclareFunctions()
	return {
        --MODIFIER_PROPERTY_PHYSICAL_LIFESTEAL, -- it works but we dont want it in this case because it requires OnIntervalThink
        --MODIFIER_PROPERTY_MAGICAL_LIFESTEAL, -- it doesn't seem to work, idk why
		MODIFIER_EVENT_ON_TAKEDAMAGE,
	}
end

--function modifier_npc_dota_hero_night_stalker_perk:GetModifierProperty_PhysicalLifesteal()
    --if math.abs(self:GetStackCount()) == 1 then
        --return self.lifesteal
    --end
    --return 0
--end

--function modifier_npc_dota_hero_night_stalker_perk:GetModifierProperty_MagicalLifesteal()
    --if math.abs(self:GetStackCount()) == 1 then
        --return self.spell_lifesteal
    --end
    --return 0
--end

if IsServer() then
	function modifier_npc_dota_hero_night_stalker_perk:OnTakeDamage(event)
		local parent = self:GetParent()
		local attacker = event.attacker
    	local damage = event.damage
    	local damaged_unit = event.unit
    	local dmg_category = event.damage_category
    	local inflictor = event.inflictor

		-- Check if attacker exists
		if not attacker or attacker:IsNull() then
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

		-- Buildings and wards can't lifesteal and spell lifesteal -> they cant get this modifier anyway
		--if attacker:IsTower() or attacker:IsBarracks() or attacker:IsBuilding() or attacker:IsOther() then
			--return
		--end

		-- Lifesteal and spell lifesteal should not work against buildings, wards and invulnerable units.
		if damaged_unit:IsTower() or damaged_unit:IsBarracks() or damaged_unit:IsBuilding() or damaged_unit:IsOther() or damaged_unit:IsInvulnerable() then
			return
		end

		-- Lifesteal and spell lifesteal should not work while dead
		if not attacker:IsAlive() then
			return
		end

		-- Check damage if 0 or negative
		if damage <= 0 then
			return
		end

		-- Determine lifesteal or spell lifesteal
		local lifesteal_bool = false
		local spell_lifesteal_bool = false
		if dmg_category == DOTA_DAMAGE_CATEGORY_ATTACK then
			if event.damage_type == DAMAGE_TYPE_PHYSICAL then
				-- Physical attacks
				lifesteal_bool = true
			else
				-- Magical attacks
				spell_lifesteal_bool = true
			end
		elseif dmg_category == DOTA_DAMAGE_CATEGORY_SPELL then
			-- Spell damage
			spell_lifesteal_bool = true
		end

		if not inflictor or inflictor:IsNull() then
			-- Normal attacks and weird stuff do not have inflictor
			lifesteal_bool = true
		end

		-- Only during the night
		if not GameRules:IsDaytime() or GameRules:IsNightstalkerNight() or GameRules:IsTemporaryNight() then
			if spell_lifesteal_bool then
				SpellLifestealCustom(event, inflictor, self.spell_lifesteal, self.spell_lifesteal_penalty_against_creeps, false, false)
			elseif lifesteal_bool then
				NormalLifestealCustom(event, inflictor, self.lifesteal, self.lifesteal_penalty_against_creeps, false)
			end
		end
	end
end
