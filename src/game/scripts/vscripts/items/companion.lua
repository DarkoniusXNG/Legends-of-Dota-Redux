LinkLuaModifier("modifier_companion_reincarnation", "items/companion.lua", LUA_MODIFIER_MOTION_NONE)

item_companion_consumable = class({}) -- Extra Life

function SecondLife( OnDeathKeys )
	local unit = OnDeathKeys.unit

	-- Refresh health and mana
	unit:SetHealth(unit:GetMaxHealth())
	unit:SetMana(unit:GetMaxMana())

	-- Refresh abilities
	for i = 0, unit:GetAbilityCount() - 1 do
		local ab = unit:GetAbilityByIndex(i)
		if ab and IsValidEntity(ab) then
			if ab.EndCooldown then
				ab:EndCooldown()
			end
		end
	end

	-- Refresh items (only active slots so not backpack or stash)
	local max_slot = DOTA_ITEM_SLOT_6
	if unit:HasModifier("modifier_spoons_stash_oaa") then
		max_slot = DOTA_ITEM_SLOT_9
	end
	for i = DOTA_ITEM_SLOT_1, max_slot do
		local item = unit:GetItemInSlot(i)
		if item and IsValidEntity(item) then
			if item.EndCooldown then
				item:EndCooldown()
			end
		end
	end
	local tp_scroll = unit:GetItemInSlot(DOTA_ITEM_TP_SCROLL)
	if tp_scroll and IsValidEntity(tp_scroll) then
		if tp_scroll.EndCooldown then
			tp_scroll:EndCooldown()
		end
	end
	local neutral_item_1 = unit:GetItemInSlot(DOTA_ITEM_NEUTRAL_ACTIVE_SLOT)
	if neutral_item_1 and IsValidEntity(neutral_item_1) then
		if neutral_item_1.EndCooldown then
			neutral_item_1:EndCooldown()
		end
	end
	local neutral_item_2 = unit:GetItemInSlot(DOTA_ITEM_NEUTRAL_PASSIVE_SLOT)
	if neutral_item_2 and IsValidEntity(neutral_item_2) then
		if neutral_item_2.EndCooldown then
			neutral_item_2:EndCooldown()
		end
	end

	EmitSoundOnLocationWithCaster(unit:GetAbsOrigin(), "Hero_Wisp.Spirits.Target", unit)

	-- Add particle effects
	local particle_death_fx = ParticleManager:CreateParticle("particles/econ/items/wisp/wisp_death_ti7_model_heart_redux.vpcf", PATTACH_ABSORIGIN_FOLLOW, unit)
	ParticleManager:SetParticleControl(particle_death_fx, 0, unit:GetAbsOrigin() + Vector(0,0,180))
	ParticleManager:ReleaseParticleIndex(particle_death_fx)

	local modifier = unit:FindModifierByName("modifier_companion_reincarnation")

	unit:AddNewModifier(unit, nil, "modifier_invulnerable", {duration = 1.0})
	unit:Purge(false, true, false, true, false)

	modifier:Destroy()
end

function item_companion_consumable:OnSpellStart(keys)
	local caster = self:GetCaster()
	local target = self:GetCursorTarget()

	if not target:HasModifier("modifier_companion_reincarnation") then
		target:AddNewModifier(caster,caster,"modifier_companion_reincarnation",{})
	else
		return
	end

	local particle_death_fx = ParticleManager:CreateParticle("particles/neutral_fx/roshan_valentines_attack_right_hearts_redux.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
	ParticleManager:ReleaseParticleIndex(particle_death_fx)

	for i=1,2 do
		particle_death_fx = ParticleManager:CreateParticle("particles/neutral_fx/roshan_valentines_attack_right_hearts_redux.vpcf", PATTACH_ABSORIGIN_FOLLOW, target)
		ParticleManager:ReleaseParticleIndex(particle_death_fx)
	end

	caster:EmitSound("Hero_Wisp.Tether.Stun")

	self:SpendCharge(0.1)
end

function item_companion_consumable:CastFilterResultTarget(target)
	-- Check if already consumed
	if target:HasModifier("modifier_companion_reincarnation") then
		return UF_FAIL_CUSTOM
	end

	return UF_SUCCESS
end

function item_companion_consumable:GetCustomCastErrorTarget(target)
	if target:HasModifier("modifier_companion_reincarnation") then
		return "#consumable_items_already_consumed"
	end
end

---------------------------------------------------------------------------------------------------

modifier_companion_reincarnation = class({})

function modifier_companion_reincarnation:GetTexture()
	return "custom/modifier_companion"
end

function modifier_companion_reincarnation:OnCreated()
	self.caster = self:GetCaster()
	self.ability = self:GetAbility()
end

function modifier_companion_reincarnation:RemoveOnDeath()
	return false
end

function modifier_companion_reincarnation:IsHidden()
	return false
end

function modifier_companion_reincarnation:IsPurgable()
	return false
end

function modifier_companion_reincarnation:IsDebuff()
	return false
end

function modifier_companion_reincarnation:OnRefresh()
	self:OnCreated()
end

function modifier_companion_reincarnation:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE,
		MODIFIER_PROPERTY_REINCARNATION,
		MODIFIER_PROPERTY_MIN_HEALTH,
	}
end

function modifier_companion_reincarnation:GetMinHealth()
	return 1.0
end

function modifier_companion_reincarnation:ReincarnateTime() -- this will trigger only if dmg somehow bypasses GetMinHealth
	if IsServer() then
		if self.caster:IsRealHero() then
			return 1.0
		end

		return nil
	end
end

function modifier_companion_reincarnation:OnTakeDamage(keys)
	if IsServer() then
		local caster = self:GetParent()
		if keys.unit:entindex() == caster:entindex() then
			if caster:GetHealth() == 1.0 then
				SecondLife( keys )
			end
		end
	end
end
