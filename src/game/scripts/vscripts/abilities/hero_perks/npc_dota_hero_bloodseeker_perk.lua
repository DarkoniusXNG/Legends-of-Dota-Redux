--------------------------------------------------------------------------------------------------------
--		Hero: Bloodseeker
--		Perk: Bloodseeker gains +1% Spell Amp, +1% Lifesteal and +1% Mana Regen Amp for each level put in a Blood ability.
--------------------------------------------------------------------------------------------------------
modifier_npc_dota_hero_bloodseeker_perk = modifier_npc_dota_hero_bloodseeker_perk or class({})
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_bloodseeker_perk:IsPassive()
	return true
end
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_bloodseeker_perk:IsHidden()
	return false
end
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_bloodseeker_perk:IsPurgable()
	return false
end
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_bloodseeker_perk:RemoveOnDeath()
	return false
end

function modifier_npc_dota_hero_bloodseeker_perk:GetTexture()
	return "custom/npc_dota_hero_bloodseeker_perk"
end
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_bloodseeker_perk:OnCreated()
	self.bonusPerLevel = 1
	self.lifesteal_penalty_against_creeps = 40
	if IsServer() then
		self:StartIntervalThink(0.1)
	end
end

function modifier_npc_dota_hero_bloodseeker_perk:OnIntervalThink()
	if IsServer() then
		local caster = self:GetParent()
		local stacks = 0
		for i = 0, caster:GetAbilityCount() - 1 do
			local skill = caster:GetAbilityByIndex(i)
			if skill and skill:HasAbilityFlag("blood") then
				stacks = stacks + skill:GetLevel() * self.bonusPerLevel
			end
		end
		self:SetStackCount(stacks)
	end
end

function modifier_npc_dota_hero_bloodseeker_perk:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
		MODIFIER_PROPERTY_MP_REGEN_AMPLIFY_PERCENTAGE,
		MODIFIER_EVENT_ON_TAKEDAMAGE,
	}
end

function modifier_npc_dota_hero_bloodseeker_perk:GetModifierSpellAmplify_Percentage()
	return self:GetStackCount()
end

function modifier_npc_dota_hero_bloodseeker_perk:GetModifierMPRegenAmplify_Percentage()
	return self:GetStackCount()
end

if IsServer() then
	function modifier_npc_dota_hero_bloodseeker_perk:OnTakeDamage(event)
		local parent = self:GetParent()
		local attacker = event.attacker
		local damaged_unit = event.unit
		local damage = event.damage

		-- Check if attacker exists
		if not attacker or attacker:IsNull() then
			return
		end

		-- Check if attacker has this modifier
		if attacker ~= parent then
			return
		end

		-- Don't heal while dead
		if not attacker:IsAlive() then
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

		-- Buildings and wards can't lifesteal -> they cant get this modifier anyway
		--if attacker:IsTower() or attacker:IsBarracks() or attacker:IsBuilding() or attacker:IsOther() then
			--return
		--end

		-- Lifesteal should not work against buildings, wards and invulnerable units.
		if damaged_unit:IsTower() or damaged_unit:IsBarracks() or damaged_unit:IsBuilding() or damaged_unit:IsOther() or damaged_unit:IsInvulnerable() then
			return
		end

		-- Check damage if 0 or negative
		if damage <= 0 then
			return
		end

		-- This lifesteal should work for any attack
		if event.damage_category ~= DOTA_DAMAGE_CATEGORY_ATTACK then
			return
		end

		-- Changing damage type of the event just to make normal lifesteal apply to any attack
		local lifesteal_event = {
			attacker = attacker,
			damage_type = DAMAGE_TYPE_PHYSICAL,
			damage_flags = event.damage_flags,
			unit = damaged_unit,
			damage = damage,
		}

		NormalLifestealCustom(lifesteal_event, event.inflictor, self:GetStackCount(), self.lifesteal_penalty_against_creeps, false)
	end
end
