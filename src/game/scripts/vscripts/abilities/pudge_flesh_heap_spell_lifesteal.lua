pudge_flesh_heap_spell_lifesteal = class({})

LinkLuaModifier("modifier_flesh_heap_spell_lifesteal", "abilities/pudge_flesh_heap_spell_lifesteal.lua", LUA_MODIFIER_MOTION_NONE)

function pudge_flesh_heap_spell_lifesteal:Spawn()
	if IsServer() then
		local caster = self:GetCaster()
		-- Add kill tracker modifier
		if not caster:HasModifier("modifier_pudge_custom_flesh_heap_kill_tracker") then
			caster:AddNewModifier(caster, self, "modifier_pudge_custom_flesh_heap_kill_tracker", {})
		end
	end
end

function pudge_flesh_heap_spell_lifesteal:GetIntrinsicModifierName()
	return "modifier_flesh_heap_spell_lifesteal"
end

function pudge_flesh_heap_spell_lifesteal:GetCastRange(location, target)
	return self:GetSpecialValueFor("flesh_heap_range")
end

---------------------------------------------------------------------------------------------------

modifier_flesh_heap_spell_lifesteal = class({})

function modifier_flesh_heap_spell_lifesteal:IsHidden()
	return false
end

function modifier_flesh_heap_spell_lifesteal:IsDebuff()
	return false
end

function modifier_flesh_heap_spell_lifesteal:IsPurgable()
	return false
end

function modifier_flesh_heap_spell_lifesteal:RemoveOnDeath()
	return false
end

function modifier_flesh_heap_spell_lifesteal:OnCreated()
	local parent = self:GetParent()
	local ability = self:GetAbility()

	if not ability or ability:IsNull() then
		self:Destroy()
		parent:CalculateStatBonus(true)
		return
	end

	self.flesh_heap_amount = ability:GetSpecialValueFor("flesh_heap_value_buff_amount") or 0
	if IsServer() then
		local stacks = parent:GetModifierStackCount("modifier_pudge_custom_flesh_heap_kill_tracker", parent)
		self:SetStackCount(stacks)
		parent:CalculateStatBonus(true)
	end

	self.spell_lifesteal_penalty_against_creeps = 80
end

function modifier_flesh_heap_spell_lifesteal:OnRefresh()
	self:OnCreated()
end

function modifier_flesh_heap_spell_lifesteal:DeclareFunctions()
	return {
		MODIFIER_EVENT_ON_TAKEDAMAGE,
	}
end

if IsServer() then
	function modifier_flesh_heap_spell_lifesteal:OnTakeDamage(event)
		local parent = self:GetParent()
		local ability = self:GetAbility()
		local attacker = event.attacker
		local damage = event.damage
		local damaged_unit = event.unit
		local dmg_category = event.damage_category
		local inflictor = event.inflictor

		-- Check if attacker exists
		if not attacker or attacker:IsNull() then
			return
		end

		if parent:PassivesDisabled() then
			return
		end

		-- Check if attacker has this modifier
		if attacker ~= parent then
			return
		end

		-- Check if damaged entity exists
		if not damaged_unit or damaged_unit:IsNull() then
			return
		end

		-- Ignore self damage
		if damaged_unit == attacker then
			return
		end

		-- Check if entity is an item, rune or something weird
		if damaged_unit.GetUnitName == nil then
			return
		end

		-- Buildings and wards can't spell lifesteal
		if attacker:IsTower() or attacker:IsBarracks() or attacker:IsBuilding() or attacker:IsOther() then
			return
		end

		-- Spell lifesteal should not work against buildings, wards and invulnerable units.
		if damaged_unit:IsTower() or damaged_unit:IsBarracks() or damaged_unit:IsBuilding() or damaged_unit:IsOther() or damaged_unit:IsInvulnerable() then
			return
		end

		-- Spell lifesteal should not work while dead
		if not attacker:IsAlive() then
			return
		end

		-- Check damage if 0 or negative
		if damage <= 0 then
			return
		end

		local spell_lifesteal_bool = false
		if dmg_category == DOTA_DAMAGE_CATEGORY_ATTACK then
			if event.damage_type ~= DAMAGE_TYPE_PHYSICAL and inflictor and not inflictor:IsNull() then
				-- Magical attacks with inflictor; TODO: Magical attacks without inflictor
				spell_lifesteal_bool = true
			end
		elseif dmg_category == DOTA_DAMAGE_CATEGORY_SPELL then
			-- Spell damage
			spell_lifesteal_bool = true
		end

		if not spell_lifesteal_bool then
			return
		end

		-- Calculate the spell lifesteal (heal) amount
		local spell_lifesteal_from_flesh_heap = parent:GetModifierStackCount("modifier_pudge_custom_flesh_heap_kill_tracker", parent) * self.flesh_heap_amount
		SpellLifestealCustom(event, ability, spell_lifesteal_from_flesh_heap, self.spell_lifesteal_penalty_against_creeps, false, false)
	end
end
