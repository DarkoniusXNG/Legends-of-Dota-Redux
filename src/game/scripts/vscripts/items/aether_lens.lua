LinkLuaModifier("modifier_item_aether_lens_lod_passive", "items/aether_lens.lua", LUA_MODIFIER_MOTION_NONE) -- hidden
LinkLuaModifier("modifier_item_aether_lens_lod_consumed", "items/aether_lens.lua", LUA_MODIFIER_MOTION_NONE) -- visible

item_aether_lens_consumable = item_aether_lens_consumable or class({})

function item_aether_lens_consumable:GetIntrinsicModifierName()
	return "modifier_item_aether_lens_lod_passive"
end

function item_aether_lens_consumable:OnSpellStart()
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()

	-- Prevent Tempest Double abuse
	if caster:IsTempestDouble() or target:IsTempestDouble() then
		return
	end

	-- Stats for consumed item
    local mana = self:GetSpecialValueFor("bonus_mana")
    local cast_range = self:GetSpecialValueFor("cast_range_bonus")
    local mana_regen = self:GetSpecialValueFor("bonus_mana_regen")

	local table_to_send = {
		mana = mana,
		cast_range = cast_range,
		mana_regen = mana_regen,
	}

	if caster == target and not caster:HasModifier("modifier_item_aether_lens_lod_consumed") then
		caster:AddNewModifier(caster, self, "modifier_item_aether_lens_lod_consumed", table_to_send)
		caster:EmitSound("DOTA_Item.Cheese.Activate")
		self:SpendCharge(0.1) -- Removes the item without errors or crashes, and the modifier loses the ability reference
	end
end

function item_aether_lens_consumable:CastFilterResultTarget(target)
	local caster = self:GetCaster()

	-- Check if its the caster thats targetted
	if caster ~= target then
		return UF_FAIL_CUSTOM
	end

	-- Check if already consumed
	if caster:HasModifier("modifier_item_aether_lens_lod_consumed") then
		return UF_FAIL_CUSTOM
	end

	return UF_SUCCESS
end

function item_aether_lens_consumable:GetCustomCastErrorTarget(target)
	local caster = self:GetCaster()

	if caster ~= target then
		return "#consumable_items_only_self"
	end

	if caster:HasModifier("modifier_item_aether_lens_lod_consumed") then
		return "#consumable_items_already_consumed"
	end
end

---------------------------------------------------------------------------------------------------

modifier_item_aether_lens_lod_passive = modifier_item_aether_lens_lod_passive or class({})

function modifier_item_aether_lens_lod_passive:IsHidden()
	return true
end

function modifier_item_aether_lens_lod_passive:IsDebuff()
	return false
end

function modifier_item_aether_lens_lod_passive:IsPurgable()
	return false
end

function modifier_item_aether_lens_lod_passive:GetAttributes()
	return MODIFIER_ATTRIBUTE_MULTIPLE
end

function modifier_item_aether_lens_lod_passive:IsFirstItemInInventory()
	local parent = self:GetParent()
	local ability = self:GetAbility()

	if parent:IsNull() or ability:IsNull() then
		return false
	end

	if not IsServer() then
		print("IsFirstItemInInventory will not return the correct result on the client!")
		return
	end

	return parent:FindAllModifiersByName(self:GetName())[1] == self
end

function modifier_item_aether_lens_lod_passive:OnCreated()
	self:OnRefresh()
	if IsServer() then
		self:StartIntervalThink(0.1)
	end
end

function modifier_item_aether_lens_lod_passive:OnRefresh()
	local ability = self:GetAbility()
	if ability and not ability:IsNull() then
		self.mana = ability:GetSpecialValueFor("bonus_mana")
		self.cast_range = ability:GetSpecialValueFor("cast_range_bonus")
		self.mana_regen = ability:GetSpecialValueFor("bonus_mana_regen")
	end

	if IsServer() then
		self:OnIntervalThink()
	end
end

function modifier_item_aether_lens_lod_passive:OnIntervalThink()
	if self:IsFirstItemInInventory() then
		self:SetStackCount(2)
	else
		self:SetStackCount(1)
	end
end

function modifier_item_aether_lens_lod_passive:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MANA_BONUS,
		MODIFIER_PROPERTY_CAST_RANGE_BONUS_STACKING,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
	}
end

function modifier_item_aether_lens_lod_passive:GetModifierManaBonus()
	return self.mana
end

function modifier_item_aether_lens_lod_passive:GetModifierCastRangeBonusStacking()
	-- Prevent cast range stacking when having multiple Aether Lenses (TODO: fix stacking with Dagon)
	if self:GetStackCount() ~= 2 then
		return 0
	end
	return self.cast_range
end

function modifier_item_aether_lens_lod_passive:GetModifierConstantManaRegen()
  return self.mana_regen
end

---------------------------------------------------------------------------------------------------

modifier_item_aether_lens_lod_consumed = modifier_item_aether_lens_lod_consumed or class({})

function modifier_item_aether_lens_lod_consumed:IsHidden()
	return false
end

function modifier_item_aether_lens_lod_consumed:IsPurgable()
	return false
end

function modifier_item_aether_lens_lod_consumed:IsDebuff()
	return false
end

function modifier_item_aether_lens_lod_consumed:RemoveOnDeath()
	return false
end

function modifier_item_aether_lens_lod_consumed:GetTexture()
	return "item_aether_lens"
end

function modifier_item_aether_lens_lod_consumed:OnCreated(event)
	if IsServer() then
		self.mana = event.mana
		self.cast_range = event.cast_range
		self.mana_regen = event.mana_regen
		-- Needs transmitters
		self:SetHasCustomTransmitterData(true)
	end
end

function modifier_item_aether_lens_lod_consumed:OnRefresh(event)
	if IsServer() then
		self.mana = self.mana or event.mana
		self.cast_range = self.cast_range or event.cast_range
		self.mana_regen = self.mana_regen or event.mana_regen
		-- Needs transmitters
		self:SendBuffRefreshToClients()
	end
end

-- server-only function that is called whenever SetHasCustomTransmitterData(true) or SendBuffRefreshToClients() is called
function modifier_item_aether_lens_lod_consumed:AddCustomTransmitterData()
	return {
		mana = self.mana,
		cast_range = self.cast_range,
		mana_regen = self.mana_regen,
	}
end

-- client-only function that is called with the table returned by AddCustomTransmitterData()
function modifier_item_aether_lens_lod_consumed:HandleCustomTransmitterData(data)
	self.mana = data.mana
	self.cast_range = data.cast_range
	self.mana_regen = data.mana_regen
end

function modifier_item_aether_lens_lod_consumed:DeclareFunctions()
	return {
		MODIFIER_PROPERTY_MANA_BONUS,
		MODIFIER_PROPERTY_CAST_RANGE_BONUS_STACKING,
		MODIFIER_PROPERTY_MANA_REGEN_CONSTANT,
	}
end

function modifier_item_aether_lens_lod_consumed:GetModifierManaBonus()
	return self.mana
end

function modifier_item_aether_lens_lod_consumed:GetModifierCastRangeBonusStacking()
	-- Prevent Consumed Aether Lens cast range stacking with Aether Lenses in the inventory (TODO: fix stacking with Dagon)
	if self:GetParent():HasModifier("modifier_item_aether_lens_lod_passive") then
		return 0
	end
	return self.cast_range
end

function modifier_item_aether_lens_lod_consumed:GetModifierConstantManaRegen()
  return self.mana_regen
end
