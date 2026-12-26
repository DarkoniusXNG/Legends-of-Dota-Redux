--------------------------------------------------------------------------------------------------------
--		Hero: Faceless Void
--		Perk: Faceless Void's debuffs slow move speed, attack speed, cast speed, turn speed and health restoration
--------------------------------------------------------------------------------------------------------
modifier_npc_dota_hero_faceless_void_perk = modifier_npc_dota_hero_faceless_void_perk or class({})
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_faceless_void_perk:IsPassive()
	return true
end

function modifier_npc_dota_hero_faceless_void_perk:IsHidden()
	return false
end
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_faceless_void_perk:IsPurgable()
	return false
end
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_faceless_void_perk:RemoveOnDeath()
	return false
end
--------------------------------------------------------------------------------------------------------
function modifier_npc_dota_hero_faceless_void_perk:GetTexture()
	return "custom/npc_dota_hero_faceless_void_perk"
end

--------------------------------------------------------------------------------------------------------
LinkLuaModifier("modifier_npc_dota_hero_faceless_void_time_debuff", "abilities/hero_perks/npc_dota_hero_faceless_void_perk.lua", LUA_MODIFIER_MOTION_NONE)

modifier_npc_dota_hero_faceless_void_time_debuff = modifier_npc_dota_hero_faceless_void_time_debuff or class({})

function modifier_npc_dota_hero_faceless_void_time_debuff:IsHidden()
	return true -- cleaner if MODIFIER_ATTRIBUTE_MULTIPLE is a thing
end

function modifier_npc_dota_hero_faceless_void_time_debuff:IsDebuff()
	return true
end

function modifier_npc_dota_hero_faceless_void_time_debuff:IsPurgable()
	return false -- we remove this modifier when linked debuff is removed
end

function modifier_npc_dota_hero_faceless_void_time_debuff:RemoveOnDeath()
	return true -- we remove this modifier on death for sure
end

function modifier_npc_dota_hero_faceless_void_time_debuff:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE -- stacks with itself
end

-- not needed because it's hidden
--function modifier_npc_dota_hero_faceless_void_time_debuff:GetTexture()
	--return "custom/npc_dota_hero_faceless_void_perk" 
--end

function modifier_npc_dota_hero_faceless_void_time_debuff:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MOVESPEED_BONUS_PERCENTAGE,
		MODIFIER_PROPERTY_ATTACKSPEED_PERCENTAGE,
		MODIFIER_PROPERTY_CASTTIME_PERCENTAGE,
		MODIFIER_PROPERTY_TURN_RATE_PERCENTAGE,
		MODIFIER_PROPERTY_RESTORATION_AMPLIFICATION,
	}
end

function modifier_npc_dota_hero_faceless_void_time_debuff:OnCreated(event)
	self.slow = 3 -- dont forget to change OnTooltip in the counter modifier
	if IsServer() then
		self.linkedmod = event.linkedmod
		self:StartIntervalThink(0.1)
	end
end

function modifier_npc_dota_hero_faceless_void_time_debuff:OnIntervalThink()
	local parent = self:GetParent()
	if not parent or parent:IsNull() then
		self:StartIntervalThink(-1)
		self:Destroy()
		return
	end

	-- Remove this debuff if parent is not affected by linked debuff anymore
	if not self.linkedmod or not parent:HasModifier(self.linkedmod) then
		self:StartIntervalThink(-1)
		self:Destroy()
		return
	end
end

function modifier_npc_dota_hero_faceless_void_time_debuff:GetModifierMoveSpeedBonus_Percentage()
	return 0 - math.abs(self.slow)
end

function modifier_npc_dota_hero_faceless_void_time_debuff:GetModifierAttackSpeedPercentage()
	return 0 - math.abs(self.slow)
end

function modifier_npc_dota_hero_faceless_void_time_debuff:GetModifierPercentageCasttime()
	return 0 - math.abs(self.slow)
end

function modifier_npc_dota_hero_faceless_void_time_debuff:GetModifierTurnRate_Percentage()
	return 0 - math.abs(self.slow)
end

function modifier_npc_dota_hero_faceless_void_time_debuff:GetModifierPropertyRestorationAmplification()
	return 0 - math.abs(self.slow)
end

--------------------------------------------------------------------------------------------------------
LinkLuaModifier("modifier_npc_dota_hero_faceless_void_time_debuff_counter", "abilities/hero_perks/npc_dota_hero_faceless_void_perk.lua", LUA_MODIFIER_MOTION_NONE)

modifier_npc_dota_hero_faceless_void_time_debuff_counter = modifier_npc_dota_hero_faceless_void_time_debuff_counter or class({})

function modifier_npc_dota_hero_faceless_void_time_debuff_counter:IsHidden()
	return false
end

function modifier_npc_dota_hero_faceless_void_time_debuff_counter:IsDebuff()
	return true
end

function modifier_npc_dota_hero_faceless_void_time_debuff_counter:IsPurgable()
	return false
end

function modifier_npc_dota_hero_faceless_void_time_debuff_counter:RemoveOnDeath()
	return true
end

function modifier_npc_dota_hero_faceless_void_time_debuff_counter:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_TOOLTIP,
	}
end

function modifier_npc_dota_hero_faceless_void_time_debuff_counter:OnCreated()
	if IsServer() then
		self:StartIntervalThink(0.1)
	end
end

function modifier_npc_dota_hero_faceless_void_time_debuff_counter:OnIntervalThink()
	local parent = self:GetParent()
	if not parent or parent:IsNull() then
		self:StartIntervalThink(-1)
		self:Destroy()
		return
	end

	-- Find all modifier_npc_dota_hero_faceless_void_time_debuff debuffs applied by all Faceless Voids
	local mods = parent:FindAllModifiersByName("modifier_npc_dota_hero_faceless_void_time_debuff")
	local number_of_mods = #mods
	if number_of_mods == 0 then
		self:StartIntervalThink(-1)
		self:Destroy()
		return
	end

	self:SetStackCount(number_of_mods)
end

function modifier_npc_dota_hero_faceless_void_time_debuff_counter:OnTooltip()
	return self:GetStackCount() * 3
end

function modifier_npc_dota_hero_faceless_void_time_debuff_counter:GetTexture()
	return "custom/npc_dota_hero_faceless_void_perk"
end

--------------------------------------------------------------------------------------------------------
-- Does not trigger on re-apply / refresh!
function perkFacelessVoid(filterTable)
	local parent_index = filterTable["entindex_parent_const"]
	local caster_index = filterTable["entindex_caster_const"]
	local ability_index = filterTable["entindex_ability_const"]
	local modifier_name = filterTable["name_const"]
	if not parent_index or not caster_index or not ability_index then
		return
	end
	local parent = EntIndexToHScript( parent_index )
	local caster = EntIndexToHScript( caster_index )
	if parent:GetTeamNumber() == caster:GetTeamNumber() then return end
	local ability = EntIndexToHScript( ability_index )
	if ability then
		if caster:HasModifier("modifier_npc_dota_hero_faceless_void_perk") and not ability:IsItem() and modifier_name ~= "modifier_npc_dota_hero_faceless_void_time_debuff" and modifier_name ~= "modifier_npc_dota_hero_faceless_void_time_debuff_counter" then
			--local modifierDuration = filterTable["duration"]
			--if modifierDuration == -1 then
				--modifierDuration = 3
			--end
			-- we dont use duration so auras can work too
			parent:AddNewModifier(caster, nil, "modifier_npc_dota_hero_faceless_void_time_debuff", {linkedmod = modifier_name})
			-- Apply the counter for the UI
			if not parent:HasModifier("modifier_npc_dota_hero_faceless_void_time_debuff_counter") then
				parent:AddNewModifier(caster, nil, "modifier_npc_dota_hero_faceless_void_time_debuff_counter", {})
			end
		end
	end
end
