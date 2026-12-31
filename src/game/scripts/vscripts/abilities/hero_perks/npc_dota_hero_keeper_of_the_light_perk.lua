--------------------------------------------------------------------------------------------------------
--		Hero: KOTL
--		Perk: Kotl gains CDR and Cast Range for each level put in a Light ability
--------------------------------------------------------------------------------------------------------
modifier_npc_dota_hero_keeper_of_the_light_perk = modifier_npc_dota_hero_keeper_of_the_light_perk or class({})
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_keeper_of_the_light_perk:IsPassive()
	return true
end

function modifier_npc_dota_hero_keeper_of_the_light_perk:IsHidden()
	return false
end

function modifier_npc_dota_hero_keeper_of_the_light_perk:IsPurgable()
	return false
end

function modifier_npc_dota_hero_keeper_of_the_light_perk:RemoveOnDeath()
	return false
end

function modifier_npc_dota_hero_keeper_of_the_light_perk:GetTexture()
	return "custom/npc_dota_hero_keeper_of_the_light_perk"
end

function modifier_npc_dota_hero_keeper_of_the_light_perk:OnCreated()
	self.cast_range_per_stack = 30
	self.cdr_per_stack = 1
	if IsServer() then
		self:StartIntervalThink(0.1)
    end
end

function modifier_npc_dota_hero_keeper_of_the_light_perk:OnIntervalThink()
	if IsServer() then
		local caster = self:GetParent()
		local stacks = 0
		for i = 0, caster:GetAbilityCount() - 1 do
			local skill = caster:GetAbilityByIndex(i)
			if skill then
				if skill:HasAbilityFlag("light") then
					stacks = stacks + skill:GetLevel()
				end
			end
		end
		self:SetStackCount(stacks)
	end
end

function modifier_npc_dota_hero_keeper_of_the_light_perk:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_CAST_RANGE_BONUS_STACKING,
		MODIFIER_PROPERTY_COOLDOWN_PERCENTAGE,
	}
end

function modifier_npc_dota_hero_keeper_of_the_light_perk:GetModifierCastRangeBonusStacking()
	return self.cast_range_per_stack * self:GetStackCount()
end

function modifier_npc_dota_hero_keeper_of_the_light_perk:GetModifierPercentageCooldown()
	return self.cdr_per_stack * self:GetStackCount()
end
