--------------------------------------------------------------------------------------------------------
--		Hero: Underlord
--		Perk: Underlord gains Strength and bonus Area of Effect for each level put in a Demonic ability.
--------------------------------------------------------------------------------------------------------
modifier_npc_dota_hero_abyssal_underlord_perk = modifier_npc_dota_hero_abyssal_underlord_perk or class({})
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_abyssal_underlord_perk:IsPassive()
	return true
end

function modifier_npc_dota_hero_abyssal_underlord_perk:IsHidden()
	return false
end

function modifier_npc_dota_hero_abyssal_underlord_perk:IsPurgable()
	return false
end

function modifier_npc_dota_hero_abyssal_underlord_perk:RemoveOnDeath()
	return false
end

function modifier_npc_dota_hero_abyssal_underlord_perk:GetTexture()
	return "custom/npc_dota_hero_abyssal_underlord_perk"
end

function modifier_npc_dota_hero_abyssal_underlord_perk:OnCreated()
	self.str_per_stack = 3
	self.aoe_per_stack = 5
	if IsServer() then
		self:StartIntervalThink(0.1)
	end
end

function modifier_npc_dota_hero_abyssal_underlord_perk:OnIntervalThink()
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
		self:SetStackCount(stacks)
	end
end

function modifier_npc_dota_hero_abyssal_underlord_perk:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_STRENGTH_BONUS,
		MODIFIER_PROPERTY_AOE_BONUS_CONSTANT_STACKING,
	}
end

function modifier_npc_dota_hero_abyssal_underlord_perk:GetModifierBonusStats_Strength()
	return self:GetStackCount() * self.str_per_stack
end

function modifier_npc_dota_hero_abyssal_underlord_perk:GetModifierAoEBonusConstantStacking()
	return self:GetStackCount() * self.aoe_per_stack
end
