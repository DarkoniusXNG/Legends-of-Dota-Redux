--------------------------------------------------------------------------------------------------------
--		Hero: Axe
--		Perk: Axe gains 0.1 Armor for each enemy creep kill and for each enemy creep death within 250 radius. Killing a hero with Culling Blade reduces the remaining cooldown of non-ultimate abilities by 50%.
--------------------------------------------------------------------------------------------------------
modifier_npc_dota_hero_axe_perk = modifier_npc_dota_hero_axe_perk or class({})
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_axe_perk:IsPassive()
	return true
end

function modifier_npc_dota_hero_axe_perk:IsHidden()
	return false
end

function modifier_npc_dota_hero_axe_perk:IsPurgable()
	return false
end

function modifier_npc_dota_hero_axe_perk:RemoveOnDeath()
	return false
end

function modifier_npc_dota_hero_axe_perk:GetTexture()
	return "custom/npc_dota_hero_axe_perk"
end

function modifier_npc_dota_hero_axe_perk:OnCreated()
	self.range = 250
	self.armor_per_stack = 0.1
	self.cdr_for_culling_blade_kill = 50
end

function modifier_npc_dota_hero_axe_perk:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PHYSICAL_ARMOR_BONUS,
		MODIFIER_EVENT_ON_DEATH,
	}
end

function modifier_npc_dota_hero_axe_perk:GetModifierPhysicalArmorBonus()
	if self.armor_per_stack then
		return self:GetStackCount() * self.armor_per_stack
	end

	return 0
end

if IsServer() then
	function modifier_npc_dota_hero_axe_perk:OnDeath(event)
		local parent = self:GetParent()
		local killer = event.attacker
		local dead = event.unit
		local killing_ability = event.inflictor

		-- Doesn't work on illusions of Axe or when Axe is dead
		if parent:IsIllusion() or not parent:IsAlive() then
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

		-- Don't trigger on Axe deaths and allied deaths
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

		if (isDeadInRange or killer == parent) and not dead:IsHero() then
			self:IncrementStackCount()
		end

		if not killing_ability or killing_ability:IsNull() then
			return
		end

		local name = killing_ability:GetAbilityName()
		if name == "axe_culling_blade" and dead:IsRealHero() then
			for i = 0, parent:GetAbilityCount() - 1 do
				local ab = parent:GetAbilityByIndex(i)
				if ab and not ab:IsNull() then
					if not ab:IsUltimateCustom() and not IsTalentCustom(ab) and not ab:IsCooldownReady() then
						local cooldown = ab:GetCooldownTimeRemaining()
						local cooldown_decrease = cooldown * self.cdr_for_culling_blade_kill * 0.01
						local new_cooldown = cooldown - cooldown_decrease
						if new_cooldown > 0.1 then
							ab:EndCooldown()
							ab:StartCooldown(new_cooldown)
						end
					end
				end
			end
		end
	end
end
