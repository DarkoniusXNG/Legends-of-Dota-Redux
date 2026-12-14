-- Hyper Lifesteal
LinkLuaModifier("modifier_any_damage_lifesteal_oaa", "abilities/oaa/hyper_lifesteal.lua", LUA_MODIFIER_MOTION_NONE)

hyper_lifesteal_oaa = class({})

function hyper_lifesteal_oaa:GetIntrinsicModifierName()
	return "modifier_any_damage_lifesteal_oaa"
end

---------------------------------------------------------------------------------------------------

modifier_any_damage_lifesteal_oaa = class({})

function modifier_any_damage_lifesteal_oaa:IsHidden()
  return true
end

function modifier_any_damage_lifesteal_oaa:IsDebuff()
  return false
end

function modifier_any_damage_lifesteal_oaa:IsPurgable()
  return false
end

function modifier_any_damage_lifesteal_oaa:RemoveOnDeath()
  return false
end

function modifier_any_damage_lifesteal_oaa:OnCreated()
	self.lifesteal = 75
	self.spell_lifesteal = 75
	self.lifesteal_penalty_against_creeps = 40
	self.spell_lifesteal_penalty_against_creeps = 80
end

modifier_any_damage_lifesteal_oaa.OnRefresh = modifier_any_damage_lifesteal_oaa.OnCreated

function modifier_any_damage_lifesteal_oaa:DeclareFunctions()
  return {
    MODIFIER_EVENT_ON_TAKEDAMAGE,
  }
end

if IsServer() then
	function modifier_any_damage_lifesteal_oaa:OnTakeDamage(event)
		local parent = self:GetParent()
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

		-- Ignore self damage - WORKS ON SELF DAMAGE!
		--if damaged_unit == attacker then
			--return
		--end

		-- Check if entity is an item, rune or something weird
		if damaged_unit.GetUnitName == nil then
			return
		end

		-- Buildings and wards can't lifesteal and spell lifesteal
		if attacker:IsTower() or attacker:IsBarracks() or attacker:IsBuilding() or attacker:IsOther() then
			return
		end

		-- Lifesteal and spell lifesteal should not work against buildings, wards and invulnerable units.
		if damaged_unit:IsTower() or damaged_unit:IsBarracks() or damaged_unit:IsBuilding() or damaged_unit:IsOther() or damaged_unit:IsInvulnerable() then
			return
		end

		-- Lifesteal and spell lifesteal should not work while dead
		if not attacker:IsAlive() then
			return
		end

		-- Check damage if 0 or negative
		if damage <= 0 then
			return
		end

		-- Determine lifesteal or spell lifesteal
		local lifesteal_bool = false
		local spell_lifesteal_bool = false
		if dmg_category == DOTA_DAMAGE_CATEGORY_ATTACK then
			if event.damage_type == DAMAGE_TYPE_PHYSICAL then
				-- Physical attacks
				lifesteal_bool = true
			else
				-- Magical attacks
				spell_lifesteal_bool = true
			end
		elseif dmg_category == DOTA_DAMAGE_CATEGORY_SPELL then
			-- Spell damage
			spell_lifesteal_bool = true
		end

		if not inflictor or inflictor:IsNull() then
			-- Normal attacks and weird stuff do not have inflictor
			lifesteal_bool = true
		end

		-- WORKS ON REFLECTED DAMAGE!
		-- WORKS ON PURE DAMAGE!
		if spell_lifesteal_bool then
			SpellLifestealCustom(event, inflictor, self.spell_lifesteal, self.spell_lifesteal_penalty_against_creeps, true, true)
		elseif lifesteal_bool then
			NormalLifestealCustom(event, inflictor, self.lifesteal, self.lifesteal_penalty_against_creeps, true)
		end
	end
end

--function modifier_any_damage_lifesteal_oaa:GetTexture()
  --return "item_vampire_fangs"
--end
