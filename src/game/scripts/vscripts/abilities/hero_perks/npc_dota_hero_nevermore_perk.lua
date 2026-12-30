--------------------------------------------------------------------------------------------------------
--      Hero: Shadow Fiend
--      Perk: Shadow Fiend gains Spell amp and Lifesteal for each level put in a Demonic ability and for each Necromastery soul.
--------------------------------------------------------------------------------------------------------
modifier_npc_dota_hero_nevermore_perk = modifier_npc_dota_hero_nevermore_perk or class({})
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_nevermore_perk:IsPassive()
    return true
end

function modifier_npc_dota_hero_nevermore_perk:IsHidden()
    return false
end

function modifier_npc_dota_hero_nevermore_perk:IsPurgable()
	return false
end

function modifier_npc_dota_hero_nevermore_perk:RemoveOnDeath()
    return false
end

function modifier_npc_dota_hero_nevermore_perk:GetTexture()
	return "custom/npc_dota_hero_nevermore_perk"
end

function modifier_npc_dota_hero_nevermore_perk:OnCreated()
	self.spell_amp_per_stack = 0.6
	self.lifesteal_per_stack = 0.6
	self.lifesteal_penalty_against_creeps = 40
	if IsServer() then
		self:StartIntervalThink(0.1)
	end
end

function modifier_npc_dota_hero_nevermore_perk:OnIntervalThink()
	if IsServer() then
		local caster = self:GetParent()
		local stacks = 0
		for i = 0, caster:GetAbilityCount() - 1 do
			local skill = caster:GetAbilityByIndex(i)
			if skill then
				if skill:HasAbilityFlag("demon") then
					stacks = stacks + skill:GetLevel()
				end
			end
		end
		local necromastery_mod = caster:FindModifierByName("modifier_nevermore_necromastery")
		if necromastery_mod then
			stacks = stacks + necromastery_mod:GetStackCount()
		end
		self:SetStackCount(stacks)
	end
end

function modifier_npc_dota_hero_nevermore_perk:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_SPELL_AMPLIFY_PERCENTAGE,
		MODIFIER_EVENT_ON_TAKEDAMAGE,
	}
end

function modifier_npc_dota_hero_nevermore_perk:GetModifierSpellAmplify_Percentage()
	return self:GetStackCount() * self.spell_amp_per_stack
end

if IsServer() then
	function modifier_npc_dota_hero_nevermore_perk:OnTakeDamage(event)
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

		-- Normal lifesteal should not work for spells (and magical attacks)
		if event.damage_category ~= DOTA_DAMAGE_CATEGORY_ATTACK then
			return
		end

		NormalLifestealCustom(event, event.inflictor, self:GetStackCount() * self.lifesteal_per_stack, self.lifesteal_penalty_against_creeps, false)
	end
end
