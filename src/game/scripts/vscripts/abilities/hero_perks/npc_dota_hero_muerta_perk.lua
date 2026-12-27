--------------------------------------------------------------------------------------------------------
--		Hero: Muerta
--		Perk: +3 attack damage for each point in an Undead ability.
--------------------------------------------------------------------------------------------------------
modifier_npc_dota_hero_muerta_perk = modifier_npc_dota_hero_muerta_perk or class({})

function modifier_npc_dota_hero_muerta_perk:IsPassive()
	return true
end

function modifier_npc_dota_hero_muerta_perk:IsPurgable()
	return false
end

function modifier_npc_dota_hero_muerta_perk:IsHidden()
	return false
end

function modifier_npc_dota_hero_muerta_perk:RemoveOnDeath()
	return false
end

function modifier_npc_dota_hero_muerta_perk:GetTexture()
	return "muerta_pierce_the_veil" -- "custom/npc_dota_hero_muerta_perk"
end

function modifier_npc_dota_hero_muerta_perk:OnCreated()
	self.bonusPerLevel = 3
	if IsServer() then
		self:StartIntervalThink(0.1)
	end
end

function modifier_npc_dota_hero_muerta_perk:OnIntervalThink()
	if IsServer() then
		local caster = self:GetParent()
		local stacks = 0
		for i = 0, caster:GetAbilityCount() - 1 do
			local skill = caster:GetAbilityByIndex(i)
			if skill and skill:HasAbilityFlag("undead") then
				stacks = stacks + skill:GetLevel() * self.bonusPerLevel
			end
		end
		self:SetStackCount(stacks)
	end
end

function modifier_npc_dota_hero_muerta_perk:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
	}
end

function modifier_npc_dota_hero_muerta_perk:GetModifierPreAttack_BonusDamage()
	return self:GetStackCount()
end
