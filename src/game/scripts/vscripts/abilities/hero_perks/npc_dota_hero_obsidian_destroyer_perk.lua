--------------------------------------------------------------------------------------------------------
--    Hero: Outworld Destroyer
--    Perk: Outworld Destroyer heals for 3% of his max HP whenever he spends 300 mana.
--------------------------------------------------------------------------------------------------------
modifier_npc_dota_hero_obsidian_destroyer_perk = modifier_npc_dota_hero_obsidian_destroyer_perk or class({})
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_obsidian_destroyer_perk:IsPassive()
	return true
end

function modifier_npc_dota_hero_obsidian_destroyer_perk:IsHidden()
	return false
end

function modifier_npc_dota_hero_obsidian_destroyer_perk:IsPurgable()
	return false
end

function modifier_npc_dota_hero_obsidian_destroyer_perk:RemoveOnDeath()
	return false
end

function modifier_npc_dota_hero_obsidian_destroyer_perk:GetTexture()
	return "custom/npc_dota_hero_obsidian_destroyer_perk"
end

function modifier_npc_dota_hero_obsidian_destroyer_perk:OnCreated()
	self.mana_threshold = 300
	self.heal_percent = 3 * 0.01
	self.mana_lost = 0
	--self.mana_at_last_interval = self:GetParent():GetMaxMana() -- mana burn stuff cant be detected, and using OnIntervalThink and comparing mana values is not reliable because of Essence Aura
	--if IsServer() then
		--self:StartIntervalThink(0.03)
	--end
end

-- function modifier_npc_dota_hero_obsidian_destroyer_perk:OnIntervalThink()
	-- if IsServer() then
		-- local parent = self:GetParent()

		-- -- If full hp dont do anything
		-- if parent:GetHealth() == parent:GetMaxHealth() then
			-- return
		-- end

		-- if not parent:IsCommandRestricted() and not parent:IsFeared() and not (parent:IsMuted() and parent:IsSilenced()) and not parent:IsStunned() then
			-- return
		-- end

		-- local current_mana = parent:GetMana()

		-- if current_mana >= self.mana_at_last_interval then
			-- self.mana_at_last_interval = current_mana
			-- return
		-- end

		-- self.mana_lost = self.mana_lost + self.mana_at_last_interval - current_mana

		-- if self.mana_lost >= self.mana_threshold then
			-- -- Reset mana lost
			-- self.mana_lost = 0

			-- -- Heal
			-- local heal_amount = parent:GetMaxHealth() * self.heal_percent
			-- parent:Heal(heal_amount, ability)
			-- SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, parent, heal_amount, nil)
			-- local healParticle = ParticleManager:CreateParticle("particles/units/heroes/hero_bloodseeker/bloodseeker_bloodbath_heal.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
			-- ParticleManager:ReleaseParticleIndex(healParticle)
		-- end

		-- self.mana_at_last_interval = current_mana
	-- end
-- end

function modifier_npc_dota_hero_obsidian_destroyer_perk:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_SPENT_MANA,
	}
end

if IsServer() then
	function modifier_npc_dota_hero_obsidian_destroyer_perk:OnSpentMana(event)
		local mana_spender = event.unit
		local spent_mana = event.cost

		local parent = self:GetParent()
		if parent ~= mana_spender then
			return
		end

		-- If full hp dont do anything
		if parent:GetHealth() == parent:GetMaxHealth() then
			return
		end

		self.mana_lost = self.mana_lost + spent_mana

		if self.mana_lost >= self.mana_threshold then
			-- Reset mana lost
			self.mana_lost = 0

			-- Heal
			local heal_amount = parent:GetMaxHealth() * self.heal_percent
			parent:Heal(heal_amount, ability)
			SendOverheadEventMessage(nil, OVERHEAD_ALERT_HEAL, parent, heal_amount, nil)
			local healParticle = ParticleManager:CreateParticle("particles/units/heroes/hero_bloodseeker/bloodseeker_bloodbath_heal.vpcf", PATTACH_ABSORIGIN_FOLLOW, parent)
			ParticleManager:ReleaseParticleIndex(healParticle)
		end
	end
end
