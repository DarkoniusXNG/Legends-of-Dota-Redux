--------------------------------------------------------------------------------------------------------
--		Hero: Ursa
--		Perk: Ursa does 25% extra damage to neutrals, including Roshan. Ursa gains +40 Attack Damage for each Roshan or Tormentor death. Ursa needs to be a killer or within 400 radius of Roshan or Tormentor.
--------------------------------------------------------------------------------------------------------
modifier_npc_dota_hero_ursa_perk = modifier_npc_dota_hero_ursa_perk or class({})
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_ursa_perk:IsPassive()
	return true
end

function modifier_npc_dota_hero_ursa_perk:IsHidden()
	return false
end

function modifier_npc_dota_hero_ursa_perk:IsPurgable()
	return false
end

function modifier_npc_dota_hero_ursa_perk:RemoveOnDeath()
	return false
end

function modifier_npc_dota_hero_ursa_perk:GetTexture()
	return "custom/npc_dota_hero_ursa_perk"
end

function modifier_npc_dota_hero_ursa_perk:OnCreated()
	self.range = 400
	self.dmg_per_kill = 40
end

function modifier_npc_dota_hero_ursa_perk:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_TOTALDAMAGEOUTGOING_PERCENTAGE,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_EVENT_ON_DEATH,
	}
end

function modifier_npc_dota_hero_ursa_perk:GetModifierTotalDamageOutgoing_Percentage(keys)
	local target = keys.target
	if not target or target:IsNull() then
		return 0
	end
	if not target:IsBaseNPC() then
		return 0
	end
	if target:GetTeamNumber() == DOTA_TEAM_NEUTRALS then
		return 25
	end
	return 0
end

if IsServer() then
	function modifier_npc_dota_hero_ursa_perk:OnDeath(event)
		local parent = self:GetParent()
		local killer = event.attacker
		local dead = event.unit

		-- Doesn't work on illusions of Ursa
		if parent:IsIllusion() then
			return
		end

		-- Don't continue if the killer doesn't exist
		if not killer or killer:IsNull() then
			return
		end

		-- Check for existence of GetUnitName method to determine if dead unit isn't something weird (an item, rune etc.)
		if dead.GetUnitName == nil then
			return
		end

		-- Don't trigger on Ursa deaths and allied deaths
		if parent == dead or dead:GetTeamNumber() == parent:GetTeamNumber() then
			return
		end

		-- Stacks don't increase when killing a buildings, wards or illusions
		if dead:IsTower() or dead:IsBarracks() or dead:IsBuilding() or dead:IsOther() or dead:IsIllusion() then
			return
		end

		local parent_loc = parent:GetAbsOrigin()
		local dead_loc = dead:GetAbsOrigin()
		local parentToDeadVector = dead_loc - parent_loc
		local isDeadInRange = parentToDeadVector:Length2D() <= self.range

		if (isDeadInRange or killer == parent) and (dead:IsRoshanCustom() or dead:GetUnitName() == "npc_dota_miniboss") then
			self:IncrementStackCount()
		end
	end
end

function modifier_npc_dota_hero_ursa_perk:GetModifierPreAttack_BonusDamage()
	return self:GetStackCount() * self.dmg_per_kill
end
