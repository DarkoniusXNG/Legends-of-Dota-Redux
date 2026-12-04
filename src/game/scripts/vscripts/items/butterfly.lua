LinkLuaModifier("modifier_item_butterfly_lod_passive", "items/butterfly.lua", LUA_MODIFIER_MOTION_NONE) -- hidden
LinkLuaModifier("modifier_item_butterfly_lod_consumed", "items/butterfly.lua", LUA_MODIFIER_MOTION_NONE) -- visible

item_butterfly_consumable = item_butterfly_consumable or class({})

function item_butterfly_consumable:GetIntrinsicModifierName()
	return "modifier_item_butterfly_lod_passive"
end

function item_butterfly_consumable:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()

	-- Prevent Tempest Double abuse
	if caster:IsTempestDouble() or target:IsTempestDouble() then
		return
	end

	-- Stats for consumed item
	local agi = self:GetSpecialValueFor("bonus_agility")
    local evasion = self:GetSpecialValueFor("bonus_evasion")
    local attack_speed = self:GetSpecialValueFor("bonus_attack_speed")
    local dmg = self:GetSpecialValueFor("bonus_damage")

	local table_to_send = {
		agi = agi,
		evasion = evasion,
		attack_speed = attack_speed,
		dmg = dmg,
	}

	if caster == target and not caster:HasModifier("modifier_item_butterfly_lod_consumed") then
		caster:AddNewModifier(caster, self, "modifier_item_butterfly_lod_consumed", table_to_send)
		caster:EmitSound("DOTA_Item.Butterfly")
		self:SpendCharge(0.1) -- Removes the item without errors or crashes, and the modifier loses the ability reference
	end
end

function item_butterfly_consumable:CastFilterResultTarget(target)
	local caster = self:GetCaster()

	-- Check if its the caster thats targetted
	if caster ~= target then
		return UF_FAIL_CUSTOM
	end

	-- Check if already consumed
	if caster:HasModifier("modifier_item_butterfly_lod_consumed") then
		return UF_FAIL_CUSTOM
	end

	return UF_SUCCESS
end

function item_butterfly_consumable:GetCustomCastErrorTarget(target)
	local caster = self:GetCaster()

	if caster ~= target then
		return "#consumable_items_only_self"
	end

	if caster:HasModifier("modifier_item_butterfly_lod_consumed") then
		return "#consumable_items_already_consumed"
	end
end

---------------------------------------------------------------------------------------------------

modifier_item_butterfly_lod_passive = modifier_item_butterfly_lod_passive or class({})

function modifier_item_butterfly_lod_passive:IsHidden()
	return true
end

function modifier_item_butterfly_lod_passive:IsDebuff()
	return false
end

function modifier_item_butterfly_lod_passive:IsPurgable()
	return false
end

function modifier_item_butterfly_lod_passive:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_butterfly_lod_passive:OnCreated()
	self:OnRefresh()
end

function modifier_item_butterfly_lod_passive:OnRefresh()
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		self.agi = ability:GetSpecialValueFor("bonus_agility")
		self.evasion = ability:GetSpecialValueFor("bonus_evasion")
		self.attack_speed = ability:GetSpecialValueFor("bonus_attack_speed")
		self.dmg = ability:GetSpecialValueFor("bonus_damage")
	end
end

function modifier_item_butterfly_lod_passive:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_EVASION_CONSTANT,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
	}
end

function modifier_item_butterfly_lod_passive:GetModifierBonusStats_Agility()
	return self.agi
end

function modifier_item_butterfly_lod_passive:GetModifierAttackSpeedBonus_Constant()
	return self.attack_speed
end

function modifier_item_butterfly_lod_passive:GetModifierEvasion_Constant()
	return self.evasion
end

function modifier_item_butterfly_lod_passive:GetModifierPreAttack_BonusDamage()
	return self.dmg
end

---------------------------------------------------------------------------------------------------

modifier_item_butterfly_lod_consumed = modifier_item_butterfly_lod_consumed or class({})

function modifier_item_butterfly_lod_consumed:IsHidden()
	return false
end

function modifier_item_butterfly_lod_consumed:IsPurgable()
	return false
end

function modifier_item_butterfly_lod_consumed:IsDebuff()
	return false
end

function modifier_item_butterfly_lod_consumed:RemoveOnDeath()
	return false
end

function modifier_item_butterfly_lod_consumed:GetTexture()
	return "item_butterfly"
end

function modifier_item_butterfly_lod_consumed:OnCreated(event)
	if IsServer() then
		self.agi = event.agi
		self.evasion = event.evasion
		self.attack_speed = event.attack_speed
		self.dmg = event.dmg
		-- Needs transmitters
		self:SetHasCustomTransmitterData(true)
	end
end

function modifier_item_butterfly_lod_consumed:OnRefresh(event)
	if IsServer() then
		self.agi = self.agi or event.agi
		self.evasion = self.evasion or event.evasion
		self.attack_speed = self.attack_speed or event.attack_speed
		self.dmg = self.dmg or event.dmg
		-- Needs transmitters
		self:SendBuffRefreshToClients()
	end
end

-- server-only function that is called whenever SetHasCustomTransmitterData(true) or SendBuffRefreshToClients() is called
function modifier_item_butterfly_lod_consumed:AddCustomTransmitterData()
	return {
		agi = self.agi,
		evasion = self.evasion,
		attack_speed = self.attack_speed,
		dmg = self.dmg,
	}
end

-- client-only function that is called with the table returned by AddCustomTransmitterData()
function modifier_item_butterfly_lod_consumed:HandleCustomTransmitterData(data)
	self.agi = data.agi
	self.evasion = data.evasion
	self.attack_speed = data.attack_speed
	self.dmg = data.dmg
end

function modifier_item_butterfly_lod_consumed:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_STATS_AGILITY_BONUS,
		MODIFIER_PROPERTY_ATTACKSPEED_BONUS_CONSTANT,
		MODIFIER_PROPERTY_EVASION_CONSTANT,
		MODIFIER_PROPERTY_PREATTACK_BONUS_DAMAGE,
	}
end

function modifier_item_butterfly_lod_consumed:GetModifierBonusStats_Agility()
	return self.agi
end

function modifier_item_butterfly_lod_consumed:GetModifierAttackSpeedBonus_Constant()
	return self.attack_speed
end

function modifier_item_butterfly_lod_consumed:GetModifierEvasion_Constant()
	return self.evasion
end

function modifier_item_butterfly_lod_consumed:GetModifierPreAttack_BonusDamage()
	return self.dmg
end
