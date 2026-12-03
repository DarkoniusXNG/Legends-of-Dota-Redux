LinkLuaModifier("modifier_item_greater_crit_lod_passive", "items/greater_crit.lua", LUA_MODIFIER_MOTION_NONE) -- hidden
LinkLuaModifier("modifier_item_greater_crit_lod_consumed", "items/greater_crit.lua", LUA_MODIFIER_MOTION_NONE) -- visible

item_greater_crit_consumable = item_greater_crit_consumable or class({})

function item_greater_crit_consumable:GetIntrinsicModifierName()
  return "modifier_item_greater_crit_lod_passive"
end

function item_greater_crit_consumable:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()

	-- Prevent Tempest Double abuse
	if caster:IsTempestDouble() or target:IsTempestDouble() then
		return
	end

	-- Stats for consumed item
	local dmg = self:GetSpecialValueFor("bonus_damage")
	local crit_chance = self:GetSpecialValueFor("crit_chance")
	local crit_dmg = self:GetSpecialValueFor("crit_multiplier")

	local table_to_send = {
		dmg = dmg,
		crit_chance = crit_chance,
		crit_dmg = crit_dmg,
	}

	if caster == target and not caster:HasModifier("modifier_item_greater_crit_lod_consumed") then
		caster:AddNewModifier(caster, self, "modifier_item_greater_crit_lod_consumed", table_to_send)
		caster:EmitSound("DOTA_Item.IronTalon.Activate")
		self:SpendCharge(0.1) -- Removes the item without errors or crashes, and the modifier loses the ability reference
	end
end

function item_greater_crit_consumable:CastFilterResultTarget(target)
	local caster = self:GetCaster()

	-- Check if its the caster thats targetted
	if caster ~= target then
		return UF_FAIL_CUSTOM
	end

	-- Check if already consumed
	if caster:HasModifier("modifier_item_greater_crit_lod_consumed") then
		return UF_FAIL_CUSTOM
	end

	return UF_SUCCESS
end

function item_greater_crit_consumable:GetCustomCastErrorTarget(target)
	local caster = self:GetCaster()

	if caster ~= target then
		return "#consumable_items_only_self"
	end

	if caster:HasModifier("modifier_item_greater_crit_lod_consumed") then
		return "#consumable_items_already_consumed"
	end
end

---------------------------------------------------------------------------------------------------

modifier_item_greater_crit_lod_passive = modifier_item_greater_crit_lod_passive or class({})

function modifier_item_greater_crit_lod_passive:IsHidden()
	return true
end

function modifier_item_greater_crit_lod_passive:IsDebuff()
	return false
end

function modifier_item_greater_crit_lod_passive:IsPurgable()
	return false
end

function modifier_item_greater_crit_lod_passive:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_greater_crit_lod_passive:OnCreated()
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		self.dmg = ability:GetSpecialValueFor("bonus_damage")
		self.crit_chance = ability:GetSpecialValueFor("crit_chance")
		self.crit_dmg = ability:GetSpecialValueFor("crit_multiplier")
	end
end

modifier_item_greater_crit_lod_passive.OnRefresh = modifier_item_greater_crit_lod_passive.OnCreated

function modifier_item_greater_crit_lod_passive:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
	}
end

function modifier_item_greater_crit_lod_passive:GetModifierPreAttack_BonusDamage()
	return self.dmg
end

-- "Does not work against wards, buildings, and allied units."
if IsServer() then -- RollPseudoRandomPercentage is server only
	function modifier_item_greater_crit_lod_passive:GetModifierPreAttack_CriticalStrike(keys)
		local parent = self:GetParent()
		local attacked_unit = keys.target
		if attacked_unit and not attacked_unit:IsNull() then
			if attacked_unit:IsBaseNPC() then
				if not attacked_unit:IsOther() and not attacked_unit:IsBuilding() and attacked_unit:GetTeamNumber() ~= parent:GetTeamNumber() then
					if RollPseudoRandomPercentage(self.crit_chance, DOTA_PSEUDO_RANDOM_ITEM_GREATERCRIT, parent) then
						self.crit_proc_lod = true
						return self.crit_dmg
					end
				end
			end
		end
	end

	function modifier_item_greater_crit_lod_passive:OnAttackLanded(event)
		local parent = self:GetParent()
		local ability = self:GetAbility()
		local target = event.target

		if parent ~= event.attacker then
			return
		end

		-- To prevent crashes:
		if not target or target:IsNull() then
			return
		end

		-- Check for existence of GetUnitName method to determine if target is a unit or an item (or rune)
		-- items don't have that method -> nil; if the target is an item, don't continue
		if target.GetUnitName == nil then
			return
		end

		-- Doesn't work when attacking allies
		if target:GetTeamNumber() == parent:GetTeamNumber() then
			return
		end

		-- Doesn't work when attacking wards or buildings
		if target:IsOther() or target:IsBuilding() then
			return
		end

		if not ability or ability:IsNull() then
			return
		end

		if self.crit_proc_lod then
			target:EmitSound("DOTA_Item.Daedelus.Crit")
			self.crit_proc_lod = false
		end
	end
end

---------------------------------------------------------------------------------------------------

modifier_item_greater_crit_lod_consumed = modifier_item_greater_crit_lod_consumed or class({})

function modifier_item_greater_crit_lod_consumed:IsHidden()
	return false
end

function modifier_item_greater_crit_lod_consumed:IsPurgable()
	return false
end

function modifier_item_greater_crit_lod_consumed:IsDebuff()
	return false
end

function modifier_item_greater_crit_lod_consumed:RemoveOnDeath()
	return false
end

function modifier_item_greater_crit_lod_consumed:GetTexture()
	return "item_greater_crit"
end

function modifier_item_greater_crit_lod_consumed:OnCreated(event)
	if IsServer() then
		self:SetStackCount(0 - event.dmg)
		self.crit_chance = event.crit_chance
		self.crit_dmg = event.crit_dmg
	end
end

function modifier_item_greater_crit_lod_consumed:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
		MODIFIER_PROPERTY_PREATTACK_CRITICALSTRIKE,
		MODIFIER_EVENT_ON_ATTACK_LANDED,
	}
end

function modifier_item_greater_crit_lod_consumed:GetModifierPreAttack_BonusDamage()
	return math.abs(self:GetStackCount())
end

if IsServer() then
	function modifier_item_greater_crit_lod_consumed:GetModifierPreAttack_CriticalStrike(keys)
		local parent = self:GetParent()
		local attacked_unit = keys.target
		if attacked_unit and not attacked_unit:IsNull() then
			if attacked_unit:IsBaseNPC() then
				if not attacked_unit:IsOther() and not attacked_unit:IsBuilding() and attacked_unit:GetTeamNumber() ~= parent:GetTeamNumber() then
					if RollPseudoRandomPercentage(self.crit_chance, DOTA_PSEUDO_RANDOM_ITEM_GREATERCRIT, parent) then
						self.crit_proc_lod = true
						return self.crit_dmg
					end
				end
			end
		end
	end

	function modifier_item_greater_crit_lod_consumed:OnAttackLanded(event)
		local parent = self:GetParent()

		if parent:HasModifier("modifier_item_greater_crit_lod_passive") then
			return
		end

		local target = event.target

		if parent ~= event.attacker then
			return
		end

		-- To prevent crashes:
		if not target or target:IsNull() then
			return
		end

		-- Check for existence of GetUnitName method to determine if target is a unit or an item (or rune)
		-- items don't have that method -> nil; if the target is an item, don't continue
		if target.GetUnitName == nil then
			return
		end

		-- Doesn't work when attacking allies
		if target:GetTeamNumber() == parent:GetTeamNumber() then
			return
		end

		-- Doesn't work when attacking wards or buildings
		if target:IsOther() or target:IsBuilding() then
			return
		end

		if self.crit_proc_lod then
			target:EmitSound("DOTA_Item.Daedelus.Crit")
			self.crit_proc_lod = false
		end
	end
end
