--------------------------------------------------------------------------------------------------------
--		Hero: Bounty Hunter
--		Perk: Bounty Hunter gains Cast Range and Attack Damage for every 600 gold he adds to his networth.
--------------------------------------------------------------------------------------------------------
modifier_npc_dota_hero_bounty_hunter_perk = modifier_npc_dota_hero_bounty_hunter_perk or class({})
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_bounty_hunter_perk:IsPassive()
	return true
end

function modifier_npc_dota_hero_bounty_hunter_perk:IsHidden()
	return false
end

function modifier_npc_dota_hero_bounty_hunter_perk:IsPurgable()
	return false
end

function modifier_npc_dota_hero_bounty_hunter_perk:RemoveOnDeath()
	return false
end

function modifier_npc_dota_hero_bounty_hunter_perk:GetTexture()
	return "custom/npc_dota_hero_bounty_hunter_perk"
end

function modifier_npc_dota_hero_bounty_hunter_perk:OnCreated()
	self.cast_range_per_stack = 10
	self.attack_dmg_per_stack = 3
	self.gold_threshold = 600
	if IsServer() then
		self:StartIntervalThink(0.1)
	end
end

function modifier_npc_dota_hero_bounty_hunter_perk:OnIntervalThink()
	if IsServer() then
		local caster = self:GetParent()
		local stacks = math.floor(caster:GetNetworthCustom() / self.gold_threshold)

		self:SetStackCount(stacks)
	end
end

function modifier_npc_dota_hero_bounty_hunter_perk:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_CAST_RANGE_BONUS_STACKING,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
	}
end

function modifier_npc_dota_hero_bounty_hunter_perk:GetModifierCastRangeBonusStacking()
	return self.cast_range_per_stack * self:GetStackCount()
end

function modifier_npc_dota_hero_bounty_hunter_perk:GetModifierPreAttack_BonusDamage()
	return self.attack_dmg_per_stack * self:GetStackCount()
end
