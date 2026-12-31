--------------------------------------------------------------------------------------------------------
--		Hero: Rubick
--		Perk: Rubick gains Magic Resistance and Mana Cost Reduction for each level put in an Active ability.
--            Also when Rubick damages an enemy with an ability, that enemy will take extra damage from that ability if they also have that same ability.
--------------------------------------------------------------------------------------------------------
modifier_npc_dota_hero_rubick_perk = modifier_npc_dota_hero_rubick_perk or class({})
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_rubick_perk:IsPassive()
	return true
end

function modifier_npc_dota_hero_rubick_perk:IsHidden()
	return false
end

function modifier_npc_dota_hero_rubick_perk:IsPurgable()
	return false
end

function modifier_npc_dota_hero_rubick_perk:RemoveOnDeath()
	return false
end

function modifier_npc_dota_hero_rubick_perk:GetTexture()
	return "custom/npc_dota_hero_rubick_perk"
end

function modifier_npc_dota_hero_rubick_perk:OnCreated()
	self.magic_resist_per_stack = 1
	self.mana_cost_reduction_per_stack = 1
	self.bonus_damage_with_shared_abilities = 20
	if IsServer() then
		self:StartIntervalThink(0.1)
	end
end

function modifier_npc_dota_hero_rubick_perk:OnIntervalThink()
	if IsServer() then
		local caster = self:GetParent()
		local stacks = 0
		for i = 0, caster:GetAbilityCount() - 1 do
			local skill = caster:GetAbilityByIndex(i)
			if skill then
				if not skill:IsPassive() then
					stacks = stacks + skill:GetLevel()
				end
			end
		end
		self:SetStackCount(stacks)
	end
end

function modifier_npc_dota_hero_rubick_perk:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_PROPERTY_MANACOST_PERCENTAGE_STACKING,
    }
end

function modifier_npc_dota_hero_rubick_perk:GetModifierTotalDamageOutgoing_Percentage(keys)
	local ability = keys.inflictor
	if not ability or ability:IsNull() then
		return 0
	end
	local target = keys.target
	if not target or target:IsNull() then
		return 0
	end
	if not target:IsBaseNPC() then
		return 0
	end
	local name = ability:GetAbilityName()
	if target:FindAbilityByName(name) then
		return self.bonus_damage_with_shared_abilities
	end
	return 0
end

function modifier_npc_dota_hero_rubick_perk:GetModifierMagicalResistanceBonus()
	return self:GetStackCount() * self.magic_resist_per_stack
end

function modifier_npc_dota_hero_rubick_perk:GetModifierPercentageManacostStacking()
	return self:GetStackCount() * self.mana_cost_reduction_per_stack
end
