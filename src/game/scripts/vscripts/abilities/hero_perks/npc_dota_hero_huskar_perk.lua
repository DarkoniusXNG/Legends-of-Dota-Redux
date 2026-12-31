--------------------------------------------------------------------------------------------------------
--		Hero: Huskar
--		Perk: Bonus damage with Self Damaging spells + Huskar gains Magic Resist and HP Regen for each level put in Active non-self damaging abilities
--------------------------------------------------------------------------------------------------------
modifier_npc_dota_hero_huskar_perk = modifier_npc_dota_hero_huskar_perk or class({})
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_huskar_perk:IsPassive()
	return true
end

function modifier_npc_dota_hero_huskar_perk:IsHidden()
	return false
end

function modifier_npc_dota_hero_huskar_perk:IsPurgable()
	return false
end

function modifier_npc_dota_hero_huskar_perk:RemoveOnDeath()
	return false
end

function modifier_npc_dota_hero_huskar_perk:GetTexture()
	return "custom/npc_dota_hero_huskar_perk"
end

function modifier_npc_dota_hero_huskar_perk:OnCreated()
	self.magic_resist_per_stack = 1
	self.hp_regen_per_stack = 1
	self.bonus_damage_with_self_dmg_abilities = 20
	if IsServer() then
		self:StartIntervalThink(0.1)
	end
end

function modifier_npc_dota_hero_huskar_perk:OnIntervalThink()
	if IsServer() then
		local caster = self:GetParent()
		local stacks = 0
		for i = 0, caster:GetAbilityCount() - 1 do
			local skill = caster:GetAbilityByIndex(i)
			if skill then
				if not skill:HasAbilityFlag("self_damage") and not skill:IsPassive() then
					stacks = stacks + skill:GetLevel()
				end
			end
		end
		self:SetStackCount(stacks)
	end
end

function modifier_npc_dota_hero_huskar_perk:DeclareFunctions()
    return {
        MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_MAGICAL_RESISTANCE_BONUS,
		MODIFIER_PROPERTY_HEALTH_REGEN_CONSTANT,
    }
end

if IsServer() then
	function modifier_npc_dota_hero_huskar_perk:GetModifierTotalDamageOutgoing_Percentage(keys)
		local ability = keys.inflictor
		if not ability or ability:IsNull() then
			return 0
		end
		if ability:HasAbilityFlag("self_damage") and keys.target ~= self:GetParent() then
			return self.bonus_damage_with_self_dmg_abilities
		end
		return 0
	end
end

function modifier_npc_dota_hero_huskar_perk:GetModifierMagicalResistanceBonus()
	return self:GetStackCount() * self.magic_resist_per_stack
end

function modifier_npc_dota_hero_huskar_perk:GetModifierConstantHealthRegen()
	return self:GetStackCount() * self.hp_regen_per_stack
end
